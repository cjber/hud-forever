-- luacheck: read globals scenario ADDON
-- Core flow: in a group, the pull warning speaks once on our own banner just below the game's raid warnings when the
-- player's threat passes the tank's, never through chat. #23: the game's shared RaidWarningFrame stays untouched, so
-- boss emotes with secret text never error in our name.
---@diagnostic disable: undefined-global
local OVER_TANK = 1
local PULL = "You are about to pull Training Dummy off the tank."

local function Namespace(sim)
	local ns
	for _, entry in ipairs(sim.loader.addons) do
		if entry.name == ADDON then
			ns = entry.ns
		end
	end
	return assert(ns, "HUD Forever loaded")
end

-- A warrior in a group with an attackable target, and the situation the game answers for it. The returned function
-- sets that answer, as the game does between the scenario's events.
local function Group(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	sim.world.player.classFile, sim.world.player.className = "WARRIOR", "Warrior"
	sim.world.units.target = { name = "Training Dummy", level = 60, friendly = false, guid = "Creature-0-1" }
	local situation = 0
	local G = sim.G
	G.IsInGroup = function()
		return true
	end
	G.UnitThreatSituation = function(unit, mob)
		assert(unit == "player" and mob == "target")
		return situation
	end
	G.UnitName = function()
		return "Training Dummy"
	end
	sim:login()
	return Namespace(sim), function(value)
		situation = value
	end
end

-- The frame's children now, so NewChild can find the banner a warning makes later.
local function Children(frame)
	local set = {}
	for _, child in ipairs({ frame:GetChildren() }) do
		set[child] = true
	end
	return set
end

local function NewChild(frame, before)
	for _, child in ipairs({ frame:GetChildren() }) do
		if not before[child] then
			return child
		end
	end
end

-- The texts on a raid warning banner.
local function Messages(banner)
	local texts = {}
	for i, message in ipairs(banner:GetSortedMessages()) do
		texts[i] = message:GetText()
	end
	return texts
end

-- Two secret boss emotes: with a third, the shared frame's own line limit arithmetic runs on the secret too, which
-- the simulator cannot follow inside Blizzard code.
local function SecretEmotes(sim)
	for i = 1, 2 do
		sim:event("RAID_BOSS_EMOTE", sim.secret.wrap("The dragon roars, wave " .. i .. "."))
	end
end

scenario("the pull warning speaks on screen once over the tank", function(sim)
	local ns, setSituation = Group(sim)
	local G = sim.G
	assert(ns.Active("pullWarning"), "the warning is on by default")

	local before = Children(G.UIParent)
	setSituation(OVER_TANK)
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	local banner = assert(NewChild(G.UIParent, before), "the warning made a banner of its own")
	assert(banner:IsShown(), "the banner is shown")
	local point, relativeTo, relativePoint = banner:GetPoint(1)
	assert(
		point == "TOP" and relativeTo == G.RaidWarningFrame and relativePoint == "BOTTOM",
		"just below the game's raid warnings"
	)
	assert(Messages(banner)[1] == PULL, "the warning names the target")
	assert(#Messages(banner) == 1, "one message")

	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	assert(#Messages(banner) == 1, "only once while still over the tank")

	-- Dropping back below the tank re-arms it.
	setSituation(0)
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	setSituation(OVER_TANK)
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	assert(#Messages(banner) == 2, "dropping back below the tank re-arms the warning")

	-- Off, it says nothing.
	ns.db.pullWarning = false
	setSituation(0)
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	setSituation(OVER_TANK)
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	assert(#Messages(banner) == 2, "nothing while switched off")
	sim:expectNoErrors(ADDON)
end)

scenario("a pull warning after two secret boss emotes in combat shows on our banner, with no error", function(sim)
	local _, setSituation = Group(sim)
	local G = sim.G
	sim:enterCombat()
	local before = Children(G.UIParent)
	SecretEmotes(sim)
	sim:expectNoErrors(ADDON)

	setSituation(OVER_TANK)
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	sim:expectNoErrors(ADDON)

	local banner = assert(NewChild(G.UIParent, before), "the warning made a banner of its own")
	assert(banner:IsShown() and banner:GetActiveMessageCount() == 1, "the warning is shown")
	assert(Messages(banner)[1] == PULL, "the warning names the target")
end)

scenario("a pull warning leaves the game's raid warnings clear before secret boss emotes", function(sim)
	local _, setSituation = Group(sim)
	local warning = sim.G.RaidWarningFrame
	local before = Children(sim.G.UIParent)
	setSituation(OVER_TANK)
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	local banner = assert(NewChild(sim.G.UIParent, before), "the warning made a banner of its own")
	assert(not sim.taint.slotInfo(warning, "messageCounter"), "the game's message counter stays untainted")
	assert(warning:GetActiveMessageCount() == 0 and not warning:IsShown(), "no warning on the game's banner")

	sim:enterCombat()
	SecretEmotes(sim)
	assert(warning:GetActiveMessageCount() == 2, "the game's banner shows the emotes")
	assert(banner:GetActiveMessageCount() == 1, "our banner shows only the pull warning")
	sim:leaveCombat()
	sim:expectNoErrors(ADDON)
end)

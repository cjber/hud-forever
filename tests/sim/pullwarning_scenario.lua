-- luacheck: read globals scenario ADDON
-- Core flow: in a group, the pull warning speaks once on the game's raid warning banner when the player's threat
-- passes the tank's, and never through chat.
---@diagnostic disable: undefined-global
local function Namespace(sim)
	local ns
	for _, entry in ipairs(sim.loader.addons) do
		if entry.name == ADDON then
			ns = entry.ns
		end
	end
	return assert(ns, "HUD Forever loaded")
end

scenario("the pull warning speaks on screen once over the tank", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	sim.world.player.classFile, sim.world.player.className = "WARRIOR", "Warrior"
	sim.world.units.target = { name = "Training Dummy", level = 60, friendly = false, guid = "Creature-0-1" }
	sim:login()
	local G = sim.G
	local alerts = {}
	local status = 0
	G.IsInGroup = function()
		return true
	end
	G.UnitThreatSituation = function(unit, mob)
		assert(unit == "player" and mob == "target")
		return status
	end
	G.UnitName = function()
		return "Training Dummy"
	end
	G.RaidWarningUtil = G.RaidWarningUtil or {}
	G.RaidWarningUtil.AddMessage = function(message)
		alerts[#alerts + 1] = message
	end

	local ns = Namespace(sim)
	assert(ns.Active("pullWarning"), "the warning is on by default")
	status = 1
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	assert(
		#alerts == 1 and alerts[1] == "You are about to pull Training Dummy off the tank.",
		"the warning names the target"
	)
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	assert(#alerts == 1, "only once while still over the tank")

	-- Dropping back below the tank re-arms it.
	status = 0
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	status = 1
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	assert(#alerts == 2, "dropping back below the tank re-arms the warning")

	-- Off, it says nothing.
	ns.db.pullWarning = false
	status = 0
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	status = 1
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	assert(#alerts == 2, "nothing while switched off")
	sim:expectNoErrors(ADDON)
end)

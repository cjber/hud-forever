-- luacheck: read globals scenario ADDON
-- Core flow: the threat bar is off by default; on, it shows the player's percentage and Tanking at 100, and a grey
-- question mark when the client keeps the values secret.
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

local function Texts(frame)
	local out = {}
	for _, region in ipairs({ frame:GetRegions() }) do
		if region:GetObjectType() == "FontString" then
			out[#out + 1] = region
		end
	end
	return out
end

scenario("the threat bar shows the percentage and keeps a secret hidden", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	sim.world.player.classFile, sim.world.player.className = "WARRIOR", "Warrior"
	sim.world.units.target = { name = "Training Dummy", level = 60, friendly = false, guid = "Creature-0-1" }
	sim:login()
	local G = sim.G
	local threat = { false, 0, 45 }
	local secret = false
	G.UnitDetailedThreatSituation = function()
		return threat[1], threat[2], threat[3]
	end
	G.C_Secrets = G.C_Secrets or {}
	G.C_Secrets.ShouldUnitThreatValuesBeSecret = function()
		return secret
	end
	local ns = Namespace(sim)
	sim:event("PLAYER_TARGET_CHANGED")
	assert(not ns.HUD.Row("threatBar"):IsShown(), "off by default")

	ns.db.threatBar = true
	sim:event("PLAYER_TARGET_CHANGED")
	local bar = ns.HUD.Row("threatBar")
	assert(bar:IsShown(), "on, it shows with threat on the target")
	local text = Texts(bar)
	assert(text[1]:GetText() == "Threat" and text[2]:GetText() == "45%", "Threat and its percentage")

	threat = { true, 3, 100 }
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	assert(text[1]:GetText() == "Tanking" and text[2]:GetText() == "100%", "Tanking at 100 percent")

	secret = true
	threat = { false, 1, 12 }
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	assert(text[1]:GetText() == "Threat" and text[2]:GetText() == "?", "a question mark when secret")
	sim:expectNoErrors(ADDON)
end)

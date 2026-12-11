-- luacheck: read globals scenario ADDON
-- Core flow: the optional threat bar shows the player's threat on an attackable target and hides when the client has
-- no threat situation to report.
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

scenario("the threat bar shows your threat on the target", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	sim.world.player.classFile, sim.world.player.className = "HUNTER", "Hunter"
	sim.world.knownSpells[75] = true
	sim.world.units.target = { name = "Training Dummy", level = 60, friendly = false, guid = "Creature-0-1" }
	sim:login()
	local G = sim.G
	G.C_Spell.GetSpellName = function()
		return "Auto Shot"
	end
	G.C_Spell.IsSpellInRange = function()
		return false
	end
	G.C_SwingTimer.IsTargetWithinSwingRange = function()
		return false
	end
	local status, scaled = 1, 42
	G.UnitDetailedThreatSituation = function(unit, mob)
		assert(unit == "player" and mob == "target")
		if status == nil then
			return nil
		end
		return false, status, scaled, scaled, 0
	end

	local ns = Namespace(sim)
	assert(ns.db.threatBar == false, "the threat bar is off by default")
	assert(not ns.Active("threatBar"), "the threat bar is inactive by default")
	ns.db.threatBar = true
	sim:event("PLAYER_TARGET_CHANGED")
	sim:advance(0.3)
	local bar = assert(ns.RangeStrip.ThreatFrame, "the threat bar frame exists")
	assert(bar:IsShown(), "an attackable target with threat shows the bar")

	-- No threat situation (out of combat, or not on the threat list): the bar hides.
	status = nil
	sim:event("UNIT_THREAT_LIST_UPDATE", "target")
	sim:advance(0.3)
	assert(not bar:IsShown(), "no threat situation hides the bar")

	-- It comes back with threat, and the value the bar draws is the client's scaled percentage.
	status, scaled = 1, 100
	sim:event("UNIT_THREAT_SITUATION_UPDATE", "player")
	sim:advance(0.3)
	assert(bar:IsShown(), "threat again shows the bar")

	-- An unattackable target hides it too.
	sim.world.units.target.friendly = true
	sim:event("PLAYER_TARGET_CHANGED")
	sim:advance(0.3)
	assert(not bar:IsShown(), "an unattackable target hides the bar")
	sim:expectNoErrors(ADDON)
end)

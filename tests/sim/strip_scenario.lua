-- luacheck: read globals scenario ADDON
-- Core flow: a hunter with an attackable target gets a strip whose bands come from the client's own answers.
---@diagnostic disable: undefined-global
local function Namespace(sim)
	local ns
	for _, entry in ipairs(sim.loader.addons) do
		if entry.name == ADDON then
			ns = entry.ns
		end
	end
	return assert(ns, "Range Forever loaded")
end

scenario("a hunter's reach bands come from the client's answers", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	sim.world.player.classFile, sim.world.player.className = "HUNTER", "Hunter"
	sim.world.knownSpells[75] = true
	sim.world.units.target = { name = "Training Dummy", level = 60, friendly = false, guid = "Creature-0-1" }
	sim:login()
	local G = sim.G
	G.C_Spell.GetSpellInfo = function(spell)
		if spell == 75 then
			return { minRange = 8, maxRange = 35 }
		end
	end
	G.C_Spell.GetSpellName = function(spell)
		if spell == 75 then
			return "Auto Shot"
		end
	end
	G.C_Spell.GetSpellTexture = function()
		return 132369
	end
	G.C_Spell.IsSpellInRange = function()
		return false
	end
	G.C_SwingTimer.IsTargetWithinSwingRange = function()
		return false
	end
	sim:event("PLAYER_TARGET_CHANGED")
	sim:advance(0.3)

	local ns = Namespace(sim)
	assert(ns.Active("rangeStrip"), "the strip is on by default")
	local reach = { key = "autoshot", spell = 75, spells = { 75 }, min = 8, max = 35, check = true }
	local bands = ns.RangeStrip.Bands(false, { reach }, function()
		return nil
	end)
	assert(#bands == 1 and bands[1] == "autoshot", "the reach that answers names the band")
	sim:expectNoErrors(ADDON)
end)

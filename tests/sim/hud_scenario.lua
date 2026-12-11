-- luacheck: read globals scenario ADDON
-- Core flow: one combat HUD block holds the hunter's swing bars and range strip, and the threat bar stays off by
-- default; the block starts at the game's swing timer spot and Reset returns it there.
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

scenario("a hunter's combat HUD is one block", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	sim.world.player.classFile, sim.world.player.className = "HUNTER", "Hunter"
	sim.world.knownSpells[75] = true
	sim.world.units.target = { name = "Training Dummy", level = 60, friendly = false, guid = "Creature-0-1" }
	sim:login()
	local G = sim.G
	G.UnitAttackSpeed = function()
		return 2.6, nil, 2.9
	end
	G.IsPlayerSpell = function(spell)
		return spell == 75
	end
	G.C_Spell.GetSpellInfo = function(spell)
		if spell == 75 then
			return { minRange = 8, maxRange = 35 }
		end
	end
	G.C_Spell.GetSpellName = function()
		return "Auto Shot"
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
	local ns = Namespace(sim)
	assert(ns.Active("rangeStrip"), "the strip is on by default")
	assert(ns.Active("swingMainHand") and ns.Active("swingOffHand") and ns.Active("swingRanged"))
	assert(not ns.Active("threatBar"), "the threat bar is off by default")
	sim:event("SPELLS_CHANGED")
	sim:event("PLAYER_TARGET_CHANGED")
	sim:enterCombat()
	sim:advance(0.2)
	sim:event("PLAYER_TARGET_CHANGED")
	sim:advance(0.2)
	assert(ns.HUD.Block:IsShown(), "the block shows in combat")
	assert(ns.HUD.Block:GetWidth() == 320, "the block is the default 320 wide")
	local main, ranged = ns.HUD.Row("swingMainHand"), ns.HUD.Row("swingRanged")
	assert(main and main:IsShown(), "the main hand bar shows")
	assert(ranged and ranged:IsShown(), "the ranged bar shows")
	assert(not ns.HUD.Row("swingOffHand"):IsShown(), "no off hand bar without an off-hand weapon")
	assert(ns.HUD.Row("rangeStrip"):IsShown(), "the range strip is a row in the same block")
	assert(not ns.HUD.Row("threatBar"):IsShown(), "the threat bar stays off")
	sim:expectNoErrors(ADDON)
end)

scenario("the HUD is unlocked, moved, locked and reset", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	sim:login()
	local ns = Namespace(sim)
	local block = ns.HUD.Block
	assert(block:IsShown() == false, "nothing shows without a target")
	ns.HUD.SetUnlocked(true)
	block:ClearAllPoints()
	block:SetPoint("CENTER", sim.G.UIParent, "CENTER", 30, -40)
	ns.HUD.SetUnlocked(false)
	assert(ns.db.hudPosition and ns.db.hudPosition.point == "CENTER", "locking saves the spot")
	assert(ns.db.hudPosition.x == 30 and ns.db.hudPosition.y == -40)
	sim:expectNoErrors(ADDON)

	local reloaded = sim:reload()
	local after = Namespace(reloaded)
	local point = { after.HUD.Block:GetPoint() }
	assert(point[1] == "CENTER" and point[4] == 30 and point[5] == -40, "the saved spot comes back")
	after.HUD.ResetPosition()
	point = { after.HUD.Block:GetPoint() }
	assert(point[1] == "BOTTOM" and point[5] == 400, "Reset returns to the default spot")
	assert(after.db.hudPosition == nil, "the saved spot is forgotten")
	reloaded:expectNoErrors(ADDON)
end)

-- luacheck: read globals scenario ADDON
-- Core flow: a swing bar counts down from PLAYER_SWING, greys with red text when the swing cannot reach, and a weapon
-- swap restarts it at the equipped speed.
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

local function Text(frame, index)
	local seen = 0
	for _, region in ipairs({ frame:GetRegions() }) do
		if region:GetObjectType() == "FontString" then
			seen = seen + 1
			if seen == index then
				return region
			end
		end
	end
end

scenario("the main hand bar counts down, greys out of range and restarts on a swap", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	sim.world.player.classFile, sim.world.player.className = "WARRIOR", "Warrior"
	sim:login()
	local G = sim.G
	G.UnitAttackSpeed = function()
		return 2.6, 1.5, nil
	end
	G.C_SwingTimer.IsTargetWithinSwingRange = function()
		return true
	end
	local ns = Namespace(sim)
	sim:enterCombat()
	local bar = ns.HUD.Row("swingMainHand")
	assert(bar:IsShown(), "the main hand bar shows in combat")
	local label, time = Text(bar, 1), Text(bar, 2)
	assert(label:GetText() == "Main Hand" and time:GetText() == "0.0", "the label and an empty time")

	sim:event("PLAYER_SWING", 2.6, 0)
	sim:advance(1)
	assert(tonumber(time:GetText()) > 1.5 and tonumber(time:GetText()) < 1.7, "the bar counts down")

	G.C_SwingTimer.IsTargetWithinSwingRange = function()
		return false
	end
	sim:event("PLAYER_TARGET_CHANGED")
	local r, g = label:GetTextColor()
	assert(r == 1 and math.abs(g - 0.3) < 1e-6, "out of range, red text")
	G.C_SwingTimer.IsTargetWithinSwingRange = function()
		return nil
	end
	sim:event("PLAYER_TARGET_CHANGED")
	r, g = label:GetTextColor()
	assert(r == 1 and g == 1, "nil is not out of range")

	G.UnitAttackSpeed = function()
		return 1.8, 1.5, nil
	end
	sim:event("WEAPON_SLOT_CHANGED")
	sim:advance(0.1)
	assert(tonumber(time:GetText()) > 1.5 and tonumber(time:GetText()) <= 1.8, "a swap restarts at the new speed")
	sim:leaveCombat()
	assert(not bar:IsShown(), "the bar hides out of combat")
	sim:expectNoErrors(ADDON)
end)

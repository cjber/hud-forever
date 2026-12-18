-- luacheck: read globals scenario ADDON
-- Core flow: a player who used the range strip in Tweaks Forever keeps its options on first login, and a later
-- Tweaks Forever change is not copied again.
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

scenario("the Tweaks Forever range strip options carry over once", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	-- A stand-in addon with the real addon's saved variable, so the values load and a reload carries them.
	sim:addon("tests/sim/TweaksForever", "TweaksForever")
	sim:login({
		savedVariables = {
			TweaksForeverDB = {
				rangeStrip = false,
				rangeStripLabel = true,
				rangeStripNames = false,
				pullWarning = false,
			},
		},
	})
	local G = sim.G
	assert(G.HUDForeverDB.rangeStrip == true, "a Tweaks rangeStrip of false leaves the strip on")
	assert(G.HUDForeverDB.rangeStripLabel == true, "Show band label is copied")
	assert(G.HUDForeverDB.rangeStripNames == false, "Show segment names is copied")
	assert(G.HUDForeverDB.pullWarning == false, "a saved Pull warning off is copied")
	assert(G.HUDForeverDB.importedFromTweaks == true, "the copy is marked as done")

	-- The player changes the setting in Tweaks Forever after this addon copied it. A reload must keep our value.
	G.TweaksForeverDB.rangeStrip, G.TweaksForeverDB.rangeStripNames, G.TweaksForeverDB.pullWarning = true, true, true
	local reloaded = sim:reload()
	assert(reloaded.G.HUDForeverDB.rangeStrip == true, "the later Tweaks change is not copied")
	assert(reloaded.G.HUDForeverDB.rangeStripNames == false, "the later Tweaks change is not copied")
	assert(reloaded.G.HUDForeverDB.pullWarning == false, "the later Pull warning change is not copied")
	local ns = Namespace(reloaded)
	assert(ns.Active("rangeStrip") == true, "the player's own setting keeps the strip on")
	sim:expectNoErrors(ADDON)
end)

scenario("a save from before the compact HUD takes the new width unless the player chose one", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	sim:login({ savedVariables = { HUDForeverDB = { hudWidth = 480 } } })
	local ns = Namespace(sim)
	assert(ns.db.hudWidth == 360 and ns.HUD.Block:GetWidth() == 360, "an untouched old width becomes the new default")
	assert(ns.db.compactDefaults == true, "the change is marked as done")
	-- The player now picks the old width on the slider: a reload keeps it.
	ns.db.hudWidth = 480
	local reloaded = sim:reload()
	assert(Namespace(reloaded).db.hudWidth == 480, "a width picked after the change is kept")
	sim:expectNoErrors(ADDON)
end)

scenario("a width the player chose before the compact HUD is kept", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	sim:login({ savedVariables = { HUDForeverDB = { hudWidth = 300 } } })
	local ns = Namespace(sim)
	assert(ns.db.hudWidth == 300 and ns.HUD.Block:GetWidth() == 300, "a chosen width is kept")
	sim:expectNoErrors(ADDON)
end)

-- luacheck: read globals scenario ADDON
-- Core flow: a player who used the range strip in Tweaks Forever keeps its three options on first login, and a later
-- Tweaks Forever change is not copied again.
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

scenario("the Tweaks Forever range strip options carry over once", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	-- A stand-in addon with the real addon's saved variable, so the values load and a reload carries them.
	sim:addon("tests/sim/TweaksForever", "TweaksForever")
	sim:login({
		savedVariables = {
			TweaksForeverDB = {
				rangeStrip = false,
				rangeStripIcons = false,
				rangeStripLabel = true,
				rangeStripNames = false,
			},
		},
	})
	local G = sim.G
	assert(G.RangeForeverDB.rangeStrip == true, "a Tweaks rangeStrip of false leaves the strip on")
	assert(G.RangeForeverDB.rangeStripIcons == false, "Show icons is copied")
	assert(G.RangeForeverDB.rangeStripLabel == true, "Show band label is copied")
	assert(G.RangeForeverDB.rangeStripNames == false, "Show segment names is copied")
	assert(G.RangeForeverDB.importedFromTweaks == true, "the copy is marked as done")

	-- The player changes the setting in Tweaks Forever after this addon copied it. A reload must keep our value.
	G.TweaksForeverDB.rangeStrip, G.TweaksForeverDB.rangeStripNames = true, true
	local reloaded = sim:reload()
	assert(reloaded.G.RangeForeverDB.rangeStrip == true, "the later Tweaks change is not copied")
	assert(reloaded.G.RangeForeverDB.rangeStripNames == false, "the later Tweaks change is not copied")
	local ns = Namespace(reloaded)
	assert(ns.Active("rangeStrip") == true, "the player's own setting keeps the strip on")
	sim:expectNoErrors(ADDON)
end)

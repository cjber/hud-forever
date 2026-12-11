-- luacheck: read globals scenario ADDON
-- Core flow: the strip's options keep their defaults, and a saved value decides whether each is on.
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

scenario("the strip and its options keep their defaults", function(sim)
	dofile("tests/sim/forever_core.lua").install(sim)
	sim:login()
	local ns = Namespace(sim)
	assert(ns.db.rangeStrip == true, "the strip is on")
	assert(ns.db.rangeStripLabel == true, "Show band label is on")
	assert(ns.db.rangeStripNames == true, "Show segment names is on")
	assert(ns.db.pullWarning == true, "Pull warning is on")
	assert(ns.Active("rangeStrip"), "the strip is active")
	assert(ns.db.swingMainHand == true and ns.db.swingOffHand == true and ns.db.swingRanged == true)
	assert(ns.db.threatBar == false, "the threat bar is off")
	assert(ns.db.hudUnlock == false and ns.db.hudWidth == 480 and ns.db.hudScale == 100)

	ns.db.rangeStripLabel, ns.db.rangeStripNames = false, false
	assert(not ns.Active("rangeStripLabel"), "the band label is off")
	assert(not ns.Active("rangeStripNames"), "the segment names are off")
	ns.db.rangeStrip = false
	assert(not ns.Active("rangeStrip"), "the strip is off")
	sim:expectNoErrors(ADDON)
end)

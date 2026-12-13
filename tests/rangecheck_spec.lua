-- UI/RangeCheck.lua: one shared switch per swing type. The addon enables a check only while the game's timer has it
-- off, shares it between the strip and the swing bars, and gives back only a check it turned on.
local CHUNK = assert(loadfile("UI/RangeCheck.lua"))

local calls = {}
local ns = {}
local mainHand = { isRangeCheckEnabled = false }
local offHand = { isRangeCheckEnabled = false }
local ranged = { isRangeCheckEnabled = false }
local env = {
	C_SwingTimer = {
		EnableRangeCheck = function(swingType, enable)
			calls[#calls + 1] = { swingType = swingType, enable = enable }
		end,
	},
	SwingTimerMainHandFrame = mainHand,
	SwingTimerOffHandFrame = offHand,
	SwingTimerRangedFrame = ranged,
}
env._G = env
setfenv(CHUNK, setmetatable(env, { __index = _G }))("HUDForever", ns)
local Want = ns.RangeCheck.Want

-- No holder, no call. The game's timer holds its own check, so nothing is toggled.
Want("strip", 0, false)
assert(#calls == 0, "nothing wanted, nothing to give back")

-- With the game's check off, the addon turns it on once for the type and shares it between holders.
Want("strip", 0, true)
assert(#calls == 1 and calls[1].enable == true, "the addon turns the check on")
Want("bar", 0, true)
assert(calls[#calls].enable == true, "a second holder shares the same check, never turning it off")
Want("strip", 0, false)
assert(calls[#calls].enable == true, "one holder leaving leaves the check on for the other")
Want("bar", 0, false)
assert(calls[#calls].enable == false, "the last holder gives the check back")

-- The game's timer already holds the check: the addon never turns it on or off.
calls = {}
mainHand.isRangeCheckEnabled = true
Want("strip", 0, true)
Want("strip", 0, false)
assert(#calls == 0, "the game's own check is left as it is")

-- The game can switch its check off while the addon still wants it; the next ask turns it on again.
mainHand.isRangeCheckEnabled = false
Want("strip", 0, true)
assert(calls[#calls].enable == true, "the addon re-asks after the game drops the check")
Want("strip", 0, false)
assert(calls[#calls].enable == false, "and gives back only its own")

-- Each swing type has its own switch.
calls = {}
Want("main", 0, true)
Want("off", 1, true)
Want("range", 2, true)
assert(calls[1].swingType == 0 and calls[2].swingType == 1 and calls[3].swingType == 2)
Want("main", 0, false)
Want("off", 1, false)
Want("range", 2, false)
assert(calls[#calls - 2].swingType == 0 and calls[#calls - 1].swingType == 1 and calls[#calls].swingType == 2)
assert(calls[#calls].enable == false, "each type gives its own check back")

print("rangecheck: ok")

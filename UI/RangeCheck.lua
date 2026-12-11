---@type string, RFNamespace
local _, ns = ...

if ns.broken then
	return
end

-- The client answers a swing's range only while a check is enabled for that swing type (C_SwingTimer.EnableRangeCheck).
-- The game's own timer enables the check for itself while it shows, and one switch per swing type is shared, not
-- reference counted: an addon that turns it off removes the game's. The strip and the swing bars both want a check,
-- so this file holds the one record of who wants which type and of the ones this addon turned on itself. It enables a
-- check only while the game's timer has it off and gives back only a check it turned on.

-- [swingType] = { [holder] = true }, the parts of the addon asking for that type's check now.
local wanting = {}
-- [swingType] = true while this addon turned that type's check on and the game's timer has it off.
local owned = {}
-- The game's own timer frame for each swing type.
local TIMER_FRAMES = {
	[0] = "SwingTimerMainHandFrame",
	[1] = "SwingTimerOffHandFrame",
	[2] = "SwingTimerRangedFrame",
}

-- Whether the game's timer holds the check for this swing type. It keeps the answer in its own field
-- (SwingTimerMixin.isRangeCheckEnabled); the field is read, never written.
---@param swingType integer
---@return boolean
local function Native(swingType)
	local name = TIMER_FRAMES[swingType]
	local frame = name and _G[name]
	return frame ~= nil and frame.isRangeCheckEnabled == true
end

---@class RFRangeCheck
local RangeCheck = {}
ns.RangeCheck = RangeCheck

-- Ask for `swingType`'s range answer (`wanted` true) or stop asking, as `holder`. Every caller asks again on the
-- update it relies on, because the game can switch the shared check off when its own timer changes.
---@param holder string
---@param swingType integer
---@param wanted boolean
function RangeCheck.Want(holder, swingType, wanted)
	if not (C_SwingTimer and C_SwingTimer.EnableRangeCheck) then
		return
	end
	local holders = wanting[swingType]
	if not holders then
		holders = {}
		wanting[swingType] = holders
	end
	if wanted then
		holders[holder] = true
	else
		holders[holder] = nil
	end
	local any = next(holders) ~= nil
	local native = Native(swingType)
	if any then
		if not native then
			pcall(C_SwingTimer.EnableRangeCheck, swingType, true)
			owned[swingType] = true
		end
	elseif owned[swingType] then
		owned[swingType] = nil
		if not native then
			pcall(C_SwingTimer.EnableRangeCheck, swingType, false)
		end
	end
end

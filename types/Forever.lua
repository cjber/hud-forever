---@meta
-- Globals the pinned Retail annotations do not have.

-- The swing timer API and frames. A nil range answer means no check could be made, never out of range.
---@enum Enum.PlayerSwingType
Enum.PlayerSwingType = { MainHand = 0, OffHand = 1, Ranged = 2 }

C_SwingTimer = {}
---@param swingType Enum.PlayerSwingType
---@return boolean? inRange
function C_SwingTimer.IsTargetWithinSwingRange(swingType) end
---@param swingType Enum.PlayerSwingType
---@param enable boolean
function C_SwingTimer.EnableRangeCheck(swingType, enable) end

---@type Frame
SwingTimerMainHandFrame = nil
---@type Frame
SwingTimerOffHandFrame = nil
---@type Frame
SwingTimerRangedFrame = nil

C_Secrets = {}
---@param unit UnitToken
---@param mobUnit UnitToken
---@return boolean
function C_Secrets.ShouldUnitThreatValuesBeSecret(unit, mobUnit) end

-- Tweaks Forever's account saved variables, read once for the range strip options this addon took over.
---@type table<string, any>?
TweaksForeverDB = nil

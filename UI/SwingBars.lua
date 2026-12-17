---@type string, RFNamespace
local _, ns = ...

if ns.broken then
	return
end
local L = ns.L

-- The player's own swing timers, driven by the client's PLAYER_SWING(swingDuration, swingType). The game's timer takes
-- every event as "a swing just happened" (Blizzard_SwingTimer/Blizzard_SwingTimer.lua:142-146), so each bar restarts
-- from zero at the duration the client gives. Swings are handled out of combat too, even while the bars are hidden, so
-- the first swing when combat starts is caught. A weapon swap restarts a running swing at the equipped speed, and a
-- haste or slow change rescales the time left by new speed over old. A bar whose swing cannot reach the target goes
-- grey with red text; a nil range answer means no check was made, never out of range.

local BAR_HEIGHT = ns.HUD.BAR_HEIGHT
local TEXT_INSET = 4
-- The frame's atlas leaves a transparent margin before its visible rim: text starts past the rim, as the range strip's
-- names do.
local TEXT_EDGE = TEXT_INSET + ns.Art.Margin(BAR_HEIGHT)
local IN_RANGE_R, IN_RANGE_G, IN_RANGE_B = 1, 1, 1
local OUT_R, OUT_G, OUT_B = 1, 0.3, 0.3
local GREY_R, GREY_G, GREY_B = 0.4, 0.4, 0.4

local MAIN_HAND = Enum.PlayerSwingType.MainHand
local OFF_HAND = Enum.PlayerSwingType.OffHand
local RANGED = Enum.PlayerSwingType.Ranged

-- Feature keys, bar labels and the colour the art tints each bar.
local MASTER = "swingMainHand"
local OFF = "swingOffHand"
local RANGE = "swingRanged"

ns.Feature({
	key = MASTER,
	category = "HUD Forever",
	name = "Main hand swing bar",
	tooltip = "A bar for your main-hand swing in combat.",
	default = true,
})

ns.Feature({
	key = OFF,
	category = "HUD Forever",
	name = "Off hand swing bar",
	tooltip = "A bar for your off-hand swing in combat. It shows only while you have an off-hand weapon.",
	default = true,
})

ns.Feature({
	key = RANGE,
	category = "HUD Forever",
	name = "Ranged swing bar",
	tooltip = "A bar for your ranged swing in combat. It shows only while you have a ranged weapon.",
	default = true,
})

---@class RFSwingBar
---@field key string
---@field swingType integer
---@field frame Frame
---@field art RFArtBar
---@field label FontString
---@field time FontString
---@field colour number[]
---@field duration number?
---@field endTime number?
---@field speed number?
---@field shown boolean
---@field hasWeapon boolean?
---@field out boolean
---@field fraction number
---@field animate fun() the per-frame countdown while the bar shows with a swing

---@type RFSwingBar[]
local bars = {}
---@type table<integer, RFSwingBar>
local byType = {}

-- A speed the client keeps secret. It is kept apart from nil, which is no weapon in that slot (UnitAttackSpeed's off
-- hand and ranged speeds are nil without the weapon), so an unreadable speed never clears or hides a bar.
local UNKNOWN = -1

---@param value any
---@return number?
local function Read(value)
	if ns.IsSecret(value) then
		return UNKNOWN
	end
	return ns.Readable(value)
end

-- The equipped speed of each swing type, UNKNOWN where the client keeps it secret.
---@return number?, number?, number?
local function Speeds()
	if type(UnitAttackSpeed) ~= "function" then
		return nil, nil, nil
	end
	local main, off, ranged = UnitAttackSpeed("player")
	return Read(main), Read(off), Read(ranged)
end

---@param swingType integer
---@param main number?
---@param off number?
---@param ranged number?
---@return number?
local function SpeedOf(swingType, main, off, ranged)
	if swingType == OFF_HAND then
		return off
	elseif swingType == RANGED then
		return ranged
	end
	return main
end

---@param speed number?
---@return boolean
local function HasWeapon(speed)
	return type(speed) == "number" and speed > 0
end

---@param bar RFSwingBar
---@return number
local function Remaining(bar)
	if not bar.endTime then
		return 0
	end
	return math.max(0, bar.endTime - GetTime())
end

---@param bar RFSwingBar
local function Fraction(bar)
	if not bar.duration or bar.duration <= 0 then
		return 0
	end
	return math.min(1, math.max(0, 1 - Remaining(bar) / bar.duration))
end

-- The client answers the current target's range for this swing only while a check is enabled for it. False is out of
-- range; nil is no answer, which is never out of range.
---@param bar RFSwingBar
local function UpdateOut(bar)
	bar.out = false
	if not (bar.shown and C_SwingTimer and C_SwingTimer.IsTargetWithinSwingRange) then
		return
	end
	local ok, within = pcall(C_SwingTimer.IsTargetWithinSwingRange, bar.swingType)
	bar.out = ok and ns.Readable(within) == false
end

---@param bar RFSwingBar
local function Colour(bar)
	if bar.out then
		ns.Art.Tint(bar.art, GREY_R, GREY_G, GREY_B)
		bar.label:SetTextColor(OUT_R, OUT_G, OUT_B)
		bar.time:SetTextColor(OUT_R, OUT_G, OUT_B)
	else
		ns.Art.Tint(bar.art, bar.colour[1], bar.colour[2], bar.colour[3])
		bar.label:SetTextColor(IN_RANGE_R, IN_RANGE_G, IN_RANGE_B)
		bar.time:SetTextColor(IN_RANGE_R, IN_RANGE_G, IN_RANGE_B)
	end
end

-- The fill and the time left, drawn every frame while the bar shows.
---@param bar RFSwingBar
local function Draw(bar)
	local remaining = bar.duration and Remaining(bar) or 0
	bar.fraction = Fraction(bar)
	ns.Art.Progress(bar.art, bar.fraction)
	bar.time:SetFormattedText("%.1f", remaining)
end

---@param bar RFSwingBar
local function Paint(bar)
	Colour(bar)
	Draw(bar)
end

---@param bar RFSwingBar
local function Clear(bar)
	bar.duration, bar.endTime = nil, nil
	bar.out = false
end

-- Run the bar's countdown only while it shows with a swing to count, so a shown bar with no swing runs no OnUpdate.
---@param bar RFSwingBar
local function Run(bar)
	bar.frame:SetScript("OnUpdate", bar.shown and bar.duration and bar.animate or nil)
end

-- A shown bar counts down every frame. A swing that reaches zero clears and stops counting until the next swing, as
-- the game's timer does (Blizzard_SwingTimer/Blizzard_SwingTimer.lua:238-241).
---@param bar RFSwingBar
local function Animate(bar)
	if bar.duration and Remaining(bar) <= 0 then
		Clear(bar)
		Colour(bar)
		Run(bar)
	end
	Draw(bar)
end

-- Run the bars only while one shows with a swing: no OnUpdate is left running idle.
local function AnimateShown()
	for _, bar in ipairs(bars) do
		Run(bar)
	end
end

-- Re-place a bar's art when the block gives it a width.
---@param bar RFSwingBar
local function Place(bar)
	local width = bar.frame:GetWidth() or 0
	if width > 0 then
		ns.Art.Place(bar.art, 0, 0, width, BAR_HEIGHT, bar.fraction)
	end
end

local Update

-- Show each bar only with its option on, in combat, and with the weapon it swings.
---@param main number?
---@param off number?
---@param ranged number?
local function ShowBars(main, off, ranged)
	local changed = false
	for _, bar in ipairs(bars) do
		local speed = SpeedOf(bar.swingType, main, off, ranged)
		local hasWeapon = bar.swingType == MAIN_HAND or HasWeapon(speed) or (speed == UNKNOWN and bar.hasWeapon == true)
		bar.hasWeapon = hasWeapon
		local wasShown = bar.frame:IsShown()
		bar.shown = ns.Active(bar.key) and UnitAffectingCombat("player") and hasWeapon
		ns.RangeCheck.Want("swing" .. bar.swingType, bar.swingType, bar.shown)
		if bar.shown and not wasShown then
			UpdateOut(bar)
		end
		if bar.shown ~= wasShown then
			bar.frame:SetShown(bar.shown)
			changed = true
		end
		Paint(bar)
	end
	AnimateShown()
	if changed then
		ns.HUD.Layout()
	end
end

-- The running swing's remaining time, rescaled by the new equipped speed over the old one. An unreadable speed leaves
-- the running bar as it is; a removed weapon clears it.
---@param bar RFSwingBar
---@param speed number?
local function Rescale(bar, speed)
	if speed == UNKNOWN then
		return
	end
	local old = bar.speed
	if not HasWeapon(speed) then
		bar.speed = speed
		Clear(bar)
		return
	end
	if bar.duration and bar.endTime and HasWeapon(old) and old ~= speed then
		local now = GetTime()
		local remaining = math.max(0, bar.endTime - now)
		local elapsed = math.max(0, bar.duration - remaining)
		local factor = speed / old
		bar.endTime = now + remaining * factor
		bar.duration = elapsed + remaining * factor
	end
	bar.speed = speed
end

---@param bar RFSwingBar
---@param speed number?
local function Restart(bar, speed)
	if speed == UNKNOWN then
		return
	end
	bar.speed = speed
	if bar.duration and HasWeapon(speed) then
		bar.duration = speed
		bar.endTime = GetTime() + speed
	elseif not HasWeapon(speed) then
		Clear(bar)
	end
end

---@param duration number
---@param swingType integer
local function Swing(duration, swingType)
	local bar = byType[swingType]
	if not bar or type(duration) ~= "number" or duration <= 0 then
		return
	end
	local main, off, ranged = Speeds()
	local speed = SpeedOf(swingType, main, off, ranged)
	if HasWeapon(speed) then
		bar.speed = speed
	end
	bar.duration = duration
	bar.endTime = GetTime() + duration
	Paint(bar)
	Run(bar)
end

---@param swingType integer
---@param isInRange boolean?
---@param checksRange boolean?
local function SwingRange(swingType, isInRange, checksRange)
	local bar = byType[swingType]
	if not bar then
		return
	end
	bar.out = bar.shown and ns.Readable(checksRange) == true and ns.Readable(isInRange) == false
	Paint(bar)
end

function Update()
	local main, off, ranged = Speeds()
	for _, bar in ipairs(bars) do
		-- An event that finds a swing past its end clears it until the next swing, as the game's timer does
		-- (Blizzard_SwingTimer/Blizzard_SwingTimer.lua:238-241). The speed a bar rescales from changes only on the
		-- speed and weapon events, never on a tick.
		if bar.duration and Remaining(bar) <= 0 then
			Clear(bar)
		end
	end
	ShowBars(main, off, ranged)
end

---@param key string
---@param swingType integer
---@param label string
---@param colour number[]
---@param order number
---@return RFSwingBar
local function MakeBar(key, swingType, label, colour, order)
	local frame = CreateFrame("Frame", nil, ns.HUD.Block)
	frame:SetHeight(BAR_HEIGHT)
	local art = ns.Art.Bar(frame)
	local text = frame:CreateFontString(nil, "OVERLAY")
	text:SetFontObject(GameFontHighlightSmall)
	text:SetJustifyH("LEFT")
	text:SetJustifyV("MIDDLE")
	text:SetPoint("LEFT", frame, "LEFT", TEXT_EDGE, 0)
	text:SetText(label)
	local time = frame:CreateFontString(nil, "OVERLAY")
	time:SetFontObject(GameFontHighlightSmall)
	time:SetJustifyH("RIGHT")
	time:SetJustifyV("MIDDLE")
	time:SetPoint("RIGHT", frame, "RIGHT", -TEXT_EDGE, 0)
	---@type RFSwingBar
	local bar
	bar = {
		key = key,
		swingType = swingType,
		frame = frame,
		art = art,
		label = text,
		time = time,
		colour = colour,
		shown = false,
		out = false,
		fraction = 0,
		animate = function()
			ns.core.SafeCall("swing bars", Animate, bar)
		end,
	}
	frame:SetScript("OnSizeChanged", function()
		Place(bar)
	end)
	ns.HUD.Add(key, frame, order)
	Place(bar)
	Paint(bar)
	return bar
end

local function Setup()
	local class = UnitClassBase("player")
	local hunter = class == "HUNTER"
	local mainOrder = hunter and 2 or 1
	local offOrder = hunter and 3 or 2
	local rangeOrder = hunter and 1 or 3
	local mainBar = MakeBar(MASTER, MAIN_HAND, L["Main Hand"], { 0.85, 0.78, 0.62 }, mainOrder)
	local offBar = MakeBar(OFF, OFF_HAND, L["Off Hand"], { 0.6, 0.72, 0.85 }, offOrder)
	local rangeBar = MakeBar(RANGE, RANGED, L["Ranged"], { 0.45, 0.8, 0.45 }, rangeOrder)
	bars = { mainBar, offBar, rangeBar }
	byType[MAIN_HAND], byType[OFF_HAND], byType[RANGED] = mainBar, offBar, rangeBar
	Update()
end

ns.Init(Setup)

ns.On("PLAYER_SWING", function(duration, swingType)
	ns.core.SafeCall("swing bars", Swing, duration, swingType)
end)
ns.On("WEAPON_SLOT_CHANGED", function()
	local main, off, ranged = Speeds()
	for _, bar in ipairs(bars) do
		Restart(bar, SpeedOf(bar.swingType, main, off, ranged))
	end
	ShowBars(main, off, ranged)
end)
ns.OnUnit("UNIT_ATTACK_SPEED", "player", function()
	local main, off, ranged = Speeds()
	for _, bar in ipairs(bars) do
		Rescale(bar, SpeedOf(bar.swingType, main, off, ranged))
	end
	ShowBars(main, off, ranged)
end)
ns.On("PLAYER_TARGET_CHANGED", function()
	for _, bar in ipairs(bars) do
		UpdateOut(bar)
		Paint(bar)
	end
end)
ns.On("PLAYER_SWING_RANGE_UPDATE", function(swingType, isInRange, checksRange)
	ns.core.SafeCall("swing bars", SwingRange, swingType, isInRange, checksRange)
end)
ns.On("PLAYER_REGEN_DISABLED", function()
	Update()
end)
ns.On("PLAYER_REGEN_ENABLED", function()
	for _, bar in ipairs(bars) do
		Clear(bar)
	end
	Update()
end)
ns.On("PLAYER_ENTERING_WORLD", function()
	Update()
end)
for _, key in ipairs({ MASTER, OFF, RANGE }) do
	ns.OnSettingChanged(key, Update)
end

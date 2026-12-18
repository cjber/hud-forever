---@type string, RFNamespace
local _, ns = ...

if ns.broken then
	return
end
local L = ns.L

-- One block for the whole HUD. The swing bars, the range strip and the threat bar each add a row, and the block
-- stacks the visible rows with their rims ROW_GAP apart and shrinks past the hidden ones. The block is ours: it is
-- not an Edit Mode system, and the game's own frames are only read.

-- The game's swing timers sit at UIParent's bottom centre. The modern Edit Mode preset anchors the Main Hand bar at
-- 450, the Off Hand bar at 425 and the Ranged bar at 400 from UIParent's bottom
-- (Blizzard_EditMode/Mainline/EditModePresetLayouts.lua:681-735), and before a player moves one they stack there
-- through BottomManagedFrameContainer (Blizzard_ManagedFrameSystem/Mainline/ManagedFrameSystem.xml:8 and
-- Shared/ManagedFrameSystem.xml:15). The block's bottom starts at the lowest of the three, 400, so it grows up into
-- the same band above the action bars.
local DEFAULT_Y = 400
-- The block is lighter than the game's timers, each 426 wide and 30 high at 100% (the preset's raw Width 213 and
-- Height 15 plus the sliders' minimums of 213 and 15, EditModeSettingDisplayInfo.lua:804-829), three of them about
-- 78 high. A hunter's two bars and range strip, with the 12-high band label, make a block 360 by about 61.
local DEFAULT_WIDTH = 360
local DEFAULT_SCALE = 100
local MIN_WIDTH, MAX_WIDTH = 240, 600
-- Every HUD bar's frame height, shared by the swing bars, the threat bar, the strip's segments and the unlocked
-- preview: a visible rim about 14 high, room for the game's small font as its own timers use it.
local BAR_HEIGHT = 18
-- The bar art leaves a transparent MARGIN above and below its visible rim, so rows overlap by those margins and the
-- rims sit ROW_GAP apart. A row that ends in text rather than bar art has no margin at its bottom.
local ROW_GAP = 2
local MARGIN = ns.Art.Margin(BAR_HEIGHT)
local GAP = ROW_GAP - 2 * MARGIN

ns.Feature({
	key = "hudUnlock",
	category = "HUD Forever",
	name = "Unlock",
	tooltip = "Shows a drag handle so you can move the HUD. Locking saves where you put it.",
	default = false,
})

ns.Feature({
	key = "hudWidth",
	category = "HUD Forever",
	name = "Width",
	tooltip = "The HUD block's width, from 240 to 600.",
	default = DEFAULT_WIDTH,
	kind = "number",
	min = MIN_WIDTH,
	max = MAX_WIDTH,
	step = 10,
})

ns.Feature({
	key = "hudScale",
	category = "HUD Forever",
	name = "Scale (%)",
	tooltip = "The HUD block's scale, from 50 to 200 percent.",
	default = DEFAULT_SCALE,
	kind = "number",
	min = 50,
	max = 200,
	step = 10,
})

local block = CreateFrame("Frame", nil, UIParent)
block:SetFrameStrata("MEDIUM")
block:SetFrameLevel(10)
block:SetWidth(DEFAULT_WIDTH)
block:SetClampedToScreen(true)
block:Hide()

-- The drag handle above the block, shown only while the settings page has the HUD unlocked.
local handle = CreateFrame("Frame", nil, block)
handle:SetSize(120, 16)
handle:SetPoint("BOTTOM", block, "TOP", 0, 2)
handle:EnableMouse(true)
handle:RegisterForDrag("LeftButton")
local handleText = handle:CreateFontString(nil, "OVERLAY")
handleText:SetFontObject(GameFontHighlightSmall)
handleText:SetAllPoints()
handleText:SetJustifyH("CENTER")
handleText:SetJustifyV("MIDDLE")
handleText:SetText(L["Drag to move"])
handle:Hide()

-- While unlocked with no row to show (out of combat, no target), the block keeps three bars' room on a dark track so
-- the player has something to drag.
local PREVIEW_HEIGHT = 3 * BAR_HEIGHT + 2 * GAP
local preview = block:CreateTexture(nil, "BACKGROUND")
preview:SetAllPoints()
preview:SetColorTexture(0.12, 0.12, 0.12, 0.8)
preview:Hide()

---@class RFHudRow
---@field key string
---@field frame Frame
---@field order number

---@class RFHUD
local HUD = {}
ns.HUD = HUD
HUD.Block = block
HUD.BAR_HEIGHT = BAR_HEIGHT

---@type RFHudRow[]
local rows = {}

-- A frame's anchor offsets are in its own scaled units, so the spot is kept in UIParent units and divided by the
-- block's scale when applied: a scale change grows the block in place instead of moving it.
local function ApplyPosition()
	block:ClearAllPoints()
	local scale = block:GetScale() or 1
	local saved = ns.db and ns.db.hudPosition
	if type(saved) == "table" and type(saved.point) == "string" then
		local x, y = (saved.x or 0) / scale, (saved.y or 0) / scale
		block:SetPoint(saved.point, UIParent, saved.relativePoint or saved.point, x, y)
	else
		block:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, DEFAULT_Y / scale)
	end
end

local function SavePosition()
	if not ns.db then
		return
	end
	local point, _, relativePoint, x, y = block:GetPoint(1)
	if type(point) == "string" then
		local scale = block:GetScale() or 1
		ns.db.hudPosition = {
			point = point,
			relativePoint = relativePoint,
			x = (x or 0) * scale,
			y = (y or 0) * scale,
		}
	end
end

-- Stack the visible rows from the block's top, their visible edges ROW_GAP apart, and size the block to them. A row
-- that hides frees its place, and the block hides with no rows left.
function HUD.Layout()
	local top = 0
	local any = false
	-- The transparent margin at the bottom of the row above.
	local above = 0
	for _, row in ipairs(rows) do
		local frame = row.frame
		if frame:IsShown() then
			if any then
				top = top + ROW_GAP - above - MARGIN
			end
			any = true
			frame:ClearAllPoints()
			frame:SetPoint("TOPLEFT", block, "TOPLEFT", 0, -top)
			frame:SetPoint("TOPRIGHT", block, "TOPRIGHT", 0, -top)
			top = top + (frame:GetHeight() or 0)
			above = row.endsInText and row.endsInText() and 0 or MARGIN
		end
	end
	local unlocked = block:IsMovable()
	preview:SetShown(unlocked and not any)
	if unlocked and not any then
		top = PREVIEW_HEIGHT
	end
	block:SetHeight(math.max(1, top))
	block:SetShown(any or unlocked)
end

-- Add a row to the block. `order` puts the bars first, then the range strip, then the threat bar. Show, hide and
-- resize the row and the block lays itself out again. Every row starts with bar art; `endsInText` says when its bottom
-- is a line of text instead.
---@param key string
---@param frame Frame
---@param order number
---@param endsInText (fun(): boolean)?
function HUD.Add(key, frame, order, endsInText)
	rows[#rows + 1] = { key = key, frame = frame, order = order, endsInText = endsInText }
	table.sort(rows, function(a, b)
		if a.order ~= b.order then
			return a.order < b.order
		end
		return a.key < b.key
	end)
	frame:HookScript("OnShow", HUD.Layout)
	frame:HookScript("OnHide", HUD.Layout)
	frame:HookScript("OnSizeChanged", HUD.Layout)
end

-- The frame of a registered row, for the specs and the simulator.
---@param key string
---@return Frame?
function HUD.Row(key)
	for _, row in ipairs(rows) do
		if row.key == key then
			return row.frame
		end
	end
end

-- Put the block back where it starts, and forget a saved drag. Reset is a placement change the player asked for, so
-- it is kept at once whether the HUD is locked or not.
function HUD.ResetPosition()
	if ns.db then
		ns.db.hudPosition = nil
	end
	ApplyPosition()
end

-- Show the drag handle and let the player move the block, or lock it and keep the spot it is in.
---@param unlocked boolean
function HUD.SetUnlocked(unlocked)
	local wasUnlocked = block:IsMovable()
	block:SetMovable(unlocked)
	handle:SetShown(unlocked)
	if wasUnlocked and not unlocked then
		SavePosition()
	end
	HUD.Layout()
end

-- Whether the game's swing timers are set to show, read the way the game decides it (SwingTimerMixin:ShouldBeShown,
-- Blizzard_SwingTimer/Blizzard_SwingTimer.lua:105-128): the showSwingTimer CVar on and a timer's Edit Mode
-- visibility not Hidden. Out of combat an In Combat timer is hidden but still set to show, so the frame's shown state
-- is not the answer. Read only: the block never shows, hides, moves or writes the game's timers, their CVar or their
-- Edit Mode setting.
---@return boolean
function HUD.GameTimersShown()
	if not (C_CVar and C_CVar.GetCVarBool and C_CVar.GetCVarBool("showSwingTimer")) then
		return false
	end
	local hidden = Enum.EditModeSwingTimerVisibility and Enum.EditModeSwingTimerVisibility.Hidden
	for _, name in ipairs({ "SwingTimerMainHandFrame", "SwingTimerOffHandFrame", "SwingTimerRangedFrame" }) do
		local frame = _G[name]
		if frame and frame.visibility ~= hidden then
			return true
		end
	end
	return false
end

handle:SetScript("OnDragStart", function()
	block:StartMoving()
end)
handle:SetScript("OnDragStop", function()
	block:StopMovingOrSizing()
	SavePosition()
end)

ns.Init(function()
	block:SetWidth((ns.db and ns.db.hudWidth) or DEFAULT_WIDTH)
	block:SetScale(((ns.db and ns.db.hudScale) or DEFAULT_SCALE) / 100)
	ApplyPosition()
	HUD.SetUnlocked(ns.db and ns.db.hudUnlock == true)
	HUD.Layout()
	ns.OnSettingChanged("hudUnlock", function(value)
		HUD.SetUnlocked(value == true)
	end)
	ns.OnSettingChanged("hudWidth", function()
		block:SetWidth(ns.db.hudWidth or DEFAULT_WIDTH)
		HUD.Layout()
	end)
	ns.OnSettingChanged("hudScale", function()
		block:SetScale((ns.db.hudScale or DEFAULT_SCALE) / 100)
		ApplyPosition()
		HUD.Layout()
	end)
end)

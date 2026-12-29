---@type string, RFNamespace
local _, ns = ...

if ns.broken then
	return
end
local L = ns.L

ns.Feature({
	key = "rangeStrip",
	category = "HUD Forever",
	name = "Range strip",
	tooltip = "Shows one spell for each range, shortest first. Each spell lights up when it can reach your target.",
	default = true,
})
ns.Feature({
	key = "rangeStripLabel",
	category = "HUD Forever",
	name = "Show band label",
	tooltip = "Shows the first spell on the strip that can reach your target.",
	default = true,
	parent = "rangeStrip",
})
ns.Feature({
	key = "rangeStripNames",
	category = "HUD Forever",
	name = "Show segment names",
	tooltip = "Each segment names its attack. Off, with the band label off too, the strip is bars only.",
	default = true,
	parent = "rangeStrip",
})

local HEIGHT, LABEL_HEIGHT = ns.HUD.BAR_HEIGHT, 12
local GAP = 2 - 2 * ns.Art.END_MARGIN
local INSET = 3 + ns.Art.END_MARGIN
-- Room for about five letters: a narrower segment's name says less than the bar alone.
local MIN_NAME_WIDTH = 30
local strip = CreateFrame("Frame", nil, ns.HUD.Block)
strip:Hide()
strip:SetHeight(HEIGHT)
local label = strip:CreateFontString(nil, "OVERLAY")
label:SetFontObject(GameFontNormalSmall)
label:SetJustifyH("CENTER")
label:SetWordWrap(false)
label:SetPoint("BOTTOMLEFT")
label:SetPoint("BOTTOMRIGHT")
label:SetHeight(LABEL_HEIGHT)
label:Hide()

local segments = {}
local visible = 0
local function Segment(index)
	if not segments[index] then
		local text = strip:CreateFontString(nil, "OVERLAY")
		text:SetFontObject(GameFontHighlightSmall)
		text:SetJustifyH("CENTER")
		text:SetWordWrap(false)
		local bar = ns.Art.Bar(strip)
		ns.Art.Tint(bar, 0.25, 0.75, 0.25)
		segments[index] = { text = text, bar = bar }
	end
	return segments[index]
end

local function Layout()
	local width = strip:GetWidth()
	if visible == 0 or not width or width <= 0 then
		return
	end
	local size = (width - (visible - 1) * GAP) / visible
	local names = ns.Active("rangeStripNames") and size - 2 * INSET >= MIN_NAME_WIDTH
	for index = 1, visible do
		local left = (index - 1) * (size + GAP)
		local segment = segments[index]
		ns.Art.Place(segment.bar, left, 0, size, HEIGHT, segment.inRange and 1 or 0)
		segment.text:SetShown(names)
		segment.text:ClearAllPoints()
		segment.text:SetPoint("TOPLEFT", strip, "TOPLEFT", left + INSET, 0)
		segment.text:SetPoint("BOTTOMRIGHT", strip, "TOPLEFT", left + size - INSET, -HEIGHT)
	end
end
-- Before HUD.Add, which hooks the same script to lay out the rows below.
strip:SetScript("OnSizeChanged", Layout)
ns.HUD.Add("rangeStrip", strip, 10, function()
	return label:IsShown()
end)

-- A failed range check means the spell cannot answer for this target. Only a
-- readable false may leave a named segment unlit.
local function Check(group)
	for _, spell in ipairs(group.spells) do
		local answer = ns.Readable(C_Spell.IsSpellInRange(spell.id, "target"))
		if answer ~= nil then
			return spell.name, answer
		end
	end
end

local ticker
local function Hide()
	if ticker then
		ticker:Cancel()
		ticker = nil
	end
	strip:Hide()
end

local ranges, lastNames, lastLabel
local function Update()
	if not ns.Active("rangeStrip") or not ns.Readable(UnitCanAttack("player", "target")) then
		Hide()
		return
	end
	ranges = ranges or ns.SpellRanges()
	local count, first = 0, nil
	local names = ns.Active("rangeStripNames")
	for _, group in ipairs(ranges) do
		local name, inRange = Check(group)
		if name then
			count = count + 1
			local segment = Segment(count)
			if segment.name ~= name then
				segment.name = name
				segment.text:SetText(name)
			end
			if segment.inRange ~= inRange then
				segment.inRange = inRange
				ns.Art.Progress(segment.bar, inRange and 1 or 0)
			end
			if count > visible then
				segment.bar.bg:Show()
			end
			if inRange and not first then
				first = name
			end
		end
	end
	for index = count + 1, visible do
		local segment = segments[index]
		segment.bar.bg:Hide()
		segment.bar.fill:Hide()
		segment.text:Hide()
		segment.inRange = nil
	end
	local changed = visible ~= count or names ~= lastNames
	visible, lastNames = count, names
	if count == 0 then
		Hide()
		return
	end
	local showLabel = ns.Active("rangeStripLabel")
	if showLabel ~= label:IsShown() then
		label:SetShown(showLabel)
		strip:SetHeight(HEIGHT + (showLabel and LABEL_HEIGHT or 0))
	end
	local title = first or L["Out of range"]
	if showLabel and title ~= lastLabel then
		lastLabel = title
		label:SetText(title)
		if first then
			label:SetTextColor(0.25, 0.75, 0.25)
		else
			label:SetTextColor(0.55, 0.55, 0.55)
		end
	end
	if not ticker then
		strip:Show()
		-- A hidden block prevents the first row from receiving OnShow.
		ns.HUD.Layout()
		ticker = C_Timer.NewTicker(0.2, Update)
	end
	if changed then
		Layout()
	end
end

local function Refresh()
	ranges = nil
	Update()
end

ns.Init(function()
	ns.OnSettingChanged("rangeStrip", Update)
	ns.OnSettingChanged("rangeStripLabel", Update)
	ns.OnSettingChanged("rangeStripNames", Update)
	ns.On("SPELLS_CHANGED", Refresh)
	ns.On("PLAYER_ENTERING_WORLD", Refresh)
	ns.On("COOLDOWN_VIEWER_SPELL_OVERRIDE_UPDATED", Refresh)
	ns.On("TRAIT_CONFIG_UPDATED", Refresh)
	ns.OnUnit("PLAYER_SPECIALIZATION_CHANGED", "player", Refresh)
	ns.On("PLAYER_TARGET_CHANGED", Update)
	ns.OnUnit("UNIT_FACTION", "target", Update)
	ns.OnUnit("UNIT_TARGETABLE_CHANGED", "target", Update)
	ns.On("PLAYER_REGEN_DISABLED", Update)
	ns.On("PLAYER_REGEN_ENABLED", Update)
	Update()
end)

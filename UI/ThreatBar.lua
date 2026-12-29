---@type string, RFNamespace
local _, ns = ...

if ns.broken then
	return
end
local L = ns.L

local KEY = "threatBar"
local BAR_HEIGHT = ns.HUD.BAR_HEIGHT
local TEXT_INSET = 4
-- The frame's atlas leaves a transparent margin before its visible rim: text starts past the rim, as the range strip's
-- names do.
local TEXT_EDGE = TEXT_INSET + ns.Art.END_MARGIN
local GREEN_R, GREEN_G, GREEN_B = 0.25, 0.75, 0.25
local ORANGE_R, ORANGE_G, ORANGE_B = 1, 0.5, 0
local GREY_R, GREY_G, GREY_B = 0.5, 0.5, 0.5
local WHITE_R, WHITE_G, WHITE_B = 1, 1, 1
local PULL_R = 80
-- How long the bar takes to move from one value to the next.
local EASE_SECONDS = 0.2

ns.Feature({
	key = KEY,
	category = "HUD Forever",
	name = "Threat bar",
	tooltip = "Your threat on your target while you are in combat with it. It shows your percentage, or Tanking at "
		.. "100 percent. When the game keeps threat secret, the bar shows a question mark.",
	retailTooltip = "Shows your threat as a percentage. The bar hides when the game keeps the numbers private.",
	default = false,
})

local frame = CreateFrame("Frame", nil, ns.HUD.Block)
frame:SetHeight(BAR_HEIGHT)
frame:Hide()
local art = ns.Art.Bar(frame)

local label = frame:CreateFontString(nil, "OVERLAY")
label:SetFontObject(GameFontHighlightSmall)
label:SetJustifyH("LEFT")
label:SetJustifyV("MIDDLE")
label:SetPoint("LEFT", frame, "LEFT", TEXT_EDGE, 0)

local time = frame:CreateFontString(nil, "OVERLAY")
time:SetFontObject(GameFontHighlightSmall)
time:SetJustifyH("RIGHT")
time:SetJustifyV("MIDDLE")
time:SetPoint("RIGHT", frame, "RIGHT", -TEXT_EDGE, 0)

-- The fraction the bar shows and the value it is moving to. A jump in threat eases over EASE_SECONDS so the bar
-- reads as a move rather than a snap, and the OnUpdate is cleared as soon as it arrives.
local shown, target = 0, 0

---@param owner Frame
---@param elapsed number
local function Step(owner, elapsed)
	local difference = target - shown
	local move = elapsed / EASE_SECONDS
	if math.abs(difference) <= move then
		shown = target
		owner:SetScript("OnUpdate", nil)
	else
		shown = shown + (difference > 0 and move or -move)
	end
	ns.Art.Progress(art, shown)
end

-- Draw the bar at `fraction` at once: where a new bar starts, and the empty bar a secret value shows.
---@param fraction number
local function Paint(fraction)
	shown, target = fraction, fraction
	frame:SetScript("OnUpdate", nil)
	ns.Art.Progress(art, fraction)
end

-- Ease the bar to `fraction`, leaving no OnUpdate behind once it arrives.
---@param fraction number
local function Ease(fraction)
	target = math.min(1, math.max(0, fraction))
	if shown == target then
		frame:SetScript("OnUpdate", nil)
		return
	end
	frame:SetScript("OnUpdate", Step)
end

-- Text is white over any fill, so it reads on the green and the orange alike, as the swing bars' text does; the grey
-- question mark keeps grey text.
---@param r number
---@param g number
---@param b number
local function Text(r, g, b)
	label:SetTextColor(r, g, b)
	time:SetTextColor(r, g, b)
end

-- The numeric and status queries have different restrictions for the same target.
---@return boolean
local function ValuesSecret()
	if ns.isRetail then
		return ns.Readable(C_Secrets.ShouldUnitThreatValuesBeSecret("player", "target")) ~= false
	end
	if not (C_Secrets and C_Secrets.ShouldUnitThreatValuesBeSecret) then
		return false
	end
	local ok, secret = pcall(C_Secrets.ShouldUnitThreatValuesBeSecret, "player", "target")
	return ok and ns.Readable(secret) == true
end

local function ReadThreat(isTanking, status, scaled)
	return ns.Readable(isTanking), ns.Readable(status), ns.Readable(scaled), ns.IsSecret(status)
end

-- Hide the bar with nothing to say, drawing the empty fill so the art and the recorded value agree.
local function Hide()
	Paint(0)
	frame:Hide()
	ns.HUD.Layout()
end

local function Update()
	if not ns.Active(KEY) or not ns.Readable(UnitExists("target")) then
		Hide()
		return
	end
	local secret = ValuesSecret()
	if ns.isRetail and secret then
		Hide()
		return
	end
	local isTanking, status, scaled, statusSecret = ReadThreat(UnitDetailedThreatSituation("player", "target"))
	if ns.isRetail and (isTanking == nil or status == nil or type(scaled) ~= "number") then
		Hide()
		return
	end
	-- A readable nil status is not on the target's threat list; the bar has nothing to show. A secret status still
	-- shows the bar, with a question mark.
	if status == nil and not statusSecret then
		Hide()
		return
	end
	frame:Show()
	ns.HUD.Layout()
	if statusSecret or secret or type(scaled) ~= "number" then
		label:SetText(L["Threat"])
		time:SetText(L["?"])
		ns.Art.Tint(art, GREY_R, GREY_G, GREY_B)
		Text(GREY_R, GREY_G, GREY_B)
		Paint(0)
		return
	end
	local tanking = isTanking == true
	local colour
	if tanking or scaled < PULL_R then
		colour = { GREEN_R, GREEN_G, GREEN_B }
	else
		colour = { ORANGE_R, ORANGE_G, ORANGE_B }
	end
	label:SetText(tanking and L["Tanking"] or L["Threat"])
	time:SetFormattedText("%.0f%%", scaled)
	ns.Art.Tint(art, colour[1], colour[2], colour[3])
	Text(WHITE_R, WHITE_G, WHITE_B)
	Ease(scaled / 100)
end

frame:SetScript("OnSizeChanged", function()
	local width = frame:GetWidth() or 0
	if width > 0 then
		ns.Art.Place(art, 0, 0, width, BAR_HEIGHT, shown)
		Update()
	end
end)

ns.HUD.Add(KEY, frame, 20)

ns.On("PLAYER_TARGET_CHANGED", Update)
ns.OnUnit("UNIT_THREAT_SITUATION_UPDATE", "player", Update)
ns.OnUnit("UNIT_THREAT_LIST_UPDATE", "target", Update)
ns.On("PLAYER_ENTERING_WORLD", Update)
ns.On("PLAYER_REGEN_ENABLED", Update)
if ns.isRetail then
	ns.On("PLAYER_REGEN_DISABLED", Update)
end
ns.OnSettingChanged(KEY, Update)
ns.Init(function()
	Update()
end)

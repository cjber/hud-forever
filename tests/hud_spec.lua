-- UI/HUD.lua: one block holds the rows, their rims 2 apart, collapsing hidden ones; its default spot is the
-- game's swing timers' bottom centre; width and scale are saved; Unlock shows a handle and a drag saves the spot;
-- Reset restores it.
local CHUNK = assert(loadfile("UI/HUD.lua"))

-- The rows overlap by the bar art's transparent margin above and below, so their rims sit 2 apart.
local function Margin(height)
	return height * (29 - 22) / 2 / 29
end
local GAP = 2 - 2 * Margin(18)
local UIParent = {}

local FontString = {}
function FontString:SetFontObject(font)
	self.font = font
end
function FontString:SetAllPoints()
	self.all = true
end
function FontString:SetJustifyH(justify)
	self.justifyH = justify
end
function FontString:SetJustifyV(justify)
	self.justifyV = justify
end
function FontString:SetText(value)
	self.string = value
end

local Frame = {}
function Frame:SetFrameStrata(strata)
	self.strata = strata
end
function Frame:SetFrameLevel(level)
	self.level = level
end
function Frame:SetWidth(width)
	self.width = width
end
function Frame:GetWidth()
	return self.width
end
function Frame:SetScale(scale)
	self.scale = scale
end
function Frame:GetScale()
	return self.scale
end
function Frame:SetClampedToScreen(value)
	self.clamped = value
end
function Frame:SetHeight(height)
	self.height = height
end
function Frame:GetHeight()
	return self.height
end
function Frame:SetShown(shown)
	if self.shown ~= shown then
		self.shown = shown
		local script = shown and self.scripts.OnShow or self.scripts.OnHide
		if script then
			script(self)
		end
	end
end
function Frame:Show()
	self:SetShown(true)
end
function Frame:Hide()
	self:SetShown(false)
end
function Frame:IsShown()
	return self.shown
end
function Frame:SetMovable(movable)
	self.movable = movable
end
function Frame:IsMovable()
	return self.movable
end
function Frame:SetPoint(point, relative, relativePoint, x, y)
	self.point = { point, relative, relativePoint, x, y }
end
function Frame:ClearAllPoints()
	self.point = nil
end
function Frame:GetPoint()
	local point = self.point
	return point[1], point[2], point[3], point[4], point[5]
end
function Frame:SetSize(width, height)
	self.width, self.height = width, height
end
function Frame:EnableMouse(enabled)
	self.mouse = enabled
end
function Frame:RegisterForDrag(button)
	self.drag = button
end
function Frame:SetScript(script, fn)
	self.scripts[script] = fn
end
function Frame:HookScript(script, fn)
	local old = self.scripts[script]
	self.scripts[script] = function(...)
		if old then
			old(...)
		end
		fn(...)
	end
end
function Frame:CreateFontString()
	local text = setmetatable({ points = {} }, { __index = FontString })
	self.fontStrings = self.fontStrings or {}
	table.insert(self.fontStrings, text)
	return text
end
local Texture = {}
function Texture:SetAllPoints()
	self.all = true
end
function Texture:SetColorTexture(r, g, b, a)
	self.colour = { r, g, b, a }
end
function Texture:SetShown(shown)
	self.shown = shown
end
function Texture:Hide()
	self.shown = false
end
function Frame:CreateTexture()
	local texture = setmetatable({ shown = true }, { __index = Texture })
	self.textures = self.textures or {}
	table.insert(self.textures, texture)
	return texture
end
function Frame.StartMoving() end
function Frame.StopMovingOrSizing() end

local frames = {}
local function frame()
	local created = setmetatable({ shown = true, scripts = {} }, { __index = Frame })
	frames[#frames + 1] = created
	return created
end

local features, settings = {}, {}
local db = { hudUnlock = false, hudWidth = 360, hudScale = 100 }
local ns = {
	L = setmetatable({}, {
		__index = function(_, key)
			return key
		end,
	}),
	Feature = function(feature)
		features[feature.key] = feature
	end,
	Init = function(fn)
		fn()
	end,
	OnSettingChanged = function(key, fn)
		settings[key] = fn
	end,
	db = db,
	Art = { Margin = Margin },
}
local env = {
	CreateFrame = frame,
	UIParent = UIParent,
	GameFontHighlightSmall = "GameFontHighlightSmall",
	SwingTimerMainHandFrame = nil,
	SwingTimerOffHandFrame = nil,
	SwingTimerRangedFrame = nil,
}
env._G = env
setfenv(CHUNK, setmetatable(env, { __index = _G }))("HUDForever", ns)
local HUD = ns.HUD

assert(features.hudUnlock.default == false, "Unlock starts off")
assert(features.hudWidth.default == 360 and features.hudWidth.kind == "number", "Width defaults to 360")
assert(features.hudWidth.min == 240 and features.hudWidth.max == 600, "the width slider runs 240 to 600")
assert(features.hudScale.default == 100 and features.hudScale.min == 50 and features.hudScale.max == 200)
assert(HUD.Block == frames[1] and frames[2].width == 120, "the block and its drag handle")

-- The default spot: the lowest of the game's three timer anchors, 400 from UIParent's bottom.
assert(HUD.Block.width == 360, "the default width")
assert(HUD.BAR_HEIGHT == 18, "one 18-high bar shared by the swing bars, the threat bar, the strip and the preview")
assert(HUD.Block.scale == 1, "the default scale")
local point = HUD.Block.point
assert(point[1] == "BOTTOM" and point[2] == UIParent and point[3] == "BOTTOM" and point[5] == 400)

-- Rows stack from the top with their rims 2 apart, overlapping by the art's margins, and a hidden row frees its place.
local a, b, c = frame(), frame(), frame()
for _, row in ipairs({ a, b, c }) do
	row:SetHeight(15)
	row:Hide()
end
HUD.Add("a", a, 1)
HUD.Add("b", b, 2)
HUD.Add("c", c, 3)
a:Show()
c:Show()
assert(a.point[5] == 0 and c.point[5] == -(15 + GAP), "the visible rows overlap by the art's margins")
assert(HUD.Block.height == 15 + GAP + 15, "the block is as tall as its visible rows")
assert(HUD.Block.shown, "the block shows with a row")
b:Show()
assert(b.point[5] == -(15 + GAP) and c.point[5] == -2 * (15 + GAP), "a shown row reflows the rest")
assert(HUD.Block.height == 3 * 15 + 2 * GAP, "the block grows")
a:Hide()
assert(b.point[5] == 0 and c.point[5] == -(15 + GAP), "hiding the first row collapses it")
b:Hide()
c:Hide()
assert(not HUD.Block.shown, "no rows, no block")

-- A row that ends in text keeps no margin at its bottom, so the next rim sits 2 below the text's box.
local labelled, after = frame(), frame()
local endsInText = true
labelled:SetHeight(30)
after:SetHeight(15)
labelled:Hide()
after:Hide()
HUD.Add("labelled", labelled, 4, function()
	return endsInText
end)
HUD.Add("after", after, 5)
labelled:Show()
after:Show()
assert(math.abs(after.point[5] + (30 + 2 - Margin(18))) < 1e-9, "the next rim sits 2 below the text")
endsInText = false
HUD.Layout()
assert(math.abs(after.point[5] + (30 + GAP)) < 1e-9, "without the text the rows overlap as bars do")
labelled:Hide()
after:Hide()

-- Width and scale sliders apply at once.
db.hudWidth = 360
settings.hudWidth()
assert(HUD.Block.width == 360, "the width slider resizes the block")
db.hudScale = 150
settings.hudScale()
assert(HUD.Block.scale == 1.5, "the scale slider scales the block")

-- Unlock shows the drag handle and, with no row shown, a three-bar preview to drag; a drag saves the spot, and so
-- does locking.
local handle = frames[2]
local preview = HUD.Block.textures[1]
assert(not handle.shown, "the handle is hidden while locked")
HUD.SetUnlocked(true)
assert(HUD.Block.movable and handle.shown, "unlocked, the block moves and the handle shows")
assert(
	HUD.Block.shown and preview.shown and HUD.Block.height == 3 * HUD.BAR_HEIGHT + 2 * GAP,
	"unlocked with no rows, the preview shows"
)
HUD.Block.point = { "LEFT", UIParent, "LEFT", 7, 8 }
handle.scripts.OnDragStop(handle)
assert(db.hudPosition and db.hudPosition.point == "LEFT" and db.hudPosition.x == 7 * 1.5, "a drag saves the spot")
HUD.Block.point = { "CENTER", UIParent, "CENTER", 40, -20 }
HUD.SetUnlocked(false)
assert(not HUD.Block.movable and not handle.shown, "locked again")
assert(not HUD.Block.shown and not preview.shown, "locked with no rows, no block")
assert(
	db.hudPosition
		and db.hudPosition.point == "CENTER"
		and db.hudPosition.x == 40 * 1.5
		and db.hudPosition.y == -20 * 1.5,
	"locking saves the spot"
)

-- Reset forgets the saved spot and returns to the default one at once.
HUD.ResetPosition()
assert(db.hudPosition == nil, "the saved spot is forgotten")
point = HUD.Block.point
assert(
	point[1] == "BOTTOM" and point[3] == "BOTTOM" and point[4] == 0 and point[5] == 400 / 1.5,
	"back to the default, 400 up in UIParent units"
)

-- A saved spot and unlocked state are restored on the next login.
local secondFrames = {}
local function secondFrame()
	local created = setmetatable({ shown = true, scripts = {} }, { __index = Frame })
	secondFrames[#secondFrames + 1] = created
	return created
end
local secondDb = {
	hudUnlock = true,
	hudWidth = 300,
	hudScale = 80,
	hudPosition = { point = "TOPLEFT", relativePoint = "TOPLEFT", x = 12, y = -34 },
}
local secondNs = {
	L = ns.L,
	Feature = function() end,
	Init = function(fn)
		fn()
	end,
	OnSettingChanged = function() end,
	db = secondDb,
	Art = { Margin = Margin },
}
local secondEnv = {
	CreateFrame = secondFrame,
	UIParent = UIParent,
	GameFontHighlightSmall = "GameFontHighlightSmall",
}
secondEnv._G = secondEnv
setfenv(CHUNK, setmetatable(secondEnv, { __index = _G }))("HUDForever", secondNs)
local Second = secondNs.HUD
assert(Second.Block.width == 300 and Second.Block.scale == 0.8, "the saved width and scale")
assert(
	Second.Block.point[1] == "TOPLEFT" and Second.Block.point[4] == 12 / 0.8 and Second.Block.point[5] == -34 / 0.8,
	"the saved spot, in UIParent units divided by the block's scale"
)
assert(Second.Block.movable and secondFrames[2].shown, "the saved unlocked state")

-- The game's timers count as on while the showSwingTimer CVar is on and a timer's Edit Mode visibility is not Hidden,
-- in or out of combat. They are read, never written.
local HIDDEN, IN_COMBAT = 2, 1
local cvar = true
secondEnv.Enum = { EditModeSwingTimerVisibility = { Always = 0, InCombat = IN_COMBAT, Hidden = HIDDEN } }
secondEnv.C_CVar = {
	GetCVarBool = function(name)
		assert(name == "showSwingTimer")
		return cvar
	end,
}
local main = { visibility = HIDDEN }
secondEnv.SwingTimerMainHandFrame = main
assert(not secondNs.HUD.GameTimersShown(), "a Hidden game timer")
main.visibility = IN_COMBAT
assert(secondNs.HUD.GameTimersShown(), "an In Combat timer counts out of combat")
cvar = false
assert(not secondNs.HUD.GameTimersShown(), "the CVar off hides them all")
cvar = true
main.visibility = HIDDEN
secondEnv.SwingTimerRangedFrame = { visibility = IN_COMBAT }
assert(secondNs.HUD.GameTimersShown(), "any sibling set to show")

print("hud: ok")

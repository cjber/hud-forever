-- UI/ThreatBar.lua: the player's threat on the target, off by default, green below 80 percent, orange from 80,
-- Tanking at 100, and a grey empty bar with a question mark when the client keeps the values secret.
local SECRET = assert(loadfile("Core/Secret.lua"))
local CHUNK = assert(loadfile("UI/ThreatBar.lua"))

local Widget = {}
function Widget:Show()
	self.shown = true
end
function Widget:Hide()
	self.shown = false
end
function Widget:IsShown()
	return self.shown
end
function Widget:SetShown(shown)
	self.shown = shown
end
function Widget:SetPoint(point, relative, relativePoint, x, y)
	table.insert(self.points, { point, relative, relativePoint, x, y })
end
function Widget:ClearAllPoints()
	self.points = {}
end
function Widget:SetText(value)
	self.string = value
end
function Widget:SetFormattedText(format, ...)
	self.string = string.format(format, ...)
end
function Widget:SetTextColor(r, g, b)
	self.colour = { r, g, b }
end
function Widget:SetFontObject(font)
	self.font = font
end
function Widget:SetJustifyH(justify)
	self.justifyH = justify
end
function Widget:SetJustifyV(justify)
	self.justifyV = justify
end

local Texture = setmetatable({}, { __index = Widget })
function Texture:SetColorTexture(r, g, b, a)
	self.colour = { r, g, b, a }
end
function Texture:SetAtlas(atlas)
	self.atlas = atlas
end
function Texture:SetVertexColor(r, g, b, a)
	self.vertex = { r, g, b, a }
end
function Texture:SetSize(width, height)
	self.width, self.height = width, height
end
function Texture:SetWidth(width)
	self.width = width
end
function Texture:SetHeight(height)
	self.height = height
end

local FontString = setmetatable({}, { __index = Widget })

local frame
local db = { threatBar = false }
local target = true
local secret = false
local threat = { false, 0, 45 }
local handlers, settings = {}, {}
local SECRET_DATA = {}

local feature, row
local function progress(bar, fraction)
	bar.fraction = fraction
	bar.fill:SetShown(fraction > 0)
end
local ns = {
	L = setmetatable({}, {
		__index = function(_, key)
			return key
		end,
	}),
	Feature = function(value)
		feature = value
	end,
	On = function(event, fn)
		handlers[event] = fn
	end,
	OnUnit = function(event, unit, fn)
		handlers[event] = function(fired, ...)
			if fired == unit then
				fn(fired, ...)
			end
		end
	end,
	Init = function(fn)
		fn()
	end,
	Active = function(key)
		return db[key] == true
	end,
	OnSettingChanged = function(key, fn)
		settings[key] = fn
	end,
	HUD = {
		Block = {},
		BAR_HEIGHT = 18,
		Layout = function() end,
		Add = function(key, element, order)
			row = { key = key, frame = element, order = order }
		end,
	},
	Art = {
		-- UI/Art.lua: the frame's ends keep a 3.5-wide transparent margin at any height.
		END_MARGIN = 3.5,
		Bar = function(parent)
			local bar = { bg = parent:CreateTexture(), fill = parent:CreateTexture() }
			parent.art = bar
			return bar
		end,
		Place = function(bar, _left, _top, width, height, fraction)
			bar.width, bar.height = width, height
			progress(bar, fraction or 1)
		end,
		Progress = progress,
		Tint = function(bar, r, g, b, a)
			bar.tint = { r, g, b, a }
		end,
	},
}

frame = {
	shown = true,
	width = 260,
	scripts = {},
	textures = {},
	fontStrings = {},
	points = {},
}
function frame:SetHeight(height)
	self.height = height
end
function frame:GetHeight()
	return self.height
end
function frame:GetWidth()
	return self.width
end
function frame:SetScript(script, fn)
	self.scripts[script] = fn
end
function frame:CreateTexture()
	local texture = setmetatable({ shown = true, points = {} }, { __index = Texture })
	table.insert(self.textures, texture)
	return texture
end
function frame:CreateFontString()
	local text = setmetatable({ shown = true, points = {} }, { __index = FontString })
	table.insert(self.fontStrings, text)
	return text
end
setmetatable(frame, { __index = Widget })

local env = {
	Enum = { PlayerSwingType = { MainHand = 0 } },
	UnitExists = function(unit)
		assert(unit == "target")
		return target
	end,
	UnitDetailedThreatSituation = function(unit, mob)
		assert(unit == "player" and mob == "target")
		return threat[1], threat[2], threat[3]
	end,
	C_Secrets = {
		ShouldUnitThreatValuesBeSecret = function(unit, mob)
			assert(unit == "player" and mob == "target")
			return secret
		end,
	},
	GameFontHighlightSmall = "GameFontHighlightSmall",
	CreateFrame = function()
		return frame
	end,
}
env._G = env
setmetatable(env, { __index = _G })
local secretEnv = setmetatable({
	canaccessvalue = function(value)
		return value ~= SECRET_DATA
	end,
}, { __index = env })
setfenv(SECRET, secretEnv)("HUDForever", ns)
setfenv(CHUNK, env)("HUDForever", ns)

assert(feature.key == "threatBar" and feature.default == false, "the threat bar is off by default")
assert(feature.category == "HUD Forever", "on the HUD Forever page")
assert(row.key == "threatBar" and row.order == 20, "after the range strip")
assert(not frame.shown, "nothing shows before a target")

-- Drive the bar's easing OnUpdate by hand, as the client runs it every frame until the bar arrives.
local function Ease()
	local elapsed = 0
	while frame.scripts.OnUpdate and elapsed < 1 do
		frame.scripts.OnUpdate(frame, 0.05)
		elapsed = elapsed + 0.05
	end
end

local label, time = frame.fontStrings[1], frame.fontStrings[2]
local function update()
	handlers.PLAYER_TARGET_CHANGED()
end

-- Text is white over any fill; the grey question mark keeps grey text, as the swing bars' text does.
local function White(colour)
	return colour[1] == 1 and colour[2] == 1 and colour[3] == 1
end

-- The label and value start TEXT_INSET past the bar art's visible end: TEXT_INSET plus Art.END_MARGIN, as the range
-- strip's names do.
local TEXT_EDGE = 4 + 3.5
assert(math.abs(label.points[1][4] - TEXT_EDGE) < 1e-9, "the label sits clear of the rim")
assert(math.abs(time.points[1][4] + TEXT_EDGE) < 1e-9, "the value sits clear of the rim")

-- The bar is off, so even with a target it stays hidden.
target = true
update()
assert(not frame.shown, "off by default")

db.threatBar = true
update()
assert(frame.shown, "on, it shows with a target you have threat on")
assert(label.string == "Threat" and time.string == "45%", "Threat with its percentage")
assert(frame.art.tint[1] == 0.25 and frame.art.tint[2] == 0.75, "green below 80 percent")
assert(White(label.colour) and White(time.colour), "white text on the green fill")
assert(frame.scripts.OnUpdate, "a new value eases from where the bar was")
frame.scripts.OnUpdate(frame, 0.05)
assert(math.abs(frame.art.fraction - 0.25) < 1e-9, "a fifth of the way in 0.05 s")
Ease()
assert(math.abs(frame.art.fraction - 0.45) < 1e-9, "the fill shows 45 percent")
assert(frame.scripts.OnUpdate == nil, "the easing stops when it arrives")

-- 80 percent turns the fill orange.
threat = { false, 2, 80 }
update()
assert(frame.art.tint[1] == 1 and frame.art.tint[2] == 0.5, "orange from 80 percent")
assert(White(label.colour) and White(time.colour), "white text on the orange fill")
assert(label.string == "Threat" and time.string == "80%")
Ease()
assert(math.abs(frame.art.fraction - 0.8) < 1e-9, "the fill moves to 80 percent")

-- A target at 0 percent after one at 80: the last target's fill must not stay on screen.
target = false
update()
assert(not frame.shown, "no target, no bar")
target = true
threat = { false, 2, 0 }
update()
assert(time.string == "0%", "a target at 0 percent shows")
assert(frame.art.fraction == 0 and not frame.art.fill.shown, "the fill is empty, not the last target's")

-- Tanking at 100 percent: green and named Tanking.
threat = { true, 3, 100 }
update()
assert(label.string == "Tanking" and time.string == "100%", "Tanking at 100 percent")
Ease()
assert(frame.art.tint[2] == 0.75 and frame.art.fraction == 1, "full green fill")
assert(White(label.colour) and White(time.colour), "white text on the tanking fill")

-- A boss the client keeps secret: a grey empty bar and a question mark.
secret = true
threat = { false, 1, 12 }
update()
assert(label.string == "Threat" and time.string == "?", "a question mark when the values are secret")
assert(frame.art.tint[1] == 0.5 and frame.art.tint[2] == 0.5, "a grey fill")
assert(label.colour[1] == 0.5 and label.colour[2] == 0.5, "grey text for the question mark")
assert(time.colour[1] == 0.5 and time.colour[2] == 0.5, "a grey question mark")
assert(frame.art.fraction == 0, "an empty fill")
assert(not frame.art.fill.shown, "no fill drawn")
assert(frame.scripts.OnUpdate == nil, "a secret value is no value to ease to")

-- A secret value itself, even without the predicate, is the same.
secret = false
threat = { false, 1, SECRET_DATA }
update()
assert(time.string == "?" and not frame.art.fill.shown, "an unreadable value is secret too")

-- A secret status still shows the bar, with a question mark, rather than hiding it.
threat = { SECRET_DATA, SECRET_DATA, SECRET_DATA }
update()
assert(frame.shown and time.string == "?", "a secret status shows the question mark")

-- Not on the threat list: nothing to show.
threat = { nil, nil, nil }
update()
assert(not frame.shown, "no bar without threat on the target")

-- No target: nothing to show.
threat = { false, 0, 10 }
target = false
update()
assert(not frame.shown, "no bar without a target")

-- Threat events and the setting refresh it.
target = true
threat = { false, 0, 10 }
handlers.UNIT_THREAT_SITUATION_UPDATE("player")
assert(frame.shown and time.string == "10%", "a threat event refreshes the bar")
handlers.UNIT_THREAT_LIST_UPDATE("target")
assert(frame.shown, "the target's threat list refreshes it too")
db.threatBar = false
settings.threatBar()
assert(not frame.shown, "switching it off hides it")

-- A private answer can replace a visible, still animating bar.
ns.isRetail = true
db.threatBar = true
threat = { false, 1, 83, 92 }
update()
assert(frame.shown and time.string == "83%" and frame.scripts.OnUpdate)
local detailed = env.UnitDetailedThreatSituation
env.UnitDetailedThreatSituation = error
secret = true
update()
assert(not frame.shown and not frame.scripts.OnUpdate and not frame.art.fill.shown)
secret = SECRET_DATA
update()
assert(not frame.shown, "a private predicate cannot grant access")
secret = false
env.UnitDetailedThreatSituation = detailed
for index = 1, 3 do
	threat = { false, 1, 83 }
	threat[index] = SECRET_DATA
	update()
	assert(not frame.shown and not frame.scripts.OnUpdate, "a private field hides Retail threat")
end
threat = { true, 3, 100 }
update()
assert(frame.shown and label.string == "Tanking" and time.string == "100%")
print("threatbar: Forever question mark, Retail hides and restores private threat")

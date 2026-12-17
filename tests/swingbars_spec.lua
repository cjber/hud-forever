-- UI/SwingBars.lua: a bar per swing type, driven by PLAYER_SWING, restarted at the equipped speed on a weapon swap,
-- rescaled on UNIT_ATTACK_SPEED, grey with red text out of range, and shown in combat only. Its range check is asked
-- of the shared UI/RangeCheck.lua.
local SECRET = assert(loadfile("Core/Secret.lua"))
local CHUNK = assert(loadfile("UI/SwingBars.lua"))
-- A speed the client keeps secret, as in some instanced fights.
local SECRET_SPEED = {}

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
function Widget:ClearAllPoints()
	self.points = {}
end
function Widget:SetPoint(point, relative, relativePoint, x, y)
	table.insert(self.points, { point, relative, relativePoint, x, y })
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

local Frame = setmetatable({}, { __index = Widget })
function Frame:SetHeight(height)
	self.height = height
end
function Frame:GetHeight()
	return self.height
end
function Frame:GetWidth()
	return self.width
end
function Frame:SetScript(script, fn)
	self.scripts[script] = fn
end
function Frame:CreateTexture()
	local texture = setmetatable({ shown = true, points = {} }, { __index = Texture })
	table.insert(self.textures, texture)
	return texture
end
function Frame:CreateFontString()
	local text = setmetatable({ shown = true, points = {} }, { __index = FontString })
	table.insert(self.fontStrings, text)
	return text
end

local function Load(class, speeds)
	local features, handlers, settings, wants, rows = {}, {}, {}, {}, {}
	local db = { swingMainHand = true, swingOffHand = true, swingRanged = true }
	local now, combat = 100, false
	local range = {}

	local function frame()
		return setmetatable({
			shown = true,
			width = 320,
			scripts = {},
			textures = {},
			fontStrings = {},
		}, { __index = Frame })
	end

	local ns = {
		L = setmetatable({}, {
			__index = function(_, key)
				return key
			end,
		}),
		Feature = function(feature)
			features[feature.key] = feature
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
		core = {
			SafeCall = function(_, fn, ...)
				return fn(...)
			end,
		},
		HUD = {
			Block = {},
			BAR_HEIGHT = 24,
			Layout = function() end,
			Add = function(key, row, order)
				rows[#rows + 1] = { key = key, frame = row, order = order }
			end,
		},
		RangeCheck = {
			Want = function(holder, swingType, wanted)
				wants[#wants + 1] = { holder = holder, swingType = swingType, wanted = wanted }
			end,
		},
	}
	ns.Art = {
		-- UI/Art.lua: the transparent margin the frame's atlas leaves around its visible rim.
		Margin = function(height)
			return height * (29 - 22) / 2 / 29
		end,
		Bar = function(parent)
			local bar = {
				parent = parent,
				edge = parent:CreateTexture(),
				track = parent:CreateTexture(),
				fill = parent:CreateTexture(),
			}
			parent.art = bar
			return bar
		end,
		Place = function(bar, left, top, width, height, fraction)
			bar.left, bar.top, bar.width, bar.height = left, top, width, height
			ns.Art.Progress(bar, fraction or 1)
		end,
		Progress = function(bar, fraction)
			bar.fraction = fraction
			bar.fill:SetShown(fraction > 0)
		end,
		Tint = function(bar, r, g, b, a)
			bar.tint = { r, g, b, a }
		end,
	}

	local env = {
		Enum = { PlayerSwingType = { MainHand = 0, OffHand = 1, Ranged = 2 } },
		UnitClassBase = function()
			return class
		end,
		UnitAttackSpeed = function(unit)
			assert(unit == "player")
			return speeds[1], speeds[2], speeds[3]
		end,
		UnitAffectingCombat = function(unit)
			assert(unit == "player")
			return combat
		end,
		GetTime = function()
			return now
		end,
		C_SwingTimer = {
			IsTargetWithinSwingRange = function(swingType)
				return range[swingType]
			end,
		},
		GameFontHighlightSmall = "GameFontHighlightSmall",
		CreateFrame = function()
			return frame()
		end,
	}
	env._G = env
	setmetatable(env, { __index = _G })
	local secretEnv = setmetatable({
		canaccessvalue = function(value)
			return value ~= SECRET_SPEED
		end,
	}, { __index = env })
	setfenv(SECRET, secretEnv)("HUDForever", ns)
	setfenv(CHUNK, env)("HUDForever", ns)

	local function bar(key)
		for _, row in ipairs(rows) do
			if row.key == key then
				return row.frame
			end
		end
	end
	return {
		features = features,
		handlers = handlers,
		settings = settings,
		wants = wants,
		rows = rows,
		bar = bar,
		db = db,
		setNow = function(value)
			now = value
		end,
		setCombat = function(value)
			combat = value
		end,
		setSpeed = function(index, value)
			speeds[index] = value
		end,
		setRange = function(swingType, value)
			range[swingType] = value
		end,
	}
end

local warrior = Load("WARRIOR", { 2.6, 1.5, nil })
assert(warrior.features.swingMainHand.default == true, "main hand on by default")
assert(warrior.features.swingOffHand.default == true, "off hand on by default")
assert(warrior.features.swingRanged.default == true, "ranged on by default")
assert(warrior.features.swingMainHand.category == "HUD Forever", "on the HUD Forever page")
local function orderOf(harness, key)
	for _, row in ipairs(harness.rows) do
		if row.key == key then
			return row.order
		end
	end
end
assert(orderOf(warrior, "swingMainHand") == 1, "main hand first")
assert(orderOf(warrior, "swingOffHand") == 2, "then off hand")
assert(orderOf(warrior, "swingRanged") == 3, "then ranged")

local main = warrior.bar("swingMainHand")
local off = warrior.bar("swingOffHand")
local ranged = warrior.bar("swingRanged")
assert(main.height == 24, "a bar is 24 high")
assert(main.fontStrings[1].string == "Main Hand", "the label sits left")
assert(main.fontStrings[1].justifyH == "LEFT", "left aligned")
assert(main.fontStrings[2].justifyH == "RIGHT", "the time sits right")
-- The label and time start TEXT_INSET past the bar art's visible rim: TEXT_INSET plus Art.Margin(24), as the range
-- strip adds its own margin.
local TEXT_EDGE = 4 + 24 * 7 / 58
assert(math.abs(main.fontStrings[1].points[1][4] - TEXT_EDGE) < 1e-9, "the label sits clear of the rim")
assert(math.abs(main.fontStrings[2].points[1][4] + TEXT_EDGE) < 1e-9, "the time sits clear of the rim")

-- The bars count down on their own OnUpdate, which the client runs every frame while a bar shows with a swing.
local function Draw(harness)
	for _, row in ipairs(harness.rows) do
		local update = row.frame.scripts.OnUpdate
		if update then
			update(row.frame, 0.1)
		end
	end
end

-- Shown in combat only: the off hand with its weapon, ranged without one hidden.
assert(not main.shown and not off.shown and not ranged.shown, "nothing shows out of combat")
warrior.setCombat(true)
warrior.handlers.PLAYER_REGEN_DISABLED()
assert(main.shown and off.shown and not ranged.shown, "in combat, the weapons you have")
local function wants(h, holder, value)
	for _, call in ipairs(h.wants) do
		if call.holder == holder and call.wanted == value then
			return true
		end
	end
	return false
end
assert(wants(warrior, "swing0", true), "main hand wants its range check")
assert(main.scripts.OnUpdate == nil and off.scripts.OnUpdate == nil, "a shown bar with no swing has no OnUpdate")
assert(ranged.scripts.OnUpdate == nil, "a hidden bar has no OnUpdate")

-- A swing starts at its full duration and counts down.
warrior.setNow(100)
warrior.handlers.PLAYER_SWING(2.6, 0)
assert(main.scripts.OnUpdate, "a swing starts the countdown")
assert(main.fontStrings[2].string == "2.6", "the time shows the swing's duration")
assert(main.art.fraction < 0.001, "the fill starts empty")
warrior.setNow(101.3)
Draw(warrior)
assert(main.fontStrings[2].string == "1.3", "the time counts down")
assert(math.abs(main.art.fraction - 0.5) < 1e-9, "the fill follows the swing")

-- A haste change rescales the time left by new speed over old.
warrior.setSpeed(1, 2)
warrior.setNow(101.3)
warrior.handlers.UNIT_ATTACK_SPEED("player")
assert(math.abs(tonumber(main.fontStrings[2].string) - 1.0) < 0.05, "the remainder is rescaled by new over old")
warrior.setNow(102.0)
Draw(warrior)
assert(tonumber(main.fontStrings[2].string) < 0.7, "the rescaled bar keeps counting")

-- A weapon swap restarts a running swing at the equipped speed.
warrior.setSpeed(1, 2.6)
warrior.setNow(100)
warrior.handlers.PLAYER_SWING(2.6, 0)
warrior.setNow(101)
warrior.setSpeed(1, 1.8)
warrior.handlers.WEAPON_SLOT_CHANGED()
assert(math.abs(tonumber(main.fontStrings[2].string) - 1.8) < 0.05, "the swap restarts at the new speed")
assert(main.art.fraction < 0.001, "from the start")

-- A secret speed is no answer: the bars stay up and a running swing keeps its time.
warrior.setNow(101)
warrior.setSpeed(1, SECRET_SPEED)
warrior.setSpeed(2, SECRET_SPEED)
warrior.handlers.UNIT_ATTACK_SPEED("player")
warrior.handlers.WEAPON_SLOT_CHANGED()
warrior.setNow(101.5)
Draw(warrior)
assert(main.shown and off.shown, "a secret speed keeps the bars")
assert(math.abs(tonumber(main.fontStrings[2].string) - 1.3) < 0.05, "no rescale or restart on a secret speed")
warrior.setSpeed(1, 1.8)
warrior.setSpeed(2, 1.5)

-- Out of range: a grey fill and red text. Nil is no answer, never out of range.
warrior.setRange(0, false)
warrior.handlers.PLAYER_TARGET_CHANGED()
assert(main.art.tint[1] == 0.4 and main.art.tint[2] == 0.4, "a grey fill out of range")
assert(main.fontStrings[1].colour[1] == 1 and main.fontStrings[1].colour[2] == 0.3, "red label text")
assert(main.fontStrings[2].colour[2] == 0.3, "red time text")
warrior.setRange(0, nil)
warrior.handlers.PLAYER_TARGET_CHANGED()
assert(main.art.tint[1] == 0.85 and main.fontStrings[1].colour[1] == 1, "nil is not out of range")

-- The range event carries the answer too.
warrior.handlers.PLAYER_SWING_RANGE_UPDATE(0, false, true)
assert(main.art.tint[1] == 0.4, "the range event greys the bar")
warrior.handlers.PLAYER_SWING_RANGE_UPDATE(0, true, true)
assert(main.art.tint[1] == 0.85, "in range restores the tint")

-- A swing that runs out stops at 0.0 with an empty bar, and its OnUpdate stops with it.
warrior.setNow(200)
warrior.handlers.PLAYER_SWING(1, 0)
warrior.setNow(202)
Draw(warrior)
assert(main.fontStrings[2].string == "0.0" and main.art.fraction == 0, "the bar ends at 0.0")
assert(main.scripts.OnUpdate == nil, "the countdown stops when the swing ends")

-- The next swing starts the countdown again.
warrior.setNow(210)
warrior.handlers.PLAYER_SWING(1, 0)
assert(main.scripts.OnUpdate, "the next swing counts down again")

-- A toggle hides its own bar and gives its range check back.
warrior.db.swingMainHand = false
warrior.settings.swingMainHand()
assert(not main.shown, "the main hand bar is off")
assert(wants(warrior, "swing0", false), "the check is given back")
assert(main.scripts.OnUpdate == nil and off.scripts.OnUpdate == nil, "an off bar stops counting down")
warrior.db.swingMainHand = true
warrior.settings.swingMainHand()
assert(main.shown and main.scripts.OnUpdate, "back on, and counting down again")

-- Combat ends: every bar hides, the running swings are cleared, and no OnUpdate is left running.
warrior.setCombat(false)
warrior.handlers.PLAYER_REGEN_ENABLED()
assert(not main.shown and not off.shown, "out of combat, no bars")
assert(main.fontStrings[2].string == "0.0", "the swings are cleared")
assert(main.scripts.OnUpdate == nil and off.scripts.OnUpdate == nil, "the OnUpdates are removed")

-- A hunter gets Ranged on top, then Main Hand; no off hand without a weapon.
local hunter = Load("HUNTER", { 2.6, nil, 2.9 })
assert(orderOf(hunter, "swingRanged") == 1, "the hunter's ranged bar is on top")
assert(orderOf(hunter, "swingMainHand") == 2, "then main hand")
assert(orderOf(hunter, "swingOffHand") == 3, "off hand last")
hunter.setCombat(true)
hunter.handlers.PLAYER_REGEN_DISABLED()
assert(hunter.bar("swingRanged").shown and hunter.bar("swingMainHand").shown, "ranged and main hand show")
assert(not hunter.bar("swingOffHand").shown, "no off hand without a weapon")
hunter.handlers.PLAYER_SWING(2.9, 2)
assert(hunter.bar("swingRanged").fontStrings[2].string == "2.9", "the ranged swing is caught")

print("swingbars: ok")

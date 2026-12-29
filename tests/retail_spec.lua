-- Read the actual load lists in the checkout and in the packaged addon.
local loader = dofile("tools/forever_sim/loader.lua")
local file = assert(io.open("HUDForever.toc"))
local source = file:read("*a")
file:close()
local function Files(flavor)
	local toc = loader.parseToc(source, flavor)
	assert(toc.metadata.Interface == "16001, 120107", "one TOC for both games")
	local files = {}
	for index, path in ipairs(toc.files) do
		files[path] = index
	end
	return files
end
local retail, forever = Files("retail"), Files("forever")
assert(retail["Core/Retail.lua"] < retail["Core/Core.lua"] and not forever["Core/Retail.lua"])
assert(retail["UI/RetailRangeStrip.lua"] and not forever["UI/RetailRangeStrip.lua"])
for _, path in ipairs({ "UI/RangeStrip.lua", "UI/RangeCheck.lua", "UI/SwingBars.lua" }) do
	assert(forever[path] and not retail[path], path)
end
for _, path in ipairs({ "UI/HUD.lua", "UI/ThreatBar.lua", "UI/PullWarning.lua", "UI/Settings.lua" }) do
	assert(forever[path] and retail[path], path)
end
print("retail: one TOC, separate range checks, swing timers on Forever only")

local secret = setmetatable({}, { __index = error, __lt = error, __le = error, __tostring = error })
local private = setmetatable({}, { __index = error })
local items, spells = {}, {}
local function Spell(slot, id, min, max)
	items[slot] = { itemType = 1, actionID = slot, spellID = id, isPassive = false, isOffSpec = false }
	spells[id] = { name = "Spell " .. id, minRange = min, maxRange = max }
end

-- The first two book slots belong to a hidden skill line. These are test
-- values, independent of any particular class or talent build.
for slot = 3, 16 do
	Spell(slot, slot + 100, 0, 25)
end
Spell(4, 104, 0, 10)
Spell(5, 105, 5, 25)
items[7].itemType = 2
items[8].isOffSpec = true
items[9].isPassive = true
items[10] = private
items[11] = secret
spells[112].maxRange = secret
spells[113].name = secret
items[14].spellID = secret
local env = setmetatable({
	canaccessvalue = function(value)
		return not rawequal(value, secret)
	end,
	canaccesstable = function(value)
		assert(not rawequal(value, secret))
		return not rawequal(value, private)
	end,
	Enum = { SpellBookSpellBank = { Player = 0 }, SpellBookItemType = { Spell = 1 } },
	C_SpellBook = {
		GetNumSpellBookSkillLines = function()
			return 4
		end,
		GetSpellBookSkillLineInfo = function(index)
			return ({
				{ itemIndexOffset = 0, numSpellBookItems = 2, shouldHide = true },
				{ itemIndexOffset = 2, numSpellBookItems = 14, shouldHide = false },
				{ itemIndexOffset = secret, numSpellBookItems = 5, shouldHide = false },
				private,
			})[index]
		end,
		GetSpellBookItemInfo = function(slot, bank)
			assert(bank == 0 and slot > 2 and slot <= 16)
			return items[slot]
		end,
		-- A talent's replacement (105) is in the book without being known.
		IsSpellKnown = function(id)
			return id ~= 115 and id ~= 105
		end,
		IsSpellKnownOrInSpellBook = function(id)
			assert(not rawequal(id, secret))
			return id ~= 115
		end,
	},
	C_Spell = {
		IsSpellHarmful = function(id)
			return id ~= 116
		end,
		GetSpellInfo = function(id)
			return spells[id]
		end,
	},
}, { __index = _G })

local ns = {}
local function Load(path)
	setfenv(assert(loadfile(path)), env)("HUDForever", ns)
end
Load("Core/Retail.lua")
Load("Core/Secret.lua")
assert(ns.isRetail and not ns.Readable(private) and not ns.Readable(secret))
local groups = ns.SpellRanges()
assert(#groups == 3 and groups[1].spells[1].id == 104, "the shortest active override comes first")
assert(#groups[2].spells == 2 and groups[2].spells[1].id == 103 and groups[2].spells[2].id == 106)
assert(groups[3].min == 5 and groups[3].spells[1].id == 105, "equal maxima can have distinct minimum ranges")
print("retail: spellbook order, overrides, duplicate ranges, private and inactive entries")

local enabled, target, tick, width = true, true, nil, 360
local handlers, texts, fills = {}, {}, {}
local frame = {}
function frame:Show()
	self.shown = true
end
function frame:Hide()
	self.shown = false
end
function frame.GetWidth()
	return width
end
function frame.SetHeight() end
function frame:SetScript(_, fn)
	self.resize = fn
end
function frame.CreateFontString()
	local text = {}
	function text.SetFontObject() end
	function text.SetJustifyH() end
	function text.SetWordWrap() end
	function text.SetHeight() end
	function text.SetPoint() end
	function text.ClearAllPoints() end
	function text.SetTextColor() end
	function text:Hide()
		self.shown = false
	end
	function text:IsShown()
		return self.shown
	end
	function text:SetShown(shown)
		self.shown = shown
	end
	function text:SetText(value)
		self.value = value
	end
	texts[#texts + 1] = text
	return text
end
local function Progress(bar, fraction)
	fills[bar.index] = fraction
end
ns.Art = {
	END_MARGIN = 3.5,
	Bar = function()
		return {
			index = #texts - 1,
			bg = { Show = function() end, Hide = function() end },
			fill = { Hide = function() end },
		}
	end,
	Tint = function() end,
	Progress = Progress,
	Place = function(bar, _, _, _, _, fraction)
		Progress(bar, fraction)
	end,
}
local layouts = 0
ns.HUD = {
	Block = {},
	BAR_HEIGHT = 18,
	Add = function() end,
	Layout = function()
		layouts = layouts + 1
	end,
}
ns.Init = function(fn)
	fn()
end
ns.Feature = function() end
ns.Active = function(key)
	return key ~= "rangeStrip" or enabled
end
ns.On = function(event, fn)
	handlers[event] = fn
end
ns.OnSettingChanged = ns.On
ns.OnUnit = function(event, _, fn)
	handlers[event] = fn
end
env.CreateFrame = function()
	return frame
end
env.UnitCanAttack = function()
	return target
end
env.C_Timer = {
	NewTicker = function(interval, fn)
		assert(interval == 0.2 and tick == nil)
		tick = fn
		return {
			Cancel = function()
				tick = nil
			end,
		}
	end,
}
local answers = { [104] = false, [103] = secret, [106] = true }
env.C_Spell.IsSpellInRange = function(id, unit)
	assert(unit == "target")
	return answers[id]
end
Load("Locales/enUS.lua")
Load("UI/RetailRangeStrip.lua")
assert(frame.shown and tick and texts[1].value == "Spell 106")
assert(texts[2].value == "Spell 104" and fills[1] == 0 and fills[2] == 1)
answers[104] = true
tick()
assert(texts[1].value == "Spell 104" and fills[1] == 1 and fills[2] == 1)
answers[104], answers[106] = nil, false
tick()
assert(texts[1].value == "Out of range" and texts[2].value == "Spell 106" and not texts[3].shown)
answers[106] = secret
tick()
assert(not frame.shown and not tick, "no readable answer leaves no strip or ticker")
answers[103] = true
handlers.PLAYER_TARGET_CHANGED()
assert(frame.shown and tick and texts[1].value == "Spell 103")
for _, event in ipairs({
	"SPELLS_CHANGED",
	"COOLDOWN_VIEWER_SPELL_OVERRIDE_UPDATED",
	"TRAIT_CONFIG_UPDATED",
	"PLAYER_SPECIALIZATION_CHANGED",
}) do
	spells[103].name = event
	handlers[event]()
	assert(texts[1].value == event, "the strip keeps a replaced spell after " .. event)
end
assert(texts[2].shown, "a wide segment shows its name")
width = 40
frame.resize()
assert(not texts[2].shown, "a narrow segment shows only its bar")
width = 360
frame.resize()
assert(texts[2].shown)
answers[103], answers[106] = nil, nil
tick()
assert(not frame.shown and not tick)
answers[103] = true
handlers.UNIT_TARGETABLE_CHANGED()
assert(frame.shown and tick, "an enemy that becomes targetable again brings the strip back")
target = secret
tick()
assert(not frame.shown and not tick)
target = true
handlers.PLAYER_TARGET_CHANGED()
local previous = layouts
enabled = false
handlers.rangeStrip()
assert(not frame.shown and not tick)
enabled = true
handlers.rangeStrip()
assert(frame.shown and layouts > previous, "showing the strip must lay out the hidden parent")
print("retail: only checked spells shown, range updates and ticker cleanup")

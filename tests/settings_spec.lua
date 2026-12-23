-- UI/Settings.lua: the game swing timers prompt is a row with a greyed-out (disabled) button under the three swing bar
-- options, never a section heading and never a button that opens Edit Mode; every row goes in through
-- Settings.RegisterInitializer.
local registered, headers, gamepad = {}, 0, false
local function Layout(category)
	category.AddInitializer = function()
		error("addon code inserted a row into a settings layout; use Settings.RegisterInitializer")
	end
	return category
end

local function Initializer(kind, setting)
	local initializer = {
		kind = kind,
		setting = setting,
	}
	function initializer:AddModifyPredicate(predicate)
		if not self.modify then
			self.modify = {}
		end
		table.insert(self.modify, predicate)
	end
	function initializer:EvaluateModifyPredicates()
		for _, predicate in ipairs(self.modify or {}) do
			if not predicate() then
				return false
			end
		end
		return true
	end
	function initializer:AddShownPredicate(predicate)
		if not self.shown then
			self.shown = {}
		end
		table.insert(self.shown, predicate)
	end
	function initializer:ShouldShow()
		for _, predicate in ipairs(self.shown or {}) do
			if not predicate() then
				return false
			end
		end
		return true
	end
	function initializer:Indent()
		self.indented = true
	end
	function initializer:AddEvaluateStateCVar(variable)
		self.evaluate = variable
	end
	function initializer.SetParentInitializer()
		error("addon code linked a row to its parent; the settings search reads that link")
	end
	return initializer
end

local function Category(name)
	return Layout({
		name = name,
		GetID = function()
			return name
		end,
	})
end

local env = setmetatable({
	Settings = {
		VarType = { Boolean = "boolean", Number = "number" },
		RegisterVerticalLayoutCategory = function(name)
			return Category(name)
		end,
		RegisterAddOnSetting = function(category, variable, key, _, varType, name, default)
			return {
				category = category,
				variable = variable,
				key = key,
				varType = varType,
				name = name,
				default = default,
			}
		end,
		CreateCheckboxInitializer = function(setting, _, tooltip)
			assert(setting.varType == "boolean")
			local initializer = Initializer("checkbox", setting)
			initializer.tooltip = tooltip
			return initializer
		end,
		CreateCheckbox = function()
			error("addon code called Settings.CreateCheckbox; use Settings.RegisterInitializer")
		end,
		CreateSliderOptions = function(minValue, maxValue, step)
			local options = { min = minValue, max = maxValue, step = step }
			function options:SetLabelFormatter(_, formatter)
				self.formatter = formatter
			end
			return options
		end,
		CreateSliderInitializer = function(setting, options, tooltip)
			assert(setting.varType == "number")
			local initializer = Initializer("slider", setting)
			initializer.options = options
			initializer.tooltip = tooltip
			return initializer
		end,
		RegisterInitializer = function(category, initializer)
			registered[#registered + 1] = { category = category, initializer = initializer }
		end,
		RegisterAddOnCategory = function() end,
	},
	CreateSecureDelegate = function(fn)
		return function(...)
			return fn(...)
		end
	end,
	CreateSettingsButtonInitializer = function(name, text, click, tooltip, addSearchTags)
		local initializer = Initializer("button")
		initializer.name = name
		initializer.text = text
		initializer.click = click
		initializer.tooltip = tooltip
		initializer.addSearchTags = addSearchTags
		return initializer
	end,
	CreateSettingsListSectionHeaderInitializer = function(name, tooltip)
		headers = headers + 1
		local initializer = Initializer("heading")
		initializer.name = name
		initializer.tooltip = tooltip
		return initializer
	end,
	InputUtil = {
		IsGamepadUIEnabled = function()
			return gamepad
		end,
	},
	MinimalSliderWithSteppersMixin = { Label = { Right = "Right" } },
	nop = function() end,
	SlashCmdList = {},
	strtrim = function(text)
		return (text:gsub("^%s+", ""):gsub("%s+$", ""))
	end,
}, { __index = _G })

local timersShown = true
local db = {
	hudUnlock = false,
	hudWidth = 360,
	hudScale = 100,
	swingMainHand = true,
	swingOffHand = true,
	swingRanged = true,
	threatBar = false,
	rangeStrip = true,
	rangeStripLabel = true,
	rangeStripNames = true,
	pullWarning = true,
}
local ns = {
	db = db,
	features = {
		{ key = "hudUnlock", name = "Unlock", default = false },
		{ key = "hudWidth", name = "Width", default = 360, kind = "number", min = 240, max = 600, step = 10 },
		{ key = "hudScale", name = "Scale (%)", default = 100, kind = "number", min = 50, max = 200, step = 10 },
		{ key = "swingMainHand", name = "Main hand swing bar", default = true },
		{ key = "swingOffHand", name = "Off hand swing bar", default = true },
		{ key = "swingRanged", name = "Ranged swing bar", default = true },
		{ key = "threatBar", name = "Threat bar", default = false },
		{ key = "rangeStrip", name = "Range strip", default = true },
		{ key = "rangeStripLabel", name = "Show band label", default = true, parent = "rangeStrip" },
		{ key = "rangeStripNames", name = "Show segment names", default = true, parent = "rangeStrip" },
		{ key = "pullWarning", name = "Pull warning", default = true },
	},
	Init = function(fn)
		fn()
	end,
	ConflictOf = function() end,
	Active = function(key)
		return db[key] == true
	end,
	SettingVariable = function(key)
		return "HUDForever_" .. key
	end,
	HUD = {
		ResetPosition = function() end,
		GameTimersShown = function()
			return timersShown
		end,
	},
	core = {
		Report = {
			Command = function()
				return false
			end,
		},
	},
}
env.ForeverCore = { OpenSettingsPanel = function() end }
assert(loadfile("Locales/enUS.lua"))("HUDForever", ns)

local function Load()
	registered, headers = {}, 0
	setfenv(assert(loadfile("UI/Settings.lua")), env)("HUDForever", ns)
end

local function Row(key)
	for index, entry in ipairs(registered) do
		local setting = entry.initializer.setting
		if setting and setting.key == key then
			return entry.initializer, index
		end
	end
end

local function Timers()
	for index, entry in ipairs(registered) do
		if entry.initializer.name == "Game swing timers" then
			return entry.initializer, index
		end
	end
end

local function CheckDesktop()
	Load()
	assert(headers == 0, "no section header is created")
	local timers, index = Timers()
	assert(timers, "a Game swing timers row is registered")
	assert(timers.kind == "button", "it is the client's button row")
	assert(timers.text == "Hide in Edit Mode", "its value says Hide in Edit Mode")
	assert(timers.addSearchTags == true, "it is searchable")
	local _, rangedIndex = Row("swingRanged")
	local _, threatIndex = Row("threatBar")
	assert(index == rangedIndex + 1, "it sits directly after swingRanged")
	assert(index == threatIndex - 1, "and before threatBar")
	assert(registered[#registered].initializer.name == "HUD position", "HUD position stays the last row")
	assert(not timers:EvaluateModifyPredicates(), "it is disabled")
	assert(
		timers.modify and #timers.modify == 1 and timers.modify[1] == env.nop,
		"its modify predicate is the client's own nop"
	)
	assert(timers.click == nil, "it has no click handler to open Edit Mode")
	assert(
		timers.tooltip == "The game's swing timers are still on: set Swing Timer to Hidden in Edit Mode.",
		"its tooltip is the full instruction"
	)
	db.swingMainHand, db.swingOffHand, db.swingRanged = true, true, true
	timersShown = true
	assert(timers:ShouldShow(), "shown with a swing bar active and the game timers on")
	timersShown = false
	assert(not timers:ShouldShow(), "hidden with the game timers off")
	timersShown = true
	db.swingMainHand, db.swingOffHand, db.swingRanged = false, false, false
	assert(not timers:ShouldShow(), "hidden with all three swing bars off")
end

local function CheckGamepad()
	gamepad = true
	db.swingMainHand, db.swingOffHand, db.swingRanged = true, true, true
	timersShown = true
	Load()
	gamepad = false
	assert(headers == 0, "no section header is created")
	local timers = assert(Timers(), "the Game swing timers row is registered")
	assert(timers.kind == "button" and timers.text == "Hide in Edit Mode")
	assert(not timers:EvaluateModifyPredicates(), "it is disabled with the gamepad interface on")
	assert(
		timers.modify and #timers.modify == 1 and timers.modify[1] == env.nop,
		"its modify predicate is the client's own nop with the gamepad interface on"
	)
	assert(timers.click == nil, "it has no click handler with the gamepad interface on")
	assert(
		timers.tooltip == "The game's swing timers are still on: set Swing Timer to Hidden in Edit Mode.",
		"its tooltip is the full instruction with the gamepad interface on"
	)
	assert(timers.shown == nil, "under the gamepad interface it has no shown predicate")
end

CheckDesktop()
CheckGamepad()
print("settings: ok")

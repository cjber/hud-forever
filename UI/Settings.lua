---@type string, RFNamespace
local _, ns = ...

if ns.broken then
	return
end
local L = ns.L

-- Options → AddOns → HUD Forever: one stock page, one row per setting, the strip's sub-options indented under it and
-- greyed out while it is off, and a row another addon already handles greyed out too. Every row goes in through
-- Settings.RegisterInitializer, which inserts it from
-- Blizzard's secure delegate; calling Settings.CreateCheckbox and layout:AddInitializer from our code tainted the
-- settings search in Tweaks Forever and blocked a restricted result button.
-- Feature files declare their name and tooltip in English; they are translated here, where they are shown.

-- Blizzard's row data, built in secure execution. CreateSecureDelegate wraps a client function so a call from our
-- code runs as the client, not as the addon: without it, what we hand Blizzard to read in its secure row build
-- carries our taint, and the gamepad navigation fields the build then writes taint the binding stack when the panel
-- closes. The delegate is absent on some Forever builds; there the direct call is all there is.
local delegates = setmetatable({}, { __mode = "k" })
---@param fn function
---@return function
local function Secure(fn)
	if type(CreateSecureDelegate) ~= "function" then
		return fn
	end
	local delegate = delegates[fn]
	if not delegate then
		delegate = CreateSecureDelegate(fn)
		delegates[fn] = delegate
	end
	return delegate
end

-- A feature with no conflict gets its text, not a function: under the gamepad interface the cursor shows a row's
-- tooltip and then, in the same call, a dropdown or slider row pushes its footer bindings, so a tooltip function of
-- ours there can taint the binding stack the gamepad action bar reads before a protected call.
---@param feature RFFeature
---@return RFTooltip?
local function Tooltip(feature)
	local text = feature.tooltip and L[feature.tooltip]
	local function Note()
		local conflict = ns.ConflictOf(feature.key)
		if not conflict then
			return text
		end
		local note = L["%s already does this, so it is off here."]:format(conflict)
		return text and (text .. "\n\n" .. note) or note
	end
	if InputUtil.IsGamepadUIEnabled() or #(feature.conflicts or {}) == 0 then
		return Note()
	end
	return Note
end

-- Indent a row under its feature and grey it out while that feature is off or another addon already does its job.
-- Not SetParentInitializer: the settings search reads that link from every row, and a tainted link blocked a
-- restricted result button in Tweaks Forever. Indent writes data.indent, which Blizzard's secure row build reads, so
-- it runs as the client.
---@param initializer any
---@param feature RFFeature
local function Gate(initializer, feature)
	local parent = feature.parent
	local conflicts = feature.conflicts and #feature.conflicts > 0
	if parent then
		Secure(initializer.Indent)(initializer)
	end
	if InputUtil.IsGamepadUIEnabled() or (not parent and not conflicts) then
		return
	end
	initializer:AddModifyPredicate(function()
		return (not parent or ns.Active(parent)) and (not conflicts or not ns.ConflictOf(feature.key))
	end)
	if parent then
		initializer:AddEvaluateStateCVar(ns.SettingVariable(parent))
	end
end

---@param category SettingsCategoryMixin
---@param feature RFFeature
local function AddSetting(category, feature)
	local number = feature.kind == "number"
	local setting = Settings.RegisterAddOnSetting(
		category,
		ns.SettingVariable(feature.key),
		feature.key,
		ns.db,
		number and Settings.VarType.Number or Settings.VarType.Boolean,
		L[feature.name],
		feature.default
	)
	local initializer
	if number then
		local options = Secure(Settings.CreateSliderOptions)(feature.min, feature.max, feature.step or 1)
		-- The value beside the slider, with the game's own formatter: no function of ours goes to the row build.
		Secure(options.SetLabelFormatter)(options, MinimalSliderWithSteppersMixin.Label.Right)
		initializer = Secure(Settings.CreateSliderInitializer)(setting, options, Tooltip(feature))
	else
		initializer = Secure(Settings.CreateCheckboxInitializer)(setting, nil, Tooltip(feature))
	end
	Gate(initializer, feature)
	Settings.RegisterInitializer(category, initializer)
end

-- A row with a greyed-out (disabled) button, never one that opens Edit Mode: entering Edit Mode from addon code runs
-- the game's layout of its protected frames in our taint. The player opens it from the game menu.
---@param category SettingsCategoryMixin
local function AddTimers(category)
	local timers = Secure(CreateSettingsButtonInitializer)(
		L["Game swing timers"],
		L["Hide in Edit Mode"],
		nil,
		L["The game's swing timers are still on: set Swing Timer to Hidden in Edit Mode."],
		true
	)
	-- Always disabled: the client's own nop returns nil, which its modify check reads as off, so no closure of ours
	-- reaches the row build even under the gamepad interface.
	Secure(timers.AddModifyPredicate)(timers, nop)
	-- Under the gamepad interface no closure of ours goes to the row build (see Tooltip), so the row always shows.
	if not InputUtil.IsGamepadUIEnabled() then
		timers:AddShownPredicate(function()
			local bars = ns.Active("swingMainHand") or ns.Active("swingOffHand") or ns.Active("swingRanged")
			return bars and ns.HUD.GameTimersShown()
		end)
	end
	Settings.RegisterInitializer(category, timers)
end

ns.Init(function()
	local category = Settings.RegisterVerticalLayoutCategory(L["HUD Forever"])
	for _, feature in ipairs(ns.features) do
		AddSetting(category, feature)
		if feature.key == "swingRanged" then
			AddTimers(category)
		end
	end
	local reset = Secure(CreateSettingsButtonInitializer)(L["HUD position"], L["Reset position"], function()
		ns.HUD.ResetPosition()
	end, L["Put the HUD back where it starts."], true)
	Settings.RegisterInitializer(category, reset)
	Settings.RegisterAddOnCategory(category)

	local function Open()
		ForeverCore.OpenSettingsPanel(category:GetID())
	end
	SLASH_HUDFOREVER1 = "/hud"
	SLASH_HUDFOREVER2 = "/hudforever"
	-- `/hud report` shows the report to copy into a bug report; `/hud issue` opens a filled-in GitHub issue.
	local function Slash(message)
		local command = strtrim(message or ""):lower()
		if ns.core.Report.Command(command) then
			return
		elseif command == "help" then
			ns.Print(L["/hud report - show a report to copy into a bug report"])
			ns.Print(L["/hud issue - report a bug or request a feature with a ready-made GitHub issue link"])
		else
			Open()
		end
	end
	SlashCmdList.HUDFOREVER = function(message)
		ns.core.SafeCall("slash command", Slash, message)
	end
	-- The minimap's addon compartment calls this by name (## AddonCompartmentFunc).
	HUDForever_OnAddonCompartmentClick = Open
end)

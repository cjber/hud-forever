---@type string, RFNamespace
local _, ns = ...

if ns.broken then
	return
end
local L = ns.L

-- Options → AddOns → Range Forever: one stock page, one row per setting, the three sub-options indented under the
-- strip and greyed out while it is off. Every row goes in through Settings.RegisterInitializer, which inserts it from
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

-- A feature with no conflict and no needed addon gets its text, not a function: under the gamepad interface the
-- cursor shows a row's tooltip and then, in the same call, a dropdown or slider row pushes its footer bindings, so a
-- tooltip function of ours there can taint the binding stack the gamepad action bar reads before a protected call.
---@param feature RFFeature
---@return string?
local function Tooltip(feature)
	return feature.tooltip and L[feature.tooltip]
end

-- Indent a row under a feature and grey it out while that feature is off. Not SetParentInitializer: the settings
-- search reads that link from every row, and a tainted link blocked a restricted result button in Tweaks Forever.
-- Indent writes data.indent, which Blizzard's secure row build reads, so it runs as the client.
---@param initializer any
---@param key string
local function Nest(initializer, key)
	Secure(initializer.Indent)(initializer)
	if not InputUtil.IsGamepadUIEnabled() then
		initializer:AddModifyPredicate(function()
			return ns.Active(key)
		end)
		initializer:AddEvaluateStateCVar(ns.SettingVariable(key))
	end
end

---@param category SettingsCategoryMixin
---@param feature RFFeature
local function AddSetting(category, feature)
	local setting = Settings.RegisterAddOnSetting(
		category,
		ns.SettingVariable(feature.key),
		feature.key,
		ns.db,
		Settings.VarType.Boolean,
		L[feature.name],
		feature.default
	)
	local initializer = Secure(Settings.CreateCheckboxInitializer)(setting, nil, Tooltip(feature))
	if feature.parent then
		Nest(initializer, feature.parent)
	end
	Settings.RegisterInitializer(category, initializer)
end

ns.Init(function()
	local category = Settings.RegisterVerticalLayoutCategory(L["Range Forever"])
	for _, feature in ipairs(ns.features) do
		AddSetting(category, feature)
	end
	Settings.RegisterAddOnCategory(category)

	local function Open()
		ForeverCore.OpenSettingsPanel(category:GetID())
	end
	SLASH_RANGEFOREVER1 = "/rangef"
	SLASH_RANGEFOREVER2 = "/rangeforever"
	-- `/rangef report` shows the report to copy into a bug report; `/rangef issue` opens a filled-in GitHub issue.
	local function Slash(message)
		local command = strtrim(message or ""):lower()
		if ns.core.Report.Command(command) then
			return
		elseif command == "help" then
			ns.Print(L["/rangef report - show a report to copy into a bug report"])
			ns.Print(L["/rangef issue - report a bug or request a feature with a ready-made GitHub issue link"])
		else
			Open()
		end
	end
	SlashCmdList.RANGEFOREVER = function(message)
		ns.core.SafeCall("slash command", Slash, message)
	end
	-- The minimap's addon compartment calls this by name (## AddonCompartmentFunc).
	RangeForever_OnAddonCompartmentClick = Open
end)

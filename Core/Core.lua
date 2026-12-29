---@type string, RFNamespace
local addonName, ns = ...

if ns.broken then
	return
end

if ns.L then
	ns.ReportTitle = ns.L["HUD Forever report"]
end

-- The shared services, registered once: the report window's title and this addon's own report lines. Core/Report.lua
-- defines the lines after this file loads, so they are read when the window opens.
ns.core = ForeverCore.Register(addonName, {
	title = ns.ReportTitle,
	lines = function()
		return ns.ReportLines()
	end,
})

-- Hands the generated player credits to the shared Thanks page (WFA-31). An older core has no Credits module, and the
-- addon loads as before.
if type(ForeverCore.Credits) == "table" then
	ns.core.SafeCall("credits", ForeverCore.Credits.Register, "HUD Forever", ns.Credits)
end

-- Every saved setting, with the value a new profile starts at (WFA-14). The strip is on because the player installed
-- this addon for it; its options keep the defaults they had in Tweaks Forever.
ns.DEFAULTS = {
	rangeStrip = true,
	rangeStripLabel = true,
	rangeStripNames = true,
	pullWarning = true,
	threatBar = false,
	hudUnlock = false,
	hudWidth = 360,
	hudScale = 100,
}
if not ns.isRetail then
	ns.DEFAULTS.swingMainHand = true
	ns.DEFAULTS.swingOffHand = true
	ns.DEFAULTS.swingRanged = true
end

-- Where each moved option comes from in Tweaks Forever. Both addons key their saved values by feature, so the names
-- match. The strip's own on or off state is not copied: Tweaks Forever saves every feature's default, so its
-- rangeStrip is false for nearly every player whether or not they chose it, and here the strip is what they installed
-- the addon for. The copied options default true in both addons, so a saved false is a real choice.
local MOVED = {
	rangeStripLabel = "rangeStripLabel",
	rangeStripNames = "rangeStripNames",
	pullWarning = "pullWarning",
}
local IMPORTED = "importedFromTweaks"

-- The block's width default before the HUD was made compact. Every login saves each default into the table, so a
-- player who never moved the Width slider has this value saved. A
-- player who chose 480 on purpose looks the same in the save, so they get the new width once too.
local OLD_WIDTH = 480
local COMPACTED = "compactDefaults"

-- Give a save from before the compact HUD the new width when it still holds the old default, once. A save made after
-- this runs is marked straight away, so a player who later picks 480 keeps it.
---@param db RFDatabase
function ns.CompactDefaults(db)
	if db[COMPACTED] then
		return
	end
	if db.hudWidth == OLD_WIDTH then
		db.hudWidth = nil
	end
	db[COMPACTED] = true
end

-- Copy the player's moved options from Tweaks Forever once, on the first login with this addon. An absent Tweaks
-- Forever table is a no-op, so a player who installs it later still gets the copy on the next login; once the flag is
-- set, later Tweaks Forever changes are the player's own and are never copied again.
---@param db RFDatabase
---@param source table?
function ns.ImportTweaks(db, source)
	if db[IMPORTED] or type(source) ~= "table" then
		return
	end
	for key, from in pairs(MOVED) do
		local value = source[from]
		if type(value) == "boolean" then
			db[key] = value
		end
	end
	db[IMPORTED] = true
end

-- Features, in declaration order, and by key. Each is { key, category, name, tooltip, default, conflicts }, plus
-- `parent` (a key) to indent it under that feature and grey it out while the parent is off.
ns.features = {}
---@type table<string, RFFeature>
local byKey = {}
-- [key] = title of the addon already doing that feature's job, once addons have loaded.
---@type table<string, string>
local conflicted = {}
local pending, ready = {}, false

-- Chat is for replies to the player's own commands.
---@param message string
function ns.Print(message)
	print("|cffffd200HUD Forever:|r " .. message)
end

-- Declare a feature.
---@param feature RFFeature
function ns.Feature(feature)
	assert(not byKey[feature.key], "duplicate feature " .. feature.key)
	if ns.isRetail and feature.retailTooltip then
		feature.tooltip = feature.retailTooltip
	end
	ns.features[#ns.features + 1] = feature
	byKey[feature.key] = feature
end

-- The addon already doing a feature's job, if any, once addons have loaded.
---@param key string
---@return string?
function ns.ConflictOf(key)
	return conflicted[key]
end

-- Re-read other addons' presence; one that loads on demand can become a conflict after login.
function ns.RefreshConflicts()
	for _, feature in ipairs(ns.features) do
		local title
		for _, conflict in ipairs(feature.conflicts or {}) do
			local addon = conflict.addon
			local loaded = addon
				and type(C_AddOns) == "table"
				and type(C_AddOns.IsAddOnLoaded) == "function"
				and C_AddOns.IsAddOnLoaded(addon)
			if loaded then
				local metadata = type(C_AddOns.GetAddOnMetadata) == "function"
					and C_AddOns.GetAddOnMetadata(addon, "Title")
				title = conflict.title or (type(metadata) == "string" and metadata) or addon
				break
			end
		end
		conflicted[feature.key] = title
	end
end

-- Switched on and not already handled by another addon. Off until PLAYER_LOGIN has read the saved settings.
---@param key string
---@return boolean
function ns.Active(key)
	assert(byKey[key], "unknown feature " .. key)
	return ns.db ~= nil and ns.db[key] == true and not conflicted[key]
end

-- The Settings variable a feature's setting is registered under.
---@param key string
---@return string
function ns.SettingVariable(key)
	assert(byKey[key], "unknown feature " .. key)
	return "HUDForever_" .. key
end

-- Run fn with the new value whenever the player changes a feature's setting. Registered with no owner, the game's
-- callback registry hands over a generated owner id, then the setting, then its value (Blizzard_Setting.lua:262).
---@param key string
---@param fn function
function ns.OnSettingChanged(key, fn)
	Settings.SetOnValueChangedCallback(ns.SettingVariable(key), function(_, _, value)
		ns.core.SafeCall("setting " .. key, fn, value)
	end)
end

---@type RaidWarningFrame?
local alertFrame

-- Something the player should see now (a pull): a banner just below the game's raid warnings, where it is seen during
-- play, never a chat line lost among other addons' output (#627). The frame is ours because a message of ours on
-- RaidWarningFrame taints it, and boss emotes with secret text then error in our name (#23).
---@param message string
function ns.Alert(message)
	if not alertFrame then
		alertFrame = CreateFrame("Frame", nil, UIParent, "RaidWarningFrameTemplate") --[[@as RaidWarningFrame]]
		alertFrame:SetFrameStrata("HIGH")
		-- The template's OnLoad registers the game's raid warning and boss emote events; our banner shows only ours.
		alertFrame:UnregisterAllEvents()
		alertFrame:SetPoint("TOP", RaidWarningFrame, "BOTTOM")
	end
	alertFrame:AddMessage(message, ChatTypeInfo.RAID_WARNING)
end

local handlers = {}
local events = CreateFrame("Frame")
-- Each handler runs through ns.core.SafeCall: one that fails is kept for /hud report, reaches the game's error
-- handler, and doesn't stop the rest.
events:SetScript("OnEvent", function(_, event, ...)
	for _, fn in ipairs(handlers[event]) do
		ns.core.SafeCall(event, fn, ...)
	end
end)

---@param event WowEvent
---@param fn function
function ns.On(event, fn)
	if not handlers[event] then
		handlers[event] = {}
		events:RegisterEvent(event)
	end
	table.insert(handlers[event], fn)
end

-- Run fn for a unit event about `unit` only. RegisterUnitEvent has the client filter the units, so an event that
-- fires for every party, raid and nameplate unit wakes the addon only for the one it reads (#637). Each call owns its
-- frame: a second RegisterUnitEvent for the same event on one frame replaces the first's units.
---@param event WowEvent
---@param unit string
---@param fn function
function ns.OnUnit(event, unit, fn)
	local frame = CreateFrame("Frame")
	frame:SetScript("OnEvent", function(_, _, ...)
		ns.core.SafeCall(event, fn, ...)
	end)
	frame:RegisterUnitEvent(event, unit)
end

-- A load-on-demand addon can become a conflict after login.
ns.On("ADDON_LOADED", function()
	if ready then
		ns.RefreshConflicts()
	end
end)

-- Run once every addon has loaded (their saved variables are readable).
---@param fn fun()
function ns.Init(fn)
	if ready then
		ns.core.SafeCall("startup", fn)
	else
		pending[#pending + 1] = fn
	end
end

local login = CreateFrame("Frame")
login:RegisterEvent("PLAYER_LOGIN")
login:SetScript("OnEvent", function()
	local db = HUDForeverDB or {}
	if not ns.isRetail then
		ns.ImportTweaks(db, TweaksForeverDB)
		ns.CompactDefaults(db)
	end
	for key, value in pairs(ns.DEFAULTS) do
		if db[key] == nil then
			db[key] = value
		end
	end
	HUDForeverDB, ns.db = db, db
	-- Protected: the conflict check reads other addons' state, and an error there must not keep the settings page and
	-- /hud from loading.
	ns.core.SafeCall("startup", ns.RefreshConflicts)
	-- Attached once the saved variables and their defaults are in: what SafeCall recorded before this line arrives
	-- with it, and a /reload keeps it. The journal and the log ring are ForeverCore's, under `errors` and `log` in
	-- this same table, which Attach makes when they are missing and merges into when an older save has them.
	ns.core.Attach(db)
	ready = true
	for _, fn in ipairs(pending) do
		ns.core.SafeCall("startup", fn)
	end
	pending = nil
end)

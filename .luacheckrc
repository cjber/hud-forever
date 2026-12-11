std = "lua51"
max_line_length = 120
exclude_files = { "forever-core/**", "tools/.cache/**", ".release/**", ".types/**", "types/**", ".claude/**", ".bugpatrol/runs/**", ".speedpatrol/runs/**", ".sloppatrol/runs/**" }
ignore = { "212/_.*" } -- unused args prefixed with _
globals = {
	"SLASH_RANGEFOREVER1",
	"SLASH_RANGEFOREVER2",
	"SlashCmdList",
	"RangeForever_OnAddonCompartmentClick",
	"RangeForeverDB",
}
read_globals = {
	"canaccessvalue",
	"C_AddOns",
	"C_Item",
	"C_Spell",
	"C_SwingTimer",
	"C_Texture",
	"C_Timer",
	"CheckInteractDistance",
	"CreateFrame",
	"CreateSecureDelegate",
	"EditModeManagerFrame",
	"Enum",
	"EventUtil",
	"ForeverCore",
	"GameFontHighlightSmall",
	"GameFontNormal",
	"GetInventoryItemID",
	"GetInventoryItemTexture",
	"GetLocale",
	"InputUtil",
	"INVSLOT_MAINHAND",
	"INVSLOT_RANGED",
	"IsLoggedIn",
	"IsPlayerSpell",
	"Settings",
	"strtrim",
	"SwingTimerMainHandFrame",
	"SwingTimerRangedFrame",
	"TweaksForeverDB",
	"UIErrorsFrame",
	"UnitCanAttack",
	"UnitClassBase",
	"UnitGUID",
	"UIParent",
	"unpack",
}
-- A translation's lines are as long as its phrases.
files["Locales/*.lua"] = { max_line_length = false }

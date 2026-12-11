---@meta

---@class RFDatabase
---@field rangeStrip? boolean
---@field rangeStripIcons? boolean
---@field rangeStripLabel? boolean
---@field rangeStripNames? boolean
---@field threatBar? boolean
---@field pullWarning? boolean
---@field importedFromTweaks? boolean
---@field errors? ForeverCaughtError[]
---@field log? ForeverDebugLogStore
---@field [string] any

---@class RFFeature
---@field key string
---@field category string
---@field name string
---@field tooltip? string
---@field default boolean
---@field parent? string
---@field conflicts? RFConflict[]

---@class RFConflict
---@field addon string
---@field title? string

---@class RFArt
---@field Icon fun(texture: Texture, file: string|integer, size: number)

---@class RFNamespace
---@field broken? boolean true when ForeverCore is missing a member this addon calls, so the addon's own files stop
---@field ForeverRequire fun(ready: boolean, slash: { key: string, [integer]: string }): boolean
---@field L table<string, string> English phrase to this locale's text; a missing one is the phrase itself
---@field ReportTitle string the localized title shown by ForeverCore's report window
---@field db RFDatabase
---@field DEFAULTS RFDatabase
---@field features RFFeature[]
---@field core ForeverCoreAddon this addon's shared services: its journal, log and report window
---@field Slash { key: string, [integer]: string }
---@field Art RFArt
---@field RangeStrip RFRangeStrip
---@field Credits ForeverCreditsData the player credits Data/Credits.lua generates for the shared Thanks page
---@field ImportTweaks fun(db: RFDatabase, source: table?)
---@field Readable fun(value: any): any
---@field AwaitItem fun(itemID: integer?, callback: function)
---@field Print fun(message: string)
---@field ReportLines fun(): string[]
---@field Feature fun(feature: RFFeature)
---@field Active fun(key: string): boolean
---@field ConflictOf fun(key: string): string?
---@field RefreshConflicts fun()
---@field SettingVariable fun(key: string): string
---@field OnSettingChanged fun(key: string, fn: function)
---@field On fun(event: WowEvent, fn: function)
---@field OnUnit fun(event: WowEvent, unit: string, fn: function)
---@field Alert fun(message: string)
---@field Init fun(fn: fun())

---@type RFDatabase
HUDForeverDB = nil

---@alias RFTooltip string|fun(): string?

---@class RaidWarningUtil
---@field AddMessage fun(message: string, chatType: table)

---@type RaidWarningUtil
RaidWarningUtil = nil

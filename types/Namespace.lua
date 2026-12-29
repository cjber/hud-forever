---@meta

---@class RFDatabase
---@field rangeStrip? boolean
---@field rangeStripLabel? boolean
---@field rangeStripNames? boolean
---@field pullWarning? boolean
---@field swingMainHand? boolean
---@field swingOffHand? boolean
---@field swingRanged? boolean
---@field threatBar? boolean
---@field hudUnlock? boolean
---@field hudWidth? number
---@field hudScale? number
---@field hudPosition? { point: string, relativePoint?: string, x: number, y: number }
---@field importedFromTweaks? boolean
---@field compactDefaults? boolean
---@field errors? ForeverCaughtError[]
---@field log? ForeverDebugLogStore
---@field [string] any

---@class RFFeature
---@field key string
---@field category string
---@field name string
---@field tooltip? string
---@field retailTooltip? string
---@field default boolean|number
---@field kind? string "number" for a slider setting
---@field min? number
---@field max? number
---@field step? number
---@field parent? string
---@field conflicts? RFConflict[]

---@class RFConflict
---@field addon string
---@field title? string

---@class RFArt
---@field Bar fun(parent: Frame): RFArtBar
---@field Place fun(bar: RFArtBar, left: number, top: number, width: number, height: number, fraction: number?)
---@field Progress fun(bar: RFArtBar, fraction: number)
---@field Tint fun(bar: RFArtBar, r: number, g: number, b: number, a: number?)

---@class RFHudRow
---@field endsInText (fun(): boolean)? true while the row ends in a line of text instead of bar art

---@class RFHUD
---@field Block Frame
---@field Layout fun()
---@field Add fun(key: string, frame: Frame, order: number, endsInText: (fun(): boolean)?)
---@field Row fun(key: string): Frame?
---@field ResetPosition fun()
---@field SetUnlocked fun(unlocked: boolean)

---@class RFRangeCheck
---@field Want fun(holder: string, swingType: integer, wanted: boolean)

---@class RFNamespace
---@field isRetail? boolean
---@field SpellRanges fun(): RFSpellRange[]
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
---@field HUD RFHUD
---@field RangeCheck RFRangeCheck
---@field RangeStrip RFRangeStrip
---@field Credits ForeverCreditsData the player credits Data/Credits.lua generates for the shared Thanks page
---@field ImportTweaks fun(db: RFDatabase, source: table?)
---@field CompactDefaults fun(db: RFDatabase)
---@field Readable fun(value: any): any
---@field IsSecret fun(value: any): boolean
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

-- The raid warning banner's alert method lives on its Lua mixin (Blizzard_RaidWarning/RaidWarning.lua), which the
-- generated frame class omits.
---@class RaidWarningFrame
---@field AddMessage fun(self: RaidWarningFrame, message: string, colorInfo: table)

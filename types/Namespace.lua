---@meta

---@class RFDatabase
---@field rangeStrip boolean
---@field rangeStripIcons boolean
---@field rangeStripLabel boolean
---@field rangeStripNames boolean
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

---@class RFArt
---@field Icon fun(texture: Texture, file: string|integer, size: number)

---@class RFRangeReach
---@field key string
---@field spell integer the spell that names and checks the segment
---@field spells integer[] every spell sharing this range
---@field min integer
---@field max integer
---@field check boolean? the spell's range answer, filled in when the strip reads it

---@class RFRangeSegment
---@field key string
---@field name string
---@field colour number[]
---@field icon integer? the segment's own icon file: the equipped weapon for Melee, the spell for a spell reach

---@class RFRangeSegmentWidget
---@field text FontString
---@field fill Texture
---@field background Texture
---@field border Texture
---@field icon Texture
---@field dim Texture
---@field iconFrame Texture
---@field iconFile integer? the segment's icon file, set from its segment when the segments are shown

---@class RFRangeStrip
---@field RangedWeapon fun(subclass: integer?): integer?
---@field EquippedRanged fun(): integer?
---@field Known fun(spell: integer): boolean
---@field Check fun(spell: integer): boolean?
---@field SpellName fun(spell: integer): string?
---@field SpellTexture fun(spell: integer): integer?
---@field MainHandTexture fun(): integer?
---@field SpellRange fun(spell: integer): integer?, integer?
---@field Reaches fun(class: string, known: fun(spell: integer): boolean, rangedSpell: integer?, range: (fun(spell: integer): integer?, integer?)?): RFRangeReach[]
---@field Melee fun(): boolean?
---@field Follow fun(): boolean?
---@field Interact fun(): boolean?
---@field Bands fun(melee: boolean?, reaches: RFRangeReach[], interact: fun(): boolean?, follow: (fun(): boolean?)?, bands: string[]?): string[]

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
---@field ImportTweaks fun(db: RFDatabase, source: table?)
---@field Readable fun(value: any): any
---@field AwaitItem fun(itemID: integer?, callback: function)
---@field Print fun(message: string)
---@field ReportLines fun(): string[]
---@field Feature fun(feature: RFFeature)
---@field Active fun(key: string): boolean
---@field SettingVariable fun(key: string): string
---@field OnSettingChanged fun(key: string, fn: function)
---@field On fun(event: WowEvent, fn: function)
---@field Init fun(fn: fun())

---@type RFDatabase
RangeForeverDB = nil

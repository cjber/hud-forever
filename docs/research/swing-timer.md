# Swing timer: what the client gives us and what the game timer does with it

Research for #5. Source: the client UI source, build 1.60.1.70425 (`wow-ui-source` commit `b401e03`). Every path
below is relative to `Interface/AddOns/` in that tree unless it starts with `UI/` (this repository). The UI source is
Lua and XML only: where a question depends on what the C++ client does, this file says the source is silent and names
the in-game check that would settle it.

## The API

`C_SwingTimer` (`Blizzard_APIDocumentationGenerated/SwingTimerDocumentation.lua`):

| Member | What it says | Cite |
| --- | --- | --- |
| `PLAYER_SWING(swingDuration, swingType)` | Synchronous event, both fields non-nil | `SwingTimerDocumentation.lua:42-52` |
| `PLAYER_SWING_RANGE_UPDATE(swingType, isInRange, checksRange)` | Only for swing types with an active range check; `isInRange` is meaningless when `checksRange` is false (no target, for example) | `SwingTimerDocumentation.lua:53-65` |
| `EnableRangeCheck(swingType, enable)` | Turns the range event on or off for one swing type; `AllowedWhenUntainted` | `SwingTimerDocumentation.lua:10-21` |
| `IsTargetWithinSwingRange(swingType)` | Current target only; nil means no check was made and "must not be treated as out of range" | `SwingTimerDocumentation.lua:22-37` |
| `Enum.PlayerSwingType` | `MainHand` 0, `OffHand` 1, `Ranged` 2 | `SwingTimerDocumentation.lua:70-82` |

`Blizzard_SwingTimer` loads only for the `camelot` game type (`Blizzard_SwingTimer/Blizzard_SwingTimer.toc:2`), and
the Standard flavor hides its Edit Mode checkbox (`Blizzard_EditMode/Standard/EditModeManagerOverrides.lua:5`).

## PLAYER_SWING

**What the source shows.** The payload is the swing's full duration and its type, nothing about when the swing started
or which ability caused it (`SwingTimerDocumentation.lua:47-51`). The game timer treats every event as "a swing just
happened": it restarts its bar from zero with `swingEndTime = GetTime() + duration`
(`Blizzard_SwingTimer/Blizzard_SwingTimer.lua:142-146`, `:330-347`), fills it on `OnUpdate`, and clears it when the
time runs out (`:349-365`). It never extends, shortens or rescales a running bar from anything but another
`PLAYER_SWING` or a weapon swap.

**First swing.** The game timer keeps handling the event while its frame is hidden under the "In Combat" visibility,
"so the first swing when entering combat is captured" (`Blizzard_SwingTimer.lua:195-199`). Its manager registers
`PLAYER_SWING` only while the CVar is on and some frame has the right weapon and is not set to Hidden
(`Blizzard_SwingTimer.lua:65-89`, `:201-207`). That gating is on Blizzard's own frame; nothing in the API doc says the
client withholds the event from other frames.

**Parry haste, on-next-swing abilities (Heroic Strike, Cleave), Slam, Auto Shot.** The UI source says nothing about
any of these. There is no Lua handling for parry, queued abilities or cast-time resets: the timer reacts only to the
two events above, `UNIT_ATTACK_SPEED` and `WEAPON_SLOT_CHANGED`. So:

- Whether an on-next-swing ability fires `PLAYER_SWING` (it replaces the white swing, so it plausibly does) is not in
  the source.
- Parry haste shortens the swing in progress on the server; no event in this API carries a remaining time, so a timer
  built on `PLAYER_SWING` alone cannot show it, and the game's bar does not.
- Slam (a cast that pauses or resets the swing) has no hook either.
- Hunter Auto Shot is the `Ranged` swing type (`SwingTimerDocumentation.lua:80`; the Ranged bar shows only with a
  ranged weapon, `Blizzard_SwingTimer.lua:169-172`). Whether the event fires at the shot's release or at the start of
  its cooldown, and what Aimed Shot or movement does to it, is not in the source.

In-game check to settle these: log `GetTime()`, `swingDuration` and `swingType` on every `PLAYER_SWING` beside
`COMBAT_LOG_EVENT_UNFILTERED` swing and parry lines, with Heroic Strike queued, Slam cast, a parry-heavy target, and a
hunter auto-shooting while casting.

## PLAYER_SWING_RANGE_UPDATE and EnableRangeCheck

- The event fires only for swing types with a check turned on (`SwingTimerDocumentation.lua:58`, `:14`, `:19`).
- **Cost:** the source does not state one. The design is opt-in per swing type, and Blizzard's timer keeps it off
  unless the CVar is on and the bar would handle swings (`Blizzard_SwingTimer.lua:209-215`), which suggests the
  client does work per enabled check. There is no number.
- **One switch per swing type, not a reference count.** The argument is a bool per swing type
  (`SwingTimerDocumentation.lua:18-19`). The game timer remembers its own state in `isRangeCheckEnabled` and calls
  `EnableRangeCheck` only on its own transitions (`Blizzard_SwingTimer.lua:375-387`). An addon that turns the check on
  while the game's is off will lose it the next time the game's timer goes from on to off, and an addon that turns it
  off removes the game's. `UI/RangeStrip.lua:816-840` already handles this: it enables the main-hand check only when
  the game's is off, re-asks on every update, and gives back only a check it turned on itself.
- The game timer also polls `IsTargetWithinSwingRange` on target change and when it shows
  (`Blizzard_SwingTimer.lua:147-150`, `:270-274`, `:398-406`) and dims to 0.4 alpha with red text when out of range
  (`:2`, `:408-431`). `UI/RangeStrip.lua:334-347` reads the same main-hand answer for the Melee band.

## UnitAttackSpeed and haste mid-swing

- `UnitAttackSpeed(unit)` returns main hand (non-nil), off hand and ranged (both nilable). It is
  `SecretWhenUnitStatsRestricted` and `AllowedWhenUntainted` (`Blizzard_APIDocumentationGenerated/UnitDocumentation.lua:682-698`),
  so an addon reads it through `ns.Readable`. `UNIT_ATTACK_SPEED(unitTarget)` is synchronous
  (`UnitDocumentation.lua:4143-4151`).
- The game timer uses it only to decide whether an off hand or ranged weapon exists
  (`Blizzard_SwingTimer.lua:164-182`) and for the duration after a weapon swap (`:184-193`, `:317-328`).
- **Haste mid-swing:** on `UNIT_ATTACK_SPEED` the game timer only re-runs `UpdateFrameState`
  (`Blizzard_SwingTimer.lua:154-155`, `:284-291`): shown state and range check, never the running bar. A haste buff
  or a slow that lands mid-swing leaves the bar on the old end time until the next `PLAYER_SWING` brings the new
  duration. An addon that wants to rescale the remainder must do it itself (remaining times new speed over old speed);
  whether the server rescales that way is not in the source.
- **Weapon swap:** `WEAPON_SLOT_CHANGED` restarts a running bar with the full equipped speed
  (`Blizzard_SwingTimer.lua:151-153`, `:317-328`).

## What Edit Mode stores

The three bars are one Edit Mode system, `Enum.EditModeSystem.SwingTimer` (29), with indices MainHand 1, OffHand 2,
Ranged 3 (`Blizzard_APIDocumentationGenerated/EditModeManagerConstantsDocumentation.lua:705-714`, `:767`;
`Blizzard_SwingTimer/Blizzard_SwingTimer.xml:56-92`). Each index stores, per layout
(`EditModeManagerConstantsDocumentation.lua:688-701`, display rules `Blizzard_EditMode/Shared/EditModeSettingDisplayInfo.lua:777-858`):

| Setting | Range shown to the player | Applied by | Modern preset raw value |
| --- | --- | --- | --- |
| Scale | 50 to 200 %, step 10 | `SetScale(value / 100)` (`EditModeSystemTemplates.lua:2770-2772`) | 5, which is 100 % |
| Opacity | 50 to 100 % | `SetAlpha(value / 100)` (`:2774-2776`) | 50, which is 100 % |
| Width | 213 to 852 | `SetWidth`, then re-lays the bottom container (`:2783-2786`, `:2764-2768`) | 213, which is 426 |
| Height | 15 to 60 | `SetHeight`, same (`:2788-2791`) | 15, which is 30 |
| Show Bar Title | checkbox | type label and its shadow (`:2793-2797`) | 1 |
| Show Time | checkbox | time label (`:2799-2801`) | 1 |
| Visibility | Always, In Combat, Hidden | `self.visibility`, then event registration (`:2778-2781`) | Always |

All `EditModeSystemTemplates.lua` cites are in `Blizzard_EditMode/Shared/`. Raw values are slider steps: Scale and
Opacity convert as `raw * step + min`, Width and Height as `raw + min` (`EditModeSettingDisplayInfo.lua:8-22`), and
the frame is sized from that display value (`Blizzard_EditMode/Shared/EditModeUtil.lua:83-93`,
`EditModeSystemTemplates.lua:483-502`). Preset tables hold raw values and are copied as they are
(`Blizzard_EditMode/Shared/EditModePresetLayoutSystemUtils.lua:12-13`; a Scale of 5 only makes sense raw). Presets:
`Blizzard_EditMode/Mainline/EditModePresetLayouts.lua:681-735` (modern), `:1239` (classic reuses modern), `:1470-1510`
(gamepad: raw Width 120 and Height 6, so 333 by 21). The bars sit in `BottomManagedFrameContainer` until moved
(`Blizzard_SwingTimer.xml:10`, `Blizzard_ManagedFrameSystem/Shared/ManagedFrameSystem.xml:13-21`); the preset anchors
apply only after a move (`EditModePresetLayouts.lua:692`).

By this code the modern preset bar is 426 by 30, not 213 by 15. `UI/RangeStrip.lua:73` takes 213 as "the modern
Edit Mode preset width"; that is the slider's minimum, half the preset. It is only the fallback when no timer reports
a width (`UI/RangeStrip.lua:741-749`), so the effect is limited, but the constant or its comment is wrong. Confirm
with `/dump SwingTimerMainHandFrame:GetSize()` on the modern preset.

Edit Mode also has one account setting, `ShowSwingTimer` (37), which only decides whether the bars show inside Edit
Mode (`EditModeManagerConstantsDocumentation.lua:246`; `Blizzard_EditMode/Shared/EditModeManager.lua:964`,
`:2709-2730`).

## The showSwingTimer CVar

- It is the master switch. Off: the manager unregisters every shared event and `PLAYER_SWING`
  (`Blizzard_SwingTimer.lua:51-63`), every bar hides unless in Edit Mode (`:233-240`), range checks are turned off
  (`:209-215`, `:379-387`), and any running swing is cleared (`:217-231`). The change is picked up live through
  `CVarCallbackRegistry` (`:13`, `:20`, `:41-49`).
- Players set it in Options under the Swing Timer section (`Blizzard_SettingsDefinitions_Frame/AdvancedOptions.lua:372-383`,
  present only where `InterfaceOverrides.HasSwingTimer()` is true:
  `Blizzard_SettingsDefinitions_Frame/Camelot/InterfaceOverrides.lua:56-58`).
- Its default value and whether it is saved per account or per character are not in the UI source.

## Can an addon turn the game timers off by the CVar without taint?

**Not safely; do not do it.** Reasons from the source:

1. `C_CVar.SetCVar` refuses secure CVars (`RequiresNonSecureCVar`, `Blizzard_APIDocumentationGenerated/CVarDocumentation.lua:131-136`).
   Whether `showSwingTimer` is one is not in the source, so the call may simply fail.
2. If it succeeds, the change reaches Blizzard's code through `CVAR_UPDATE`, a synchronous event
   (`Blizzard_APIDocumentationGenerated/ConsoleDocumentation.lua:176-182`), fired inside the addon's call.
   `CVarCallbackRegistry:OnEvent` writes the value into its cache without an `issecure()` check
   (`Blizzard_SharedXMLBase/CvarUtil.lua:132-142`), while the read path only caches when secure because a tainted
   cache entry "will taint execution" on every later read (`CvarUtil.lua:150-155`). The swing timer reads that cached
   CVar in `ShouldBeShown`, `ShouldCheckRange` and `ShouldClearSwing` (`Blizzard_SwingTimer.lua:13`, `:210`, `:222`,
   `:238`). So an addon write can leave every later swing timer update tainted until the next untainted write.
3. Those updates show and hide managed frames, which re-lay `BottomManagedFrameContainer`
   (`ManagedFrameSystem.lua:17-23`, `:46-77`), and with In Combat visibility they do it on every combat change
   (`Blizzard_SwingTimer.lua:147-148`). Tainted layout of the bottom container in combat is the taint path WFA-38
   exists to avoid. The CVar also persists after the addon is gone (point 5 below).

**Does Edit Mode still list them?** No, not usefully. The Edit Mode "Swing Timer" checkbox is tied to the CVar
(`Blizzard_EditMode/Shared/EditModeManager.xml:413-422`): with the CVar off it is disabled, greyed and shows a
"disabled" tooltip (`Blizzard_EditMode/Shared/EditModeTemplates.lua:292-316`, `:331-335`, `:360-372`), and
`RefreshSwingTimer` keeps the bars out of Edit Mode (`EditModeManager.lua:2718-2730`). Shift-clicking the disabled
checkbox turns the CVar back on (`EditModeTemplates.lua:277-284`, `:337-348`). The per-layout settings above are
untouched.

**What does a player who removes the addon get back?** Nothing automatically. The CVar is client state, not addon
saved variables, so it stays off: no bars, no swing events in Blizzard's timer, no range dimming. They must turn it
on in Options or shift-click the Edit Mode checkbox, and nothing tells them the addon turned it off. Their Edit Mode
layout (scale, size, visibility, position) is intact once it is back on.

## What this means for Range Forever

- Leave `showSwingTimer` alone. A player who wants the game's bars gone sets Visibility to Hidden in Edit Mode: that
  is Blizzard-owned, per layout, stops Blizzard's `PLAYER_SWING` handling and range check for that bar
  (`Blizzard_SwingTimer.lua:65-78`, `:201-215`), and is what the player sees again if they remove the addon.
- Docking stays as it is: the strip reads the bars and hooks only their scripts (`UI/RangeStrip.lua:502-508`,
  `:1028-1032`), and matches a hidden bar's Edit Mode width (`:741-749`).
- A swing bar of our own would register `PLAYER_SWING` itself and must handle what the game's bar does not:
  rescale on `UNIT_ATTACK_SPEED`, restart on weapon swap, and treat a missing event as "no swing", not "out of range".
  Parry haste and Slam cannot be shown from this API at all without the in-game logging above.

## Open questions for an in-game check

1. Does `PLAYER_SWING` reach an addon frame with `showSwingTimer` off, or with every bar set to Hidden?
2. When does it fire for Heroic Strike or Cleave, Slam, a parried attack, and Auto Shot?
3. Does `SetCVar("showSwingTimer", "0")` from an addon succeed, and does `/console taint 1` then log swing timer or
   bottom container taint?
4. `showSwingTimer`'s default and whether it is saved per account or per character.
5. The modern preset's real bar size (426 by 30 by the source).

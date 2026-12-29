# AGENTS.md

HUD Forever is a combat HUD for WoW: Forever (16001) and WoW Retail (120107). Both games share one TOC and package,
a movable block, an optional threat bar and a group pull warning. Forever shows swing timers and reach bands.
Retail shows spells that the client can range check. See [Retail support](docs/retail.md) for the sources.

It requires ForeverCore (`## OptionalDeps: ForeverCore`, and the release `tools/forever-core.txt` pins ships in the zip
under `Libs/ForeverCore/`). ForeverCore owns the report window, error journal, debug log and settings chrome.
`Core/Require.lua` stops the addon with one on-screen line when the loaded core lacks a member this addon calls, never
by version.

## Commands

```sh
export FOREVER_CORE=../forever-core   # or forever-core, the checkout of tools/forever-core.txt's ref
python3 tools/gate.py                 # format, lint, typecheck, specs, art, locales, repo rules
python3 tools/gate.py --changed       # only the steps the diff against origin/main reaches
python3 -m tools.forever_tools.specs  # every tests/*_spec.lua under LuaJIT
FOREVER_SIM_FLAVOR=retail luajit tools/forever_sim/run.lua tests/sim/clients_scenario.lua
FOREVER_SIM_FLAVOR=forever luajit tools/forever_sim/run.lua tests/sim/clients_scenario.lua
```

`gate.py` loads ForeverCore from `$FOREVER_CORE`, else the sibling `../forever-core`; set it in a worktree. CI runs the
same checks plus the simulator, the package build, actionlint, zizmor and gitleaks.

## Layout

- In `HUDForever.toc`, use `[AllowLoadGameType standard]` for Retail and `[AllowLoadGameType camelot]` for Forever.
  `Core/Retail.lua` sets `ns.isRetail` and groups spells by range. `UI/RetailRangeStrip.lua` checks them on the target.
- `Core/Core.lua` has `ns.Feature`/`ns.On`/`ns.OnUnit`/`ns.Init`, the saved defaults, the addon conflicts and the
  one-time copy of settings from Tweaks Forever on Forever only. `UI/Settings.lua` lists every feature on the single HUD
  Forever page.
- `UI/HUD.lua` is the one block: its rows 2 apart, width and scale, Unlock drag handle, saved position and Reset.
  On Forever, `UI/SwingBars.lua` draws the swing bars. `UI/RangeStrip.lua` is the strip and its three
  options, one row of the block. `UI/ThreatBar.lua` is the optional threat bar. `UI/RangeCheck.lua` shares
  `C_SwingTimer.EnableRangeCheck` between the strip and the bars. `UI/PullWarning.lua` is the pull warning.
  `UI/Art.lua` is the only file that sets art and holds the bar style for every bar.
- `Locales/enUS.lua` is keyed by the English text; every shipped translation is a `Locales/<locale>.lua` listed in
  `HUDForever.toc` after it. `Locales/phrases.txt` is the translator template.
- `tests/*_spec.lua` are offline specs with stubbed client APIs. `tests/sim/*_scenario.lua` walk the player's flows.
- `tools/forever_tools/` and `tools/forever_sim/` are vendored from ForeverCore: never edit them here. Refresh with
  `python3 tools/forever_tools/sync.py update --source ../forever-core` (and the same for forever_sim).

## Rules

- Every settings row goes in through `Settings.RegisterInitializer` with the secure delegate; never
  `Settings.CreateCheckbox` or `layout:AddInitializer` from addon code (the settings search reads them), and never
  `AddShownPredicate` on a row (the client reads it unprotected while opening the page).
- Every saved setting has a default in `ns.DEFAULTS`; a missing key reads as its default. The Tweaks Forever copy runs
  once, guarded by `importedFromTweaks`, and never overwrites a later change.
- Never touch Blizzard's Lua state (WFA-38): no `hooksecurefunc(object, ...)`, replaced method or field written on a
  Blizzard table. The HUD reads the game's swing timer frames and their range checks, never writes them or their CVar
  or Edit Mode setting, and is not an Edit Mode system.
- Art is set only in `UI/Art.lua`, or on a line whose comment says `art-ok: reason` when it draws the game's swing
  timer bar art as the game does. Never stretch an icon.
- Read possible secrets through `ns.Readable` before using them. On Retail, check threat state and values separately.
  Hide the bar for private numbers and skip spells without an answer. Keep Forever's question mark for private threat.
- Player-visible text goes through `L["whole sentence"]`, translated in every shipped locale.
- No idle `OnUpdate` or timer: the strip's 0.2 s ticker runs only while it shows, and the swing bars' `OnUpdate` and
  the threat bar's easing are cleared as soon as no bar shows or the value arrives.
- Run `python3 tools/gate.py` before proposing a change.

## Core flows

- A hunter in combat sees one block with the Ranged and Main Hand swing bars and the range strip, no threat bar, and
  Reset returns a moved block to the game timers' spot: `tests/sim/hud_scenario.lua`
- A swing bar counts down, greys with red text when the swing cannot reach, and a weapon swap restarts it at the
  equipped speed: `tests/sim/swing_scenario.lua`
- Both clients support moving and resetting the HUD, checking range and warning once in a group. Private threat
  hides the Retail bar and shows a grey question mark on Forever. See `tests/sim/clients_scenario.lua`
- A hunter with an attackable target sees the strip with Melee, the Dead zone and Auto Shot, and a named band once the
  answers agree: `tests/sim/strip_scenario.lua`
- Turning the band label and segment names off leaves bars only, and turning each back on restores it:
  `tests/sim/options_scenario.lua`
- A player who used the range strip and Pull warning in Tweaks Forever keeps those options on first login, the strip
  stays on, and later Tweaks changes are not copied again: `tests/sim/import_scenario.lua`
- In a group, the pull warning speaks once over the tank and stays silent while switched off:
  `tests/sim/pullwarning_scenario.lua`
- The settings page opens from `/hud` without tainting the panel, on HUD Forever's page:
  `tests/sim/settings_scenario.lua`

## Standards

- `wow-forever-addon`: https://github.com/cjber/forever-core/tree/main/.agents/skills/wow-forever-addon (the WFA-*
  requirements every WoW: Forever addon meets: UI look, assets, README and store page, CI and releases)
- `repo-standards`: the RS-* requirements every cjber and agent-labs-dev repo meets; its `audit.py` checks this repo.

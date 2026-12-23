# AGENTS.md

HUD Forever is a combat HUD addon for WoW: Forever (Interface 16001). It draws one block with your swing bars, a strip
of the reach bands around your target (Melee, the dead zone a minimum range leaves, and each ranged attack in reach
order, read from the client's own range answers), an optional threat bar, and the pull warning moved from Tweaks
Forever.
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
```

`gate.py` loads ForeverCore from `$FOREVER_CORE`, else the sibling `../forever-core`; set it in a worktree. CI runs the
same checks plus the simulator, the package build, actionlint, zizmor and gitleaks.

## Layout

- `Core/Core.lua` has `ns.Feature`/`ns.On`/`ns.OnUnit`/`ns.Init`, the saved defaults, the addon conflicts and the
  one-time copy of the moved settings from Tweaks Forever. `UI/Settings.lua` lists every feature on the single HUD
  Forever page.
- `UI/HUD.lua` is the one block: its rows 2 apart, width and scale, Unlock drag handle, saved position and Reset.
  `UI/SwingBars.lua` is the main hand, off hand and ranged bars. `UI/RangeStrip.lua` is the strip and its three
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
- Values the client may keep secret are read through `ns.Readable`.
- Player-visible text goes through `L["whole sentence"]`, translated in every shipped locale.
- No idle `OnUpdate` or timer: the strip's 0.2 s ticker runs only while it shows, and the swing bars' `OnUpdate` and
  the threat bar's easing are cleared as soon as no bar shows or the value arrives.
- Run `python3 tools/gate.py` before proposing a change.

## Core flows

- A hunter in combat sees one block with the Ranged and Main Hand swing bars and the range strip, no threat bar, and
  Reset returns a moved block to the game timers' spot: `tests/sim/hud_scenario.lua`
- A swing bar counts down, greys with red text when the swing cannot reach, and a weapon swap restarts it at the
  equipped speed: `tests/sim/swing_scenario.lua`
- The threat bar is off by default, shows the percentage or Tanking at 100, and a grey question mark when the game
  keeps threat secret: `tests/sim/threat_scenario.lua`
- A hunter with an attackable target sees the strip with Melee, the Dead zone and Auto Shot, and a named band once the
  answers agree: `tests/sim/strip_scenario.lua`
- Turning icons, the band label and segment names off leaves bars only, and turning each back on restores it:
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

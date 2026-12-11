# Third-party inputs

Everything Range Forever is built from that it did not write itself: where each comes from, where its pin lives, its
licence, and whether any of it reaches the zip players install. A pin is named by the constant that holds it, so a
refresh that moves the pin never leaves this file behind. The addon itself is GPL-3.0-or-later ([LICENSE](LICENSE)).

## Ships in the zip

| Input | Used for | Pin | Licence |
|---|---|---|---|
| [ForeverCore](https://github.com/cjber/forever-core) | The shared report window, error journal, debug log, settings chrome and the addon's embedded library | `tools/forever-core.txt`; the TOC's `## X-Forever-Core` | GPL-3.0-or-later |

## Read in game, never bundled

| Input | Used for | Licence |
|---|---|---|
| The WoW: Forever client | Spell names, ranges and icons, weapon icons, the swing timers and their bar art | Blizzard Entertainment's game data |
| [LibRangeCheck](https://www.curseforge.com/wow/addons/librangecheck-3-0) | The idea of naming each attack's reach from the client's own range answers | GPL-3.0; inspired only, no code copied |

## Build and test only

| Input | Used for | Pin | Licence |
|---|---|---|---|
| [Ketho's WoW API annotations](https://github.com/Ketho/vscode-wow-api) | lua-language-server types | `annotations.commit` in `tools/toolchain.json` | MIT |
| [forever_tools](https://github.com/cjber/forever-core/tree/main/.agents/skills/wow-forever-addon/tooling/forever_tools) | Shared lints, release checks and specs runner, vendored in `tools/forever_tools/` | `revision` in `tools/forever_tools/MANIFEST.json` | MIT |
| [forever_sim](https://github.com/cjber/forever-core/tree/main/.agents/skills/wow-forever-addon/tooling/forever_sim) | The client simulator the scenarios run in, vendored in `tools/forever_sim/` | `revision` in `tools/forever_sim/MANIFEST.json` | MIT |
| [BigWigs packager](https://github.com/BigWigsMods/packager) | The release ZIP | The workflow's pinned commit | MIT |

The two screenshots in `docs/screenshots/` show this addon's own range strip.

## Players

| Who | What | Notes |
|---|---|---|

## Inspired by

| Who | What | Notes |
|---|---|---|
| [LibRangeCheck](https://www.curseforge.com/wow/addons/librangecheck-3-0) | Naming each attack's reach from the client's range answers | GPL-3.0; inspired only, no code was copied |

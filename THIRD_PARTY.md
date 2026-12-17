# Third-party inputs

Everything HUD Forever is built from that it did not write itself: where each comes from, where its pin lives, its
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
| [forever-core/tools/wowmock](https://github.com/cjber/forever-core/tree/main/tools/wowmock) and the client art it fetches | `tools/screenshots.py` | `FOREVER_CORE` (a local forever-core checkout) | MIT; the art is Blizzard Entertainment's, fetched at build time and committed only as it appears in `docs/screenshots/` |
| `docs/github-sponsors-button.png` | The GitHub Sponsors button in the README and store description; drawn in forever-core with the heart from GitHub's [Octicons](https://github.com/primer/octicons) and the Adwaita Sans font | None | Octicons: MIT; Adwaita Sans: SIL OFL 1.1 |
| `docs/discord-button.png` | The Discord button on the store page; drawn in forever-core with Discord's logo from [Simple Icons](https://simpleicons.org) and the Adwaita Sans font | None | Simple Icons: CC0; Adwaita Sans: SIL OFL 1.1; the logo is Discord's, used to link to a Discord server |
| `docs/kofi-button.png` | The Ko-fi button on the store page | None | Ko-fi's button, used to link to a Ko-fi page |

`media/` is this addon's own: the icon is drawn in `media/icon.svg` from the family template. The images in
`docs/screenshots/` show this addon's own bars, drawn by `tools/screenshots.py` from the game's art or captured in the
game client.

## Players

| Who | What | Notes |
|---|---|---|

## Inspired by

| Who | What | Notes |
|---|---|---|
| [LibRangeCheck](https://www.curseforge.com/wow/addons/librangecheck-3-0) | Naming each attack's reach from the client's range answers | GPL-3.0; inspired only, no code was copied |

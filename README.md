<p align="center"><img src="https://raw.githubusercontent.com/cjber/hud-forever/main/media/icon-400.png" width="96" alt=""></p>

<h1 align="center">HUD Forever</h1>

<p align="center">
See which attacks reach your target and track your threat on WoW Retail and WoW: Forever.<br>
<a href="https://github.com/cjber/hud-forever/actions/workflows/ci.yml"><img src="https://github.com/cjber/hud-forever/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
<a href="https://github.com/cjber/hud-forever/releases/latest"><img src="https://img.shields.io/github/v/release/cjber/hud-forever" alt="Latest release"></a>
<br><br><a href="https://github.com/sponsors/cjber"><img src="docs/github-sponsors-button.png" alt="Sponsor me on GitHub"></a> <a href="https://ko-fi.com/cjber"><img src="https://ko-fi.com/img/githubbutton_sm.svg" alt="Support me on Ko-fi"></a>
</p>

HUD Forever shows which attacks can reach your target and warns you when you risk pulling it away from your group. One download works on WoW Retail and WoW: Forever.

On Retail, the strip lights up spells in your spellbook as you move into range. On Forever, it shows melee and ranged attacks alongside your swing timers.

## Known limitations

- On Retail, a spell appears only when the game can check its range against your target. If no spell gives an answer, the strip hides. It gives no distance in yards.
- On Retail, the bar hides when threat numbers are private. The warning can still appear if the game shares your threat status. It leaves out a private target name.
- On Forever, uncertain ranges light up faintly without a label. A grey question mark means the game has hidden the threat value.

## WoW: Forever examples

<p align="center"><img src="https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/swingbars.png" width="528" alt="A warrior's main hand and off hand swing bars filling, with the Melee segment lit yellow and Melee named under the strip"></p>

On Forever, a warrior in melee range can track both weapons at the narrowest width.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/rangestrip.png" width="760" alt="A hunter's ranged and main hand swing bars with the range strip below, in melee, the dead zone, Auto Shot range and too far"></p>

A Forever hunter sees which attack reaches at four distances. A swing that cannot reach goes grey with red text.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/rangestrip-classes.png" width="640" alt="The range strip for every class, from melee to each class's longest reach"></p>

The Forever strip shows each class's attacks in order of reach.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/threatbar.png" width="640" alt="The threat bar at 45 percent in green, 92 percent in orange, Tanking at 100 percent, and a grey question mark"></p>

The Forever threat bar shows low threat, high threat, Tanking and a hidden value.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/settings.png" width="640" alt="The HUD Forever page under Options, AddOns, with Unlock, width and scale, a box for each bar, the range strip options, Pull warning and Reset position"></p>

The Forever settings page explains how to hide the game's swing timers in Edit Mode.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/unlock.png" width="640" alt="The unlocked HUD in Stormwind: a dark box the size of the block above the action bars, with Drag to move over it"></p>

With Unlock on and no fight going, the block shows as a dark box you can drag by its handle.

The settings and Unlock images are game captures. The four combat previews use the game's bar art and fonts.

## Features

- **Retail range strip.** See one spell for each range, shortest first. Each spell lights up when it can reach your target, even if it is off your action bars. The label names the first lit spell.
- **Forever range strip.** See melee reach, the dead zone left by a minimum range and your ranged attacks. The label names the band when the range checks agree.
- **Forever swing bars.** Track main hand, off hand and ranged swings in combat. A weapon swap restarts a running swing at the new speed.
- **Threat bar.** Turn it on to see your threat as a percentage. The bar turns orange at 80 percent and shows Tanking in green when you hold the target.
- **Pull warning.** In a group, a message appears at the top of the screen once when you get close to pulling your target. The warning stays quiet while Omen or ThreatClassic2 is loaded.
- **Layout.** Drag and resize the whole block. Hide the label and segment names to keep just the bars.

## Install

Download the latest zip from [Releases](https://github.com/cjber/hud-forever/releases) and extract it into your game's `Interface/AddOns/` folder, so you end up with `AddOns/HUDForever/HUDForever.toc`. ForeverCore comes inside the zip.

## Usage

Type `/hud` or `/hudforever`, or open **Options > AddOns > HUD Forever**. The range strip and pull warning start on. The threat bar starts off. On Forever, swing bars start on too.

- `/hud report` shows a report to paste into a bug report.
- `/hud issue` opens a filled-in GitHub issue.
- `/hud help` lists these commands.

To move the HUD, turn Unlock on, drag the handle, then turn Unlock off. Reset position returns it to the starting spot above the action bars.

On Forever, open Edit Mode and set Swing Timer to Hidden if you see two sets of timers. If you used Tweaks Forever for these, its pull warning, band label and segment name settings carry over on first login.

Translated into German, Spanish, French, Korean, Brazilian Portuguese, Russian and Chinese by machine. Corrections are welcome through the [translation form](https://github.com/cjber/hud-forever/issues/new?template=translation.yml).

## Works alongside

You can keep a text range check alongside the strip. With Omen or ThreatClassic2 loaded, you can still use the threat bar.

## Development

The addon is built against the ForeverCore release in `tools/forever-core.txt`. Run `python3 tools/gate.py` for local checks. See [AGENTS.md](AGENTS.md) for the layout and rules and [Retail support](docs/retail.md) for the client differences and sources.

## Credits

Naming each attack's reach from the game's range answers was inspired by [LibRangeCheck](https://www.curseforge.com/wow/addons/librangecheck-3-0); no code was copied. [THIRD_PARTY.md](THIRD_PARTY.md) has the full list.

<!-- forever-credits:start -->

Thanks to everyone who reports a bug or asks for a feature.

<!-- forever-credits:end -->

## Licence

GPL-3.0-or-later. See [LICENSE](LICENSE).

<!-- forever-family:start -->

## The Forever addons

Each one works on its own, and they work together when you install more than one.

| Addon | What it does | Issues |
|---|---|---|
| [Shortest Path Forever](https://www.curseforge.com/wow/addons/shortest-path-forever) | Plans journeys on foot, by air, by sea and through portals, with directions in the tracker. | [Issues](https://github.com/cjber/shortest-path-forever/issues) |
| [Adventure Guide Forever](https://www.curseforge.com/wow/addons/adventure-guide-forever) | Suggests quests for your level and routes you from one to the next. | [Issues](https://github.com/cjber/adventure-guide-forever/issues) |
| [SkillUp Forever](https://www.curseforge.com/wow/addons/skillup-forever) | Shows skill-up chances, recipe costs and levelling routes in the Professions window. | [Issues](https://github.com/cjber/skillup-forever/issues) |
| [Legacy Forever](https://www.curseforge.com/wow/addons/legacy-forever) | Shows your unfinished Legacy challenges on the world map and tracks the ones you choose. | [Issues](https://github.com/cjber/legacy-forever/issues) |
| [Tweaks Forever](https://www.curseforge.com/wow/addons/tweaks-forever) | Adds quest automation, rare alerts and merchant options to the game's settings. | [Issues](https://github.com/cjber/tweaks-forever/issues) |
| [Field Guide Forever](https://www.curseforge.com/wow/addons/field-guide-forever) | Keeps a cosmetic journal of the creatures you kill, zone by zone. | [Issues](https://github.com/cjber/field-guide-forever/issues) |
| [Commissions Forever](https://www.curseforge.com/wow/addons/commissions-forever) | Lists your commission turn-ins, the materials in your bags and the next NPC to visit. | [Issues](https://github.com/cjber/commissions-forever/issues) |
| [Macro Assist Forever](https://www.curseforge.com/wow/addons/macro-assist-forever) | Adds a macro window with every macro in one list, a mono editor with live checks, and history. | [Issues](https://github.com/cjber/macro-assist-forever/issues) |

Bug reports, feature requests and pull requests are welcome on each addon's GitHub. Everyone whose report or idea ships is thanked by name on the Thanks page in game, in the store page and in the changelog, unless they ask not to be.

For help, ideas and each day's release notes, join [cjber's Workshop on Discord](https://discord.gg/FpHugGxRJY).

<!-- forever-family:end -->

<h1 align="center">HUD Forever</h1>

<p align="center">Swing bars, the attacks that reach your target, and an optional threat bar in one combat HUD.</p>

<p align="center"><a href="https://github.com/cjber/hud-forever/actions/workflows/ci.yml"><img src="https://github.com/cjber/hud-forever/actions/workflows/ci.yml/badge.svg" alt="CI"></a></p>

![A hunter's ranged and main hand swing bars with the range strip below, in melee, the dead zone, Auto Shot range and too far.](https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/rangestrip.png)

The strip names the band your target stands in, lights the attack that reaches it, and sits with the swing bars in one block.

![The range strip for every class, from melee to each class's longest reach.](https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/rangestrip-classes.png)

Each class gets its own reaches, so the strip follows the attacks you have learned.

![The threat bar at 45 percent in green, 92 percent in orange, Tanking at 100 percent, and a grey question mark.](https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/threatbar.png)

The threat bar is off by default. It turns orange from 80 percent.

## Features

- **Swing bars.** Main hand, off hand and ranged, each with its own option. They show in combat and restart from the client's swing event; a weapon swap restarts a running swing at the equipped speed. A swing that cannot reach your target goes grey with red text.
- **One block.** The swing bars, range strip and optional threat bar stack with a 5 gap. Unlock shows a drag handle and dragging saves the spot, Reset position puts it back, and width and scale sliders change the whole block. It starts where the game's swing timers sit.
- **Reach bands.** At most three segments: Melee, the dead zone a minimum range leaves, and one ranged segment that lights when any attack reaches and names the reach you are in, from the client's own range answers.
- **Show band label.** The band's name in its colour under the strip.
- **Show segment names.** Each segment names its attack. With the band label off too, the strip is bars only.
- **Threat bar.** Off by default. It shows your threat on your target, green below 80 percent and orange from 80, or Tanking at 100 percent. When the game keeps threat secret, it shows a grey bar with a question mark.
- **Game swing timers.** HUD Forever never changes the game's swing timers or their setting. While your swing bars are on and the game's timers still show, the settings page says so and asks you to set Swing Timer to Hidden in Edit Mode, from the game menu.
- **Pull warning.** In a group, a warning at the top of the screen when your threat passes the tank's, just before the mob turns on you. It yields to Omen and ThreatClassic2 when either is loaded.
- **Settings that carry over.** If you used the range strip or Pull warning in Tweaks Forever, those options are copied on first login. The strip itself stays on, since that is what you installed HUD Forever for.

## Install

1. Download the latest HUD Forever release from GitHub.
2. Unpack the `HUDForever` folder into `World of Warcraft/_forever_/Interface/AddOns`.
3. Restart the game or type `/reload`.

ForeverCore is included in the download, so there is nothing else to install.

## Usage

Open the settings with `/hud` or `/hudforever`, then **Options → AddOns → HUD Forever**. The swing bars, range strip and Pull warning are on by default; the threat bar and Unlock are off.

- `/hud report` shows a report to copy into a bug report.
- `/hud issue` opens a filled-in GitHub issue.
- `/hud help` lists these commands.

The swing bars show in combat. The strip appears whenever you can attack your target. A band is named only when the client's answers leave one possible band; otherwise the possible segments light faintly and no name is shown. To move the HUD, turn Unlock on, drag the handle above the block, then turn Unlock off. The game's own swing timers are left alone: if they are still visible, open Edit Mode from the game menu and set Swing Timer to Hidden.

## Works alongside

Range check addons such as LibRangeCheck answer the same question in text. HUD Forever draws its own strip from the client's range answers and leaves those addons' output alone. Turn the threat bar or Pull warning off if Omen or ThreatClassic2 already does that job for you.

## Development

The addon requires ForeverCore and is built against the release in `tools/forever-core.txt`. Run `python3 tools/gate.py` for the local checks; `AGENTS.md` lists the layout and the rules.

## Credits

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

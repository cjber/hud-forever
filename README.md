<p align="center"><img src="https://raw.githubusercontent.com/cjber/hud-forever/main/media/icon-400.png" width="96" alt=""></p>

<h1 align="center">HUD Forever</h1>

<p align="center">
Swing bars, the attacks that reach your target, and an optional threat bar in one combat HUD for WoW: Forever.<br>
<a href="https://github.com/cjber/hud-forever/actions/workflows/ci.yml"><img src="https://github.com/cjber/hud-forever/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
<a href="https://github.com/cjber/hud-forever/releases/latest"><img src="https://img.shields.io/github/v/release/cjber/hud-forever" alt="Latest release"></a>
<br><br><a href="https://github.com/sponsors/cjber"><img src="docs/github-sponsors-button.png" alt="Sponsor me on GitHub"></a> <a href="https://ko-fi.com/cjber"><img src="https://ko-fi.com/img/githubbutton_sm.svg" alt="Support me on Ko-fi"></a>
</p>

HUD Forever puts your swing timers and a range strip in one block where the game's swing timers sit. The strip shows whether your target is in melee, in the dead zone or in range of your ranged attacks, and names the band it stands in. A threat bar and a pull warning are there for group play.

## Known limitations

- A band is named only when the game's range answers leave one possible band. Otherwise the possible segments light faintly and no name shows.
- In some places the game keeps threat hidden from addons. The threat bar then shows a grey question mark, and the pull warning stays quiet.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/swingbars.png" width="528" alt="A warrior's main hand and off hand swing bars filling, with the Melee segment lit yellow and Melee named under the strip"></p>

Preview: a warrior with two weapons in melee, at the narrowest Width setting. Each swing fills its bar, and the strip lights the reach your target is in.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/rangestrip.png" width="760" alt="A hunter's ranged and main hand swing bars with the range strip below, in melee, the dead zone, Auto Shot range and too far"></p>

Preview: four ranges on one hunter: the lit segment and the label under it say which attack reaches. A swing that cannot reach goes grey with red text.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/rangestrip-classes.png" width="640" alt="The range strip for every class, from melee to each class's longest reach"></p>

Preview: each class lists the reaches of the attacks it knows, from melee to its longest.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/threatbar.png" width="640" alt="The threat bar at 45 percent in green, 92 percent in orange, Tanking at 100 percent, and a grey question mark"></p>

Preview: the threat bar is off by default. It turns orange from 80 percent.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/settings.png" width="640" alt="The HUD Forever page under Options, AddOns, with Unlock, width and scale, a box for each bar, the range strip options, Pull warning and Reset position"></p>

Every option sits on one page in the game's settings. The Game swing timers row, with a greyed-out (disabled) button, shows only while the game's own swing timers are still on, as a reminder to hide them in Edit Mode.

<p align="center"><img src="https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/unlock.png" width="640" alt="The unlocked HUD in Stormwind: a dark box the size of the block above the action bars, with Drag to move over it"></p>

With Unlock on and no fight going, the block shows as a dark box you can drag by its handle.

The settings and Unlock images are captures from the game client. The previews are drawn from the game's own bar art, fonts and the addon's sizes and colours, not captured in a fight.

## Features

- **Swing bars.** Main hand, off hand and ranged, each with its own option. They show in combat, and a weapon swap restarts a running swing at the new weapon's speed.
- **Range strip.** Up to three segments: Melee, the dead zone a minimum range leaves, and your ranged attacks. The segment that reaches your target lights up.
- **Band label.** The band's name in its colour under the strip. Segment names can be turned off too, which leaves bars only.
- **Threat bar.** Off by default. Your threat on your target, green below 80 percent, orange from 80, and Tanking at 100.
- **Pull warning.** In a group, a warning at the top of the screen when your threat passes the tank's, just before the mob turns on you. It stays quiet while Omen or ThreatClassic2 is loaded.
- **Move and size it.** Unlock shows a drag handle above the block. Width and scale sliders change the whole block, and Reset position puts it back where the game's swing timers sit.
- **Settings from Tweaks Forever.** If you used the range strip or Pull warning in Tweaks Forever, those options carry over on first login.

## Install

Download the latest zip from [Releases](https://github.com/cjber/hud-forever/releases) and extract it into the WoW: Forever client's `Interface/AddOns/` folder (`_forever_` on the live client), so you end up with `AddOns/HUDForever/HUDForever.toc`. ForeverCore comes inside the zip.

## Usage

Type `/hud` or `/hudforever`, or open **Options > AddOns > HUD Forever**. The swing bars, range strip and Pull warning are on by default; the threat bar is off.

- `/hud report` shows a report to paste into a bug report.
- `/hud issue` opens a filled-in GitHub issue.
- `/hud help` lists these commands.

To move the HUD, turn Unlock on, drag the handle, then turn Unlock off. HUD Forever leaves the game's own swing timers alone. If they still show next to yours, open Edit Mode from the game menu and set Swing Timer to Hidden; the settings page reminds you while both show.

Translated into German, Spanish, French, Korean, Brazilian Portuguese, Russian and Chinese by machine. Corrections are welcome through the [translation form](https://github.com/cjber/hud-forever/issues/new?template=translation.yml).

## Works alongside

Range check addons such as LibRangeCheck answer the same question in text, and HUD Forever leaves them alone. Turn the threat bar or Pull warning off if Omen or ThreatClassic2 already does that job for you.

## Development

The addon is built against the ForeverCore release in `tools/forever-core.txt`. Run `python3 tools/gate.py` for the local checks; [AGENTS.md](AGENTS.md) lists the layout and rules.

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

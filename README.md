<h1 align="center">Range Forever</h1>

<p align="center">Shows which of your attacks reach your target, from melee out to your longest reach, on a strip that follows the swing timers.</p>

<p align="center"><a href="https://github.com/cjber/range-forever/actions/workflows/ci.yml"><img src="https://github.com/cjber/range-forever/actions/workflows/ci.yml/badge.svg" alt="CI"></a></p>

![The range strip under the swing timers, with Melee, Dead zone and Auto Shot lit.](https://raw.githubusercontent.com/cjber/range-forever/main/docs/screenshots/rangestrip.png)

The strip names the band your target stands in and lights the attack that reaches it.

![The range strip for every class, from melee to each class's longest reach.](https://raw.githubusercontent.com/cjber/range-forever/main/docs/screenshots/rangestrip-classes.png)

Each class gets its own reaches, so the strip follows the attacks you have learned.

## Features

- **Reach bands.** Melee, the dead zone a minimum range leaves, and every ranged attack in reach order, named and lit from the client's own range answers.
- **Swing timer fit.** The strip docks under the lowest visible swing timer at that timer's width and scale, or sits near the lower centre when the timers are hidden, clear of the game's cooldown rows.
- **Show icons.** Each segment starts with its attack's icon: your weapon for Melee, the spell for the ranged reaches.
- **Show band label.** The band's name in its colour under the strip.
- **Show segment names.** Each segment names its attack. With icons and the band label off too, the strip is bars only.
- **Settings that carry over.** If you used the range strip in Tweaks Forever, its three options are copied on first login. The strip itself stays on, since that is what you installed Range Forever for.

## Install

1. Download the latest Range Forever release from GitHub.
2. Unpack the `RangeForever` folder into `World of Warcraft/_forever_/Interface/AddOns`.
3. Restart the game or type `/reload`.

ForeverCore is included in the download, so there is nothing else to install.

## Usage

Open the settings with `/rangef` or `/rangeforever`, then **Options → AddOns → Range Forever**. The strip is on by default.

- `/rangef report` shows a report to copy into a bug report.
- `/rangef issue` opens a filled-in GitHub issue.
- `/rangef help` lists these commands.

The strip appears whenever you can attack your target. A band is named only when the client's answers leave one possible band; otherwise the possible segments light faintly and no name is shown.

## Works alongside

Range check addons such as LibRangeCheck answer the same question in text. Range Forever draws its own strip from the client's range answers and leaves those addons' output alone.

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

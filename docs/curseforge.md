HUD Forever is a combat HUD: a strip of the attacks that reach your target, an optional threat bar, and a pull warning.

Free, with nothing locked behind it. If it saves you time, you can [sponsor me on GitHub](https://github.com/sponsors/cjber), which takes no fees, or [buy me a coffee on Ko-fi](https://ko-fi.com/cjber). For help and each day's release notes, [join me on Discord](https://discord.gg/FpHugGxRJY).

![The range strip under the swing timers, with Melee, Dead zone and Auto Shot lit.](https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/rangestrip.png)

The strip names the band your target stands in and lights the attack that reaches it.

![The range strip for every class, from melee to each class's longest reach.](https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/rangestrip-classes.png)

Each class gets its own reaches, so the strip follows the attacks you have learned.

These images are captures from the game client.

## Features

- **Reach bands.** Melee, the dead zone a minimum range leaves, and every ranged attack in reach order, named and lit from the client's own range answers.
- **Swing timer fit.** The strip docks under the lowest visible swing timer at that timer's width and scale, or sits near the lower centre when the timers are hidden.
- **Show icons.** Each segment starts with its attack's icon: your weapon for Melee, the spell for the ranged reaches.
- **Show band label.** The band's name in its colour under the strip.
- **Show segment names.** Each segment names its attack. With icons and the band label off too, the strip is bars only.
- **Threat bar.** Off by default. Shows your threat on your target as a percentage of what it takes to pull it, on a bar under the range strip, and hides when the client keeps the value secret.
- **Pull warning.** In a group, a warning at the top of the screen when your threat passes the tank's, just before the mob turns on you. It yields to Omen and ThreatClassic2 when either is loaded.
- **Settings that carry over.** If you used the range strip or Pull warning in Tweaks Forever, those options are copied on first login. The strip itself stays on, since that is what you installed HUD Forever for.

## Usage

Open the settings with `/hud` or `/hudforever`, then **Options → AddOns → HUD Forever**. The strip and Pull warning are on by default, and the threat bar is off.

- `/hud report` shows a report to copy into a bug report.
- `/hud issue` opens a filled-in GitHub issue.
- `/hud help` lists these commands.

For a bug report, paste `/hud report`.

Translated into German, Spanish (EU and MX), French, Korean, Portuguese (Brazil), Russian and Chinese (Simplified and Traditional). [Suggest a translation](https://github.com/cjber/hud-forever/issues/new?template=translation.yml).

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

<!-- forever-credits:start -->

Thanks to everyone who reports a bug or asks for a feature.

<!-- forever-credits:end -->

Source code and issues: [github.com/cjber/hud-forever](https://github.com/cjber/hud-forever). Licence: GPL-3.0-or-later.

Built with AI assistance.

HUD Forever puts your swing timers and a range strip in one block where the game's swing timers sit. The strip shows whether your target is in melee, in the dead zone or in range of your ranged attacks, and names the band it stands in. A threat bar and a pull warning are there for group play.

![A warrior's main hand and off hand swing bars filling, with the Melee segment lit yellow and Melee named under the strip](https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/swingbars.png)

Preview: a warrior with two weapons in melee, at the narrowest Width setting. Each swing fills its bar, and the strip lights the reach your target is in.

![A hunter's ranged and main hand swing bars with the range strip below, in melee, the dead zone, Auto Shot range and too far](https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/rangestrip.png)

Preview: four ranges on one hunter: the lit segment and the label under it say which attack reaches. A swing that cannot reach goes grey with red text.

![The range strip for every class, from melee to each class's longest reach](https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/rangestrip-classes.png)

Preview: each class lists the reaches of the attacks it knows, from melee to its longest.

![The threat bar at 45 percent in green, 92 percent in orange, Tanking at 100 percent, and a grey question mark](https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/threatbar.png)

Preview: the threat bar is off by default. It turns orange from 80 percent.

These images are generated previews of the HUD Forever UI.

## Features

- **Swing bars.** Main hand, off hand and ranged, each with its own option. They show in combat, and a weapon swap restarts a running swing at the new weapon's speed.
- **Range strip.** Up to three segments: Melee, the dead zone a minimum range leaves, and your ranged attacks. The segment that reaches your target lights up.
- **Band label.** The band's name in its colour under the strip. Segment names can be turned off too, which leaves bars only.
- **Threat bar.** Off by default. Your threat on your target, green below 80 percent, orange from 80, and Tanking at 100.
- **Pull warning.** In a group, a warning at the top of the screen when your threat passes the tank's, just before the mob turns on you. It stays quiet while Omen or ThreatClassic2 is loaded.
- **Move and size it.** Unlock shows a drag handle above the block. Width and scale sliders change the whole block, and Reset position puts it back where the game's swing timers sit.
- **Settings from Tweaks Forever.** If you used the range strip or Pull warning in Tweaks Forever, those options carry over on first login.

A band is named only when the game's range answers leave one possible band. Where the game keeps threat hidden, the threat bar shows a grey question mark and the pull warning stays quiet.

## Usage

Type `/hud` or `/hudforever`, or open **Options > AddOns > HUD Forever**. The swing bars, range strip and Pull warning are on by default; the threat bar is off. To move the HUD, turn Unlock on, drag the handle, then turn Unlock off. If the game's own swing timers still show next to yours, open Edit Mode and set Swing Timer to Hidden.

For a bug report, paste `/hud report`.

Translated into German, French, Spanish, Brazilian Portuguese, Russian, Korean and Chinese (machine translated; corrections welcome through the [translation form](https://github.com/cjber/hud-forever/issues/new?template=translation.yml)).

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

Free, with nothing locked behind it. If it saves you time, you can [sponsor me on GitHub](https://github.com/sponsors/cjber), which takes no fees, or [buy me a coffee on Ko-fi](https://ko-fi.com/cjber). For help and each day's release notes, [join me on Discord](https://discord.gg/FpHugGxRJY).

[![Join me on Discord](https://raw.githubusercontent.com/cjber/hud-forever/main/docs/discord-button.png)](https://discord.gg/FpHugGxRJY) [![Sponsor me on GitHub](https://raw.githubusercontent.com/cjber/hud-forever/main/docs/github-sponsors-button.png)](https://github.com/sponsors/cjber) [![Support me on Ko-fi](https://raw.githubusercontent.com/cjber/hud-forever/main/docs/kofi-button.png)](https://ko-fi.com/cjber)

Source code and issues: [github.com/cjber/hud-forever](https://github.com/cjber/hud-forever). Licence: GPL-3.0-or-later.

Built with AI assistance.

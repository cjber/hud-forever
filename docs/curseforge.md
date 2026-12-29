HUD Forever shows which attacks can reach your target and warns you when you risk pulling it away from your group. One download works on WoW Retail and WoW: Forever.

On Retail, the strip lights up spells in your spellbook as you move into range. On Forever, it shows melee and ranged attacks alongside your swing timers.

![A warrior's main hand and off hand swing bars filling, with the Melee segment lit yellow and Melee named under the strip](https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/swingbars.png)

On Forever, a warrior in melee range can track both weapons at the narrowest width.

![A hunter's ranged and main hand swing bars with the range strip below, in melee, the dead zone, Auto Shot range and too far](https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/rangestrip.png)

A Forever hunter sees which attack reaches at four distances. A swing that cannot reach goes grey with red text.

![The range strip for every class, from melee to each class's longest reach](https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/rangestrip-classes.png)

The Forever strip shows each class's attacks in order of reach.

![The threat bar at 45 percent in green, 92 percent in orange, Tanking at 100 percent, and a grey question mark](https://raw.githubusercontent.com/cjber/hud-forever/main/docs/screenshots/threatbar.png)

The Forever threat bar shows low threat, high threat, Tanking and a hidden value.

These images are generated previews of the HUD Forever UI.

## Features

- **Retail range strip.** See one spell for each range, shortest first. Each spell lights up when it can reach your target, even if it is off your action bars. The label names the first lit spell.
- **Forever range strip.** See melee reach, the dead zone left by a minimum range and your ranged attacks. The label names the band when the range checks agree.
- **Forever swing bars.** Track main hand, off hand and ranged swings in combat. A weapon swap restarts a running swing at the new speed.
- **Threat bar.** Turn it on to see your threat as a percentage. The bar turns orange at 80 percent and shows Tanking in green when you hold the target.
- **Pull warning.** In a group, a message appears at the top of the screen once when you get close to pulling your target. The warning stays quiet while Omen or ThreatClassic2 is loaded.
- **Layout.** Drag and resize the whole block. Hide the label and segment names to keep just the bars.

Retail hides the strip when no spell gives a range answer. When the game hides threat numbers, the Retail bar disappears and the Forever bar shows a grey question mark. The warning needs only your threat status.

## Usage

Type `/hud` or `/hudforever`, or open **Options > AddOns > HUD Forever**. The range strip and pull warning start on. The threat bar starts off. On Forever, swing bars start on too. To move the HUD, turn Unlock on, drag the handle, then turn Unlock off. Reset position returns it to the starting spot above the action bars.

On Forever, open Edit Mode and set Swing Timer to Hidden if you see two sets of timers.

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

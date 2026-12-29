# HUD Forever on WoW Retail

Type `/hud` to move the HUD or turn on the threat bar. Target an enemy to see which spells reach it.
The range strip and group pull warning start on. Swing timers are available on WoW: Forever only.

## What the HUD adds

The references below use Blizzard's Retail UI source for build `12.1.7.71586` and Forever source for
`1.60.1.70425` (`version.txt:1` in each tree). Paths start at `Interface/AddOns/`. API filenames are
under `Blizzard_APIDocumentationGenerated/`. References are for Retail unless marked Forever.

| Feature | What the game supplies | What the player sees |
|---|---|---|
| Range strip | `C_Spell.IsSpellInRange` answers yes, no or no valid check. Its contract lists no combat restriction on the result. See `SpellDocumentation.lua:965-979` and `UnitDocumentation.lua:763-775`. | The game colours individual action buttons and cooldown icons. The strip groups known spells by reach, including spells off the bars. See `Blizzard_ActionBar/Shared/ActionButton.lua:1288-1306` and `Blizzard_CooldownViewer/CooldownViewer.lua:733-740`. |
| Threat bar | The player can generally read detailed threat against a non-boss. Boss numbers can be private. See `UnitDocumentation.lua:1086-1105`, `SecretPredicatesDocumentation.lua:165-167` and `SecretPredicateAPIDocumentation.lua:415-428`. | The target frame shows raw threat or the tank's lead. The movable HUD uses scaled threat and turns orange at 80 percent unless you are tanking. It hides when the value is private or missing. See `Blizzard_UnitFrame/Mainline/TargetFrame.lua:36-57` and `Blizzard_UnitFrame/Mainline/UnitFrame.lua:1028-1043`. |
| Pull warning | Threat status for player and target is generally readable even for bosses. See `UnitDocumentation.lua:3279-3293,4889-4908`, `SecretPredicatesDocumentation.lua:160-162` and `SecretPredicateAPIDocumentation.lua:398-411`. | Compact frames use the same colour for states 1 and 2. Combat audio can announce being targeted. The HUD gives one group warning at state 1, even if the percentage is private. See `Blizzard_UnitFrame/Shared/CompactUnitFrame.lua:588-596,611-621,1010-1024` and `Blizzard_CombatAudioAlerts/Blizzard_CombatAudioAlertManager.lua:1238-1251`. |
| Swing timers | The swing frame loads only on Forever. Retail documents swing types and attack speeds but supplies no corresponding swing start event. See `Blizzard_SwingTimer/Blizzard_SwingTimer.toc:1-7`, `SwingTimerDocumentation.lua:1-26`, `UnitDocumentation.lua:682-696` and Forever's `SwingTimerDocumentation.lua:5-35,40-64`. | A countdown would need a reliable start for each weapon. The HUD leaves it out on Retail. Public combat log events carry restrictions, the secure reader requires secure code and the internal reader documents no swing payload. See `CombatLogDocumentation.lua:122-135`, `CombatLogSecureDocumentation.lua:5-6,45-50` and `CombatLogInternalDocumentation.lua:5-28`. |

## Range checks

The strip reads the player's visible spellbook lines, skips passive and off-spec entries and uses each known
or book-listed hostile spell's active ID. It groups spells with the same minimum and maximum range. The shortest maximum comes
first. Each group shows the first spell in book order with a readable answer. A false answer leaves its segment
unlit. A missing or private answer cannot tell the player how far away an enemy is.

The label names the first lit spell or says **Out of range** when every displayed spell answers no. With no
answers, the strip disappears. It makes no estimate of distance, melee reach or a dead zone.

See `SpellBookDocumentation.lua:137-143,290-304,486-499,738-752,968,1012-1040`,
`SpellBookConstantsDocumentation.lua:27-31,42` and `SpellDocumentation.lua:433-447,917-930,1200-1211`.

## Threat and privacy

The pull warning uses the same state as on Forever. It can repeat after state 0, a target change or leaving
combat. Blizzard groups the two middle states as gaining or losing threat. The status alone gives no exact
percentage or time until an enemy changes target. Private status suppresses the warning. A private name leaves
the warning anonymous. See `UnitDocumentation.lua:2489-2502` and `FrameScriptDocumentation.lua:48-79`.

## Client selection

One TOC lists interfaces `16001, 120107`. The game loads `Core/Retail.lua` and `UI/RetailRangeStrip.lua` for
`standard`. The first file sets `ns.isRetail`. Only `camelot` loads the swing bars, their range checks and the
Forever strip. See `Blizzard_Settings_Shared/Blizzard_Settings_Shared.toc:12-13` for Blizzard's file conditions.

Both games share the layout, threat code and settings page. The swing options, Edit Mode reminder and one-time
settings import from Tweaks Forever belong to Forever. Run the two client scenarios in [AGENTS.md](../AGENTS.md)
to check both load lists with simulated combat data.

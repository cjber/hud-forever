# Threat data on WoW: Forever

What an addon can read about threat on WoW: Forever, which of it the client may keep secret, whether the pull
threshold is exposed, and what Tweaks Forever's pull warning reads today. Answers issue #6 (part of #3).

Sources: client UI source build `1.60.1.70425` (`wow-ui-source/version.txt`), paths below relative to
`wow-ui-source/Interface/AddOns/`; `tweaks-forever` at `b2e59d88`. Forever loads as game type `camelot` in the
`Mainline` family (`forever-core/.agents/skills/wow-forever-addon/tooling/forever_sim/loader.lua:2`, `:42`), so
`[Family]` files resolve to `Mainline/` (`Blizzard_UnitFrame/Blizzard_UnitFrame.toc:26`).

## The API

| Call | Returns | Secret when | Doc |
| --- | --- | --- | --- |
| `UnitThreatSituation(unit [, mob])` | `status` 0 to 3, or nil | threat **state** restricted | `Blizzard_APIDocumentationGenerated/UnitDocumentation.lua:3279-3294` |
| `UnitDetailedThreatSituation(unit, mob)` | `isTanking, status, scaledPercentage, rawPercentage, rawThreat`; may return nothing | threat **values** restricted | `UnitDocumentation.lua:1086-1106` |
| `UnitThreatPercentageOfLead(unit, mob)` | percent of the next highest, or nil | threat values restricted | `UnitDocumentation.lua:3262-3277` |
| `UnitThreatLeadSituation(unit, mob)` | 0 to 3 (none, yellow, orange, red) for how far above second place; always red when not first | threat state restricted | `UnitDocumentation.lua:3244-3260` |
| `GetThreatStatusColor(status)` | r, g, b | never | `Blizzard_APIDocumentationGenerated/ThreatDocumentation.lua:10-25` |
| `IsThreatWarningEnabled()` | bool | never | `ThreatDocumentation.lua:27-34` |

Every unit-taking call is `SecretArguments = "AllowedWhenUntainted"` (for example `UnitDocumentation.lua:1090`,
`:3282`): addon (tainted) code may not pass a secret unit token in.

Events: `UNIT_THREAT_SITUATION_UPDATE` and `UNIT_THREAT_LIST_UPDATE`, each with only a `unitTarget` payload
(`UnitDocumentation.lua:4889-4910`). No event carries a threat number; a handler re-queries. The `Threat` system has no
events of its own (`ThreatDocumentation.lua:37-39`). There is no threat-list enumeration API: the only `Threat`
functions in the generated docs are the six above.

The docs do not define `status` beyond `UnitThreatLeadSituation`'s text. Blizzard's own frames treat nil as "not on
the threat list" (`Blizzard_UnitFrame/Shared/CompactUnitFrame.lua:564-566`), 1 and 2 as "gaining" and 3 as "high"
(`CompactUnitFrame.lua:588-592`), and 2 as orange (`Blizzard_UnitFrame/Mainline/UnitFrame.lua:1038`).

## What comes back secret

Two predicates, documented by unit pair, not by combat state:

- **State** (`UnitThreatSituation`, `UnitThreatLeadSituation`): "Queries where only one unit token is specified, or
  where one unit token is the player, their pet, or an ally while the other is a nameplate, boss, target, etc., are
  generally not secret." (`Blizzard_APIDocumentationGenerated/SecretPredicatesDocumentation.lua:155-158`)
- **Values** (`UnitDetailedThreatSituation`, `UnitThreatPercentageOfLead`): the same, except the other unit must be "a
  non-boss or nameplate target" (`SecretPredicatesDocumentation.lua:160-163`). So `player` vs a boss is the documented
  case where the percentages and raw threat may come back secret while the status stays readable.

An addon can ask before reading: `C_Secrets.ShouldUnitThreatStateBeSecret(unit [, mobUnit])` and
`C_Secrets.ShouldUnitThreatValuesBeSecret(unit, mobUnit)`
(`Blizzard_APIDocumentationGenerated/SecretPredicateAPIDocumentation.lua:398-430`). The source says "generally", so
the predicate, not the table above, is the authority at run time.

`ns.Readable(value)` returns the value when `canaccessvalue(value)` is true, else nil
(`hud-forever/Core/Secret.lua:18`, same as `tweaks-forever/Core/Secret.lua:18-23`; `canaccessvalue` at
`Blizzard_APIDocumentationGenerated/FrameScriptDocumentation.lua:65-69`). It checks one value: wrapping a
multi-return call keeps only the first return. Each of `UnitDetailedThreatSituation`'s five returns needs its own
`ns.Readable`.

For `player` against `target` (the strip's case), both predicates say generally not secret, so status and the numbers
should read, except on bosses for the numbers.

## Pull threshold (110 percent melee, 130 percent ranged)

Not exposed. No API, constant or string in the UI source names a pull multiplier: the threat docs above are the
whole surface, and no threat code in Blizzard's files applies a 1.1 or 1.3 factor. What exists:

- `UnitThreatSituation` (and `UnitDetailedThreatSituation`'s `status`) already folds the threshold in: Blizzard
  treats 1 as "about to gain threat" (`CompactUnitFrame.lua:589`, comment "You're about to gain or lose threat").
- `scaledPercentage` and `rawPercentage` are both returned (`UnitDocumentation.lua:1102-1103`) but undocumented.
  Blizzard's numeric threat indicator shows `rawPercentage` when not tanking and `UnitThreatPercentageOfLead` when
  tanking (`Mainline/UnitFrame.lua:1030-1034`), and never shows `scaledPercentage`.

So a "percent to pull" must be derived. If `scaledPercentage` is threat against the pull point (100 means it pulls)
and `rawPercentage` is threat against the holder, then `rawPercentage / scaledPercentage` is the multiplier in play
(1.1 or 1.3), with no range check of our own. That reading of the two fields is an **unverified hypothesis**: the
source does not define them, and whether Forever keeps the 110/130 rule at all is not in the UI source. It needs one
in-game check (a melee and a ranged pull on a non-boss target, logging both percents) before anything ships on it.

## What the pull warning reads today

`tweaks-forever/Features/PullWarning.lua`:

- Reads only `ns.Readable(UnitThreatSituation("player", "target"))` (`:40`), a state query, the least restricted
  kind. No percentages.
- Warns once when status is 1, "someone else holds the mob but you are above them" (`:26-28`, `:41`), and only in a
  group (`:36`). Status 0 re-arms it (`:43-45`); 2 and 3 keep it spent (`:42`).
- A secret status reads as nil and does nothing (`:33-34`).
- Re-checks on `UNIT_THREAT_SITUATION_UPDATE` for `player`, `UNIT_THREAT_LIST_UPDATE` for `target` (`:60-61`), and
  resets on `PLAYER_TARGET_CHANGED` and `PLAYER_REGEN_ENABLED` (`:62-68`).
- Reads `ns.Readable(UnitName("target"))` for the alert text (`:52`).

## For the strip

- A threat cue on `player` vs `target` can use `UnitThreatSituation` alone, as the pull warning does, through
  `ns.Readable`, driven by the two threat events (no ticker needed).
- A numeric "distance to pull" needs `UnitDetailedThreatSituation`, each return wrapped, and must hide on bosses
  when `C_Secrets.ShouldUnitThreatValuesBeSecret("player", "target")` is true.
- Do not hard-code 110/130: derive the multiplier from the two percents once the in-game check confirms their
  meaning.

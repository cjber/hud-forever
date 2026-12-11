# Rival swing, range and threat addons

Private research for #7 (map #3). Ideas only: no code was read or copied from any addon, and rival names stay out of
anything public. Web pages were read one at a time on 2026-12-11 through a cloud browser; download counts and dates are
what each page showed that day. Client facts come from the UI source of build 1.60.1.70425
(`wow-ui-source/version.txt`), cited relative to `Interface/AddOns/`.

## What the client already gives us

- **A native swing timer, Forever only.** `Blizzard_SwingTimer` loads only on this flavor
  (`Blizzard_SwingTimer/Blizzard_SwingTimer.toc:2`, `AllowLoadGameType: camelot`;
  `Blizzard_SettingsDefinitions_Frame/Camelot/InterfaceOverrides.lua:56-58`). Three bars, `SwingTimerMainHandFrame`,
  `SwingTimerOffHandFrame`, `SwingTimerRangedFrame` (`Blizzard_SwingTimer/Blizzard_SwingTimer.xml:56,69,82`), drawn
  from the atlases `ui-swingtimerbar-background`, `-frame`, `-pip` and `-filling-mainhand/offhand/ranged`
  (`Blizzard_SwingTimer.xml:16,17,28,63,76,89`). One checkbox turns them on, the `showSwingTimer` CVar
  (`Blizzard_SettingsDefinitions_Frame/AdvancedOptions.lua:372-382`).
- **Edit Mode owns their layout:** scale 50 to 200, opacity 50 to 100, width 213 to 852, height 15 to 60, bar title,
  time text, and visibility Always / In combat / Hidden
  (`Blizzard_EditMode/Shared/EditModeSettingDisplayInfo.lua:777-856`). Anchoring is Edit Mode plus
  `BottomManagedFrameTemplate` (`Blizzard_SwingTimer.xml:10,57`).
- **Swings come from the server, not the combat log.** `PLAYER_SWING` carries `swingDuration` and `swingType`
  (`Blizzard_APIDocumentationGenerated/SwingTimerDocumentation.lua:43-51`); the game's bar resets on it
  (`Blizzard_SwingTimer.lua:142-146`) and resizes on `WEAPON_SLOT_CHANGED` and `UNIT_ATTACK_SPEED`
  (`Blizzard_SwingTimer.lua:151-155,317-328`). There is no event for parry haste, queued abilities or clipped Auto
  Shot: anything beyond "a swing landed, the next is due in N s" is the addon's own inference.
- **Auto attack range is a first-class answer.** `C_SwingTimer.IsTargetWithinSwingRange` returns nil when no check
  could be made, and "Nil must not be treated as out of range" (`SwingTimerDocumentation.lua:23-36`).
  `PLAYER_SWING_RANGE_UPDATE` fires only for swing types with a check enabled through `EnableRangeCheck`
  (`SwingTimerDocumentation.lua:10-21,53-64`). The game enables it only while its own bar would handle swings
  (`Blizzard_SwingTimer.lua:209-215,379-387`), so turning the game's timers off also turns its range check off. The
  game shows out of range as 0.4 alpha and red labels (`Blizzard_SwingTimer.lua:2,408-431`).
- **The game's bar is idle when idle.** It registers `PLAYER_SWING` only while some bar handles swings
  (`Blizzard_SwingTimer.lua:65-89`) and runs `OnUpdate` only between a swing and its end
  (`Blizzard_SwingTimer.lua:302-305,330-365`). It also catches the first swing of combat by handling the event while
  hidden in In combat mode (`Blizzard_SwingTimer.lua:195-199`).
- **Range answers and secrecy.** `C_Spell.IsSpellInRange` accepts secret arguments even from tainted code and returns
  nil for an invalid check (`Blizzard_APIDocumentationGenerated/SpellDocumentation.lua:947-962`).
  `C_Item.IsItemInRange` (`ItemDocumentation.lua:1549-1563`), `CheckInteractDistance`
  (`PlayerScriptDocumentation.lua:113-127`) and `UnitDistanceSquared` (`UnitDocumentation.lua:1107-1121`) accept
  secret arguments only from untainted code. `UnitInRange` returns secrets (`UnitDocumentation.lua:1699-1714`).
- **Threat is restricted on this flavor.** `UnitDetailedThreatSituation` and `UnitThreatPercentageOfLead` are
  secret when threat values are restricted (`UnitDocumentation.lua:1085-1105,3261-3276`); `UnitThreatSituation`
  when threat state is restricted (`UnitDocumentation.lua:3278-3293`). The client says ahead of time whether a read
  will be secret: `C_Secrets.ShouldUnitThreatValuesBeSecret(unit, mobUnit)`
  (`Blizzard_APIDocumentationGenerated/SecretPredicateAPIDocumentation.lua:414-427`, and the state variant just above
  it). The game's target frame already shows a numeric threat badge behind the `threatShowNumeric` CVar, switching to
  percent of lead when tanking and orange for a tank who lost aggro (`Blizzard_UnitFrame/Mainline/UnitFrame.lua:1028-1040,1098-1104`).

## Swing timers

Pages read:

- https://www.curseforge.com/wow/addons/better-swing-timer-betterswingtimer (Forever only, 72,025 downloads,
  release 2026-12-07): separate main-hand, off-hand and ranged bars; width, height, spacing; gradient, background and
  border colours; optional time text; move and lock; a test mode; optional Attack and Auto Shot cooldown swipes; macro
  support; an option to hide the game's timer; a minimap button; its own settings window. Comments ask for a pre-swing
  or cast bar overlay and account-wide profiles, and report lost tracking with a weapon proc (Pendulum of Doom) and
  failures after weapon swaps.
- https://www.curseforge.com/wow/addons/super-swing-timer (Classic, TBC, Titan, Forever, 19,914 downloads,
  release 2026-11-27): bars plus enemy swing, class rotation helpers, target debuff bars, a power bar and an
  800 x 1100 settings dashboard. Comments: wants to turn debuff icons off, the settings window breaks at 1920 x 1080,
  the timer is hard to move; also "exectly what I wanted from a swing timer".
- https://www.curseforge.com/wow/addons/swing-ring (Forever, 180 downloads): swing rings around the cursor with GCD,
  ring size, thickness, opacity, cursor offset, and a live preview. No comments yet.
- https://github.com/Ralgathor/4everSwingTimer (last commit 2026-11-09): separate movable bars, highlight of a queued
  next-melee ability, parry-haste and ranged-haste feedback, pauses, clipped swings and movement-cancelled Auto Shot.
  Its one open issue: queued attacks are not shown for ranks above 1.
- https://github.com/ssdeanx/SwedgeTimer (last commit 2026-12-10): "cycle-accurate" melee and Auto Shot, flavor
  detection, resource and cooldown HUD, rotation guidance and a practice mode.
- A third CurseForge run reached https://www.curseforge.com/wow/addons/weaponswingtimer-queuing (120 comments) and
  https://www.curseforge.com/wow/addons/my-swing-timer before the browser failed (filed as
  agent-labs-dev/fastbrowse#1693); nothing from those pages is used here.

What players value: separate bars they can move, a quick way to see changes (test mode, live preview), hiding the
game's own bar, an Auto Shot window, and the queued ability shown on the bar. What they complain about: losing track
after a weapon swap or proc, oversized settings windows, hard-to-move frames, and feature bloat they cannot switch off.

## Range

- https://www.curseforge.com/wow/addons/range-display (all flavors incl. Forever, 4,107,718 downloads, v6.3.7
  2026-10-03): a yard estimate from spell, item and interact checks, interact only as fallback; units target, focus,
  pet, mouseover; per range section colours and sounds. Comments: "It does not seem accurate", "it doesnt work in
  dungeons", and "exactly what i was looking for".
- https://www.curseforge.com/wow/addons/good-range-target-distance-range-finder (TBC, Forever, Retail, 144,903
  downloads, v0.13.0 2026-12-08): interpolates a yard number from movement between the game's range steps; Tape,
  Label + Number, Label or Number layouts; can attach to the target nameplate. The author says readings are rough past
  40 yards "because the game hides most range checks".
- https://www.curseforge.com/wow/addons/forever-simple-range (Forever only, 11,355 downloads, 0.26.0 2026-12-08):
  range checks the character has, casts nothing; target, focus, mouseover and nameplate readings, distance colours,
  estimated aggro radius on hostile nameplates. One comment reports a severe FPS drop.

What players value: one glance answer, colour per band, sound on entering a band. What they complain about: numbers
that look precise but are not, readings that stop in instances (item and interact checks there need untainted calls
on this client, see above), and frame rate.

## Threat

- https://www.curseforge.com/wow/addons/threatclassic2 (all flavors incl. Forever, 14,115,814 downloads, 2.80
  2026-11-28; also https://addons.wago.io/addons/threatclassic2): bars for the target's threat list, self always
  shown, a pull line at 110% melee / 130% ranged, optional TPS and time to pull, warnings, out-of-melee styling. Notes
  no data until the player is on the mob's threat table and restricted combat data on modern clients. Comments: keep
  bars visible at zero threat, reordering bars is distracting, a Mac window jump on resize.
- https://www.curseforge.com/wow/addons/nkthreat (Forever and others, 184,824 downloads, v2.21.0 2026-12-07): list,
  pull thresholds, role-based flash, sound and text warnings, nameplate and unit-frame badges, 11 themes. Its page says
  that on Forever boss-fight ranks, TPS, time to pull, the pull bar and the tank warning are unavailable. Comments
  record a taint error fixed in 2.19.3 and an enemy list that only works with nameplates on.
- https://www.curseforge.com/wow/addons/threatwallforever (Forever only, 7,414 downloads, 0.8 2026-11-20): threat
  percent on enemy nameplates, a group "wall", tank lead and second-tank detection, aggro warnings, no group sync
  because the game restricts threat values. Comments praise the tank view.
- https://addons.wago.io/addons/threat-plates (Forever and others, 2026-12-01): threat colour on nameplates, per spec
  profiles.

What players value: their own number always visible, a clear pull line, a warning before pulling, a tank view of who
is close. What the client allows: whatever `ShouldUnitThreatValuesBeSecret` reports readable; several rivals ship
features that go dark on Forever in exactly the fights that matter.

## Ideas for HUD Forever

1. **Drive swing bars from `PLAYER_SWING`, mirror the game's resets.** Reset on `WEAPON_SLOT_CHANGED` and
   `UNIT_ATTACK_SPEED` the way the game does (`Blizzard_SwingTimer.lua:151-155,317-328`); this is the weapon-swap and
   proc complaint fixed at the source. Handle the event while hidden so the first swing of combat counts
   (`Blizzard_SwingTimer.lua:195-199`).
2. **Replace, do not hide by force.** The game's bars are Edit Mode and bottom-managed frames; switching them off is
   the player's `showSwingTimer` setting or Edit Mode's Hidden. Calling `Hide` on them or reanchoring them breaks
   WFA-38 and the managed layout. When the game's bars are off, the HUD must enable its own swing range check, as the
   strip already does (`UI/RangeStrip.lua:820-840`).
3. **Reuse the game's look:** its swing timer atlases tinted, 0.4 alpha and red labels for out of range, so the HUD
   reads as the game's own bars with more on them.
4. **Settings stay small:** one page in the game's settings panel, a live preview while it is open, and the Edit Mode
   style ranges above for size. Rivals' oversized windows and missing move handles are the top layout complaint.
5. **Range stays as bands, not yards.** Every yard number in rivals is an estimate players call inaccurate; the strip's
   band names from the client's own answers are the honest version. Treat nil as unknown, never as out of range
   (`SwingTimerDocumentation.lua:35`), and prefer `C_Spell.IsSpellInRange`, the one range call safe from tainted code.
   A sound or flash on entering a chosen band is the one rival feature worth adding (options only, no chat).
6. **Hunter Auto Shot window** is the class extra most asked for: the ranged bar already gets `PLAYER_SWING` with
   `Ranged`; a marker for the last moment to stop moving is an inference and needs an in-game check before shipping.
   Queued ability highlight must match by spell name or every rank, not rank 1's ID (the open rival issue above).
7. **Threat bar (#2): the player's own line only.** Check `ShouldUnitThreatValuesBeSecret("player", "target")` first;
   when secret, show nothing rather than zero or a stale value, and say why once in the tooltip. When readable, show
   percent with a pull line at 110% in melee and 130% at range, decided by the strip's melee answer. Keep the bar at
   zero instead of hiding it (a rival comment). No TPS, no ETA, no group list, no sync: the client withholds the data
   and the suite has no peer sharing.
8. **Performance:** no `OnUpdate` while no swing is running (as the game does), one shared ticker for the strip only
   while it shows. A range rival's FPS complaint is the reminder.

## Not settled here

- Whether the game's numeric threat badge (`threatShowNumeric`) already covers enough that the threat bar should stay
  off by default.
- Parry haste and clipped Auto Shot: no client event carries them; any display is inference to test in game first.

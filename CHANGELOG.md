# Changelog

All notable changes to HUD Forever are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Fixed

- **The settings page reads clearly about the game's swing timers.** The instruction to hide them in Edit Mode is now
  a row with a greyed-out (disabled) button under the swing bar options, instead of an empty heading at the bottom of
  the page. (cjber/hud-forever#58)

## [1.0.0] - 2026-12-18

<!-- discord-image: docs/screenshots/swingbars.png -->

### Changed

- **The HUD is smaller and lighter.** It is 360 wide, with thinner bars and strip segments set 2 apart and the
  game's small font, so a hunter's bars and range strip fit in about 61 high instead of 146. If you never moved the
  Width slider, the HUD takes the new width on your next login; any other width you set is kept (a width of exactly
  480 is read as the old default).
- **HUD Forever has its own icon.** The addon list and the addon compartment show a gold crossed sword and arrow in
  the Forever family frame, so it is easy to tell apart from the game's spell icons.

## [0.2.2] - 2026-12-16

<!-- forever-core-sync -->

- Ships with the same shared code as your other Forever addons, so they keep working together.

## [0.2.1] - 2026-12-15

<!-- forever-core-sync -->

- Ships with the same shared code as your other Forever addons, so they keep working together.

## [0.2.0] - 2026-12-14

<!-- discord-image: docs/screenshots/rangestrip.png -->

### Added

- **One combat HUD.** Swing bars, the range strip and an optional threat bar sit in one block with a 5 gap, at the
  game's swing timer spot. Unlock shows a drag handle, dragging saves the spot, Reset position restores it, and width
  and scale sliders change the whole block.
- **Swing bars.** Main hand, off hand and ranged, each with its own option and shown in combat. A weapon swap restarts
  a running swing at the equipped speed, and a swing that cannot reach the target goes grey with red text.
- **Threat bar.** Off by default. It shows your threat on the target, green below 80 percent and orange from 80, or
  Tanking at 100 percent, and a grey question mark when the game keeps threat secret.
- **Stat bar look.** Every bar and strip segment uses the game's own stat bar frame with a tinted fill. Swing and threat
  bars are 40 high, in a block 480 wide by default.

### Changed

- **The range strip joins the block.** It no longer docks under the game's swing timers and takes the block's width.
- **Game swing timers stay untouched.** While your swing bars are on and the game's timers still show, the settings
  page asks you to set Swing Timer to Hidden in Edit Mode.
- **Three segments at most.** The range strip shows Melee, Dead zone when you have one, and one ranged segment named
  for the reach your target is in.
- Ships with the same shared code as your other Forever addons, so they keep working together.

### Fixed

- **Pull warnings no longer cause errors with boss messages.** They now show just below the game's raid warnings.
  (cjber/hud-forever#23)

### Removed

- **Show icons.** The strip no longer draws attack icons, so its segments read as plain bars.

## [0.1.0] - 2026-12-11

<!-- discord-image: docs/screenshots/rangestrip.png -->

### Added

- **Range strip.** Shows which of your attacks reach your target, from melee out to your longest reach, with a dead
  zone where a minimum range leaves a gap. It follows the swing timers or sits near the lower centre of the screen.
- **Show icons.** Each segment starts with its attack's icon: your weapon for Melee, the spell for the ranged reaches.
- **Show band label.** The band's name in its colour under the strip.
- **Show segment names.** Each segment names its attack, and turning icons, the band label and segment names off leaves
  bars only.
- **Pull warning.** In a group, a warning at the top of the screen when your threat passes the tank's. It yields to Omen
  and ThreatClassic2 when either is loaded.
- **Settings from Tweaks Forever.** On first login, the range strip's three options and Pull warning are copied from
  Tweaks Forever when that addon is installed, so existing settings carry over. The strip itself starts on.
- **One settings page.** `/hud` opens Options > AddOns > HUD Forever.

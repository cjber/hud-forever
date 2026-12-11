# Changelog

All notable changes to HUD Forever are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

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

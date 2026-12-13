#!/usr/bin/env python3
"""Fail when a README screenshot is older than what it shows (WFA-9, forever_tools.screens).

tools/screenshots.py renders the images at the sizes and colours the HUD's own source sets.
docs/screenshots/scenes/<image>.sha256 holds each image's hash beside a dump of that source; after a change to it,
render fresh images, look at them, then run `python3 tools/check_screenshots.py --record`.

    python3 tools/check_screenshots.py           # CI: fail on a stale image
    python3 tools/check_screenshots.py --record  # after a render
"""

import functools
import sys
from pathlib import Path

try:
    from tools.forever_tools import screens
except ModuleNotFoundError:
    from forever_tools import screens

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/screenshots"
SOURCES = (
    "UI/HUD.lua",
    "UI/Art.lua",
    "UI/SwingBars.lua",
    "UI/RangeStrip.lua",
    "UI/ThreatBar.lua",
    "Locales/enUS.lua",
    "Locales/phrases.txt",
)
SCENES = {
    name: functools.partial(screens.files, ROOT, SOURCES)
    for name in ("rangestrip.png", "rangestrip-classes.png", "threatbar.png")
}

if __name__ == "__main__":
    sys.exit(screens.main(OUT, SCENES))

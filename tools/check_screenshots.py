#!/usr/bin/env python3
"""Fail when a README screenshot is older than what it shows (WFA-9, forever_tools.screens).

The two range strip images were rendered from the strip's own source. docs/screenshots/scenes/<image>.sha256 holds each
image's hash beside a dump of the source it draws; after a change to that source, render a fresh image, then run
`python3 tools/check_screenshots.py --record`.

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
    "UI/RangeStrip.lua",
    "UI/Art.lua",
    "Locales/enUS.lua",
    "Locales/phrases.txt",
)
SCENES = {
    name: functools.partial(screens.files, ROOT, SOURCES) for name in ("rangestrip.png", "rangestrip-classes.png")
}

if __name__ == "__main__":
    sys.exit(screens.main(OUT, SCENES))

"""Render the README screenshots from the client's own UI art, at the sizes and colours the Lua source sets.

    uv run --project tools --frozen --group dev python tools/screenshots.py

Needs Pillow and the wowmock library (env FOREVER_CORE, default sibling forever-core checkout). Assets are fetched
from wago.tools once and cached under ~/.cache/wowmock/<build>/. Run `python3 tools/check_screenshots.py --record`
after looking at the images.
"""

import os
import re
import sys
from dataclasses import replace
from pathlib import Path

FOREVER_CORE = Path(os.environ.get("FOREVER_CORE", Path(__file__).resolve().parents[2] / "forever-core")).expanduser()
WOWMOCK = FOREVER_CORE / "tools" / "wowmock"
if not (WOWMOCK / "wowmock.py").is_file():
    sys.exit(f"wowmock.py not found in {WOWMOCK}; set FOREVER_CORE to the forever-core checkout")
sys.path.insert(0, str(WOWMOCK))

# wowmock resolves from $FOREVER_CORE/tools/wowmock at runtime (sys.path above), so ty cannot see it.
from wowmock import FONTS, FRIZQT, Font, Ui, scene  # ty: ignore[import-not-found]

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs" / "screenshots"
UI_ART_BUILD = "1.60.1.70124"
MARGIN = 28
# The lead is read as a thumbnail: a tight crop, drawn large.
LEAD_MARGIN, LEAD_SCALE = 12, 4
STATE_GAP = 24
CLASS_WIDTH, CLASS_GAP = 110, 8
WHITE = (1, 1, 1)


def numbers(text):
    return tuple(float(value) for value in text.split(","))


def constants(path, names):
    """The values of one `local A, B = 1, 2` line."""
    match = re.search(rf"^local {re.escape(names)} = ([\d., ]+)$", (ROOT / path).read_text(), re.M)
    if not match:
        sys.exit(f"{path}: no line `local {names} = ...`")
    values = numbers(match[1])
    return values[0] if len(values) == 1 else values


def colour(path, before):
    """The `{ r, g, b }` that follows `before`."""
    match = re.search(re.escape(before) + r"\{ ([\d., ]+) \}", (ROOT / path).read_text())
    if not match:
        sys.exit(f"{path}: no colour after `{before}`")
    return numbers(match[1])


WIDTH = constants("UI/HUD.lua", "DEFAULT_WIDTH")
MIN_WIDTH, _ = constants("UI/HUD.lua", "MIN_WIDTH, MAX_WIDTH")
BAR_HEIGHT = constants("UI/HUD.lua", "BAR_HEIGHT")
FRAME_HEIGHT, FILL_HEIGHT, BAR_INSET = constants("UI/Art.lua", "FRAME_HEIGHT, FILL_HEIGHT, BAR_INSET")
RIM_HEIGHT = constants("UI/Art.lua", "RIM_HEIGHT")
# UI/Art.lua Art.END_MARGIN: the frame's ends are native-width slices, so their transparent margin is fixed.
END_MARGIN = (FRAME_HEIGHT - RIM_HEIGHT) / 2
TEXT_INSET = constants("UI/SwingBars.lua", "TEXT_INSET")
OUT_OF_RANGE = constants("UI/SwingBars.lua", "OUT_R, OUT_G, OUT_B")
SWING_GREY = constants("UI/SwingBars.lua", "GREY_R, GREY_G, GREY_B")
# The strip's segments are the HUD's bar height (UI/RangeStrip.lua SEGMENT_HEIGHT).
SEGMENT_HEIGHT = BAR_HEIGHT
LABEL_HEIGHT, SEGMENT_GAP = constants("UI/RangeStrip.lua", "LABEL_HEIGHT, SEGMENT_GAP")
SEGMENT_TEXT_INSET = constants("UI/RangeStrip.lua", "SEGMENT_TEXT_INSET")
UNLIT = constants("UI/RangeStrip.lua", "UNLIT_R, UNLIT_G, UNLIT_B")
SPELL = constants("UI/RangeStrip.lua", "SPELL_R, SPELL_G, SPELL_B")
BANDS = {
    "Melee": colour("UI/RangeStrip.lua", "[MELEE] = "),
    "Dead zone": colour("UI/RangeStrip.lua", "[DEAD_ZONE] = "),
    "Too far": colour("UI/RangeStrip.lua", "[TOO_FAR] = "),
}
THREAT_INSET = constants("UI/ThreatBar.lua", "TEXT_INSET")
THREAT_GREEN = constants("UI/ThreatBar.lua", "GREEN_R, GREEN_G, GREEN_B")
THREAT_ORANGE = constants("UI/ThreatBar.lua", "ORANGE_R, ORANGE_G, ORANGE_B")
THREAT_GREY = constants("UI/ThreatBar.lua", "GREY_R, GREY_G, GREY_B")

# A warrior with two weapons in melee: both swings running, (fraction, time left, out of range).
WARRIOR = ("Melee", "Dead zone", "Charge")
WARRIOR_BARS = [("Main Hand", (0.35, "1.7", False)), ("Off Hand", (0.7, "0.5", False))]
# A hunter's bars, (fraction, time left, out of range) for the Ranged then the Main Hand swing, at each distance.
HUNTER = ("Melee", "Dead zone", "Auto Shot")
HUNTER_STATES = [
    ("Melee", (0, "0.0", True), (0.6, "1.2", False)),
    ("Dead zone", (0, "0.0", True), (0, "0.0", True)),
    ("Auto Shot", (0.45, "1.5", False), (0, "0.0", True)),
    ("Too far", (0, "0.0", True), (0, "0.0", True)),
]
# One row per class: the segments it shows and the band lit. The last segment names the reach the target is in, or the
# longest one while no reach is.
CLASSES = [
    ("Warrior", (0.78, 0.61, 0.43), WARRIOR, "Charge"),
    ("Rogue", (1.0, 0.96, 0.41), ("Melee", "Dead zone", "Shoot Bow"), "Dead zone"),
    ("Hunter", (0.67, 0.83, 0.45), ("Melee", "Dead zone", "Auto Shot"), "Auto Shot"),
    ("Druid", (1.0, 0.49, 0.04), ("Melee", "Dead zone", "Wrath"), "Wrath"),
    ("Paladin", (0.96, 0.55, 0.73), ("Melee", "Judgement"), "Judgement"),
    ("Mage", (0.41, 0.8, 0.94), ("Melee", "Fire Blast"), "Fire Blast"),
    ("Priest", (1.0, 1.0, 1.0), ("Melee", "Smite"), "Smite"),
    ("Warlock", (0.58, 0.51, 0.79), ("Melee", "Shadow Bolt"), "Shadow Bolt"),
    ("Shaman", (0.0, 0.44, 0.87), ("Melee", "Lightning Bolt"), "Melee"),
]
THREAT_STATES = [
    ("Threat", "45%", 0.45, THREAT_GREEN, WHITE),
    ("Threat", "92%", 0.92, THREAT_ORANGE, WHITE),
    ("Tanking", "100%", 1, THREAT_GREEN, WHITE),
    ("Threat", "?", 0, THREAT_GREY, THREAT_GREY),
]


def margin(height):
    """UI/Art.lua Art.Margin: the clear space the frame's atlas leaves around its visible rim."""
    return height * (FRAME_HEIGHT - RIM_HEIGHT) / 2 / FRAME_HEIGHT


# UI/HUD.lua GAP: rows overlap by the art's margins so their rims sit ROW_GAP apart.
GAP = constants("UI/HUD.lua", "ROW_GAP") - 2 * margin(BAR_HEIGHT)


def stat_bar(ui, canvas, x, y, width, height, fraction, tint):
    """UI/Art.lua Art.Place and Art.Progress: the frame, and the fill cropped to `fraction` inside the mask."""
    canvas.draw(ui.atlas("common-stat-bar-BG"), x, y, width, height)
    if fraction <= 0:
        return
    inset, fill_height = height * BAR_INSET / FRAME_HEIGHT, height * FILL_HEIGHT / FRAME_HEIGHT
    fill = ui.atlas("common-stat-bar-white").image
    fill = fill.crop((0, 0, max(1, round(fill.width * fraction)), fill.height))
    layer = ui.canvas(width, height)
    layer.draw(
        fill,
        inset,
        (height - fill_height) / 2,
        (width - 2 * inset) * fraction,
        fill_height,
        color=(*tint, 1),
        flip_v=True,
    )
    # SetAtlas slices the mask by its own margins, as it does the frame, so its ends keep their native size.
    mask = layer.sliced(ui.atlas("common-stat-bar-Mask"), *layer.image.size)
    layer.mask(mask, 0, 0, width, height)
    canvas.paste(layer, x, y)


def text_bar(ui, canvas, y, label, value, fraction, tint, text, inset):
    """A HUD row with its label at the left and its value at the right, `inset` inside the visible rim."""
    inset += END_MARGIN
    stat_bar(ui, canvas, 0, y, canvas.width, BAR_HEIGHT, fraction, tint)
    font = replace(FONTS["GameFontHighlightSmall"], color=text)
    canvas.text(inset, y, label, font, box_height=BAR_HEIGHT)
    canvas.text(inset, y, value, font, box_height=BAR_HEIGHT, justify="RIGHT", width=canvas.width - 2 * inset)


def swing_bar(ui, canvas, y, label, state):
    fraction, time, out = state
    tint = SWING_GREY if out else colour("UI/SwingBars.lua", f'L["{label}"], ')
    text_bar(ui, canvas, y, label, time, fraction, tint, OUT_OF_RANGE if out else WHITE, TEXT_INSET)


def range_strip(ui, canvas, x, y, names, band):
    """The strip and its band label, from `x` to the canvas's right edge."""
    total = canvas.width - x
    # UI/RangeStrip.lua Layout: neighbours overlap by the art's transparent ends.
    gap = SEGMENT_GAP - 2 * END_MARGIN
    width = (total - (len(names) - 1) * gap) / len(names)
    inset = END_MARGIN + SEGMENT_TEXT_INSET
    for index, name in enumerate(names):
        left, lit = x + index * (width + gap), name == band
        stat_bar(ui, canvas, left, y, width, SEGMENT_HEIGHT, int(lit), BANDS.get(name, SPELL))
        font = replace(FONTS["GameFontHighlightSmall"], color=WHITE if lit else UNLIT)
        canvas.text(left + inset, y, name, font, box_height=SEGMENT_HEIGHT, justify="CENTER", width=width - 2 * inset)
    font = replace(FONTS["GameFontNormalSmall"], color=BANDS.get(band, SPELL))
    canvas.text(x, y + SEGMENT_HEIGHT, band, font, box_height=LABEL_HEIGHT, justify="CENTER", width=total)


def swing_block(ui, width, bars, names, band):
    """The block in a fight: a row per swing bar, then the strip."""
    step = BAR_HEIGHT + GAP
    canvas = ui.canvas(width, len(bars) * step + SEGMENT_HEIGHT + LABEL_HEIGHT)
    for index, (label, state) in enumerate(bars):
        swing_bar(ui, canvas, index * step, label, state)
    range_strip(ui, canvas, 0, len(bars) * step, names, band)
    return canvas


def hunter_state(ui, band, ranged, main):
    return swing_block(ui, WIDTH, [("Ranged", ranged), ("Main Hand", main)], HUNTER, band)


def threat_state(ui, label, value, fraction, tint, text):
    canvas = ui.canvas(WIDTH, BAR_HEIGHT)
    text_bar(ui, canvas, 0, label, value, fraction, tint, text, THREAT_INSET)
    return canvas


def class_row(ui, name, tint, names, band):
    canvas = ui.canvas(CLASS_WIDTH + WIDTH, SEGMENT_HEIGHT + LABEL_HEIGHT)
    canvas.text(0, 0, name, Font(FRIZQT, 14, tint, (1, -1)), box_height=SEGMENT_HEIGHT)
    range_strip(ui, canvas, CLASS_WIDTH, 0, names, band)
    return canvas


def save(ui, name, canvases, columns, gap):
    """Lay equal canvases out in rows of `columns` over the game's backdrop."""
    layers = [
        (canvas, index % columns * (canvas.width + gap), index // columns * (canvas.height + gap))
        for index, canvas in enumerate(canvases)
    ]
    scene(ui, layers, MARGIN).save(OUT / name)


def main():
    large = Ui(build=UI_ART_BUILD, scale=LEAD_SCALE)
    lead = swing_block(large, MIN_WIDTH, WARRIOR_BARS, WARRIOR, "Melee")
    scene(large, [(lead, 0, 0)], LEAD_MARGIN).save(OUT / "swingbars.png")
    ui = Ui(build=UI_ART_BUILD, scale=2)
    save(ui, "rangestrip.png", [hunter_state(ui, *state) for state in HUNTER_STATES], 2, STATE_GAP)
    save(ui, "rangestrip-classes.png", [class_row(ui, *row) for row in CLASSES], 1, CLASS_GAP)
    save(ui, "threatbar.png", [threat_state(ui, *state) for state in THREAT_STATES], 2, STATE_GAP)


if __name__ == "__main__":
    main()

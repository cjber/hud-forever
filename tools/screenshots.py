"""Render the README screenshots from the client's own UI art.

    python3 tools/screenshots.py

Needs Pillow and the wowmock library (env FOREVER_CORE, default sibling forever-core checkout). Assets are fetched from
wago.tools once and cached under ~/.cache/wowmock/<build>/.
"""

import os
import sys
from dataclasses import replace
from pathlib import Path

from PIL import Image  # noqa: F401  (Pillow comes from the uv dev group)

FOREVER_CORE = Path(os.environ.get("FOREVER_CORE", Path(__file__).resolve().parents[2] / "forever-core")).expanduser()
WOWMOCK = FOREVER_CORE / "tools" / "wowmock"
if not (WOWMOCK / "wowmock.py").is_file():
    sys.exit(f"wowmock.py not found in {WOWMOCK}; set FOREVER_CORE to the forever-core checkout")
sys.path.insert(0, str(WOWMOCK))

# wowmock resolves from $FOREVER_CORE/tools/wowmock at runtime (sys.path above), so ty cannot see it.
from wowmock import FONTS, FRIZQT, Font, Ui, scene  # ty: ignore[import-not-found]

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs" / "screenshots"
MARGIN = 28
UI_ART_BUILD = "1.60.1.70124"

# Game's swing timer bars at the modern Edit Mode preset: Width 213 + the 213 slider minimum, Height 15 + the 15
# slider minimum. The strip's segments are 32 high with icons, and the band label row under them is 20.
RANGE_BAR_W, RANGE_BAR_H, RANGE_BAR_GAP = 426, 30, 6
RANGE_LABEL_H = 20
RANGE_SEGMENT_H, RANGE_SEGMENT_GAP = 32, 3
RANGE_ICON_GAP = 1
# UI/RangeStrip.lua's SEGMENT_TEXT_INSET: 3 clear on either side of a segment name.
RANGE_TEXT_INSET = 3
RANGE_COL_W = RANGE_BAR_W + 20
RANGE_CLASS_W = 110
RANGE_ROW_GAP = 10
RANGE_GOLD, RANGE_GREEN, RANGE_RED, RANGE_GREY = (1, 0.82, 0), (0.25, 0.75, 0.25), (1, 0.13, 0.13), (0.55, 0.55, 0.55)
# The strip's own font objects: GameFontNormal for the band label, GameFontHighlightSmall for the segment names, both
# in enUS's Friz Quadrata, coloured per band.
RANGE_LABEL_FONT, RANGE_NAME_FONT = FONTS["GameFontNormal"], FONTS["GameFontHighlightSmall"]
# The client's own spell icon for each segment, from SpellMisc's SpellIconFileDataID in the pinned build. Melee heads
# with the main-hand weapon's own icon, the file the game's Attack button draws: INV_Sword_04 stands in for the weapon a
# player has equipped. Dead zone names no attack, so it has no tile.
RANGE_WEAPON = "Interface/Icons/INV_Sword_04.blp"
RANGE_ICONS = {
    "Charge": 132337,
    "Shoot Gun": 132222,
    "Shoot Bow": 132222,
    "Auto Shot": 132369,
    "Feral Charge": 132183,
    "Wrath": 136006,
    "Judgement": 135959,
    "Fire Blast": 135807,
    "Frostbolt": 135846,
    "Fireball": 135812,
    "Smite": 135924,
    "Fear": 136183,
    "Shadow Bolt": 136197,
    "Earth Shock": 136026,
    "Lightning Bolt": 136048,
}
# The hunter's three segments and four band states: (band label, colour, lit segment index or None).
RANGE_HUNTER = ("Melee", "Dead zone", "Auto Shot")
RANGE_STATES = [
    ("Melee", RANGE_GOLD, 0),
    ("Dead zone", RANGE_RED, 1),
    ("Auto Shot", RANGE_GREEN, 2),
    ("Too far", RANGE_GREY, None),
]
# RAID_CLASS_COLORS, for the class names down the left of rangestrip-classes.png.
RAID_CLASS_COLORS = {
    "WARRIOR": (0.78, 0.61, 0.43),
    "PALADIN": (0.96, 0.55, 0.73),
    "HUNTER": (0.67, 0.83, 0.45),
    "ROGUE": (1.0, 0.96, 0.41),
    "PRIEST": (1.0, 1.0, 1.0),
    "SHAMAN": (0.0, 0.44, 0.87),
    "MAGE": (0.41, 0.8, 0.94),
    "WARLOCK": (0.58, 0.51, 0.79),
    "DRUID": (1.0, 0.49, 0.04),
}
# One row per class: the segments the class shows, and the band lit. The warrior carries a gun, the rogue and the
# hunter a bow, and the druid knows Feral Charge, so the rows show the same shapes the addon draws.
RANGE_CLASSES = [
    ("WARRIOR", ("Melee", "Dead zone", "Charge", "Shoot Gun"), 2),
    ("ROGUE", ("Melee", "Dead zone", "Shoot Bow"), 1),
    ("HUNTER", ("Melee", "Dead zone", "Auto Shot"), 2),
    ("DRUID", ("Melee", "Dead zone", "Feral Charge", "Wrath"), 3),
    ("PALADIN", ("Melee", "Judgement"), 1),
    ("MAGE", ("Melee", "Fire Blast", "Frostbolt", "Fireball"), 1),
    ("PRIEST", ("Melee", "Smite"), 1),
    ("WARLOCK", ("Melee", "Fear", "Shadow Bolt"), 1),
    ("SHAMAN", ("Melee", "Earth Shock", "Lightning Bolt"), 2),
]


def swing_bar(ui, canvas, x, y, label, fill, progress, time, out_of_range):
    """One SwingTimerFrameTemplate bar, with its own out of range look: 40% alpha and red labels."""
    bar = ui.canvas(RANGE_BAR_W, RANGE_BAR_H)
    bar.draw(ui.atlas("ui-swingtimerbar-background"), 0, 0, RANGE_BAR_W, RANGE_BAR_H)
    bar.draw(ui.atlas("ui-swingtimerbar-frame"), 0, 0, RANGE_BAR_W, RANGE_BAR_H)
    inner_w, inner_h = RANGE_BAR_W - 10, RANGE_BAR_H - 8
    if progress:
        bar.draw(ui.atlas(fill), 5, 4, inner_w * progress, inner_h)
        bar.draw(ui.atlas("ui-swingtimerbar-pip"), 5 + inner_w * progress - 2, 2, 4, inner_h + 4)
    colour = RANGE_RED if out_of_range else (1, 1, 1)
    bar.text(15, 0, label, Font(FRIZQT, 10, colour, (1, -1)), box_height=RANGE_BAR_H)
    bar.text(5, 0, time, Font(FRIZQT, 10, colour, (1, -1)), box_height=RANGE_BAR_H, justify="RIGHT", width=inner_w - 10)
    if out_of_range:
        bar.image.putalpha(bar.image.getchannel("A").point(lambda a: round(a * 0.4)))
    canvas.paste(bar, x, y)


def swing_timers(ui, canvas, y, lit):
    """Blizzard's Main Hand and Ranged bars, each faded while that swing cannot reach."""
    swing_bar(ui, canvas, 0, y, "Main Hand", "ui-swingtimerbar-filling-mainhand", 0, "0.0", lit != 0)
    swing_bar(
        ui,
        canvas,
        0,
        y + RANGE_BAR_H + RANGE_BAR_GAP,
        "Ranged",
        "ui-swingtimerbar-filling-ranged",
        0.45,
        "1.2",
        lit != 2,
    )


def fit_range_name(canvas, name, font, width):
    """A segment name as its FontString shows it: one line, cut with an ellipsis where it no longer fits."""
    if canvas.text_width(name, font) <= width:
        return name
    ellipsis = "..."
    if canvas.text_width(ellipsis, font) > width:
        return ""
    low, high = 0, len(name)
    while low < high:
        middle = (low + high + 1) // 2
        if canvas.text_width(name[:middle] + ellipsis, font) <= width:
            low = middle
        else:
            high = middle - 1
    return name[:low] + ellipsis


def range_segments(names):
    """A strip's segments as (name, icon): each names a spell, and Melee the equipped main-hand weapon."""
    return [(name, RANGE_WEAPON if name == "Melee" else RANGE_ICONS.get(name)) for name in names]


def spell_icon(ui, canvas, fdid, x, y, size, crop=0.08):
    image = ui.texture(fdid)
    w, h = image.size
    canvas.draw(
        image.crop((round(crop * w), round(crop * h), round((1 - crop) * w), round((1 - crop) * h))), x, y, size, size
    )


def rangestrip_widget(ui, names, lit, label, colour):
    """The strip in one band: equal segments along its top, each leading with its attack's icon, the lit one filled in
    the band's colour, and the band's name in its colour in the row under them."""
    segments = range_segments(names)
    segment_w = (RANGE_BAR_W - (len(segments) - 1) * RANGE_SEGMENT_GAP) / len(segments)
    c = ui.canvas(RANGE_BAR_W, RANGE_SEGMENT_H + RANGE_LABEL_H)
    y = 0
    for index, (name, icon) in enumerate(segments):
        sx = index * (segment_w + RANGE_SEGMENT_GAP)
        # The icon tile is the segment's height square, 1 clear of the bar, and only a segment with an attack has one.
        tile = RANGE_SEGMENT_H if icon else 0
        bx = sx + tile + (RANGE_ICON_GAP if tile else 0)
        bw = segment_w - tile - (RANGE_ICON_GAP if tile else 0)
        if tile:
            spell_icon(ui, c, icon, sx, y, tile)
            if index != lit:
                c.fill(sx, y, tile, tile, (0, 0, 0, 0.6))
            c.draw(ui.atlas("ui-swingtimerbar-frame"), sx, y, tile, tile)
        c.draw(ui.atlas("ui-swingtimerbar-background"), bx, y, bw, RANGE_SEGMENT_H)
        if index == lit:
            c.draw(
                ui.atlas("UI-HUD-CoolDownManager-Bar"),
                bx + 4,
                y + 3,
                bw - 8,
                RANGE_SEGMENT_H - 6,
                color=(*colour, 1),
            )
        c.draw(ui.atlas("ui-swingtimerbar-frame"), bx, y, bw, RANGE_SEGMENT_H)
        text_colour = (1, 1, 1) if index == lit else (0.5, 0.5, 0.5)
        font = replace(RANGE_NAME_FONT, color=text_colour)
        name_w = bw - 2 * RANGE_TEXT_INSET
        c.text(
            bx + RANGE_TEXT_INSET,
            y,
            fit_range_name(c, name, font, name_w),
            font,
            box_height=RANGE_SEGMENT_H,
            justify="CENTER",
            width=name_w,
        )
    c.text(
        0,
        RANGE_SEGMENT_H,
        label,
        replace(RANGE_LABEL_FONT, color=colour),
        box_height=RANGE_LABEL_H,
        justify="CENTER",
        width=RANGE_BAR_W,
    )
    return c


def rangestrip_state(ui, state):
    """The strip in one band, 6 below the lowest shown swing timer as UI/RangeStrip.lua docks it."""
    label, colour, lit = state
    widget = rangestrip_widget(ui, RANGE_HUNTER, lit, label, colour)
    timers = 2 * RANGE_BAR_H + RANGE_BAR_GAP
    c = ui.canvas(RANGE_BAR_W, timers + 6 + widget.height)
    swing_timers(ui, c, 0, lit)
    c.paste(widget, 0, timers + 6)
    return c


def rangestrip(ui):
    layers = []
    for index, state in enumerate(RANGE_STATES):
        widget = rangestrip_state(ui, state)
        layers.append((widget, index * RANGE_COL_W + (RANGE_COL_W - widget.width) / 2, 0))
    scene(ui, layers, MARGIN).save(OUT / "rangestrip.png")


def rangestrip_class_row(ui, class_name, names, lit):
    """One class's strip 6 below its Main Hand bar, its name in the class colour down the left."""
    label = names[lit]
    colour = RANGE_RED if label == "Dead zone" else RANGE_GREEN
    widget = rangestrip_widget(ui, names, lit, label, colour)
    c = ui.canvas(RANGE_CLASS_W + RANGE_BAR_W, RANGE_BAR_H + 6 + widget.height)
    swing_bar(ui, c, RANGE_CLASS_W, 0, "Main Hand", "ui-swingtimerbar-filling-mainhand", 0, "0.0", True)
    c.paste(widget, RANGE_CLASS_W, RANGE_BAR_H + 6)
    c.text(
        0,
        RANGE_BAR_H + 6,
        class_name.title(),
        Font(FRIZQT, 14, RAID_CLASS_COLORS[class_name], (1, -1)),
        box_height=widget.height,
        width=RANGE_CLASS_W - 12,
    )
    return c


def rangestrip_classes(ui):
    rows = [rangestrip_class_row(ui, *row) for row in RANGE_CLASSES]
    height = sum(row.height for row in rows) + RANGE_ROW_GAP * (len(rows) - 1)
    c = ui.canvas(max(row.width for row in rows), height)
    y = 0
    for row in rows:
        c.paste(row, 0, y)
        y += row.height + RANGE_ROW_GAP
    scene(ui, [(c, 0, 0)], MARGIN).save(OUT / "rangestrip-classes.png")


def main():
    ui = Ui(build=UI_ART_BUILD, scale=2)
    rangestrip(ui)
    rangestrip_classes(ui)


if __name__ == "__main__":
    main()

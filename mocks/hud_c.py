"""Illustrative HUD Forever mocks in style C. Not in-game captures."""
import sys
from dataclasses import replace
from pathlib import Path
sys.path.insert(0, "/home/cjber/drive/proj/wow/tweaks-forever/tools")
sys.path.insert(0, str(Path(__file__).parent))
import screenshots as s
import styles as st
from wowmock import FONTS, FRIZQT, Font, Ui, scene

OUT = Path(sys.argv[1])
W, H, GAP = 240, 15, 5
C = st.style_cdm
MH, OH, RNG = st.MH, st.OH, st.RNG
GOLD, GREEN, RED, ORANGE, GREY = s.RANGE_GOLD, s.RANGE_GREEN, s.RANGE_RED, (1, 0.5, 0), (0.5, 0.5, 0.5)


def strip(ui, c, y, names, lit, label, col):
    """Segments in style C, each leading with its attack's icon in a thin edged tile."""
    segs = s.range_segments(names)
    n = len(segs)
    sw = (W - 3 * (n - 1)) / n
    for i, (name, icon) in enumerate(segs):
        sx = i * (sw + 3)
        tile = H if icon and n <= 3 else 0  # four segments: names only, no room for both
        if tile:
            c.fill(sx, y, tile, tile, (0, 0, 0, 0.9))
            s.spell_icon(ui, c, icon, sx + 1, y + 1, tile - 2)
            if i != lit:
                c.fill(sx + 1, y + 1, tile - 2, tile - 2, (0, 0, 0, 0.6))
        bx, bw = sx + tile + (1 if tile else 0), sw - tile - (1 if tile else 0)
        C(ui, c, bx, y, bw, H, 1 if i == lit else 0, col)
        font = replace(FONTS["GameFontHighlightSmall"], color=(1, 1, 1) if i == lit else (0.55, 0.55, 0.55))
        c.text(bx + 3, y, s.fit_range_name(c, name, font, bw - 6), font, box_height=H, justify="CENTER", width=bw - 6)
    c.text(0, y + H, label, replace(FONTS["GameFontNormal"], color=col), box_height=20, justify="CENTER", width=W)


def hud(ui, title, rows):
    hgt = {"warn": 22, "bar": H, "strip": H + 20}
    c = ui.canvas(W, 20 + sum(hgt[k] + GAP for k, *_ in rows))
    c.text(0, 0, title, replace(FONTS["GameFontHighlightSmall"], color=(0.7, 0.7, 0.7)), box_height=14, justify="CENTER", width=W)
    y = 20
    for kind, *a in rows:
        if kind == "warn":
            c.text(0, y, a[0], Font(FRIZQT, 16, a[1], (1, -1)), box_height=22, justify="CENTER", width=W)
        elif kind == "bar":
            st.bar(ui, C, c, y, *a)
        else:
            strip(ui, c, y, *a)
        y += hgt[kind] + GAP
    return c


def board(ui, name, huds, col=290):
    scene(ui, [(h, i * col + (col - h.width) / 2, 0) for i, h in enumerate(huds)], s.MARGIN).save(OUT / name)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    ui = Ui()
    HUNTER, ROGUE = s.RANGE_HUNTER, ("Melee", "Dead zone", "Shoot Bow")
    WAR = ("Melee", "Dead zone", "Charge", "Shoot Gun")
    board(ui, "hud-c-classes.png", [
        hud(ui, "Hunter, at range", [
            ("bar", "Ranged", 0.62, RNG, "0.9"),
            ("bar", "Main Hand", 0, MH, "0.0", True),
            ("strip", HUNTER, 2, "Auto Shot", GREEN),
        ]),
        hud(ui, "Rogue, dual wield, in melee", [
            ("bar", "Main Hand", 0.7, MH, "0.6"),
            ("bar", "Off Hand", 0.35, OH, "1.1"),
            ("strip", ROGUE, 0, "Melee", GOLD),
        ]),
        hud(ui, "Warrior tank, threat bar on", [
            ("bar", "Main Hand", 0.4, MH, "1.6"),
            ("strip", WAR, 0, "Melee", GOLD),
            ("bar", "Tanking", 1.0, GREEN, "100%"),
        ]),
    ])
    board(ui, "hud-c-threat.png", [
        hud(ui, "Safe", [
            ("bar", "Main Hand", 0.5, MH, "1.3"),
            ("strip", ROGUE, 0, "Melee", GOLD),
            ("bar", "Threat", 0.45, GREEN, "45%"),
        ]),
        hud(ui, "Pull warning near the tank", [
            ("warn", "Slow down: 92% threat", ORANGE),
            ("bar", "Main Hand", 0.5, MH, "1.3"),
            ("strip", ROGUE, 0, "Melee", GOLD),
            ("bar", "Threat", 0.92, ORANGE, "92%"),
        ]),
        hud(ui, "Boss hides threat", [
            ("bar", "Main Hand", 0.5, MH, "1.3"),
            ("strip", ROGUE, 0, "Melee", GOLD),
            ("bar", "Threat", 0, GREY, "?"),
        ]),
    ])
    board(ui, "hud-c-hunter.png", [
        hud(ui, "Melee", [("bar", "Ranged", 0.3, RNG, "2.1", True), ("bar", "Main Hand", 0.8, MH, "0.5"), ("strip", HUNTER, 0, "Melee", GOLD)]),
        hud(ui, "Dead zone", [("bar", "Ranged", 0.3, RNG, "2.1", True), ("bar", "Main Hand", 0.8, MH, "0.5", True), ("strip", HUNTER, 1, "Dead zone", RED)]),
        hud(ui, "Auto Shot", [("bar", "Ranged", 0.62, RNG, "0.9"), ("bar", "Main Hand", 0, MH, "0.0", True), ("strip", HUNTER, 2, "Auto Shot", GREEN)]),
        hud(ui, "Too far", [("bar", "Ranged", 0, RNG, "0.0", True), ("bar", "Main Hand", 0, MH, "0.0", True), ("strip", HUNTER, None, "Too far", GREY)]),
    ], col=270)


main()

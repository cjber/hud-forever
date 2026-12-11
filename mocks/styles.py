"""Illustrative HUD bar style candidates. Not in-game captures."""
import sys
from dataclasses import replace
from pathlib import Path
sys.path.insert(0, "/home/cjber/drive/proj/wow/tweaks-forever/tools")
import screenshots as s
from wowmock import FONTS, FRIZQT, Font, Ui, scene

OUT = Path(sys.argv[1])
W = 240
F = Font(FRIZQT, 10, (1, 1, 1), (1, -1))
MH, OH, RNG = (0.85, 0.78, 0.62), (0.6, 0.72, 0.85), (0.45, 0.8, 0.45)
GOLD, GREEN, RED, ORANGE = s.RANGE_GOLD, s.RANGE_GREEN, s.RANGE_RED, (1, 0.5, 0)


def style_cast(ui, c, x, y, w, h, pct, col):
    """Forever's own c60 cast bar: its background, a tinted standard fill, its thin frame."""
    c.draw(ui.atlas("ui-castingbar-background"), x, y, w, h)
    if pct:
        c.draw(ui.atlas("ui-castingbar-filling-standard"), x + 1, y + 1, (w - 2) * pct, h - 2, color=(*col, 1))
    c.draw(ui.atlas("ui-castingbar-frame"), x, y, w, h)


def style_flat(ui, c, x, y, w, h, pct, col):
    """Flat: a 1 px black edge, dark fill, Forever's white stat bar tinted."""
    c.fill(x, y, w, h, (0, 0, 0, 0.9))
    c.fill(x + 1, y + 1, w - 2, h - 2, (0.08, 0.08, 0.08, 0.85))
    if pct:
        c.draw(ui.atlas("common-stat-bar-white"), x + 1, y + 1, (w - 2) * pct, h - 2, color=(*col, 1))


def style_cdm(ui, c, x, y, w, h, pct, col):
    """Cooldown Manager bar: its own textured fill on a dark, thin edged track."""
    c.fill(x, y, w, h, (0, 0, 0, 0.9))
    c.fill(x + 1, y + 1, w - 2, h - 2, (0.12, 0.12, 0.12, 0.8))
    if pct:
        c.draw(ui.atlas("UI-HUD-CoolDownManager-Bar"), x + 1, y + 1, (w - 2) * pct, h - 2, color=(*col, 1))


def bar(ui, style, c, y, label, pct, col, right, dim=False, h=15):
    style(ui, c, 0, y, W, h, pct, (0.4, 0.4, 0.4) if dim else col)
    lc = (1, 0.3, 0.3) if dim else (1, 1, 1)
    c.text(6, y, label, replace(F, color=lc), box_height=h)
    c.text(0, y, right, replace(F, color=lc), box_height=h, justify="RIGHT", width=W - 6)


def strip(ui, style, c, y, names, lit, label, col, h=15):
    gap = 3
    n = len(names)
    sw = (W - gap * (n - 1)) / n
    for i, name in enumerate(names):
        sx = i * (sw + gap)
        style(ui, c, sx, y, sw, h, 1 if i == lit else 0, col)
        tc = (1, 1, 1) if i == lit else (0.55, 0.55, 0.55)
        c.text(sx, y, name, replace(FONTS["GameFontHighlightSmall"], color=tc), box_height=h, justify="CENTER", width=sw)
    c.text(0, y + h, label, replace(FONTS["GameFontNormal"], color=col), box_height=20, justify="CENTER", width=W)


def column(ui, title, style, h=15):
    c = ui.canvas(W, 20 + 5 * (h + 5) + 20 + 22)
    c.text(0, 0, title, replace(FONTS["GameFontHighlightSmall"], color=(0.7, 0.7, 0.7)), box_height=14, justify="CENTER", width=W)
    y = 20
    bar(ui, style, c, y, "Main Hand", 0.7, MH, "0.6", h=h); y += h + 5
    bar(ui, style, c, y, "Off Hand", 0.35, OH, "1.1", h=h); y += h + 5
    bar(ui, style, c, y, "Ranged", 0, RNG, "0.0", dim=True, h=h); y += h + 5
    bar(ui, style, c, y, "Threat", 0.92, ORANGE, "92%", h=h); y += h + 5
    strip(ui, style, c, y, ("Melee", "Dead zone", "Charge", "Shoot Gun"), 0, "Melee", GOLD, h=h)
    return c


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    ui = Ui()
    cols = [
        column(ui, "Today: swing timer art", None) if False else None,
        column(ui, "A: Forever cast bar", style_cast),
        column(ui, "B: flat, 1 px edge", style_flat),
        column(ui, "C: Cooldown Manager bar", style_cdm),
    ]
    cols = [x for x in cols if x]
    layers = [(c, i * 280 + 20, 0) for i, c in enumerate(cols)]
    scene(ui, layers, s.MARGIN).save(OUT / "hud-styles.png")


if __name__ == "__main__":
    main()

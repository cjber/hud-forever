"""Illustrative HUD Forever layout mocks. Not in-game captures."""
import sys
from dataclasses import replace
from pathlib import Path
sys.path.insert(0, "/home/cjber/drive/proj/wow/tweaks-forever/tools")
import screenshots as s
from wowmock import FONTS, FRIZQT, Font, Ui, scene

OUT = Path(sys.argv[1])
W, H, GAP = s.RANGE_BAR_W, s.RANGE_BAR_H, s.RANGE_BAR_GAP


def bar(ui, c, y, label, fill, progress, time, faded):
    s.swing_bar(ui, c, 0, y, label, fill, progress, time, faded)


def threat_bar(ui, c, y, pct, colour, label="Threat"):
    c.draw(ui.atlas("ui-swingtimerbar-background"), 0, y, W, H)
    if pct:
        c.draw(ui.atlas("UI-HUD-CoolDownManager-Bar"), 5, y + 4, (W - 10) * pct, H - 8, color=(*colour, 1))
    c.draw(ui.atlas("ui-swingtimerbar-frame"), 0, y, W, H)
    f = Font(FRIZQT, 10, (1, 1, 1), (1, -1))
    c.text(15, y, label, f, box_height=H)
    c.text(5, y, f"{round(pct * 100)}%" if pct else "?", f, box_height=H, justify="RIGHT", width=W - 20)


def warning(c, y, text, colour):
    c.text(0, y, text, Font(FRIZQT, 16, colour, (1, -1)), box_height=22, justify="CENTER", width=W)


def caption(c, y, text):
    c.text(0, y, text, replace(FONTS["GameFontHighlightSmall"], color=(0.7, 0.7, 0.7)), box_height=14, justify="CENTER", width=W)


def hud(ui, title, rows):
    """rows: list of (kind, args); stacked top to bottom with the game's 6 gap."""
    hgt = {"warn": 22, "mh": H, "oh": H, "rng": H, "threat": H, "strip": s.RANGE_SEGMENT_H + s.RANGE_LABEL_H}
    total = 20 + sum(hgt[k] + GAP for k, _ in rows)
    c = ui.canvas(W, total)
    caption(c, 0, title)
    y = 20
    for kind, a in rows:
        if kind == "warn":
            warning(c, y, *a)
        elif kind == "mh":
            bar(ui, c, y, "Main Hand", "ui-swingtimerbar-filling-mainhand", *a)
        elif kind == "oh":
            bar(ui, c, y, "Off Hand", "ui-swingtimerbar-filling-offhand", *a)
        elif kind == "rng":
            bar(ui, c, y, "Ranged", "ui-swingtimerbar-filling-ranged", *a)
        elif kind == "threat":
            threat_bar(ui, c, y, *a)
        elif kind == "strip":
            c.paste(s.rangestrip_widget(ui, *a), 0, y)
        y += hgt[kind] + GAP
    return c


def board(ui, name, huds, col=290):
    layers = [(h, i * col + (col - h.width) / 2, 0) for i, h in enumerate(huds)]
    scene(ui, layers, s.MARGIN).save(OUT / name)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    s.OUT = OUT
    ui = Ui()
    GREEN, GOLD, RED, ORANGE, YELLOW = s.RANGE_GREEN, s.RANGE_GOLD, s.RANGE_RED, (1, 0.5, 0), (1, 0.9, 0.2)
    HUNTER = s.RANGE_HUNTER
    ROGUE = ("Melee", "Dead zone", "Shoot Bow")
    WAR = ("Melee", "Dead zone", "Charge", "Shoot Gun")
    # 1: the HUD per class, default elements, in combat.
    board(ui, "hud-classes.png", [
        hud(ui, "Hunter, at range", [
            ("rng", (0.62, "0.9", False)),
            ("mh", (0, "0.0", True)),
            ("strip", (HUNTER, 2, "Auto Shot", GREEN)),
        ]),
        hud(ui, "Rogue, dual wield, in melee", [
            ("mh", (0.7, "0.6", False)),
            ("oh", (0.35, "1.1", False)),
            ("strip", (ROGUE, 0, "Melee", GOLD)),
        ]),
        hud(ui, "Warrior tank, threat bar on", [
            ("mh", (0.4, "1.6", False)),
            ("strip", (WAR, 0, "Melee", GOLD)),
            ("threat", (1.0, GREEN, "Tanking")),
        ]),
    ])
    # 2: threat and pull warning states for a DPS in a group.
    board(ui, "hud-threat.png", [
        hud(ui, "Safe", [
            ("mh", (0.5, "1.3", False)),
            ("strip", (ROGUE, 0, "Melee", GOLD)),
            ("threat", (0.45, GREEN)),
        ]),
        hud(ui, "Pull warning near the tank", [
            ("warn", ("Slow down: 92% threat", ORANGE)),
            ("mh", (0.5, "1.3", False)),
            ("strip", (ROGUE, 0, "Melee", GOLD)),
            ("threat", (0.92, ORANGE)),
        ]),
        hud(ui, "Boss hides threat (secret)", [
            ("mh", (0.5, "1.3", False)),
            ("strip", (ROGUE, 0, "Melee", GOLD)),
            ("threat", (0, (0.5, 0.5, 0.5))),
        ]),
    ])
    # 3: today vs the unified HUD for a hunter.
    today = s.rangestrip_state(ui, ("Dead zone", RED, 1))
    tc = ui.canvas(W, today.height + 20)
    caption(tc, 0, "Today: game timers + strip")
    tc.paste(today, 0, 20)
    board(ui, "hud-before-after.png", [
        tc,
        hud(ui, "HUD Forever: one block", [
            ("rng", (0.3, "2.1", True)),
            ("mh", (0.8, "0.5", False)),
            ("strip", (HUNTER, 1, "Dead zone", RED)),
        ]),
    ])


main()

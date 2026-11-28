"""Placeholder company-ship room paintings (1920x1080), drawn as SVG.

These stand in for the Codex room paintings until they land (handoff section K),
so the ship base UI is built against the final layout. Same wobbly ink and flat
cel fills as the icon set, scaled up; clean corporate sci-fi, no wear.
Called by gen.py; the rasteriser renders them like the icons (the SVG's
intrinsic size is 64 high, so its side/64 scale gives 1920x1080).

The bridge leaves the UI overlay zones of ui/common/theme/ship_theme.gd empty:
the job board pin panel, both plaques and both console screens are blank.
"""
import math
import random

from gen import INK, OUT, circle_pts, curve, rrect, star_pts, wobble

W, H = 1920, 1080
WALL, WALL_SH = "#e6e9e4", "#cfd5d0"
PANEL, PANEL_SH = "#d8ddd9", "#b3bcb7"
FLOOR = "#b7bfba"
MINT, MINT_SH = "#8fd9a8", "#5fae80"
YEL, YEL_SH = "#f2cf45", "#c9a12b"
TEAL = "#6fe6db"
SPACE = "#231b35"
ROOMS = ("bridge", "medical", "shop", "workshop", "storage", "planet_select")


class Painting:
    def __init__(self, name, seed):
        self.name = name
        self.rng = random.Random(seed)
        self.defs = []
        self.body = []
        self._clip = 0

    def _d(self, pts, amp):
        return curve(wobble(pts, self.rng, amp, step=14.0))

    def shape(self, pts, fill, shade=None, line=6.0, amp=2.4, drop=True):
        d = self._d(pts, amp)
        if drop:
            self.body.append(f'<path d="{d}" fill="{INK}" transform="translate(5,6)"/>')
        if shade:
            self._clip += 1
            cid = f"r{self._clip}"
            self.defs.append(f'<clipPath id="{cid}"><path d="{d}"/></clipPath>')
            self.body.append(f'<g clip-path="url(#{cid})"><path d="{d}" fill="{shade}"/>'
                             f'<path d="{d}" fill="{fill}" transform="translate(-10,-12)"/></g>')
        else:
            self.body.append(f'<path d="{d}" fill="{fill}"/>')
        if line:
            self.body.append(f'<path d="{d}" fill="none" stroke="{INK}" stroke-width="{line}" stroke-linejoin="round"/>')
        return d

    def flat(self, pts, fill, amp=1.6):
        self.body.append(f'<path d="{self._d(pts, amp)}" fill="{fill}"/>')

    def line(self, pts, width=4.0, color=INK, amp=1.2):
        d = curve(wobble(pts, self.rng, amp, closed=False, step=12.0), closed=False)
        self.body.append(f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{width}" stroke-linecap="round"/>')

    def clip_begin(self, pts):
        self._clip += 1
        cid = f"r{self._clip}"
        self.defs.append(f'<clipPath id="{cid}"><path d="{self._d(pts, 0.0)}"/></clipPath>')
        self.body.append(f'<g clip-path="url(#{cid})">')

    def clip_end(self):
        self.body.append("</g>")

    def save(self):
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" '
               f'width="{64 * W / H:.4f}" height="64">'
               + (f"<defs>{''.join(self.defs)}</defs>" if self.defs else "")
               + "".join(self.body) + "</svg>\n")
        (OUT / f"room_{self.name}.svg").write_text(svg, encoding="utf-8")


def rect(x, y, w, h):
    return [(x, y), (x + w, y), (x + w, y + h), (x, y + h)]


def shell(p, floor_y=880):
    """Shared room shell: wall, a curved ceiling panel, floor strip, glow trim."""
    p.body.append(f'<rect width="{W}" height="{H}" fill="{WALL}"/>')
    ceiling = [(-20, -20), (W + 20, -20), (W + 20, 120), (1700, 150), (960, 120), (220, 150), (-20, 120)]
    p.shape(ceiling, PANEL, line=5.0, drop=False)
    p.shape(rect(-20, floor_y, W + 40, H - floor_y + 20), FLOOR, line=5.0, drop=False)
    p.line([(0, floor_y - 30), (W, floor_y - 30)], width=3.0, color=PANEL_SH, amp=0.6)
    for x in (120, W - 220):
        p.shape(rrect(x, 175, x + 100, 197, 11), TEAL, line=4.0, drop=False, amp=0.6)


def stars(p, box, count, seed):
    r = random.Random(seed)
    x0, y0, x1, y1 = box
    for _ in range(count):
        x, y = r.uniform(x0, x1), r.uniform(y0, y1)
        if r.random() < 0.25:
            p.flat(star_pts(x, y, r.uniform(9, 14), r.uniform(3, 4.5), n=4), "#f6eccf", amp=0.2)
        else:
            p.body.append(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r.uniform(2, 3.5):.1f}" fill="#f6eccf"/>')


def bridge():
    p = Painting("bridge", 401)
    shell(p, floor_y=900)
    # window and the planet below it
    frame = rrect(420, 128, 1500, 712, 130, n=6)
    p.shape(frame, PANEL, PANEL_SH)
    glass = rrect(470, 170, 1450, 670, 96, n=6)
    p.shape(glass, SPACE, line=6.0, drop=False)
    p.clip_begin(glass)
    stars(p, (500, 190, 1420, 470), 16, 7)
    planet = circle_pts(960, 1420, 960, 900, n=96)
    p.shape(planet, "#e8833a", "#c86a2a", line=6.0, drop=False, amp=3.0)
    r = random.Random(9)
    for cx, cy, rx in ((640, 590, 70), (860, 560, 52), (1120, 600, 90), (1340, 620, 60), (760, 650, 40), (1000, 650, 46)):
        p.flat(circle_pts(cx, cy, rx, rx * 0.42, n=24), "#c86a2a", amp=3.0)
    p.clip_end()
    p.shape(rrect(860, 132, 1060, 166, 17), TEAL, line=4.0, drop=False, amp=0.6)
    # job board on the left wall: plaque (blank) + task terminal screen (blank)
    for x in (110, 350):
        p.shape(rect(x, 218, 20, 30), PANEL_SH, line=4.0, drop=False, amp=0.4)
    p.shape(rrect(40, 140, 420, 224, 18), MINT, MINT_SH)
    p.shape(rrect(30, 228, 426, 768, 26), PANEL, PANEL_SH)
    p.shape(rrect(56, 252, 400, 744, 14), "#1d4640", line=5.0, drop=False)  # task terminal screen
    # right wall: two blank console screens
    for x, y, w, h in ((1520, 270, 190, 160), (1520, 460, 190, 150)):
        p.shape(rrect(x - 14, y - 14, x + w + 14, y + h + 14, 20), PANEL, PANEL_SH)
        p.shape(rrect(x, y, x + w, y + h, 12), "#24584f", line=5.0, drop=False)
    # console (owner, 2026-11-27): one big depart button and two small keys, all
    # blank (the game writes on them). No lever, globe, rocket or glow bars.
    top = [(410, 760), (1510, 760), (1560, 820), (1560, 1100), (360, 1100), (360, 820)]
    p.shape(top, "#d4dad6", "#b3bcb7")
    p.shape(rrect(400, 700, 1520, 800, 46, n=6), "#e4e8e5", "#c3cbc6")
    p.shape(rrect(690, 800, 1230, 1010, 40, n=6), YEL, YEL_SH)
    for x0 in (430, 1270):
        p.shape(rrect(x0, 830, x0 + 220, 1000, 28, n=6), MINT, MINT_SH)
    p.save()


def side_room(name, seed, props):
    p = Painting(name, seed)
    shell(p)
    props(p)
    p.save()


def medical_props(p):
    for x in (90, 1560):
        p.shape(rrect(x, 230, x + 270, 860, 120, n=6), "#dfe6e2", "#b8c4bf")
        p.shape(rrect(x + 36, 300, x + 234, 760, 90, n=6), "#bff3ec", line=5.0, drop=False)
        p.shape(rrect(x + 90, 790, x + 180, 820, 12), TEAL, line=4.0, drop=False, amp=0.4)
    p.shape(rrect(900, 160, 1020, 210, 18), MINT, MINT_SH)
    p.shape([(950, 172), (970, 172), (970, 180), (980, 180), (980, 192), (970, 192), (970, 200), (950, 200),
             (950, 192), (940, 192), (940, 180), (950, 180)], "#ffffff", line=3.0, drop=False, amp=0.2)


def shop_props(p):
    for x in (60, 1590):
        p.shape(rrect(x, 220, x + 270, 860, 18), "#d9dfdb", "#b3bcb7")
        for k in range(4):
            y = 300 + k * 140
            p.line([(x + 20, y + 80), (x + 250, y + 80)], width=5.0)
            for j in range(3):
                col = (MINT, YEL, TEAL)[(j + k) % 3]
                p.shape(rrect(x + 30 + j * 76, y + 20, x + 90 + j * 76, y + 78, 8), col, line=4.0, drop=False, amp=0.6)
    p.shape(rrect(840, 150, 1080, 214, 20), YEL, YEL_SH)


def workshop_props(p):
    p.shape(rrect(60, 600, 520, 880, 20), "#d4dad6", "#b3bcb7")
    arm = [(1640, 880), (1700, 880), (1690, 560), (1520, 420), (1490, 450), (1640, 590)]
    p.shape(arm, YEL, YEL_SH)
    p.shape(circle_pts(1660, 575, 40, n=24), "#d8ddd9", line=5.0, amp=0.8)
    p.shape(circle_pts(1505, 435, 30, n=24), "#d8ddd9", line=5.0, amp=0.8)
    p.shape(rrect(1480, 860, 1760, 900, 14), "#9aa39e", line=5.0, drop=False)
    for k in range(3):
        p.shape(rrect(100 + k * 130, 520, 200 + k * 130, 600, 10), (MINT, TEAL, YEL)[k], line=4.0, amp=0.6)


def storage_props(p):
    for x, y, w, h, col in ((60, 620, 240, 260, MINT), (300, 680, 200, 200, "#d4dad6"), (100, 400, 200, 220, TEAL),
                            (1600, 600, 260, 280, "#d4dad6"), (1440, 700, 180, 180, MINT), (1640, 360, 200, 240, YEL)):
        p.shape(rrect(x, y, x + w, y + h, 14), col, line=6.0)
        p.line([(x + 14, y + h * 0.5), (x + w - 14, y + h * 0.5)], width=4.0)


def planet_select():
    p = Painting("planet_select", 409)
    p.body.append(f'<rect width="{W}" height="{H}" fill="{SPACE}"/>')
    stars(p, (0, 0, W, H), 70, 11)
    for rx, ry in ((760, 330), (1080, 470)):
        p.body.append(f'<ellipse cx="760" cy="620" rx="{rx}" ry="{ry}" fill="none" stroke="#3b3156" stroke-width="4"/>')
    p.save()


def build():
    bridge()
    side_room("medical", 402, medical_props)
    side_room("shop", 403, shop_props)
    side_room("workshop", 404, workshop_props)
    side_room("storage", 405, storage_props)
    planet_select()


def manifest():
    base = "res://run_system/assets/images/ship/rooms/"
    return {f"room_{n}": [[base + f"{n}.png", W, H]] for n in ROOMS}

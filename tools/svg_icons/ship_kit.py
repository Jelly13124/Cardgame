"""Company-ship versions of the shared UI kit nine-slices (2026-11-27).

While the ship base is on screen, wasteland_theme.gd's kit_tex() reads these from
run_system/assets/images/ui/kit_ship/ instead of ui/kit/ (see T.kit_skin). Each file
keeps the size and patch margins of its wasteland twin, so every panel and button
built from the kit swaps look without layout changes.

Clean corporate sci-fi: light rounded panels with a thin ink outline, dark teal console wells, a company-green primary plate. Straight, even
edges (nine-slices stretch), no wear.

Called by gen.py. To refresh only these files, run the rasteriser with --preview <dir>
and copy the shipkit__*.png outputs into kit_ship/ (the other icons stay untouched).
"""
from math import dist

from gen import INK, OUT

PANEL = "#b9c4bf"
PANEL_SH = "#9daaa4"
WELL = "#21463f"
WELL_LINE = "#0f2622"
PRIMARY = "#2f8f6e"
PRIMARY_SH = "#23704f"
SECONDARY = "#cdd5d1"
FIELD = "#d6ddd9"
DIVIDER = "#5d6b66"
TARGET_DIR = "res://run_system/assets/images/ui/kit_ship/"


def _rrect(x, y, w, h, r, fill="none", stroke=None, sw=0):
    s = f' stroke="{stroke}" stroke-width="{sw}"' if stroke else ""
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" ry="{r}" fill="{fill}"{s}/>'


def _plate(w, h, r, fill, shade, border, bottom):
    """Rounded plate: ink body, fill inset by the border, a slightly heavier
    bottom edge and a darker lower band (the flat two-tone cel shade)."""
    inner = (border, border, w - 2 * border, h - border - bottom)
    ir = max(2, r - border)
    return (
        _rrect(1, 1, w - 2, h - 2, r, INK)
        + _rrect(*inner, ir, shade)
        + _rrect(inner[0], inner[1], inner[2], inner[3] - 4, ir, fill)
    )


def _svg(name, w, h, body):
    side = min(w, h)
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" '
           f'width="{64 * w / side:.4f}" height="{64 * h / side:.4f}">{body}</svg>\n')
    (OUT / f"shipkit_{name}.svg").write_text(svg, encoding="utf-8")


SPECS = {
    # name: (w, h)
    "panel_hard_9slice": (96, 96),
    "panel_soft_9slice": (96, 96),
    "button_primary_base": (320, 96),
    "button_primary_outline": (320, 96),
    "button_secondary_base": (320, 96),
    "button_secondary_outline": (320, 96),
    "dropdown_9slice": (192, 64),
    "input_9slice": (192, 64),
    "divider": (256, 8),
}


def build():
    # Light panel: thin ink outline and a small lower shade. No glow strip: on
    # every row and backpack slot it read as clutter (owner, 2026-11-27).
    _svg("panel_hard_9slice", 96, 96, _plate(96, 96, 14, PANEL, PANEL_SH, 3, 4))
    # Dark console well (was charcoal): light text sits on it.
    body = _rrect(1, 1, 94, 94, 14, WELL_LINE) + _rrect(3, 3, 90, 90, 12, WELL)
    _svg("panel_soft_9slice", 96, 96, body)
    # Buttons: radius stays inside the 16 px vertical patch.
    _svg("button_primary_base", 320, 96, _plate(320, 96, 15, PRIMARY, PRIMARY_SH, 3, 5))
    _svg("button_secondary_base", 320, 96, _plate(320, 96, 15, SECONDARY, PANEL_SH, 3, 5))
    ring = _rrect(3, 3, 314, 90, 14, "none", "#ffffff", 4)
    _svg("button_primary_outline", 320, 96, ring)
    _svg("button_secondary_outline", 320, 96, ring)
    field = _rrect(1, 1, 190, 62, 12, INK) + _rrect(4, 4, 184, 56, 9, FIELD)
    _svg("dropdown_9slice", 192, 64, field)
    _svg("input_9slice", 192, 64, field)
    _svg("divider", 256, 8, f'<rect x="4" y="2.5" width="248" height="3" rx="1.5" fill="{DIVIDER}"/>')
    build_console()


# Bridge console key caps (2026-11-27: UI is Claude's, so the pressable keys are
# drawn here and the room painting only shows the console). Exact size, no
# nine-slice; the game moves them down on press and writes on them.
CONSOLE_DIR = "res://run_system/assets/images/ship/ui/"
KEY_GLYPHS = {
    "bridge_staff": '<circle cx="32" cy="20" r="11"/><path d="M6 54 Q7 34 22 33 Q32 40 42 33 Q57 35 58 54 Q32 61 6 54Z"/>',
    "bridge_cards": '<path d="M5 19 L27 9 Q30 8 31 12 L44 44 Q45 47 42 48 L20 57 Q17 58 16 55 L3 24 Q2 21 5 19Z"/><path d="M36 10 L54 14 Q58 15 57 19 L51 47 Q50 50 46 49 L45 48 Q48 45 46 40Z"/>',
}
MENU_GLYPHS = {
    "menu_contact": "M6 14 H58 V51 H6 Z M7 16 L32 35 L57 16",
    "menu_manual": "M32 16 Q20 7 5 12 V52 Q18 46 32 54 Q46 46 59 52 V12 Q44 7 32 16 Z M32 16 V52",
}
CONSOLE_SPECS = {
    # Width, height and position on the 1920 x 1080 bridge deck (ShipTheme).
    "console_command": (503, 96, 146, 939, "#536181", "#353f5b"),
    "console_depart": (548, 111, 686, 924, "#ffc850", "#bd8333"),
    "console_key": (237, 96, 1271, 939, "#84ddc3", "#469c92"),
    "console_gallery": (239, 96, 1535, 939, "#84ddc3", "#469c92"),
}

DISPATCH_KEYS = {
    # The primary face is used only while interacting with New Game.
    "console_menu": (432, 82, "#283750", "#202a40", "#56657c"),
    "console_menu_primary": (432, 82, "#ffca50", "#c08a38", "#2a3343"),
    "console_menu_off": (432, 82, "#272e42", "#252b3d", "#404859"),
    "console_utility": (202, 56, "#202e43", "#182334", "#576e78"),
    "console_menu_mint": (432, 82, "#9be5d2", "#64ac99", "#26384a"),
    "console_utility_mint": (202, 56, "#9be5d2", "#64ac99", "#26384a"),
}


def _key_layers(points, radius, face, shade, edge, thickness):
    segments = []
    for i, point in enumerate(points):
        def towards(neighbour):
            amount = min(.4, radius / dist(point, neighbour))
            return " ".join(f"{a + (b-a)*amount:.2f}" for a, b in zip(point, neighbour))
        before = towards(points[i-1])
        after = towards(points[(i+1) % len(points)])
        segments.append(f'{"M" if i == 0 else "L"}{before} Q{point[0]:.2f} {point[1]:.2f} {after}')
    path = " ".join(segments) + " Z"
    return (f'<path d="{path}" transform="translate(0 {thickness})" fill="{shade}" stroke="#141b2d" stroke-width="4"/>'
            f'<path d="{path}" fill="{face}" stroke="{edge}" stroke-width="3"/>')


def _cap(w, h, x, y, face, shade):
    # Project each near corner toward the same point in the bridge window. Keep
    # both ends of each edge inside the texture even on the outermost keys.
    far_y, near_y = 8, h - 11
    t = (near_y - far_y) / (y + near_y - 145)
    center = 960 - x
    left = max(5, (5 - center*t) / (1-t))
    right = min(w-5, (w-5 - center*t) / (1-t))
    points = [(left + (center-left)*t, far_y), (right + (center-right)*t, far_y),
              (right, near_y), (left, near_y)]
    return _key_layers(points, 12, face, shade, "#192637", 7)


def _dispatch_key(w, h, face, shade, edge):
    slant = 9 if w < 300 else 15
    points = [(slant+4, 5), (w-4, 5), (w-slant-4, h-9), (4, h-9)]
    return _key_layers(points, 5, face, shade, edge, 4 if w < 300 else 6)


def build_console():
    for name, paths in KEY_GLYPHS.items():
        _svg(name, 64, 64, f'<g fill="#17253c">{paths}</g>')
    for name, path in MENU_GLYPHS.items():
        _svg(name, 64, 64, f'<path d="{path}" fill="none" stroke="#bde0d6" stroke-width="5" stroke-linejoin="round"/>')
    for name, spec in CONSOLE_SPECS.items():
        _svg(name, spec[0], spec[1], _cap(*spec))
    # Flush trapezoidal display glass; the status light belongs to the live UI.
    body = (
        '<path d="M75 4 H789 Q811 4 817 22 L859 124 Q865 143 842 144 H23 '
        'Q3 144 9 125 L47 24 Q53 4 75 4Z" fill="#71789a" stroke="#171e37" stroke-width="5"/>'
        '<path d="M78 12 H786 Q804 12 809 28 L845 120 Q849 132 835 132 H29 '
        'Q17 132 22 120 L56 30 Q62 12 78 12Z" fill="#18283e" stroke="#303c5b" stroke-width="3"/>'
    )
    _svg("bridge_display", 866, 148, body)
    for name, spec in DISPATCH_KEYS.items():
        _svg(name, spec[0], spec[1], _dispatch_key(*spec))


def manifest():
    out = {f"shipkit_{n}": [[TARGET_DIR + f"{n}.png", w, h]] for n, (w, h) in SPECS.items()}
    for n, (w, h, *_rest) in CONSOLE_SPECS.items():
        out[f"shipkit_{n}"] = [[CONSOLE_DIR + f"{n}.png", w, h]]
    out["shipkit_bridge_display"] = [[CONSOLE_DIR + "bridge_display.png", 866, 148]]
    for name in (*KEY_GLYPHS, *MENU_GLYPHS):
        out["shipkit_" + name] = [[CONSOLE_DIR + name + ".png", 64, 64]]
    for name, (w, h, *_colors) in DISPATCH_KEYS.items():
        out[f"shipkit_{name}"] = [[CONSOLE_DIR + f"{name}.png", w, h]]
    return out

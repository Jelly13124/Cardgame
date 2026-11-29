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
CONSOLE_SPECS = {
    # name: (w, h, radius, face, shade, front band, highlight y, highlight width)
    "console_depart": (540, 210, 40, "#f2cf45", "#c9a12b", 16, 12, 7),
    "console_key": (220, 170, 30, "#8fd9a8", "#5fae80", 16, 12, 7),
    # Title-screen menu keys (owner, 2026-11-28: the title menu uses the ship look):
    # New Game is the yellow key, the other entries are mint keys.
    "console_menu_primary": (380, 80, 22, "#f2cf45", "#c9a12b", 12, 10, 5),
    "console_menu": (380, 80, 22, "#8fd9a8", "#5fae80", 12, 10, 5),
    # an unavailable entry (Continue without a save): the key with its light off
    "console_menu_off": (380, 80, 22, "#b9c1bd", "#8e9592", 12, 10, 5),
}


def _cap(w, h, r, face, shade, front, hi_y, hi_w):
    """A key cap: ink body, a darker front band (the cap's thickness) and the
    face on top, plus one soft highlight stroke along the top-left."""
    b = 5
    return (
        _rrect(1, 1, w - 2, h - 2, r, INK)
        + _rrect(b, b, w - 2 * b, h - 2 * b, r - b, shade)
        + _rrect(b, b, w - 2 * b, h - 2 * b - front, r - b, face)
        + f'<path d="M{r + 6},{b + hi_y} H{w * 0.45:.0f}" stroke="#ffffff" stroke-opacity="0.45" '
          f'stroke-width="{hi_w}" stroke-linecap="round" fill="none"/>'
    )


def build_console():
    for name, spec in CONSOLE_SPECS.items():
        _svg(name, spec[0], spec[1], _cap(*spec))


def manifest():
    out = {f"shipkit_{n}": [[TARGET_DIR + f"{n}.png", w, h]] for n, (w, h) in SPECS.items()}
    for n, (w, h, *_rest) in CONSOLE_SPECS.items():
        out[f"shipkit_{n}"] = [[CONSOLE_DIR + f"{n}.png", w, h]]
    return out

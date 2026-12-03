"""Generate the actor health gauge. Godot tints the fill and the rim for Block."""
from pathlib import Path


OUT = Path(__file__).parent / "svg"
UI = "res://battle_scene/assets/images/ui/"
# The housing is 250 × 16. Inside it, both amounts clip across 240 × 10.
HOUSING = "M0 6.5 7.5 0H242.5L250 6.5V10L243 16H7L0 10Z"
WELL = "M4 7 9 2H241L246 7V10L241 14H9L4 10Z"
FACE = "M0 4 4 0H236L240 4V6L236 10H4L0 6Z"


def path(shape, fill):
    return f'<path d="{shape}" fill="{fill}"/>'


def body(top, middle, lower, bottom):
    # Broad light on the face and a darker lower turn give the gauge volume at 720p.
    return (
        '<defs><linearGradient id="body" x2="0" y2="1">'
        f'<stop offset="0" stop-color="{top}"/><stop offset=".32" stop-color="{middle}"/>'
        f'<stop offset=".66" stop-color="{lower}"/><stop offset="1" stop-color="{bottom}"/>'
        '</linearGradient></defs>' + path(FACE, "url(#body)")
    )


def art():
    track = (
        path(HOUSING, "#171c28")
        + path("M1 6.5 8 1H242L249 6.5 243 13.6H7Z", "#505969")
        + path(WELL, "#111622")
        + path("M5 7 9 3H241L245 7V9L241 13H9L5 9Z", "#313848")
        + path("M5 7 9 3H241L245 7 240 5.5H10Z", "#242b38")
    )
    # Only the lips overlap the track. The interior stays clear above both fills.
    frame = (
        path("M1 6.5 7.8 .4H242.2L249 6.5 241.4 2.4H8.6Z", "#ffffff")
        + path("M2 10.2 8.2 13.2H241.8L248 10.2 242.6 14.8H7.4Z", "#797979")
    )
    fill = body("#ffffff", "#ffffff", "#dedede", "#818181")
    loss = body("#ffe2a4", "#ffb74d", "#ed8a32", "#ab501e")
    return {
        "hp_frame": (UI + "combat/hp_frame.png", 250, 16, frame),
        "hp_track": (UI + "combat/hp_track.png", 250, 16, track),
        "hp_fill": (UI + "combat/hp_fill.png", 240, 10, fill),
        "hp_loss": (UI + "combat/hp_loss.png", 240, 10, loss),
    }


def build():
    targets = {}
    for name, (destination, width, height, drawing) in art().items():
        # rasterize.gd defines the short side of its source canvas as 64.
        scale = 64 / min(width, height)
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{width * scale:g}" '
               f'height="{height * scale:g}" viewBox="0 0 {width} {height}">{drawing}</svg>')
        (OUT / f"{name}.svg").write_text(svg, encoding="utf-8")
        targets[name] = [[destination, width, height]]
    return targets

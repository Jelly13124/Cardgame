# Status Icon Runtime Contract

**Last audited:** 2026-11-26

The status badge system is already wired. `ui/battle/status_badges_view.gd`
loads `battle_scene/assets/images/ui/status/<status_id>.png` and falls back to a
short glyph when a PNG is absent. Stack counts are rendered by code; never bake
numbers or text into an icon.

## Asset contract

- PNG with transparent background; source may be 64×64 and is displayed at 30×30.
- One bold silhouette, one main color, dark outline, clear lower-right area.
- Follow the UI07 icon rules in `docs/project-rules.md`: flat fill, sparse lines,
  no character faces, texture, rivet fields, or ornamental frames.
- `the status definitions in `content/statuses/` (`DataValidator.allowed_status_names()`)` is authoritative for status ids.

## Current coverage

All 19 active statuses have runtime PNGs in `battle_scene/assets/images/ui/status/`:

`short_circuit`, `burn`, `weak`, `vulnerable`, `stun`, `regen`, `thorns`,
`frail`, `intangible`, `metallicize`, `feel_no_pain`, `hot_streak`, `all_in`,
`deadeye`, `overload_protocol`, `reactive_plating`, `loaded`, `covering_reload`,
and `bullet`. The glyph fallback only applies if a PNG is missing.

Removed statuses such as Bleed, Double Damage, Dark Embrace, and the old
Hemorrhage status must not regain runtime icons. The card file id
`hemorrhage.json` is a save-compatible legacy id whose displayed card is
**Critical Discharge**; it is not a status id.

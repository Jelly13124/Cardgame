## Company-ship UI tokens (2026-11-26 sci-fi re-theme): the ship top bar, room
## tabs, bridge plaques and console screens. Clean, mass-produced corporate
## sci-fi: light panels, ink outline, mint and yellow company colours, teal glow.
## Planet screens (map, battle, events) keep wasteland_theme.gd.
##
##   const S = preload("uid://…")  # res://ui/common/theme/ship_theme.gd
extends RefCounted

## Height of the ship top bar at 1920x1080; room content starts below it.
const BAR_HEIGHT := 104.0
const INK := Color("#1d1611")
const MINT := Color("#8fd9a8")
const MINT_DEEP := Color("#4fae7c")
const YELLOW := Color("#f2cf45")
const PANEL := Color("#e8ebe6")
const PANEL_SHADE := Color("#c9d0cc")
const BAR := Color("#a9b8b2")
const GLOW := Color("#5fe3d6")
const SCREEN := Color("#24584f")
const SCREEN_TEXT := Color("#b8fff2")
const LOCKED := Color("#8e9592")
## Dark veil over a side room's painting so its panels stand out (2026-11-27:
## the light walls glared behind the room UI).
const ROOM_VEIL := 0.32
const TAB_ICON_DIR := "res://run_system/assets/images/ship/ui/"
const ROOM_ART_DIR := "res://run_system/assets/images/ship/rooms/"
## Planet portraits for the star map (Codex, 2026-11-28): 512x512 RGBA, the disc
## is PLANET_ART_DISC px wide and centred. planet_<index>.png; missing = no art yet.
const PLANET_ART_DIR := "res://run_system/assets/images/ship/planets/"
const PLANET_ART_SIZE := 512.0
const PLANET_ART_DISC := 448.0

## Bridge overlay zones on the 1920x1080 painting. The Codex brief uses the same
## rects ("paint around these, leave them empty"), so UI and art line up.
const BOARD_PLAQUE_RECT := Rect2(40, 140, 380, 84)
const BOARD_RECT := Rect2(48, 236, 360, 520)
const WINDOW_RECT := Rect2(450, 150, 1020, 540)
## Console (owner, 2026-11-27): one big depart button in the middle and two small
## keys beside it (staff file = character, database = card gallery). No lever, globe
## or rocket. The painting draws each as a blank plate; the game draws the words.
const DEPART_BUTTON_RECT := Rect2(690, 800, 540, 210)
const CHARACTER_KEY_RECT := Rect2(430, 830, 220, 170)
const GALLERY_KEY_RECT := Rect2(1270, 830, 220, 170)
const SCREEN_A_RECT := Rect2(1520, 270, 190, 160)
const SCREEN_B_RECT := Rect2(1520, 460, 190, 150)


static func _box(fill: Color, radius: int, border: int = 3) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = INK
	box.set_border_width_all(border)
	box.border_width_bottom = border + 1
	box.set_corner_radius_all(radius)
	box.anti_aliasing = true
	return box


## The top bar band: soft grey-teal with a heavier ink line along the bottom.
static func bar_box() -> StyleBoxFlat:
	var box := _box(BAR, 0, 0)
	box.border_width_bottom = 4
	return box


## Currency capsule (icon + number) on the top bar.
static func pill_box() -> StyleBoxFlat:
	var box := _box(PANEL, 30)
	box.content_margin_left = 10
	box.content_margin_right = 20
	return box


## Room tab plate. state: normal | hover | active | locked.
static func tab_box(state: String) -> StyleBoxFlat:
	var fill := PANEL_SHADE
	match state:
		"hover":
			fill = PANEL
		"active":
			fill = Color("#eef28a")
		"locked":
			fill = LOCKED
	var box := _box(fill, 16)
	if state == "active":
		box.border_width_bottom = 6
	return box


## Company plaque (job board header, depart plate).
static func plaque_box(color: Color = MINT) -> StyleBoxFlat:
	var box := _box(color, 14)
	box.content_margin_left = 18
	box.content_margin_right = 18
	return box


## Small console screen (dark teal glass, glow text).
static func screen_box() -> StyleBoxFlat:
	var box := _box(SCREEN, 12)
	box.content_margin_left = 10
	box.content_margin_right = 10
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	return box


## Room tab icon PNG (rendered from tools/svg_icons/gen.py).
static func tab_icon(room_id: String) -> Texture2D:
	var path := "%stab_%s.png" % [TAB_ICON_DIR, room_id]
	if ResourceLoader.exists(path):
		return load(path)
	return null


static func room_art(room_id: String) -> Texture2D:
	var path := "%s%s.png" % [ROOM_ART_DIR, room_id]
	if ResourceLoader.exists(path):
		return load(path)
	return null


static func planet_art(index: int) -> Texture2D:
	var path := "%splanet_%d.png" % [PLANET_ART_DIR, index]
	if ResourceLoader.exists(path):
		return load(path)
	return null

## Pressable company-ship console key (2026-11-27; shared since 2026-11-28 by the
## bridge console and the title-screen menu). A transparent Button owns input; under
## it a dark socket, over it the cap (art + words) that moves. Rest = lifted, hover =
## a little higher, press = sunk into the socket, release = springs back. A disabled
## key sits sunk and greyed. Cap art is ship/ui/<cap_id>.png from
## tools/svg_icons/ship_kit.py, drawn at the key's exact size.
##
##   const SHIP_KEY = preload("uid://…")  # res://ui/common/ship_console_key.gd
##   var key := SHIP_KEY.build("DepartHotspot", "console_depart")
##   key.get_node("Cap").add_child(label)  # words ride on the cap
extends RefCounted

const HUD = preload("uid://bce7d8t1gx9nr")  # res://ui/common/theme/bureau_hud.gd

const CAP_DIR := "res://run_system/assets/images/ship/ui/"
const CAP_LIFT := 12.0
const CAP_HOVER_LIFT := 16.0
const CAP_PRESSED_LIFT := 0.0
const SOCKET_TINT := Color("#30364b")
const PRESSED_TINT := Color(0.9, 0.9, 0.9)
const DISABLED_TINT := Color(0.66, 0.69, 0.68)


## A key named `node_name`; the caller places it and adds it to the tree. Its children
## are "Socket" (drawn behind) and "Cap" (holds "CapArt"; add words here).
static func build(node_name: String, cap_id: String, tip: String = "", travel := 1.0) -> Button:
	var button := Button.new()
	button.name = node_name
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:  # bare-ok: Godot theme states
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var focus := HUD.box(Color.TRANSPARENT, 10, HUD.MINT, 2)
	focus.draw_center = false
	focus.set_expand_margin_all(3)
	button.add_theme_stylebox_override("focus", focus)
	if tip != "":
		Tooltip.bind_hover(button, tip)

	var socket := Panel.new()
	socket.name = "Socket"
	socket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var socket_box := StyleBoxTexture.new()
	var texture := load(CAP_DIR + cap_id + ".png") as Texture2D
	socket_box.texture = texture
	socket_box.modulate_color = SOCKET_TINT
	socket.add_theme_stylebox_override("panel", socket_box)
	socket.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	button.add_child(socket)

	var cap := Control.new()
	cap.name = "Cap"
	cap.set_meta("travel", travel)
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	button.add_child(cap)
	var art := TextureRect.new()
	art.name = "CapArt"
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.texture = texture
	cap.add_child(art)
	cap.position.y = -CAP_LIFT * travel

	button.mouse_entered.connect(func() -> void:
		if button.disabled:
			return
		AudioManager.play_sfx("ui_hover")
		if button.button_pressed:
			cap.modulate = PRESSED_TINT
			move_cap(cap, -CAP_PRESSED_LIFT * travel, 0.05, Tween.TRANS_QUAD)
		else:
			move_cap(cap, -CAP_HOVER_LIFT * travel, 0.08, Tween.TRANS_SINE)
	)
	button.mouse_exited.connect(func() -> void:
		if not button.disabled:
			cap.modulate = Color.WHITE
			move_cap(cap, -CAP_LIFT * travel, 0.12, Tween.TRANS_SINE)
	)
	button.button_down.connect(func() -> void:
		move_cap(cap, -CAP_PRESSED_LIFT * travel, 0.05, Tween.TRANS_QUAD)
		cap.modulate = PRESSED_TINT
	)
	button.button_up.connect(func() -> void:
		if button.disabled:
			return
		cap.modulate = Color.WHITE
		var lift := CAP_HOVER_LIFT if button.is_hovered() else CAP_LIFT
		move_cap(cap, -lift * travel, 0.22, Tween.TRANS_BACK)
	)
	button.pressed.connect(func() -> void: AudioManager.play_sfx("ui_click"))
	return button


## Enable or disable a key built by build(): a disabled key sits sunk and shows the
## arrow cursor. With `off_cap_id` it swaps to that cap (a grey "light off" key);
## without one it is greyed by DISABLED_TINT.
static func set_disabled(button: Button, value: bool, off_cap_id: String = "") -> void:
	button.disabled = value
	button.mouse_default_cursor_shape = (
		Control.CURSOR_ARROW if value else Control.CURSOR_POINTING_HAND
	)
	var cap := button.get_node("Cap") as Control
	var art := cap.get_node("CapArt") as TextureRect
	if not art.has_meta("cap_on"):
		art.set_meta("cap_on", art.texture)
	var off_tex: Texture2D = null
	if value and off_cap_id != "" and ResourceLoader.exists(CAP_DIR + off_cap_id + ".png"):
		off_tex = load(CAP_DIR + off_cap_id + ".png")
	art.texture = off_tex if off_tex != null else art.get_meta("cap_on")
	_kill_cap_tween(cap)
	cap.position.y = -(CAP_PRESSED_LIFT if value else CAP_LIFT) * float(cap.get_meta("travel"))
	cap.modulate = DISABLED_TINT if value and off_tex == null else Color.WHITE


## One tween per cap: a new move replaces the running one, so the cap always ends
## exactly at its target height.
static func move_cap(cap: Control, y: float, seconds: float, trans: Tween.TransitionType) -> void:
	_kill_cap_tween(cap)
	var tween := cap.create_tween().set_ignore_time_scale(true)
	tween.tween_property(cap, "position:y", y, seconds).set_trans(trans).set_ease(Tween.EASE_OUT)
	cap.set_meta("cap_tween", tween)


## get_meta with a null default logs an error when the key is missing, so check first.
static func _kill_cap_tween(cap: Control) -> void:
	if not cap.has_meta("cap_tween"):
		return
	var running = cap.get_meta("cap_tween")
	if running is Tween and running.is_valid():
		running.kill()

## The ship's bridge, the base's home room (first person, no hero on screen):
## the painting, the job board with live bounty notes (the Outpost's surface),
## the console (one big depart button and two small keys: staff file and
## database) and two small wall screens. The board is a task-terminal screen and
## the screens are alive: text types in, scanlines, a rare flicker, twinkling stars
## and a slowly breathing glow on the depart button (2026-11-27, tech feel). Every overlay sits on a zone from
## ship_theme.gd, which the Codex painting leaves empty. Emits depart_pressed,
## board_pressed, character_pressed and gallery_pressed.
extends Control

const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const S = preload("uid://fkx0uegvv1ot")  # res://ui/common/theme/ship_theme.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd

const CANVAS := Vector2(1920, 1080)
const MAX_NOTES := 3
## Task-terminal rows on the job board screen (2026-11-27: was pinned paper notes).
const ROW_SIZE := Vector2(316, 132)
const ROW_GAP := 14.0
const ROW_TOP := 22.0
## Screen life (2026-11-27): text types in, faint scanlines, an occasional flicker,
## a few twinkling stars in the window and a slow glow on the depart button.
const TYPE_CHARS_PER_SEC := 60.0
const SCANLINE_STEP := 4
const SCANLINE_COLOR := Color(0.0, 0.0, 0.0, 0.16)
const FLICKER_GAP_RANGE := Vector2(4.0, 9.0)
const TWINKLE_STARS := [
	Vector2(560, 230), Vector2(700, 300), Vector2(1020, 205), Vector2(1180, 330),
	Vector2(1330, 250), Vector2(880, 400), Vector2(1240, 420),
]
const DEPART_GLOW_PERIOD := 2.4
const SCREEN_ROW_FILL := Color("#123a34")
const SCREEN_DIM_TEXT := Color("#7fc9bd")
const LOCK_ICON := "res://run_system/assets/images/ui_kit_lightline/icon_lock.png"
const KEY_ICON_DIR := "res://run_system/assets/images/home/base_hud/"
## Pressable console keys (2026-11-27: UI is drawn by Claude, the painting only
## shows the console). Each key cap sits CAP_LIFT px above a dark socket, so the
## socket reads as the key's depth; press sinks it, release springs it back.
const CAP_DIR := "res://run_system/assets/images/ship/ui/"
const CAP_LIFT := 9.0
const CAP_HOVER_LIFT := 12.0
const CAP_PRESSED_LIFT := 1.0
const SOCKET_FILL := Color("#3f4a47")
## Screens and plaques drawn in code over the painting (same zones).
const BEZEL_FILL := Color("#dfe5e3")
const SCREEN_FILL := Color("#1d4640")

signal depart_pressed
signal board_pressed
signal character_pressed
signal gallery_pressed

var _notes_box: Control
var _boarded: Control
var _planet_label: Label
var _stats_label: Label
var _twinkle: Control
var _depart_glow: Panel
var _flicker_left := 0.0
var _time := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	name = "BridgeRoom"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()
	MetaProgress.bounties_changed.connect(refresh)
	MetaProgress.buildings_changed.connect(refresh)
	_rng.randomize()
	_flicker_left = _rng.randf_range(FLICKER_GAP_RANGE.x, FLICKER_GAP_RANGE.y)
	refresh()


## Place a control on a rect of the 1920x1080 painting (scales with the view).
static func place(control: Control, rect: Rect2) -> void:
	control.anchor_left = rect.position.x / CANVAS.x
	control.anchor_top = rect.position.y / CANVAS.y
	control.anchor_right = rect.end.x / CANVAS.x
	control.anchor_bottom = rect.end.y / CANVAS.y
	control.offset_left = 0.0
	control.offset_top = 0.0
	control.offset_right = 0.0
	control.offset_bottom = 0.0


func _build() -> void:
	var bg := TextureRect.new()
	bg.name = "BridgeBackground"
	bg.texture = S.room_art("bridge")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var plate := Panel.new()
	plate.name = "JobBoardPlaque"
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_theme_stylebox_override("panel", S.plaque_box(S.MINT))
	place(plate, S.BOARD_PLAQUE_RECT)
	add_child(plate)
	_add_screen("JobBoardScreen", S.BOARD_RECT, 12)  # 12: clears the plaque above
	var plaque := _label(tr("UI_SHIP_BOARD_TITLE"), 34, T.PANEL_INK, 800)
	plaque.name = "JobBoardPlaqueLabel"
	place(plaque, S.BOARD_PLAQUE_RECT)
	add_child(plaque)

	var board := _hotspot("JobBoard", S.BOARD_RECT, tr("UI_SHIP_BOARD_HINT"), 22)
	board.pressed.connect(func() -> void: board_pressed.emit())
	add_child(board)
	_notes_box = Control.new()
	_notes_box.name = "BountyNotes"
	_notes_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notes_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	board.add_child(_notes_box)
	_boarded = _make_boarded()
	board.add_child(_boarded)
	var board_lines := _scanlines(8.0)
	board_lines.name = "BoardScanlines"
	board.add_child(board_lines)

	_twinkle = Control.new()
	_twinkle.name = "WindowTwinkle"
	_twinkle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_twinkle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_twinkle.draw.connect(_draw_twinkle)
	add_child(_twinkle)

	var depart := _console_button("DepartHotspot", S.DEPART_BUTTON_RECT, "console_depart", 40, tr("UI_SHIP_DEPART_HINT"))
	depart.pressed.connect(func() -> void: depart_pressed.emit())
	var depart_cap := depart.get_node("Cap") as Control
	_depart_glow = Panel.new()
	_depart_glow.name = "DepartGlow"
	_depart_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_depart_glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var glow := StyleBoxFlat.new()
	glow.draw_center = false  # a ring only: a shadow would tint the yellow face
	glow.border_color = S.GLOW
	glow.border_blend = true
	glow.set_border_width_all(6)
	glow.set_corner_radius_all(44)
	glow.set_expand_margin_all(9)
	_depart_glow.add_theme_stylebox_override("panel", glow)
	depart_cap.add_child(_depart_glow)
	var depart_label := _label(tr("UI_SHIP_DEPART"), 64, T.PANEL_INK, 900)
	depart_label.name = "DepartLabel"
	depart_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	depart_label.offset_bottom = -12.0  # centre on the face, above the cap's front band
	depart_cap.add_child(depart_label)

	var character := _console_key(
		"CharacterKey", S.CHARACTER_KEY_RECT, "icon_character",
		tr("UI_SHIP_KEY_CHARACTER"), tr("UI_EQUIP_TITLE_CHARACTER")
	)
	character.pressed.connect(func() -> void: character_pressed.emit())
	var gallery := _console_key(
		"GalleryKey", S.GALLERY_KEY_RECT, "icon_gallery",
		tr("UI_SHIP_KEY_GALLERY"), tr("UI_SHIP_KEY_GALLERY_HINT")
	)
	gallery.pressed.connect(func() -> void: gallery_pressed.emit())

	_planet_label = _screen_label("ScreenPlanetLabel", S.SCREEN_A_RECT)
	_stats_label = _screen_label("ScreenStatsLabel", S.SCREEN_B_RECT)


func _label(text: String, size: int, color: Color, weight: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", T.display_font(weight))
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


## A see-through button over a painted object: nothing drawn at rest, a teal
## glow outline on hover so the player sees what is clickable.
func _hotspot(node_name: String, rect: Rect2, tip: String, radius: int) -> Button:
	var button := Button.new()
	button.name = node_name
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	place(button, rect)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(S.GLOW, 0.10)
	hover.border_color = S.GLOW
	hover.set_border_width_all(5)
	hover.set_corner_radius_all(radius)
	hover.expand_margin_left = 6
	hover.expand_margin_right = 6
	hover.expand_margin_top = 6
	hover.expand_margin_bottom = 6
	button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	Tooltip.bind_hover(button, tip)
	button.mouse_entered.connect(func() -> void: AudioManager.play_sfx("ui_hover"))
	button.pressed.connect(func() -> void: AudioManager.play_sfx("ui_click"))
	return button


## A small console key: the painting draws a blank plate, the game draws its
## icon and word on it.
func _console_key(node_name: String, rect: Rect2, icon_id: String, text: String, tip: String) -> Button:
	var key := _console_button(node_name, rect, "console_key", 30, tip)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 2)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.offset_bottom = -12.0
	key.get_node("Cap").add_child(col)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(0, 72)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var path := KEY_ICON_DIR + icon_id + ".png"
	if ResourceLoader.exists(path):
		icon.texture = load(path)
	col.add_child(icon)
	col.add_child(_label(text, 26, T.PANEL_INK, 800))
	return key


## A pressable console key: a dark socket, then a transparent Button over it that
## owns input, with the cap (art + words) as a child that moves. Rest = lifted,
## hover = a little higher, press = sunk into the socket, release = springs back.
func _console_button(node_name: String, rect: Rect2, cap_id: String, radius: int, tip: String) -> Button:
	var socket := Panel.new()
	socket.name = node_name + "Socket"
	socket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var socket_box := StyleBoxFlat.new()
	socket_box.bg_color = SOCKET_FILL
	socket_box.border_color = S.INK
	socket_box.set_border_width_all(4)
	socket_box.set_corner_radius_all(radius)
	socket_box.set_expand_margin_all(5)
	socket.add_theme_stylebox_override("panel", socket_box)
	place(socket, rect)
	add_child(socket)

	var button := Button.new()
	button.name = node_name
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	place(button, rect)
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:  # bare-ok: Godot theme states
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	Tooltip.bind_hover(button, tip)
	add_child(button)

	var cap := Control.new()
	cap.name = "Cap"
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
	var path := CAP_DIR + cap_id + ".png"
	if ResourceLoader.exists(path):
		art.texture = load(path)
	cap.add_child(art)
	cap.position.y = -CAP_LIFT

	button.mouse_entered.connect(func() -> void:
		AudioManager.play_sfx("ui_hover")
		if not button.button_pressed:
			_move_cap(cap, -CAP_HOVER_LIFT, 0.08, Tween.TRANS_SINE)
	)
	button.mouse_exited.connect(func() -> void: _move_cap(cap, -CAP_LIFT, 0.12, Tween.TRANS_SINE))
	button.button_down.connect(func() -> void:
		_move_cap(cap, -CAP_PRESSED_LIFT, 0.05, Tween.TRANS_QUAD)
		cap.modulate = Color(0.9, 0.9, 0.9)
	)
	button.button_up.connect(func() -> void:
		cap.modulate = Color.WHITE
		var lift := CAP_HOVER_LIFT if button.is_hovered() else CAP_LIFT
		_move_cap(cap, -lift, 0.22, Tween.TRANS_BACK)
	)
	button.pressed.connect(func() -> void: AudioManager.play_sfx("ui_click"))
	return button


## One tween per cap: a new move replaces the running one, so the cap always ends
## exactly at its target height.
func _move_cap(cap: Control, y: float, seconds: float, trans: Tween.TransitionType) -> void:
	var running = cap.get_meta("cap_tween", null)
	if running is Tween and running.is_valid():
		running.kill()
	var tween := cap.create_tween().set_ignore_time_scale(true)
	tween.tween_property(cap, "position:y", y, seconds).set_trans(trans).set_ease(Tween.EASE_OUT)
	cap.set_meta("cap_tween", tween)


## A dark glowing screen in a light bezel, drawn over its painted zone.
func _add_screen(node_name: String, rect: Rect2, bezel: float) -> void:
	var frame := Panel.new()
	frame.name = node_name + "Bezel"
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frame_box := StyleBoxFlat.new()
	frame_box.bg_color = BEZEL_FILL
	frame_box.border_color = S.INK
	frame_box.set_border_width_all(4)
	frame_box.border_width_bottom = 6
	frame_box.set_corner_radius_all(22)
	frame.add_theme_stylebox_override("panel", frame_box)
	place(frame, rect.grow(bezel))
	add_child(frame)
	var screen := Panel.new()
	screen.name = node_name
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var screen_box := StyleBoxFlat.new()
	screen_box.bg_color = SCREEN_FILL
	screen_box.border_color = S.INK
	screen_box.set_border_width_all(4)
	screen_box.set_corner_radius_all(14)
	screen_box.shadow_color = Color(S.GLOW, 0.4)
	screen_box.shadow_size = 14
	screen.add_theme_stylebox_override("panel", screen_box)
	place(screen, rect)
	add_child(screen)


func _screen_label(node_name: String, rect: Rect2) -> Label:
	_add_screen(node_name + "Screen", rect, 14)
	var label := _label("", 22, S.SCREEN_TEXT, 700)
	label.name = node_name
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	place(label, rect.grow(-10))
	add_child(label)
	var lines := _scanlines()
	lines.name = node_name + "Scanlines"
	place(lines, rect)
	add_child(lines)
	return label


## Faint horizontal scanlines over a screen (draw only, never takes input),
## inset from the parent's edges.
func _scanlines(inset := 0.0) -> Control:
	var lines := Control.new()
	lines.name = "Scanlines"
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lines.offset_left = inset
	lines.offset_top = inset
	lines.offset_right = -inset
	lines.offset_bottom = -inset
	lines.clip_contents = true
	lines.draw.connect(func() -> void:
		var y := 0.0
		while y < lines.size.y:
			lines.draw_line(Vector2(0, y), Vector2(lines.size.x, y), SCANLINE_COLOR, 1.0)
			y += SCANLINE_STEP
	)
	return lines


## Type a screen's text in when it changes (not on every refresh).
func _type_text(label: Label, text: String) -> void:
	if label.text == text:
		return
	label.text = text
	label.visible_ratio = 0.0
	var tween := label.create_tween()
	tween.tween_property(label, "visible_ratio", 1.0, maxf(0.15, text.length() / TYPE_CHARS_PER_SEC))


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta
	if is_instance_valid(_twinkle):
		_twinkle.queue_redraw()
	if is_instance_valid(_depart_glow):
		var k := 0.5 + 0.5 * sin(_time * TAU / DEPART_GLOW_PERIOD)
		_depart_glow.modulate.a = lerpf(0.25, 0.85, k)
	_flicker_left -= delta
	if _flicker_left <= 0.0:
		_flicker_left = _rng.randf_range(FLICKER_GAP_RANGE.x, FLICKER_GAP_RANGE.y)
		_flicker()


## A quick dip on one wall screen; off under the reduce-flashing setting.
func _flicker() -> void:
	if Settings.reduce_flash:
		return
	var label: Label = _planet_label if _rng.randf() < 0.5 else _stats_label
	if not is_instance_valid(label):
		return
	var tween := label.create_tween()
	tween.tween_property(label, "modulate:a", 0.45, 0.04)
	tween.tween_property(label, "modulate:a", 1.0, 0.05)
	tween.tween_property(label, "modulate:a", 0.7, 0.03)
	tween.tween_property(label, "modulate:a", 1.0, 0.06)


func _draw_twinkle() -> void:
	for i in TWINKLE_STARS.size():
		var k := 0.5 + 0.5 * sin(_time * (1.1 + 0.37 * i) + i * 1.7)
		var pos: Vector2 = TWINKLE_STARS[i] * (_twinkle.size / CANVAS)
		_twinkle.draw_circle(pos, 2.0 + 2.0 * k, Color(1.0, 0.97, 0.88, 0.25 + 0.6 * k))


## While the Outpost is locked the board screen is dark and says it is offline;
## clicking it still opens the repair panel (the base scene decides).
func _make_boarded() -> Control:
	var panel := PanelContainer.new()
	panel.name = "JobBoardBoarded"
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 8
	panel.offset_top = 8
	panel.offset_right = -8
	panel.offset_bottom = -8
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := S.screen_box()
	box.bg_color = Color("#1b2725")
	panel.add_theme_stylebox_override("panel", box)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 14)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(col)
	var lock := TextureRect.new()
	lock.custom_minimum_size = Vector2(0, 76)
	lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lock.modulate = SCREEN_DIM_TEXT
	if ResourceLoader.exists(LOCK_ICON):
		lock.texture = load(LOCK_ICON)
	col.add_child(lock)
	var text := _label(tr("UI_SHIP_BOARD_BOARDED"), 26, SCREEN_DIM_TEXT, 700)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(text)
	return panel

func refresh() -> void:
	if not is_instance_valid(_notes_box):
		return
	var outpost_open := MetaProgress.get_building_tier("outpost") >= 1
	_boarded.visible = not outpost_open
	_notes_box.visible = outpost_open
	for child in _notes_box.get_children():
		child.queue_free()
	var notes: Array = []
	for entry in MetaProgress.active_bounties:
		if typeof(entry) != TYPE_DICTIONARY or notes.size() >= MAX_NOTES:
			continue
		var id := str(entry.get("id", ""))
		var data: Dictionary = MetaProgress.get_bounty_data(id)
		if data.is_empty():
			continue
		var objective_v = data.get("objective", {})
		var objective: Dictionary = objective_v if typeof(objective_v) == TYPE_DICTIONARY else {}
		var title := Settings.t("BOUNTY_%s_TITLE" % MODEL_ID.key_entry(id), str(data.get("title", id)))
		notes.append([title, int(entry.get("progress", 0)), maxi(int(objective.get("count", 1)), 1)])
	if notes.is_empty():
		_notes_box.add_child(_make_note(0, tr("UI_SHIP_BOARD_EMPTY"), -1, -1))
	for i in notes.size():
		_notes_box.add_child(_make_note(i, str(notes[i][0]), int(notes[i][1]), int(notes[i][2])))
	_refresh_screens()


## One task row on the board screen. progress < 0 = a plain message row.
func _make_note(index: int, title: String, progress: int, target: int) -> Control:
	var note := PanelContainer.new()
	note.name = "BountyNote"
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.position = Vector2((S.BOARD_RECT.size.x - ROW_SIZE.x) * 0.5, ROW_TOP + index * (ROW_SIZE.y + ROW_GAP))
	note.size = ROW_SIZE
	var row_box := StyleBoxFlat.new()
	row_box.bg_color = SCREEN_ROW_FILL
	row_box.border_color = Color(S.GLOW, 0.55)
	row_box.set_border_width_all(2)
	row_box.set_corner_radius_all(10)
	row_box.content_margin_left = 16
	row_box.content_margin_right = 16
	row_box.content_margin_top = 14
	row_box.content_margin_bottom = 14
	note.add_theme_stylebox_override("panel", row_box)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.add_child(col)
	var name_label := Label.new()
	name_label.name = "NoteTitle"
	name_label.text = title
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_override("font", T.display_font(700))
	name_label.add_theme_font_size_override("font_size", 22)
	name_label.add_theme_color_override("font_color", S.SCREEN_TEXT)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(name_label)
	if progress >= 0:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(row)
		var bar := ProgressBar.new()
		bar.max_value = float(target)
		bar.value = float(mini(progress, target))
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 12)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var track := StyleBoxFlat.new()
		track.bg_color = Color("#0b2420")
		track.set_corner_radius_all(6)
		var fill := StyleBoxFlat.new()
		fill.bg_color = S.GLOW
		fill.set_corner_radius_all(6)
		fill.shadow_color = Color(S.GLOW, 0.5)
		fill.shadow_size = 6
		bar.add_theme_stylebox_override("background", track)
		bar.add_theme_stylebox_override("fill", fill)
		row.add_child(bar)
		var count := Label.new()
		count.name = "NoteProgress"
		count.text = "%d/%d" % [progress, target]
		count.add_theme_font_override("font", T.display_font(700))
		count.add_theme_font_size_override("font_size", 20)
		count.add_theme_color_override("font_color", SCREEN_DIM_TEXT)
		count.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(count)
	return note

func _refresh_screens() -> void:
	var level := RunManager.pending_ascension if RunManager.pending_ascension >= 0 else 0
	_type_text(_planet_label, "%s\n%s\n%s A%d" % [
		tr("UI_SHIP_SCREEN_TARGET"), tr("UI_PLANET_RUST_TOWN"), tr("UI_PLANET_CONTRACT"), level
	])
	var best_act := 0
	for entry in MetaProgress.run_history:
		if typeof(entry) == TYPE_DICTIONARY:
			best_act = maxi(best_act, int(entry.get("act", 1)))
	var lines := [tr("UI_SHIP_SCREEN_RUNS").format({"n": MetaProgress.run_history.size()})]
	if best_act > 0:
		lines.append(tr("UI_SHIP_SCREEN_BEST").format({"act": best_act}))
	_type_text(_stats_label, "\n".join(lines))

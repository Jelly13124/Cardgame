## Planet select (opened by the bridge's depart hotspot): a star map with five
## planets. Only Rust Town (planet 1, the current act 1) is open; the other four
## are locked silhouettes. The open planet carries the contract level 0-5 (the
## five ascension rules, capped by MetaProgress.max_ascension), the optional run
## seed and the launch button. Esc / Back returns to the bridge.
extends Control

const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const S = preload("uid://fkx0uegvv1ot")  # res://ui/common/theme/ship_theme.gd
const MAP_PACKED = preload("uid://d3x5b8wvg2q")  # res://ui/map/map_scene.tscn
const MODEL_DB = preload("uid://8k42t37sefpw")  # res://core/content/model_db.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd
const RUN_RNG_SET = preload("uid://ealvw2c6utr7")  # res://core/rng/run_rng_set.gd

## Fallback hero when no character-window selection has been made.
const DEFAULT_HERO_ID := "base:cowboy_bill"
const LAYER_NAME := "PlanetSelectLayer"
const MAX_CONTRACT := 5
## Planet nodes on the 1920x1080 star map: centre and radius. Index 0 is open.
const PLANETS := [
	[Vector2(330, 640), 130.0, Color("#e8833a")],
	[Vector2(600, 360), 78.0, Color("#3f8fb0")],
	[Vector2(860, 660), 96.0, Color("#b9a8e0")],
	[Vector2(1040, 330), 66.0, Color("#7fc37a")],
	[Vector2(1130, 800), 84.0, Color("#d9d2c4")],
]
const LOCK_ICON := "res://run_system/assets/images/ui_kit_lightline/icon_lock.png"
## Locked planets that already have art show it as a dark teaser.
const LOCKED_ART_TINT := Color(0.48, 0.48, 0.58)
## The open planet lifts a little on hover and dips on press; its glow ring breathes.
const PLANET_HOVER_SCALE := 1.06
const PLANET_PRESS_SCALE := 0.97
const RING_GAP := 10.0
const RING_PERIOD := 2.4

var _contract_buttons: Array[Button] = []
var _rules_box: VBoxContainer
var _seed_field: LineEdit


static func open(host: Node) -> Control:
	var existing := host.get_node_or_null(LAYER_NAME)
	if existing != null:
		return existing.get_child(0) as Control
	var layer := CanvasLayer.new()
	layer.name = LAYER_NAME
	layer.layer = 140
	host.add_child(layer)
	var screen = load("uid://dhsgokhdn54ol").new()  # res://ui/base/planet_select.gd
	layer.add_child(screen)
	return screen


func _ready() -> void:
	name = "PlanetSelect"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	T.fade_in(self)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		AudioManager.play_sfx("ui_back")
		close()


func close() -> void:
	var layer := get_parent()
	if layer is CanvasLayer and layer.name == LAYER_NAME:
		layer.queue_free()
	else:
		queue_free()


func _build() -> void:
	var bg := TextureRect.new()
	bg.texture = S.room_art("planet_select")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var title := Label.new()
	title.text = tr("UI_PLANET_TITLE")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", T.display_font(800))
	title.add_theme_font_size_override("font_size", 52)
	title.add_theme_color_override("font_color", Color(1.0, 0.93, 0.78))
	title.position = Vector2(160, 70)
	title.size = Vector2(1040, 70)
	add_child(title)

	var back := Button.new()
	back.name = "PlanetBackButton"
	back.text = tr("UI_PLANET_BACK")
	back.position = Vector2(40, 40)
	back.custom_minimum_size = Vector2(260, 68)
	back.size = back.custom_minimum_size
	back.focus_mode = Control.FOCUS_NONE
	back.add_theme_font_override("font", T.display_font(700))
	back.add_theme_font_size_override("font_size", 24)
	back.add_theme_color_override("font_color", T.PANEL_INK)
	T.apply_action_button(back, "secondary")
	back.pressed.connect(func() -> void: AudioManager.play_sfx("ui_back"))
	back.pressed.connect(close)
	add_child(back)

	for i in PLANETS.size():
		_add_planet(i)
	_add_info_panel()


func _add_planet(index: int) -> void:
	var center: Vector2 = PLANETS[index][0]
	var radius: float = PLANETS[index][1]
	var open := index == 0
	var button := Button.new()
	button.name = "PlanetNode_%d" % index
	button.disabled = not open
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = (
		Control.CURSOR_POINTING_HAND if open else Control.CURSOR_FORBIDDEN
	)
	button.position = center - Vector2(radius, radius)
	button.size = Vector2(radius, radius) * 2.0
	button.pivot_offset = Vector2(radius, radius)
	var art := S.planet_art(index)
	var box: StyleBox = StyleBoxEmpty.new()
	if art == null:
		var fill: Color = PLANETS[index][2] if open else Color("#4a4560")
		var plaque := S.plaque_box(fill)
		plaque.set_corner_radius_all(int(radius))
		plaque.set_border_width_all(5)
		if open:
			plaque.border_color = S.GLOW
			plaque.set_border_width_all(8)
		box = plaque
	for state in ["normal", "hover", "pressed", "disabled"]:  # bare-ok: theme state
		button.add_theme_stylebox_override(state, box)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	Tooltip.bind_hover(button, tr("UI_PLANET_RUST_TOWN") if open else tr("UI_PLANET_LOCKED"))
	add_child(button)
	if art != null:
		if open:
			_add_glow_ring(button, radius)
		_add_planet_art(button, art, radius, open)
	if open:
		_bind_planet_feedback(button)
	if not open:
		var lock := TextureRect.new()
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock.size = Vector2(radius, radius) * 0.8
		lock.position = Vector2(radius, radius) - lock.size * 0.5
		lock.modulate = Color(1, 1, 1, 0.55)
		if ResourceLoader.exists(LOCK_ICON):
			lock.texture = load(LOCK_ICON)
		button.add_child(lock)
	var name_label := Label.new()
	name_label.name = "PlanetName_%d" % index
	name_label.text = tr("UI_PLANET_RUST_TOWN") if open else "???"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_override("font", T.display_font(700))
	name_label.add_theme_font_size_override("font_size", 30 if open else 24)
	name_label.add_theme_color_override(
		"font_color", Color(1.0, 0.93, 0.78) if open else Color("#8f88a8")
	)
	name_label.position = Vector2(center.x - 160, center.y + radius + 12)
	name_label.size = Vector2(320, 40)
	add_child(name_label)


## The planet portrait, sized so its painted disc matches the node radius.
func _add_planet_art(button: Button, art: Texture2D, radius: float, open: bool) -> void:
	var rect := TextureRect.new()
	rect.name = "PlanetArt"
	rect.texture = art
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var side := radius * 2.0 * S.PLANET_ART_SIZE / S.PLANET_ART_DISC
	rect.size = Vector2(side, side)
	rect.position = Vector2(radius, radius) - rect.size * 0.5
	if not open:
		rect.modulate = LOCKED_ART_TINT
	button.add_child(rect)


## A teal ring just outside the open planet that slowly breathes.
func _add_glow_ring(button: Button, radius: float) -> void:
	var ring := Panel.new()
	ring.name = "PlanetGlowRing"
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ring_box := StyleBoxFlat.new()
	ring_box.draw_center = false
	ring_box.border_color = S.GLOW
	ring_box.set_border_width_all(6)
	ring_box.set_corner_radius_all(int(radius + RING_GAP))
	ring.add_theme_stylebox_override("panel", ring_box)
	ring.size = Vector2.ONE * (radius + RING_GAP) * 2.0
	ring.position = Vector2(radius, radius) - ring.size * 0.5
	button.add_child(ring)
	var pulse := ring.create_tween().set_loops()
	pulse.tween_property(ring, "modulate:a", 0.35, RING_PERIOD * 0.5).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(ring, "modulate:a", 1.0, RING_PERIOD * 0.5).set_trans(Tween.TRANS_SINE)


func _bind_planet_feedback(button: Button) -> void:
	button.mouse_entered.connect(func() -> void:
		AudioManager.play_sfx("ui_hover")
		_scale_planet(button, PLANET_HOVER_SCALE, 0.12, Tween.TRANS_SINE)
	)
	button.mouse_exited.connect(func() -> void: _scale_planet(button, 1.0, 0.14, Tween.TRANS_SINE))
	button.button_down.connect(func() -> void: _scale_planet(button, PLANET_PRESS_SCALE, 0.05, Tween.TRANS_QUAD))
	button.button_up.connect(func() -> void:
		var target := PLANET_HOVER_SCALE if button.is_hovered() else 1.0
		_scale_planet(button, target, 0.22, Tween.TRANS_BACK)
	)


## One tween per planet: a new move replaces the running one, so the planet always
## ends exactly at its target scale. get_meta with a null default logs an error
## when the key is missing (the first hover), so check has_meta first.
func _scale_planet(button: Button, target: float, seconds: float, trans: Tween.TransitionType) -> void:
	if button.has_meta("scale_tween"):
		var running = button.get_meta("scale_tween")
		if running is Tween and running.is_valid():
			running.kill()
	var tween := button.create_tween().set_ignore_time_scale(true)
	tween.tween_property(button, "scale", Vector2.ONE * target, seconds).set_trans(trans).set_ease(Tween.EASE_OUT)
	button.set_meta("scale_tween", tween)


func _add_info_panel() -> void:
	var panel := PanelContainer.new()
	panel.name = "PlanetInfoPanel"
	panel.position = Vector2(1270, 150)
	panel.size = Vector2(600, 860)
	var box := S.plaque_box(S.PANEL)
	box.set_corner_radius_all(24)
	box.content_margin_left = 40
	box.content_margin_right = 40
	box.content_margin_top = 34
	box.content_margin_bottom = 34
	panel.add_theme_stylebox_override("panel", box)
	add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	panel.add_child(col)

	col.add_child(_text(tr("UI_PLANET_RUST_TOWN"), 46, T.panel_header(), 800))
	var desc := _text(tr("UI_PLANET_RUST_TOWN_DESC"), 22, T.PANEL_INK, 600)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(desc)
	col.add_child(T.ui_divider())
	col.add_child(_text(tr("UI_PLANET_CONTRACT"), 28, T.panel_header(), 700))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	col.add_child(row)
	var max_unlocked := clampi(int(MetaProgress.max_ascension), 0, MAX_CONTRACT)
	for level in range(MAX_CONTRACT + 1):
		var button := Button.new()
		button.name = "ContractButton_%d" % level
		button.text = "A%d" % level
		button.toggle_mode = true
		button.custom_minimum_size = Vector2(76, 60)
		button.focus_mode = Control.FOCUS_NONE
		button.disabled = level > max_unlocked
		button.add_theme_font_override("font", T.display_font(700))
		button.add_theme_font_size_override("font_size", 22)
		var chosen := level
		button.pressed.connect(
			func() -> void:
				AudioManager.play_sfx("ui_click")
				choose_contract(chosen)
		)
		row.add_child(button)
		_contract_buttons.append(button)

	_rules_box = VBoxContainer.new()
	_rules_box.name = "ContractRules"
	_rules_box.custom_minimum_size = Vector2(0, 230)
	_rules_box.add_theme_constant_override("separation", 6)
	col.add_child(_rules_box)

	_seed_field = LineEdit.new()
	_seed_field.name = "SeedField"
	_seed_field.placeholder_text = tr("UI_HOME_SEED_PLACEHOLDER")
	_seed_field.max_length = 16
	_seed_field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_seed_field.custom_minimum_size = Vector2(0, 58)
	_seed_field.add_theme_font_override("font", T.display_font(600))
	_seed_field.add_theme_font_size_override("font_size", 22)
	_seed_field.add_theme_color_override("font_color", T.PANEL_INK)
	_seed_field.add_theme_color_override("font_placeholder_color", T.PANEL_INK_SOFT)
	_style_seed_field(false)
	_seed_field.text_changed.connect(func(_t: String) -> void: _style_seed_field(false))
	col.add_child(_seed_field)

	var launch := Button.new()
	launch.name = "StartRunButton"
	launch.text = tr("UI_PLANET_LAUNCH")
	launch.custom_minimum_size = Vector2(0, 96)
	launch.focus_mode = Control.FOCUS_NONE
	launch.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	launch.add_theme_font_override("font", T.display_font(800))
	launch.add_theme_font_size_override("font_size", 44)
	T.apply_action_button(launch, "primary", Vector4(28, 22, 28, 18))
	launch.pressed.connect(func() -> void: AudioManager.play_sfx("ui_click"))
	launch.pressed.connect(launch_run)
	col.add_child(launch)

	choose_contract(current_contract())


func _text(text: String, size: int, color: Color, weight: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", T.display_font(weight))
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


## Pending contract level clamped to what is unlocked (written back, so launch
## uses exactly what the buttons show).
func current_contract() -> int:
	var max_unlocked := clampi(int(MetaProgress.max_ascension), 0, MAX_CONTRACT)
	var pending := RunManager.pending_ascension if RunManager.pending_ascension >= 0 else 0
	RunManager.pending_ascension = clampi(pending, 0, max_unlocked)
	return RunManager.pending_ascension


func choose_contract(level: int) -> void:
	var max_unlocked := clampi(int(MetaProgress.max_ascension), 0, MAX_CONTRACT)
	RunManager.pending_ascension = clampi(level, 0, max_unlocked)
	for i in _contract_buttons.size():
		var button := _contract_buttons[i]
		button.button_pressed = i == RunManager.pending_ascension
		T.apply_action_button(button, "primary" if button.button_pressed else "secondary")
		if not button.button_pressed:
			button.add_theme_color_override("font_color", T.PANEL_INK)
	_fill_rules(RunManager.pending_ascension)


func _fill_rules(level: int) -> void:
	for child in _rules_box.get_children():
		child.queue_free()
	var rules: Array = []
	for rule_id in MODEL_DB.ids("ascension"):
		var data: Dictionary = MODEL_DB.data("ascension", rule_id)
		if int(data.get("level", 99)) <= level:
			rules.append([int(data.get("level", 0)), str(rule_id), data])
	rules.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	if rules.is_empty():
		_rules_box.add_child(_rule_line(tr("UI_PLANET_CONTRACT_NONE")))
		return
	for rule in rules:
		var key := "UI_PLANET_RULE_%s_DESC" % MODEL_ID.key_entry(str(rule[1]))
		var data: Dictionary = rule[2]
		_rules_box.add_child(
			_rule_line("A%d · %s" % [rule[0], Settings.t(key, str(data.get("description", rule[1])))])
		)


func _rule_line(text: String) -> Label:
	var label := _text(text, 20, T.PANEL_INK, 600)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _style_seed_field(invalid: bool) -> void:
	_seed_field.set_meta("seed_invalid", invalid)
	Tooltip.bind_hover(_seed_field, tr("UI_HOME_SEED_INVALID") if invalid else "")
	for state in ["normal", "focus"]:  # bare-ok: theme state
		var box := T.input_box(invalid)
		box.content_margin_left = 10
		box.content_margin_right = 10
		_seed_field.add_theme_stylebox_override(state, box)


## {"ok": bool, "seed": canonical seed or "" for random}.
func resolve_seed_input() -> Dictionary:
	var raw := _seed_field.text.strip_edges() if _seed_field != null else ""
	if raw.is_empty():
		return {"ok": true, "seed": ""}
	if not RUN_RNG_SET.is_valid_seed(raw):
		return {"ok": false, "seed": ""}
	return {"ok": true, "seed": RUN_RNG_SET.canonicalize(raw)}


## Launch on Rust Town: hero from the character window (or the default), the
## chosen contract level and the seed. An invalid seed marks the field instead.
func launch_run() -> void:
	var hero: String = (
		RunManager.pending_hero_id if RunManager.pending_hero_id != "" else DEFAULT_HERO_ID
	)
	var seed_input := resolve_seed_input()
	if not bool(seed_input["ok"]):
		_style_seed_field(true)
		return
	RunManager.start_new_run(hero, [], current_contract(), str(seed_input["seed"]))
	SceneTransition.change_to_packed(MAP_PACKED)

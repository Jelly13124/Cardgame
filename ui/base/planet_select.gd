## Ship navigation. The chart and the deployment order are independent controls:
## inspecting a destination leads to its contract, seed and launch key.
extends Control

const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const S = preload("uid://fkx0uegvv1ot")  # res://ui/common/theme/ship_theme.gd
const FC = preload("uid://cdx4fac7r0om2")  # res://ui/base/facility_console.gd
const HUD = preload("uid://bce7d8t1gx9nr")  # res://ui/common/theme/bureau_hud.gd
const MAP_PACKED = preload("uid://d3x5b8wvg2q")  # res://ui/map/map_scene.tscn
const MODEL_DB = preload("uid://8k42t37sefpw")  # res://core/content/model_db.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd
const ACTS = preload("uid://c7qo73muxvmd4")  # res://core/run/acts.gd
const HERO_PICKER = preload("uid://cu3mldt2fvqkl")  # res://ui/base/dispatch_hero_picker.gd
const RUN_RNG_SET = preload("uid://ealvw2c6utr7")  # res://core/rng/run_rng_set.gd

const DEFAULT_HERO_ID := "base:cowboy_bill"
const LAYER_NAME := "PlanetSelectLayer"
const MAX_CONTRACT := 5
const CHART_SIZE := Vector2(1020, 716)
## Chart position and radius. The first destination is the playable planet.
const PLANETS := [
	[Vector2(278, 371), 131.0],
	[Vector2(550, 160), 66.0],
	[Vector2(782, 432), 78.0],
	[Vector2(884, 179), 47.0],
	[Vector2(539, 566), 50.0],
]
const LOCK_ICON := preload("res://run_system/assets/images/ui_kit_lightline/icon_lock.png")
const STAFF_ICON := preload("res://run_system/assets/images/ship/ui/bridge_staff.png")
const LOCKED_ART_TINT := Color(0.47, 0.49, 0.57)

var _contract_buttons: Array[Button] = []
var _rules_box: VBoxContainer
var _seed_field: LineEdit
var _seed_error: Label
var _back: Button
var _open_planet: Button
var _launch: Button
var _change_hero: Button
var _employee_name: Label
var _picker: HERO_PICKER
var _return_focus: Control
var _launching := false


static func open(host: Node) -> Control:
	var existing := host.get_node_or_null(LAYER_NAME)
	if existing != null:
		return existing.get_child(0) as Control
	var layer := CanvasLayer.new()
	layer.name = LAYER_NAME
	layer.layer = 140
	host.add_child(layer)
	var screen = load("uid://dhsgokhdn54ol").new()  # res://ui/base/planet_select.gd
	screen._return_focus = host.find_child("DepartHotspot", true, false) as Control
	layer.add_child(screen)
	return screen


func _ready() -> void:
	name = "PlanetSelect"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	T.fade_in(self)
	_contract_buttons[current_contract()].grab_focus()


func _input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if is_instance_valid(_picker):
			_picker.dismiss()
			return
		AudioManager.play_sfx("ui_back")
		close()


func close() -> void:
	if is_instance_valid(_return_focus) and _return_focus.is_visible_in_tree():
		_return_focus.grab_focus()
	var layer := get_parent()
	if layer is CanvasLayer and layer.name == LAYER_NAME:
		layer.queue_free()
	else:
		queue_free()


func _build() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color("#344059")
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	var rail := HUD.rail(S.BAR_HEIGHT)
	rail.name = "NavigationRail"
	add_child(rail)
	var header := HBoxContainer.new()
	header.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	header.offset_left = 48
	header.offset_right = -48
	header.offset_bottom = -7
	header.add_theme_constant_override("separation", 16)
	rail.add_child(header)
	header.add_child(HUD.icon(HUD.symbol("bridge"), Vector2(53, 53)))
	var title := FC.label(tr("UI_PLANET_TITLE"), 39, HUD.CREAM)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_back = FC.key("←  " + tr("UI_PLANET_BACK"), FC.MINT, 24)
	_back.name = "PlanetBackButton"
	_back.custom_minimum_size = Vector2(244, 62)
	_back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_back.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_back")
		close()
	)
	header.add_child(_back)

	var body := HBoxContainer.new()
	body.name = "NavigationDesk"
	body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body.offset_left = 40
	body.offset_right = -40
	body.offset_top = S.BAR_HEIGHT + 28
	body.offset_bottom = -35
	body.add_theme_constant_override("separation", 24)
	add_child(body)
	_add_chart(body)
	_add_info_panel(body)

	var controls: Array[Control] = [_back, _open_planet]
	for button in _contract_buttons:
		if not button.disabled:
			controls.append(button)
	if not _change_hero.disabled:
		controls.append(_change_hero)
	controls.append(_seed_field)
	if not _launch.disabled:
		controls.append(_launch)
	FC.focus_loop(controls)
	for button in _contract_buttons:
		if not button.disabled:
			button.focus_neighbor_top = button.get_path_to(_open_planet)
			button.focus_neighbor_bottom = button.get_path_to(_seed_field if _change_hero.disabled else _change_hero)
	_open_planet.focus_neighbor_right = _open_planet.get_path_to(_contract_buttons[current_contract()])


func _add_chart(parent: Container) -> void:
	var shell := PanelContainer.new()
	shell.name = "PlanetChart"
	shell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shell.size_flags_stretch_ratio = 1.48
	shell.add_theme_stylebox_override("panel", FC.shell(false, Color.WHITE, 16))
	parent.add_child(shell)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	shell.add_child(column)
	var heading := HBoxContainer.new()
	heading.custom_minimum_size.y = 58
	heading.add_theme_constant_override("separation", 14)
	column.add_child(heading)
	heading.add_child(FC.heading(tr("UI_DISPATCH_CHART"), 31))
	var counter := FC.label(tr("UI_DISPATCH_OPEN_COUNT").format({"open": 1, "total": PLANETS.size()}), 21, FC.SOFT)
	counter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	heading.add_child(counter)
	var right_inset := Control.new()
	right_inset.custom_minimum_size.x = 8
	heading.add_child(right_inset)

	var window := PanelContainer.new()
	window.name = "ChartWindow"
	window.size_flags_vertical = Control.SIZE_EXPAND_FILL
	window.add_theme_stylebox_override("panel", FC.plate(HUD.INK, 16, 3, 7))
	column.add_child(window)
	var view := Control.new()
	view.clip_contents = true
	window.add_child(view)
	var sky := TextureRect.new()
	sky.texture = S.room_art("planet_select")
	sky.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sky.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view.add_child(sky)
	var chart := Control.new()
	chart.name = "OrbitalMap"
	chart.size = CHART_SIZE
	chart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.add_child(chart)
	chart.draw.connect(_draw_chart.bind(chart))
	for i in PLANETS.size():
		_add_planet(chart, i)
	var fit := func() -> void:
		var zoom := minf(view.size.x / CHART_SIZE.x, view.size.y / CHART_SIZE.y)
		chart.scale = Vector2.ONE * zoom
		chart.position = (view.size - CHART_SIZE * zoom) * 0.5
	view.resized.connect(fit)
	fit.call()


## Fine orbital tracks and the notches around the selected position are part of
## the navigation instrument. The planet art and its input areas stay independent.
func _draw_chart(chart: Control) -> void:
	var origin := Vector2(189, 337)
	var guide := Color("#384358")
	for radius in [238.0, 439.0, 663.0, 865.0]:
		var orbit := PackedVector2Array()
		for step in 129:
			var angle := TAU * step / 128.0
			orbit.append(origin + Vector2(cos(angle) * radius, sin(angle) * radius * 0.61))
		chart.draw_polyline(orbit, guide, 1.5, true)
	var center: Vector2 = PLANETS[0][0]
	var radius: float = PLANETS[0][1] + 21.0
	for step in 4:
		var direction := Vector2.RIGHT.rotated(PI * 0.25 + step * PI * 0.5)
		chart.draw_line(center + direction * radius, center + direction * (radius + 11), HUD.MINT, 3, true)


func _add_planet(chart: Control, index: int) -> void:
	var center: Vector2 = PLANETS[index][0]
	var radius: float = PLANETS[index][1]
	var available := index == 0
	var button := Button.new()
	button.name = "PlanetNode_%d" % index
	button.disabled = not available
	button.focus_mode = Control.FOCUS_ALL if available else Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if available else Control.CURSOR_FORBIDDEN
	button.position = center - Vector2.ONE * radius
	button.size = Vector2.ONE * radius * 2
	button.pivot_offset = button.size * 0.5
	var art := S.planet_art(index)
	var face: StyleBox = StyleBoxEmpty.new()
	if art == null:
		face = HUD.box(Color("#33394c"), roundi(radius), Color("#576077"), 3)
	for state in ["normal", "hover", "pressed", "disabled"]:  # bare-ok: theme states
		button.add_theme_stylebox_override(state, face)
	var focus := HUD.box(Color.TRANSPARENT, ceili(radius), FC.GOLD, 4)
	focus.draw_center = false
	focus.set_expand_margin_all(15)
	button.add_theme_stylebox_override("focus", focus)  # bare-ok: theme state
	var location := "P-%02d" % (index + 1)
	var caption := tr("UI_PLANET_RUST_TOWN") if available else location
	button.accessibility_name = "%s · %s" % [location, tr("UI_PLANET_RUST_TOWN") if available else tr("UI_PLANET_LOCKED")]
	Tooltip.bind_hover(button, button.accessibility_name)
	chart.add_child(button)
	if available:
		_open_planet = button
		_add_glow_ring(button, radius)
		button.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_contract_buttons[current_contract()].grab_focus()
		)
		_bind_planet_feedback(button)
	if art != null:
		var portrait := HUD.icon(art, Vector2.ZERO)
		portrait.name = "PlanetArt"
		portrait.stretch_mode = TextureRect.STRETCH_SCALE
		portrait.size = button.size * (S.PLANET_ART_SIZE / S.PLANET_ART_DISC)
		portrait.position = (button.size - portrait.size) * 0.5
		if not available:
			portrait.modulate = LOCKED_ART_TINT
		button.add_child(portrait)
	if not available:
		var socket := PanelContainer.new()
		socket.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var diameter := minf(49.0, radius * 0.8)
		var bezel := HUD.box(HUD.MUTED, ceili(diameter * 0.5), HUD.INK, 2)
		bezel.set_content_margin_all(4)
		socket.add_theme_stylebox_override("panel", bezel)
		socket.size = Vector2.ONE * diameter
		socket.position = (button.size - socket.size) * 0.5
		socket.add_child(HUD.icon(LOCK_ICON, Vector2.ONE * (diameter - 8)))
		button.add_child(socket)
	var name_label := FC.label(caption, 36 if available else 23, HUD.CREAM if available else HUD.MUTED)
	name_label.name = "PlanetName_%d" % index
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.position = Vector2(center.x - 155, center.y + radius + (16 if available else 5))
	name_label.size = Vector2(310, 46)
	chart.add_child(name_label)


func _add_glow_ring(button: Button, radius: float) -> void:
	var ring := Panel.new()
	ring.name = "PlanetGlowRing"
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := HUD.box(Color.TRANSPARENT, ceili(radius + 9), HUD.MINT, 4)
	style.draw_center = false
	ring.add_theme_stylebox_override("panel", style)
	ring.position = Vector2.ONE * -9
	ring.size = Vector2.ONE * (radius + 9) * 2
	button.add_child(ring)


func _bind_planet_feedback(button: Button) -> void:
	button.mouse_entered.connect(func() -> void:
		AudioManager.play_sfx("ui_hover")
		_scale_planet(button, 1.045)
	)
	button.mouse_exited.connect(func() -> void: _scale_planet(button, 1.0))
	button.button_down.connect(func() -> void: _scale_planet(button, 0.98))
	button.button_up.connect(func() -> void: _scale_planet(button, 1.045 if button.is_hovered() else 1.0))


func _scale_planet(button: Button, target: float) -> void:
	if button.has_meta("scale_tween"):
		var running := button.get_meta("scale_tween") as Tween
		if running != null and running.is_valid():
			running.kill()
	var tween := button.create_tween().set_ignore_time_scale(true)
	tween.tween_property(button, "scale", Vector2.ONE * target, 0.12).set_trans(Tween.TRANS_SINE)
	button.set_meta("scale_tween", tween)


func _add_info_panel(parent: Container) -> void:
	var panel := PanelContainer.new()
	panel.name = "PlanetInfoPanel"
	panel.custom_minimum_size.x = 590
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", FC.shell(false, Color.WHITE, 29))
	parent.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 11)
	panel.add_child(col)
	col.add_child(FC.heading(tr("UI_DISPATCH_FORM"), 24))
	col.add_child(FC.label(tr("UI_PLANET_RUST_TOWN"), 57))
	var desc := FC.label(tr("UI_PLANET_RUST_TOWN_DESC"), 23, FC.SOFT)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(desc)
	col.add_child(FC.rule(FC.EDGE))
	col.add_child(FC.label(tr("UI_PLANET_CONTRACT"), 30))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	col.add_child(row)
	var max_unlocked := clampi(MetaProgress.max_ascension, 0, MAX_CONTRACT)
	for level in range(MAX_CONTRACT + 1):
		var button := FC.key("A%d" % level, FC.WHITE, 24)
		button.name = "ContractButton_%d" % level
		button.toggle_mode = true
		button.disabled = level > max_unlocked
		button.custom_minimum_size.y = 58
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if button.disabled:
			Tooltip.bind_hover(button, tr("UI_DISPATCH_UNLOCK").format({"level": level - 1, "next": level}))
		button.add_theme_stylebox_override("pressed", FC.plate(FC.MINT, 12, 3, 5))  # bare-ok: theme state
		button.add_theme_stylebox_override("hover_pressed", FC.plate(FC.MINT.lightened(0.13), 12, 3, 5))  # bare-ok: theme state
		button.pressed.connect(func() -> void: AudioManager.play_sfx("ui_click"))
		button.pressed.connect(choose_contract.bind(level))
		row.add_child(button)
		_contract_buttons.append(button)
	var scroll := ScrollContainer.new()
	scroll.name = "ContractRulesScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.follow_focus = true
	col.add_child(scroll)
	_rules_box = VBoxContainer.new()
	_rules_box.name = "ContractRules"
	_rules_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rules_box.add_theme_constant_override("separation", 5)
	scroll.add_child(_rules_box)

	if max_unlocked < MAX_CONTRACT:
		var clearance := FC.label(tr("UI_DISPATCH_UNLOCK").format({"level": max_unlocked, "next": max_unlocked + 1}), 20, FC.SOFT)
		clearance.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(clearance)
	col.add_child(FC.rule(FC.EDGE))
	var employee := HBoxContainer.new()
	employee.add_theme_constant_override("separation", 9)
	employee.add_child(HUD.icon(STAFF_ICON, Vector2(36, 36)))
	var employee_label := FC.label(tr("UI_DISPATCH_EMPLOYEE"), 22, FC.SOFT)
	employee_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	employee.add_child(employee_label)
	var hero_id := _assigned_hero()
	_employee_name = FC.label(HERO_PICKER.employee_name(hero_id), 27)
	_employee_name.name = "AssignedEmployee"
	_employee_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_employee_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_employee_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	employee.add_child(_employee_name)
	_change_hero = FC.key(tr("UI_DISPATCH_CHANGE_HERO"), FC.MINT, 24)
	_change_hero.name = "ChangeHero"
	_change_hero.custom_minimum_size = Vector2(184, 44)
	_change_hero.disabled = hero_id.is_empty()
	_change_hero.pressed.connect(_open_hero_picker)
	employee.add_child(_change_hero)
	col.add_child(employee)
	col.add_child(FC.label(tr("UI_DISPATCH_SEED"), 24))
	_seed_field = LineEdit.new()
	_seed_field.name = "SeedField"
	_seed_field.placeholder_text = tr("UI_DISPATCH_RANDOM")
	_seed_field.accessibility_name = tr("UI_HOME_SEED_PLACEHOLDER")
	_seed_field.max_length = 16
	_seed_field.custom_minimum_size.y = 53
	_seed_field.add_theme_font_override("font", HUD.font())
	_seed_field.add_theme_font_size_override("font_size", 21)
	_seed_field.add_theme_color_override("font_color", FC.INK)
	_seed_field.add_theme_color_override("font_placeholder_color", FC.SOFT)
	col.add_child(_seed_field)
	_seed_error = FC.label(tr("UI_HOME_SEED_INVALID"), 19, Color("#98412f"))
	_seed_error.name = "SeedError"
	_seed_error.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_seed_error)
	_style_seed_field(false)
	_seed_field.text_changed.connect(func(_value: String) -> void: _style_seed_field(false))
	_seed_field.text_submitted.connect(func(_value: String) -> void: _launch.grab_focus())

	_launch = FC.key(tr("UI_PLANET_LAUNCH") + "   →", FC.GOLD, 39)
	_launch.name = "StartRunButton"
	_launch.disabled = hero_id.is_empty()
	_launch.custom_minimum_size.y = 82
	_launch.pressed.connect(func() -> void: AudioManager.play_sfx("ui_click"))
	_launch.pressed.connect(launch_run)
	col.add_child(_launch)
	choose_contract(current_contract())


func current_contract() -> int:
	var max_unlocked := clampi(MetaProgress.max_ascension, 0, MAX_CONTRACT)
	RunManager.pending_ascension = clampi(RunManager.pending_ascension, 0, max_unlocked)
	return RunManager.pending_ascension


func choose_contract(level: int) -> void:
	RunManager.pending_ascension = clampi(level, 0, clampi(MetaProgress.max_ascension, 0, MAX_CONTRACT))
	for index in _contract_buttons.size():
		var button := _contract_buttons[index]
		button.set_pressed_no_signal(index == RunManager.pending_ascension)
	if is_instance_valid(_open_planet):
		_open_planet.focus_neighbor_right = _open_planet.get_path_to(_contract_buttons[RunManager.pending_ascension])
	_fill_rules(RunManager.pending_ascension)


func _fill_rules(level: int) -> void:
	for child in _rules_box.get_children():
		_rules_box.remove_child(child)
		child.queue_free()
	var rules: Array = []
	for rule_id in MODEL_DB.ids("ascension"):
		var data: Dictionary = MODEL_DB.data("ascension", rule_id)
		if int(data.get("level", 99)) <= level:
			rules.append([int(data.get("level", 0)), str(rule_id), data])
	rules.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	if rules.is_empty():
		var standard := FC.label(tr("UI_PLANET_CONTRACT_NONE"), 22, FC.SOFT)
		standard.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_rules_box.add_child(standard)
	for rule in rules:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		_rules_box.add_child(row)
		var level_marker := FC.label("A%d" % int(rule[0]), 21, Color("#23665c"))
		level_marker.custom_minimum_size.x = 38
		row.add_child(level_marker)
		var key := "UI_PLANET_RULE_%s_DESC" % MODEL_ID.key_entry(str(rule[1])).to_upper()
		var data: Dictionary = rule[2]
		var line := FC.label(Settings.t(key, str(data.get("description", rule[1]))), 21)
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(line)


func _style_seed_field(invalid: bool) -> void:
	_seed_field.set_meta("seed_invalid", invalid)
	_seed_error.visible = invalid
	Tooltip.bind_hover(_seed_field, tr("UI_HOME_SEED_INVALID") if invalid else "")
	for state in ["normal", "focus"]:  # bare-ok: theme states
		var box := T.input_box(invalid)
		box.content_margin_left = 15
		box.content_margin_right = 15
		_seed_field.add_theme_stylebox_override(state, box)


func resolve_seed_input() -> Dictionary:
	var raw := _seed_field.text.strip_edges()
	if raw.is_empty():
		return {"ok": true, "seed": ""}
	if not RUN_RNG_SET.is_valid_seed(raw):
		return {"ok": false, "seed": ""}
	return {"ok": true, "seed": RUN_RNG_SET.canonicalize(raw)}


func _assigned_hero() -> String:
	var roster := ACTS.selectable_heroes()
	if RunManager.pending_hero_id in roster:
		return RunManager.pending_hero_id
	if DEFAULT_HERO_ID in roster:
		return DEFAULT_HERO_ID
	return roster[0] if not roster.is_empty() else ""


func _open_hero_picker() -> void:
	if is_instance_valid(_picker) or _change_hero.disabled:
		return
	AudioManager.play_sfx("ui_click")
	_picker = HERO_PICKER.new()
	_picker.roster = ACTS.selectable_heroes()
	_picker.assigned = _assigned_hero()
	_picker.confirmed.connect(func(id: String) -> void:
		RunManager.pending_hero_id = id
		_employee_name.text = HERO_PICKER.employee_name(id)
	)
	_picker.tree_exiting.connect(func() -> void:
		if is_visible_in_tree() and not is_queued_for_deletion():
			_change_hero.grab_focus()
	)
	add_child(_picker)


func launch_run() -> void:
	if _launching or is_instance_valid(_picker) or _launch.disabled:
		return
	var seed_input := resolve_seed_input()
	if not bool(seed_input["ok"]):
		_style_seed_field(true)
		_seed_field.grab_focus()
		return
	_launching = true
	_launch.disabled = true
	RunManager.start_new_run(_assigned_hero(), [], current_contract(), str(seed_input["seed"]))
	SceneTransition.change_to_packed(MAP_PACKED)

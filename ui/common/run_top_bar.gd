extends Control

## The persistent field HUD. Hosts wire the portrait, deck, settings and tool
## signals to their existing screens. Only the first 80 pixels are opaque.
const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const HUD = preload("uid://bce7d8t1gx9nr")  # res://ui/common/theme/bureau_hud.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd
const HERO_IDLE_DIR := "res://battle_scene/assets/images/heroes/"
const MAIN_BAR_HEIGHT := 80.0
const PAGE_ART_TOP := MAIN_BAR_HEIGHT
const RELIC_ROW_TOP := 84.0
const RELIC_ROW_HEIGHT := 46.0
const BAR_HEIGHT := 132.0
const CANVAS_LAYER := 150
const TOOL_SIZE := Vector2(78, 44)

signal deck_pressed
signal character_pressed
signal settings_pressed
signal tool_used(index: int)

var hp_from_player := false
var player_source: Object
var show_character_button := true
var show_settings_button := false
var show_tools := false

var _hp_label: Label
var _level_label: Label
var _xp_label: Label
var _xp_tick: ProgressBar
var _gold_label: Label
var _floor_label: Label
var _relic_shelf: HBoxContainer
var _tool_shelf: HBoxContainer
var _portrait_label: Label
var _portrait_texture: TextureRect
var _time_label: Label
var _last_time_secs := -1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	# Combat routes Enter, Space and the D-pad to its hand and turn controls.
	if hp_from_player:
		focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	anchor_right = 1.0
	offset_bottom = BAR_HEIGHT
	custom_minimum_size = Vector2(0, BAR_HEIGHT)
	_build()
	_connect_state_sources()
	_refresh_all()


func _build() -> void:
	var band := HUD.rail(MAIN_BAR_HEIGHT)
	band.name = "BackgroundArt"
	add_child(band)
	var row := HBoxContainer.new()
	row.name = "MainRow"
	row.anchor_right = 1.0
	row.offset_left = 18
	row.offset_right = -14
	row.offset_top = 2
	row.offset_bottom = MAIN_BAR_HEIGHT - 8
	row.add_theme_constant_override("separation", 20)
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(row)
	row.add_child(_make_portrait())

	var vitals := _readout(row, "VitalsGroup", 8)
	var heart := HUD.icon(HUD.symbol("heart"), Vector2(58, 58))
	heart.name = "HeartIcon"
	vitals.add_child(heart)
	_hp_label = HUD.label(45, HUD.CORAL)
	_hp_label.name = "HpLabel"
	vitals.add_child(_hp_label)
	row.add_child(HUD.divider(42))
	row.add_child(_make_experience())
	row.add_child(HUD.divider(42))

	var wallet := _readout(row, "CapsGroup", 6)
	wallet.mouse_filter = Control.MOUSE_FILTER_PASS
	wallet.accessibility_name = tr("UI_SHIP_SCRIP_TOOLTIP")
	Tooltip.bind_hover(wallet, wallet.accessibility_name)
	wallet.add_child(HUD.icon(HUD.symbol("caps"), Vector2(74, 69)))
	_gold_label = HUD.label(45)
	wallet.add_child(_gold_label)
	row.add_child(HUD.divider(42))

	_tool_shelf = _readout(row, "ToolShelf", 0)
	RunManager.tools_changed.connect(refresh_tools)
	refresh_tools()

	var spacer := Control.new()
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)

	row.add_child(HUD.divider(42))
	_floor_label = HUD.label(36)
	_floor_label.name = "FloorLabel"
	row.add_child(_floor_label)
	row.add_child(HUD.divider(42))

	var deck := Button.new()
	deck.name = "DeckButton"
	deck.custom_minimum_size = Vector2(66, 62)
	deck.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	deck.icon = HUD.symbol("deck")
	deck.expand_icon = true
	deck.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	deck.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	deck.accessibility_name = tr("UI_BATTLE_VIEW_RUN_DECK")
	HUD.style_button(deck, StyleBoxEmpty.new(), HUD.box(HUD.HOVER, 10), HUD.box(HUD.INK, 10))
	Tooltip.bind_hover(deck, deck.accessibility_name)
	deck.pressed.connect(func() -> void: deck_pressed.emit())
	row.add_child(deck)
	row.add_child(HUD.divider(42))

	var timer := _readout(row, "TimerGroup", 4)
	var clock_icon := HUD.icon(HUD.symbol("timer"), Vector2(55, 55))
	clock_icon.name = "TimerIcon"
	timer.add_child(clock_icon)
	_time_label = HUD.label(38)
	_time_label.name = "TimeLabel"
	_time_label.text = "00:00"
	timer.add_child(_time_label)

	if show_settings_button:
		row.add_child(HUD.divider(42))
		var gear := HUD.settings_button(tr("SETTINGS_BUTTON"))
		gear.name = "RunSettingsButton"
		gear.pressed.connect(func() -> void: settings_pressed.emit())
		row.add_child(gear)

	_relic_shelf = HBoxContainer.new()
	_relic_shelf.name = "RelicShelf"
	_relic_shelf.anchor_right = 1.0
	_relic_shelf.offset_left = 18
	_relic_shelf.offset_top = RELIC_ROW_TOP
	_relic_shelf.offset_right = -18
	_relic_shelf.offset_bottom = RELIC_ROW_TOP + RELIC_ROW_HEIGHT
	_relic_shelf.mouse_filter = Control.MOUSE_FILTER_PASS
	_relic_shelf.add_theme_constant_override("separation", 10)
	add_child(_relic_shelf)


func _readout(parent: Control, node_name: String, gap: int) -> HBoxContainer:
	var group := HBoxContainer.new()
	group.name = node_name
	group.alignment = BoxContainer.ALIGNMENT_CENTER
	group.add_theme_constant_override("separation", gap)
	group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(group)
	return group


func _make_portrait() -> Button:
	var portrait := Button.new()
	portrait.name = "PortraitButton"
	portrait.custom_minimum_size = Vector2(93, 68)
	portrait.clip_contents = true
	if show_character_button:
		portrait.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		portrait.accessibility_name = tr("UI_SHIP_KEY_CHARACTER")
		Tooltip.bind_hover(portrait, portrait.accessibility_name)
		HUD.style_button(portrait, StyleBoxEmpty.new(), HUD.box(HUD.HOVER, 10), HUD.box(HUD.INK, 10))
		portrait.pressed.connect(func() -> void: character_pressed.emit())
	else:
		portrait.focus_mode = Control.FOCUS_NONE
		portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		portrait.flat = true

	_portrait_texture = HUD.icon(null, Vector2.ZERO)
	_portrait_texture.name = "PortraitTexture"
	_portrait_texture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	portrait.add_child(_portrait_texture)

	_portrait_label = HUD.label(35)
	_portrait_label.name = "PortraitLabel"
	_portrait_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_portrait_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	portrait.add_child(_portrait_label)
	_load_hero_portrait()
	return portrait


func _make_experience() -> VBoxContainer:
	var experience := VBoxContainer.new()
	experience.name = "XpGroup"
	experience.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	experience.add_theme_constant_override("separation", -4)
	experience.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_level_label = HUD.label(25)
	_level_label.name = "LevelLabel"
	experience.add_child(_level_label)
	var progress := _readout(experience, "XpProgress", 8)
	_xp_tick = ProgressBar.new()
	_xp_tick.name = "XpTick"
	_xp_tick.custom_minimum_size = Vector2(110, 15)
	_xp_tick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_xp_tick.show_percentage = false
	_xp_tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_xp_tick.add_theme_stylebox_override("background", HUD.box(Color("#686e8b"), 8, HUD.INK, 2))
	_xp_tick.add_theme_stylebox_override("fill", HUD.box(HUD.MINT, 7))
	progress.add_child(_xp_tick)
	_xp_label = HUD.label(23)
	_xp_label.name = "XpLabel"
	progress.add_child(_xp_label)
	return experience


func _load_hero_portrait() -> void:
	var hero_data: Dictionary = RunManager.current_hero_data
	var sprite_id: String = str(hero_data.get("sprite_id", RunManager.current_hero_id))
	var hero_name: String = str(hero_data.get("name", sprite_id))

	var fallback_letter: String = "?"
	if not hero_name.is_empty():
		fallback_letter = hero_name.substr(0, 1).to_upper()

	# Prefer a dedicated headshot. Fall back to idle frames for older heroes.
	var tex: Texture2D = null
	if not sprite_id.is_empty():
		var headshot_path := "%s%s/%s_headshot.png" % [HERO_IDLE_DIR, sprite_id, sprite_id]
		if ResourceLoader.exists(headshot_path):
			var loaded = load(headshot_path)
			if loaded is Texture2D:
				tex = loaded
		var idle_path := "%s%s/idle/%s_idle_0.png" % [HERO_IDLE_DIR, sprite_id, sprite_id]
		if not tex and ResourceLoader.exists(idle_path):
			var loaded = load(idle_path)
			if loaded is Texture2D:
				tex = loaded
		# Fallback: try _idle_1.png (some heroes start at 1)
		if not tex:
			var alt_path := "%s%s/idle/%s_idle_1.png" % [HERO_IDLE_DIR, sprite_id, sprite_id]
			if ResourceLoader.exists(alt_path):
				var loaded = load(alt_path)
				if loaded is Texture2D:
					tex = loaded

	if tex:
		_portrait_texture.texture = tex
		_portrait_texture.visible = true
		_portrait_label.visible = false
	else:
		_portrait_texture.visible = false
		_portrait_label.text = fallback_letter


func _process(_delta: float) -> void:
	if not _time_label:
		return
	var secs := _run_elapsed_secs()
	if secs == _last_time_secs:
		return
	_last_time_secs = secs
	if secs < 3600:
		_time_label.text = "%02d:%02d" % [secs / 60, secs % 60]
	else:
		_time_label.text = "%d:%02d:%02d" % [secs / 3600, (secs / 60) % 60, secs % 60]
	# XP and floor can change underneath the persistent HUD during rewards.
	_refresh_vitals()
	_refresh_caps_floor()


## Seconds since the run started (RunManager.run_started_msec; 0 when no run).
func _run_elapsed_secs() -> int:
	var raw = RunManager.get("run_started_msec")
	var start: int = int(raw) if raw != null else 0
	if start <= 0:
		return 0
	return maxi(0, int((Time.get_ticks_msec() - start) / 1000))


func _connect_state_sources() -> void:
	_connect_once(RunManager, "health_changed", "_on_rm_health")
	_connect_once(RunManager, "resources_changed", "_on_rm_resources")
	_connect_once(RunManager, "backpack_changed", "_on_rm_backpack")
	_connect_once(RunManager, "relics_updated", "_on_rm_relics")
	if hp_from_player and is_instance_valid(player_source):
		_connect_once(player_source, "health_changed", "_on_player_health")


func _connect_once(source: Object, signal_name: String, method_name: String) -> void:
	if not is_instance_valid(source) or not source.has_signal(signal_name):
		return
	var cb := Callable(self, method_name)
	if not source.is_connected(signal_name, cb):
		source.connect(signal_name, cb)


func _refresh_all() -> void:
	_refresh_vitals()
	_refresh_caps_floor()
	_refresh_relics()


func _hp_values() -> Vector2:
	if hp_from_player and is_instance_valid(player_source):
		return Vector2(player_source.health, player_source.max_health)
	return Vector2(RunManager.current_health, RunManager.max_health)


func _refresh_vitals() -> void:
	if not _hp_label or not _xp_label or not _xp_tick:
		return
	var hp := _hp_values()
	_hp_label.text = "%d/%d" % [int(hp.x), int(hp.y)]

	var lvl: int = RunManager.level
	var need: int = RunManager.xp_to_next(lvl)
	var have: int = RunManager.xp
	_xp_tick.max_value = maxf(1.0, float(need))
	_xp_tick.value = clampf(float(have), 0.0, float(need))
	_level_label.text = tr("UI_TOPBAR_LEVEL_ONLY").format({"lvl": lvl})
	_xp_label.text = "%d/%d" % [have, need]


func _refresh_caps_floor() -> void:
	if not _gold_label:
		return
	_gold_label.text = str(RunManager.gold)
	if _floor_label:
		_floor_label.text = tr("UI_TOPBAR_FLOOR_FMT").format({"n": RunManager.current_floor})


## Rebuild the top-bar tool slots from RunManager.tool_inventory (StS2-style).
func refresh_tools() -> void:
	if not is_instance_valid(_tool_shelf):
		return
	for c in _tool_shelf.get_children():
		c.queue_free()
	var inv: Array = RunManager.tool_inventory
	# The compact shared HUD exposes exactly one active tool at a time. If the
	# run owns more, consuming index 0 naturally advances the next one into view.
	if not inv.is_empty():
		_tool_shelf.add_child(_make_tool_slot(0, str(inv[0])))
	else:
		_tool_shelf.add_child(_make_empty_tool_slot())


func _make_empty_tool_slot() -> Control:
	var p := Panel.new()
	p.name = "EmptyToolSlot"
	p.custom_minimum_size = TOOL_SIZE
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", HUD.box(HUD.INK, 9, Color("#64738a"), 2))
	return p


## A filled tool slot: icon (or first-letter fallback) + tooltip; in battle a press
## emits tool_used(index) so the host resolves + consumes it.
func _make_tool_slot(index: int, tool_id: String) -> Button:
	var data := RunManager.get_tool_data(tool_id)
	var title := Settings.t(
		"TOOL_%s_TITLE" % MODEL_ID.key_entry(tool_id), str(data.get("title", _humanize_id(tool_id)))
	)
	var desc := Settings.t("TOOL_%s_DESC" % MODEL_ID.key_entry(tool_id), "")
	var b := Button.new()
	b.custom_minimum_size = TOOL_SIZE
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.focus_mode = Control.FOCUS_ALL if show_tools else Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if show_tools else Control.CURSOR_ARROW
	b.accessibility_name = title
	var tip_text := (
		("[b]%s[/b]\n%s" % [title, desc]) if not desc.is_empty() else "[b]%s[/b]" % title
	)
	Tooltip.bind_hover(b, tip_text)
	var icon_path := str(data.get("icon", ""))
	if icon_path != "" and ResourceLoader.exists(icon_path):
		b.icon = load(icon_path)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		b.text = _short_label(title)
		b.add_theme_font_size_override("font_size", 18)
		b.add_theme_color_override("font_color", HUD.CREAM)
	var socket := HUD.box(HUD.SOCKET, 10, HUD.MINT, 3)
	HUD.style_button(b, socket, HUD.box(HUD.HOVER, 10, HUD.MINT, 3), HUD.box(HUD.INK, 10, HUD.MINT, 3))
	if show_tools:
		b.pressed.connect(func() -> void: tool_used.emit(index))
	return b


func _refresh_relics() -> void:
	if not _relic_shelf:
		return
	for child in _relic_shelf.get_children():
		child.queue_free()
	var ids: Array = RunManager.relics if typeof(RunManager.relics) == TYPE_ARRAY else []
	if ids.is_empty():
		return
	for relic_id in ids:
		_relic_shelf.add_child(_make_relic_medallion(str(relic_id)))


class RelicMedallion extends Button:
	var relic_id: String
	var pulse: Tween


func pulse_relic(relic_id: String) -> void:
	for chip: RelicMedallion in _relic_shelf.get_children():
		if chip.relic_id != relic_id or chip.is_queued_for_deletion():
			continue
		if chip.pulse:
			chip.pulse.kill()
		chip.pivot_offset = chip.size * 0.5
		chip.scale = Vector2.ONE
		chip.pulse = chip.create_tween()
		chip.pulse.tween_property(chip, "scale", Vector2.ONE * 1.23, 0.08)
		chip.pulse.tween_property(chip, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _make_relic_medallion(relic_id: String) -> Button:
	var data := _load_relic_data(relic_id)
	var title := Settings.t(
		"RELIC_%s_TITLE" % MODEL_ID.key_entry(relic_id), str(data.get("title", _humanize_id(relic_id)))
	)
	var desc := Settings.t("RELIC_%s_DESC" % MODEL_ID.key_entry(relic_id), str(data.get("description", "")))

	var chip := RelicMedallion.new()
	chip.relic_id = relic_id
	chip.text = _short_label(title)
	chip.custom_minimum_size = Vector2(50, RELIC_ROW_HEIGHT)
	chip.focus_mode = Control.FOCUS_NONE
	chip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	# StS-style: bare relic art, no frame / background box. The tooltip + the
	# pointing-hand cursor are the affordance; every state stays frameless.
	chip.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	chip.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	chip.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	chip.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	chip.add_theme_color_override("font_color", T.TEXT_MAIN)
	chip.add_theme_font_size_override("font_size", 20)  # old 18

	var icon_path := str(data.get("icon", ""))
	if not icon_path.is_empty():
		var tex := _load_icon_texture(_resolve_relic_icon_path(icon_path))
		if tex is Texture2D:
			chip.icon = tex
			chip.expand_icon = true
			chip.text = ""

	# Lambda safety (project bug class): guard the captured chip with
	# is_instance_valid; hide-on-tree_exited with an owner token so a stale
	# callback can't leak a tooltip past a relic-shelf rebuild.
	var tip_text := (
		("[b]%s[/b]\n%s" % [title, desc]) if not desc.is_empty() else "[b]%s[/b]" % title
	)
	var chip_ref: Button = chip
	var chip_id: int = chip.get_instance_id()
	chip.mouse_entered.connect(
		func():
			if not is_instance_valid(chip_ref):
				return
			Tooltip.show(
				tip_text, chip_ref.global_position + Vector2(chip_ref.size.x * 0.5, 0), chip_id
			)
	)
	chip.mouse_exited.connect(Tooltip.hide_if_owner.bind(chip_id))
	chip.tree_exited.connect(Tooltip.hide_if_owner.bind(chip_id))
	return chip


func _on_rm_health(_c: int, _m: int) -> void:
	_refresh_vitals()


func _on_rm_resources(_g: int, _scrap: int) -> void:
	_refresh_caps_floor()


func _on_rm_backpack() -> void:
	_refresh_caps_floor()


func _on_rm_relics() -> void:
	_refresh_relics()


func _on_player_health(_current: int) -> void:
	_refresh_vitals()


func _load_relic_data(relic_id: String) -> Dictionary:
	return RunManager.get_relic_data(relic_id)


## Relic icons are authored as res:// paths (DataValidator checks them).
func _resolve_relic_icon_path(icon_path: String) -> String:
	return icon_path


func _load_icon_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var loaded = load(path)
		if loaded is Texture2D:
			return loaded
	if FileAccess.file_exists(path):
		var image := Image.load_from_file(path)
		if image:
			return ImageTexture.create_from_image(image)
	return null


func _humanize_id(value: String) -> String:
	return value.replace("_", " ").capitalize()


func _short_label(value: String) -> String:
	if value.is_empty():
		return "?"
	return value.substr(0, 1).to_upper()

## Company-ship top bar (base only): Caps and Scrap capsules on the left, the
## five room tabs in the centre, the settings gear on the right. A locked room's
## tab is grey with a padlock but still clickable (the room offers repair).
## Emits room_selected / settings_pressed; the base scene does the switching.
extends Control

const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const S = preload("uid://fkx0uegvv1ot")  # res://ui/common/theme/ship_theme.gd

const ROOM_ORDER := ["medical", "shop", "bridge", "workshop", "storage"]
## Rooms backed by a lockable building (storage and the bridge never lock).
const ROOM_BUILDING := {"medical": "clinic", "shop": "market", "workshop": "forge"}
const TAB_SIZE := Vector2(196, 76)
const CURRENCY_ICON_DIR := "res://run_system/assets/images/home/currency/"
const GEAR_ICON := "res://run_system/assets/images/ui_kit_lightline/icon_gear.png"
const LOCK_ICON := "res://run_system/assets/images/ui_kit_lightline/icon_lock.png"

signal room_selected(room_id: String)
signal settings_pressed

var active_room := "bridge"
var _tabs: Dictionary = {}
var _pill_labels: Dictionary = {}


static func is_room_locked(room_id: String) -> bool:
	var building := str(ROOM_BUILDING.get(room_id, ""))
	return building != "" and MetaProgress.get_building_tier(building) <= 0


func _ready() -> void:
	name = "ShipTopBar"
	anchor_left = 0.0
	anchor_right = 1.0
	anchor_top = 0.0
	anchor_bottom = 0.0
	offset_left = 0.0
	offset_right = 0.0
	offset_top = 0.0
	offset_bottom = S.BAR_HEIGHT
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	MetaProgress.caps_changed.connect(_on_meta_changed)
	MetaProgress.scrap_changed.connect(_on_meta_changed)
	MetaProgress.buildings_changed.connect(refresh)
	refresh()


func _build() -> void:
	var band := Panel.new()
	band.name = "ShipTopBarBand"
	band.set_anchors_preset(Control.PRESET_FULL_RECT)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.add_theme_stylebox_override("panel", S.bar_box())
	add_child(band)

	var pad := MarginContainer.new()
	pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad.add_theme_constant_override("margin_left", 24)
	pad.add_theme_constant_override("margin_right", 24)
	pad.add_theme_constant_override("margin_top", 12)
	pad.add_theme_constant_override("margin_bottom", 14)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pad)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(row)

	var left := HBoxContainer.new()
	left.name = "ShipCurrencies"
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 14)
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(left)
	_pill_labels["caps"] = _make_pill(left, "caps", "CapsPill")
	_pill_labels["scrap"] = _make_pill(left, "scrap", "ScrapPill")

	row.add_child(_separator())

	var tabs := HBoxContainer.new()
	tabs.name = "RoomTabs"
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 12)
	tabs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(tabs)
	for room_id in ROOM_ORDER:
		var tab := _make_tab(str(room_id))
		tabs.add_child(tab)
		_tabs[room_id] = tab

	row.add_child(_separator())

	var right := HBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.alignment = BoxContainer.ALIGNMENT_END
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(right)
	var gear := Button.new()
	gear.name = "ShipSettingsButton"
	gear.custom_minimum_size = Vector2(76, 76)
	gear.focus_mode = Control.FOCUS_NONE
	gear.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	Tooltip.bind_hover(gear, tr("PAUSE_SETTINGS"))
	var gear_box := S.plaque_box(S.YELLOW)
	var gear_hover := S.plaque_box(S.YELLOW.lightened(0.25))
	gear.add_theme_stylebox_override("normal", gear_box)
	gear.add_theme_stylebox_override("hover", gear_hover)
	gear.add_theme_stylebox_override("pressed", gear_hover)
	gear.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	gear.add_child(_centered_icon(GEAR_ICON, Vector2(46, 46)))
	gear.pressed.connect(func() -> void: AudioManager.play_sfx("ui_click"))
	gear.pressed.connect(func() -> void: settings_pressed.emit())
	right.add_child(gear)


func _separator() -> Control:
	var line := ColorRect.new()
	line.color = S.INK
	line.custom_minimum_size = Vector2(4, 0)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line


func _make_pill(parent: Control, currency: String, node_name: String) -> Label:
	var pill := PanelContainer.new()
	pill.name = node_name
	pill.custom_minimum_size = Vector2(180, 0)
	pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pill.mouse_filter = Control.MOUSE_FILTER_PASS
	pill.add_theme_stylebox_override("panel", S.pill_box())
	Tooltip.bind_hover(pill, tr("UI_SHIP_CURRENCY_%s" % currency.to_upper()))
	parent.add_child(pill)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(row)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(44, 44)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var path := CURRENCY_ICON_DIR + currency + ".png"
	if ResourceLoader.exists(path):
		icon.texture = load(path)
	row.add_child(icon)
	var label := Label.new()
	label.name = "Amount"
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_override("font", T.display_font(700))
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", T.PANEL_INK)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)
	return label


func _make_tab(room_id: String) -> Button:
	var tab := Button.new()
	tab.name = "RoomTab_%s" % room_id
	tab.custom_minimum_size = TAB_SIZE
	tab.focus_mode = Control.FOCUS_NONE
	tab.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tab.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	tab.mouse_entered.connect(func() -> void: AudioManager.play_sfx("ui_hover"))
	tab.pressed.connect(
		func() -> void:
			AudioManager.play_sfx("ui_click")
			room_selected.emit(room_id)
	)

	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tab.add_child(row)
	var icon := TextureRect.new()
	icon.name = "TabIcon"
	icon.custom_minimum_size = Vector2(50, 50)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = S.tab_icon(room_id)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var label := Label.new()
	label.name = "TabLabel"
	label.text = tr("UI_SHIP_ROOM_%s" % room_id.to_upper())
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", T.display_font(700))
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", T.PANEL_INK)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)

	var lock := TextureRect.new()
	lock.name = "RoomTabLock_%s" % room_id
	lock.size = Vector2(26, 34)
	lock.position = Vector2(TAB_SIZE.x - 22, -10)
	lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(LOCK_ICON):
		lock.texture = load(LOCK_ICON)
	tab.add_child(lock)
	return tab


func _centered_icon(path: String, size: Vector2) -> Control:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := TextureRect.new()
	icon.custom_minimum_size = size
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(path):
		icon.texture = load(path)
	center.add_child(icon)
	return center


func set_active_room(room_id: String) -> void:
	active_room = room_id
	refresh()


func refresh() -> void:
	for currency in _pill_labels:
		var label := _pill_labels[currency] as Label
		if is_instance_valid(label):
			label.text = str(MetaProgress.caps if currency == "caps" else MetaProgress.scrap)
	for room_id in _tabs:
		var tab := _tabs[room_id] as Button
		if not is_instance_valid(tab):
			continue
		var locked := is_room_locked(str(room_id))
		var state := "active" if room_id == active_room else ("locked" if locked else "normal")
		tab.add_theme_stylebox_override("normal", S.tab_box(state))
		tab.add_theme_stylebox_override("hover", S.tab_box("active" if state == "active" else "hover"))
		tab.add_theme_stylebox_override("pressed", S.tab_box("active"))
		tab.set_meta("tab_state", state)
		var lock := tab.get_node_or_null("RoomTabLock_%s" % room_id) as Control
		if lock != null:
			lock.visible = locked
		var tip := tr("UI_SHIP_ROOM_%s" % str(room_id).to_upper())
		if locked:
			tip += " · " + tr("UI_BUILD_LOCKED")
		Tooltip.bind_hover(tab, tip)


func _on_meta_changed(_value: int) -> void:
	refresh()

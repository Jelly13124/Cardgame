## Ship navigation rail. Locked rooms remain available for inspection and repair.
extends Control

const S = preload("uid://fkx0uegvv1ot")  # res://ui/common/theme/ship_theme.gd
const HUD = preload("uid://bce7d8t1gx9nr")  # res://ui/common/theme/bureau_hud.gd

const ROOM_ORDER := ["medical", "shop", "bridge", "workshop", "storage"]
const ROOM_BUILDING := {"medical": "clinic", "shop": "market", "workshop": "forge"}
const LOCK_ICON := preload("res://run_system/assets/images/ui_kit_lightline/icon_lock.png")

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
	anchor_right = 1.0
	offset_bottom = S.BAR_HEIGHT
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	MetaProgress.caps_changed.connect(_on_meta_changed)
	MetaProgress.scrap_changed.connect(_on_meta_changed)
	MetaProgress.buildings_changed.connect(refresh)
	refresh()


func _build() -> void:
	var band := HUD.rail(S.BAR_HEIGHT)
	band.name = "ShipTopBarBand"
	add_child(band)

	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 22
	row.offset_right = -14
	row.offset_top = 4
	row.offset_bottom = -10
	row.add_theme_constant_override("separation", 13)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)

	var currencies := HBoxContainer.new()
	currencies.name = "ShipCurrencies"
	currencies.add_theme_constant_override("separation", 16)
	currencies.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	currencies.size_flags_stretch_ratio = 0.33
	currencies.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(currencies)
	_pill_labels["caps"] = _make_currency(currencies, "caps", "CapsPill")
	_pill_labels["scrap"] = _make_currency(currencies, "scrap", "ScrapPill")

	var tabs := HBoxContainer.new()
	tabs.name = "RoomTabs"
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.add_theme_constant_override("separation", 12)
	tabs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(tabs)
	for room_id in ROOM_ORDER:
		tabs.add_child(HUD.divider(50))
		var tab := _make_tab(room_id)
		tabs.add_child(tab)
		_tabs[room_id] = tab

	var gear := HUD.settings_button(tr("PAUSE_SETTINGS"))
	gear.name = "ShipSettingsButton"
	gear.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		settings_pressed.emit()
	)
	row.add_child(gear)


func _make_currency(parent: Control, currency: String, node_name: String) -> Label:
	var pair := HBoxContainer.new()
	pair.name = node_name
	pair.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pair.alignment = BoxContainer.ALIGNMENT_CENTER
	pair.add_theme_constant_override("separation", 8)
	pair.mouse_filter = Control.MOUSE_FILTER_PASS
	var title := tr("UI_SHIP_SCRIP_TOOLTIP") if currency == "caps" else tr("UI_SHIP_CURRENCY_SCRAP")
	pair.accessibility_name = title
	Tooltip.bind_hover(pair, title)
	parent.add_child(pair)
	pair.add_child(HUD.icon(HUD.symbol(currency), Vector2(74, 74)))
	var amount := HUD.label(48)
	amount.name = "Amount"
	pair.add_child(amount)
	return amount


func _make_tab(room_id: String) -> Button:
	var tab := Button.new()
	tab.name = "RoomTab_%s" % room_id
	tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tab.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tab.mouse_entered.connect(func() -> void: AudioManager.play_sfx("ui_hover"))
	tab.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		room_selected.emit(room_id)
	)

	var contents := HBoxContainer.new()
	contents.name = "Contents"
	contents.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	contents.alignment = BoxContainer.ALIGNMENT_CENTER
	contents.add_theme_constant_override("separation", 8)
	contents.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tab.add_child(contents)
	var icon := HUD.icon(HUD.symbol(room_id), Vector2(52, 52))
	icon.name = "TabIcon"
	contents.add_child(icon)
	var title := HUD.label(38)
	title.name = "TabLabel"
	title.text = tr("UI_SHIP_ROOM_%s" % room_id.to_upper())
	contents.add_child(title)
	# Font and translation metrics settle after the tab enters the tree. Give
	# longer room names their measured width before distributing the spare room.
	contents.minimum_size_changed.connect(func() -> void:
		tab.custom_minimum_size = Vector2(contents.get_combined_minimum_size().x + 18, 72)
	)
	tab.custom_minimum_size = Vector2(contents.get_combined_minimum_size().x + 18, 72)
	tab.accessibility_name = title.text

	var lock := HUD.icon(LOCK_ICON, Vector2(16, 21))
	lock.name = "RoomTabLock_%s" % room_id
	lock.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	lock.offset_left = -18
	lock.offset_right = -2
	lock.offset_top = 1
	lock.offset_bottom = 22
	tab.add_child(lock)
	return tab


func set_active_room(room_id: String) -> void:
	active_room = room_id
	refresh()


func refresh() -> void:
	for currency in _pill_labels:
		var label: Label = _pill_labels[currency]
		label.text = str(MetaProgress.caps if currency == "caps" else MetaProgress.scrap)
	for room_id: String in _tabs:
		var tab: Button = _tabs[room_id]
		var locked := is_room_locked(room_id)
		var active := room_id == active_room
		var normal: StyleBox = HUD.box(HUD.MINT, 13, HUD.INK, 2) if active else StyleBoxEmpty.new()
		var hover := HUD.box(HUD.MINT.lightened(0.12) if active else HUD.HOVER, 13)
		var pressed := HUD.box(HUD.MINT.darkened(0.12) if active else HUD.INK, 13)
		HUD.style_button(tab, normal, hover, pressed)
		var text_ink := HUD.INK if active else (HUD.MUTED if locked else HUD.CREAM)
		var title := tab.get_node("Contents/TabLabel") as Label
		var icon := tab.get_node("Contents/TabIcon") as TextureRect
		title.add_theme_color_override("font_color", text_ink)
		icon.self_modulate = HUD.MINT if room_id == "medical" and not active and not locked else text_ink
		tab.set_meta("tab_state", "active" if active else ("locked" if locked else "normal"))
		tab.get_node("RoomTabLock_%s" % room_id).visible = locked
		var tip := title.text
		if locked:
			tip += " · " + tr("UI_BUILD_LOCKED")
		Tooltip.bind_hover(tab, tip)


func _on_meta_changed(_value: int) -> void:
	refresh()

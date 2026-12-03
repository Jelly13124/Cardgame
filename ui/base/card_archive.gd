## The bridge card terminal. Its index exposes recorded cards; its reader uses
## the actual battle face and the same upgrade resolver as a rest site.
extends ColorRect

signal dismissed

const FC = preload("uid://cdx4fac7r0om2")  # res://ui/base/facility_console.gd
const SHIP = preload("uid://fkx0uegvv1ot")  # res://ui/common/theme/ship_theme.gd
const DB = preload("uid://8k42t37sefpw")  # res://core/content/model_db.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd
const UPGRADE = preload("uid://d2e2bfj6oa3yp")  # res://core/run/card_upgrade.gd
const FACTORY = preload("uid://diap3gdfbqvjv")  # res://ui/battle/card_framework_adapters/my_card_factory.tscn
const CARD_BACK := preload("res://battle_scene/assets/images/cards/ui/card_back.png")
const FACE_SIZE := Vector2(208, 286)
const READER_SCALE := 1.72
const TYPES := {"attack": 0, "skill": 1, "ability": 2, "curse": 3}
const RARITIES := {"common": 0, "uncommon": 1, "rare": 2, "curse": 3, "special": 4}

var _factory: Node
var _grid: GridContainer
var _scroll: ScrollContainer
var _empty: Label
var _mount: Control
var _version: Button
var _card: Control
var _selected := ""
var _ids: Array
var _entries := {}
var _recorded := 0
var _filter_all: Button


func _ready() -> void:
	name = "CardArchive"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	offset_top = SHIP.BAR_HEIGHT
	color = Color(FC.HUD.INK, 0.72)
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			dismissed.emit()
	)
	_factory = FACTORY.instantiate()
	add_child(_factory)
	_factory.card_size = FACE_SIZE
	_ids = DB.ids("card")
	_ids.sort_custom(_before)
	var recorded := _ids.filter(func(id): return MetaProgress.cards_seen.has(id))
	_recorded = recorded.size()

	var shell := PanelContainer.new()
	shell.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shell.offset_left = 96
	shell.offset_right = -96
	shell.offset_top = 42
	shell.offset_bottom = -46
	shell.mouse_filter = Control.MOUSE_FILTER_STOP
	shell.add_theme_stylebox_override("panel", FC.shell(false, Color.WHITE, 29))
	add_child(shell)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	shell.add_child(column)
	column.add_child(_header(_recorded))
	column.add_child(FC.rule())
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 24)
	column.add_child(body)
	_build_index(body)
	_build_reader(body)
	_apply_filter(false)
	if recorded.is_empty():
		_show_back()
	else:
		_select(str(recorded[0]))
	_filter_all.grab_focus()


func _before(a: String, b: String) -> bool:
	var a_seen := MetaProgress.cards_seen.has(a)
	var b_seen := MetaProgress.cards_seen.has(b)
	if a_seen != b_seen:
		return a_seen
	var left := DB.data("card", a)
	var right := DB.data("card", b)
	for order in [["type", TYPES], ["rarity", RARITIES]]:
		var a_rank: int = order[1].get(left.get(order[0]), 99)
		var b_rank: int = order[1].get(right.get(order[0]), 99)
		if a_rank != b_rank:
			return a_rank < b_rank
	return a < b


func _header(seen: int) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	row.add_child(FC.heading(tr("UI_SHIP_KEY_GALLERY_HINT"), 39))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	var progress := ProgressBar.new()
	progress.custom_minimum_size = Vector2(180, 16)
	progress.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	progress.max_value = maxi(1, _ids.size())
	progress.value = seen
	progress.show_percentage = false
	progress.add_theme_stylebox_override("background", FC.HUD.box(FC.HUD.SOCKET, 7))
	progress.add_theme_stylebox_override("fill", FC.HUD.box(Color("#238d78"), 7))
	row.add_child(progress)
	row.add_child(FC.label(tr("UI_ARCHIVE_COUNT").format({"seen": seen, "total": _ids.size()}), 25))
	var back := FC.key(tr("UI_PLANET_BACK"), FC.WHITE, 23)
	back.name = "ArchiveBack"
	back.custom_minimum_size = Vector2(202, 54)
	back.pressed.connect(func(): dismissed.emit())
	row.add_child(back)
	return row


func _build_index(body: HBoxContainer) -> void:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 13)
	body.add_child(column)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 10)
	column.add_child(tabs)
	var group := ButtonGroup.new()
	_filter_all = _tab(tabs, group, "ArchiveAll", tr("UI_ARCHIVE_ALL"), false)
	_tab(tabs, group, "ArchiveRecorded", tr("UI_ARCHIVE_RECORDED"), true)
	_filter_all.button_pressed = true
	_scroll = ScrollContainer.new()
	_scroll.name = "ArchiveScroll"
	_scroll.follow_focus = true
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_scroll)
	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(inner)
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 9)
	inner.add_child(_grid)
	for id in _ids:
		var seen := MetaProgress.cards_seen.has(id)
		var entry := _entry(str(id), seen)
		_grid.add_child(entry)
		_entries[id] = entry
	_empty = FC.label(tr("UI_ARCHIVE_UNLOCK"), 24, FC.SOFT)
	_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inner.add_child(_empty)


func _tab(row: HBoxContainer, group: ButtonGroup, tag: String, caption: String, only_seen: bool) -> Button:
	var button := FC.key(caption, FC.WHITE, 24)
	button.name = tag
	button.custom_minimum_size = Vector2(186, 52)
	button.toggle_mode = true
	button.button_group = group
	button.add_theme_stylebox_override("pressed", FC.plate(FC.MINT))
	button.pressed.connect(_apply_filter.bind(only_seen))
	row.add_child(button)
	return button


func _entry(id: String, seen: bool) -> Button:
	var data := DB.data("card", id)
	var button := Button.new()
	button.custom_minimum_size.y = 99
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.clip_contents = true
	var art := CARD_BACK as Texture2D
	var title := tr("UI_ARCHIVE_UNKNOWN")
	if seen:
		button.name = "Record_" + MODEL_ID.key_entry(id)
		title = Settings.t("CARD_%s_TITLE" % MODEL_ID.key_entry(id), str(data.get("title", id)))
		var path := str(_factory.card_asset_dir).path_join(str(data.get("front_image", "")))
		art = load(path) if ResourceLoader.exists(path) else null
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_select.bind(id))
	else:
		button.disabled = true
		button.focus_mode = Control.FOCUS_NONE
	button.accessibility_name = title
	var normal := FC.plate(FC.WHITE, 11, 1)
	var hover := FC.plate(FC.PAPER, 11, 2)
	var picked := FC.plate(FC.MINT, 11, 2)
	FC.HUD.style_button(button, normal, hover, picked)
	button.add_theme_stylebox_override("disabled", FC.plate(FC.INSET, 11, 0))
	var box := HBoxContainer.new()
	box.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	box.add_theme_constant_override("separation", 15)
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 9
	box.offset_right = -12
	box.offset_top = 8
	box.offset_bottom = -8
	button.add_child(box)
	var icon := FC.HUD.icon(art, Vector2(118, 78))
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if seen else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if not seen:
		icon.modulate = Color(0.80, 0.82, 0.85)
	box.add_child(icon)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 0)
	box.add_child(words)
	var caption := FC.label(title, 23, FC.INK if seen else FC.SOFT)
	caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	words.add_child(caption)
	if seen:
		words.add_child(FC.label(tr("UI_BATTLE_CARD_TYPE_%s" % str(data.get("type", "")).to_upper()), 17, FC.SOFT))
	return button


func _apply_filter(only_seen: bool) -> void:
	for id in _entries:
		_entries[id].visible = not only_seen or MetaProgress.cards_seen.has(id)
	_empty.visible = _ids.is_empty() or (only_seen and _recorded == 0)
	_scroll.scroll_vertical = 0


func _build_reader(body: HBoxContainer) -> void:
	var reader := PanelContainer.new()
	reader.custom_minimum_size.x = 584
	reader.add_theme_stylebox_override("panel", FC.plate(FC.HUD.NAVY, 19, 3, 24))
	body.add_child(reader)
	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 20)
	reader.add_child(stack)
	var center := CenterContainer.new()
	stack.add_child(center)
	_mount = Control.new()
	_mount.name = "ArchiveCardMount"
	_mount.custom_minimum_size = FACE_SIZE * READER_SCALE
	_mount.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	center.add_child(_mount)
	_version = FC.key(tr("UI_ARCHIVE_PREVIEW_UPGRADE"), FC.MINT, 22)
	_version.name = "ArchiveVersion"
	_version.toggle_mode = true
	_version.custom_minimum_size = Vector2(274, 56)
	_version.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_version.toggled.connect(_set_version)
	stack.add_child(_version)
	var hint := FC.label(tr("UI_ARCHIVE_UNLOCK"), 21, FC.HUD.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.visible = _recorded == 0
	stack.add_child(hint)


func _show_back() -> void:
	var back := FC.HUD.icon(CARD_BACK, _mount.custom_minimum_size)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_mount.add_child(back)
	_version.hide()


func _select(id: String) -> void:
	if not MetaProgress.cards_seen.has(id) or id == _selected:
		return
	if _entries.has(_selected):
		_entries[_selected].add_theme_stylebox_override("normal", FC.plate(FC.WHITE, 11, 1))
	_selected = id
	_entries[id].add_theme_stylebox_override("normal", FC.plate(FC.MINT, 11, 2))
	for child in _mount.get_children():
		_mount.remove_child(child)
		child.queue_free()
	_card = _factory.create_card(id, null)
	if _card == null:
		_show_back()
		return
	if _card.get_parent():
		_card.get_parent().remove_child(_card)
	_card.show_front = true
	_card.can_be_interacted_with = false
	_card.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	_mount.add_child(_card)
	_card.pivot_offset = Vector2.ZERO
	_card.position = Vector2.ZERO
	_card.scale = Vector2.ONE * READER_SCALE
	_version.visible = UPGRADE.is_upgradeable(DB.data("card", id))
	_version.set_pressed_no_signal(false)
	_set_version(false)


func _set_version(upgraded: bool) -> void:
	var base := DB.data("card", _selected)
	_card.set_card_data(UPGRADE.resolve(base) if upgraded else base.duplicate(true))
	if upgraded:
		_card.show_upgrade_preview(base)
	_version.text = tr("UI_ARCHIVE_PREVIEW_BASE") if upgraded else tr("UI_ARCHIVE_PREVIEW_UPGRADE")

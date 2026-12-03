## Permanent storage beside the employee sheet and carried backpack. Each column
## owns its own real drop targets. Storage mutations use MetaProgress atomic transfers.
extends "res://ui/windows/draggable_window.gd"

const TERMINAL = preload("uid://df3b8ac6rsn2e")  # res://ui/windows/inventory_terminal.gd
const CHARACTER_WINDOW = preload("uid://ba0f3y5ua1p6o")  # res://ui/windows/character_window.gd
const EQUIPMENT_ICON = preload("uid://c6mjhfe52nqj5")  # res://ui/common/equipment_icon.gd
const BACKPACK_CELL = preload("uid://dmuvktofnybnk")  # res://ui/common/backpack_cell.gd
const AFFIX_POOL = preload("uid://dvbrdiqme425c")  # res://core/meta/affixes.gd
const EQUIP_TOOLTIP = preload("uid://c6r8gr4gvx8ts")  # res://ui/common/equip_tooltip.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd
const SHIP_UPGRADE_ROW = preload("uid://bikny7rn7j0ik")  # res://ui/common/ship_upgrade_row.gd
## The storage room's upgrades: base-upgrade id → lightline icon.
const STORAGE_UPGRADES := [["base:blacksmith", "icon_lock"], ["base:backpack", "icon_backpack"]]

const WIN_SIZE := Vector2(1660, 898)
const GRID_COLUMNS := 5
const STASH_PAGE_CELLS := 25
const GRID_CELL_SIZE := Vector2(102, 102)


const SLOT_LETTERS := {"head": "H", "chest": "C", "weapon": "W", "hands": "Hd", "accessory": "Ac"}
const SORT_DEFAULT := 0
const SORT_RARITY := 1
const SORT_SLOT := 2
const SORT_NAME := 3
const ORGANIZE_SORT_MODE := SORT_RARITY
const RARITY_RANK := {"rare": 0, "uncommon": 1, "common": 2}
const SLOT_RANK := {"weapon": 0, "head": 1, "chest": 2, "hands": 3, "accessory": 4}



## Body VBox, rebuilt wholesale on every refresh.
var _body: VBoxContainer
var _sort_mode := SORT_DEFAULT
var _stash_page := 0


static func open_window(host: Node, in_ship_room := false) -> Control:
	var wl = load("uid://brmgvym4d5nfq").ensure(host)  # res://ui/windows/window_layer.gd
	var existing = wl.get_node_or_null("StashWindow")
	if existing and not existing.is_queued_for_deletion():
		existing.close()
		return null
	var win = load("uid://cgyuqu543lioh").new()  # res://ui/windows/stash_window.gd
	win.name = "StashWindow"
	win.ship_room = in_ship_room
	wl.open(win)
	var usable_top := S.BAR_HEIGHT if in_ship_room else 0.0
	var viewport_size: Vector2 = win.get_viewport_rect().size
	win.position = Vector2((viewport_size.x - win.size.x) * 0.5,
		usable_top + (viewport_size.y - usable_top - win.size.y) * 0.5)
	return win


func _ready() -> void:
	init_window(tr("UI_STASH_WINDOW_TITLE"), WIN_SIZE, false)
	add_theme_stylebox_override("panel", TERMINAL.box(TERMINAL.NAVY, TERMINAL.CREAM, 32, 4, 20))
	content_root.add_theme_constant_override("separation", 16)
	var board := HBoxContainer.new()
	board.name = "WarehouseDeck"
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.add_theme_constant_override("separation", 14)
	content_root.add_child(board)
	var employee := CHARACTER_WINDOW.new()
	employee.name = "CharacterWindow"
	employee.mode = CHARACTER_WINDOW.MODE_BASE
	employee.warehouse_sheet = true
	employee.ship_room = ship_room
	board.add_child(employee)
	_body = TERMINAL.section(board, "PermanentStorageSection")
	_body.get_parent().custom_minimum_size.x = 594
	if ship_room:
		content_root.add_child(_build_upgrade_strip())
	MetaProgress.buildings_changed.connect(refresh)
	MetaProgress.upgrades_changed.connect(refresh)
	MetaProgress.scrap_changed.connect(_on_scrap_changed)
	refresh()


func _on_scrap_changed(_v: int) -> void:
	refresh()


## Public rebuild entry — the CharacterWindow calls this after a cross-window
## drop so both sides stay in sync (and vice versa).
func refresh() -> void:
	if not is_instance_valid(_body):
		return
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()

	var available := _available_stash_indices()
	var cap := MetaProgress.effective_stash_cap()
	var display_cells := maxi(cap, available.size())
	var page_count := maxi(1, int(ceil(float(display_cells) / float(STASH_PAGE_CELLS))))
	_stash_page = clampi(_stash_page, 0, page_count - 1)
	var page_start := _stash_page * STASH_PAGE_CELLS

	_body.add_child(_build_title_row())
	_body.add_child(_build_sort_row())

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body.add_child(center)
	var grid := GridContainer.new()
	grid.name = "StashGrid"
	grid.columns = GRID_COLUMNS
	grid.add_theme_constant_override("h_separation", 9)
	grid.add_theme_constant_override("v_separation", 9)
	center.add_child(grid)
	for offset in range(STASH_PAGE_CELLS):
		var index := page_start + offset
		if index < available.size():
			grid.add_child(_make_stash_cell(available[index]))
		else:
			grid.add_child(_make_empty_cell())
	if page_count > 1:
		var pages := HBoxContainer.new()
		pages.alignment = BoxContainer.ALIGNMENT_CENTER
		pages.add_child(_make_page_button(-1, _stash_page <= 0))
		pages.add_child(TERMINAL.label("%d / %d" % [_stash_page + 1, page_count], 19))
		pages.add_child(_make_page_button(1, _stash_page >= page_count - 1))
		_body.add_child(pages)


func _build_upgrade_strip() -> Control:
	var strip := HBoxContainer.new()
	strip.name = "StorageUpgradeStrip"
	strip.custom_minimum_size.y = 98
	strip.add_theme_constant_override("separation", 12)
	for entry in STORAGE_UPGRADES:
		strip.add_child(StorageUpgrade.new(str(entry[0]), str(entry[1])))
	return strip


class StorageUpgrade extends SHIP_UPGRADE_ROW:
	func _icon() -> Control:
		var well := PanelContainer.new()
		well.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		well.add_theme_stylebox_override("panel", TERMINAL.box(TERMINAL.CREAM, TERMINAL.INK, 10, 2, 4))
		well.add_child(super())
		return well


	func _rebuild() -> void:
		super()
		add_theme_stylebox_override("panel", TERMINAL.box(TERMINAL.SECTION, TERMINAL.EDGE, 18, 2, 4))
		var title := find_child("UpgradeName", true, false) as Label
		var effect := find_child("UpgradeEffect", true, false) as Label
		if title:
			title.add_theme_font_override("font", TERMINAL.HUD.font())
			title.add_theme_color_override("font_color", TERMINAL.CREAM)
			title.add_theme_font_size_override("font_size", 25)
		if effect:
			effect.add_theme_font_override("font", TERMINAL.HUD.font())
			effect.add_theme_color_override("font_color", TERMINAL.MUTED)
			effect.add_theme_font_size_override("font_size", 18)
		var icon := find_child("UpgradeIcon", true, false) as TextureRect
		if icon:
			icon.custom_minimum_size = Vector2(48, 48)
		var dots := find_child("UpgradeDots", true, false) as Control
		if dots:
			dots.hide()
		var buy := buy_button()
		if buy:
			buy.custom_minimum_size = Vector2(158, 56)
			for state in ["normal", "hover", "pressed", "disabled"]:
				var fill := Color("#11866f")
				if state == "hover":
					fill = Color("#1ea78c")
				elif state == "pressed":
					fill = Color("#0e6c62")
				elif state == "disabled":
					fill = Color("#49596b")
				buy.add_theme_stylebox_override(state, TERMINAL.box(fill, TERMINAL.INK, 15, 3, 5))
			for coin in buy.find_children("*", "TextureRect", true, false):
				coin.texture = TERMINAL.HUD.symbol("caps")
				coin.custom_minimum_size = Vector2(38, 38)
			for label in buy.find_children("*", "Label", true, false):
				label.add_theme_font_override("font", TERMINAL.HUD.font())
				label.add_theme_color_override("font_color", TERMINAL.CREAM)
				label.add_theme_font_size_override("font_size", 25)


func _build_title_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "StashTitleRow"
	if not ship_room:
		bind_drag_area(row)
	row.add_child(TERMINAL.tab(tr("UI_STASH_WINDOW_TITLE"), false, TERMINAL.HUD.symbol("storage")))
	var capacity := TERMINAL.label("%d / %d" % [_stored_count(), MetaProgress.effective_stash_cap()], 30)
	capacity.name = "StashCapacityLabel"
	capacity.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	capacity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(capacity)
	if not ship_room:
		var close_button := Button.new()
		close_button.text = "×"
		TERMINAL.button(close_button)
		close_button.pressed.connect(close)
		row.add_child(close_button)
	return row


func _build_sort_row() -> Control:
	var row := HBoxContainer.new()
	row.name = "StashSortRow"
	row.add_theme_constant_override("separation", 10)
	row.add_child(TERMINAL.label(tr("UI_STASH_SORT_LABEL"), 22))
	var sort := OptionButton.new()
	sort.name = "StashSortOption"
	sort.custom_minimum_size = Vector2(164, 45)
	sort.add_theme_font_size_override("font_size", 20)
	sort.add_item(tr("UI_STASH_SORT_DEFAULT"), SORT_DEFAULT)
	sort.add_item(tr("UI_STASH_SORT_RARITY"), SORT_RARITY)
	sort.add_item(tr("UI_STASH_SORT_SLOT"), SORT_SLOT)
	sort.add_item(tr("UI_STASH_SORT_NAME"), SORT_NAME)
	sort.select(_sort_mode)
	TERMINAL.button(sort)
	sort.add_theme_color_override("icon_normal_color", TERMINAL.INK)
	sort.get_popup().add_theme_stylebox_override("panel", TERMINAL.box(TERMINAL.SECTION, TERMINAL.EDGE, 10, 2, 8))
	sort.get_popup().add_theme_color_override("font_color", TERMINAL.CREAM)
	sort.item_selected.connect(_on_sort_selected)
	row.add_child(sort)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	var organize := Button.new()
	organize.name = "StashAutoOrganizeButton"
	organize.text = tr("UI_STASH_AUTO_ORGANIZE")
	organize.custom_minimum_size = Vector2(145, 45)
	organize.add_theme_font_size_override("font_size", 21)
	TERMINAL.button(organize, true)
	organize.pressed.connect(_auto_organize_stash)
	row.add_child(organize)
	return row


func _make_page_button(delta: int, disabled: bool) -> Button:
	var button := Button.new()
	button.name = "StashPrevPageButton" if delta < 0 else "StashNextPageButton"
	button.text = "‹" if delta < 0 else "›"
	button.disabled = disabled
	TERMINAL.button(button)
	button.pressed.connect(_change_page.bind(delta))
	return button


## Number of gear entries actually stored (header counter). Base-carried gear is
## owned separately and therefore does not consume stash capacity.
func _stored_count() -> int:
	var n := 0
	for entry in MetaProgress.stash:
		if not RunManager.equip_instance(entry).is_empty():
			n += 1
	return n





func _on_sort_selected(index: int) -> void:
	_sort_mode = index
	_stash_page = 0
	AudioManager.play_sfx("ui_click")
	refresh()


func _auto_organize_stash() -> void:
	MetaProgress.stash.sort_custom(func(a, b): return _entry_sort_less(a, b, ORGANIZE_SORT_MODE))
	_sort_mode = SORT_DEFAULT
	_stash_page = 0
	MetaProgress.save_progress()
	AudioManager.play_sfx("ui_click")
	refresh()
	_refresh_sibling_character()


func _change_page(delta: int) -> void:
	_stash_page = maxi(0, _stash_page + delta)
	AudioManager.play_sfx("ui_click")
	refresh()


## Window-body drop target: store a backpack (carry) entry or unassign a queued
## slot item. Cells forward to the same handler, so the whole window is one big
## storage target.
func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if typeof(data) != TYPE_DICTIONARY or not is_instance_valid(_body):
		return false
	var section := _body.get_parent() as Control
	if not section.get_global_rect().has_point(get_global_transform() * at_position):
		return false
	var src := str(data.get("src", ""))
	return src == "carry" or src == "slot"


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if typeof(data) == TYPE_DICTIONARY:
		_handle_drop(data)


func _handle_drop(data: Dictionary) -> void:
	match str(data.get("src", "")):
		"carry":
			_store_from_carry(data.get("entry"))
		"slot":
			_unassign_slot(str(data.get("slot", "")))


## Backpack → stash: atomically transfer the exact base-owned entry. A full stash
## or stale payload leaves the backpack untouched.
func _store_from_carry(entry: Variant) -> void:
	if entry == null:
		return
	if not MetaProgress.move_base_backpack_to_stash(entry):
		return
	AudioManager.play_sfx("ui_back")
	refresh()
	_refresh_sibling_character()


## Base slot → stash: atomically move the owned item into storage. A full stash
## leaves the slot filled.
func _unassign_slot(slot: String) -> void:
	if not MetaProgress.move_base_slot_to_stash(slot):
		return
	AudioManager.play_sfx("ui_back")
	refresh()
	_refresh_sibling_character()


## Rebuild the sibling base-mode CharacterWindow (if open) after a cross-window move.
func _refresh_sibling_character() -> void:
	var character := find_child("CharacterWindow", true, false)
	if character:
		character.refresh()


## Indices into the actual storage array. Carry and slot collections have
## separate ownership, so no value-matching/hiding layer is needed.
func _available_stash_indices() -> Array[int]:
	var out: Array[int] = []
	for i in range(MetaProgress.stash.size()):
		var entry: Variant = MetaProgress.stash[i]
		if RunManager.equip_instance(entry).is_empty():
			continue
		out.append(i)
	_apply_view_sort(out)
	return out


func _apply_view_sort(indices: Array[int]) -> void:
	if _sort_mode == SORT_DEFAULT or indices.size() <= 1:
		return
	indices.sort_custom(
		func(a, b):
			return _entry_sort_less(
				MetaProgress.stash[int(a)], MetaProgress.stash[int(b)], _sort_mode
			)
	)


func _entry_sort_less(a: Variant, b: Variant, mode: int) -> bool:
	var ka := _entry_sort_key(a, mode)
	var kb := _entry_sort_key(b, mode)
	for i in range(mini(ka.size(), kb.size())):
		if ka[i] == kb[i]:
			continue
		if typeof(ka[i]) == TYPE_INT and typeof(kb[i]) == TYPE_INT:
			return int(ka[i]) < int(kb[i])
		return str(ka[i]) < str(kb[i])
	return ka.size() < kb.size()


func _entry_sort_key(entry: Variant, mode: int) -> Array:
	var inst: Dictionary = RunManager.equip_instance(entry)
	var base_id: String = RunManager.equip_base(inst)
	var data: Dictionary = RunManager.get_equipment_data(base_id)
	var slot := str(data.get("slot", ""))
	var rarity := str(inst.get("rarity", data.get("rarity", "common")))
	var name := Settings.t("EQUIP_%s_NAME" % MODEL_ID.key_entry(base_id), str(data.get("name", base_id))).to_lower()
	match mode:
		SORT_RARITY:
			return [
				int(RARITY_RANK.get(rarity, 99)),
				int(SLOT_RANK.get(slot, 99)),
				name,
				base_id,
			]
		SORT_SLOT:
			return [
				int(SLOT_RANK.get(slot, 99)),
				int(RARITY_RANK.get(rarity, 99)),
				name,
				base_id,
			]
		SORT_NAME:
			return [name, int(RARITY_RANK.get(rarity, 99)), int(SLOT_RANK.get(slot, 99)), base_id]
		_:
			return [base_id, name]


## One stash cell: lightline slot frame + gear icon + rarity corner ribbon +
## tooltip. Drag OUT to the CharacterWindow backpack (carry it) or the
## ForgeWindow bench; also a drop target for storing.
func _make_stash_cell(stash_index: int) -> Control:
	var entry: Variant = MetaProgress.stash[stash_index]
	var inst: Dictionary = RunManager.equip_instance(entry)
	var base_id: String = RunManager.equip_base(inst)
	var data: Dictionary = RunManager.get_equipment_data(base_id)
	var slot := str(data.get("slot", "head"))
	var item_name := Settings.t("EQUIP_%s_NAME" % MODEL_ID.key_entry(base_id), str(data.get("name", base_id)))

	var cell = BACKPACK_CELL.new()
	TERMINAL.watch_cell(cell)
	cell.custom_minimum_size = GRID_CELL_SIZE
	cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var frame := Panel.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", TERMINAL.tile())
	cell.add_child(frame)
	var icon = EQUIPMENT_ICON.new()
	icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = 4
	icon.offset_top = 4
	icon.offset_right = -4
	icon.offset_bottom = -4
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.set_equipment(
		slot, item_name, str(data.get("sprite", "")), str(data.get("rarity", "common"))
	)
	# The lightline slot frame carries the border; the icon panel goes bare and
	# rarity moves to the corner ribbon (concept look).
	icon.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	cell.add_child(icon)
	var ribbon := _make_rarity_ribbon(str(inst.get("rarity", data.get("rarity", "common"))))
	if ribbon != null:
		cell.add_child(ribbon)

	cell.hover_tip = _equipment_tooltip(data, slot, inst)
	# The payload carries the actual stash entry (forge + character window both
	# resolve it back by value).
	cell.drag_payload = {"src": "stash", "slot": slot, "entry": entry}
	cell.preview_text = str(SLOT_LETTERS.get(slot, "?"))
	cell.preview_color = Color(1.0, 0.86, 0.4)
	cell.preview_tex = EQUIPMENT_ICON.resolve_equipment_texture(
		str(data.get("sprite", "")), slot, str(data.get("rarity", "common"))
	)
	_wire_store_drop(cell)
	return cell


## Top-left rarity triangle ribbon — the light lightline template tinted with
## the shared EQUIPMENT_ICON rarity color. Null while the PNG is undelivered.
func _make_rarity_ribbon(rarity: String) -> Control:
	var tex := T.lightline_tex("ribbon_rarity_corner")
	if tex == null:
		return null
	var ribbon := TextureRect.new()
	ribbon.texture = tex
	ribbon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ribbon.stretch_mode = TextureRect.STRETCH_SCALE
	ribbon.set_anchors_preset(Control.PRESET_TOP_LEFT)
	ribbon.offset_left = 7
	ribbon.offset_top = 7
	ribbon.offset_right = 7 + 24
	ribbon.offset_bottom = 7 + 24
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.modulate = EQUIPMENT_ICON.RARITY_COLORS.get(rarity, Color.WHITE)
	return ribbon


## A recessed empty storage frame — still a live drop target.
func _make_empty_cell() -> Control:
	var cell = BACKPACK_CELL.new()
	TERMINAL.watch_cell(cell)
	cell.custom_minimum_size = GRID_CELL_SIZE
	var blank := Panel.new()
	blank.set_anchors_preset(Control.PRESET_FULL_RECT)
	blank.mouse_filter = Control.MOUSE_FILTER_IGNORE
	blank.add_theme_stylebox_override("panel", TERMINAL.tile())
	cell.add_child(blank)
	_wire_store_drop(cell)
	return cell


func _wire_store_drop(cell) -> void:
	cell.can_accept = func(data):
		var src := str(data.get("src", ""))
		return src == "carry" or src == "slot"
	cell.perform_drop = func(data): _handle_drop(data)


## Rich equipment tooltip — delegates to the shared EQUIP_TOOLTIP helper
## (owner 2026-07-08: rarity·slot header, no generated name; set pieces keep
## theirs). Replaces the old per-window duplicated builders.
func _equipment_tooltip(data: Dictionary, slot: String, instance: Dictionary) -> String:
	return EQUIP_TOOLTIP.text(data, slot, instance)


func _slot_label(slot: String) -> String:
	match slot:
		"head":
			return tr("UI_EQUIP_SLOT_HEAD")
		"chest":
			return tr("UI_EQUIP_SLOT_CHEST")
		"weapon":
			return tr("UI_EQUIP_SLOT_WEAPON")
		"hands":
			return tr("UI_EQUIP_SLOT_HANDS")
		"accessory":
			return tr("UI_EQUIP_SLOT_ACCESSORY")
		_:
			return slot.to_upper()

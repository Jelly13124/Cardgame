## Employee equipment and carried backpack. Base storage embeds this sheet beside the
## permanent stash. The workshop stacks it beside its bench. Map and merchant modes
## allow run inventory edits, while the battle inspection uses the same cells read-only.
extends "res://ui/windows/draggable_window.gd"

const TERMINAL = preload("uid://df3b8ac6rsn2e")  # res://ui/windows/inventory_terminal.gd
const RUN_BAR = preload("uid://dd4fkkrkiwgrj")  # res://ui/common/run_top_bar.gd
const BASE_INVENTORY = preload("uid://p4f5t8025pe2")  # res://core/meta/base_inventory.gd
const EQUIPMENT_ICON = preload("uid://c6mjhfe52nqj5")  # res://ui/common/equipment_icon.gd
const BACKPACK_CELL = preload("uid://dmuvktofnybnk")  # res://ui/common/backpack_cell.gd
const AFFIX_POOL = preload("uid://dvbrdiqme425c")  # res://core/meta/affixes.gd
const ACTS = preload("uid://c7qo73muxvmd4")  # res://core/run/acts.gd
const EQUIP_TOOLTIP = preload("uid://c6r8gr4gvx8ts")  # res://ui/common/equip_tooltip.gd
const HERO_SPRITE_DIR := "res://battle_scene/assets/images/heroes/"
const MODEL_DB = preload("uid://8k42t37sefpw")  # res://core/content/model_db.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd

const MODE_BASE := "base"
const MODE_MAP := "map"
const MODE_BATTLE := "battle"

const SHEET_SIZE := Vector2(1190, 806)
const COMPANION_SIZE := Vector2(600, 910)
const WAREHOUSE_SHEET_WIDTH := 946.0
const BACKPACK_GRID_COLUMNS := 4
const SLOT_CELL_SIZE := Vector2(84, 84)
const GRID_CELL_SIZE := Vector2(92, 92)
const COMPACT_GRID_SIZE := Vector2(66, 66)
const DOLL_SIZE := Vector2(218, 360)
const COMPACT_DOLL_SIZE := Vector2(185, 230)


const SLOT_LETTERS := {"head": "H", "chest": "C", "weapon": "W", "hands": "Hd", "accessory": "Ac"}
## Empty-slot silhouettes (2026-11-29, tools/svg_icons/gen.py): white shapes
## tinted over the light slot box. They replace the dark riveted ghost boards.
const SLOT_GLYPH_DIR := "res://run_system/assets/images/ui_v2/icons/"
const SLOT_GLYPH_TINT := Color("#ffeccc")
const ATTR_ORDER: Array[String] = ["strength", "constitution", "intelligence", "luck", "charm"]
const ATTR_LABEL_KEYS := {
	"strength": "UI_EQUIP_ATTR_SHORT_STRENGTH",
	"constitution": "UI_EQUIP_ATTR_SHORT_CONSTITUTION",
	"intelligence": "UI_EQUIP_ATTR_SHORT_INTELLIGENCE",
	"luck": "UI_EQUIP_ATTR_SHORT_LUCK",
	"charm": "UI_EQUIP_ATTR_SHORT_CHARM",
}
## D4 split: slots flank the doll (left column / right column).
const LEFT_SLOTS: Array[String] = ["head", "chest", "hands"]
const RIGHT_SLOTS: Array[String] = ["weapon", "accessory"]

var mode: String = MODE_MAP
var warehouse_sheet := false
var _compact := false
static var _portraits: Dictionary[String, Texture2D] = {}

var _read_only := false
var _slot_icons: Dictionary = {}  # slot → EquipmentIcon
var _slot_cells: Dictionary = {}  # slot → BackpackCell (drag/drop wrapper)
var _slot_labels: Dictionary = {}  # slot → Label (slot/item name)
var _slot_parts: Dictionary = {}  # slot → {placeholder, icon, dot} (v2 layers)
var _grid: GridContainer
var _tool_row: HBoxContainer  # equipped tool slots (tools are held in the backpack)
var _portrait_rect: TextureRect
var _attr_value_labels: Dictionary = {}  # attr → value Label (run-mode strip)
var _vitals_label: Label
var _inv_title: Label
var _status_label: Label

# --- base-mode state ---
## Body VBox of the base page, rebuilt wholesale on every _refresh_base.
var _base_box: VBoxContainer


## Toggle-open the character window on `host`'s WindowLayer: if one is already
## open, close it and return null (so the `i` key toggles); otherwise create,
## open (centered) and return it.
static func open_window(host: Node, p_mode: String) -> Control:
	var wl = load("uid://brmgvym4d5nfq").ensure(host)  # res://ui/windows/window_layer.gd
	var existing = wl.get_node_or_null("CharacterWindow")
	if existing and not existing.is_queued_for_deletion():
		existing.close()
		return null
	var win = load("uid://ba0f3y5ua1p6o").new()  # res://ui/windows/character_window.gd
	win.name = "CharacterWindow"
	win.mode = p_mode
	wl.open(win)
	return win


func _ready() -> void:
	_compact = ship_room and not warehouse_sheet
	if warehouse_sheet:
		# The storage console owns the outer frame, scrollbar and close action.
		content_root = VBoxContainer.new()
		content_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		content_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
		add_child(content_root)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		size_flags_vertical = Control.SIZE_EXPAND_FILL
		custom_minimum_size.x = WAREHOUSE_SHEET_WIDTH
		add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	else:
		var win_size := COMPANION_SIZE if _compact else SHEET_SIZE
		win_size.y = minf(win_size.y, get_viewport_rect().size.y - _top_limit() - 12)
		init_window(tr("UI_SHIP_KEY_CHARACTER"), win_size, false)
		add_theme_stylebox_override("panel", TERMINAL.box(TERMINAL.NAVY, TERMINAL.CREAM, 24, 3, 16))
		_mount_header()
	_read_only = mode == MODE_BATTLE
	match mode:
		MODE_BASE:
			_build_base()
			MetaProgress.upgrades_changed.connect(_refresh_base)
			# Stash / building mutations surface through these MetaProgress signals
			# (there is no dedicated stash_changed signal; the forge mutates the
			# stash and emits scrap_changed). Guarded against duplicate connects;
			# queue_free on close drops them automatically.
			if not MetaProgress.buildings_changed.is_connected(_refresh_base):
				MetaProgress.buildings_changed.connect(_refresh_base)
			if not MetaProgress.caps_changed.is_connected(_on_meta_currency_changed):
				MetaProgress.caps_changed.connect(_on_meta_currency_changed)
			if not MetaProgress.scrap_changed.is_connected(_on_meta_currency_changed):
				MetaProgress.scrap_changed.connect(_on_meta_currency_changed)
		_:
			_build_map_battle()
			# Guarded connects: _ready runs once per window, but keep it re-entry
			# safe. queue_free on close drops these automatically.
			if not RunManager.equipment_changed.is_connected(_refresh):
				RunManager.equipment_changed.connect(_refresh)
			if not RunManager.health_changed.is_connected(_on_health_changed):
				RunManager.health_changed.connect(_on_health_changed)
			if not RunManager.resources_changed.is_connected(_on_resources_changed):
				RunManager.resources_changed.connect(_on_resources_changed)
			if not RunManager.relics_updated.is_connected(_refresh):
				RunManager.relics_updated.connect(_refresh)
			if not RunManager.backpack_changed.is_connected(_refresh):
				RunManager.backpack_changed.connect(_refresh)
			if not RunManager.tools_changed.is_connected(_refresh):
				RunManager.tools_changed.connect(_refresh)
			_refresh()


## Public rebuild entry — the StashWindow calls this after a cross-window drop
## so both sides stay in sync (and vice versa).
func refresh() -> void:
	if mode == MODE_BASE:
		_refresh_base()
	else:
		_refresh()


## The carried-bag section accepts transfers between its individual cells, too.
func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if mode != MODE_BASE or typeof(data) != TYPE_DICTIONARY:
		return false
	var bag := find_child("BackpackSection", true, false) as Control
	if bag == null or not bag.get_global_rect().has_point(get_global_transform() * at_position):
		return false
	var src := str(data.get("src", ""))
	return src == "stash" or src == "slot"


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if typeof(data) == TYPE_DICTIONARY:
		_drop_into_backpack(data)


# --- base mode ---------------------------------------------------------------


func _top_limit() -> float:
	return super() if ship_room else (S.BAR_HEIGHT if mode == MODE_BASE else RUN_BAR.BAR_HEIGHT) + 8.0


func _on_title_input(event: InputEvent, area: Control) -> void:
	super(event, area)
	if event is InputEventMouseMotion and _drag_active:
		position.y = maxf(position.y, _top_limit())


func _build_base() -> void:
	_base_box = VBoxContainer.new()
	_base_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_root.add_child(_base_box)
	_refresh_base()


func _on_meta_currency_changed(_v: int) -> void:
	_refresh_base()


## Rebuild the whole base-mode body. Old children are removed immediately (not
## just queue_freed) so the fixed-size window never shows doubled content.
func _refresh_base() -> void:
	if not is_instance_valid(_base_box):
		return
	# Tolerantly discard malformed legacy/profile entries. Owned carry items no
	# longer need to resolve against MetaProgress.stash.
	_sanitize_pending()
	for child in _base_box.get_children():
		_base_box.remove_child(child)
		child.queue_free()
	_slot_parts.clear()  # the layered slot visuals died with the old children

	_build_sheet(_base_box)
	var cap := RunManager.effective_backpack_size()
	var safe := MetaProgress.effective_safe_cells()
	var used := RunManager.pending_loadout.size()
	_inv_title.text = "%d / %d" % [used, cap]
	for index in range(_display_cell_count(cap)):
		var cell: Control
		if index < used:
			cell = _make_carry_cell(RunManager.pending_loadout[index])
		elif index < cap:
			cell = _make_carry_empty_cell()
		else:
			cell = _make_locked_cell(_bag_cell_size())
		if index < mini(safe, cap):
			_add_safe_border(cell)
		_grid.add_child(cell)


func _bag_cell_size() -> Vector2:
	return COMPACT_GRID_SIZE if _compact else GRID_CELL_SIZE


func _display_cell_count(cap: int) -> int:
	return ceili(float(cap) / _grid.columns) * _grid.columns


func _build_sheet(parent: VBoxContainer) -> void:
	var sections: BoxContainer = VBoxContainer.new() if _compact else HBoxContainer.new()
	sections.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sections.add_theme_constant_override("separation", 9 if _compact else 14)
	parent.add_child(sections)
	var gear := TERMINAL.section(sections, "EquipmentSection", _compact)
	gear.add_child(TERMINAL.tab(tr("UI_EQUIP_TAB_EQUIPMENT"), _compact))
	gear.add_child(_build_doll_stage())
	gear.add_child(_build_tools())
	var base := mode == MODE_BASE
	var attrs := RunManager.player_attributes
	if base:
		attrs = RunManager.starting_attributes_for(_load_hero(_effective_hero_id()), RunManager.pending_equipped)
	gear.add_child(_build_attribute_strip(attrs, not base))

	var bag := TERMINAL.section(sections, "BackpackSection", _compact)
	var title := HBoxContainer.new()
	title.add_theme_constant_override("separation", 12)
	title.add_child(TERMINAL.tab(tr("UI_EQUIP_CARRIED_BAG"), _compact))
	_inv_title = TERMINAL.label("", 22 if _compact else 30)
	_inv_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inv_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	title.add_child(_inv_title)
	bag.add_child(title)
	var well := VBoxContainer.new()
	well.alignment = BoxContainer.ALIGNMENT_CENTER
	well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	well.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	well.add_theme_constant_override("separation", 4)
	bag.add_child(well)
	var safe := PanelContainer.new()
	safe.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var safe_style := TERMINAL.box(TERMINAL.GOLD, TERMINAL.INK, 12, 1, 1)
	safe_style.content_margin_left = 14
	safe_style.content_margin_right = 14
	safe.add_theme_stylebox_override("panel", safe_style)
	safe.add_child(TERMINAL.label(tr("UI_EQUIP_SAFE_CELLS"), 15 if _compact else 21, TERMINAL.INK))
	safe.visible = MetaProgress.effective_safe_cells() > 0
	well.add_child(safe)
	_grid = _make_backpack_grid()
	well.add_child(_grid)
	if not _compact:
		var hint := TERMINAL.label(tr("UI_EQUIP_TRANSFER_HINT") if base else tr("UI_EQUIP_BACKPACK_HINT"), 16, TERMINAL.MUTED)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hint.visible = not _read_only
		bag.add_child(hint)
	_status_label = TERMINAL.label("", 16, TERMINAL.GOLD)
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bag.add_child(_status_label)


func _build_doll_stage() -> Control:
	var row := HBoxContainer.new()
	row.name = "PortraitStage"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 4 if warehouse_sheet else 10)
	var base := mode == MODE_BASE
	var left := VBoxContainer.new()
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_theme_constant_override("separation", 5 if _compact else 12)
	row.add_child(left)
	for slot in LEFT_SLOTS:
		left.add_child(_make_base_slot_column(slot) if base else _make_run_slot_column(slot))
	var center := VBoxContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(center)
	var hero_id := _effective_hero_id()
	var hero := _load_hero(hero_id) if base else RunManager.current_hero_data
	var sprite_id := str(hero.get("sprite_id", MODEL_ID.key_entry(hero_id)))
	var doll := _make_doll_stack(_load_portrait(sprite_id), _parse_tint(str(hero.get("tint", "#ffffff"))),
		COMPACT_DOLL_SIZE if _compact else DOLL_SIZE)
	doll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_portrait_rect = doll.get_meta("doll_rect")
	var bio_key := "HERO_%s_DESC" % MODEL_ID.key_entry(hero_id)
	var bio := Settings.t(bio_key, str(hero.get("description", "")))
	if not bio.is_empty() and bio != bio_key:
		_portrait_rect.mouse_filter = Control.MOUSE_FILTER_PASS
		_portrait_rect.accessibility_description = bio
		Tooltip.bind_hover(_portrait_rect, bio)
	center.add_child(doll)
	if base:
		center.add_child(_build_hero_switcher(hero_id, hero))
	else:
		var name_label := TERMINAL.label(Settings.t("HERO_%s_NAME" % MODEL_ID.key_entry(hero_id), str(hero.get("name", ""))), 18)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		center.add_child(name_label)
	var right := VBoxContainer.new()
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_theme_constant_override("separation", 5 if _compact else 12)
	row.add_child(right)
	for slot in RIGHT_SLOTS:
		right.add_child(_make_base_slot_column(slot) if base else _make_run_slot_column(slot))
	return row


func _build_tools() -> Control:
	var strip := HBoxContainer.new()
	strip.name = "EquippedTools"
	strip.add_theme_constant_override("separation", 10)
	strip.alignment = BoxContainer.ALIGNMENT_CENTER
	strip.add_child(TERMINAL.label(tr("UI_EQUIP_TOOLS_TITLE"), 17 if _compact else 23, TERMINAL.GOLD))
	_tool_row = HBoxContainer.new()
	_tool_row.add_theme_constant_override("separation", 6)
	strip.add_child(_tool_row)
	if mode == MODE_BASE:
		# Run consumables never become permanent equipment. Show the purchased sockets.
		var slots := RunManager.tool_slots() - RunManager.relic_tool_slot_bonus()
		for i in range(slots):
			_tool_row.add_child(_make_tool_board(Vector2(48, 48) if _compact else Vector2(62, 62)))
	return strip


## The hero the base-mode doll/nameplate should show. Pre-run, NOTHING has set
## RunManager.current_hero_id yet (only start_new_run / load_run write it), so
## a bare read renders an empty id ("HERO__NAME" nameplate + blank doll).
## The base shows a confirmed deployment pick first. A live run shows its own employee.
func _effective_hero_id() -> String:
	if mode == MODE_BASE and not RunManager.pending_hero_id.is_empty():
		return RunManager.pending_hero_id
	var id := str(RunManager.current_hero_id)
	if id == "":
		id = str(RunManager.pending_hero_id)
	if id == "":
		var roster := ACTS.selectable_heroes()
		if not roster.is_empty():
			id = roster[0]
	return id


## ‹ name › switcher under the paper-doll: cycles the demo-filtered roster with
## wraparound (the deleted picker strip's selection rule). Arrows hide when only
## one hero exists — the plate stands alone. `hero_id` is the RESOLVED id from
## _effective_hero_id() (never ""), `hero_data` its loaded JSON.
func _build_hero_switcher(hero_id: String, hero_data: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.name = "HeroSwitcher"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	var multi := ACTS.selectable_heroes().size() > 1
	if multi:
		row.add_child(_make_hero_arrow("‹", "icon_arrow_left", -1))
	var plate := PanelContainer.new()
	plate.custom_minimum_size = Vector2(90, 26)
	plate.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var name_lbl := TERMINAL.label("", 17)
	name_lbl.text = Settings.t(
		"HERO_%s_NAME" % MODEL_ID.key_entry(hero_id), str(hero_data.get("name", hero_data.get("title", hero_id)))
	)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", 17)
	name_lbl.add_theme_color_override("font_color", TERMINAL.CREAM)
	plate.add_child(name_lbl)
	row.add_child(plate)
	if multi:
		row.add_child(_make_hero_arrow("›", "icon_arrow_right", 1))
	return row


## One 26×26 brass-bordered switcher arrow (kit chevron art when delivered).
func _make_hero_arrow(glyph: String, kit_icon: String, step: int) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(26, 26)
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var tex := T.ui_kit_tex(kit_icon)
	if tex:
		b.icon = tex
		b.expand_icon = true
	else:
		b.text = glyph
		b.add_theme_font_size_override("font_size", 16)
		b.add_theme_color_override("font_color", T.UI_BRASS_LIGHT)
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style := T.ll_button_olive(state) as StyleBoxTexture
		style.set_content_margin_all(1.0)
		b.add_theme_stylebox_override(state, style)
	b.pressed.connect(_cycle_hero.bind(step))
	return b


## Step the hero selection ±1 with wraparound. Persists the pick exactly like
## the old picker tiles: start_new_run reads pending_hero_id when no explicit
## hero is passed; current_hero_id makes the doll/name reflect it immediately.
func _cycle_hero(step: int) -> void:
	var roster := ACTS.selectable_heroes()
	if roster.size() <= 1:
		return
	var idx := maxi(roster.find(_effective_hero_id()), 0)
	var picked := roster[(idx + step + roster.size()) % roster.size()]
	RunManager.pending_hero_id = picked
	RunManager.current_hero_id = picked
	AudioManager.play_sfx("ui_click")
	_refresh_base()


func _mount_header() -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 38 if _compact else 57
	if not ship_room:
		bind_drag_area(row)
	var title := TERMINAL.label(tr("UI_SHIP_KEY_CHARACTER"), 26 if _compact else 36)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title)
	if not ship_room:
		var close_button := Button.new()
		close_button.text = "×"
		close_button.add_theme_font_size_override("font_size", 28)
		close_button.custom_minimum_size = Vector2(42, 40)
		close_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		TERMINAL.button(close_button)
		close_button.pressed.connect(close)
		row.add_child(close_button)
	header_root.add_child(row)


## Use the same named attributes in the base preview and the live run window.
func _build_attribute_strip(attrs: Variant, live := false) -> Control:
	var values: Dictionary = attrs if attrs is Dictionary else {}
	if live:
		_attr_value_labels.clear()
	var holder := PanelContainer.new()
	holder.add_theme_stylebox_override("panel", TERMINAL.box(TERMINAL.NAVY, TERMINAL.EDGE, 12, 1, 3))
	holder.name = "RunAttributeStrip" if live else "BaseAttributeStrip"
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 2)
	holder.add_child(row)
	for attr in ATTR_ORDER:
		var pill := _make_attribute_pill(attr, int(values.get(attr, 0)), live)
		row.add_child(pill)
	return holder


func _make_attribute_pill(attr: String, value: int, live: bool) -> Control:
	var chip := PanelContainer.new()
	chip.name = "AttrPill_%s" % attr
	chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chip.custom_minimum_size = Vector2(57, 48 if _compact else 61)
	chip.mouse_filter = Control.MOUSE_FILTER_STOP
	var attribute_name := tr(str(ATTR_LABEL_KEYS[attr]))
	var detail := tr("UI_BATTLE_KEYWORD_%s_DESC" % attr.to_upper())
	Tooltip.bind_hover(chip, "%s\n%s" % [attribute_name, detail])
	chip.add_theme_stylebox_override("panel", StyleBoxEmpty.new())

	var body := VBoxContainer.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation", 0)
	chip.add_child(body)
	var pill := HBoxContainer.new()
	pill.alignment = BoxContainer.ALIGNMENT_CENTER
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_theme_constant_override("separation", 6)
	body.add_child(pill)

	var tex := T.attribute_icon(attr)
	if tex != null:
		var icon := TextureRect.new()
		icon.texture = tex
		icon.custom_minimum_size = Vector2(24, 24)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.add_child(icon)

	var label := TERMINAL.label(str(value), 20)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", TERMINAL.CREAM)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(label)
	if live:
		_attr_value_labels[attr] = label
	var caption := TERMINAL.label(attribute_name, 21)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.add_theme_font_size_override("font_size", 17)
	caption.add_theme_color_override("font_color", TERMINAL.MUTED)
	body.add_child(caption)
	return chip





func _load_hero(hero_id: String) -> Dictionary:
	return MODEL_DB.data("character", hero_id)


# --- shared: v2 equip-slot cell (layers + stylers) ---------------------------


## Shared v2 slot-cell scaffold: a 76px BackpackCell layered with (a) the
## empty-state placeholder — the light kit slot box with a soft silhouette of
## the slot (_make_empty_slot_box, 2026-11-29) —
## (b) a hidden EquipmentIcon for the filled state, (c) a hidden top-right
## rarity dot. Registered into _slot_parts / _slot_icons / _slot_cells for the
## stylers (_style_slot_empty / _style_slot_filled) to flip on every refresh.
func _make_slot_cell_parts(slot: String, cell_size: Vector2 = SLOT_CELL_SIZE) -> Dictionary:
	var cell = _new_cell(cell_size)
	cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var ph := _make_empty_slot_box(slot, cell_size)
	cell.add_child(ph)

	var icon = EQUIPMENT_ICON.new()
	icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.visible = false
	cell.add_child(icon)

	var caption := TERMINAL.label(_slot_label(slot), 14 if _compact else 18)
	caption.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	caption.offset_left = 3
	caption.offset_right = -3
	caption.offset_top = -30 if not _compact else -24
	caption.offset_bottom = -5
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.clip_text = true
	cell.add_child(caption)
	_slot_labels[slot] = caption
	var silhouette := ph.get_node_or_null("SlotGlyph") as TextureRect
	if silhouette:
		silhouette.offset_top = 4
		silhouette.offset_bottom = caption.offset_top + 2
	icon.offset_bottom = caption.offset_top + 3
	var dot := Panel.new()
	dot.anchor_left = 1.0
	dot.anchor_right = 1.0
	dot.offset_left = -12
	dot.offset_right = -4
	dot.offset_top = 4
	dot.offset_bottom = 12
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.visible = false
	cell.add_child(dot)

	_slot_cells[slot] = cell
	_slot_icons[slot] = icon
	_slot_parts[slot] = {"placeholder": ph, "icon": icon, "dot": dot}
	return {"cell": cell, "icon": icon}


## Flip a slot cell to the EMPTY v2 look: placeholder glyph, brown slot label.
func _style_slot_empty(slot: String) -> void:
	var parts: Dictionary = _slot_parts.get(slot, {})
	if parts.is_empty():
		return
	(parts["placeholder"] as Control).visible = true
	(parts["icon"] as Control).visible = false
	(parts["dot"] as Control).visible = false
	var label: Label = _slot_labels[slot]
	label.text = _slot_label(slot)
	label.add_theme_color_override("font_color", TERMINAL.MUTED)


## Flip a slot cell to the FILLED v2 look: EquipmentIcon restyled onto the flat
## 2px rarity-border box + the tiny top-right rarity dot; the label shows the
## item name in the rarity color.
func _style_slot_filled(slot: String, item_name: String, sprite: String, rarity: String) -> void:
	var parts: Dictionary = _slot_parts.get(slot, {})
	if parts.is_empty():
		return
	var rc: Color = EQUIPMENT_ICON.RARITY_COLORS.get(rarity, Color.WHITE)
	(parts["placeholder"] as Control).visible = false
	var icon = parts["icon"]
	icon.visible = true
	icon.set_equipment(slot, item_name, sprite, rarity)
	# Override the icon's own chunky style with the v2 filled box (2px rarity rim).
	icon.add_theme_stylebox_override(
		"panel",
		TERMINAL.box(TERMINAL.WELL, rc, 12, 2)
	)
	var dot := parts["dot"] as Panel
	dot.visible = true
	var dsb := T.semantic_fill(rc)
	dsb.set_corner_radius_all(4)
	dot.add_theme_stylebox_override("panel", dsb)
	var label: Label = _slot_labels[slot]
	label.text = item_name
	label.add_theme_color_override("font_color", rc)


# --- base mode: equipment slots (→ pending_equipped) ------------------------


## One equip slot as a compact column: a BackpackCell drop target over a name
## label. Shows the item queued in pending_equipped[slot]. D4 rule: ONLY accepts
## a matching-slot item dragged from this window's backpack grid (src "carry")
## — never a raw stash payload. Click or drag-off returns the item to the backpack.
func _make_base_slot_column(slot: String) -> Control:
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 0)

	var center := CenterContainer.new()
	col.add_child(center)
	var parts := _make_slot_cell_parts(slot, Vector2(70, 70) if _compact else SLOT_CELL_SIZE)
	var cell = parts["cell"]
	center.add_child(cell)

	var s := slot
	# Equip only from the backpack (src "carry"); stash payloads are REJECTED.
	cell.can_accept = func(data): return data.get("src") == "carry" and data.get("slot") == s
	cell.perform_drop = func(data): _equip_from_carry(s, data.get("entry"))

	var queued: Variant = RunManager.pending_equipped.get(slot, null)
	var inst: Dictionary = RunManager.equip_instance(queued) if queued != null else {}
	if inst.is_empty():
		_style_slot_empty(slot)
		cell.drag_payload = {}
		cell.hover_tip = "[b]%s[/b]\n%s" % [_slot_label(slot), tr("UI_EQUIP_EMPTY_SLOT")]
	else:
		var base_id: String = RunManager.equip_base(inst)
		var data: Dictionary = RunManager.get_equipment_data(base_id)
		var item_name := Settings.t("EQUIP_%s_NAME" % MODEL_ID.key_entry(base_id), str(data.get("name", base_id)))
		_style_slot_filled(
			slot,
			item_name,
			str(data.get("sprite", "")),
			str(inst.get("rarity", data.get("rarity", "common")))
		)
		# Filled slot drags back off: onto the backpack grid (→ pending_loadout)
		# or onto the StashWindow (→ unassign; back to storage).
		cell.drag_payload = {"src": "slot", "slot": slot, "entry": queued}
		cell.preview_text = str(SLOT_LETTERS.get(slot, "?"))
		cell.preview_color = Color(1.0, 0.86, 0.4)
		cell.preview_tex = EQUIPMENT_ICON.resolve_equipment_texture(
			str(data.get("sprite", "")), slot, str(data.get("rarity", "common"))
		)
		cell.hover_tip = _build_equipment_tooltip(data, slot, inst)
		cell.click_handler = func(btn):
			if btn == MOUSE_BUTTON_LEFT:
				_unassign_slot_to_carry(s)
	return col


# --- base mode: backpack grid (→ pending_loadout) ----------------------------


## One next-run backpack cell showing a pending_loadout entry. Drag source
## (src "carry") for the equip slots and the StashWindow; drop target for stash
## entries and queued slot items.



func _make_carry_cell(entry: Variant) -> Control:
	var inst: Dictionary = RunManager.equip_instance(entry)
	var base_id: String = RunManager.equip_base(inst)
	var data: Dictionary = RunManager.get_equipment_data(base_id)
	var slot := str(data.get("slot", "head"))
	var item_name := Settings.t("EQUIP_%s_NAME" % MODEL_ID.key_entry(base_id), str(data.get("name", base_id)))

	var cell = _new_cell(_bag_cell_size())
	cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var icon = EQUIPMENT_ICON.new()
	icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.set_equipment(
		slot, item_name, str(data.get("sprite", "")), str(data.get("rarity", "common"))
	)
	icon.add_theme_stylebox_override("panel", TERMINAL.tile())
	cell.add_child(icon)

	cell.hover_tip = _build_equipment_tooltip(data, slot, inst)
	# The payload carries the actual entry so slot / stash targets can move it.
	cell.drag_payload = {"src": "carry", "slot": slot, "entry": entry}
	cell.preview_text = str(SLOT_LETTERS.get(slot, "?"))
	cell.preview_color = Color(1.0, 0.86, 0.4)
	cell.preview_tex = EQUIPMENT_ICON.resolve_equipment_texture(
		str(data.get("sprite", "")), slot, str(data.get("rarity", "common"))
	)
	_wire_base_backpack_drop(cell)
	return cell


## A recessed empty backpack frame — still a live drop target so the whole grid
## reads as the backpack area.
func _make_carry_empty_cell() -> Control:
	var cell = _new_cell(_bag_cell_size())
	var blank := Panel.new()
	blank.set_anchors_preset(Control.PRESET_FULL_RECT)
	blank.mouse_filter = Control.MOUSE_FILTER_IGNORE
	blank.add_theme_stylebox_override("panel", TERMINAL.tile())
	cell.add_child(blank)
	_wire_base_backpack_drop(cell)
	return cell


# --- shared: backpack grid chrome (header / locked cells / lock glyph) --------


## Warehouse and employee pages have four bag columns, the forge companion seven.
func _make_backpack_grid() -> GridContainer:
	var grid := GridContainer.new()
	grid.name = "BackpackGrid"
	grid.columns = 7 if _compact else BACKPACK_GRID_COLUMNS
	grid.add_theme_constant_override("h_separation", 8 if mode == MODE_BASE else 6)
	grid.add_theme_constant_override("v_separation", 8 if mode == MODE_BASE else 6)
	return grid





## One LOCKED backpack cell (index >= effective capacity): inert in every mode —
## no drag payload, can_accept stays invalid and `locked` hard-blocks drops, no
## click handlers. Only the tooltip talks (upgrade at the Outpost). Skinned by
## the lightline slot_locked.png (padlock baked into the art); while that PNG is
## absent the flat lock glyph overlays the programmatic locked box.
func _make_locked_cell(cell_size: Vector2 = GRID_CELL_SIZE) -> Control:
	var cell = BACKPACK_CELL.new()
	cell.custom_minimum_size = cell_size
	cell.locked = true
	cell.hover_tip = tr("UI_EQUIP_CELL_LOCKED")
	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", TERMINAL.box(TERMINAL.NAVY, Color("#647187"), 12, 2))
	cell.add_child(panel)
	# ll_slot is a thin flat box since 2026-07-08 (no padlock baked in), so the
	# lock glyph ALWAYS overlays — it resolves to the lightline icon_lock first.
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_make_lock_glyph())
	cell.add_child(center)
	return cell


## A tiny flat padlock built from two Panels (border-only shackle ring over a
## filled body) — no font/emoji dependency, so it renders identically headless
## and under any locale font. Kit hook: icon_lock.png replaces it when delivered
## (lightline first, then the old ui_kit).
func _make_lock_glyph() -> Control:
	var tex := T.lightline_tex("icon_lock")
	if tex == null:
		tex = T.ui_kit_tex("icon_lock")
	if tex:
		var icon := TextureRect.new()
		icon.texture = tex
		icon.custom_minimum_size = Vector2(18, 18)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return icon
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(16, 15)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shackle := Panel.new()
	shackle.position = Vector2(3, 0)
	shackle.size = Vector2(10, 9)
	shackle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ssb := T.semantic_fill(Color.TRANSPARENT)
	ssb.border_color = T.UI_LOCKED_GLYPH
	ssb.set_border_width_all(2)
	ssb.corner_radius_top_left = 5
	ssb.corner_radius_top_right = 5
	shackle.add_theme_stylebox_override("panel", ssb)
	holder.add_child(shackle)
	var body := Panel.new()
	body.position = Vector2(0, 7)
	body.size = Vector2(16, 8)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bsb := T.semantic_fill(T.UI_LOCKED_GLYPH)
	bsb.set_corner_radius_all(2)
	body.add_theme_stylebox_override("panel", bsb)
	holder.add_child(body)
	return holder


## Backpack-area drop rules (base mode): a stash entry moves stash → carry; a
## queued slot item moves pending_equipped → pending_loadout.
func _wire_base_backpack_drop(cell) -> void:
	cell.can_accept = func(data):
		var src := str(data.get("src", ""))
		return src == "stash" or src == "slot"
	cell.perform_drop = func(data): _drop_into_backpack(data)


func _drop_into_backpack(data: Dictionary) -> void:
	match str(data.get("src", "")):
		"stash":
			_carry_from_stash(data.get("entry"))
		"slot":
			_unassign_slot_to_carry(str(data.get("slot", "")))


## Stash → backpack: atomically move ownership into pending_loadout (capped at
## the usable backpack size). Stale drags and a full bag leave both sides intact.
func _carry_from_stash(entry: Variant) -> void:
	if entry == null or RunManager.equip_instance(entry).is_empty():
		return
	if RunManager.pending_loadout.size() >= RunManager.effective_backpack_size():
		_flash_status(tr("UI_LOOT_BACKPACK_FULL"))
		return
	if not MetaProgress.move_stash_to_base_backpack(entry):
		return
	AudioManager.play_sfx("ui_click")
	_refresh_base()
	_refresh_sibling_stash()


## Backpack → slot: move the entry from pending_loadout into
## pending_equipped[slot]; a displaced item swaps back into the freed backpack
## spot. Re-validates the item's JSON slot (the UI gates it, but keep the
## handler safe to call directly).
func _equip_from_carry(slot: String, entry: Variant) -> void:
	if entry == null or not slot in RunManager.EQUIPMENT_SLOTS:
		return
	if not BASE_INVENTORY.equip(MetaProgress.profile, slot, RunManager.equip_instance(entry))["ok"]:
		return  # wrong slot or a stale drag
	MetaProgress.save_progress()
	AudioManager.play_sfx("ui_click")
	_refresh_base()
	_refresh_sibling_stash()


## Slot → backpack (click or drag-off): the queued item returns to
## pending_loadout when the backpack has room; otherwise flash a hint and keep it.
func _unassign_slot_to_carry(slot: String) -> void:
	var result: Dictionary = BASE_INVENTORY.unequip(MetaProgress.profile, slot, RunManager.effective_backpack_size())
	if not result["ok"]:
		if result["reason"] == "backpack_full":
			_flash_status(tr("UI_LOOT_BACKPACK_FULL"))
		return
	MetaProgress.save_progress()
	AudioManager.play_sfx("ui_back")
	_refresh_base()
	_refresh_sibling_stash()


## Tolerantly remove malformed base-owned entries loaded from an old/corrupt
## profile. Valid gear never depends on membership in MetaProgress.stash.
func _sanitize_pending() -> void:
	if BASE_INVENTORY.sanitize(MetaProgress.profile):
		MetaProgress.save_progress()


## Rebuild the sibling StashWindow (if open) after a cross-window move.
func _refresh_sibling_stash() -> void:
	var wl := get_parent()
	if wl == null:
		return
	var sw = find_parent("StashWindow") if warehouse_sheet else wl.get_node_or_null("StashWindow")
	if sw and not sw.is_queued_for_deletion() and sw.has_method("refresh"):
		sw.refresh()


func _flash_status(text: String) -> void:
	if is_instance_valid(_status_label):
		_status_label.text = text
	AudioManager.play_sfx("error")


# --- map / battle mode --------------------------------------------------------


func _on_health_changed(_current: int, _maximum: int) -> void:
	_refresh()


func _on_resources_changed(_gold: int, _scrap: int) -> void:
	_refresh()


## The run sheet adds live vitals above the shared equipment and backpack sections.
func _build_map_battle() -> void:
	_vitals_label = TERMINAL.label("", 21, TERMINAL.MINT)
	_vitals_label.name = "EmployeeVitals"
	_vitals_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content_root.add_child(_vitals_label)
	_build_sheet(content_root)


## One run-mode equip slot column (cell over a name label). The BackpackCell
## wrapper owns drag/drop/click; the layered visuals come from the shared v2
## scaffold. Registered in _slot_* for _refresh to refill.
func _make_run_slot_column(slot: String) -> Control:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)

	var center := CenterContainer.new()
	col.add_child(center)
	var parts := _make_slot_cell_parts(slot)
	var cell = parts["cell"]
	center.add_child(cell)
	# Drop target: accept a matching-slot equipment dragged from the backpack.
	var s := slot
	cell.can_accept = func(data):
		return (
			data.get("src") == "backpack" and data.get("kind") == "equip" and data.get("slot") == s  # bare-ok: drag source
		)
	cell.perform_drop = func(data): _on_equip_pressed(str(data.get("item_id", "")), s, int(data.get("index", -1)))
	if not _read_only:
		cell.click_handler = func(btn):
			if btn == MOUSE_BUTTON_LEFT:
				_on_unequip_pressed(s)

	return col


## The paper-doll stack used by both base and run middles: a flat cel
## ground-shadow pill behind the feet + the 220x320 portrait on top. The
## TextureRect is stashed in meta "doll_rect" for live refresh.
func _make_doll_stack(tex: Texture2D, tint: Color, doll_size: Vector2 = DOLL_SIZE) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = doll_size
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var doll := TextureRect.new()
	doll.name = "HeroPortrait"
	doll.set_anchors_preset(Control.PRESET_FULL_RECT)
	doll.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	doll.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	doll.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	doll.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if tex:
		doll.texture = tex
	doll.modulate = tint
	holder.add_child(doll)
	holder.draw.connect(func():
		if not doll.texture:
			return
		var source := doll.texture.get_size()
		var scale_factor := minf(holder.size.x / source.x, holder.size.y / source.y)
		var fitted := source * scale_factor
		var foot := Vector2(holder.size.x * 0.5, (holder.size.y + fitted.y) * 0.5 - 5)
		holder.draw_set_transform(foot, 0, Vector2(1, 0.105))
		holder.draw_circle(Vector2.ZERO, fitted.x * 0.43, Color("#53637f"))
		holder.draw_set_transform(Vector2.ZERO)
	)
	holder.set_meta("doll_rect", doll)
	return holder


## A BackpackCell pre-sized and pre-locked for the current mode (battle = locked:
## no drag sources, no drop targets).
func _new_cell(cell_size: Vector2):
	var cell = BACKPACK_CELL.new()
	cell.custom_minimum_size = cell_size
	cell.locked = _read_only
	TERMINAL.watch_cell(cell)
	return cell


func _refresh() -> void:
	# The field HUD and employee file show the same persisted floor.
	if _vitals_label:
		_vitals_label.text = (
			tr("UI_EQUIP_VITALS")
			. format(
				{
					"hp": RunManager.current_health,
					"max": RunManager.max_health,
					"gold": RunManager.gold,
					"act": RunManager.current_act,
					"floor": RunManager.current_floor,
				}
			)
		)

	# Character portrait + attributes
	if _portrait_rect:
		var sprite_id := str(RunManager.current_hero_data.get("sprite_id", "cowboy_bill"))  # bare-ok: sprite id
		var tex := _load_portrait(sprite_id)
		if tex:
			_portrait_rect.texture = tex
		_portrait_rect.modulate = _parse_tint(
			str(RunManager.current_hero_data.get("tint", "#ffffff"))
		)
	for attr in _attr_value_labels:
		var value_lbl: Label = _attr_value_labels[attr]
		if is_instance_valid(value_lbl):
			value_lbl.text = str(int(RunManager.player_attributes.get(attr, 0)))

	# Equipment slots (v2 stylers flip the layered cell visuals)
	for slot in RunManager.EQUIPMENT_SLOTS:
		var cell = _slot_cells[slot]
		# Tolerant read: slot may hold an instance dict (new) or a legacy String.
		var slot_inst: Dictionary = RunManager.equip_instance(
			RunManager.equipped_items.get(slot, {})
		)
		var item_id: String = RunManager.equip_base(slot_inst)
		if item_id == "":
			_style_slot_empty(slot)
			# Empty slot: not a drag source; tooltip explains it.
			cell.drag_payload = {}
			cell.hover_tip = "[b]%s[/b]\n%s" % [_slot_label(slot), tr("UI_EQUIP_EMPTY_SLOT")]
		else:
			var data = RunManager.get_equipment_data(item_id)
			var item_name := Settings.t("EQUIP_%s_NAME" % MODEL_ID.key_entry(item_id), str(data.get("name", item_id)))
			_style_slot_filled(
				slot,
				item_name,
				str(data.get("sprite", "")),
				str(slot_inst.get("rarity", data.get("rarity", "common")))
			)
			# Equipped item is draggable back into the backpack (unequip).
			cell.drag_payload = {"src": "slot", "slot": slot, "item_id": item_id}
			cell.preview_text = str(SLOT_LETTERS.get(slot, "?"))
			cell.preview_color = Color(1.0, 0.86, 0.4)
			cell.preview_tex = EQUIPMENT_ICON.resolve_equipment_texture(
				str(data.get("sprite", "")), slot, str(data.get("rarity", "common"))
			)
			cell.hover_tip = _build_equipment_tooltip(data, slot, slot_inst)

	# Equipped tool slots (filled from tool_inventory; the rest show empty slots).
	if is_instance_valid(_tool_row):
		for child in _tool_row.get_children():
			_tool_row.remove_child(child)
			child.queue_free()
		var inv: Array = RunManager.tool_inventory
		var slots: int = RunManager.tool_slots()
		for i in range(slots):
			if i < inv.size():
				_tool_row.add_child(_make_equipped_tool_cell(i, str(inv[i])))
			else:
				_tool_row.add_child(_make_empty_tool_cell(i))

	# Pad the last grid row with locked cells beyond the current capacity.
	var cap := RunManager.effective_backpack_size()
	if _inv_title:
		_inv_title.text = "%d / %d" % [RunManager.backpack_count_used(), cap]
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	for i in range(cap):
		_grid.add_child(_make_grid_cell(i))
	for _l in range(_display_cell_count(cap) - cap):
		_grid.add_child(_make_locked_cell())

	_status_label.text = ""


## Build one backpack cell from RunManager.backpack[index] — the cell states:
## null = empty, {"kind":"equip"} = interactive gear icon, {"kind":"gold"} /
## {"kind":"scrap"} = resource stack, {"kind":"tool"}.
func _make_grid_cell(index: int) -> Control:
	var cell := _build_cell_content(index)
	# Safe cells (index 0..safe-1) get a gold border; their contents survive death.
	if index < MetaProgress.effective_safe_cells():
		_add_safe_border(cell)
	return cell


func _build_cell_content(index: int) -> Control:
	var cell = RunManager.backpack[index] if index < RunManager.backpack.size() else null
	if typeof(cell) == TYPE_DICTIONARY:
		match str(cell.get("kind", "")):
			"equip":
				var inst := RunManager.equip_instance(cell.get("item", {}))
				return _make_equip_cell(RunManager.equip_base(inst), index, inst)
			"gold":
				return _make_resource_cell(
					tr("UI_EQUIP_CELL_GOLD"),
					int(cell.get("amount", 0)),
					T.SAND_LIGHT,
					index,
					"gold"
				)
			"scrap":
				return _make_resource_cell(
					tr("UI_EQUIP_CELL_SCRAP"),
					int(cell.get("amount", 0)),
					T.ACCENT_NEON_BLUE,
					index,
					"scrap"
				)
			"tool":
				return _make_tool_cell(str(cell.get("id", "")), index)
	# Empty cell — dim placeholder panel, still a valid drop target (map mode).
	var wrapper = _new_cell(GRID_CELL_SIZE)
	var blank := Panel.new()
	blank.set_anchors_preset(Control.PRESET_FULL_RECT)
	blank.mouse_filter = Control.MOUSE_FILTER_IGNORE
	blank.add_theme_stylebox_override("panel", TERMINAL.tile())
	wrapper.add_child(blank)
	_wire_backpack_drop(wrapper, index)
	return wrapper


## Overlay a gold border on a safe-cell tile (visual only; ignores mouse).
func _add_safe_border(cell: Control) -> void:
	var border := Panel.new()
	border.name = "SafeCellBorder"
	border.set_anchors_preset(Control.PRESET_FULL_RECT)
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := TERMINAL.box(Color.TRANSPARENT, TERMINAL.GOLD, 12, 4)
	border.add_theme_stylebox_override("panel", sb)
	cell.add_child(border)


## Wire a backpack cell as a drop target: accepts another backpack cell (swap via
## move_cell) or an equipped item dragged from a slot (unequip into the bag).
func _wire_backpack_drop(cell, index: int) -> void:
	cell.can_accept = func(data):
		return (
			(data.get("src") == "backpack" and int(data.get("index", -1)) != index)  # bare-ok: drag source
			or data.get("src") == "slot"
			or (
				data.get("src") == "tool_slot"
				and index < RunManager.effective_backpack_size()
				and RunManager.backpack[index] == null
			)
		)
	cell.perform_drop = func(data):
		if data.get("src") == "backpack":  # bare-ok: drag source
			RunManager.move_cell(int(data.get("index", 0)), index)
		elif data.get("src") == "slot":
			_on_unequip_pressed(str(data.get("slot", "")))
		elif data.get("src") == "tool_slot":
			if RunManager.unequip_tool_to_backpack(int(data.get("index", -1)), index):
				AudioManager.play_sfx("ui_back")
			else:
				_status_label.text = tr("UI_LOOT_BACKPACK_FULL")
				AudioManager.play_sfx("error")


## An equipment cell: gear icon. Drag onto a slot to equip / onto another cell to
## move. Click fallback: left = equip, right = discard, middle = toggle safe.
func _make_equip_cell(item_id: String, index: int, instance: Dictionary = {}) -> Control:
	var data = RunManager.get_equipment_data(item_id)
	var slot := str(data.get("slot", "head"))
	var item_name := Settings.t("EQUIP_%s_NAME" % MODEL_ID.key_entry(item_id), str(data.get("name", item_id)))
	var cell = _new_cell(GRID_CELL_SIZE)
	cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var icon = EQUIPMENT_ICON.new()
	icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.set_equipment(
		slot, item_name, str(data.get("sprite", "")), str(data.get("rarity", "common"))
	)
	icon.add_theme_stylebox_override("panel", TERMINAL.tile())
	cell.add_child(icon)
	cell.hover_tip = _build_equipment_tooltip(data, slot, instance)
	cell.drag_payload = {
		"src": "backpack", "index": index, "kind": "equip", "item_id": item_id, "slot": slot  # bare-ok: drag source
	}
	cell.preview_text = str(SLOT_LETTERS.get(slot, "?"))
	cell.preview_color = Color(1.0, 0.86, 0.4)
	cell.preview_tex = EQUIPMENT_ICON.resolve_equipment_texture(
		str(data.get("sprite", "")), slot, str(data.get("rarity", "common"))
	)
	_wire_backpack_drop(cell, index)
	if not _read_only:
		cell.click_handler = func(btn):
			if btn == MOUSE_BUTTON_LEFT:
				_on_equip_pressed(item_id, slot, index)
			elif btn == MOUSE_BUTTON_RIGHT:
				_confirm_discard(index, item_id)
			elif btn == MOUSE_BUTTON_MIDDLE:
				_toggle_safe(index)
	return cell


## A backpack TOOL cell: tool art (or ⚙ glyph) + tooltip. Left-click equips it into a
## free tool slot; middle-click toggles the safe zone; draggable to reorder/swap.
func _make_tool_cell(tool_id: String, index: int) -> Control:
	var data: Dictionary = RunManager.get_tool_data(tool_id)
	var tool_name := Settings.t("TOOL_%s_TITLE" % MODEL_ID.key_entry(tool_id), str(data.get("title", tool_id)))
	var cell = _new_cell(GRID_CELL_SIZE)
	cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", TERMINAL.tile())
	cell.add_child(panel)

	var icon_path := str(data.get("icon", ""))
	var tex: Texture2D = null
	if icon_path != "" and ResourceLoader.exists(icon_path):
		tex = load(icon_path) as Texture2D
	if tex:
		var icon := TextureRect.new()
		icon.texture = tex
		icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		icon.offset_left = 6
		icon.offset_top = 6
		icon.offset_right = -6
		icon.offset_bottom = -6
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(icon)
	else:
		var glyph := Label.new()
		glyph.text = "⚙"
		glyph.set_anchors_preset(Control.PRESET_FULL_RECT)
		glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		glyph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		glyph.add_theme_font_size_override("font_size", 22)
		glyph.add_theme_color_override("font_color", Color(0.6, 0.8, 1.0))
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(glyph)

	var desc := Settings.t("TOOL_%s_DESC" % MODEL_ID.key_entry(tool_id), "")
	# The "click to equip" hint only applies when the window is editable.
	var equip_hint := "" if _read_only else tr("UI_EQUIP_TOOL_EQUIP_HINT")
	var tip := "[b]%s[/b]" % tool_name
	if desc != "":
		tip += "\n%s" % desc
	if equip_hint != "":
		tip += "\n[color=#1d5590]%s[/color]" % equip_hint
	cell.hover_tip = tip
	cell.drag_payload = {"src": "backpack", "index": index, "kind": "tool", "tool_id": tool_id}  # bare-ok: drag source
	cell.preview_text = "⚙"
	cell.preview_color = Color(0.6, 0.8, 1.0)
	cell.preview_tex = tex
	_wire_backpack_drop(cell, index)
	if not _read_only:
		cell.click_handler = func(btn):
			if btn == MOUSE_BUTTON_LEFT:
				_equip_tool(index)
			elif btn == MOUSE_BUTTON_MIDDLE:
				_toggle_safe(index)
	return cell


## An equipped tool slot (the worn tool): real icon + cyan outline. BackpackCell
## owns drag/click so it can move to an exact empty backpack target in map mode.
func _make_equipped_tool_cell(index: int, tool_id: String) -> Control:
	var data: Dictionary = RunManager.get_tool_data(tool_id)
	var title := Settings.t("TOOL_%s_TITLE" % MODEL_ID.key_entry(tool_id), str(data.get("title", tool_id)))
	var desc := Settings.t("TOOL_%s_DESC" % MODEL_ID.key_entry(tool_id), "")
	var cell = _new_cell(SLOT_CELL_SIZE)
	cell.name = "ToolSlot%d" % index
	cell.mouse_default_cursor_shape = (
		Control.CURSOR_ARROW if _read_only else Control.CURSOR_POINTING_HAND
	)

	var frame := Panel.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := TERMINAL.box(TERMINAL.WELL, TERMINAL.MINT, 12, 2)
	frame.add_theme_stylebox_override("panel", sb)
	cell.add_child(frame)

	var icon_path := str(data.get("icon", ""))
	var tex: Texture2D = null
	if icon_path != "" and ResourceLoader.exists(icon_path):
		tex = load(icon_path) as Texture2D
	if tex:
		var icon := TextureRect.new()
		icon.texture = tex
		icon.set_anchors_preset(Control.PRESET_FULL_RECT)
		icon.offset_left = 5
		icon.offset_top = 5
		icon.offset_right = -5
		icon.offset_bottom = -5
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_child(icon)
	else:
		var glyph := Label.new()
		glyph.text = title.substr(0, 1).to_upper()
		glyph.set_anchors_preset(Control.PRESET_FULL_RECT)
		glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		glyph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		glyph.add_theme_font_size_override("font_size", 16)
		glyph.add_theme_color_override("font_color", T.ACCENT_NEON_BLUE)
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_child(glyph)

	var unhint := "" if _read_only else tr("UI_EQUIP_TOOL_UNEQUIP_HINT")
	cell.hover_tip = title
	if desc != "":
		cell.hover_tip += "\n%s" % desc
	if unhint != "":
		cell.hover_tip += "\n[color=#1d5590]%s[/color]" % unhint
	cell.drag_payload = {"src": "tool_slot", "index": index, "tool_id": tool_id}
	cell.preview_text = title.substr(0, 1).to_upper()
	cell.preview_color = T.ACCENT_NEON_BLUE
	cell.preview_tex = tex
	var target_slot := index
	cell.can_accept = func(data):
		return data.get("src") == "backpack" and data.get("kind") == "tool"  # bare-ok: drag source
	cell.perform_drop = func(data): _equip_tool(int(data.get("index", -1)), target_slot)
	if not _read_only:
		cell.click_handler = func(btn):
			if btn == MOUSE_BUTTON_LEFT:
				_unequip_tool(index)
	return cell


## An empty tool slot: the light slot box with a wrench silhouette, in a live BackpackCell.
func _make_empty_tool_cell(index: int) -> Control:
	var cell = _new_cell(SLOT_CELL_SIZE)
	cell.name = "ToolSlot%d" % index
	cell.hover_tip = tr("UI_EQUIP_TOOL_SLOT_EMPTY")
	cell.can_accept = func(data):
		return data.get("src") == "backpack" and data.get("kind") == "tool"  # bare-ok: drag source
	var target_slot := index
	cell.perform_drop = func(data): _equip_tool(int(data.get("index", -1)), target_slot)
	cell.add_child(_make_tool_board(SLOT_CELL_SIZE))
	return cell


## The empty tool-slot visual: the same light slot box with a wrench silhouette.
func _make_tool_board(cell_size: Vector2) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = cell_size
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(_make_empty_slot_box("tool", cell_size))
	return holder


## An empty equipment or tool slot (2026-11-29): the light slot box of the
## current kit skin with a soft ink silhouette of what goes there. Falls back to
## the slot letter while the glyph PNG is missing.
func _make_empty_slot_box(slot: String, cell_size: Vector2) -> Control:
	var box := Panel.new()
	box.name = "EmptySlotBox"
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_stylebox_override(
		"panel", TERMINAL.tile()
	)
	var glyph_path := SLOT_GLYPH_DIR + "slot_%s.png" % slot
	if ResourceLoader.exists(glyph_path):
		var glyph := TextureRect.new()
		glyph.name = "SlotGlyph"
		glyph.texture = load(glyph_path)
		glyph.set_anchors_preset(Control.PRESET_FULL_RECT)
		var inset := int(round(cell_size.x * 0.16))
		glyph.offset_left = inset
		glyph.offset_top = inset
		glyph.offset_right = -inset
		glyph.offset_bottom = -inset
		glyph.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		glyph.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		glyph.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		glyph.modulate = SLOT_GLYPH_TINT
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(glyph)
	else:
		var letter := Label.new()
		letter.text = str(SLOT_LETTERS.get(slot, "?"))
		letter.set_anchors_preset(Control.PRESET_FULL_RECT)
		letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		letter.add_theme_font_size_override("font_size", 20)
		letter.add_theme_color_override("font_color", T.UI_SLOT_ICON_TINT)
		letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(letter)
	return box


## Equip a backpack tool into a free slot or atomically replace `target_slot`.
## With no explicit target and every slot full, slot zero is replaced so the
## common one-slot flow never requires a manual unequip first.
func _equip_tool(index: int, target_slot: int = -1) -> void:
	if _read_only:
		return
	if RunManager.equip_tool_from_backpack(index, target_slot):
		AudioManager.play_sfx("ui_click")
	else:
		_status_label.text = tr("UI_EQUIP_TOOL_SLOTS_FULL")
		AudioManager.play_sfx("error")


## Unequip the tool in slot `index` back into the backpack (or flash if the bag is full).
func _unequip_tool(index: int) -> void:
	if _read_only:
		return
	if RunManager.unequip_tool(index):
		AudioManager.play_sfx("ui_back")
	else:
		_status_label.text = tr("UI_LOOT_BACKPACK_FULL")
		AudioManager.play_sfx("error")


## Right-click discard asks first — affixed gear is permanently lost otherwise.
func _confirm_discard(index: int, item_id: String) -> void:
	var item_name := Settings.t("EQUIP_%s_NAME" % MODEL_ID.key_entry(item_id), item_id)
	var dlg := ConfirmationDialog.new()
	dlg.title = tr("UI_EQUIP_DISCARD_TITLE")
	dlg.dialog_text = tr("UI_EQUIP_DISCARD_CONFIRM").format({"item": item_name})
	dlg.exclusive = true  # block backpack interaction so `index` stays valid
	dlg.confirmed.connect(
		func():
			RunManager.discard_from_inventory(index)
			dlg.queue_free()
	)
	dlg.canceled.connect(dlg.queue_free)
	add_child(dlg)
	dlg.popup_centered()


## A gold / Scrap resource stack cell. Draggable as a whole stack (move/swap via
## move_cell); middle-click still toggles safe.
func _make_resource_cell(
	label_text: String, amount: int, tint: Color, index: int, kind: String
) -> Control:
	var cell = _new_cell(GRID_CELL_SIZE)
	cell.accessibility_name = "%s × %d" % [label_text, amount]
	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", TERMINAL.tile())
	cell.add_child(panel)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)

	var icon := TERMINAL.HUD.icon(TERMINAL.HUD.symbol("caps" if kind == "gold" else "scrap"), Vector2(30, 30))
	icon.name = "ResourceIcon"
	box.add_child(icon)
	var kind_lbl := Label.new()
	kind_lbl.name = "ResourceKind"
	kind_lbl.text = label_text
	kind_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kind_lbl.add_theme_font_size_override("font_size", 12)
	kind_lbl.add_theme_color_override("font_color", tint)
	box.add_child(kind_lbl)

	var amount_lbl := Label.new()
	amount_lbl.name = "ResourceAmount"
	amount_lbl.text = "x%d" % amount
	amount_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	amount_lbl.add_theme_font_size_override("font_size", 18)
	amount_lbl.add_theme_color_override("font_color", TERMINAL.CREAM)
	box.add_child(amount_lbl)

	cell.drag_payload = {"src": "backpack", "index": index, "kind": kind}  # bare-ok: drag source
	cell.preview_text = "x%d" % amount
	cell.preview_color = tint
	_wire_backpack_drop(cell, index)
	if not _read_only:
		cell.click_handler = func(btn):
			if btn == MOUSE_BUTTON_MIDDLE:
				_toggle_safe(index)
	return cell


## Move the stack at `index` between the safe zone (cells 0..safe-1) and the
## normal zone — into the first empty cell of the target zone. No-op if full.
func _toggle_safe(index: int) -> void:
	if _read_only:
		return
	var safe := MetaProgress.effective_safe_cells()
	var dst := -1
	if index < safe:
		dst = _first_empty_in_range(safe, RunManager.effective_backpack_size())
	else:
		dst = _first_empty_in_range(0, safe)
	if dst != -1:
		RunManager.move_cell(index, dst)
	else:
		_status_label.text = tr("UI_EQUIP_SAFE_FULL")


func _first_empty_in_range(lo: int, hi: int) -> int:
	for i in range(lo, mini(hi, RunManager.effective_backpack_size())):
		if RunManager.backpack[i] == null:
			return i
	return -1


func _on_equip_pressed(item_id: String, slot: String, index: int) -> void:
	if _read_only:
		return
	if not RunManager.equip_to_slot(item_id, slot, index):
		_status_label.text = tr("UI_EQUIP_FULL_SWAP")


func _on_unequip_pressed(slot: String) -> void:
	if _read_only:
		return
	if RunManager.equip_base(RunManager.equipped_items.get(slot, {})) == "":
		return
	if not RunManager.unequip_slot(slot):
		_status_label.text = tr("UI_EQUIP_FULL_UNEQUIP")


func _load_portrait(sprite_id: String) -> Texture2D:
	if _portraits.has(sprite_id):
		return _portraits[sprite_id]
	var path := "%s%s/%s_portrait.png" % [HERO_SPRITE_DIR, sprite_id, sprite_id]
	if not ResourceLoader.exists(path):
		return null
	var texture := load(path) as Texture2D
	var source := texture.get_image()
	if source == null:
		return texture
	var region := source.get_used_rect()
	if not region.has_area():
		return null
	var cropped := AtlasTexture.new()
	cropped.atlas = texture
	cropped.region = region.grow(3).intersection(Rect2i(Vector2i.ZERO, source.get_size()))
	cropped.filter_clip = true
	_portraits[sprite_id] = cropped
	return cropped


func _parse_tint(hex: String) -> Color:
	if hex.is_valid_html_color():
		return Color(hex)
	return Color.WHITE


## Rich tooltip text for an equipment item — delegates to the shared
## EQUIP_TOOLTIP helper (owner 2026-07-08: rarity·slot header, no generated
## name; set pieces keep theirs). `instance` = the rolled per-instance dict,
## {} falls back to the base JSON `bonuses` summary.
func _build_equipment_tooltip(data: Dictionary, slot: String, instance: Dictionary = {}) -> String:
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

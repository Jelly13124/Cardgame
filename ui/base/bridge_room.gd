## The deployment deck. The window and console are one painting; every instrument
## and key is a live control above it.
extends Control

const S = preload("uid://fkx0uegvv1ot")  # res://ui/common/theme/ship_theme.gd
const HUD = preload("uid://bce7d8t1gx9nr")  # res://ui/common/theme/bureau_hud.gd
const FC = preload("uid://cdx4fac7r0om2")  # res://ui/base/facility_console.gd
const SHIP_KEY = preload("uid://i0u4tyxxpo2v")  # res://ui/common/ship_console_key.gd
const MODEL_DB = preload("uid://8k42t37sefpw")  # res://core/content/model_db.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd
const CANVAS := Vector2(1920, 1080)
const COMMAND_UPGRADE_ID := "base:command_center"
const MAX_NOTES := 3
const INK := Color("#151d34")
const GLASS := Color("#1b2a42")
const MINT := Color("#86ecd0")
const PAPER := Color("#fff4e7")
const SOFT := Color("#bbcede")
const DISPLAY = preload("res://run_system/assets/images/ship/ui/bridge_display.png")

signal depart_pressed
signal board_pressed
signal character_pressed
signal gallery_pressed

var _notes_box: VBoxContainer
var _command_popup: Control
var _command_key: Button
var _command_tier: Label
var _command_effect: Label
var _command_balance: Label
var _command_shortfall: Label
var _command_maxed: Label
var _command_buy: Button
var _command_close: Button
var _tier_cards: Array[PanelContainer] = []


func _ready() -> void:
	name = "BridgeRoom"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := TextureRect.new()
	bg.name = "BridgeBackground"
	bg.texture = S.room_art("bridge")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_build_board()
	_build_console()
	_build_command_popup()
	MetaProgress.bounties_changed.connect(refresh)
	MetaProgress.upgrades_changed.connect(_refresh_command)
	MetaProgress.caps_changed.connect(_on_caps_changed)
	visibility_changed.connect(_on_visibility_changed)
	refresh()
	_refresh_command()


static func place(control: Control, rect: Rect2) -> void:
	control.anchor_left = rect.position.x / CANVAS.x
	control.anchor_top = rect.position.y / CANVAS.y
	control.anchor_right = rect.end.x / CANVAS.x
	control.anchor_bottom = rect.end.y / CANVAS.y
	control.offset_left = 0
	control.offset_top = 0
	control.offset_right = 0
	control.offset_bottom = 0


func _label(words: String, pixels: int, color: Color) -> Label:
	var label := Label.new()
	label.text = words
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", HUD.font())
	label.add_theme_font_size_override("font_size", pixels)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _plate(parent: Control, node_name: String, rect: Rect2, fill: Color, stroke: Color, radius: int, border: int) -> Panel:
	var panel := Panel.new()
	panel.name = node_name
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", HUD.box(fill, radius, stroke, border))
	place(panel, rect)
	parent.add_child(panel)
	return panel


func _build_board() -> void:
	# A support arm projects from the port window frame. Its rear edge remains
	# visible beside the free-standing monitor.
	_plate(self, "MountFoot", Rect2(104, 435, 58, 109), Color("#a2a9c8"), INK, 12, 4)
	_plate(self, "MountArm", Rect2(126, 462, 76, 54), Color("#586689"), INK, 7, 4)
	_plate(self, "MonitorHousing", S.BOARD_RECT.grow(12), PAPER, INK, 27, 5)
	var board := Button.new()
	board.name = "JobBoard"
	board.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	board.add_theme_stylebox_override("normal", HUD.box(GLASS, 18, INK, 3))
	board.add_theme_stylebox_override("hover", HUD.box(GLASS.lightened(0.06), 18, MINT, 3))
	board.add_theme_stylebox_override("pressed", HUD.box(INK, 18, MINT, 4))
	var focus := HUD.box(Color.TRANSPARENT, 18, MINT, 3)
	focus.draw_center = false
	board.add_theme_stylebox_override("focus", focus)
	place(board, S.BOARD_RECT)
	Tooltip.bind_hover(board, tr("UI_SHIP_BOARD_HINT"))
	board.mouse_entered.connect(func() -> void: AudioManager.play_sfx("ui_hover"))
	board.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		board_pressed.emit()
	)
	add_child(board)
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 22
	column.offset_right = -22
	column.offset_top = 10
	column.offset_bottom = -12
	column.add_theme_constant_override("separation", 6)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(column)
	var heading := HBoxContainer.new()
	heading.alignment = BoxContainer.ALIGNMENT_CENTER
	heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	heading.add_theme_constant_override("separation", 12)
	column.add_child(heading)
	for side in [SIDE_LEFT, SIDE_RIGHT]:
		var dash := ColorRect.new()
		dash.custom_minimum_size = Vector2(26, 3)
		dash.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dash.color = MINT
		heading.add_child(dash)
		if side == SIDE_LEFT:
			heading.add_child(_label(tr("UI_SHIP_TASK_MONITOR"), 34, PAPER))
	var divider := ColorRect.new()
	divider.color = Color("#526882")
	divider.custom_minimum_size.y = 2
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(divider)
	_notes_box = VBoxContainer.new()
	_notes_box.name = "BountyNotes"
	_notes_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_notes_box.add_theme_constant_override("separation", 6)
	_notes_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_notes_box)


func _build_console() -> void:
	var display := TextureRect.new()
	display.name = "DispatchDisplay"
	display.texture = DISPLAY
	display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	display.stretch_mode = TextureRect.STRETCH_SCALE
	display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(display, S.DISPLAY_RECT)
	add_child(display)
	_plate(self, "StandbyLight", Rect2(1315, 873, 42, 6), MINT, MINT, 3, 0)

	_command_key = _key("CommandKey", S.COMMAND_KEY_RECT, "console_command", tr("UPGRADE_command_center_NAME"),
		tr("UI_SHIP_COMMAND_TITLE"), 39, PAPER, HUD.symbol("caps"))
	_command_key.pressed.connect(_open_command)
	var depart := _key("DepartHotspot", S.DEPART_BUTTON_RECT, "console_depart", tr("UI_SHIP_DEPART") + "  →",
		tr("UI_SHIP_DEPART_HINT"), 52, INK)
	depart.pressed.connect(func() -> void: depart_pressed.emit())
	var staff := _key("CharacterKey", S.CHARACTER_KEY_RECT, "console_key", tr("UI_SHIP_KEY_CHARACTER"),
		tr("UI_EQUIP_TITLE_CHARACTER"), 27, INK, preload("res://run_system/assets/images/ship/ui/bridge_staff.png"))
	staff.pressed.connect(func() -> void: character_pressed.emit())
	var gallery := _key("GalleryKey", S.GALLERY_KEY_RECT, "console_gallery", tr("UI_SHIP_KEY_GALLERY_HINT"),
		tr("UI_SHIP_KEY_GALLERY_HINT"), 27, INK, preload("res://run_system/assets/images/ship/ui/bridge_cards.png"))
	gallery.pressed.connect(func() -> void: gallery_pressed.emit())


func _key(node_name: String, rect: Rect2, cap: String, words: String, tip: String, pixels: int,
		ink: Color, symbol: Texture2D = null) -> Button:
	var key := SHIP_KEY.build(node_name, cap, tip)
	key.focus_mode = Control.FOCUS_ALL
	var focus := HUD.box(Color.TRANSPARENT, 17, PAPER, 3)
	focus.draw_center = false
	focus.set_expand_margin_all(7)
	key.add_theme_stylebox_override("focus", focus)
	place(key, rect)
	add_child(key)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_bottom = -8
	row.add_theme_constant_override("separation", 10)
	key.get_node("Cap").add_child(row)
	if symbol != null:
		var icon := TextureRect.new()
		icon.texture = symbol
		icon.custom_minimum_size = Vector2(36, 36)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)
	row.add_child(_label(words, pixels, ink))
	return key


func refresh() -> void:
	for child in _notes_box.get_children():
		_notes_box.remove_child(child)
		child.queue_free()
	for entry in MetaProgress.active_bounties:
		if _notes_box.get_child_count() >= MAX_NOTES:
			break
		if not entry is Dictionary:
			continue
		var id := str(entry.get("id", ""))
		var data: Dictionary = MetaProgress.get_bounty_data(id)
		if data.is_empty():
			continue
		var title := Settings.t("BOUNTY_%s_TITLE" % MODEL_ID.key_entry(id), str(data.get("title", id)))
		var objective: Dictionary = data.get("objective", {})
		_add_note(title, int(entry.get("progress", 0)), maxi(1, int(objective.get("count", 1))))
	if _notes_box.get_child_count() == 0:
		var empty := _label(tr("UI_SHIP_BOARD_EMPTY"), 22, SOFT)
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_notes_box.add_child(empty)


func _add_note(title: String, progress: int, target: int) -> void:
	var note := VBoxContainer.new()
	note.name = "BountyNote"
	note.alignment = BoxContainer.ALIGNMENT_CENTER
	note.size_flags_vertical = Control.SIZE_EXPAND_FILL
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.add_theme_constant_override("separation", 3)
	_notes_box.add_child(note, true)
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.add_child(line)
	var caption := _label(title, 24, PAPER)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	line.add_child(caption)
	var count := _label("%d/%d" % [progress, target], 22, PAPER)
	count.name = "NoteProgress"
	line.add_child(count)
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = target
	bar.value = progress
	bar.custom_minimum_size.y = 9
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("background", HUD.box(Color("#49546e"), 4))
	bar.add_theme_stylebox_override("fill", HUD.box(MINT, 4))
	note.add_child(bar)


func _build_command_popup() -> void:
	_command_popup = Control.new()
	_command_popup.name = "CommandPopup"
	_command_popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_command_popup.hide()
	add_child(_command_popup)
	var dismiss := Button.new()
	dismiss.name = "Dismiss"
	dismiss.focus_mode = Control.FOCUS_NONE
	var veil := HUD.box(Color(HUD.INK, 0.62), 0)
	for state in ["normal", "hover", "pressed"]:  # bare-ok: theme states
		dismiss.add_theme_stylebox_override(state, veil)
	dismiss.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dismiss.pressed.connect(_close_command)
	_command_popup.add_child(dismiss)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_top = S.BAR_HEIGHT
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_command_popup.add_child(center)
	var shell := PanelContainer.new()
	shell.name = "CommandTerminal"
	shell.mouse_filter = Control.MOUSE_FILTER_STOP
	shell.custom_minimum_size.x = 750
	shell.add_theme_stylebox_override("panel", FC.shell(false, Color.WHITE, 27))
	center.add_child(shell)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 15)
	shell.add_child(column)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 18)
	column.add_child(header)
	header.add_child(FC.heading(tr("UPGRADE_command_center_NAME"), 34))
	var spring := Control.new()
	spring.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spring)
	_command_close = FC.key("×", FC.WHITE, 33)
	_command_close.name = "CommandCloseButton"
	_command_close.custom_minimum_size = Vector2(56, 56)
	_command_close.accessibility_name = tr("UI_PLANET_BACK")
	Tooltip.bind_hover(_command_close, tr("UI_PLANET_BACK"))
	_command_close.pressed.connect(_close_command)
	header.add_child(_command_close)
	var description := FC.label(tr("UPGRADE_command_center_DESC"), 22, FC.SOFT)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(description)

	var readout := PanelContainer.new()
	readout.name = "CommandReadout"
	var glass := HUD.box(GLASS, 14, HUD.INK, 3)
	glass.set_content_margin_all(19)
	readout.add_theme_stylebox_override("panel", glass)
	column.add_child(readout)
	var metrics := HBoxContainer.new()
	metrics.add_theme_constant_override("separation", 12)
	readout.add_child(metrics)
	metrics.add_child(HUD.icon(HUD.symbol("caps"), Vector2(58, 58)))
	var metric_title := FC.label(tr("UI_SHIP_COMMAND_TITLE"), 25, HUD.CREAM)
	metric_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	metrics.add_child(metric_title)
	_command_effect = FC.label("", 43, HUD.MINT)
	_command_effect.name = "CommandEffect"
	metrics.add_child(_command_effect)

	_command_tier = FC.label("", 23)
	_command_tier.name = "CommandTier"
	column.add_child(_command_tier)
	var ladder := HBoxContainer.new()
	ladder.name = "CommandTiers"
	ladder.add_theme_constant_override("separation", 10)
	column.add_child(ladder)
	var definition := MODEL_DB.data("base_upgrade", COMMAND_UPGRADE_ID)
	var tiers: Array = definition.get("tiers", [])
	for i in tiers.size():
		var tile := PanelContainer.new()
		tile.name = "CommandTier_%d" % (i + 1)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ladder.add_child(tile)
		var tier_row := HBoxContainer.new()
		tier_row.add_theme_constant_override("separation", 8)
		tile.add_child(tier_row)
		var index := FC.label("T%d" % (i + 1), 21, FC.SOFT)
		index.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tier_row.add_child(index)
		tier_row.add_child(FC.label("+%d" % _tier_gold(tiers, i), 27))
		_tier_cards.append(tile)
	column.add_child(FC.rule(Color("#a29aa1")))

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 18)
	column.add_child(footer)
	var account := VBoxContainer.new()
	account.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	account.add_theme_constant_override("separation", 0)
	footer.add_child(account)
	account.add_child(FC.label(tr("UI_DISPATCH_BALANCE"), 18, FC.SOFT))
	_command_balance = FC.label("", 29)
	_command_balance.name = "CommandBalance"
	account.add_child(_command_balance)
	_command_shortfall = FC.label("", 20, Color("#91432f"))
	_command_shortfall.name = "CommandShortfall"
	account.add_child(_command_shortfall)
	var buy := FC.key("", FC.GOLD, 25)
	buy.name = "CommandBuyButton"
	buy.icon = HUD.symbol("caps")
	buy.add_theme_constant_override("icon_max_width", 33)
	buy.add_theme_constant_override("h_separation", 8)
	buy.custom_minimum_size = Vector2(238, 68)
	buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buy.pressed.connect(func() -> void:
		if MetaProgress.purchase_upgrade(COMMAND_UPGRADE_ID, definition):
			AudioManager.play_sfx("purchase")
	)
	footer.add_child(buy)
	_command_buy = buy
	_command_maxed = FC.label(tr("UI_HOME_UPGRADE_MAXED"), 28, Color("#23665c"))
	_command_maxed.name = "CommandMaxed"
	footer.add_child(_command_maxed)


func _open_command() -> void:
	_command_popup.show()
	_refresh_command()
	if _command_buy.visible and not _command_buy.disabled:
		_command_buy.grab_focus()
	else:
		_command_close.grab_focus()


func _close_command() -> void:
	AudioManager.play_sfx("ui_back")
	_command_popup.hide()
	_command_key.grab_focus()


func _on_visibility_changed() -> void:
	if is_instance_valid(_command_popup) and not is_visible_in_tree():
		_command_popup.hide()


func _unhandled_input(event: InputEvent) -> void:
	if not _command_popup.is_visible_in_tree():
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close_command()
	elif event is InputEventKey and event.pressed:
		# While the terminal is open, the bridge's staff shortcut stays behind it.
		get_viewport().set_input_as_handled()


func _on_caps_changed(_value: int) -> void:
	_refresh_command()


func _refresh_command() -> void:
	if not is_instance_valid(_command_buy):
		return
	var definition := MODEL_DB.data("base_upgrade", COMMAND_UPGRADE_ID)
	var tiers: Array = definition.get("tiers", [])
	var level := clampi(MetaProgress.get_upgrade_level(COMMAND_UPGRADE_ID), 0, tiers.size())
	var current := _tier_gold(tiers, level - 1)
	var maxed := level >= tiers.size()
	var cost := 0 if maxed else int(tiers[level].get("cost", 0))
	var need := maxi(0, cost - MetaProgress.caps)
	var had_focus := _command_buy.has_focus()
	_command_tier.text = tr("UI_DISPATCH_TIER").format({"now": level, "max": tiers.size()})
	_command_balance.text = "%d %s" % [MetaProgress.caps, tr("UI_SHIP_CURRENCY_CAPS")]
	_command_effect.text = "+%d" % current if maxed else "+%d → +%d" % [current, _tier_gold(tiers, level)]
	for i in _tier_cards.size():
		var face := FC.MINT if i < level else FC.WHITE
		var box := FC.plate(face, 10, 3 if i == level else 1, 11)
		box.border_color = FC.INK if i == level else FC.EDGE
		_tier_cards[i].add_theme_stylebox_override("panel", box)
	_command_buy.visible = not maxed
	_command_buy.disabled = maxed or not MetaProgress.can_purchase(COMMAND_UPGRADE_ID, definition)
	_command_maxed.visible = maxed
	_command_buy.text = "%s  ·  %d" % [tr("UI_DISPATCH_UPGRADE"), cost]
	_command_buy.accessibility_name = "%s · %s" % [tr("UI_DISPATCH_UPGRADE"), tr("UI_HOME_UPGRADE_COST").format({"n": cost})]
	_command_shortfall.visible = need > 0
	_command_shortfall.text = tr("UI_DISPATCH_SHORT").format({"n": need})
	var controls: Array[Control] = [_command_close]
	if not _command_buy.disabled:
		controls.append(_command_buy)
	FC.focus_loop(controls)
	if had_focus and _command_buy.disabled and _command_popup.is_visible_in_tree():
		_command_close.grab_focus()


## Starting pay granted at tier index i; the uninstalled console grants zero.
static func _tier_gold(tiers: Array, i: int) -> int:
	if i < 0 or i >= tiers.size():
		return 0
	var value = tiers[i].get("effect_value", {})
	return int(value.get("gold", 0)) if typeof(value) == TYPE_DICTIONARY else 0

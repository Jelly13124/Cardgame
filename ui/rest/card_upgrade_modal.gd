## In-run card-upgrade picker, laid out like Slay the Spire 2's deck upgrade
## screen (NDeckUpgradeSelectScreen + NUpgradePreview, read 2026-11-29):
##   * only the upgradeable cards, in a centred scroll grid below the top bar
##     (CardSelectCmd.FromDeckForUpgrade filters on IsUpgradable); a back button
##     at the bottom left with the "view upgrades" tickbox, and the prompt in a
##     dark box at the bottom centre;
##   * clicking a card highlights it and opens the comparison: a 78% black veil,
##     the card at the centre −280 px, its upgraded self at +280 px with the title
##     and every changed number in green, three gold arrows between them, cancel
##     at the bottom left and confirm at the bottom right.
## Nothing is selected when the screen opens; the upgrade is committed only by
## confirm. The deck mutation contract is unchanged (RunManager.upgrade_card).
## No `class_name` by project convention.
extends Control

const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const CARD_FACTORY_SCENE = preload("uid://diap3gdfbqvjv")  # res://ui/battle/card_framework_adapters/my_card_factory.tscn
const CARD_UPGRADE = preload("uid://d2e2bfj6oa3yp")  # res://core/run/card_upgrade.gd
const RUN_TOP_BAR = preload("uid://dd4fkkrkiwgrj")  # res://ui/common/run_top_bar.gd

signal upgraded
signal cancelled

const TOP_BAR_CLEARANCE := RUN_TOP_BAR.BAR_HEIGHT
const CARD_SIZE := Vector2(208, 286)
const GRID_SLOT_SIZE := Vector2(216, 294)
const GRID_COLUMNS := 5
const GRID_HOVER_SCALE := 1.06
## Space a hovered card (1.06 plus its silhouette outline) needs beyond its slot.
const GRID_HOVER_ROOM := 24
## STS2 preview cards are 300×422; ours are 208×286, so 1.44 lands on that size.
const PREVIEW_CARD_SCALE := 1.44
const PREVIEW_FRAME_SIZE := Vector2(300, 412)
const PREVIEW_HALF_GAP := 280.0
const PREVIEW_VEIL := Color(0, 0, 0, 0.78)
const ARROW_PATH := "res://run_system/assets/images/ui_v2/icons/upgrade_arrow.png"
const ARROW_SIZE := Vector2(64, 64)
const ARROW_SHADOW := Vector2(8, 8)

var _card_factory: Node
var _selected_slot: Control
var _selected_entry: Dictionary = {}
var _selected_info: Dictionary = {}
var _grid: GridContainer
var _scroll: ScrollContainer
var _preview_layer: Control
var _back_button: Button
var _confirm_button: Button
var _cancel_button: Button
var _view_upgrades: CheckBox
## Reward inspection supplies a model before mounting and has only a Back action.
var offer_to_inspect: Dictionary = {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	_fit_to_viewport()
	get_viewport().size_changed.connect(_fit_to_viewport)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_card_factory = CARD_FACTORY_SCENE.instantiate()
	add_child(_card_factory)
	_card_factory.card_size = CARD_SIZE
	if offer_to_inspect.is_empty():
		_build()
	else:
		_build_preview_layer()
		_rebuild_preview()
		_preview_layer.visible = true
		var stage: Control = _preview_layer.get_node("PreviewStage")
		stage.scale = Vector2.ONE * 1.3
		_cancel_button.grab_focus()


func _fit_to_viewport() -> void:
	position = Vector2.ZERO
	size = get_viewport_rect().size


func _build() -> void:
	var bg := ColorRect.new()
	bg.name = "UpgradeBackdrop"
	bg.color = Color(0.018, 0.026, 0.032, 0.985)
	bg.anchor_right = 1.0
	bg.anchor_bottom = 1.0
	bg.offset_top = RUN_TOP_BAR.PAGE_ART_TOP
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)

	# The upgradeable cards: a centred grid that scrolls under the top bar.
	_scroll = ScrollContainer.new()
	_scroll.name = "DeckScroll"
	_scroll.anchor_right = 1.0
	_scroll.anchor_bottom = 1.0
	_scroll.offset_left = 60.0
	_scroll.offset_top = TOP_BAR_CLEARANCE
	_scroll.offset_right = -60.0
	_scroll.offset_bottom = -100.0
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)

	# Headroom inside the clip, so a hovered card's growth and outline stay whole.
	var pad := MarginContainer.new()
	pad.name = "DeckPad"
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_top", GRID_HOVER_ROOM)
	pad.add_theme_constant_override("margin_bottom", GRID_HOVER_ROOM)
	_scroll.add_child(pad)

	var center := CenterContainer.new()
	center.name = "DeckCenter"
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_child(center)

	_grid = GridContainer.new()
	_grid.name = "CardGrid"
	_grid.columns = GRID_COLUMNS
	_grid.add_theme_constant_override("h_separation", 36)
	_grid.add_theme_constant_override("v_separation", 30)
	center.add_child(_grid)
	for entry in RunManager.player_deck:
		if typeof(entry) != TYPE_DICTIONARY or str(entry.get("card_id", "")) == "":
			continue
		if bool(entry.get("upgraded", false)):
			continue
		var slot := _make_card_slot(entry)
		if slot != null:
			_grid.add_child(slot)

	_build_bottom_controls()
	_build_preview_layer()


func _build_bottom_controls() -> void:
	_back_button = _action_button("BackButton", tr("UI_UPGRADE_MODAL_BACK"), "secondary")
	_back_button.anchor_top = 1.0
	_back_button.anchor_bottom = 1.0
	_back_button.offset_left = 40.0
	_back_button.offset_top = -92.0
	_back_button.offset_right = 220.0
	_back_button.offset_bottom = -32.0
	_back_button.pressed.connect(_cancel)
	add_child(_back_button)

	_view_upgrades = CheckBox.new()
	_view_upgrades.name = "ViewUpgrades"
	_view_upgrades.text = tr("UI_UPGRADE_MODAL_VIEW_UPGRADES")
	_view_upgrades.anchor_top = 1.0
	_view_upgrades.anchor_bottom = 1.0
	_view_upgrades.offset_left = 244.0
	_view_upgrades.offset_top = -86.0
	_view_upgrades.offset_right = 460.0
	_view_upgrades.offset_bottom = -38.0
	_view_upgrades.focus_mode = Control.FOCUS_NONE
	_view_upgrades.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_view_upgrades.add_theme_font_override("font", T.display_font(600))
	_view_upgrades.add_theme_font_size_override("font_size", 20)
	_view_upgrades.add_theme_color_override("font_color", T.GAME_TEXT)
	_view_upgrades.add_theme_color_override("font_hover_color", T.GAME_TEXT_GOLD)
	_view_upgrades.add_theme_color_override("font_pressed_color", T.GAME_TEXT)
	_view_upgrades.add_theme_color_override("font_hover_pressed_color", T.GAME_TEXT_GOLD)
	T.apply_checkbox_theme(_view_upgrades)
	_view_upgrades.toggled.connect(_on_view_upgrades_toggled)
	add_child(_view_upgrades)

	# STS2 BottomText: a dark box with the cream prompt (24, shadow 3,2).
	var box := PanelContainer.new()
	box.name = "UpgradeHintBox"
	box.anchor_left = 0.5
	box.anchor_right = 0.5
	box.anchor_top = 1.0
	box.anchor_bottom = 1.0
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	box.offset_top = -86.0
	box.offset_bottom = -38.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.75)
	style.set_corner_radius_all(6)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	box.add_theme_stylebox_override("panel", style)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	var hint := Label.new()
	hint.name = "UpgradeHint"
	hint.text = tr("UI_UPGRADE_MODAL_HINT")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.add_theme_font_override("font", T.display_font(600))
	hint.add_theme_font_size_override("font_size", 24)
	hint.add_theme_color_override("font_color", T.GAME_TEXT)
	hint.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.25))
	hint.add_theme_constant_override("shadow_offset_x", 3)
	hint.add_theme_constant_override("shadow_offset_y", 2)
	box.add_child(hint)


func _action_button(node_name: String, text: String, role: String) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", T.display_font(700))
	button.add_theme_font_size_override("font_size", 24)
	T.apply_action_button(button, role)
	return button


func _make_card_slot(entry: Dictionary) -> Control:
	var card: Variant = _create_card(str(entry.get("card_id", "")), false)
	if not card:
		return null
	var base_info: Dictionary = card.card_info if "card_info" in card else {}
	if not CARD_UPGRADE.is_upgradeable(base_info):
		card.free()  # never entered the tree
		return null

	var wrapper := Control.new()
	wrapper.name = "UpgradeSlot"
	wrapper.custom_minimum_size = GRID_SLOT_SIZE
	wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrapper.set_meta("entry", entry)
	wrapper.set_meta("base_info", base_info)
	wrapper.set_meta("card_node", card)

	card.can_be_interacted_with = false
	card.suppress_playable_glow = true
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.position = (GRID_SLOT_SIZE - CARD_SIZE) * 0.5
	card.pivot_offset = CARD_SIZE * 0.5
	wrapper.add_child(card)
	if card.highlight:
		card.highlight.anim_hide_instantly()

	var pick := Button.new()
	pick.name = "PickButton"
	pick.flat = true
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:  # bare-ok: Godot button theme state
		pick.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	pick.focus_mode = Control.FOCUS_NONE
	pick.set_anchors_preset(Control.PRESET_FULL_RECT)
	pick.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pick.pressed.connect(_select_slot.bind(wrapper))
	pick.mouse_entered.connect(_hover_slot.bind(wrapper, true))
	pick.mouse_exited.connect(_hover_slot.bind(wrapper, false))
	wrapper.add_child(pick)
	return wrapper


## STS2 scaleOnHover: the card grows a little; its own silhouette outline (the
## shape-hugging card highlight) shows only while hovered or selected.
func _hover_slot(wrapper: Control, on: bool) -> void:
	if wrapper == _selected_slot:
		return
	_set_slot_lit(wrapper, on)
	if on:
		AudioManager.play_sfx("ui_hover")


func _set_slot_lit(wrapper: Control, on: bool) -> void:
	var card = wrapper.get_meta("card_node", null)
	if not is_instance_valid(card):
		return
	if card.highlight:
		if on:
			card.highlight.anim_show()
		else:
			card.highlight.anim_hide_instantly()
	var tween: Tween = card.create_tween().set_ignore_time_scale(true)
	tween.tween_property(card, "scale", Vector2.ONE * (GRID_HOVER_SCALE if on else 1.0), 0.08 if on else 0.2) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _build_preview_layer() -> void:
	_preview_layer = Control.new()
	_preview_layer.name = "UpgradeComparison"
	_preview_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_preview_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview_layer.visible = false
	add_child(_preview_layer)

	var veil := ColorRect.new()
	veil.name = "PreviewVeil"
	veil.color = PREVIEW_VEIL
	veil.anchor_right = 1.0
	veil.anchor_bottom = 1.0
	veil.offset_top = RUN_TOP_BAR.PAGE_ART_TOP
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_preview_layer.add_child(veil)

	var stage := Control.new()
	stage.name = "PreviewStage"
	stage.anchor_left = 0.5
	stage.anchor_right = 0.5
	stage.anchor_top = 0.5
	stage.anchor_bottom = 0.5
	stage.offset_top = TOP_BAR_CLEARANCE * 0.5 - 30.0
	stage.offset_bottom = stage.offset_top
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview_layer.add_child(stage)
	if offer_to_inspect.is_empty() or CARD_UPGRADE.is_upgradeable(offer_to_inspect):
		_add_arrows(stage)

	_cancel_button = _action_button("PreviewCancelButton", tr("UI_UPGRADE_MODAL_CANCEL"), "secondary")
	_cancel_button.anchor_top = 1.0
	_cancel_button.anchor_bottom = 1.0
	_cancel_button.offset_left = 40.0
	_cancel_button.offset_top = -92.0
	_cancel_button.offset_right = 220.0
	_cancel_button.offset_bottom = -32.0
	_preview_layer.add_child(_cancel_button)
	if not offer_to_inspect.is_empty():
		_cancel_button.text = tr("UI_UPGRADE_MODAL_BACK")
		_cancel_button.focus_mode = Control.FOCUS_ALL
		for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
			_cancel_button.set_focus_neighbor(side, NodePath("."))
		_cancel_button.focus_next = NodePath(".")
		_cancel_button.focus_previous = NodePath(".")
		_cancel_button.pressed.connect(_cancel)
		return
	_cancel_button.pressed.connect(_close_preview)

	_confirm_button = _action_button("ConfirmButton", tr("UI_UPGRADE_MODAL_CONFIRM"), "primary")
	_confirm_button.anchor_left = 1.0
	_confirm_button.anchor_right = 1.0
	_confirm_button.anchor_top = 1.0
	_confirm_button.anchor_bottom = 1.0
	_confirm_button.offset_left = -260.0
	_confirm_button.offset_top = -96.0
	_confirm_button.offset_right = -40.0
	_confirm_button.offset_bottom = -28.0
	_confirm_button.disabled = true
	_confirm_button.pressed.connect(_confirm_upgrade)
	_preview_layer.add_child(_confirm_button)


## Three gold arrows in a row between the cards, each with a 25% black copy
## offset by (8, 8) behind it (upgrade_preview.tscn). The arrow is SVG source in
## tools/svg_icons/gen.py (upgrade_arrow).
func _add_arrows(stage: Control) -> void:
	var tex := load(ARROW_PATH) as Texture2D
	for shadow in [true, false]:
		var row := HBoxContainer.new()
		row.name = "ArrowShadow" if shadow else "Arrows"
		row.add_theme_constant_override("separation", 0)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.size = Vector2(ARROW_SIZE.x * 3, ARROW_SIZE.y)
		row.position = -row.size * 0.5 + (ARROW_SHADOW if shadow else Vector2.ZERO)
		if shadow:
			row.modulate = Color(0, 0, 0, 0.25)
		for i in 3:
			var arrow := TextureRect.new()
			arrow.texture = tex
			arrow.custom_minimum_size = ARROW_SIZE
			arrow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			arrow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(arrow)
		stage.add_child(row)


func _select_slot(wrapper: Control) -> void:
	if _preview_layer.visible or not is_instance_valid(wrapper):
		return
	_selected_slot = wrapper
	_selected_entry = wrapper.get_meta("entry", {})
	_selected_info = wrapper.get_meta("base_info", {})
	if _selected_info.is_empty():
		_selected_slot = null
		_selected_entry = {}
		return
	_set_slot_lit(wrapper, true)
	AudioManager.play_sfx("ui_click")
	_confirm_button.disabled = false
	_back_button.disabled = true
	_rebuild_preview()
	_preview_layer.visible = true
	_preview_layer.modulate.a = 0.0
	var tween := _preview_layer.create_tween().set_ignore_time_scale(true)
	tween.tween_property(_preview_layer, "modulate:a", 1.0, 0.15)


func _rebuild_preview() -> void:
	var stage := _preview_layer.get_node("PreviewStage") as Control
	for old in stage.get_children():
		if old.name.begins_with("UpgradePreviewFrame"):
			stage.remove_child(old)
			old.queue_free()
	var compare := offer_to_inspect.is_empty() or CARD_UPGRADE.is_upgradeable(offer_to_inspect)
	var card_id := str(_selected_entry.get("card_id", offer_to_inspect.get("id", "")))
	for upgraded_side in ([false, true] if compare else [false]):
		var frame := _make_preview_card(card_id, upgraded_side)
		var x := (PREVIEW_HALF_GAP if upgraded_side else -PREVIEW_HALF_GAP) if compare else 0.0
		frame.position = Vector2(x, 0) - PREVIEW_FRAME_SIZE * 0.5
		frame.pivot_offset = PREVIEW_FRAME_SIZE * 0.5
		stage.add_child(frame)
		if upgraded_side:
			frame.scale = Vector2.ONE * 0.92
			var pop := frame.create_tween().set_ignore_time_scale(true)
			pop.tween_property(frame, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## One side of the comparison: just the card at preview scale. STS2 builds these
## with scaleOnHover off and no frame, so nothing reacts to the mouse here.
func _make_preview_card(card_id: String, upgrade_preview: bool) -> Control:
	var holder := Control.new()
	holder.name = "UpgradePreviewFrameUpgraded" if upgrade_preview else "UpgradePreviewFrameBase"
	holder.custom_minimum_size = PREVIEW_FRAME_SIZE
	holder.size = PREVIEW_FRAME_SIZE
	holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var card: Variant = _create_card(card_id, upgrade_preview)
	if card:
		card.can_be_interacted_with = false
		card.suppress_playable_glow = true
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.position = Vector2.ZERO
		card.pivot_offset = Vector2.ZERO
		card.scale = Vector2.ONE * PREVIEW_CARD_SCALE
		holder.add_child(card)
		if card.highlight:
			card.highlight.anim_hide_instantly()
	return holder


func _create_card(card_id: String, upgrade_preview: bool) -> Variant:
	var card: Variant = _card_factory.create_card(card_id, null)
	if not card:
		return null
	if card.get_parent():
		card.get_parent().remove_child(card)
	if upgrade_preview and "card_info" in card:
		# play_card builds dynamic descriptions through get_tree(); keep the card in
		# this live modal while applying its preview data, then hand it to the holder.
		add_child(card)
		var base_info: Dictionary = card.card_info.duplicate(true)
		card.set_card_data(CARD_UPGRADE.resolve(base_info))
		card.show_upgrade_preview(base_info)
		remove_child(card)
	return card


func _close_preview() -> void:
	if is_instance_valid(_selected_slot):
		_set_slot_lit(_selected_slot, false)
	_selected_slot = null
	_selected_entry = {}
	_selected_info = {}
	_confirm_button.disabled = true
	_back_button.disabled = false
	_preview_layer.visible = false
	AudioManager.play_sfx("ui_back")


func _on_view_upgrades_toggled(enabled: bool) -> void:
	for wrapper in _grid.get_children():
		var card = wrapper.get_meta("card_node", null)
		var base_info: Dictionary = wrapper.get_meta("base_info", {})
		if not is_instance_valid(card) or base_info.is_empty():
			continue
		card.set_card_data(CARD_UPGRADE.resolve(base_info) if enabled else base_info)
		if enabled:
			card.show_upgrade_preview(base_info)


func _confirm_upgrade() -> void:
	if _selected_entry.is_empty() or _selected_info.is_empty():
		return
	RunManager.upgrade_card(_selected_entry)
	AudioManager.play_sfx("ui_click")
	upgraded.emit()
	queue_free()


func _cancel() -> void:
	cancelled.emit()
	queue_free()


func _input(event: InputEvent) -> void:
	if not offer_to_inspect.is_empty():
		var secondary: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed
		var controller_back: bool = event is InputEventJoypadButton and event.button_index == JOY_BUTTON_B and event.pressed
		if secondary or controller_back or event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			_cancel()
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _preview_layer.visible:
			_close_preview()
		else:
			_cancel()

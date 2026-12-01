extends Control

## The act map screen: the whole act as a scrollable node map
## (ui/map/node_map_view.gd) under the shared top bar. The map is run data
## (core/run/map_generator.gd, walked with core/run/map_travel.gd); this screen
## shows it, moves the player when a node is chosen and opens its room.

const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const NODE_MAP_VIEW = preload("uid://lrkaemmv8tjv")  # res://ui/map/node_map_view.gd
const CHARACTER_WINDOW = preload("uid://ba0f3y5ua1p6o")  # res://ui/windows/character_window.gd
const RUN_DECK_VIEWER_MODAL = preload("uid://jvxfh15gtinx")  # res://ui/common/run_deck_viewer_modal.gd
const CARD_UPGRADE_MODAL = preload("uid://gq5b8t1mbeti")  # res://ui/rest/card_upgrade_modal.gd
const RUN_TOP_BAR = preload("uid://dd4fkkrkiwgrj")  # res://ui/common/run_top_bar.gd
const SETTINGS_PANEL_SCRIPT = preload("uid://ledls51ku43w")  # res://ui/menus/settings_panel.gd
const PAUSE_PANEL = preload("uid://dggg8eoy0notq")  # res://ui/menus/pause_panel.gd
const EVENT_ROOM_SCRIPT = preload("uid://cyvheo458ghoj")  # res://ui/events/event_room.gd
const T_THEME = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const BATTLE_PACKED = preload("uid://dnhj5pp3c1v2l")  # res://ui/battle/battle_screen.tscn
const SHOP_PACKED = preload("uid://dr8unxxfi0w51")  # res://ui/shop/merchant_room.tscn
const ROOMS = preload("uid://cxmgdj3654rrj")  # res://core/run/rooms.gd
const ROOM_HISTORY = preload("uid://dncq1rmh5svt4")  # res://core/run/room_history.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd
const MAP_BACKGROUND_PATH = "res://run_system/assets/images/map/wasteland_route_map_pixel_bg.png"
const REST_SITE_BACKGROUND_PATH = "res://run_system/assets/images/ui_v2/rest/rest_background.png"
const REST_HEAL_ART_PATH = "res://run_system/assets/images/ui_v2/rest/choice_rest.png"
const REST_UPGRADE_ART_PATH = "res://run_system/assets/images/ui_v2/rest/choice_forge.png"
const REST_CHOICE_OUTLINE_PATH = "res://run_system/assets/images/ui_v2/rest/choice_outline.png"
## Choice cards are drawn at 512x340 and shown at 3/4 size beside Bill, with
## the title and detail on the dark night ground below each card.
const REST_CARD_SIZE := Vector2(384, 255)
const REST_COPY_HEIGHT := 96.0
const REST_OPTION_SOURCE_SIZE := Vector2(256, 169)

const POP_SECONDS := 0.2
const ENTER_DELAY_SECONDS := 0.3

var rm: Node
var map_background_tex: Texture2D
var _relic_choice_layer: CanvasLayer
var _relic_choice_box: VBoxContainer
var _is_relic_choice_open: bool = false
## When the active relic-choice modal is a clip-upgrade pick (the Act 2+ opener),
## maps each offered relic id → the clip it REPLACES ("" = pure add / second clip).
var _upgrade_replaces: Dictionary = {}
## Re-entrancy guard for _choose: set before the choose motion, released by the
## room once it resolves (or torn down by the scene change). A second choice
## while it is set is ignored, so one floor never opens two rooms.
var _node_click_pending: bool = false
## When true, this map is a read-only PEEK overlay shown over an active battle:
## no node travel, no checkpoint save, no music swap — plus a "back to battle" button.
var peek_mode: bool = false
var _map_view: Control


func _ready() -> void:
	if not peek_mode:
		AudioManager.play_music("map")
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	map_background_tex = _load_texture(MAP_BACKGROUND_PATH)

	# RunManager is a registered autoload (project.godot) — always available.
	rm = RunManager

	if rm.map_data.is_empty():
		rm.generate_map()

	_build_map_view()
	_build_relic_choice_layer()
	_build_top_bar()

	# Act-transition toast: only when the map scene loads on a freshly generated
	# act > 1 (advance_act cleared the walk + node selection). Act 1's first map
	# is excluded by the act>1 guard.
	if rm.current_act > 1 and rm.current_node_id == "" and rm.visited_node_ids.is_empty():
		_show_popup(tr("UI_MAP_ENTER_ACT").format({"n": rm.current_act}))

	# In-run checkpoint: the map is the only non-battle save point. Reached on a
	# fresh run, after every battle, and on resume — so the save always reflects
	# "at the map, about to pick the next node."
	if rm.is_run_active and not peek_mode:
		rm.save_run()
		# A run saved inside an event reopens it (finished events show only
		# the proceed option, so nothing pays out twice).
		if str(rm.state.current_event.get("node_id", "")) == rm.current_node_id and rm.current_node_id != "":
			var resumed = rm.resume_event()
			if resumed != null:
				_node_click_pending = true
				_open_event_room(resumed)

	if peek_mode:
		_build_peek_close_button()


## "Back to battle" button shown only in peek mode — frees this map overlay (its
## parent CanvasLayer), returning to the untouched BattleScene underneath.
func _build_peek_close_button() -> void:
	var layer := CanvasLayer.new()
	layer.name = "PeekClose"
	layer.layer = 100
	add_child(layer)
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(holder)
	var btn := Button.new()
	btn.text = tr("UI_MAP_BACK_TO_BATTLE")
	btn.add_theme_font_size_override("font_size", 22)
	btn.custom_minimum_size = Vector2(240, 50)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.set_anchors_preset(Control.PRESET_CENTER_TOP)
	btn.position = Vector2(-120, 14)
	btn.pressed.connect(
		func() -> void:
			AudioManager.play_sfx("ui_click")
			get_parent().queue_free()
	)
	holder.add_child(btn)


func _load_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	if FileAccess.file_exists(path):
		var image := Image.load_from_file(path)
		if image:
			return ImageTexture.create_from_image(image)
	push_warning("MapScene: missing texture '%s'" % path)
	return null


## The act map under the top bar (ui/map/node_map_view.gd); the old route-map
## art stays as its background until the parchment arrives.
func _build_map_view() -> void:
	_map_view = NODE_MAP_VIEW.new()
	_map_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_view.offset_top = RUN_TOP_BAR.PAGE_ART_TOP
	_map_view.fallback_background = map_background_tex
	add_child(_map_view)
	_map_view.node_chosen.connect(_choose)
	_map_view.inspect_visit.connect(_show_visit)
	_refresh_map_view()


func _refresh_map_view() -> void:
	var visited: Array = Array(rm.visited_node_ids)
	_map_view.setup(rm.map_data, rm.current_node_id, visited, not peek_mode)


func _show_visit(node_id: String) -> void:
	if _node_click_pending or _is_page_open() or _is_relic_choice_open or get_node_or_null("PauseLayer"):
		return
	var node: Dictionary = rm.get_node_by_id(node_id)
	var visit := ROOM_HISTORY.visit(rm.state, node_id)
	var lines := PackedStringArray([tr("UI_VISIT_HEADING").format({
		"floor": int(node.floor), "room": tr("UI_MAP_LEGEND_%s" % str(node.type).to_upper())
	})])
	if visit.is_empty():
		lines.append(tr("UI_VISIT_UNRECORDED"))
	else:
		lines.append(tr("UI_VISIT_HP").format({"before": int(visit.hp_in), "after": int(visit.hp_out)}))
		for item in visit.items:
			lines.append("%+d  %s" % [int(item.delta), _visit_item_name(str(item.kind), str(item.id))])
	var button: Control = _map_view.node_button(node_id)
	Tooltip.show("\n".join(lines), button.global_position + Vector2(button.size.x / 2.0, 0), button.get_instance_id())


func _visit_item_name(kind: String, id: String) -> String:
	if kind == "currency":
		return tr("UI_SHIP_CURRENCY_CAPS" if id == "gold" else "UI_SHIP_CURRENCY_SCRAP")
	var keys := {"card": "CARD_%s_TITLE", "upgrade": "CARD_%s_TITLE", "equipment": "EQUIP_%s_NAME", "relic": "RELIC_%s_TITLE", "tool": "TOOL_%s_TITLE"}
	var item_name := Settings.t(keys[kind] % MODEL_ID.key_entry(id), MODEL_ID.entry_of(id).capitalize())
	return tr("UI_VISIT_UPGRADE").format({"card": item_name}) if kind == "upgrade" else item_name


func _input(event: InputEvent) -> void:
	# `i` toggles the character window (full editable version on the map).
	# Handled before the modal guard so it can also close itself; won't stack on
	# top of another full-screen page.
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_I:
		if _is_character_window_open() or not _is_page_open():
			_open_character_window()
		return

	# ESC → unified pause panel (settings / how-to / abandon / quit), unless a full
	# page (equipment, a modal, etc.) is already open and owns the ESC.
	if (
		event.is_action_pressed("ui_cancel")
		and not _is_page_open()
		and not get_node_or_null("PauseLayer")
	):
		_open_pause()
		get_viewport().set_input_as_handled()
		return


## True while a page sits over the map: a floating window (character window on
## WindowLayer) or the full-screen run-deck viewer. Choices are refused while
## one is open, so nothing behind it is chosen by mistake (the 误触 bug).
func _is_page_open() -> bool:
	var wl = get_node_or_null("WindowLayer")
	return (wl != null and wl.has_windows()) or get_node_or_null("RunDeckViewerModal") != null


func _is_character_window_open() -> bool:
	var wl = get_node_or_null("WindowLayer")
	return wl != null and wl.get_node_or_null("CharacterWindow") != null


## Choose the map node `node_id`: travel there, pop the node, then open the
## room. Ignored in a peek, while another choice resolves, or under an open page
## or modal.
func _choose(node_id: String) -> void:
	if peek_mode or _node_click_pending or _is_relic_choice_open or _is_page_open():
		return
	var node: Dictionary = rm.get_node_by_id(node_id)
	if node.is_empty():
		return
	_node_click_pending = true
	if not rm.enter_map_node(node_id)["ok"]:
		_node_click_pending = false
		return
	AudioManager.play_sfx("ui_click")
	var button: Control = _map_view.node_button(node_id)
	if button != null:
		var pop := create_tween()
		pop.tween_property(button, "scale", Vector2.ONE * 1.25, POP_SECONDS * 0.5)
		pop.tween_property(button, "scale", Vector2.ONE, POP_SECONDS * 0.5)
	await get_tree().create_timer(ENTER_DELAY_SECONDS).timeout
	_refresh_map_view()
	_enter_room(node)


## Opens the room of the node just entered.
func _enter_room(node: Dictionary) -> void:
	# Each branch is responsible for releasing _node_click_pending when its
	# work is done:
	#   - scene-change branches don't need to release (scene tears down)
	#   - modal-opening branches release in their CLOSE callbacks
	#   - popup-only branches release synchronously below
	match node.type:
		"relic":
			# The hero's start-relic node (core/run/rooms.gd): a fixed starting pair,
			# an upgrade of the held one in later acts, or a random pick.
			var offer: Dictionary = ROOMS.start_relic_offer(str(rm.current_hero_id), int(rm.current_act))
			match str(offer["kind"]):
				"choice":
					var pair: Array[String] = []
					pair.assign(offer["relics"])
					_open_relic_choice(tr("UI_MAP_CHOOSE_STARTING_RELIC"), "starting", pair)
				"upgrade":
					_open_clip_upgrade_choice(offer["relics"], offer["replaces"])
				_:
					var title := "UI_MAP_CHOOSE_STARTING_RELIC" if offer["source"] == "starting" else "UI_MAP_CHOOSE_A_RELIC"
					_open_relic_choice(tr(title), str(offer["source"]))
		"enemy", "elite", "boss":
			rm.current_encounter = rm.select_encounter(node.type, int(node.floor))
			rm.last_battle_node_type = node.type
			SceneTransition.change_to_packed(BATTLE_PACKED)
		"rest":
			_open_rest_choice()
		"merchant":
			SceneTransition.change_to_packed(SHOP_PACKED)
		"treasure":
			# Treasure is always a 3-choose-1 relic pick. _open_relic_choice handles
			# the empty-pool fallback (gold) and manages the click guard.
			_open_relic_choice(tr("UI_MAP_CHOOSE_A_RELIC"), "treasure")
		"unknown":
			_open_event_node(int(node.floor))
		_:
			# Defense-in-depth: an unrecognized node type must still release the
			# click guard, or the whole map locks up (the stuck-guard class of bug).
			push_warning("map: unhandled node type '%s'" % str(node.type))
			_node_click_pending = false


## "?" map node — deal the act's next event (saved before the room opens, so a
## reload reopens it). With no event left, roll the `?` table instead; that
## fallback releases the click guard on its own paths.
func _open_event_node(floor_idx: int) -> void:
	var model = rm.enter_event(rm.current_node_id)
	if model == null:
		_resolve_unknown_node(floor_idx)
		return
	_open_event_room(model)


## Show `model` in the event room above the map. The click guard is released
## by the room's `resolved` callback.
func _open_event_room(model) -> void:
	var layer := CanvasLayer.new()
	layer.name = "EventRoomLayer"
	layer.layer = 120
	add_child(layer)

	var room = EVENT_ROOM_SCRIPT.new()
	room.model = model
	room.resolved.connect(
		func():
			_node_click_pending = false  # release click guard so next node is clickable
			layer.queue_free()
			queue_redraw()
	)
	layer.add_child(room)


## "?" map node with no event left: the run layer rolls the outcome
## (core/run/rooms.gd) and applies it; this shows it.
func _resolve_unknown_node(floor_idx: int) -> void:
	var outcome: Dictionary = ROOMS.resolve_unknown()
	var amount := int(outcome["amount"])
	match str(outcome["kind"]):
		"fight":
			rm.current_encounter = rm.select_encounter("enemy", floor_idx)
			rm.last_battle_node_type = "enemy"
			SceneTransition.change_to_packed(BATTLE_PACKED)
			return  # scene change tears down — no click guard to release
		"gold":
			_show_popup(tr("UI_MAP_SCAVENGED_GOLD").format({"n": amount}))
		"scrap":
			_show_popup(tr("UI_MAP_SCRAP_DROP").format({"n": amount}))
		"heal":
			_show_popup(tr("UI_MAP_SCRAP_MEDKIT_HEAL").format({"n": amount}))
		"equipment":
			_grant_treasure_equipment()  # releases the click guard itself
			return
		"cache_empty":
			_show_popup(tr("UI_MAP_CACHE_EMPTY_GOLD").format({"n": amount}))
		"cache":
			# The relic pick releases the click guard when the player chooses.
			_open_relic_choice(tr("UI_MAP_CACHE_PRIED_OPEN").format({"n": amount}), "treasure")
			return
	_node_click_pending = false


## Brief on-map toast for node outcomes that have no other obvious result
## (?-room scavenge/heal/cache, treasure equipment grant, "nothing remains").
## The earlier popup-strip turned this into a no-op, which silently dropped the
## ONLY feedback for those outcomes — they read as dead clicks. Restored, but
## restrained: small, top-of-screen, fast auto-fade (not the old center banner).
func _show_popup(text: String) -> void:
	if text.is_empty():
		return
	var layer := CanvasLayer.new()
	layer.layer = 90
	add_child(layer)
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color(1, 0.95, 0.8))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	label.add_theme_constant_override("outline_size", 6)
	label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	label.offset_top = 96
	layer.add_child(label)
	var tween := create_tween()
	tween.tween_interval(1.4)
	tween.tween_property(label, "modulate:a", 0.0, 0.6)
	tween.tween_callback(layer.queue_free)


func _build_relic_choice_layer() -> void:
	_relic_choice_layer = CanvasLayer.new()
	_relic_choice_layer.name = "RelicChoiceLayer"
	_relic_choice_layer.layer = 80
	_relic_choice_layer.visible = false
	add_child(_relic_choice_layer)

	var root = Control.new()
	root.name = "Root"
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_relic_choice_layer.add_child(root)

	var overlay = ColorRect.new()
	overlay.name = "Overlay"
	overlay.color = Color(0.0, 0.0, 0.0, 0.56)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(overlay)

	var center = CenterContainer.new()
	center.name = "Center"
	center.mouse_filter = Control.MOUSE_FILTER_PASS
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)

	var panel = PanelContainer.new()
	panel.name = "Panel"
	panel.custom_minimum_size = Vector2(720, 410)
	panel.add_theme_stylebox_override("panel", T.panel_textured("dark"))
	center.add_child(panel)

	_relic_choice_box = VBoxContainer.new()
	_relic_choice_box.name = "Choices"
	_relic_choice_box.add_theme_constant_override("separation", 14)
	panel.add_child(_relic_choice_box)


func _open_relic_choice(
	title: String, source_type: String, forced_choices: Array[String] = []
) -> void:
	if not rm:
		_node_click_pending = false
		return

	# Forced choices (e.g. Bill's fixed clip pair) bypass the random roll.
	var choices: Array[String] = (
		forced_choices if not forced_choices.is_empty() else rm.roll_relic_choices(3)
	)
	if choices.is_empty():
		if source_type == "treasure":
			var gold := ROOMS.treasure_empty_gold()
			RunManager.add_gold(gold)
			_show_popup(tr("UI_MAP_NO_RELICS_FOUND_GOLD").format({"n": gold}))
		else:
			_show_popup(tr("UI_MAP_NO_RELICS_REMAIN"))
		_node_click_pending = false
		return

	for child in _relic_choice_box.get_children():
		child.queue_free()

	var title_label = Label.new()
	title_label.text = title
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_paper_title(title_label)
	_relic_choice_box.add_child(title_label)

	var hint = Label.new()
	hint.text = tr("UI_MAP_RELIC_PICK_HINT")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 20)
	hint.add_theme_color_override("font_color", T.PANEL_INK_SOFT)
	_relic_choice_box.add_child(hint)

	# Lay the choices out side-by-side (left-right), not stacked.
	var choices_row := HBoxContainer.new()
	choices_row.alignment = BoxContainer.ALIGNMENT_CENTER
	choices_row.add_theme_constant_override("separation", 28)
	_relic_choice_box.add_child(choices_row)
	for relic_id in choices:
		choices_row.add_child(_make_relic_choice_button(relic_id, source_type))

	_is_relic_choice_open = true
	_relic_choice_layer.visible = true


## Later-act start node: upgrade the held start relic (an upgrade REPLACES the
## relic named in `replaces`) or take another start relic (pure add).
func _open_clip_upgrade_choice(choices: Array, replaces: Dictionary) -> void:
	if not rm:
		_node_click_pending = false
		return
	_upgrade_replaces = replaces.duplicate()

	for child in _relic_choice_box.get_children():
		child.queue_free()

	var title_label = Label.new()
	title_label.text = tr("UI_MAP_CHOOSE_CLIP_UPGRADE")
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_paper_title(title_label)
	_relic_choice_box.add_child(title_label)

	var hint = Label.new()
	hint.text = tr("UI_MAP_CLIP_UPGRADE_HINT")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 20)
	hint.add_theme_color_override("font_color", T.PANEL_INK_SOFT)
	_relic_choice_box.add_child(hint)

	var choices_row := HBoxContainer.new()
	choices_row.alignment = BoxContainer.ALIGNMENT_CENTER
	choices_row.add_theme_constant_override("separation", 28)
	_relic_choice_box.add_child(choices_row)
	for relic_id in choices:
		choices_row.add_child(_make_relic_choice_button(relic_id, "upgrade"))

	_is_relic_choice_open = true
	_relic_choice_layer.visible = true


func _make_relic_choice_button(relic_id: String, source_type: String) -> Button:
	var data = rm.get_relic_data(relic_id)
	var title = Settings.t(
		"RELIC_%s_TITLE" % MODEL_ID.key_entry(relic_id), str(data.get("title", _humanize_id(relic_id)))
	)
	var description = Settings.t("RELIC_%s_DESC" % MODEL_ID.key_entry(relic_id), str(data.get("description", "")))

	var button = Button.new()
	button.custom_minimum_size = Vector2(300, 200)
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_stylebox_override("normal", T.button_textured("normal"))
	button.add_theme_stylebox_override("hover", T.button_textured("hover"))
	button.add_theme_stylebox_override("pressed", T.button_textured("pressed"))
	# Description shows on hover only — the card itself shows just the name.
	Tooltip.bind_hover(button, description)
	button.pressed.connect(_on_relic_choice_selected.bind(relic_id, source_type))

	var margin = MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	button.add_child(margin)

	# Vertical card: icon on top, name below.
	var col = VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 12)
	margin.add_child(col)

	var icon_path = str(data.get("icon", ""))
	var icon_texture = _load_texture(icon_path) if not icon_path.is_empty() else null
	var icon_slot := CenterContainer.new()
	icon_slot.custom_minimum_size = Vector2(0, 96)
	icon_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(icon_slot)
	if icon_texture:
		var icon = TextureRect.new()
		icon.custom_minimum_size = Vector2(88, 88)
		icon.texture = icon_texture
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		icon_slot.add_child(icon)
	else:
		var icon = Label.new()
		icon.custom_minimum_size = Vector2(88, 88)
		icon.text = title.substr(0, 1).to_upper()
		icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		icon.add_theme_font_size_override("font_size", 44)
		icon.add_theme_color_override("font_color", Color(0.35, 0.95, 1.0))
		icon_slot.add_child(icon)

	var title_text = Label.new()
	title_text.text = title
	title_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_text.add_theme_font_size_override("font_size", 22)
	title_text.add_theme_color_override("font_color", T.PANEL_INK)
	col.add_child(title_text)

	return button


## Relic popups sit on a cream paper panel: ink title, never the gold game text
## meant for dark surfaces (owner, 2026-11-29: the gold names were unreadable).
func _paper_title(label: Label) -> void:
	label.add_theme_font_size_override("font_size", 30)
	label.add_theme_color_override("font_color", T.PANEL_HEADER)


func _on_relic_choice_selected(relic_id: String, source_type: String) -> void:
	_is_relic_choice_open = false
	_node_click_pending = false  # release click guard so the next map node is clickable
	_relic_choice_layer.visible = false

	# Clip-upgrade picks may REPLACE the held base clip (swap to an upgraded variant),
	# or be a pure add (grab the other clip as a second exclusive relic).
	if source_type == "upgrade":
		var replaces := str(_upgrade_replaces.get(relic_id, ""))
		_upgrade_replaces = {}
		if replaces != "":
			rm.remove_relic(replaces)

	if rm.add_relic(relic_id):
		var data = rm.get_relic_data(relic_id)
		var relic_title = Settings.t(
			"RELIC_%s_TITLE" % MODEL_ID.key_entry(relic_id), str(data.get("title", _humanize_id(relic_id)))
		)
		_show_popup(tr("UI_MAP_GAINED_RELIC").format({"n": relic_title}))
	else:
		_show_popup(tr("UI_MAP_ALREADY_HAVE_RELIC"))
	queue_redraw()


func _humanize_id(value: String) -> String:
	return value.replace("_", " ").capitalize()


func _build_top_bar() -> void:
	var layer := CanvasLayer.new()
	layer.name = "TopBarLayer"
	layer.layer = RUN_TOP_BAR.CANVAS_LAYER
	add_child(layer)

	var bar := RUN_TOP_BAR.new()
	bar.hp_from_player = false
	bar.show_character_button = true
	bar.show_settings_button = true
	bar.deck_pressed.connect(_open_run_deck_viewer)
	bar.character_pressed.connect(_open_character_window)
	bar.settings_pressed.connect(_open_pause)
	layer.add_child(bar)


## Settings overlay (language / fullscreen / volume) — same pattern as the home
## base's _open_settings. Language change reloads the map scene (state lives in
## RunManager, so a reload is lossless).
## Open the unified pause panel (ESC + the top-bar gear). Settings / How-to / Abandon
## (mid-run) / Quit all live inside it.
func _open_pause() -> void:
	PAUSE_PANEL.open(self, RunManager.is_run_active)


func _on_save_and_quit() -> void:
	AudioManager.play_sfx("ui_back")
	if rm and rm.is_run_active:
		rm.save_run()
	SceneTransition.change_to("uid://dnjlmt1repvjw")  # res://ui/menus/main_menu.tscn


## Open the How-to-Play rules panel (loaded at runtime; no-op until it exists).
func _open_rules_panel() -> void:
	var path := "uid://35njcmwpab3t"  # res://ui/menus/rules_panel.gd
	if not ResourceLoader.exists(path):
		return
	var script = load(path)
	if script == null:
		return
	var layer := CanvasLayer.new()
	layer.name = "RulesLayer"
	layer.layer = 140
	add_child(layer)
	var panel = script.new()
	panel.tree_exited.connect(layer.queue_free)
	layer.add_child(panel)


## Toggle the floating character window (replaces the old fullscreen
## EquipmentPanel). It lives on WindowLayer (CanvasLayer 60) ABOVE the top bar
## (layer 50), so unlike the full-screen pages it needs no top-bar hiding.
func _open_character_window() -> void:
	CHARACTER_WINDOW.open_window(self, "map")


func _open_run_deck_viewer() -> void:
	var existing = get_node_or_null("RunDeckViewerModal")
	if existing:
		existing.queue_free()
		return
	var modal = RUN_DECK_VIEWER_MODAL.new()
	modal.name = "RunDeckViewerModal"
	add_child(modal)


## Treasure equipment drop: 70% uncommon / 30% rare. Drops straight into the
## backpack; if every cell is taken the item is left behind with a notice.
func _grant_treasure_equipment() -> void:
	var einst: Dictionary = ROOMS.treasure_equipment()
	var item_id = str(einst.get("base", ""))
	if item_id == "":
		_show_popup(tr("UI_MAP_CRATE_EMPTY"))
		_node_click_pending = false
		return
	var data = RunManager.get_equipment_data(item_id)
	var item_name = Settings.t("EQUIP_%s_NAME" % MODEL_ID.key_entry(item_id), str(data.get("name", item_id)))
	if RunManager.add_equip_to_backpack(einst):
		_show_popup(tr("UI_MAP_FOUND_EQUIPMENT").format({"n": item_name}))
	else:
		# Backpack full — gold/scrap/equipment all share the 20 cells now, so
		# there is no dedicated equip overflow. Leave the item behind.
		_show_popup(tr("UI_MAP_BACKPACK_FULL").format({"n": item_name}))
	_node_click_pending = false


func _open_rest_choice() -> void:
	var existing = get_node_or_null("RestChoiceModal")
	if existing:
		return

	var modal := Control.new()
	modal.name = "RestChoiceModal"
	modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(modal)

	var bg := TextureRect.new()
	bg.name = "RestSiteArt"
	if ResourceLoader.exists(REST_SITE_BACKGROUND_PATH):
		bg.texture = load(REST_SITE_BACKGROUND_PATH)
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.anchor_right = 1.0
	bg.anchor_bottom = 1.0
	bg.offset_top = RUN_TOP_BAR.PAGE_ART_TOP
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	modal.add_child(bg)

	var title := Label.new()
	title.text = tr("UI_MAP_REST_STOP")
	title.offset_left = 48.0
	title.offset_top = RUN_TOP_BAR.BAR_HEIGHT + 24.0
	title.offset_right = 320.0
	title.offset_bottom = RUN_TOP_BAR.BAR_HEIGHT + 74.0
	title.add_theme_font_override("font", T_THEME.display_font(700))
	title.offset_bottom = RUN_TOP_BAR.BAR_HEIGHT + 84.0
	# STS2 rest title: 36, outline 15.
	T_THEME.game_text(title, 36, T_THEME.GAME_TEXT, T_THEME.GAME_TEXT_OUTLINE, 15)
	modal.add_child(title)

	var heal_amount := mini(
		ROOMS.rest_heal_amount(rm.max_health), rm.max_health - rm.current_health
	)
	var heal_btn := _rest_option(
		Vector2(0.47, 0.28),
		"res://run_system/assets/images/ui_v2/icons/heart.png",
		tr("UI_MAP_LEGEND_REST"),
		tr("UI_ROUTE_HEAL").format({"n": heal_amount}) if heal_amount > 0 else tr("UI_ROUTE_HEAL_FULL"),
		REST_HEAL_ART_PATH
	)
	heal_btn.name = "HealChoice"
	heal_btn.pressed.connect(
		func():
			rm.modify_health(heal_amount)
			_show_popup(tr("UI_MAP_RESTED_HEAL").format({"n": heal_amount}))
			modal.queue_free()
			_node_click_pending = false
	)
	modal.add_child(heal_btn)

	var upgrade_btn := _rest_option(
		Vector2(0.70, 0.28),
		"icon_hammer",
		tr("UI_MAP_REST_UPGRADE_BTN"),
		tr("UI_UPGRADE_MODAL_HINT"),
		REST_UPGRADE_ART_PATH
	)
	upgrade_btn.name = "UpgradeChoice"
	upgrade_btn.pressed.connect(
		func():
			modal.queue_free()
			var picker := CARD_UPGRADE_MODAL.new()
			add_child(picker)
			picker.upgraded.connect(
				func():
					_show_popup(tr("UI_MAP_CARD_UPGRADED"))
					_node_click_pending = false,
				CONNECT_ONE_SHOT
			)
			picker.cancelled.connect(_open_rest_choice, CONNECT_ONE_SHOT)
	)
	modal.add_child(upgrade_btn)

	var leave_btn := Button.new()
	leave_btn.text = tr("UI_SHOP_LEAVE")
	leave_btn.anchor_left = 1.0
	leave_btn.anchor_right = 1.0
	leave_btn.anchor_top = 1.0
	leave_btn.anchor_bottom = 1.0
	leave_btn.offset_left = -286.0
	leave_btn.offset_top = -108.0
	leave_btn.offset_right = -48.0
	leave_btn.offset_bottom = -42.0
	leave_btn.focus_mode = Control.FOCUS_NONE
	leave_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	leave_btn.add_theme_font_override("font", T_THEME.display_font(700))
	leave_btn.add_theme_font_size_override("font_size", 22)
	T_THEME.apply_action_button(leave_btn, "primary")
	leave_btn.pressed.connect(
		func():
			modal.queue_free()
			_node_click_pending = false
	)
	modal.add_child(leave_btn)


func _rest_option(
	anchor: Vector2, icon_name: String, title_text: String, detail_text: String, art_path: String = ""
) -> Button:
	# `anchor` is the top centre of the card; the copy sits under the card.
	var button := Button.new()
	button.anchor_left = anchor.x
	button.anchor_top = anchor.y
	button.anchor_right = anchor.x
	button.anchor_bottom = anchor.y
	button.offset_left = -REST_CARD_SIZE.x * 0.5
	button.offset_right = REST_CARD_SIZE.x * 0.5
	button.offset_top = 0.0
	button.offset_bottom = REST_CARD_SIZE.y + REST_COPY_HEIGHT
	button.custom_minimum_size = Vector2(REST_CARD_SIZE.x, REST_CARD_SIZE.y + REST_COPY_HEIGHT)
	button.pivot_offset = Vector2(REST_CARD_SIZE.x * 0.5, REST_CARD_SIZE.y * 0.5)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "focus"]:  # bare-ok: theme state
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())

	var art := TextureRect.new()
	art.name = "RestChoiceArt"
	art.position = Vector2.ZERO
	art.size = REST_CARD_SIZE
	art.texture = _load_texture(art_path)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(art)

	# Rim-only outline (ui_v2), shown only while hovered.
	var outline := TextureRect.new()
	outline.name = "RestChoiceOutline"
	outline.position = Vector2.ZERO
	outline.size = REST_CARD_SIZE
	outline.texture = _load_texture(REST_CHOICE_OUTLINE_PATH)
	outline.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	outline.stretch_mode = TextureRect.STRETCH_SCALE
	outline.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outline.visible = false
	button.add_child(outline)

	var row := HBoxContainer.new()
	row.position = Vector2(8.0, REST_CARD_SIZE.y + 12.0)
	row.size = Vector2(REST_CARD_SIZE.x - 16.0, REST_COPY_HEIGHT - 12.0)
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(row)

	button.mouse_entered.connect(
		func():
			outline.visible = true
			var tween := button.create_tween()
			tween.set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)
			tween.tween_property(button, "scale", Vector2(1.04, 1.04), 0.06)
	)
	button.mouse_exited.connect(
		func():
			outline.visible = false
			var tween := button.create_tween()
			tween.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			tween.tween_property(button, "scale", Vector2.ONE, 0.6)
	)

	var icon := TextureRect.new()
	icon.name = "ChoiceIcon"
	icon.texture = (
		_load_texture(icon_name) if icon_name.begins_with("res://") else T_THEME.lightline_tex(icon_name)
	)
	icon.custom_minimum_size = Vector2(56, 56)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)

	var copy := VBoxContainer.new()
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(copy)

	var title := Label.new()
	title.text = title_text
	T_THEME.style_display(title, 28, 700)
	title.add_theme_color_override("font_color", T_THEME.UI_V2_CREAM)
	copy.add_child(title)

	var detail := Label.new()
	detail.name = "ChoiceDetail"
	detail.text = detail_text
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	T_THEME.style_display(detail, 20)
	detail.add_theme_color_override("font_color", Color("#d9c49a"))
	copy.add_child(detail)
	return button

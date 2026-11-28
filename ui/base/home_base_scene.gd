## Home base scene: the company ship (2026-11-26 sci-fi re-theme), the boot
## scene and the post-run return point. The ship top bar switches between five
## rooms (Medical bay · Company shop · Bridge · Workshop · Storage); the bridge
## is the home room. Rooms reuse the base screens: Medical bay = clinic screen,
## Company shop = market screen (BuildingOverlay in ship_mode), Workshop = forge
## windows, Storage = stash window. A locked room shows only the repair panel.
## The bridge's depart hotspot opens planet select (contract level, seed, land).
extends Control

const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const S = preload("uid://fkx0uegvv1ot")  # res://ui/common/theme/ship_theme.gd
const PAUSE_PANEL = preload("uid://dggg8eoy0notq")  # res://ui/menus/pause_panel.gd
const CHARACTER_WINDOW = preload("uid://ba0f3y5ua1p6o")  # res://ui/windows/character_window.gd
const STASH_WINDOW = preload("uid://cgyuqu543lioh")  # res://ui/windows/stash_window.gd
const BUILDING_SCREEN_BASE = preload("uid://wpvlhqpgylk7")  # res://ui/base/building_screen_base.gd
const SHIP_TOP_BAR = preload("uid://cvwhruhnmfg4c")  # res://ui/base/ship_top_bar.gd
const BRIDGE_ROOM = preload("uid://dxtsb1vqvcikv")  # res://ui/base/bridge_room.gd
const ROOM_REPAIR_PANEL = preload("uid://3derf6dly54y")  # res://ui/base/room_repair_panel.gd
const PLANET_SELECT = preload("uid://dhsgokhdn54ol")  # res://ui/base/planet_select.gd
const BUILDING_ACCENTS := {
	"forge": Color(0.92, 0.55, 0.32),
	"clinic": Color(0.46, 0.86, 0.78),
	"market": Color(0.95, 0.82, 0.40),
	"outpost": Color(0.62, 0.78, 0.96),
}
## Old forge backdrop, used only when the workshop painting is missing.
const FORGE_BACKDROP_PATH := "res://run_system/assets/images/buildings/forge_bg.png"
const BASE_HUD_ICON_DIR := "res://run_system/assets/images/home/base_hud/"
const MODEL_DB = preload("uid://8k42t37sefpw")  # res://core/content/model_db.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd
const CARD_DESCRIPTION = preload("uid://b4fkwjpel7452")  # res://core/content/card_description.gd
## Locked-gallery slot art: the same card back battle uses (play_card.gd).
const GALLERY_CARD_BACK := "res://battle_scene/assets/images/cards/ui/card_back.png"
const TOP_HUD_LAYER := 70
## Room screens sit above the bridge HUD; the ship bar sits above them and the
## floating windows (WindowLayer 130) but below modal popups (140+).
const BUILDING_OVERLAY_LAYER := 100
const SHIP_BAR_LAYER := 135
const ROOM_SLIDE_TIME := 0.28
## Layers a room may own; leaving the room slides these out and frees them.
const ROOM_LAYER_NAMES := ["BuildingOverlay", "LockedRoomLayer", "WindowLayer", "BoardRepairLayer"]

## The room on screen ("bridge" at boot and after every run).
var current_room := "bridge"
var _ship_bar: Control
var _bridge: Control
## The HUD root the completion toast and the Character / Gallery buttons use.
var _base_hud_root: Control = null
var _base_hud_layer: CanvasLayer = null
var _slide_tween: Tween = null
var _slide_finish: Callable = Callable()


## Ship skin (2026-11-27): while the base is in the tree, the shared UI kit draws
## its panels and buttons in the clean ship style (room screens, windows, pause).
func _enter_tree() -> void:
	T.kit_skin = "ship"


func _exit_tree() -> void:
	T.kit_skin = ""


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	AudioManager.play_music("home")
	# Roll today's bounty shelf on base entry (not just when the Outpost opens).
	MetaProgress.refresh_bounty_shelf_if_stale()
	_build()
	MetaProgress.bounty_completed.connect(_on_bounty_completed)


## `i` toggles the character window on the bridge; Esc on a room goes back to
## the bridge, Esc on the bridge opens pause. Overlays that own Esc (building
## screens, windows, planet select) handle it first.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_I:
		if _overlay_blocking() or current_room != "bridge":
			return
		get_viewport().set_input_as_handled()
		_open_character_window()
		return
	if not event.is_action_pressed("ui_cancel"):
		return
	if get_node_or_null("PauseLayer") != null or get_node_or_null(PLANET_SELECT.LAYER_NAME) != null:
		return
	if get_node_or_null("BuildingOverlay") != null:
		return  # the building screen's own _unhandled_input handles ESC first
	var board_repair := get_node_or_null("BoardRepairLayer")
	if board_repair != null:
		get_viewport().set_input_as_handled()
		AudioManager.play_sfx("ui_back")
		board_repair.queue_free()
		return
	var gallery_layer := get_node_or_null("CardGalleryLayer")
	if gallery_layer != null:
		get_viewport().set_input_as_handled()
		gallery_layer.queue_free()
		return
	if get_node_or_null("RulesLayer") != null:
		return
	get_viewport().set_input_as_handled()
	if current_room != "bridge":
		AudioManager.play_sfx("ui_back")
		select_room("bridge")
		return
	_open_pause()


## True while a full-page overlay / popup is up.
func _overlay_blocking() -> bool:
	return (
		get_node_or_null("PauseLayer") != null
		or get_node_or_null("BuildingOverlay") != null
		or get_node_or_null("RulesLayer") != null
		or get_node_or_null("CardGalleryLayer") != null
		or get_node_or_null("BoardRepairLayer") != null
		or get_node_or_null(PLANET_SELECT.LAYER_NAME) != null
	)


func _build() -> void:
	_bridge = BRIDGE_ROOM.new()
	add_child(_bridge)
	_bridge.depart_pressed.connect(_open_planet_select)
	_bridge.board_pressed.connect(_on_board_pressed)
	_bridge.character_pressed.connect(_open_character_window)
	_bridge.gallery_pressed.connect(_open_card_gallery)

	_base_hud_layer = CanvasLayer.new()
	_base_hud_layer.name = "BaseHudLayer"
	_base_hud_layer.layer = TOP_HUD_LAYER
	add_child(_base_hud_layer)
	var root := Control.new()
	root.name = "BaseHudRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_base_hud_layer.add_child(root)
	_base_hud_root = root

	var bar_layer := CanvasLayer.new()
	bar_layer.name = "ShipBarLayer"
	bar_layer.layer = SHIP_BAR_LAYER
	add_child(bar_layer)
	_ship_bar = SHIP_TOP_BAR.new()
	bar_layer.add_child(_ship_bar)
	_ship_bar.room_selected.connect(select_room)
	_ship_bar.settings_pressed.connect(_open_pause)
	_ship_bar.set_active_room(current_room)


# ---------------------------------------------------------------- rooms


func _room_index(room_id: String) -> int:
	return SHIP_TOP_BAR.ROOM_ORDER.find(room_id)


## Switch rooms with a horizontal slide (direction follows the tab order). A
## click during a slide snaps the running one to its end first, so the last
## click wins and no room is left half-open. Selecting the room already shown
## rebuilds it (used after a repair); the bridge is never rebuilt.
func select_room(room_id: String) -> void:
	if _room_index(room_id) < 0:
		return
	_finish_slide()
	if room_id == current_room and room_id == "bridge":
		return
	var direction := signf(float(_room_index(room_id) - _room_index(current_room)))
	if direction == 0.0:
		direction = 1.0
	var width := get_viewport_rect().size.x
	var outgoing := _detach_room()
	current_room = room_id
	_ship_bar.set_active_room(room_id)
	_base_hud_layer.visible = room_id == "bridge"
	var incoming := _enter_room(room_id)

	_slide_tween = create_tween().set_parallel(true)
	_slide_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for node in outgoing:
		_slide_node(node, 0.0, -direction * width)
	for node in incoming:
		_slide_node(node, direction * width, 0.0)
	_slide_finish = func() -> void:
		for node in outgoing:
			if not is_instance_valid(node):
				continue
			if node == _bridge:
				_bridge.visible = false
				_set_slide_x(_bridge, 0.0)
			else:
				node.queue_free()
		for node in incoming:
			if is_instance_valid(node):
				_set_slide_x(node, 0.0)
	_slide_tween.finished.connect(_finish_slide)


func _finish_slide() -> void:
	if _slide_tween != null and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = null
	if _slide_finish.is_valid():
		var finish := _slide_finish
		_slide_finish = Callable()
		finish.call()


func _set_slide_x(node: Node, x: float) -> void:
	if node is CanvasLayer:
		(node as CanvasLayer).offset.x = x
	elif node is Control:
		(node as Control).position.x = x


func _slide_node(node: Node, from_x: float, to_x: float) -> void:
	_set_slide_x(node, from_x)
	var prop := "offset:x" if node is CanvasLayer else "position:x"
	_slide_tween.tween_property(node, prop, to_x, ROOM_SLIDE_TIME)


## Take the current room's views out of the way (renamed so the next room can
## create fresh layers under the same names) and return them for the slide.
func _detach_room() -> Array:
	var out: Array = []
	if current_room == "bridge":
		out.append(_bridge)
	for layer_name in ROOM_LAYER_NAMES:
		var layer := get_node_or_null(layer_name)
		if layer != null:
			layer.name = "%sLeaving" % layer_name
			layer.set_meta("leaving", true)
			out.append(layer)
	return out


func _enter_room(room_id: String) -> Array:
	if room_id == "bridge":
		_bridge.visible = true
		_bridge.refresh()
		return [_bridge]
	var building := str(SHIP_TOP_BAR.ROOM_BUILDING.get(room_id, ""))
	if SHIP_TOP_BAR.is_room_locked(room_id):
		return [_open_locked_room(room_id, building)]
	match room_id:
		"medical", "shop":
			_open_building_screen(building)
		"workshop":
			_open_forge_windows()
		"storage":
			_open_storage_windows()
	var views: Array = []
	for layer_name in ROOM_LAYER_NAMES:
		var layer := get_node_or_null(layer_name)
		if layer != null:
			views.append(layer)
	return views


func _room_for_building(building_id: String) -> String:
	for room_id in SHIP_TOP_BAR.ROOM_BUILDING:
		if SHIP_TOP_BAR.ROOM_BUILDING[room_id] == building_id:
			return str(room_id)
	return ""


## A locked room: its painting in the dark plus the shared repair panel.
func _open_locked_room(room_id: String, building_id: String) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.name = "LockedRoomLayer"
	layer.layer = BUILDING_OVERLAY_LAYER
	add_child(layer)
	var bg := TextureRect.new()
	bg.name = "LockedRoomBackground"
	bg.texture = S.room_art(room_id)
	bg.modulate = Color(0.32, 0.34, 0.38)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	layer.add_child(_make_repair_center(room_id, building_id, func() -> void: select_room(room_id)))
	return layer


func _make_repair_center(room_id: String, building_id: String, on_repaired: Callable) -> Control:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.offset_top = S.BAR_HEIGHT
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel = ROOM_REPAIR_PANEL.new()
	panel.building_id = building_id
	panel.room_name = (
		tr("UI_SHIP_ROOM_%s" % room_id.to_upper()) if room_id != ""
		else tr("UI_BUILD_%s_NAME" % building_id.to_upper())
	)
	panel.repaired.connect(on_repaired)
	center.add_child(panel)
	return center


## Job board click: the Outpost screen over the bridge, or the repair panel
## while the Outpost is locked.
func _on_board_pressed() -> void:
	if MetaProgress.get_building_tier("outpost") >= 1:
		_open_building_screen("outpost")
		return
	if get_node_or_null("BoardRepairLayer") != null:
		return
	var layer := CanvasLayer.new()
	layer.name = "BoardRepairLayer"
	layer.layer = 140
	add_child(layer)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(
		func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				AudioManager.play_sfx("ui_back")
				layer.queue_free()
	)
	layer.add_child(dim)
	var on_repaired := func() -> void:
		layer.queue_free()
		_bridge.refresh()
		_open_building_screen("outpost")
	layer.add_child(_make_repair_center("", "outpost", on_repaired))


func _open_planet_select() -> void:
	PLANET_SELECT.open(self)


## Toast for a finished bounty (the board repaints itself on bounties_changed).
func _on_bounty_completed(bounty_id: String) -> void:
	var data: Dictionary = MetaProgress.get_bounty_data(bounty_id)
	var title := Settings.t("BOUNTY_%s_TITLE" % MODEL_ID.key_entry(bounty_id), str(data.get("title", bounty_id)))
	_show_home_toast(_home_text("悬赏完成:%s", "Bounty complete: %s") % title)


## Open a building's screen as a full-rect overlay (BuildingOverlay) in ship
## mode, under the ship bar. Closing it (Esc) returns a room to the bridge; the
## Outpost opens over the bridge and closing it only removes it. A locked
## building opens its own unlock row here; select_room shows the shared repair
## panel instead, so that route is only used by tests.
func _open_building_screen(building_id: String) -> void:
	if get_node_or_null("BuildingOverlay") != null:
		return
	var script_path := "res://ui/base/%s_screen.gd" % building_id  # path-ok: per-building screen by convention
	var screen = (
		load(script_path).new()
		if ResourceLoader.exists(script_path)
		else BUILDING_SCREEN_BASE.new()
	)
	var overlay_layer := CanvasLayer.new()
	overlay_layer.name = "BuildingOverlay"
	overlay_layer.layer = BUILDING_OVERLAY_LAYER
	add_child(overlay_layer)
	var room_id := _room_for_building(building_id)
	screen.building_id = building_id
	screen.accent = BUILDING_ACCENTS.get(building_id, Color(0.86, 0.78, 0.52))
	screen.ship_mode = true
	screen.room_id = room_id
	screen.room_background_path = ("%s%s.png" % [S.ROOM_ART_DIR, room_id]) if room_id != "" else ""
	screen.room_title = (
		tr("UI_SHIP_ROOM_%s" % room_id.to_upper()) if room_id != "" else tr("UI_SHIP_BOARD_TITLE")
	)
	screen.on_close = func() -> void:
		if room_id != "" and current_room == room_id and not overlay_layer.has_meta("leaving"):
			select_room("bridge")
		elif is_instance_valid(overlay_layer):
			overlay_layer.queue_free()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_layer.add_child(screen)


## A room backdrop inside the WindowLayer (workshop / storage), behind the
## floating windows; it eats clicks so the bridge underneath stays inert.
func _ensure_room_backdrop(wl: CanvasLayer, node_name: String, room_id: String, fallback: String) -> TextureRect:
	var backdrop := wl.get_node_or_null(node_name) as TextureRect
	if backdrop != null:
		return backdrop
	backdrop = TextureRect.new()
	backdrop.name = node_name
	var tex := S.room_art(room_id)
	if tex == null and fallback != "" and ResourceLoader.exists(fallback):
		tex = load(fallback)
	backdrop.texture = tex
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	var lit := 1.0 - S.ROOM_VEIL
	backdrop.modulate = Color(lit, lit * 1.02, lit * 1.02)
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	wl.add_child(backdrop)
	wl.move_child(backdrop, 0)
	return backdrop


## Leaving a window room by closing its main window goes back to the bridge.
func _on_room_window_closed(room_id: String, wl: CanvasLayer) -> void:
	if not is_instance_valid(wl) or wl.has_meta("leaving") or wl.is_queued_for_deletion():
		return
	if current_room == room_id and is_inside_tree():
		select_room.call_deferred("bridge")


## Workshop: the ForgeWindow on the LEFT beside the base-mode CharacterWindow on
## the RIGHT over the workshop painting, so gear drags from the character window
## onto the forge bench. Windows already open are brought to front, never
## duplicated.
func _open_forge_windows() -> void:
	var wl = load("uid://brmgvym4d5nfq").ensure(self)  # res://ui/windows/window_layer.gd
	var backdrop := _ensure_room_backdrop(wl, "ForgeBackdrop", "workshop", FORGE_BACKDROP_PATH)
	var fw = wl.get_node_or_null("ForgeWindow")
	if fw == null or fw.is_queued_for_deletion():
		fw = load("uid://bdye5reaoadyn").new()  # res://ui/windows/forge_window.gd
		fw.name = "ForgeWindow"
		fw.ship_room = true
		wl.open(fw)
		fw.position = Vector2(120, S.BAR_HEIGHT + 20)  # forge on the LEFT, tops level with the character window
		fw.tree_exited.connect(
			func() -> void:
				if is_instance_valid(backdrop):
					backdrop.queue_free()
				_on_room_window_closed("workshop", wl)
		)
	else:
		wl.bring_to_front(fw)
	var cw = wl.get_node_or_null("CharacterWindow")
	if cw == null or cw.is_queued_for_deletion():
		cw = CHARACTER_WINDOW.new()
		cw.name = "CharacterWindow"
		cw.mode = "base"
		cw.ship_room = true
		wl.open(cw)
		cw.position = Vector2(800, S.BAR_HEIGHT + 20)  # character window on the RIGHT
	else:
		wl.bring_to_front(cw)


## Storage: the stash window beside the character window over the storage room.
func _open_storage_windows() -> void:
	var wl = load("uid://brmgvym4d5nfq").ensure(self)  # res://ui/windows/window_layer.gd
	_ensure_room_backdrop(wl, "StorageBackdrop", "storage", "")
	if wl.get_node_or_null("CharacterWindow") == null:
		var cw = CHARACTER_WINDOW.new()
		cw.name = "CharacterWindow"
		cw.mode = "base"
		cw.ship_room = true
		wl.open(cw)
	var win = STASH_WINDOW.open_window(self, true)
	if win != null:
		for w in [win, wl.get_node_or_null("CharacterWindow")]:
			if w is Control:
				w.position.y = maxf(w.position.y, S.BAR_HEIGHT + 20)
		win.tree_exited.connect(func() -> void: _on_room_window_closed("storage", wl))


## Open the How-to-Play panel (loaded at runtime; same pattern as map_scene._open_rules_panel).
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


## Lightweight self-freeing toast over the base HUD (home base has no shared
## popup helper — mirrors loot_reward's toast pattern, restyled to the home
## glass look). Replaces any toast already showing.
func _show_home_toast(text: String) -> void:
	var host: Control = _base_hud_root if is_instance_valid(_base_hud_root) else self
	var existing := host.get_node_or_null("HomeToast")
	if existing != null:
		existing.queue_free()

	# Full-width holder band above the DEPART button; centers the label reliably.
	var holder := CenterContainer.new()
	holder.name = "HomeToast"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.anchor_left = 0.0
	holder.anchor_right = 1.0
	holder.anchor_top = 1.0
	holder.anchor_bottom = 1.0
	holder.offset_top = -252.0
	holder.offset_bottom = -196.0
	host.add_child(holder)

	var toast := Label.new()
	toast.text = text
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.add_theme_font_override("font", T.display_font(600))
	toast.add_theme_font_size_override("font_size", 26)
	toast.add_theme_color_override("font_color", Color(1.0, 0.88, 0.60, 1.0))
	toast.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	toast.add_theme_constant_override("outline_size", 5)
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(toast)

	AudioManager.play_sfx("reward")
	# Bound to the holder (not self) so a replacement toast auto-kills the tween.
	var tween := holder.create_tween()
	tween.tween_interval(2.2)
	tween.tween_property(holder, "modulate:a", 0.0, 0.5)
	tween.tween_callback(holder.queue_free)


func _make_icon_rect(path: String, size: Vector2) -> TextureRect:
	var icon := TextureRect.new()
	icon.custom_minimum_size = size
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture = _load_home_texture(path)
	return icon


func _home_text(zh: String, en: String) -> String:
	return zh if Settings.language == "zh" else en


func _daily_divider() -> Control:
	var line := T.ui_divider()
	line.custom_minimum_size = Vector2(0, 1)
	return line


func _home_panel_style() -> StyleBox:
	return T.kit_box("panel_hard_9slice")


func _load_home_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var tex = load(path)
		if tex is Texture2D:
			return tex
	if path.begins_with("res://"):
		var image := Image.new()
		var err := image.load(ProjectSettings.globalize_path(path))
		if err == OK:
			return ImageTexture.create_from_image(image)
	return null


## Settings overlay (Language / Fullscreen / Volume). Language change reloads
## the home base so all labels pick up the new locale.
## Open the unified pause panel (the ⚙ gear). No run is active at the base, so the
## Abandon option auto-hides (PAUSE_PANEL.open is passed is_run_active = false here).
func _open_pause() -> void:
	PAUSE_PANEL.open(self, RunManager.is_run_active)


func _open_card_gallery() -> void:
	if get_node_or_null("CardGalleryLayer") != null:
		return
	var layer := CanvasLayer.new()
	layer.name = "CardGalleryLayer"
	layer.layer = 145
	add_child(layer)

	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.58)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(
		func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				AudioManager.play_sfx("ui_back")
				layer.queue_free()
	)
	layer.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(1210, 820)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", _home_panel_style())
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	margin.add_child(box)

	var card_ids := _gallery_card_ids()
	var seen_count := 0
	for cid in card_ids:
		if MetaProgress.cards_seen.has(str(cid)):
			seen_count += 1

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	box.add_child(header)
	header.add_child(_make_icon_rect(BASE_HUD_ICON_DIR + "icon_gallery.png", Vector2(42, 42)))

	var title := Label.new()
	title.text = _home_text("卡牌图鉴", "CARD GALLERY")
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_override("font", T.display_font(700))
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.58, 1.0))
	title.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.90))
	title.add_theme_constant_override("outline_size", 3)
	header.add_child(title)

	var counter := Label.new()
	counter.text = (_home_text("已收录 %d / %d", "Collected %d / %d") % [seen_count, card_ids.size()])
	counter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	counter.add_theme_font_override("font", T.display_font(600))
	counter.add_theme_font_size_override("font_size", 21)
	counter.add_theme_color_override("font_color", Color(0.80, 0.70, 0.52, 1.0))
	counter.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.90))
	counter.add_theme_constant_override("outline_size", 2)
	header.add_child(counter)

	var close := T.ll_close_button(48.0)
	close.pressed.connect(func() -> void: AudioManager.play_sfx("ui_back"))
	close.pressed.connect(layer.queue_free)
	header.add_child(close)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 700)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 16)
	scroll.add_child(grid)

	if card_ids.is_empty():
		var empty := Label.new()
		empty.text = _home_text("暂无卡牌数据", "No card data found.")
		empty.add_theme_font_size_override("font_size", 22)
		empty.add_theme_color_override("font_color", Color(0.78, 0.68, 0.52, 1.0))
		grid.add_child(empty)
		return
	for card_id in card_ids:
		grid.add_child(_make_gallery_card_slot(str(card_id)))


## Every card in ModelDb — basics (strike/defend), curses, and ALL heroes'
## exclusives included; the codex shows the full set whether seen or not.
## Sort: type attack → skill → ability → curse, then rarity common → uncommon
## → rare → curse/special, then alphabetical by id.
func _gallery_card_ids() -> Array:
	var type_order := {"attack": 0, "skill": 1, "ability": 2, "curse": 3}
	var rarity_order := {"common": 0, "uncommon": 1, "rare": 2, "curse": 3, "special": 4}
	var entries: Array = []
	for card_id in MODEL_DB.ids("card"):
		var data: Dictionary = MODEL_DB.data("card", card_id)
		(
			entries
			. append(
				{
					"id": card_id,
					"type_rank": int(type_order.get(str(data.get("type", "")), 99)),
					"rarity_rank": int(rarity_order.get(str(data.get("rarity", "")), 99)),
				}
			)
		)
	entries.sort_custom(
		func(a: Dictionary, b: Dictionary) -> bool:
			if a["type_rank"] != b["type_rank"]:
				return a["type_rank"] < b["type_rank"]
			if a["rarity_rank"] != b["rarity_rank"]:
				return a["rarity_rank"] < b["rarity_rank"]
			return str(a["id"]) < str(b["id"])
	)
	var ids: Array = []
	for entry in entries:
		ids.append(str(entry["id"]))
	return ids


func _make_gallery_card_slot(card_id: String) -> Control:
	if not MetaProgress.cards_seen.has(card_id):
		return _make_gallery_locked_slot()
	var slot := PanelContainer.new()
	slot.custom_minimum_size = Vector2(214, 300)
	slot.add_theme_stylebox_override(
		"panel",
		T.panel_flat(Color(0.045, 0.036, 0.026, 0.88), Color(0.26, 0.20, 0.12, 1.0), 6, 1)
	)

	var data: Dictionary = MODEL_DB.data("card", card_id)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	slot.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 9)
	margin.add_child(box)

	var title := Label.new()
	title.text = Settings.t("CARD_%s_TITLE" % MODEL_ID.key_entry(card_id), str(data.get("title", card_id))).to_upper()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_override("font", T.display_font(700))
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.55, 1.0))
	title.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	title.add_theme_constant_override("outline_size", 2)
	box.add_child(title)

	var meta := HBoxContainer.new()
	meta.add_theme_constant_override("separation", 8)
	box.add_child(meta)

	var cost := Label.new()
	cost.text = str(int(data["cost"])) if data.has("cost") else "-"
	cost.custom_minimum_size = Vector2(34, 30)
	cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cost.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cost.add_theme_font_override("font", T.display_font(700))
	cost.add_theme_font_size_override("font_size", 20)
	cost.add_theme_color_override("font_color", Color(0.85, 0.95, 1.0, 1.0))
	cost.add_theme_stylebox_override(
		"normal",
		T.panel_flat(Color(0.06, 0.09, 0.10, 0.96), Color(0.18, 0.62, 0.72, 1.0), 5, 1)
	)
	meta.add_child(cost)

	var type_id := str(data.get("type", "card")).to_upper()
	var type_label := Label.new()
	type_label.text = Settings.t("UI_BATTLE_CARD_TYPE_%s" % type_id, type_id)
	type_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	type_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	type_label.add_theme_font_override("font", T.display_font(600))
	type_label.add_theme_font_size_override("font_size", 17)
	type_label.add_theme_color_override("font_color", Color(0.76, 0.66, 0.48, 1.0))
	meta.add_child(type_label)

	box.add_child(_daily_divider())

	# Same generated text (and keyword colours) as the card face.
	var desc := RichTextLabel.new()
	desc.name = "GalleryCardText"
	desc.bbcode_enabled = true
	desc.fit_content = true
	desc.scroll_active = false
	desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc.text = CARD_DESCRIPTION.colorize(CARD_DESCRIPTION.build(data))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("normal_font_size", 16)
	desc.add_theme_color_override("default_color", Color(0.88, 0.80, 0.66, 1.0))
	desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(desc)
	return slot


## Locked codex slot: the battle card back (dark glass fallback while the
## Codex asset regenerates) + a centered "???". Deliberately NO card name and
## NO tooltip — unseen cards stay unspoiled.
func _make_gallery_locked_slot() -> Control:
	var slot := PanelContainer.new()
	slot.custom_minimum_size = Vector2(214, 300)
	slot.add_theme_stylebox_override(
		"panel",
		T.panel_flat(Color(0.030, 0.026, 0.020, 0.88), Color(0.17, 0.14, 0.10, 1.0), 6, 1)
	)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	slot.add_child(margin)

	if ResourceLoader.exists(GALLERY_CARD_BACK):
		var back := TextureRect.new()
		back.texture = load(GALLERY_CARD_BACK)
		back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		back.modulate = Color(0.58, 0.58, 0.58, 0.80)
		margin.add_child(back)
	else:
		# Codex asset may still be regenerating — warn only, keep the dark glass.
		push_warning("CardGallery: missing card back texture %s" % GALLERY_CARD_BACK)
		var placeholder := ColorRect.new()
		placeholder.color = Color(0.055, 0.048, 0.038, 0.75)
		margin.add_child(placeholder)

	var center := CenterContainer.new()
	margin.add_child(center)
	var mark := Label.new()
	mark.text = "???"
	mark.add_theme_font_override("font", T.display_font(700))
	mark.add_theme_font_size_override("font_size", 32)
	mark.add_theme_color_override("font_color", Color(0.74, 0.66, 0.52, 0.92))
	mark.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.90))
	mark.add_theme_constant_override("outline_size", 3)
	center.add_child(mark)
	return slot


func _open_character_window() -> void:
	CHARACTER_WINDOW.open_window(self, "base")

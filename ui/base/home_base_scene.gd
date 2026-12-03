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
	"job_board": Color(0.62, 0.78, 0.96),
}
## Old forge backdrop, used only when the workshop painting is missing.
const FORGE_BACKDROP_PATH := "res://run_system/assets/images/buildings/forge_bg.png"
const CARD_ARCHIVE = preload("uid://ctyn64p7cwnl5")  # res://ui/base/card_archive.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd
const TOP_HUD_LAYER := 70
## Room screens sit above the bridge HUD; the ship bar sits above them and the
## floating windows (WindowLayer 130) but below modal popups (140+).
const BUILDING_OVERLAY_LAYER := 100
const SHIP_BAR_LAYER := 135
const ARCHIVE_LAYER := 132
const ROOM_SLIDE_TIME := 0.28
## Layers a room may own; leaving the room slides these out and frees them.
const ROOM_LAYER_NAMES := ["BuildingOverlay", "LockedRoomLayer", "WindowLayer"]

## The room on screen ("bridge" at boot and after every run).
var current_room := "bridge"
var _ship_bar: Control
var _bridge: Control
## The HUD root the completion toast and the Character / Gallery buttons use.
var _base_hud_root: Control = null
var _base_hud_layer: CanvasLayer = null
var _slide_tween: Tween = null
var _slide_finish: Callable = Callable()
var _retained_shop_visit: Dictionary = {}


## Ship skin (2026-11-27): while the base is in the tree, the shared UI kit draws
## its panels and buttons in the clean ship style (room screens, windows, pause).
func _enter_tree() -> void:
	T.kit_skin = "ship"


func _exit_tree() -> void:
	T.kit_skin = ""


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	AudioManager.play_music("home")
	# Roll today's bounty shelf on base entry (not just when the job board opens).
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
	var gallery_layer := get_node_or_null("CardGalleryLayer")
	if gallery_layer != null:
		get_viewport().set_input_as_handled()
		_close_card_gallery(gallery_layer)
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
	var gallery := get_node_or_null("CardGalleryLayer")
	if gallery != null:
		_close_card_gallery(gallery, false)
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
	bg.modulate = Color(0.71, 0.74, 0.80)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var inset := MarginContainer.new()
	inset.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inset.offset_top = S.BAR_HEIGHT
	inset.add_theme_constant_override("margin_left", 76)
	inset.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(inset)
	var panel := ROOM_REPAIR_PANEL.new()
	panel.building_id = building_id
	panel.room_id = room_id
	panel.repaired.connect(select_room.bind(room_id))
	inset.add_child(panel)
	return layer


## Job board click: the bounty shelf over the bridge. The board is always open
## (2026-11-28: the Outpost building that used to gate it is gone).
func _on_board_pressed() -> void:
	_open_building_screen("job_board")


func _open_planet_select() -> void:
	PLANET_SELECT.open(self)


## Toast for a finished bounty (the board repaints itself on bounties_changed).
func _on_bounty_completed(bounty_id: String) -> void:
	var data: Dictionary = MetaProgress.get_bounty_data(bounty_id)
	var title := Settings.t("BOUNTY_%s_TITLE" % MODEL_ID.key_entry(bounty_id), str(data.get("title", bounty_id)))
	_show_home_toast(_home_text("悬赏完成:%s", "Bounty complete: %s") % title)


## Open a building's screen as a full-rect overlay (BuildingOverlay) in ship
## mode, under the ship bar. Closing it (Esc) returns a room to the bridge; the
## job board opens over the bridge and closing it only removes it. A locked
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
	screen.room_background_path = "%s%s.png" % [S.ROOM_ART_DIR, room_id if room_id != "" else "bridge"]
	screen.room_title = (
		tr("UI_SHIP_ROOM_%s" % room_id.to_upper()) if room_id != "" else tr("UI_SHIP_BOARD_TITLE")
	)
	screen.on_close = func() -> void:
		if room_id != "" and current_room == room_id and not overlay_layer.has_meta("leaving"):
			select_room("bridge")
		elif is_instance_valid(overlay_layer):
			overlay_layer.queue_free()
	if building_id == "market" and not _retained_shop_visit.is_empty():
		screen.restore_visit(_retained_shop_visit)
		_retained_shop_visit = {}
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
	backdrop.modulate = Color.WHITE
	var fw = wl.get_node_or_null("ForgeWindow")
	if fw == null or fw.is_queued_for_deletion():
		fw = load("uid://bdye5reaoadyn").new()  # res://ui/windows/forge_window.gd
		fw.name = "ForgeWindow"
		fw.ship_room = true
		wl.open(fw)
		fw.position = Vector2(28, S.BAR_HEIGHT + 24)
		var bench := Control.new()
		bench.name = "WorkshopInspectionPad"
		bench.anchor_left = 0.35
		bench.anchor_right = 0.66
		bench.anchor_top = 0.40
		bench.anchor_bottom = 0.89
		bench.mouse_filter = Control.MOUSE_FILTER_PASS
		bench.set_drag_forwarding(Callable(), fw.can_bench_drop, fw.accept_bench_drop)
		backdrop.add_child(bench)
		var ghost := TextureRect.new()
		ghost.name = "InspectionProjection"
		ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ghost.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ghost.anchor_left = 0.07
		ghost.anchor_right = 0.50
		ghost.anchor_top = 0.45
		ghost.anchor_bottom = 0.81
		var hologram := ShaderMaterial.new()
		hologram.shader = preload("uid://blswyvtmhy0ng")  # res://ui/base/inspection_projection.gdshader
		ghost.material = hologram
		bench.add_child(ghost)
		fw.preview_changed.connect(func(tex: Texture2D): ghost.texture = tex)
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
		cw.position = Vector2(get_viewport_rect().size.x - cw.size.x - 28, S.BAR_HEIGHT + 24)
	else:
		wl.bring_to_front(cw)


## Storage owns a single console so the equipment, bag and stash stay aligned.
func _open_storage_windows() -> void:
	var wl = load("uid://brmgvym4d5nfq").ensure(self)  # res://ui/windows/window_layer.gd
	_ensure_room_backdrop(wl, "StorageBackdrop", "storage", "")
	var win = STASH_WINDOW.open_window(self, true)
	if win != null:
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


func _home_text(zh: String, en: String) -> String:
	return zh if Settings.language == "zh" else en


## Reopen the same terminal in the selected language. The shop's prices and
## sold items belong to this visit and must survive the UI rebuild.
func _open_pause() -> void:
	PAUSE_PANEL.open(self, RunManager.is_run_active, _resume_ship.bind(Settings.language))


func _resume_ship(previous_locale: String) -> void:
	if previous_locale == Settings.language or get_tree().current_scene != self:
		return
	var overlay := ""
	if current_room == "bridge":
		if has_node("CardGalleryLayer"):
			overlay = "gallery"
		elif has_node("BuildingOverlay"):
			overlay = "board"
		elif has_node("WindowLayer/CharacterWindow"):
			overlay = "staff"
		elif _bridge.get_node("CommandPopup").visible:
			overlay = "command"
	var home = load("uid://c6bvuu6kbx0pq").instantiate()  # res://ui/base/home_base_scene.tscn
	if current_room == "shop" and has_node("BuildingOverlay"):
		home._retained_shop_visit = get_node("BuildingOverlay").get_child(0).current_visit()
	home.ready.connect(home._reopen_localized_room.bind(current_room, overlay), CONNECT_ONE_SHOT)
	get_tree().change_scene_to_node(home)


func _reopen_localized_room(room_id: String, overlay: String) -> void:
	select_room(room_id)
	match overlay:
		"gallery": _open_card_gallery()
		"board": _on_board_pressed()
		"staff": _open_character_window()
		"command": (_bridge.get_node("CommandKey") as Button).pressed.emit()


func _open_card_gallery() -> void:
	if _overlay_blocking() or current_room != "bridge":
		return
	var layer := CanvasLayer.new()
	layer.name = "CardGalleryLayer"
	layer.layer = ARCHIVE_LAYER
	add_child(layer)
	var page := CARD_ARCHIVE.new()
	page.dismissed.connect(_close_card_gallery.bind(layer))
	layer.add_child(page)


func _close_card_gallery(layer: CanvasLayer, restore_key := true) -> void:
	if layer.is_queued_for_deletion():
		return
	layer.queue_free()
	AudioManager.play_sfx("ui_back")
	if restore_key:
		(_bridge.get_node("GalleryKey") as Button).grab_focus()


func _open_character_window() -> void:
	CHARACTER_WINDOW.open_window(self, "base")

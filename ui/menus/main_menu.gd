## Title screen — the project's entry scene (project.godot main_scene).
##
## Three primary actions: New Game (pops a slot picker), Continue (resumes the
## most-recently-played slot), and Saves (a 3-slot manager: continue or delete any
## slot). Reuses settings_panel.gd for the Settings overlay. Built in code following
## the project's modal pattern; no class_name per project convention.
extends Control

const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const S = preload("uid://fkx0uegvv1ot")  # res://ui/common/theme/ship_theme.gd
const SHIP_KEY = preload("uid://i0u4tyxxpo2v")  # res://ui/common/ship_console_key.gd
const SETTINGS_PANEL = preload("uid://ledls51ku43w")  # res://ui/menus/settings_panel.gd
const SAVE_IO = preload("uid://seo0j510xyq1")  # res://core/save/save_io.gd

const HOME_BASE_PATH := "uid://c6bvuu6kbx0pq"  # res://ui/base/home_base_scene.tscn
const MAP_SCENE_PATH := "uid://d3x5b8wvg2q"  # res://ui/map/map_scene.tscn
const RULES_PANEL_PATH := "uid://35njcmwpab3t"  # res://ui/menus/rules_panel.gd
const START_BG_TEXTURE_PATH := "res://run_system/assets/images/ui/start_screen/bottlecap_hunter_start_background_1920.png"
const START_TITLE_TEXTURE_PATH := "res://run_system/assets/images/ui/start_screen/title_bottlecap_hunter.png"
const START_DIVIDER_TEXTURE_PATH := "res://run_system/assets/images/ui/start_screen/divider_bottlecap.png"
## Corner buttons (2026-11-28): yellow ship plaques like the ship top bar's gear.
const START_LANGUAGE_ICON_PATH := "res://run_system/assets/images/ui_kit_lightline/icon_globe.png"
const START_SETTINGS_ICON_PATH := "res://run_system/assets/images/ui_kit_lightline/icon_gear.png"
const CORNER_BUTTON_SIZE := 76.0
const CORNER_ICON_SIZE := 46.0
## Text on the cream shared kit panels (panel_textured / panel_hard_9slice).
const PANEL_INK := T.PANEL_INK
const PANEL_INK_SOFT := T.PANEL_INK_SOFT
## Menu entries are ship console keys (owner, 2026-11-28): New Game is the yellow
## key, the others mint. Caps come from tools/svg_icons/ship_kit.py at this size.
const START_MENU_BUTTON_SIZE := Vector2(380, 80)
## Room between stacked keys: a hovered cap lifts 12 px above its socket.
const START_MENU_KEY_GAP := 24.0
const MENU_KEY_RADIUS := 22
## The cap's darker front band (ship_kit.py); words sit on the face above it.
const MENU_KEY_FRONT := 12.0

var _settings_layer: CanvasLayer = null
## The currently-open slot picker / saves manager (one at a time). ESC closes it.
var _modal_layer: CanvasLayer = null


## Ship skin (2026-11-28): the title screen is the company ship's bridge, so the
## shared kit (save strip, slot picker, settings) uses the ship look while it is up.
func _enter_tree() -> void:
	T.kit_skin = "ship"


func _exit_tree() -> void:
	T.kit_skin = ""


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	# OS window title carries the brand name. project.godot's config/name stays
	# "CardFramework" on purpose — it anchors the user:// save directory, and
	# renaming it would orphan every existing save.
	get_window().title = tr("MENU_TITLE")
	# Title screen is intentionally silent (menu BGM removed). stop_music() also kills
	# any track that carried over when returning to the menu from another scene.
	AudioManager.stop_music()
	_build()
	T.fade_in(self, 0.35)  # smooth title-screen intro instead of a hard cut on boot


func _build() -> void:
	_build_start_screen_concept()


func _build_start_screen_concept() -> void:
	var bg_tex := _load_texture(START_BG_TEXTURE_PATH)
	if bg_tex:
		var bg := TextureRect.new()
		bg.texture = bg_tex
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg)
	# The ship-bridge backdrop (2026-11-28) keeps the left wall calm for the title
	# and the plates, so the old dark saloon shade is gone; only a light veil stays.
	var dim := ColorRect.new()
	dim.color = Color(0.035, 0.024, 0.018, 0.12 if bg_tex else 1.0)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	var title_tex := _place_image(START_TITLE_TEXTURE_PATH, Rect2(72, 92, 740, 236))
	if title_tex == null:
		var title := Label.new()
		title.text = tr("MENU_TITLE")
		T.style_display(title, 76, 700)
		title.add_theme_color_override("font_color", Color(1.0, 0.81, 0.27))
		_place_control(title, Rect2(120, 68, 1020, 130))
	_place_image(START_DIVIDER_TEXTURE_PATH, Rect2(150, 326, 610, 92))

	var corner := Vector2(CORNER_BUTTON_SIZE, CORNER_BUTTON_SIZE)
	_place_control(
		_start_corner_button("LanguageButton", START_LANGUAGE_ICON_PATH, _on_toggle_language),
		Rect2(Vector2(1726, 28), corner)
	)
	_place_control(
		_start_corner_button("SettingsButton", START_SETTINGS_ICON_PATH, _on_settings),
		Rect2(Vector2(1820, 28), corner)
	)

	# Console keys: New Game is the yellow key, the rest are mint keys.
	var entries := [
		["MenuNewGame", tr("MENU_NEW_GAME"), _on_new_game, true],
		["MenuContinue", tr("MENU_CONTINUE"), _on_continue, false],
		["MenuSettings", tr("MENU_SETTINGS"), _on_settings, false],
		["MenuQuit", tr("MENU_QUIT"), _on_quit, false],
	]
	var key_pos := Vector2(246.0, 430.0)
	for entry in entries:
		var key := _start_menu_key(entry[0], entry[1], entry[2], entry[3])
		_place_control(key, Rect2(key_pos, START_MENU_BUTTON_SIZE))
		key_pos.y += START_MENU_BUTTON_SIZE.y + START_MENU_KEY_GAP
	# Continue without a save: the grey key with its light off, sunk, soft words.
	if MetaProgress.most_recent_slot() == 0:
		var cont := get_node("MenuContinue") as Button
		SHIP_KEY.set_disabled(cont, true, "console_menu_off")
		(cont.get_node("Cap/KeyLabel") as Label).add_theme_color_override("font_color", Color(S.INK, 0.5))

	_place_control(_start_save_info_button(), Rect2(44, 948, 380, 88))


func _place_control(control: Control, rect: Rect2) -> Control:
	control.position = rect.position
	control.size = rect.size
	control.custom_minimum_size = rect.size
	add_child(control)
	return control


func _place_image(path: String, rect: Rect2) -> TextureRect:
	var tex := _load_texture(path)
	if tex == null:
		return null
	var image := TextureRect.new()
	image.texture = tex
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place_control(image, rect)
	return image


func _load_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var res = load(path)
		if res is Texture2D:
			return res
	return null


## A title-menu entry: a ship console key with its word on the cap.
func _start_menu_key(node_name: String, text: String, handler: Callable, primary: bool = false) -> Button:
	var key := SHIP_KEY.build(
		node_name, "console_menu_primary" if primary else "console_menu", MENU_KEY_RADIUS
	)
	var label := Label.new()
	label.name = "KeyLabel"
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", T.display_font(700))
	label.add_theme_font_size_override("font_size", 32)
	label.add_theme_color_override("font_color", S.INK)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.offset_bottom = -MENU_KEY_FRONT  # centre on the face, above the front band
	key.get_node("Cap").add_child(label)
	key.pressed.connect(handler)
	return key


## Language / settings in the top-right corner: a yellow ship plaque with an icon,
## the same button as the ship top bar's gear.
func _start_corner_button(node_name: String, icon_path: String, handler: Callable) -> Button:
	var button := Button.new()
	button.name = node_name
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var hover := S.plaque_box(S.YELLOW.lightened(0.25))
	button.add_theme_stylebox_override("normal", S.plaque_box(S.YELLOW))
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	button.add_child(center)
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.texture = _load_texture(icon_path)
	icon.custom_minimum_size = Vector2(CORNER_ICON_SIZE, CORNER_ICON_SIZE)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(icon)
	button.mouse_entered.connect(func() -> void: AudioManager.play_sfx("ui_hover"))
	button.pressed.connect(func() -> void: AudioManager.play_sfx("ui_click"))
	button.pressed.connect(handler)
	return button


func _start_save_info_button() -> Button:
	var slot := Settings.active_slot
	if slot < 1:
		slot = MetaProgress.most_recent_slot()
	if slot < 1:
		slot = 1
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	T.apply_action_button(button, "list")
	button.pressed.connect(func() -> void: AudioManager.play_sfx("ui_click"))
	button.pressed.connect(_on_saves)

	var pad := MarginContainer.new()
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad.add_theme_constant_override("margin_left", 26)
	pad.add_theme_constant_override("margin_right", 20)
	pad.add_theme_constant_override("margin_top", 14)
	pad.add_theme_constant_override("margin_bottom", 14)
	button.add_child(pad)

	var labels := VBoxContainer.new()
	labels.mouse_filter = Control.MOUSE_FILTER_IGNORE
	labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	labels.add_theme_constant_override("separation", 2)
	labels.alignment = BoxContainer.ALIGNMENT_CENTER
	pad.add_child(labels)

	var slot_label := Label.new()
	slot_label.text = tr("SLOT_LABEL").format({"n": slot})
	T.style_display(slot_label, 22, 700)
	slot_label.add_theme_color_override("font_color", PANEL_INK)  # cream list plate
	slot_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	labels.add_child(slot_label)

	# Slot summary (caps · scrap · runs), then the build number.
	var version := Label.new()
	version.text = "%s    v0.1.0" % _slot_summary_text(slot, MetaProgress.peek_slot(slot))
	version.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	T.style_display(version, 16, 600)
	version.add_theme_color_override("font_color", PANEL_INK_SOFT)
	version.mouse_filter = Control.MOUSE_FILTER_IGNORE
	labels.add_child(version)
	return button


func _menu_button(text: String, handler: Callable, role: String = "secondary") -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(360, 52)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_override("font", T.display_font(600))
	button.add_theme_font_size_override("font_size", 21)
	T.apply_action_button(button, role)
	button.pressed.connect(func() -> void: AudioManager.play_sfx("ui_click"))
	button.pressed.connect(handler)
	return button


func _small_button(text: String, handler: Callable, role: String = "secondary") -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(92, 44)
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", T.display_font(600))
	b.add_theme_font_size_override("font_size", 16)
	T.apply_action_button(b, role)
	b.pressed.connect(func() -> void: AudioManager.play_sfx("ui_click"))
	b.pressed.connect(handler)
	return b


# ─── Primary action handlers ─────────────────────────────────────────────────


## New Game — open a slot picker; clicking a slot starts a fresh game there
## (with an overwrite confirm if that slot already holds a save).
func _on_new_game() -> void:
	_open_slot_modal("new")


## Continue — jump straight into the most-recently-played slot.
func _on_continue() -> void:
	var slot: int = MetaProgress.most_recent_slot()
	if slot >= 1:
		_enter_slot(slot)


## Saves — open the 3-slot manager (continue or delete any slot).
func _on_saves() -> void:
	_open_slot_modal("saves")


## Enter a slot: load its in-run save if any (→ map), else its home base.
func _enter_slot(slot: int) -> void:
	MetaProgress.set_active_slot(slot)
	if RunManager.has_method("load_run") and RunManager.has_run_save() and RunManager.load_run():
		SceneTransition.change_to(MAP_SCENE_PATH)
	else:
		SceneTransition.change_to(HOME_BASE_PATH)


## Wipe a slot and start a brand-new game there.
func _start_new_in(slot: int) -> void:
	MetaProgress.delete_slot(slot)
	MetaProgress.reset_for_new_game(slot)
	SceneTransition.change_to(HOME_BASE_PATH)


# ─── Slot picker / saves manager modal ───────────────────────────────────────


## Shared modal. mode "new" = New Game slot picker; mode "saves" = saves manager.
func _open_slot_modal(mode: String) -> void:
	if _modal_layer and is_instance_valid(_modal_layer):
		_modal_layer.queue_free()
	var layer := CanvasLayer.new()
	layer.layer = 130
	add_child(layer)
	_modal_layer = layer
	layer.tree_exited.connect(
		func() -> void:
			if _modal_layer == layer:
				_modal_layer = null
	)

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(
		func(e: InputEvent) -> void:
			if e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
				layer.queue_free()
	)
	root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", T.panel_textured("dark"))
	center.add_child(panel)
	var pad := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 30)
	panel.add_child(pad)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 11)
	box.custom_minimum_size = Vector2(540, 0)
	pad.add_child(box)

	var heading := Label.new()
	heading.text = tr("MENU_NEW_GAME") if mode == "new" else tr("MENU_SAVES")
	T.style_display(heading, 30, 700)
	heading.add_theme_color_override("font_color", PANEL_INK)
	box.add_child(heading)
	var sub := Label.new()
	sub.text = tr("SLOT_SELECT_TITLE") if mode == "new" else tr("SLOT_MANAGE_TITLE")
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", PANEL_INK_SOFT)
	box.add_child(sub)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 4)
	box.add_child(spacer)

	for n in range(1, MetaProgress.SLOT_COUNT + 1):
		box.add_child(_modal_slot_card(n, mode, layer))

	var close := _menu_button(tr("RULES_CLOSE"), func() -> void: layer.queue_free())
	close.custom_minimum_size = Vector2(0, 48)
	box.add_child(close)


## One slot row inside the modal. "new" = whole row clickable to start there;
## "saves" = info + Continue/Delete (or a dim "empty" label).
func _modal_slot_card(n: int, mode: String, layer: CanvasLayer) -> Control:
	var info := MetaProgress.peek_slot(n)
	var occupied := MetaProgress.slot_exists(n)
	var sub_text := _slot_summary_text(n, info)

	var normal := T.kit_box("panel_hard_9slice", Vector4(16, 10, 16, 10))

	# Info column (shared by both modes).
	var info_box := VBoxContainer.new()
	info_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_box.add_theme_constant_override("separation", 1)
	var name_lbl := Label.new()
	name_lbl.text = tr("SLOT_LABEL").format({"n": n})
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	T.style_display(name_lbl, 20, 600)
	# Both the "new" list plate and the saves panel are cream paper.
	var main_ink: Color = PANEL_INK
	var soft_ink: Color = PANEL_INK_SOFT
	name_lbl.add_theme_color_override("font_color", main_ink if occupied else soft_ink)
	info_box.add_child(name_lbl)
	var sub := Label.new()
	sub.text = sub_text
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", soft_ink)
	info_box.add_child(sub)

	if mode == "new":
		# Whole row is a button → start a new game in this slot.
		var card := Button.new()
		card.focus_mode = Control.FOCUS_NONE
		card.custom_minimum_size = Vector2(0, 72)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		T.apply_action_button(card, "list")
		card.pressed.connect(
			func() -> void:
				AudioManager.play_sfx("ui_click")
				layer.queue_free()
				if occupied:
					_confirm_overwrite(n)
				else:
					_start_new_in(n)
		)
		var cmargin := MarginContainer.new()
		cmargin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cmargin.set_anchors_preset(Control.PRESET_FULL_RECT)
		cmargin.add_theme_constant_override("margin_left", 16)
		cmargin.add_theme_constant_override("margin_right", 16)
		cmargin.add_theme_constant_override("margin_top", 8)
		cmargin.add_theme_constant_override("margin_bottom", 8)
		cmargin.add_child(info_box)
		card.add_child(cmargin)
		return card

	# mode == "saves": a panel row with action buttons.
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", normal)
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	pc.add_child(hbox)
	hbox.add_child(info_box)
	if occupied:
		var cont_btn := _small_button(
			tr("SLOT_CONTINUE_SHORT"),
			func() -> void:
				layer.queue_free()
				_enter_slot(n),
			"primary"
		)
		hbox.add_child(cont_btn)
		var del_btn := _small_button(
			tr("SLOT_DELETE"), func() -> void: _confirm_delete(n)
		)
		del_btn.add_theme_color_override("font_color", T.ACCENT_DANGER)
		del_btn.add_theme_color_override("font_hover_color", T.ACCENT_DANGER.lightened(0.15))
		del_btn.add_theme_color_override("font_pressed_color", T.ACCENT_DANGER)
		hbox.add_child(del_btn)
	else:
		var empty := Label.new()
		empty.text = tr("SLOT_EMPTY_SHORT")
		empty.add_theme_font_size_override("font_size", 15)
		empty.add_theme_color_override("font_color", PANEL_INK_SOFT)
		empty.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hbox.add_child(empty)
	return pc


## Summary line for a slot row (empty / stats + in-progress badge).
func _slot_summary_text(n: int, info: Dictionary) -> String:
	if info.is_empty():
		return tr("SLOT_EMPTY")
	var line: String = (
		tr("SLOT_SUMMARY")
		. format(
			{
				"scrap": int(info.get("scrap", 0)),
				"caps": int(info.get("caps", 0)),
				"runs": int(info.get("runs", 0)),
			}
		)
	)
	if SAVE_IO.exists("slot_%d/run_save.json" % n):
		line += " · " + tr("SLOT_IN_PROGRESS")
	return line


## Overwrite confirmation — New Game onto an occupied slot wipes it first.
func _confirm_overwrite(slot: int) -> void:
	_confirm_modal(tr("SLOT_OVERWRITE"), tr("SLOT_CONFIRM"), func() -> void: _start_new_in(slot))


## Delete confirmation — removes a slot's save, then refreshes the saves manager.
func _confirm_delete(slot: int) -> void:
	_confirm_modal(
		tr("SLOT_DELETE_CONFIRM"),
		tr("SLOT_DELETE"),
		func() -> void:
			MetaProgress.delete_slot(slot)
			_rebuild()
			_open_slot_modal("saves")
	)


## Generic yes/cancel modal.
func _confirm_modal(message: String, confirm_label: String, on_yes: Callable) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 140
	add_child(layer)

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", T.panel_textured("dark"))
	center.add_child(panel)
	var pad := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 26)
	panel.add_child(pad)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 18)
	vb.custom_minimum_size = Vector2(420, 0)
	pad.add_child(vb)

	var msg := Label.new()
	msg.text = message
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.custom_minimum_size = Vector2(420, 0)
	msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg.add_theme_font_size_override("font_size", 19)
	msg.add_theme_color_override("font_color", PANEL_INK)
	vb.add_child(msg)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	var yes := _menu_button(
		confirm_label,
		func() -> void:
			layer.queue_free()
			on_yes.call(),
		"primary"
	)
	yes.custom_minimum_size = Vector2(180, 50)
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var no := _menu_button(tr("MENU_CANCEL"), func() -> void: layer.queue_free())
	no.custom_minimum_size = Vector2(180, 50)
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_row.add_child(yes)
	btn_row.add_child(no)
	vb.add_child(btn_row)


## Tear down and rebuild the menu body (keeps the settings overlay alive). Used
## after a save is deleted so the Continue button's enabled state refreshes.
func _rebuild() -> void:
	for c in get_children():
		if c == _settings_layer:
			continue
		c.queue_free()
	_build()


# ─── Secondary surfaces ──────────────────────────────────────────────────────


func _on_howto() -> void:
	# rules_panel.gd lands in a later phase; load at runtime so this scene
	# compiles before it exists, and no-op gracefully if it's missing.
	if not ResourceLoader.exists(RULES_PANEL_PATH):
		return
	var script = load(RULES_PANEL_PATH)
	if script == null:
		return
	var layer := CanvasLayer.new()
	layer.name = "RulesLayer"
	layer.layer = 130
	add_child(layer)
	var panel = script.new()
	panel.tree_exited.connect(layer.queue_free)
	layer.add_child(panel)


func _on_settings() -> void:
	if _settings_layer and is_instance_valid(_settings_layer):
		_settings_layer.visible = true
		return
	_build_settings_overlay()
	_settings_layer.visible = true


## The globe on the title screen flips the language and reloads the menu.
func _on_toggle_language() -> void:
	Settings.set_language("en" if Settings.language == "zh" else "zh")
	get_tree().reload_current_scene()


func _on_quit() -> void:
	get_tree().quit()


func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if _settings_layer and _settings_layer.visible:
		_settings_layer.visible = false
		get_viewport().set_input_as_handled()
	elif _modal_layer and is_instance_valid(_modal_layer):
		_modal_layer.queue_free()
		get_viewport().set_input_as_handled()


func _build_settings_overlay() -> void:
	_settings_layer = CanvasLayer.new()
	_settings_layer.name = "SettingsLayer"
	_settings_layer.layer = 130
	_settings_layer.visible = false
	add_child(_settings_layer)

	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_settings_layer.add_child(root)

	var overlay := ColorRect.new()
	overlay.color = Color(0.0, 0.0, 0.0, 0.58)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(overlay)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_PASS
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(1000, 0)
	panel.add_theme_stylebox_override("panel", T.panel_textured("dark"))
	center.add_child(panel)

	var margin := MarginContainer.new()
	for side in ["margin_left", "margin_right"]:
		margin.add_theme_constant_override(side, 44)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 36)
	panel.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	margin.add_child(box)

	# Title row: centred title, the shared × at the right (ESC also closes).
	var title_row := HBoxContainer.new()
	var balance := Control.new()
	balance.custom_minimum_size = Vector2(48, 48)
	title_row.add_child(balance)
	var title := Label.new()
	title.text = tr("SETTINGS_TITLE")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	T.style_display(title, 36, 700)
	title.add_theme_color_override("font_color", PANEL_INK)
	title_row.add_child(title)
	var close := T.ll_close_button(48.0)
	close.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		_settings_layer.visible = false)
	title_row.add_child(close)
	box.add_child(title_row)

	# Language change reloads this menu so the new locale applies immediately.
	box.add_child(SETTINGS_PANEL.build_columns(func() -> void: get_tree().reload_current_scene(), false))

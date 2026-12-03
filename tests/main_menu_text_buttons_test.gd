extends Node

## The title menu's four entries are ship console keys (owner, 2026-11-28; they were
## rust and cream plates). New Game lights its whole face while interacting. Keys
## lift on hover, sink on press and spring back; Continue without a save sits sunk.
## Contact and the manual sit at the bottom right. Save management opens from New Game.

const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const SHIP_KEY = preload("uid://i0u4tyxxpo2v")  # res://ui/common/ship_console_key.gd
const MAIN_MENU = preload("uid://dnjlmt1repvjw")  # res://ui/menus/main_menu.tscn

const KEY_NAMES := ["MenuNewGame", "MenuContinue", "MenuSettings", "MenuQuit"]

var failures: PackedStringArray = []


func _ready() -> void:
	call_deferred("_run")


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	failures.append(message)
	print("[FAIL] ", message)


func _run() -> void:
	_move_pointer(Vector2(920, 320))
	var menu := MAIN_MENU.instantiate()
	add_child(menu)
	for i in 4:
		await get_tree().process_frame
	_expect(T.kit_skin == "ship", "the title screen sets the ship kit skin")
	_expect(get_window().title == tr("MENU_TITLE"), "the window uses the localized Galactic Colonization Bureau title")
	for pair in [["DispatchBackdrop", "galactic_bureau_dispatch_1920.png"],
			["DispatchWordmark", "title_galactic_bureau.png"]]:
		var image := menu.get_node_or_null(pair[0]) as TextureRect
		_expect(image != null and image.texture != null
			and image.texture.resource_path.ends_with("/" + pair[1])
			and image.mouse_filter == Control.MOUSE_FILTER_IGNORE,
			"%s is a separate, non-interactive layer" % pair[0])

	var want := [tr("MENU_NEW_GAME"), tr("MENU_CONTINUE"), tr("MENU_SETTINGS"), tr("MENU_QUIT")]
	var keys: Array = []
	for key_name in KEY_NAMES:
		var key := menu.get_node_or_null(key_name) as Button
		_expect(key != null, "%s exists" % key_name)
		if key != null:
			keys.append(key)
	if keys.size() != KEY_NAMES.size():
		_finish(menu)
		return
	var by_y := keys.duplicate()
	by_y.sort_custom(func(a, b): return a.position.y < b.position.y)
	_expect(by_y == keys, "the four entries keep their order top to bottom")
	for i in keys.size():
		var key: Button = keys[i]
		var label := key.get_node_or_null("Cap/KeyLabel") as Label
		_expect(label != null and label.text == want[i], "%s shows %s" % [key.name, want[i]])
		var art := key.get_node_or_null("Cap/CapArt") as TextureRect
		var cap_file := "console_menu.png"
		if key.disabled:  # Continue without a save
			cap_file = "console_menu_off.png"
		_expect(art != null and art.texture != null and art.texture.resource_path.ends_with("/" + cap_file),
			"%s uses %s" % [key.name, cap_file])
		var socket := key.get_node_or_null("Socket") as Panel
		_expect(socket != null and socket.is_visible_in_tree()
			and socket.get_theme_stylebox("panel") is StyleBoxTexture, "%s has a stationary shaped socket" % key.name)
		_expect(key.size.y == keys[0].size.y, "%s matches the other keys' height" % key.name)
		if i > 0:
			_expect(key.size.x < keys[i - 1].size.x, "%s stays clear of the window edge" % key.name)

	# Continue is unavailable without a save: the grey key, sunk.
	var cont: Button = keys[1]
	var no_save: bool = MetaProgress.most_recent_slot() == 0
	_expect(cont.disabled == no_save, "Continue is disabled exactly when there is no save")
	var cont_cap := cont.get_node("Cap") as Control
	if no_save:
		var cont_art := cont.get_node("Cap/CapArt") as TextureRect
		_expect(is_equal_approx(cont_cap.position.y, -SHIP_KEY.CAP_PRESSED_LIFT)
			and cont_art.texture.resource_path.ends_with("/console_menu_off.png"),
			"a disabled entry sits sunk on the grey key")
	# The shared helper swaps back to the lit cap when the key is enabled again.
	SHIP_KEY.set_disabled(cont, false)
	var lit := cont.get_node("Cap/CapArt") as TextureRect
	_expect(not cont.disabled and lit.texture.resource_path.ends_with("/console_menu.png")
		and is_equal_approx(cont_cap.position.y, -SHIP_KEY.CAP_LIFT), "re-enabling restores the lit key")
	var direct_buttons := menu.get_children().filter(func(child: Node) -> bool: return child is Button)
	_expect(direct_buttons == keys, "four primary keys remain in the left stack")
	var contact := menu.get_node("MenuFooter/Contact") as Button
	var manual := menu.get_node("MenuFooter/Manual") as Button
	var all_keys := keys + [contact, manual]
	var outside := Vector2(920, 320)
	for i in all_keys.size():
		var key: Button = all_keys[i]
		var center := key.get_global_rect().get_center()
		_move_pointer(center)
		await get_tree().create_timer(0.14).timeout
		_expect(get_viewport().gui_get_hovered_control() == key, "%s receives pointer input" % key.name)
		_expect_menu_faces(all_keys, key)
		var cap := key.get_node("Cap") as Control
		var travel := float(cap.get_meta("travel"))
		_expect(is_equal_approx(cap.position.y, -SHIP_KEY.CAP_HOVER_LIFT * travel), "%s lifts on hover" % key.name)
		_mouse_button(center, true)
		await get_tree().create_timer(0.09).timeout
		_expect(is_equal_approx(cap.position.y, -SHIP_KEY.CAP_PRESSED_LIFT * travel)
			and cap.modulate == SHIP_KEY.PRESSED_TINT, "%s sinks and darkens while held" % key.name)
		_expect_menu_faces(all_keys, key)
		_move_pointer(outside)
		_mouse_button(outside, false)
		await get_tree().create_timer(0.30).timeout
		_expect_menu_faces(all_keys, null)
		_expect(is_equal_approx(cap.position.y, -SHIP_KEY.CAP_LIFT * travel) and cap.modulate == Color.WHITE,
			"%s returns to its original depth" % key.name)
	SHIP_KEY.set_disabled(cont, no_save, "console_menu_off")
	if no_save:
		_move_pointer(cont.get_global_rect().get_center())
		await get_tree().create_timer(0.12).timeout
		_expect_menu_faces(all_keys, null)
		_expect(is_zero_approx(cont_cap.position.y), "disabled Continue stays sunk under the mouse")

	# Move from mouse to keyboard and back without leaving a second painted key behind.
	_move_pointer(contact.get_global_rect().get_center())
	contact.grab_focus()
	_tab()
	await get_tree().process_frame
	await get_tree().process_frame
	_expect(manual.has_focus(true), "Tab reaches the manual with visible focus")
	_expect_menu_faces(all_keys, manual)
	_move_pointer((keys[2] as Button).get_global_rect().get_center())
	await get_tree().process_frame
	await get_tree().process_frame
	_expect_menu_faces(all_keys, keys[2])
	var footer_rect := (menu.get_node("MenuFooter") as Control).get_rect()
	_expect(footer_rect.end.is_equal_approx(menu.size - Vector2(54, 48))
		and contact.position.x < manual.position.x, "the two utility keys share the bottom-right margin")
	await _click(contact)
	var dialog := menu.get_node_or_null("ContactDialog") as Control
	_expect(dialog != null and dialog.visible
		and (dialog.find_child("ContactMessage", true, false) as Label).text == tr("MENU_CONTACT_PLAYTEST"),
		"Contact shows the localized playtest channel")
	if dialog != null:
		await _click(dialog.find_child("CloseContact", true, false))
		await get_tree().process_frame
	await _click(manual)
	var guide := menu.get_node_or_null("RulesLayer")
	_expect(guide != null, "the bottom-right manual opens the onboard rules")
	if guide != null:
		await _click(guide.find_child("ManualClose", true, false))
		await get_tree().process_frame

	await _click(keys[0])
	var picker := menu.get("_modal_layer") as CanvasLayer
	_expect(picker != null and picker.visible, "clicking New Game opens the slot picker")
	if picker != null:
		var manage := picker.find_child("ManageSaves", true, false) as Button
		_expect(manage != null, "save management is available from the picker")
		if manage != null:
			await _click(manage)
			var saves := menu.get("_modal_layer") as CanvasLayer
			_expect(saves != null and not is_instance_valid(picker) and saves.visible,
				"clicking Manage Saves opens the save manager")
			if saves != null:
				saves.queue_free()
		else:
			picker.queue_free()
	await get_tree().process_frame

	await _click(keys[2])
	var settings := menu.get_node_or_null("SettingsLayer") as CanvasLayer
	_expect(settings != null and settings.visible, "clicking Settings opens the shared overlay")
	if settings != null:
		var choices := settings.find_children("*", "Button", true, false)
		for language in ["中文", "English"]:
			_expect(choices.any(func(choice: Button) -> bool: return choice.text == language),
				"%s can be selected in the Settings overlay" % language)

	# Deleting a save rebuilds the menu in the same frame.
	menu.call("_rebuild")
	await get_tree().process_frame
	var rebuilt := menu.get_node_or_null("MenuContinue") as Button
	_expect(rebuilt != null and rebuilt.disabled == no_save,
		"the rebuilt menu restores the named Continue key and its save state")
	_finish(menu)


func _expect_menu_faces(keys: Array, active: Button) -> void:
	for i in keys.size():
		var key: Button = keys[i]
		var label := key.find_children("*", "Label", true, false)[0] as Label
		var lit := key == active
		var filename := "console_menu.png" if i < 4 else "console_utility.png"
		if key.disabled:
			filename = "console_menu_off.png"
		elif lit:
			filename = ["console_menu_primary.png", "console_menu_mint.png", "console_menu_mint.png",
				"console_menu_mint.png", "console_utility_mint.png", "console_utility_mint.png"][i]
		var art := key.get_node("Cap/CapArt") as TextureRect
		_expect(art.texture.resource_path.get_file() == filename, "%s shows %s" % [key.name, filename])
		if key.disabled:
			continue
		var ink := Color("#172a38")
		_expect(label.get_theme_color("font_color") == (ink if lit else Color("#c0eedf")),
			"%s uses contrasting text" % key.name)
		if i >= 4:
			var icon := label.get_parent().get_child(0) as TextureRect
			_expect(icon.self_modulate == (ink if lit else Color.WHITE), "%s icon follows its text" % key.name)


func _move_pointer(point: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	get_viewport().push_input(motion, true)


func _mouse_button(point: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.position = point
	event.global_position = point
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	get_viewport().push_input(event, true)


func _tab() -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_TAB
		event.pressed = down
		get_viewport().push_input(event, true)


func _click(button: Button) -> void:
	var point := button.get_global_rect().get_center()
	_move_pointer(point)
	for down in [true, false]:
		_mouse_button(point, down)
		await get_tree().process_frame


func _finish(menu: Node) -> void:
	menu.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	_expect(T.kit_skin == "", "leaving the title screen restores the wasteland kit")
	if failures.is_empty():
		print("[OK] main menu ship keys passed")
		get_tree().quit(0)
		return
	push_error("main menu ship keys failed: %s" % "; ".join(failures))
	get_tree().quit(1)

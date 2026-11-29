extends Node

## The title menu's four entries are ship console keys (owner, 2026-11-28; they were
## rust and cream plates): New Game is the yellow key, Continue / Settings / Quit are
## mint keys, all the same size, in the order New Game, Continue, Settings, Quit. Keys
## lift on hover, sink on press and spring back; Continue without a save sits sunk.
## The corner buttons are yellow ship plaques, and the ship kit skin is on only while
## the title screen is up.

const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const S = preload("uid://fkx0uegvv1ot")  # res://ui/common/theme/ship_theme.gd
const SHIP_KEY = preload("uid://i0u4tyxxpo2v")  # res://ui/common/ship_console_key.gd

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
	var menu = load("uid://dnjlmt1repvjw").instantiate()
	add_child(menu)
	for i in 4:
		await get_tree().process_frame
	_expect(T.kit_skin == "ship", "the title screen sets the ship kit skin")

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
		var cap_file := "console_menu_primary.png" if i == 0 else "console_menu.png"
		if key.disabled:  # Continue without a save
			cap_file = "console_menu_off.png"
		_expect(art != null and art.texture != null and art.texture.resource_path.ends_with("/" + cap_file),
			"%s uses %s" % [key.name, cap_file])
		_expect(key.get_node_or_null("Socket") is Panel, "%s sits in a socket" % key.name)
		_expect(key.size == keys[0].size, "%s matches the other keys' size" % key.name)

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
	SHIP_KEY.set_disabled(cont, no_save, "console_menu_off")

	# Hover lifts, press sinks, release springs back to rest.
	var quit: Button = keys[3]
	var cap := quit.get_node("Cap") as Control
	_expect(is_equal_approx(cap.position.y, -SHIP_KEY.CAP_LIFT), "a key rests lifted")
	quit.mouse_entered.emit()
	await get_tree().create_timer(0.2).timeout
	_expect(is_equal_approx(cap.position.y, -SHIP_KEY.CAP_HOVER_LIFT), "hover lifts the key")
	quit.button_down.emit()
	await get_tree().create_timer(0.15).timeout
	_expect(cap.position.y > -SHIP_KEY.CAP_LIFT + 4.0, "pressing sinks the key")
	quit.button_up.emit()
	quit.mouse_exited.emit()
	await get_tree().create_timer(0.4).timeout
	_expect(is_equal_approx(cap.position.y, -SHIP_KEY.CAP_LIFT) and cap.modulate == Color.WHITE,
		"releasing springs the key back to rest")

	for corner_name in ["LanguageButton", "SettingsButton"]:
		var corner := menu.get_node_or_null(corner_name) as Button
		_expect(corner != null, "%s exists" % corner_name)
		if corner == null:
			continue
		var box := corner.get_theme_stylebox("normal") as StyleBoxFlat
		_expect(box != null and box.bg_color == S.YELLOW, "%s is a yellow ship plaque" % corner_name)
		var icon := corner.find_child("Icon", true, false) as TextureRect
		_expect(icon != null and icon.texture != null, "%s shows its icon" % corner_name)
	_finish(menu)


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

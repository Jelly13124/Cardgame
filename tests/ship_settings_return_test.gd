## Changing locale from the ship's pause menu must not reroll a shop shelf,
## restore a sold item, spend Scrip twice, or send the player back to the bridge.
extends Node

const HOME = preload("uid://c6bvuu6kbx0pq")  # res://ui/base/home_base_scene.tscn
const TEST_ROOT = preload("uid://c5pfll7nw68un")  # res://tests/support/test_save_root.gd
var failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _expect(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)


func _escape() -> void:
	var event := InputEventAction.new()
	event.action = "ui_cancel"
	event.pressed = true
	get_viewport().push_input(event, true)
	await get_tree().process_frame
	event.pressed = false
	get_viewport().push_input(event, true)
	await get_tree().process_frame


func _run() -> void:
	reparent(get_tree().root)
	TEST_ROOT.use("ship_settings_return")
	Settings.set_language("zh")
	MetaProgress.reset_for_new_game(1)
	MetaProgress.add_scrap(100)
	MetaProgress.unlock_building("market")
	MetaProgress.add_caps(300)
	get_tree().change_scene_to_packed(HOME)
	await get_tree().scene_changed
	var home := get_tree().current_scene
	(home.find_child("RoomTab_shop", true, false) as Button).pressed.emit()
	home.call("_finish_slide")
	var shop := home.get_node("BuildingOverlay").get_child(0)
	var tile := shop.find_child("MarketToolTile_*", true, false)
	var offer := tile.find_children("*", "Button", true, false)[0] as Button
	offer.pressed.emit()
	var checkout: int = MetaProgress.caps
	var visit: Dictionary = shop.current_visit().duplicate(true)
	_expect(checkout < 300 and visit.sold_tools.size() == 1, "the test bought a tool")
	(home.find_child("ShipSettingsButton", true, false) as Button).pressed.emit()
	(home.find_child("PAUSE_SETTINGS", true, false) as Button).pressed.emit()
	for key: Button in home.get_node("PauseLayer").find_children("*", "Button", true, false):
		if key.text == "English":
			key.pressed.emit()
			break
	await get_tree().process_frame
	_expect(Settings.language == "en", "language switch in the shared settings panel")
	await _escape()
	_expect(home.has_node("PauseLayer") and home.find_child("PAUSE_RESUME", true, false) != null, "Esc leaves settings at the pause menu")
	await _escape()
	for frame in 30:
		if not is_instance_valid(home) and get_tree().current_scene != null:
			break
		await get_tree().process_frame
	var reopened := get_tree().current_scene
	_expect(is_instance_valid(reopened) and reopened.get("current_room") == "shop", "same shop reopened")
	if is_instance_valid(reopened) and reopened.has_node("BuildingOverlay"):
		var shelf := reopened.get_node("BuildingOverlay").get_child(0)
		_expect(shelf.current_visit() == visit, "the same stock and sold markers survive")
		_expect(MetaProgress.caps == checkout, "the balance survives the UI rebuild")
		var tab := reopened.find_child("RoomTab_shop", true, false).get_node("Contents/TabLabel") as Label
		_expect(tab.text == "Company Shop", "the live ship bar uses the selected locale")
	await get_tree().create_timer(0.55).timeout
	TEST_ROOT.release()
	if failures.is_empty():
		print("[OK] ship locale and shop visit round trip")
	else:
		push_error("Ship settings return failed: " + ", ".join(failures))
	get_tree().quit(0 if failures.is_empty() else 1)

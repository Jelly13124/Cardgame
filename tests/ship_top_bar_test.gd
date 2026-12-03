extends Node

## Ship top bar (2026-11-26): currencies left, five room tabs in order, gear
## right; locked rooms show a padlock but stay clickable; theme tokens hold.

const TEST_SAVE_ROOT = preload("uid://c5pfll7nw68un")  # res://tests/support/test_save_root.gd
const SHIP_TOP_BAR = preload("uid://cvwhruhnmfg4c")  # res://ui/base/ship_top_bar.gd
const S = preload("uid://fkx0uegvv1ot")  # res://ui/common/theme/ship_theme.gd

var failures: PackedStringArray = []
var _original_buildings: Dictionary
var _original_caps: int


func _ready() -> void:
	TEST_SAVE_ROOT.use("ship_top_bar_test")
	call_deferred("_run")


func _exit_tree() -> void:
	TEST_SAVE_ROOT.release()


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	failures.append(message)
	print("[FAIL] ", message)


func _run() -> void:
	_original_buildings = MetaProgress.buildings.duplicate(true)
	_original_caps = MetaProgress.caps
	MetaProgress.buildings = {}
	MetaProgress.caps = 321

	# Theme tokens.
	var states := ["normal", "hover", "active", "locked"]
	var fills: Array[Color] = []
	for state in states:
		var box := S.tab_box(state)
		_expect(box.border_color == S.INK and box.border_width_bottom >= 3, "tab %s has an ink border" % state)
		_expect(not fills.has(box.bg_color), "tab %s has its own fill" % state)
		fills.append(box.bg_color)
	for room_id in SHIP_TOP_BAR.ROOM_ORDER:
		_expect(S.tab_icon(room_id) != null, "tab icon exists for %s" % room_id)
		_expect(S.room_art(room_id) != null, "room painting exists for %s" % room_id)

	var bar = SHIP_TOP_BAR.new()
	add_child(bar)
	await get_tree().process_frame
	await get_tree().process_frame

	_expect(bar.size.y == S.BAR_HEIGHT, "bar height is S.BAR_HEIGHT")
	var last_x := -1.0
	for room_id in SHIP_TOP_BAR.ROOM_ORDER:
		var tab := bar.find_child("RoomTab_%s" % room_id, true, false) as Button
		_expect(tab != null, "tab %s exists" % room_id)
		if tab == null:
			continue
		_expect(tab.global_position.x > last_x, "tab %s follows the room order" % room_id)
		last_x = tab.global_position.x
	var medical_lock := bar.find_child("RoomTabLock_medical", true, false) as Control
	_expect(medical_lock != null and medical_lock.visible, "locked medical bay shows a padlock")
	var storage_lock := bar.find_child("RoomTabLock_storage", true, false) as Control
	_expect(storage_lock == null or not storage_lock.visible, "storage never shows a padlock")
	var bridge_lock := bar.find_child("RoomTabLock_bridge", true, false) as Control
	_expect(bridge_lock == null or not bridge_lock.visible, "bridge never shows a padlock")

	var picked: Array = []
	bar.room_selected.connect(func(room_id: String) -> void: picked.append(room_id))
	(bar.find_child("RoomTab_medical", true, false) as Button).pressed.emit()
	_expect(picked == ["medical"], "a locked tab still emits room_selected")

	bar.set_active_room("shop")
	var shop := bar.find_child("RoomTab_shop", true, false) as Button
	_expect(shop.get_meta("tab_state", "") == "active", "set_active_room marks the shop tab active")
	var medical := bar.find_child("RoomTab_medical", true, false) as Button
	_expect(medical.get_meta("tab_state", "") == "locked", "the locked medical tab uses the locked style")

	var caps := bar.find_child("CapsPill", true, false)
	var amount := caps.find_child("Amount", true, false) as Label if caps != null else null
	_expect(amount != null and amount.text == "321", "the Scrip readout shows the saved ship balance")

	MetaProgress.buildings = {"clinic": 1}
	MetaProgress.emit_signal("buildings_changed")
	await get_tree().process_frame
	_expect(not medical_lock.visible, "unlocking the clinic clears the medical bay padlock")

	bar.queue_free()
	await _test_localized_tabs()
	MetaProgress.buildings = _original_buildings
	MetaProgress.caps = _original_caps
	if failures.is_empty():
		print("[OK] ship top bar passed")
		get_tree().quit(0)
		return
	push_error("ship top bar failed: %s" % "; ".join(failures))
	get_tree().quit(1)


func _test_localized_tabs() -> void:
	var original_locale := TranslationServer.get_locale()
	for locale in ["en", "zh"]:
		TranslationServer.set_locale(locale)
		var bar := SHIP_TOP_BAR.new()
		add_child(bar)
		await get_tree().process_frame
		await get_tree().process_frame
		for room_id in SHIP_TOP_BAR.ROOM_ORDER:
			var tab := bar.find_child("RoomTab_%s" % room_id, true, false) as Button
			var contents := tab.get_node("Contents") as HBoxContainer
			_expect(tab.size.x >= contents.get_combined_minimum_size().x, "%s room label fits in %s" % [room_id, locale])
		var gear := bar.find_child("ShipSettingsButton", true, false) as Button
		_expect(gear.get_global_rect().end.x <= get_viewport().get_visible_rect().end.x, "settings remains on screen in %s" % locale)
		bar.queue_free()
		await get_tree().process_frame
	TranslationServer.set_locale(original_locale)

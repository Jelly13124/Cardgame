extends Node

## Ship base rooms (2026-11-26): the base boots on the bridge, locked rooms show
## only the repair panel, repairing opens the room, Esc returns to the bridge,
## fast tab clicks leave no half-open room, bounty notes show progress, and the
## base draws its panels with the ship kit only while it is on screen.
## 2026-11-28 (Outpost retired): the job board is always open, the bridge's
## command terminal sells starting Caps, and storage sells the safe-cell and
## backpack upgrades, all with no building gate.

const TEST_SAVE_ROOT = preload("uid://c5pfll7nw68un")  # res://tests/support/test_save_root.gd
const HOME_BASE = preload("uid://c6bvuu6kbx0pq")  # res://ui/base/home_base_scene.tscn
const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const SHIP_KEY = preload("uid://i0u4tyxxpo2v")  # res://ui/common/ship_console_key.gd
const S = preload("uid://fkx0uegvv1ot")  # res://ui/common/theme/ship_theme.gd

var failures: PackedStringArray = []
var _saved: Dictionary = {}


func _ready() -> void:
	TEST_SAVE_ROOT.use("ship_base_rooms_test")
	call_deferred("_run")


func _exit_tree() -> void:
	TEST_SAVE_ROOT.release()


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	failures.append(message)
	print("[FAIL] ", message)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _settle(home: Node) -> void:
	home.call("_finish_slide")
	await _frames(3)


func _press_escape() -> void:
	var ev := InputEventAction.new()
	ev.action = "ui_cancel"
	ev.pressed = true
	get_viewport().push_input(ev)
	await _frames(2)


func _run() -> void:
	for key in ["buildings", "scrap", "caps", "upgrades", "active_bounties", "bounty_shelf", "bounty_shelf_date"]:
		var value = MetaProgress.get(key)
		_saved[key] = value.duplicate(true) if value is Dictionary or value is Array else value
	RunManager.is_run_active = false
	MetaProgress.buildings = {}
	MetaProgress.upgrades = {}
	MetaProgress.caps = 0
	MetaProgress.scrap = 0
	MetaProgress.bounty_shelf_date = Time.get_date_string_from_system()
	MetaProgress.active_bounties = [{"id": "base:elite_purge", "progress": 1}]

	var home := HOME_BASE.instantiate()
	add_child(home)
	await _frames(4)

	_expect(home.get("current_room") == "bridge", "the base boots on the bridge")
	_expect(home.find_child("DepartHotspot", true, false) is Button, "the bridge has the depart hotspot")
	_expect(home.find_child("JobBoard", true, false) is Button, "the bridge has the job board")
	_expect(home.find_child("StartRunButton", true, false) == null, "launch moved off the base")
	_expect(home.find_child("SeedField", true, false) == null, "seed moved off the base")
	# Tech feel (2026-11-27): screens type their text in and never take input.
	var planet_screen := home.find_child("ScreenPlanetLabel", true, false) as Label
	await get_tree().create_timer(1.0).timeout
	_expect(planet_screen != null and is_equal_approx(planet_screen.visible_ratio, 1.0), "the wall screen finishes typing")
	var lines_ok := true
	for node in home.find_children("*Scanlines", "Control", true, false):
		lines_ok = lines_ok and (node as Control).mouse_filter == Control.MOUSE_FILTER_IGNORE
	_expect(lines_ok and home.find_children("*Scanlines", "Control", true, false).size() >= 3, "screens carry input-free scanlines")
	# Pressable keys (2026-11-27): the cap sinks on press and springs back exactly.
	var depart_key := home.find_child("DepartHotspot", true, false) as Button
	var cap := depart_key.get_node_or_null("Cap") as Control if depart_key != null else null
	_expect(cap != null and is_equal_approx(cap.position.y, -SHIP_KEY.CAP_LIFT), "the depart key rests lifted")
	if cap != null:
		depart_key.button_down.emit()
		await get_tree().create_timer(0.1).timeout
		_expect(cap.position.y > -SHIP_KEY.CAP_LIFT + 4.0, "pressing sinks the depart key")
		depart_key.button_up.emit()
		await get_tree().create_timer(0.4).timeout
		_expect(is_equal_approx(cap.position.y, -SHIP_KEY.CAP_LIFT) and cap.modulate == Color.WHITE,
			"releasing springs the key back to rest")
	# Console (2026-11-27): one depart button plus two keys; no bottom-right buttons.
	_expect(home.find_child("CharacterKey", true, false) is Button, "the console has the staff-file key")
	_expect(home.find_child("GalleryKey", true, false) is Button, "the console has the database key")
	_expect(home.find_child("BottomRightNav", true, false) == null, "no floating Character/Gallery buttons")
	(home.find_child("CharacterKey", true, false) as Button).pressed.emit()
	await _frames(2)
	var wl0 := home.get_node_or_null("WindowLayer")
	_expect(wl0 != null and wl0.get_node_or_null("CharacterWindow") != null, "the staff-file key opens the character window")
	if wl0 != null:
		wl0.queue_free()
		await _frames(2)
	var notes := home.find_children("BountyNote", "", true, false)
	_expect(notes.size() == 1, "one held bounty shows one note (got %d)" % notes.size())
	if notes.size() == 1:
		var progress := notes[0].find_child("NoteProgress", true, false) as Label
		var target := int(MetaProgress.get_bounty_data("base:elite_purge").get("objective", {}).get("count", 1))
		_expect(progress != null and progress.text == "1/%d" % target, "the note shows live progress")

	# Command terminal (screen B): starting Caps, bought with Caps, no gate.
	var command_buy := home.find_child("CommandBuyButton", true, false) as Button
	_expect(command_buy != null and command_buy.disabled, "the command terminal sells starting Caps, greyed when broke")
	MetaProgress.caps = 500
	MetaProgress.emit_signal("caps_changed", MetaProgress.caps)
	await _frames(2)
	command_buy = home.find_child("CommandBuyButton", true, false) as Button
	_expect(command_buy != null and not command_buy.disabled, "enough Caps lights the buy key")
	if command_buy != null:
		command_buy.pressed.emit()
		await _frames(2)
	_expect(MetaProgress.get_upgrade_level("base:command_center") == 1 and MetaProgress.caps == 450,
		"buying on the terminal raises starting Caps one level for 50 Caps")
	var effect := home.find_child("CommandEffect", true, false) as Label
	_expect(effect != null and effect.text == "+50 → +120", "the terminal shows the bonus now and next: %s" % (effect.text if effect else "-"))

	# Locked room -> repair panel only.
	home.call("select_room", "medical")
	await _settle(home)
	var panel := home.find_child("RoomRepairPanel", true, false)
	_expect(panel != null, "a locked medical bay shows the repair panel")
	_expect(home.get_node_or_null("BuildingOverlay") == null, "a locked room opens no building screen")
	var repair := home.find_child("RepairButton", true, false) as Button
	var short := home.find_child("RepairShortfallLabel", true, false) as Label
	_expect(short != null and not short.text.is_empty(), "too little Scrap shows the shortfall")
	if repair != null:
		repair.pressed.emit()
		await _frames(2)
	_expect(MetaProgress.get_building_tier("clinic") == 0, "a failed repair keeps the room locked")

	MetaProgress.scrap = MetaProgress.next_building_cost("clinic")
	repair = home.find_child("RepairButton", true, false) as Button
	if repair != null:
		repair.pressed.emit()
	await _settle(home)
	_expect(MetaProgress.get_building_tier("clinic") == 1, "repairing unlocks the clinic")
	var overlay := home.get_node_or_null("BuildingOverlay")
	_expect(overlay != null, "the repaired room opens its screen")
	if overlay != null:
		var screen := overlay.get_child(0)
		_expect(screen.get("ship_mode") == true, "the room screen runs in ship mode")
		var close := overlay.find_child("BuildingCloseButton", true, false) as Control
		_expect(close != null and not close.visible, "ship rooms hide the building close button")
		# Ship skin (2026-11-27): room panels use the ship kit; the room name and
		# Caps live only in the ship top bar.
		var upgrade := overlay.find_child("BuildingUpgradeButton", true, false) as Button
		var face := upgrade.get_node_or_null("ActionVisuals/Face") as NinePatchRect if upgrade != null else null
		_expect(face != null and face.texture != null and face.texture.resource_path.contains("/kit_ship/"),
			"room buttons use the ship kit")
		var caps := overlay.find_child("BuildingCapsBalance", true, false) as Control
		_expect(caps != null and not caps.is_visible_in_tree(), "the room does not repeat the Caps balance")
	_expect(home.find_child("RoomRepairPanel", true, false) == null, "the repair panel is gone after repair")

	await _press_escape()
	await _settle(home)
	_expect(home.get("current_room") == "bridge", "Esc in a room returns to the bridge")
	_expect(home.get_node_or_null("BuildingOverlay") == null, "returning to the bridge frees the room screen")
	_expect(home.get_node_or_null("PauseLayer") == null, "Esc in a room does not open pause")

	# Fast clicks: workshop (locked) then storage then bridge.
	MetaProgress.buildings["forge"] = 1
	home.call("select_room", "workshop")
	home.call("select_room", "storage")
	await _settle(home)
	var wl := home.get_node_or_null("WindowLayer")
	_expect(wl != null and wl.get_node_or_null("ForgeWindow") == null, "a fast switch leaves no forge window")
	_expect(wl != null and wl.get_node_or_null("StashWindow") != null, "storage opens the stash window")
	var strip := wl.find_child("StorageUpgradeStrip", true, false) if wl != null else null
	_expect(strip != null and strip.find_child("UpgradeRow_blacksmith", false, false) != null
		and strip.find_child("UpgradeRow_backpack", false, false) != null,
		"storage sells the safe-cell and backpack upgrades")
	if wl != null:
		var bottom := home.get_viewport().get_visible_rect().size.y
		for window_name in ["StashWindow", "CharacterWindow"]:
			var win := wl.get_node_or_null(window_name) as Control
			_expect(win != null and win.position.y >= S.BAR_HEIGHT and win.position.y + win.size.y <= bottom,
				"%s fits below the ship top bar" % window_name)
	_expect(T.panel_header() == T.SHIP_PANEL_HEADER, "ship panels use the teal section-header ink")
	home.call("select_room", "bridge")
	await _settle(home)
	_expect(home.get_node_or_null("WindowLayer") == null, "the bridge has no room windows left")
	_expect(home.find_child("BridgeRoom", true, false).visible, "the bridge is visible again")

	# The job board is always open (no Outpost to repair): it opens the bounty
	# shelf over the bridge, with no building upgrade button, and Esc closes it.
	_expect(home.find_child("JobBoardBoarded", true, false) == null, "the job board is never offline")
	(home.find_child("JobBoard", true, false) as Button).pressed.emit()
	await _frames(3)
	var board_overlay := home.get_node_or_null("BuildingOverlay")
	_expect(board_overlay != null and board_overlay.find_child("JobBoardBountyPanel", true, false) != null,
		"clicking the board opens the bounty shelf with nothing to repair")
	if board_overlay != null:
		var board_upgrade := board_overlay.find_child("BuildingUpgradeButton", true, false) as Control
		_expect(board_upgrade != null and not board_upgrade.visible, "the job board has no building upgrade")
		var title := board_overlay.find_child("BuildingTopBarTitle", true, false) as Label
		_expect(title != null and title.text == tr("UI_SHIP_BOARD_TITLE"), "the board screen is titled Bounties")
	await _press_escape()
	await _frames(2)
	_expect(home.get_node_or_null("BuildingOverlay") == null and home.get("current_room") == "bridge",
		"Esc closes the bounty shelf and stays on the bridge")

	_expect(T.kit_skin == "ship", "the base sets the ship kit skin")
	home.queue_free()
	await _frames(2)
	_expect(T.kit_skin == "", "leaving the base restores the wasteland kit")
	_expect(T.panel_header() == T.PANEL_HEADER, "leaving the base restores the rust section headers")
	for key in _saved:
		MetaProgress.set(key, _saved[key])
	MetaProgress.emit_signal("buildings_changed")
	if failures.is_empty():
		print("[OK] ship base rooms passed")
		get_tree().quit(0)
		return
	push_error("ship base rooms failed: %s" % "; ".join(failures))
	get_tree().quit(1)

extends Node

## Planet select (2026-11-26): only Rust Town is open, contract levels above the
## unlocked maximum cannot be picked, the rule list follows the level, an invalid
## seed blocks the launch, and Esc closes the screen.

const TEST_SAVE_ROOT = preload("uid://c5pfll7nw68un")  # res://tests/support/test_save_root.gd
const HOME_BASE = preload("uid://c6bvuu6kbx0pq")  # res://ui/base/home_base_scene.tscn
const PLANET_SELECT = preload("uid://dhsgokhdn54ol")  # res://ui/base/planet_select.gd
const CONSOLE = preload("uid://cdx4fac7r0om2")  # res://ui/base/facility_console.gd
const ACTS = preload("uid://c7qo73muxvmd4")  # res://core/run/acts.gd
const MODEL_DB = preload("uid://8k42t37sefpw")  # res://core/content/model_db.gd

var failures: PackedStringArray = []
var _saved_max := 0
var _saved_pending := 0


func _ready() -> void:
	TEST_SAVE_ROOT.use("planet_select_test")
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


func _run() -> void:
	_saved_max = MetaProgress.max_ascension
	_saved_pending = RunManager.pending_ascension
	RunManager.is_run_active = false
	MetaProgress.max_ascension = 2
	RunManager.pending_ascension = 0

	var home := HOME_BASE.instantiate()
	add_child(home)
	await _frames(3)
	(home.find_child("DepartHotspot", true, false) as Button).pressed.emit()
	await _frames(3)
	var layer := home.get_node_or_null(PLANET_SELECT.LAYER_NAME)
	_expect(layer is CanvasLayer, "the depart hotspot opens planet select")
	var screen := layer.get_child(0) if layer != null else null
	if screen == null:
		_finish()
		return

	var launch := screen.find_child("StartRunButton", true, false) as Button
	var face := launch.get_theme_stylebox("normal") as StyleBoxFlat
	var pressed := launch.get_theme_stylebox("pressed") as StyleBoxFlat
	_expect(face != null and face.bg_color == CONSOLE.GOLD and pressed != null
		and pressed.border_width_bottom < face.border_width_bottom,
		"launch uses the gold console key and depresses when pressed")
	_expect(not (screen.find_child("PlanetNode_0", true, false) as Button).disabled, "Rust Town is open")
	for i in range(1, 5):
		_expect((screen.find_child("PlanetNode_%d" % i, true, false) as Button).disabled, "planet %d is locked" % i)
	# Planet portraits (2026-11-28): planets 0-2 have art, 3-4 keep the plain disc.
	for i in range(5):
		var node := screen.find_child("PlanetNode_%d" % i, true, false) as Button
		var art := node.get_node_or_null("PlanetArt") as TextureRect
		if i <= 2:
			_expect(art != null and art.texture != null, "planet %d shows its portrait" % i)
		else:
			_expect(art == null, "planet %d has no portrait yet" % i)
	var locked_art := screen.find_child("PlanetNode_1", true, false).get_node_or_null("PlanetArt") as TextureRect
	_expect(locked_art != null and locked_art.modulate.v < 0.6, "a locked portrait is dimmed")
	var open_node := screen.find_child("PlanetNode_0", true, false) as Button
	_expect(open_node.get_node_or_null("PlanetGlowRing") != null, "the open planet has a glow ring")
	open_node.grab_focus()
	open_node.pressed.emit()
	_expect((screen.find_child("ContractButton_0", true, false) as Button).has_focus(),
		"inspecting an open destination focuses its current contract")
	open_node.mouse_entered.emit()
	open_node.mouse_exited.emit()
	await get_tree().create_timer(0.3).timeout
	_expect(open_node.scale.is_equal_approx(Vector2.ONE), "the open planet returns to rest scale after hover")
	_expect((screen.find_child("ContractButton_3", true, false) as Button).disabled, "A3 is locked at max 2")
	_expect(not (screen.find_child("ContractButton_2", true, false) as Button).disabled, "A2 is open at max 2")

	var rules := screen.find_child("ContractRules", true, false) as VBoxContainer
	_expect(rules != null and rules.get_child_count() == 1, "A0 shows the single no-rules line")
	var previous_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("zh")
	(screen.find_child("ContractButton_2", true, false) as Button).pressed.emit()
	await _frames(2)
	_expect(RunManager.pending_ascension == 2, "picking A2 sets the pending contract level")
	var names := rules.find_children("*", "Label", true, false)
	_expect(names.any(func(label: Label) -> bool: return label.text == tr("UI_PLANET_RULE_A1_TOUGH_ENEMIES_DESC")),
		"the selected contract shows the translated rule text in Chinese")
	TranslationServer.set_locale(previous_locale)
	var live := 0
	for child in rules.get_children():
		if not child.is_queued_for_deletion():
			live += 1
	_expect(live == 2, "A2 lists two rules (got %d)" % live)

	var field := screen.find_child("SeedField", true, false) as LineEdit
	field.text = " testseedo1 "
	var change := screen.find_child("ChangeHero", true, false) as Button
	_expect(change != null and not change.disabled, "a one-employee roster can still be opened")
	if change != null:
		await _check_hero_picker(screen, change)
	_expect(field.text == " testseedo1 " and screen.call("current_contract") == 2,
		"the picker preserves the typed seed and chosen contract")
	_expect(screen.call("resolve_seed_input") == {"ok": true, "seed": "TESTSEED01"}, "typed seed is canonical")
	field.text = "bad seed!"
	(screen.find_child("StartRunButton", true, false) as Button).pressed.emit()
	await _frames(2)
	_expect(not RunManager.is_run_active, "an invalid seed does not start a run")
	_expect(bool(field.get_meta("seed_invalid", false)), "an invalid seed is flagged on the field")
	_expect(field.has_focus() and (screen.find_child("SeedError", true, false) as Label).is_visible_in_tree(),
		"the order gives keyboard focus and a visible explanation to an invalid seed")

	var ev := InputEventAction.new()
	ev.action = "ui_cancel"
	ev.pressed = true
	get_viewport().push_input(ev)
	await _frames(3)
	_expect(home.get_node_or_null(PLANET_SELECT.LAYER_NAME) == null, "Esc closes planet select")
	_expect(home.get_node_or_null("PauseLayer") == null, "Esc on planet select does not open pause")
	_expect((home.find_child("DepartHotspot", true, false) as Button).has_focus(),
		"returning restores focus to the bridge departure key")
	# Keep the test runner alive while the normal game transition replaces the ship.
	home.reparent(get_tree().root)
	get_tree().current_scene = home
	var order := PLANET_SELECT.open(home)
	(order.find_child("SeedField", true, false) as LineEdit).text = "testseedo1"
	(order.find_child("StartRunButton", true, false) as Button).pressed.emit()
	_expect(RunManager.is_run_active and RunManager.current_hero_id == "base:cowboy_bill"
		and RunManager.ascension == 2 and RunManager.run_seed() == "TESTSEED01",
		"launch hands the assigned employee, chosen contract and canonical seed to the run")
	await get_tree().create_timer(0.75).timeout
	var scene := get_tree().current_scene
	_expect(scene != null and scene.scene_file_path == PLANET_SELECT.MAP_PACKED.resource_path,
		"a valid landing order enters the actual map scene")
	_finish()


func _check_hero_picker(screen: Control, change: Button) -> void:
	var previous_hero := RunManager.pending_hero_id
	change.pressed.emit()
	var picker := screen.get_node("DispatchHeroPicker")
	_expect(picker.roster == ["base:cowboy_bill"] and picker.find_child("HeroChoices", true, false) == null,
		"the demo shows the currently available employee")
	var cancel := InputEventAction.new()
	cancel.action = "ui_cancel"
	cancel.pressed = true
	get_viewport().push_input(cancel)
	await _frames(2)
	_expect(not is_instance_valid(picker) and change.has_focus() and RunManager.pending_hero_id == previous_hero,
		"Escape returns to the same order without assigning anyone")
	var previous_run := ACTS.active_run
	ACTS.active_run = "base:full"
	MODEL_DB.inject("character", "test", "relief", {"id": "relief", "name": "Relief Worker", "max_health": 60, "hand_draw": 4})
	change.pressed.emit()
	picker = screen.get_node("DispatchHeroPicker")
	var choices := picker.find_child("HeroChoices", true, false) as OptionButton
	var index: int = picker.roster.find("test:relief")
	_expect(choices != null and index >= 0, "new content enters the full deployment roster")
	if choices != null and index >= 0:
		choices.select(index)
		choices.item_selected.emit(index)
		_expect(RunManager.pending_hero_id == previous_hero, "browsing does not change the assignment")
		(picker.find_child("ConfirmEmployee", true, false) as Button).pressed.emit()
		await _frames(2)
		_expect(RunManager.pending_hero_id == "test:relief"
			and (screen.find_child("AssignedEmployee", true, false) as Label).text == "Relief Worker",
			"confirm commits the full employee ID and updates the order")
	else:
		picker.dismiss()
		await _frames(2)
	ACTS.active_run = previous_run
	MODEL_DB.remove("character", "test:relief")
	change.pressed.emit()
	picker = screen.get_node("DispatchHeroPicker")
	(picker.find_child("ConfirmEmployee", true, false) as Button).pressed.emit()
	await _frames(2)
	_expect(RunManager.pending_hero_id == "base:cowboy_bill" and change.has_focus(),
		"the single employee can be confirmed and focus returns to the order")


func _finish() -> void:
	MetaProgress.max_ascension = _saved_max
	RunManager.pending_ascension = _saved_pending
	if failures.is_empty():
		print("[OK] planet select passed")
		get_tree().quit(0)
		return
	push_error("planet select failed: %s" % "; ".join(failures))
	get_tree().quit(1)

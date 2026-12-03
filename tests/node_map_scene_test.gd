extends Node

## The map screen draws the whole act as a node map (ui/map/node_map_view.gd):
## one node control per map node, the current node's children available, the
## current node marked, a legend of the room types, the view scrolled to the
## current node, and guarded choosing (one move per pick, none in a peek).

const MAP_SCENE = preload("uid://d3x5b8wvg2q")  # res://ui/map/map_scene.tscn
const MAP_TRAVEL = preload("uid://0qgp786g5ulg")  # res://core/run/map_travel.gd
const ROOM_HISTORY = preload("uid://dncq1rmh5svt4")  # res://core/run/room_history.gd
const RUN_SAVE = preload("uid://dkhd2poukjb61")  # res://core/save/run_save.gd
const TEST_SAVE_ROOT = preload("uid://c5pfll7nw68un")  # res://tests/support/test_save_root.gd

var failures: PackedStringArray = []


func _ready() -> void:
	call_deferred("_run")


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	failures.append(message)
	print("[FAIL] ", message)


func _run() -> void:
	TEST_SAVE_ROOT.use("node_map_scene")
	RunManager.start_new_run("base:cowboy_bill", [], 0, "NODEMAP001")
	RunManager.generate_map()
	var map = await _open(false)
	var view = map.find_child("NodeMapView", true, false)
	_expect(view != null, "the map screen holds a NodeMapView")
	var start_id := ""
	for n in RunManager.map_data:
		if int(n.floor) == 0:
			start_id = str(n.id)
	_expect(_buttons(view).size() == RunManager.map_data.size(), "one node control per node (%d vs %d)" % [_buttons(view).size(), RunManager.map_data.size()])
	_expect(_available(view) == [start_id], "only the start is available on a fresh act (%s)" % [_available(view)])
	_expect(view.find_child("LegendEntries", true, false).get_child_count() == 8, "the legend lists 8 room types")
	# The wheel and drags reach the view over a node: nodes pass mouse events on
	# (headless runs do not route pushed mouse events, so the filter and the
	# view's own handler are checked directly).
	_expect(_buttons(view).all(func(b): return b.mouse_filter == Control.MOUSE_FILTER_PASS), "every node passes mouse events on to the map view")
	var before: float = view._scroll
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	view._gui_input(wheel)
	_expect(view._scroll > before, "the wheel scrolls the map (%.0f -> %.0f)" % [before, view._scroll])
	var before_map := JSON.stringify(RunManager.map_data)
	_expect(RunManager.enter_map_node(start_id)["ok"] and JSON.stringify(RunManager.map_data) == before_map, "RunManager.enter_map_node travels without changing the map")
	RunManager.state.current_node_id = ""
	RunManager.state.visited_node_ids.clear()
	RunManager.state.current_floor = 0
	await _check_relic_choice_layout(map)
	map.queue_free()
	await get_tree().process_frame

	_travel(start_id)
	map = await _open(false)
	view = map.find_child("NodeMapView", true, false)
	var here: Dictionary = RunManager.get_node_by_id(RunManager.current_node_id)
	var kids: Array = Array(here.children).map(func(c): return str(c))
	kids.sort()
	_expect(_available(view) == kids, "the available nodes are the current node's children (%s vs %s)" % [_available(view), kids])
	_expect(view.node_button(RunManager.current_node_id).state == "current", "the current node is marked")

	# a second choice while one resolves is ignored
	var first := str(here.children[0])
	var starting_hp := RunManager.current_health
	RunManager.modify_health(-4)
	RunManager.add_card_to_deck("base:reload")
	RunManager.add_gold(7)
	var received := RunManager.add_scrap_to_backpack(3)
	map._choose(first)
	if here.children.size() > 1:
		map._choose(str(here.children[1]))
	_expect(RunManager.current_node_id == first, "only the first choice travels (%s)" % RunManager.current_node_id)
	var history := ROOM_HISTORY.visit(RunManager.state, start_id)
	_expect(history.hp_in == starting_hp and history.hp_out == starting_hp - 4, "visit records the actual HP change")
	_expect(history.items.has({"kind": "card", "id": "base:reload", "delta": 1}), "a duplicate card gained has its real ID and quantity")
	_expect(history.items.has({"kind": "currency", "id": "gold", "delta": 7}) and history.items.has({"kind": "currency", "id": "scrap", "delta": received}), "visit records currency actually stored")
	RunManager.modify_health(-2)
	RunManager.save_run()
	_expect(RunManager.load_run(), "visit checkpoints reload")
	_expect(ROOM_HISTORY.visit(RunManager.state, start_id) == history, "an earlier visit survives a later HP change and disk round trip")
	_expect(ROOM_HISTORY.visit(RunManager.state, first).hp_in == starting_hp - 4, "the ongoing room retains its original arrival on resume")
	map.queue_free()
	await get_tree().process_frame

	# peek never travels
	var at: String = RunManager.current_node_id
	var peek = await _open(true)
	var pview = peek.find_child("NodeMapView", true, false)
	_expect(_buttons(pview).all(func(b): return not b.interactive), "peek nodes are not interactive")
	var past: Control = pview.node_button(start_id)
	past.grab_focus()
	_expect(Tooltip._visible and Tooltip._label.text.contains(str(starting_hp - 4)), "focusing a past room shows its measured HP in the battle peek")
	past.mouse_entered.emit()
	_expect(Tooltip._label.text.contains("+7") and RunManager.current_node_id == first, "hover shows currency and leaves the route untouched")
	var options: Array = RunManager.get_node_by_id(at).children
	if not options.is_empty():
		peek._choose(str(options[0]))
	_expect(RunManager.current_node_id == at, "a peek never travels")
	peek.queue_free()
	await get_tree().process_frame

	# current node is in view
	while RunManager.current_floor < 9:
		var cur: Dictionary = RunManager.get_node_by_id(RunManager.current_node_id)
		_travel(str(cur.children[0]))
	map = await _open(false)
	view = map.find_child("NodeMapView", true, false)
	var x: float = view.node_button(RunManager.current_node_id).get_global_rect().get_center().x
	_expect(x >= 0.0 and x <= get_viewport().get_visible_rect().size.x, "the current node is in view (x %.0f)" % x)
	map.queue_free()

	RunManager.is_run_active = false
	RunManager.clear_run_save()
	var older := RUN_SAVE.to_dict(RunManager.state, 0)
	older.erase("room_history")
	older.erase("room_entry")
	RUN_SAVE.apply(RunManager.state, older)
	_expect(ROOM_HISTORY.visit(RunManager.state, start_id).is_empty() and start_id in RunManager.visited_node_ids, "older saves keep their route without invented visit details")
	TEST_SAVE_ROOT.release()
	if failures.is_empty():
		print("[OK] node map scene passed")
		get_tree().quit(0)
		return
	push_error("node map scene failed: %s" % "; ".join(failures))
	get_tree().quit(1)


func _travel(id: String) -> void:
	MAP_TRAVEL.enter(RunManager.state, RunManager._node_index, RunManager.get_node_by_id(id))


func _open(peek: bool):
	var map = MAP_SCENE.instantiate()
	map.peek_mode = peek
	add_child(map)
	for i in 4:
		await get_tree().process_frame
	return map


func _buttons(view) -> Array:
	return view.find_children("*", "", true, false).filter(func(n): return n.has_signal("chosen") and "state" in n)


func _available(view) -> Array:
	var out: Array = _buttons(view).filter(func(b): return b.state == "available").map(func(b): return b.node_id)
	out.sort()
	return out

## Item descriptions must wrap inside each option at the same width as its icon and name.
func _check_relic_choice_layout(map) -> void:
	var old_locale := TranslationServer.get_locale()
	var offers: Array[String] = ["base:crit_clip", "base:capacitor_coil"]
	for locale in ["zh", "en"]:
		TranslationServer.set_locale(locale)
		map._open_relic_choice(tr("UI_MAP_CHOOSE_STARTING_RELIC"), "starting", offers)
		await get_tree().process_frame
		await get_tree().process_frame
		var buttons: Array = map._relic_choice_box.find_children("*", "Button", true, false)
		_expect(buttons.size() == offers.size(), "starting relic choices match the offer")
		for button: Button in buttons:
			var labels := button.find_children("*", "Label", true, false)
			_expect(labels.size() >= 2, "relic name and effect are visible together")
			for label: Label in labels:
				_expect(button.get_global_rect().grow(1).encloses(label.get_global_rect()), "%s relic text fits inside its button" % locale)
	TranslationServer.set_locale(old_locale)

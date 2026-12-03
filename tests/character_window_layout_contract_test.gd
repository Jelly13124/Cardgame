extends Node

const CHARACTER_WINDOW = preload("uid://ba0f3y5ua1p6o")  # res://ui/windows/character_window.gd

var failures: PackedStringArray = []


func _ready() -> void:
	call_deferred("_run")


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	failures.append(message)
	print("[FAIL] ", message)


func _run() -> void:
	var original_floor := RunManager.current_floor
	RunManager.current_floor = 0
	var original_backpack := RunManager.backpack.duplicate(true)
	RunManager.backpack = [{"kind": "gold", "amount": 100}, {"kind": "gold", "amount": 64}]
	RunManager.backpack.resize(RunManager.MAX_INVENTORY)
	var window := CHARACTER_WINDOW.new()
	window.mode = "map"
	add_child(window)
	for _i in range(3):
		await get_tree().process_frame

	var vitals := window.find_child("EmployeeVitals", true, false) as Label
	for floor_number in [0, 1]:
		RunManager.current_floor = floor_number
		window.refresh()
		var expected := tr("UI_EQUIP_VITALS").format({"hp": RunManager.current_health,
			"max": RunManager.max_health, "gold": RunManager.gold, "act": RunManager.current_act,
			"floor": floor_number})
		_expect(vitals != null and vitals.text == expected,
			"employee vitals display the same floor number as the run bar")
	await get_tree().process_frame
	var equipment := window.find_child("EquipmentSection", true, false) as Control
	var bag := window.find_child("BackpackSection", true, false) as Control
	_expect(equipment != null and bag != null and equipment.get_global_rect().end.x <= bag.global_position.x,
		"employee sheet and carried bag occupy adjacent sections")
	_expect(
		not _has_label_text(window, tr("UI_EQUIP_ACTIVE_SETS")),
		"character window removes the active-set section"
	)
	_expect(
		not _has_label_text(window, tr("UI_EQUIP_RELICS")),
		"character window removes the relic section"
	)

	var portrait := window.find_child("HeroPortrait", true, false) as TextureRect
	_expect(portrait != null, "character window exposes the cropped HeroPortrait")
	if portrait:
		_expect(
			equipment.is_ancestor_of(portrait),
			"HeroPortrait belongs to the equipment section"
		)

	var grid := window.find_child("BackpackGrid", true, false) as GridContainer
	_expect(grid != null, "character window exposes BackpackGrid")
	if grid:
		_expect(grid.columns == 4, "backpack uses four columns")
		_expect(grid.get_child_count() == ceili(float(RunManager.effective_backpack_size()) / 4) * 4,
			"backpack displays all unlocked cells and pads only the last row")
		_test_safe_resource_labels(grid)

	var strip := window.find_child("RunAttributeStrip", true, false)
	_expect(strip != null, "run character window has a named attribute strip")
	if strip != null:
		for attribute in ["STRENGTH", "CONSTITUTION", "INTELLIGENCE", "LUCK", "CHARM"]:
			_expect(_has_label_text(strip, tr("UI_EQUIP_ATTR_SHORT_" + attribute)),
				"attribute %s has a visible localized label" % attribute)

	_test_run_equipment_drops(window)
	window.queue_free()
	await get_tree().process_frame
	var inspector := CHARACTER_WINDOW.new()
	inspector.mode = inspector.MODE_BATTLE
	add_child(inspector)
	await get_tree().process_frame
	var battle_cell := inspector.find_child("BackpackGrid", true, false).get_child(0)
	_expect(battle_cell._get_drag_data(Vector2.ZERO) == null
		and not battle_cell._can_drop_data(Vector2.ZERO, {"src": "slot", "slot": "head"})
		and not battle_cell.click_handler.is_valid(),
		"battle inspection permits neither dragging, dropping nor clicking to edit")
	inspector.queue_free()
	await get_tree().process_frame
	RunManager.backpack = original_backpack
	RunManager.current_floor = original_floor
	if failures.is_empty():
		print("[OK] Character window layout contract passed")
		get_tree().quit(0)
		return
	push_error("Character window layout contract failed: %s" % "; ".join(failures))
	get_tree().quit(1)


func _test_run_equipment_drops(window: Control) -> void:
	var original_slot := RunManager.equipped_items.duplicate(true)
	var hat := RunManager.make_equip_instance("base:gear_head_common", "common")
	var selected := hat.duplicate(true)
	selected["affixes"] = [{"stat": "strength", "value": 2}]
	RunManager.backpack[0] = {"kind": "equip", "item": hat}
	RunManager.backpack[1] = {"kind": "equip", "item": selected}
	RunManager.equipped_items["head"] = {}
	window.refresh()
	var bag := window.find_child("BackpackGrid", true, false)
	var target: Control = window._slot_cells.head
	var payload: Dictionary = bag.get_child(1).drag_payload
	_expect(target._can_drop_data(Vector2.ZERO, payload), "run equipment accepts its matching slot")
	target._drop_data(Vector2.ZERO, payload)
	_expect(RunManager.equipped_items.head == selected and RunManager.backpack[0].item == hat
		and RunManager.backpack[1] == null, "equipping selects the dragged roll among duplicates")
	var empty = bag.get_child(2)
	payload = bag.get_child(0).drag_payload
	_expect(empty._can_drop_data(Vector2.ZERO, payload), "an empty field backpack cell accepts carried gear")
	empty._drop_data(Vector2.ZERO, payload)
	_expect(RunManager.backpack[0] == null and RunManager.backpack[2].item == hat,
		"field backpack movement uses the chosen destination")
	for index in RunManager.effective_backpack_size():
		RunManager.backpack[index] = {"kind": "gold", "amount": 10}
	window.refresh()
	target.click_handler.call(MOUSE_BUTTON_LEFT)
	_expect(RunManager.equipped_items.head == selected and RunManager.free_cells() == 0,
		"unequipping into a full run bag preserves the worn roll")
	RunManager.equipped_items = original_slot
	RunManager.recompute_attributes()


func _test_safe_resource_labels(grid: GridContainer) -> void:
	for index in range(2):
		var cell := grid.get_child(index) as Control
		_expect(cell.size == CHARACTER_WINDOW.GRID_CELL_SIZE, "safe currency cells retain their normal footprint")
		var border := cell.get_node_or_null("SafeCellBorder") as Panel
		_expect(border != null, "safe currency cells retain the survival-state marker")
		if border == null:
			continue
		var clear_rect := _outline_clear_rect(border.get_theme_stylebox("panel"), border.get_global_rect())
		for label_name in ["ResourceKind", "ResourceAmount"]:
			var label := cell.find_child(label_name, true, false) as Label
			_expect(label != null, "currency cell exposes %s" % label_name)
			if label != null:
				_expect(clear_rect.encloses(_label_text_rect(label)),
					"safe marker leaves the complete %s text readable" % label.text)
		var amount := cell.find_child("ResourceAmount", true, false) as Label
		_expect(amount != null and amount.text == ("x100" if index == 0 else "x64"),
			"currency stack amount preserves every digit")


func _outline_clear_rect(style: StyleBox, bounds: Rect2) -> Rect2:
	var edges := Vector4.ZERO
	if style is StyleBoxFlat:
		var flat := style as StyleBoxFlat
		_expect(is_zero_approx(flat.bg_color.a), "safe marker keeps a transparent center")
		edges = Vector4(flat.get_border_width(SIDE_LEFT), flat.get_border_width(SIDE_TOP),
			flat.get_border_width(SIDE_RIGHT), flat.get_border_width(SIDE_BOTTOM))
	elif style is StyleBoxTexture:
		var texture := style as StyleBoxTexture
		_expect(not texture.draw_center, "safe marker keeps a transparent center")
		edges = Vector4(texture.texture_margin_left, texture.texture_margin_top,
			texture.texture_margin_right, texture.texture_margin_bottom)
	else:
		_expect(false, "safe marker exposes measurable outline geometry")
	return bounds.grow_individual(-edges.x, -edges.y, -edges.z, -edges.w)


func _label_text_rect(label: Label) -> Rect2:
	var text_size := label.get_theme_font("font").get_string_size(
		label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size"))
	var origin := label.global_position + Vector2((label.size.x - text_size.x) * 0.5, 0)
	return Rect2(origin, text_size)


func _has_label_text(root: Node, target: String) -> bool:
	for child in root.find_children("*", "Label", true, false):
		if (child as Label).text == target:
			return true
	return false

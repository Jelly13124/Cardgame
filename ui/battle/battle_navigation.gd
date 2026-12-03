extends RefCounted

## Directional selection reuses the mouse hand layout and the battle's play/aim paths.
var battle: Node
var selected: Control
var target: Node
var active := false
var slot := 0


func _init(screen: Node) -> void:
	battle = screen


func release_focus() -> void:
	if active and is_instance_valid(selected):
		battle.hand.clear_hovered(selected)
	active = false
	selected = null
	target = null


func _select(cards: Array, index: int) -> void:
	active = true
	slot = wrapi(index, 0, cards.size())
	selected = cards[slot]
	battle.hand.set_hovered(selected)


func current_target() -> Node:
	if not is_instance_valid(target) or not battle._is_valid_tool_target(target):
		target = null
	return target


func _cycle_target(direction: int) -> void:
	var alive: Array = battle.enemy_container.get_children().filter(battle._is_valid_tool_target)
	if alive.is_empty():
		target = null
		return
	var index := alive.find(current_target())
	if index < 0:
		target = alive.front() if direction > 0 else alive.back()
	else:
		target = alive[wrapi(index + direction, 0, alive.size())]


func handle(event: InputEvent) -> bool:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		if active:
			release_focus()
		return false
	if not battle._accepts_player_input():
		return false
	if event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_Y:
				if not battle.is_targeting:
					battle._on_end_round_button_pressed()
				return true
	var direction := int(event.is_action_pressed("ui_right")) - int(event.is_action_pressed("ui_left"))
	var accept: bool = event.is_action_pressed("ui_accept") and not (event is InputEventKey and event.keycode == KEY_SPACE)
	if event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_A: accept = true
			JOY_BUTTON_DPAD_LEFT: direction = -1
			JOY_BUTTON_DPAD_RIGHT: direction = 1
	var number := -1
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_9:
			number = event.keycode - KEY_1
		elif event.keycode == KEY_0:
			number = 9
	if direction == 0 and not accept and number < 0:
		return false
	if battle.is_targeting:
		if number >= 0 or battle._is_tool_targeting():
			return false
		active = true
		if direction != 0:
			_cycle_target(direction)
		elif current_target() != null:
			battle._play_aimed_card(target)
			_restore_after_play()
		return true
	var cards: Array = battle.hand.get_cards()
	if cards.is_empty():
		return false
	if number >= cards.size():
		return true
	var index := cards.find(selected) if is_instance_valid(selected) else -1
	if number >= 0:
		_select(cards, number)
	elif direction != 0:
		_select(cards, index + direction if index >= 0 else (0 if direction > 0 else -1))
	elif accept:
		if index < 0:
			_select(cards, mini(slot, cards.size() - 1))
		if selected.requires_enemy_target():
			battle.start_spell_targeting(selected)
			if battle.is_targeting and current_target() == null:
				_cycle_target(1)
		else:
			battle.play_spell(selected, null)
			_restore_after_play()
	return true


func _restore_after_play() -> void:
	target = null
	var cards: Array = battle.hand.get_cards()
	if cards.is_empty():
		release_focus()
	else:
		_select(cards, mini(slot, cards.size() - 1))

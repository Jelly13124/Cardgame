extends Node

const BATTLE = preload("uid://dnhj5pp3c1v2l")  # res://ui/battle/battle_screen.tscn
const MONSTERS = preload("uid://dvu3etytjqum8")  # res://core/combat/monsters.gd
const TEST_SAVE_ROOT = preload("uid://c5pfll7nw68un")  # res://tests/support/test_save_root.gd

var battle
var failures: Array[String] = []


func _ready() -> void:
	TEST_SAVE_ROOT.use("battle_input_gestures")
	call_deferred("_run")


func _exit_tree() -> void:
	TEST_SAVE_ROOT.release()


func check(ok: bool, msg: String) -> void:
	if not ok:
		failures.append(msg)
		print("[FAIL] ", msg)


func mouse(point: Vector2, pressed: bool, button := MOUSE_BUTTON_LEFT) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.position = point
	event.button_index = button
	event.pressed = pressed
	return event


func pad(button: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = true
	return event


func _fire_ten(target: Node) -> void:
	var point: Vector2 = target.get_targeting_rect().get_center()
	for i in 10:
		var card = battle.hand_view.node_of(battle.combat.add_card_to_hand("base:strike"))
		var before: int = battle.player.energy
		var hp: int = target.health
		var expected: int = battle.combat.preview_card_damage(card.instance, target.creature)
		battle.start_spell_targeting(card)
		battle._input(mouse(point, false))
		check(not battle.is_targeting and battle.player.energy == before - 1, "one release costs one energy, sample %d" % i)
		if battle.combat.action_queue.is_busy():
			await battle.combat.action_queue.drained
		check(expected > 0 and target.health == hp - expected, "expected %d from %d on %s, now %d" % [expected, hp, target.name, target.health])


func _run() -> void:
	MetaProgress.tutorial_seen = true
	RunManager.is_run_active = false
	battle = BATTLE.instantiate()
	get_tree().root.add_child(battle)
	get_tree().current_scene = battle
	for i in 4:
		await get_tree().process_frame
	Settings.set_game_speed(2.0)
	check(is_equal_approx(Engine.time_scale, 2.0), "speed changes in the current battle")
	Engine.time_scale = 10.0
	battle.player.energy = 50
	var first = battle.enemy_container.get_child(0)
	first.max_health = 200
	first.health = 200
	await _fire_ten(first)
	var second = battle.view_of(battle.combat.add_enemy(MONSTERS.create("base:scrap_rat")))
	second.max_health = 200
	second.health = 200
	await _test_target_values(first, second)
	await _fire_ten(second)
	battle.combat.debug_kill(second.creature)
	if battle.combat.action_queue.is_busy():
		await battle.combat.action_queue.drained
	await _fire_ten(first)

	var attack = battle.hand_view.node_of(battle.combat.add_card_to_hand("base:strike"))
	var before: int = battle.player.energy
	battle.start_spell_targeting(attack)
	battle._input(mouse(battle._aim_start, false))
	check(battle.is_targeting, "a short click keeps the card selected")
	battle._input(mouse(first.get_targeting_rect().get_center(), true))
	check(not battle.is_targeting and battle.player.energy == before - 1, "click target commits exactly once")
	if battle.combat.action_queue.is_busy():
		await battle.combat.action_queue.drained

	attack = battle.hand_view.node_of(battle.combat.add_card_to_hand("base:strike"))
	before = battle.player.energy
	battle.start_spell_targeting(attack)
	battle._input(mouse(Vector2.ZERO, true, MOUSE_BUTTON_RIGHT))
	check(not battle.is_targeting and battle.player.energy == before, "right click cancels without spending")
	battle.start_spell_targeting(attack)
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	battle._input(escape)
	check(not battle.is_targeting and battle.get_node_or_null("PauseLayer") == null, "Esc cancels before opening pause")

	var index: int = battle.hand.get_cards().find(attack)
	var select := InputEventKey.new()
	select.pressed = true
	select.keycode = KEY_1 + index if index < 9 else KEY_0
	battle._input(select)
	check(battle.navigation.selected == attack, "number selects the matching hand slot")
	battle._input(pad(JOY_BUTTON_A))
	check(battle.is_targeting, "controller accept enters targeting")
	battle._input(pad(JOY_BUTTON_B))
	check(not battle.is_targeting and battle.navigation.selected == attack, "controller cancel returns to the same card")
	battle.ui_manager._input(pad(JOY_BUTTON_RIGHT_SHOULDER))
	check(battle.ui_manager.pile_viewer_layer.visible, "controller can inspect discard")
	battle.ui_manager._input(pad(JOY_BUTTON_B))
	check(not battle.ui_manager.pile_viewer_layer.visible and battle.navigation.selected == attack, "closing discard restores hand focus")
	battle._input(pad(JOY_BUTTON_A))
	battle._input(pad(JOY_BUTTON_A))
	check(battle.player.energy == before - 1 and not battle.is_targeting, "controller confirms a single attack")
	if battle.combat.action_queue.is_busy():
		await battle.combat.action_queue.drained
	# A drop in the play zone must reach the same refusal path as a targeted attack.
	var skill = battle.hand_view.node_of(battle.combat.add_card_to_hand("base:defend"))
	battle.player.energy = 0
	var zone = battle.get_node("CardManager/CardPlayZone")
	check(zone._card_can_be_added([skill]), "play zone sends unaffordable drops to the combat rules")
	zone.move_cards([skill])
	check(battle.hand.has_card(skill) and battle.ui_manager.notify_label.text == tr("UI_BATTLE_NOT_ENOUGH_ENERGY"),
		"insufficient energy explains the skill refusal and returns the card")
	# The icon must still show this attack when the health signal fires.
	first.creature.moves.action_pattern = [{"type": "attack", "amount": 2}, {"type": "block", "amount": 5}]
	var at_contact: Array[String] = []
	battle.player.creature.health_changed.connect(func(_hp): at_contact.append(first.peek_next_action().type), CONNECT_ONE_SHOT)
	battle._on_end_round_button_pressed()
	await battle.combat.action_queue.drained
	check(at_contact == ["attack"] and first.peek_next_action().type == "block",
		"the current intent remains through contact and the next intent appears after the move")
	get_tree().current_scene = self
	battle.queue_free()
	await get_tree().process_frame
	if failures.is_empty():
		print("[OK] battle input gestures")
	get_tree().quit(0 if failures.is_empty() else 1)


func _test_target_values(target: Node, other: Node) -> void:
	var strength: int = battle.player.strength
	var luck: int = battle.player.luck
	battle.player.strength = 0
	battle.player.luck = 0
	var hud: Control = target._hud
	var hp = hud.get_node("HpFrame/HpLabel")
	var badge = hud.get_node("BlockBadge")
	var shield_label: Label = badge.get_node("BlockLabel")
	for shield: int in [0, 2, 5]:
		target.health = 27
		target.block = shield
		var card = battle.hand_view.node_of(battle.combat.add_card_to_hand("base:strike"))
		var printed: String = card.desc_label.get_parsed_text()
		battle.start_spell_targeting(card)
		battle.navigation.active = true
		battle.navigation.target = other
		battle._process(0.0)
		if shield == 0:
			check(card.desc_label.get_parsed_text() == printed, "same target stats show the same damage")
			other.creature.add_status("vulnerable", 1)
		check(card.desc_label.get_parsed_text() != printed, "aiming at Vulnerable updates the card face")
		if shield == 0:
			battle._input(mouse(Vector2.ZERO, true, MOUSE_BUTTON_RIGHT))
			check(card.desc_label.get_parsed_text() == printed, "cancel restores the ordinary card text")
			battle.start_spell_targeting(card)
			battle.navigation.active = true
		battle.navigation.target = target
		battle._process(0.0)
		check(card.desc_label.get_parsed_text() == printed, "switching back shows the 3 damage before Block")
		check(hud.get_node_or_null("BlockPreview") == null and hp.text == "27/200"
			and shield_label.text == str(shield) and badge.visible == (shield > 0),
			"aiming shows only the target's current HP and %d Block" % shield)
		battle._input(pad(JOY_BUTTON_A))
		if battle.combat.action_queue.is_busy():
			await battle.combat.action_queue.drained
		var remaining := maxi(0, shield - 3)
		check(shield_label.text == str(remaining) and badge.visible == (remaining > 0)
			and hp.text == "%d/200" % (27 - maxi(0, 3 - shield)),
			"after firing at %d Block, HUD shows %s HP and %s Block (aiming: %s, card: %s)" % [
				shield, hp.text, shield_label.text, battle.is_targeting, printed])
	battle.navigation.release_focus()
	target.health = 200
	target.block = 0
	battle.player.strength = strength
	battle.player.luck = luck

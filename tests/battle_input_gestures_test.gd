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
	event.global_position = point
	event.button_index = button
	event.pressed = pressed
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed and button == MOUSE_BUTTON_LEFT else 0
	return event


func pad(button: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = true
	return event


func _fire_ten(target: Node) -> void:
	for i in 10:
		# A defeated second enemy may finish fading between shots and reflow this target.
		var point: Vector2 = target.get_targeting_rect().get_center()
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
	await _test_single_enemy_empty_field()
	await _test_pointer_release_after_target_dies(false)
	await _test_pointer_release_after_target_dies(true)
	await _test_pointer_explicitly_retargets()
	await _test_controller_confirm_after_target_dies()
	await _test_settings_while_aiming(false)
	await _test_settings_while_aiming(true)
	await _test_first_battle_tutorial(false)
	await _test_first_battle_tutorial(true)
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
	check(battle.is_targeting and battle.player.energy == before, "target press keeps the selected shot pending")
	battle._input(mouse(first.get_targeting_rect().get_center(), false))
	check(not battle.is_targeting and battle.player.energy == before - 1, "target release commits exactly once")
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


func _open_battle() -> void:
	battle = BATTLE.instantiate()
	get_tree().root.add_child(battle)
	get_tree().current_scene = battle
	battle.player.strength = 0
	battle.player.luck = 0
	await get_tree().create_timer(0.9).timeout


func _close_battle() -> void:
	_move_pointer(Vector2(24, 250))
	get_tree().current_scene = self
	battle.queue_free()
	await get_tree().process_frame


func _move_pointer(point: Vector2, held := false) -> void:
	# Keep the window's mouse position in sync with the viewport events under headless stretch.
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	var window_motion := motion.duplicate() as InputEventMouseMotion
	window_motion.position = get_viewport().get_final_transform() * point
	window_motion.global_position = window_motion.position
	Input.parse_input_event(window_motion)
	Input.flush_buffered_events()
	get_viewport().push_input(motion, true)


func _press_card(card: Control) -> Vector2:
	var point := card.get_global_transform() * (card.size * Vector2(0.5, 0.32))
	_move_pointer(point)
	get_viewport().push_input(mouse(point, true), true)
	return point


func _start_lethal_shot() -> Dictionary:
	await _open_battle()
	var first = battle.enemy_container.get_child(0)
	var victim = first.creature
	victim.health = 1
	victim.block = 0
	var survivor = battle.view_of(battle.combat.add_enemy(MONSTERS.create("base:scrap_rat")))
	survivor.max_health = 40
	survivor.health = 40
	survivor.block = 0
	var killing_shot = battle.hand_view.node_of(battle.combat.add_card_to_hand("base:strike"))
	var next_shot = battle.hand_view.node_of(battle.combat.add_card_to_hand("base:strike"))
	battle.player.energy = 3
	await get_tree().create_timer(0.4).timeout
	battle.play_spell(killing_shot, first)
	while next_shot.is_moving_to_destination and victim.is_alive():
		await get_tree().process_frame
	return {"first": first, "victim": victim, "survivor": survivor, "next_shot": next_shot}


## Aimed attacks only resolve on a live creature's hitbox, even in a solo encounter.
func _test_single_enemy_empty_field() -> void:
	await _open_battle()
	var enemy = battle.enemy_container.get_child(0)
	enemy.health = 40
	enemy.max_health = 40
	var hp: int = enemy.health
	var energy: int = battle.player.energy
	var card = battle.hand_view.node_of(battle.combat.add_card_to_hand("base:strike"))
	while card.is_moving_to_destination:
		await get_tree().process_frame
	var field := Vector2(820, 365)
	var target: Vector2 = enemy.get_targeting_rect().get_center()
	var below_feet: Vector2 = enemy.global_position + Vector2(0, 16)
	check(battle._get_unit_at_position(below_feet) == null, "ground below the enemy's body is not a hit")
	var skill = battle.hand_view.node_of(battle.combat.add_card_to_hand("base:defend"))
	# Send just a viewport event with the OS cursor still over the enemy.
	_move_pointer(target)
	var motion := InputEventMouseMotion.new()
	motion.position = field
	get_viewport().push_input(motion, true)
	var zone = battle.get_node("CardManager/CardPlayZone")
	check(not zone.move_cards([skill, card]) and battle.hand.has_card(skill) and battle.hand.has_card(card)
		and battle.player.energy == energy, "a mixed batch aimed at empty ground leaves both cards in hand")
	check(not zone.move_cards([card]) and battle.hand.has_card(card) and battle.player.energy == energy,
		"an invalid framework drop returns the targeting card without spending")
	while card.is_moving_to_destination:
		await get_tree().process_frame
	_press_card(card)
	check(battle.targeting_arrow == null, "picking up the card leaves the cursor visible in the hand")
	_move_pointer(field, true)
	await get_tree().process_frame
	check(battle.targeting_arrow != null and battle.hovered_unit == null, "no enemy reticle on empty ground with one enemy")
	await get_tree().create_timer(0.85).timeout
	var actual: Vector2 = card.get_global_transform() * card.pivot_offset
	var viewport_size := get_viewport().get_visible_rect().size
	var expected := Vector2(viewport_size.x * 0.5, viewport_size.y - card.size.y * card.scale.y * 0.5)
	check(actual.distance_to(expected) < 6.0 and absf(card.rotation) < 0.01,
		"single-target aim presents the selected card upright at bottom centre")
	get_viewport().push_input(mouse(field, false), true)
	check(battle.is_targeting and battle.hand.has_card(card) and battle.player.energy == energy,
		"empty drag release keeps click targeting without spending the shot")
	get_viewport().push_input(mouse(field, true), true)
	check(battle.is_targeting, "the second empty press does not finish selection")
	get_viewport().push_input(mouse(field, false), true)
	check(not battle.is_targeting and battle.player.energy == energy and enemy.health == hp,
		"a second empty release cancels without spending or dealing damage")
	while card.is_moving_to_destination:
		await get_tree().process_frame
	var card_point := _press_card(card)
	get_viewport().push_input(mouse(card_point, false), true)
	_move_pointer(target)
	get_viewport().push_input(mouse(target, true), true)
	check(battle.is_targeting and battle.player.energy == energy, "click targeting waits for the target release")
	get_viewport().push_input(mouse(target, false), true)
	if battle.combat.action_queue.is_busy():
		await battle.combat.action_queue.drained
	check(not battle.is_targeting and battle.player.energy == energy - 1 and enemy.health < hp,
		"a released click on the creature commits once")
	await _close_battle()


func _test_pointer_release_after_target_dies(wait_for_relayout: bool) -> void:
	var fight := await _start_lethal_shot()
	var first = fight.first
	var victim = fight.victim
	var survivor = fight.survivor
	var next_shot = fight.next_shot
	var aim_point: Vector2 = first.get_targeting_rect().get_center()
	if wait_for_relayout:
		# This part of the dying robot's body will later be occupied by the rat.
		aim_point = first.get_targeting_rect().end - Vector2(12, 70)
	_press_card(next_shot)
	_move_pointer(aim_point, true)
	check(battle.targeting_card == next_shot and victim.is_alive(),
		"the second shot is aimed before the first hits (aim %s, enemy HP %d)" % [battle.targeting_card == next_shot, victim.health])
	if victim.is_alive():
		await victim.died
	if wait_for_relayout:
		await first.tree_exited
		await get_tree().process_frame
		check(survivor.get_targeting_rect().has_point(aim_point), "the survivor moved under the stationary pointer")
	get_viewport().push_input(mouse(aim_point, false), true)
	if battle.combat.action_queue.is_busy():
		await battle.combat.action_queue.drained
	check(survivor.health == 40 and battle.player.energy == 2 and battle.can_play_card(next_shot)
		and not battle.is_targeting,
		"release over the fallen target returns the shot even after a formation change (%s, HP %d, energy %d)" % [
			wait_for_relayout, survivor.health, battle.player.energy])
	await _close_battle()


func _test_pointer_explicitly_retargets() -> void:
	var fight := await _start_lethal_shot()
	_press_card(fight.next_shot)
	_move_pointer(fight.first.get_targeting_rect().get_center(), true)
	if fight.victim.is_alive():
		await fight.victim.died
	var point: Vector2 = fight.survivor.get_targeting_rect().get_center()
	_move_pointer(point, true)
	get_viewport().push_input(mouse(point, false), true)
	if battle.combat.action_queue.is_busy():
		await battle.combat.action_queue.drained
	check(fight.survivor.health == 37 and battle.player.energy == 1,
		"moving the pointer to the survivor explicitly retargets the same drag")
	await _close_battle()


func _press_and_release(event: InputEvent) -> void:
	get_viewport().push_input(event, true)
	var release := event.duplicate() as InputEvent
	release.set("pressed", false)
	get_viewport().push_input(release, true)


func _test_controller_confirm_after_target_dies() -> void:
	var fight := await _start_lethal_shot()
	_press_and_release(pad(JOY_BUTTON_DPAD_LEFT))
	_press_and_release(pad(JOY_BUTTON_A))
	await get_tree().process_frame
	check(battle.targeting_card == fight.next_shot and battle.hovered_unit == fight.first,
		"the controller aims the second shot at the same living foe")
	if fight.victim.is_alive():
		await fight.victim.died
	_press_and_release(pad(JOY_BUTTON_A))
	if battle.combat.action_queue.is_busy():
		await battle.combat.action_queue.drained
	check(fight.survivor.health == 40 and battle.player.energy == 2 and battle.can_play_card(fight.next_shot),
		"confirm cannot redirect to the survivor without a directional selection (HP %d, energy %d)" % [
			fight.survivor.health, battle.player.energy])
	if battle.can_play_card(fight.next_shot):
		_press_and_release(pad(JOY_BUTTON_DPAD_RIGHT))
		_press_and_release(pad(JOY_BUTTON_A))
		if battle.combat.action_queue.is_busy():
			await battle.combat.action_queue.drained
		check(fight.survivor.health == 37 and battle.player.energy == 1,
			"deliberately selecting the survivor fires that same shot once")
	await _close_battle()


func _test_settings_while_aiming(two_enemies: bool) -> void:
	await _open_battle()
	if two_enemies:
		battle.combat.add_enemy(MONSTERS.create("base:scrap_rat"))
	var enemy = battle.enemy_container.get_child(0)
	var card = battle.hand_view.node_of(battle.combat.add_card_to_hand("base:strike"))
	var energy: int = battle.player.energy
	var hp: int = enemy.health
	while card.is_moving_to_destination:
		await get_tree().process_frame
	var hand_point := _press_card(card)
	get_viewport().push_input(mouse(hand_point, false), true)
	check(battle.targeting_card == card, "a short click armed the shot before opening settings")
	var gear: Button = battle.find_child("RunSettingsButton", true, false)
	var point := gear.get_global_rect().get_center()
	_move_pointer(point)
	get_viewport().push_input(mouse(point, true), true)
	get_viewport().push_input(mouse(point, false), true)
	if battle.combat.action_queue.is_busy():
		await battle.combat.action_queue.drained
	check(battle.has_node("PauseLayer") and not battle.is_targeting and battle.can_play_card(card)
		and battle.player.energy == energy and enemy.health == hp,
		"clicking the settings key opens the menu and keeps the armed shot (two enemies: %s)" % two_enemies)
	await _close_battle()


func _key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	return event


func _test_first_battle_tutorial(with_controller: bool) -> void:
	MetaProgress.reset_for_new_game(2 if with_controller else 1)
	RunManager.start_new_run("base:cowboy_bill", [], 0, "FIRSTHAND")
	await _open_battle()
	var device := "controller" if with_controller else "keyboard"
	var energy: int = battle.player.energy
	for page in range(1, 5):
		var layer: Node = battle.get_node_or_null("TutorialLayer")
		var text := tr("TIP_%d" % page)
		var visible_tip := layer != null and layer.find_children("*", "Label", true, false).any(
			func(label: Label) -> bool: return label.is_visible_in_tree() and label.text == text)
		check(visible_tip, "%s can reach tutorial page %d" % [device, page])
		if not visible_tip:
			break
		if with_controller:
			_press_and_release(pad(JOY_BUTTON_DPAD_RIGHT))
			_press_and_release(pad(JOY_BUTTON_A))
		else:
			_press_and_release(_key(KEY_TAB))
			_press_and_release(_key(KEY_ENTER))
		await get_tree().process_frame
	check(MetaProgress.tutorial_seen and not battle.has_node("TutorialLayer") and battle.player.energy == energy,
		"%s finished all four pages without spending a card" % device)
	if with_controller:
		_press_and_release(pad(JOY_BUTTON_DPAD_RIGHT))
	else:
		_press_and_release(_key(KEY_1))
	check(battle.navigation.selected == battle.hand.get_cards().front(), "%s returns to the first hand card" % device)
	await _close_battle()
	RunManager.is_run_active = false
	MetaProgress.tutorial_seen = true

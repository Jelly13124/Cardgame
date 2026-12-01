extends Node

## Contract for the top-level action queue (STS2 ActionQueueSet): card plays,
## tools and End Turn run one at a time in the order they were made, and
## ending the combat drops what has not started.

const ACTION_QUEUE = preload("uid://bseuowesln3j7")  # res://core/combat/action_queue.gd
const BATTLE_SCENE = preload("uid://dnhj5pp3c1v2l")  # res://ui/battle/battle_screen.tscn
const TEST_SAVE_ROOT = preload("uid://c5pfll7nw68un")  # res://tests/support/test_save_root.gd


class EventLog:
	extends RefCounted
	var events: Array[String] = []
	var play_hooks := 0

	func after_card_played(_card_info: Dictionary) -> void:
		play_hooks += 1

	func after_damage_given(result) -> void:
		if result.source and result.source.is_card():
			events.append("hit:%s" % result.source.card.get_instance_id())

	func after_attack(attack: Dictionary) -> void:
		var source = attack.get("source")
		if source and source.is_card():
			events.append("done:%s" % source.card.get_instance_id())


var failures: PackedStringArray = []


func _ready() -> void:
	TEST_SAVE_ROOT.use("action_queue")
	call_deferred("_run")


func _exit_tree() -> void:
	TEST_SAVE_ROOT.release()


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	failures.append(message)
	print("[FAIL] ", message)


func _run() -> void:
	await test_queue_runs_actions_in_order()
	test_clear_pending_drops_unstarted_actions()
	await test_battle_serializes_cards_and_end_turn()
	await test_two_shots_at_dying_enemy(true)
	await test_two_shots_at_dying_enemy(false)
	await test_victory_during_card_slide()
	if failures.is_empty():
		print("[OK] action queue contract passed")
		get_tree().quit(0)
		return
	push_error("action queue contract failed: %s" % "; ".join(failures))
	get_tree().quit(1)


func test_queue_runs_actions_in_order() -> void:
	var queue = ACTION_QUEUE.new()
	var log: Array[String] = []
	var slow := func() -> void:
		log.append("a:start")
		await get_tree().create_timer(0.05).timeout
		log.append("a:end")
	var fast := func() -> void:
		log.append("b")
	queue.enqueue("a", slow)
	queue.enqueue("b", fast)
	_expect(queue.is_busy(), "queue is busy while an action runs")
	_expect(log == ["a:start"], "the second action waits (got %s)" % [log])
	await queue.drained
	_expect(log == ["a:start", "a:end", "b"], "actions run in enqueue order (got %s)" % [log])
	_expect(not queue.is_busy(), "queue idles when drained")


func test_clear_pending_drops_unstarted_actions() -> void:
	var queue = ACTION_QUEUE.new()
	var ran: Array[String] = []
	var blocker := func() -> void:
		ran.append("first")
		await get_tree().create_timer(0.01).timeout
	queue.enqueue("first", blocker)
	queue.enqueue("second", func() -> void: ran.append("second"))
	queue.clear_pending()
	_expect(ran == ["first"], "running action continues, unstarted one is dropped")


func test_battle_serializes_cards_and_end_turn() -> void:
	Engine.time_scale = 4.0
	var battle = BATTLE_SCENE.instantiate()
	add_child(battle)
	for _i in range(4):
		await get_tree().process_frame
	var log := EventLog.new()
	battle.combat_hooks.add_listener(log)
	var enemy: Node = battle.enemy_container.get_child(0)
	enemy.health = 999
	enemy.max_health = 999
	battle.player.energy = 10
	var attacks: Array = [
		battle.hand_view.node_of(battle.combat.add_card_to_hand("base:strike")),
		battle.hand_view.node_of(battle.combat.add_card_to_hand("base:strike")),
	]
	await get_tree().process_frame
	_expect(attacks[0] != null and attacks[1] != null, "two Shoot cards join the hand")
	attacks = attacks.filter(func(c) -> bool: return c != null)
	if attacks.size() >= 2:
		var turn_events: Array[String] = []
		battle.combat.turn_started.connect(
			func(side: String) -> void: turn_events.append("%s@%d" % [side, log.events.size()])
		)
		battle.play_spell(attacks[0], enemy)
		battle.play_spell(attacks[1], enemy)
		battle._on_end_round_button_pressed()
		var first := "%s" % attacks[0].instance.get_instance_id()
		var second := "%s" % attacks[1].instance.get_instance_id()
		await _wait_until(func() -> bool: return turn_events.size() > 0, 20.0)
		_expect(
			log.events == ["hit:" + first, "done:" + first, "hit:" + second, "done:" + second],
			"second card starts after the first resolves (got %s)" % [log.events]
		)
		_expect(
			turn_events.size() > 0 and turn_events[0] == "enemy@4",
			"enemy turn starts after both queued cards resolved (got %s)" % [turn_events]
		)
	Engine.time_scale = 1.0
	battle.queue_free()
	await get_tree().process_frame


## Two one-energy shots target the same one-HP enemy on one frame.
func test_two_shots_at_dying_enemy(with_survivor: bool) -> void:
	var battle = BATTLE_SCENE.instantiate()
	add_child(battle)
	var combat = battle.combat
	var target = combat.state.living_enemies()[0]
	target.health = 1
	target.block = 0
	var survivor = null
	if with_survivor:
		combat.summon_adds(target, {"enemy_ids": ["base:trash_robot"], "count": 1})
		survivor = combat.state.living_enemies()[1]
		survivor.health = 12
		survivor.block = 0
	combat.state.attack_limit_per_turn = 2
	combat.state.attacks_left_this_turn = 2
	combat.player.energy = 3
	var first = combat.add_card_to_hand("base:weak_strike")
	var second = combat.add_card_to_hand("base:strike")
	var third = combat.add_card_to_hand("base:strike")
	var second_view = battle.hand_view.node_of(second)
	var events := EventLog.new()
	combat.combat_hooks.add_listener(events)
	var committed: Array = []
	combat.card_played.connect(func(card): committed.append(card))
	battle.play_spell(battle.hand_view.node_of(first), battle.view_of(target))
	battle.play_spell(second_view, battle.view_of(target))
	_expect(combat.player.energy == 1 and not combat.can_play_card(third),
		"both accepted plays reserve their energy and limited attacks immediately")
	await combat.action_queue.drained
	_expect(battle.ui_manager.notify_label.text != tr("UI_COMBAT_NO_TARGET"),
		"killing a target with the hit of Weakening Shot does not report an invalid debuff target")
	_expect(combat.state.piles.where(first) == "discard" and combat.state.piles.where(second) == "hand",
		"only the killing card enters the discard pile")
	_expect(combat.player.energy == 2 and combat.state.attacks_left_this_turn == 1,
		"only the killing card spends energy and a limited attack")
	_expect(committed == [first] and events.play_hooks == 1 and combat.state.attacks_played_this_turn == 1
		and combat.state.attacks_played_this_combat == 1, "the cancelled card consumes no play or attack triggers")
	_expect(battle.hand.has_card(second_view) and battle.card_animator.waiting_cards().is_empty(),
		"the original card node leaves the waiting line and returns to the hand")
	if with_survivor:
		_expect(survivor.health == 12, "the cancelled shot never auto-retargets")
		_expect(second_view.can_be_interacted_with and second_view.mouse_filter == Control.MOUSE_FILTER_STOP
			and second_view.current_state == second_view.DraggableState.IDLE and battle.can_play_card(second_view),
			"the returned card is ready for mouse input on the same frame")
		battle.play_spell(second_view, battle.view_of(survivor))
		await combat.action_queue.drained
		_expect(survivor.health < 12 and committed == [first, second] and events.play_hooks == 2
			and combat.player.energy == 1, "the player can immediately play the refunded shot at the survivor")
	else:
		_expect(combat.state.outcome == "victory", "victory flushes the waiting shot and refunds it")
	battle.queue_free()
	await get_tree().process_frame


func test_victory_during_card_slide() -> void:
	var battle = BATTLE_SCENE.instantiate()
	add_child(battle)
	var combat = battle.combat
	var target = combat.state.living_enemies()[0]
	var shot = combat.add_card_to_hand("base:weak_strike")
	var view = battle.hand_view.node_of(shot)
	var energy_before: int = combat.player.energy
	battle.play_spell(view, battle.view_of(target))
	target.lose_hp(target.health)
	_expect(combat.state.outcome == "victory" and combat.player.energy == energy_before
		and combat.state.piles.where(shot) == "hand", "victory during the slide refunds the uncommitted play")
	_expect(await _wait_until(func(): return not combat.action_queue.is_busy(), 2.0),
		"returning a moving card releases its waiting action")
	_expect(battle.hand.has_card(view) and combat.state.attacks_played_this_combat == 0,
		"the interrupted play returns its original node and never counts as an attack")
	battle.queue_free()
	await get_tree().process_frame


func _wait_until(condition: Callable, seconds: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(seconds * 1000.0)
	while not condition.call():
		if Time.get_ticks_msec() > deadline:
			return false
		await get_tree().process_frame
	return true

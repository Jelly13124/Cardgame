extends Node

## Battle-flow regressions from the phase 1 review:
## - a queued enemy tool whose target dies first must not lock tool/card input;
## - tools are refused during the enemy turn and after End Turn;
## - a card that wins the fight stops running its remaining effects.

const BATTLE_SCENE = preload("uid://dnhj5pp3c1v2l")  # res://ui/battle/battle_screen.tscn
const CARD_INSTANCE = preload("uid://c50mv4hudoncd")  # res://core/combat/card_instance.gd
const ENEMY_TURN = preload("uid://d4np8yrt1ml3v")  # res://core/combat/enemy_turn.gd


var failures: PackedStringArray = []
var _saved_tools: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	failures.append(message)
	print("[FAIL] ", message)


func _run() -> void:
	_saved_tools = RunManager.tool_inventory.duplicate()
	await test_queued_tool_with_dead_target_releases_input()
	await test_tools_refused_outside_player_turn()
	await test_winning_card_stops_its_remaining_effects()
	await test_enemy_attack_hits_the_real_player()
	await test_two_full_rounds_on_the_real_battle()
	await test_opening_hand_and_card_effect_draw_from_the_left_pile()
	await test_reshuffle_waits_for_the_played_card_to_land()
	await test_draw_across_reshuffle_keeps_hand_order()
	await test_enemy_prepares_while_the_last_discards_land()
	RunManager.tool_inventory.assign(_saved_tools)
	if failures.is_empty():
		print("[OK] combat flow regressions passed")
		get_tree().quit(0)
		return
	push_error("combat flow regressions failed: %s" % "; ".join(failures))
	get_tree().quit(1)


func _battle() -> Node:
	var battle = BATTLE_SCENE.instantiate()
	add_child(battle)
	for _i in range(4):
		await get_tree().process_frame
	return battle


func _free(battle: Node) -> void:
	battle.queue_free()
	await get_tree().process_frame


func test_queued_tool_with_dead_target_releases_input() -> void:
	var battle = await _battle()
	RunManager.tool_inventory.assign(["base:frag_grenade"])
	var enemy: Node = battle.enemy_container.get_child(0)
	# A card still resolving holds the queue; it kills the tool's target.
	battle.combat.action_queue.enqueue(
		"slow_card",
		func() -> void:
			await get_tree().create_timer(0.05).timeout
			enemy.creature.apply_damage(99999)
			await get_tree().create_timer(0.05).timeout
	)
	battle.call("_begin_tool_targeting", 0, "base:frag_grenade", RunManager.get_tool_data("base:frag_grenade"))
	battle.call("_confirm_tool_targeting", enemy)
	await battle.combat.action_queue.drained
	_expect(not battle.get("_tool_resolving"), "tool input is released after its target died in the queue")
	_expect(RunManager.tool_inventory == ["base:frag_grenade"], "a tool whose target died is not consumed")
	await _free(battle)


func test_tools_refused_outside_player_turn() -> void:
	var battle = await _battle()
	RunManager.tool_inventory.assign(["base:energy_cell"])
	battle.use_tool(0)
	await get_tree().process_frame
	var opened: Node = battle.find_child("ToolUseConfirm", true, false)
	_expect(opened != null, "precondition: tools open a confirmation on the player's turn")
	if opened:
		opened.queue_free()
		await get_tree().process_frame
	battle.combat.state.is_player_turn = false
	battle.use_tool(0)
	await get_tree().process_frame
	_expect(battle.find_child("ToolUseConfirm", true, false) == null, "no tool confirmation during the enemy turn")
	battle.combat.state.is_player_turn = true
	battle.combat.set("_ending_turn", true)
	battle.use_tool(0)
	await get_tree().process_frame
	_expect(battle.find_child("ToolUseConfirm", true, false) == null, "no tool confirmation after End Turn")
	battle.combat.set("_ending_turn", false)
	await _free(battle)


func test_winning_card_stops_its_remaining_effects() -> void:
	var battle = await _battle()
	for extra in battle.enemy_container.get_children().slice(1):
		extra.creature.removed = true
		extra.free()
	var enemy: Node = battle.enemy_container.get_child(0)
	var card = CARD_INSTANCE.make("test:finisher", {
		"name": "test_finisher",
		"type": "attack",
		"effects": [{"type": "deal_damage", "amount": 99999, "no_str": true}, {"type": "gain_energy", "amount": 5}],
	})
	var energy_before: int = battle.player.energy
	await battle.combat.resolve_card_effect(card, enemy.creature)
	_expect(battle.is_game_over, "killing the last enemy wins the fight")
	_expect(battle.player.energy == energy_before, "the winning card's later effects do not run (energy %d → %d)" % [energy_before, battle.player.energy])
	await _free(battle)


## The real PlayerEntity has no `is_boss`; the hit chain must not assume it.
func test_enemy_attack_hits_the_real_player() -> void:
	var battle = await _battle()
	var enemy: Node = battle.enemy_container.get_child(0)
	battle.player.block = 0
	var hp_before: int = battle.player.health
	await ENEMY_TURN.execute_action(battle.combat, enemy.creature, {"type": "attack", "amount": 3})
	_expect(battle.player.health < hp_before, "an enemy attack damages the real player (%d → %d)" % [hp_before, battle.player.health])
	await _free(battle)


## End-to-end on the real scene: play an attack, end the turn, let every enemy
## act, twice. Any script error in the enemy turn fails the runner.
func test_two_full_rounds_on_the_real_battle() -> void:
	Engine.time_scale = 4.0
	var battle = await _battle()
	for enemy in battle.enemy_container.get_children():
		enemy.health = 999
		enemy.max_health = 999
	battle.player.health = 999
	battle.player.max_health = 999
	for round_number in [2, 3]:
		var target: Node = battle.enemy_container.get_child(0)
		var shot = battle.hand_view.node_of(battle.combat.add_card_to_hand("base:strike"))
		await get_tree().process_frame
		battle.play_spell(shot, target)
		battle._on_end_round_button_pressed()
		var reached := await _wait_until(
			func() -> bool:
				return battle.combat.state.is_player_turn and battle.combat.state.current_round == round_number,
			30.0
		)
		_expect(reached, "round %d starts after the enemy turn" % round_number)
		await battle.combat.action_queue.drained if battle.combat.action_queue.is_busy() else get_tree().process_frame
	_expect(battle.player.health < 999, "enemies dealt damage to the real player during their turns")
	Engine.time_scale = 1.0
	await _free(battle)


func _wait_until(condition: Callable, seconds: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(seconds * 1000.0)
	while not condition.call():
		if Time.get_ticks_msec() > deadline:
			return false
		await get_tree().process_frame
	return true


func test_enemy_prepares_while_the_last_discards_land() -> void:
	var battle = await _battle()
	await _wait_until(func(): return battle.hand.get_cards().size() == 5, 5.0)
	var starting_hand: Array = battle.hand.get_cards().duplicate()
	var airborne := [-1]
	var clock := get_tree().create_timer(5.0)
	var handoff_seconds := [0.0]
	battle.combat.turn_started.connect(func(side: String):
		if side == "enemy":
			handoff_seconds[0] = 5.0 - clock.time_left
			airborne[0] = starting_hand.filter(func(node):
				return not battle.hand.has_card(node) and not battle.discard_pile.has_card(node)
			).size()
	)
	seed(52719)  # fixed discard paths so the timing check is reproducible
	battle.combat.request_end_turn()
	await _wait_until(func(): return battle.combat.state.current_round == 2, 8.0)
	_expect(airborne[0] >= 1 and airborne[0] <= 2,
		"the enemy starts preparing as the last one or two discards fly (observed %d)" % airborne[0])
	_expect(handoff_seconds[0] <= 0.60,
		"five unplayed cards hand over the turn within 0.60 game seconds (observed %.3f)" % handoff_seconds[0])
	await _wait_until(func(): return battle.hand.get_cards().size() == 5, 5.0)
	for card in battle.combat.state.piles.hand.cards:
		_expect(battle.hand.has_card(battle.hand_view.node_of(card)), "next round's hand matches the cards drawn")
	await _free(battle)


## Observe actual card centers in scene coordinates at the first visible frame.
## A card can still belong to its old scene parent while it is in flight.
func _check_draw_origins(battle: Node, cards: Array, phase: String) -> void:
	var glyph: Rect2 = battle.deck.get_node("PileIcon").get_global_rect()
	var seen := {}
	var arrived := await _wait_until(func() -> bool:
		for card in cards:
			var node: Control = battle.hand_view.node_of(card)
			if not seen.has(card) and node != null and node.is_visible_in_tree():
				seen[card] = node.get_global_rect()
		return cards.all(func(card): return battle.hand.has_card(battle.hand_view.node_of(card))),
		8.0
	)
	_expect(arrived and seen.size() == cards.size(), "%s: every drawn card became visible and reached the hand" % phase)
	for bounds: Rect2 in seen.values():
		_expect(glyph.grow(48).has_point(bounds.get_center()) and bounds.size.x < glyph.size.x * 2.0,
			"%s: first visible card %s should emerge at pile-icon scale from %s" % [phase, bounds, glyph])


func test_opening_hand_and_card_effect_draw_from_the_left_pile() -> void:
	var battle = BATTLE_SCENE.instantiate()
	add_child(battle)
	var piles = battle.combat.state.piles
	await _wait_until(func(): return not piles.hand.is_empty(), 5.0)
	var opening: Array = piles.hand.cards.duplicate()
	_expect(opening.size() == 5, "opening deal moves five card instances")
	await _check_draw_origins(battle, opening, "opening deal")
	var top = piles.draw.top()
	var reload = battle.combat.add_card_to_hand("base:reload")
	battle.play_spell(battle.hand_view.node_of(reload), null)
	await _check_draw_origins(battle, [top], "played draw-one")
	_expect(piles.where(top) == "hand", "the draw-one effect takes the original top card")
	await _wait_until(func(): return not battle.combat.action_queue.is_busy(), 8.0)
	await _free(battle)


## Reproduce a real played card still travelling to discard when another draw
## needs it. Follow that same node to the right icon, back left, then into hand.
func test_reshuffle_waits_for_the_played_card_to_land() -> void:
	var battle = await _battle()
	await _wait_until(func(): return battle.hand.get_card_count() == 5, 8.0)
	var piles = battle.combat.state.piles
	for card in piles.draw.cards.duplicate():
		var node = battle.hand_view.node_of(card)
		battle.deck.remove_card(node)
		piles.move(card, "exhaust")
	var card = battle.combat.add_card_to_hand("base:defend")
	var node: Control = battle.hand_view.node_of(card)
	battle.play_spell(node, null)
	var launched := await _wait_until(func(): return piles.where(card) == "discard", 6.0)
	_expect(launched and not battle.discard_pile.has_card(node), "the played card is on its way to discard")
	var right: Vector2 = battle.discard_pile.get_node("PileIcon").get_global_rect().get_center()
	var left: Vector2 = battle.deck.get_node("PileIcon").get_global_rect().get_center()
	var visited := [false, false]
	var previous_notice: String = battle.get_node("NotificationLabel").text
	battle.combat.draw_cards(1)
	var arrived := await _wait_until(func() -> bool:
		var center := node.get_global_rect().get_center()
		if node.is_visible_in_tree():
			if right.distance_to(center) < 140.0:
				visited[0] = true
			if visited[0] and left.distance_to(center) < 140.0:
				visited[1] = true
		return battle.hand.has_card(node),
		8.0
	)
	_expect(visited[0] and visited[1], "the played card visibly passes discard, then draw, before entering hand")
	_expect(arrived and piles.where(card) == "hand", "the reshuffled instance lands in the matching hand slot")
	_expect(battle.get_node("NotificationLabel").text == previous_notice, "a normal reshuffle leaves the notification channel alone")
	await _free(battle)


func test_draw_across_reshuffle_keeps_hand_order() -> void:
	var battle = await _battle()
	await _wait_until(func(): return battle.hand.get_card_count() == 5, 8.0)
	var piles = battle.combat.state.piles
	while piles.draw.size() > 1:
		var card = piles.draw.top()
		piles.move(card, "discard")
		var node = battle.hand_view.node_of(card)
		battle.deck.remove_card(node)
		battle.discard_pile.add_card(node)
	var first = piles.draw.top()
	await battle.combat.draw_cards(3)
	await _wait_until(func(): return battle.hand.get_card_count() == piles.hand.size(), 8.0)
	var shown: Array = battle.hand.get_cards().map(func(node): return node.instance)
	_expect(piles.hand.cards[5] == first, "the remaining draw-pile card is dealt before the reshuffle")
	_expect(shown == piles.hand.cards, "cards after a mid-draw reshuffle reach the hand in drawn order")
	await _free(battle)

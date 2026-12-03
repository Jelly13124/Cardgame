extends Node

## A whole combat runs headless (STS2 TestMode): core/combat/combat_manager.gd
## with the null presenter plays a fight from setup to victory or defeat —
## no battle scene, no nodes — and the same seed replays the same fight.
## Plays made faster than they resolve still resolve in order.

const COMBAT_MANAGER = preload("uid://dumevejih8ygv")  # res://core/combat/combat_manager.gd
const COMBAT_PRESENTER = preload("uid://d2bnp6o5g3mb6")  # res://core/combat/combat_presenter.gd
const CREATURE = preload("uid://kab2636ev63e")  # res://core/combat/creature.gd
const RUN_RNG_SET = preload("uid://ealvw2c6utr7")  # res://core/rng/run_rng_set.gd
const MODEL_DB = preload("uid://8k42t37sefpw")  # res://core/content/model_db.gd

const STARTER := [
	"base:strike", "base:strike", "base:strike", "base:strike", "base:weak_strike",
	"base:defend", "base:defend", "base:defend", "base:defend", "base:siphon",
]


## A presenter whose card resolution takes real time, so plays queue up.
class SlowPresenter:
	extends COMBAT_PRESENTER
	var tree: SceneTree

	var finishing := 0

	func card_resolving(_card: Object) -> void:
		await tree.create_timer(0.05).timeout

	## The card's flight to its pile takes long; the queue must not wait for it.
	func card_finished(_card: Object, _pile: String) -> void:
		finishing += 1
		await tree.create_timer(0.5).timeout
		finishing -= 1


## A rule that draws one more card each turn.
class DrawOneMore:
	extends "res://core/listeners/listener.gd"
	func modify_hand_draw(calc) -> void:
		calc.value += 1


var failures: PackedStringArray = []


func _ready() -> void:
	call_deferred("_run")


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	failures.append(message)
	print("[FAIL] ", message)


func _run() -> void:
	var saved_rng = RunManager.run_rng
	var nodes_before := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var first: Array = await _fight("SIM1SEED22", 60)
	var nodes_after := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	_expect(first[0] == "victory", "the starter deck beats a Junk Picker headless (%s)" % first[0])
	_expect(nodes_after == nodes_before, "a headless combat creates no node (%d → %d)" % [nodes_before, nodes_after])
	var second: Array = await _fight("SIM1SEED22", 60)
	_expect(first[1] == second[1], "the same seed replays the same fight:\n%s\n%s" % [first[1], second[1]])
	var other: Array = await _fight("SIM2SEED33", 60)
	_expect(other[1] != first[1], "another seed plays another fight")
	var lost: Array = await _fight("SIM1SEED22", 5, 999)
	_expect(lost[0] == "defeat", "a 5-HP player loses to an enemy it cannot kill (%s)" % lost[0])
	await _test_rapid_plays()
	await _test_cleared_reservations()
	await _test_created_cards_respect_hand_limit()
	await _test_turn_draw()
	await _test_data_only_encounter()
	RunManager.run_rng = saved_rng
	if failures.is_empty():
		print("[OK] combat simulation passed")
		get_tree().quit(0)
		return
	push_error("combat simulation failed: %s" % "; ".join(failures))
	get_tree().quit(1)


func _combat(seed_string: String, hp: int, presenter = null) -> RefCounted:
	RunManager.run_rng = RUN_RNG_SET.new(seed_string)
	var player = CREATURE.player(hp, hp)
	for attr in ["strength", "constitution", "intelligence", "luck", "charm"]:
		player.set(attr, 3)
	var combat = COMBAT_MANAGER.new()
	if presenter != null:
		combat.presenter = presenter
	combat.setup({"player": player, "deck": STARTER, "encounter": ["base:trash_robot"], "relics": false})
	return combat


## Plays attacks at the first enemy, then anything else playable, then ends
## the turn — until the fight is over. Returns [outcome, log].
func _fight(seed_string: String, hp: int, enemy_hp := 0) -> Array:
	var combat = _combat(seed_string, hp)
	var log: Array = []
	combat.card_played.connect(func(c): log.append("play %s" % c.model_id))
	combat.round_changed.connect(
		func(r): log.append("round %d hp %d" % [r, combat.player.health])
	)
	await combat.start()
	if enemy_hp > 0:
		for e in combat.state.living_enemies():
			e.max_health = enemy_hp
			e.health = enemy_hp
	var turns := 0
	while not combat.is_game_over and turns < 40:
		turns += 1
		var played := true
		while played and not combat.is_game_over:
			played = false
			for card in combat.state.piles.hand.cards.duplicate():
				if not combat.can_play_card(card):
					continue
				var target = combat.state.living_enemies()[0] if card.requires_enemy_target() else null
				if combat.play_card(card, target):
					await _drain(combat)
					played = true
					break
		if combat.is_game_over:
			break
		combat.request_end_turn()
		await _drain(combat)
	log.append("end %s" % combat.state.outcome)
	return [combat.state.outcome, log]


func _drain(combat) -> void:
	while combat.action_queue.is_busy():
		await combat.action_queue.drained


## Three Strikes played in one frame, while the first still resolves, end the
## same way as three Strikes played one after another.
func _test_rapid_plays() -> void:
	var results: Array = []
	for rapid in [true, false]:
		var slow = SlowPresenter.new()
		slow.tree = get_tree()
		var combat = _combat("SIM3SEED44", 60, slow)
		await combat.start()
		var enemy = combat.state.living_enemies()[0]
		enemy.max_health = 999
		enemy.health = 999
		var log: Array = []
		combat.card_played.connect(func(c): log.append(c.model_id))
		var strikes: Array = []
		for _i in range(3):
			var s = combat.add_card_to_hand("base:strike")
			s.cost_override = 0
			strikes.append(s)
		for s in strikes:
			combat.play_card(s, enemy)
			if not rapid:
				await _drain(combat)
		await _drain(combat)
		if rapid:
			_expect(slow.finishing > 0, "the queue does not wait for played cards to land in their pile")
		while slow.finishing > 0:
			await get_tree().process_frame
		results.append([enemy.health, log, combat.state.attacks_played_this_turn])
	_expect(results[0] == results[1], "rapid plays resolve like sequential ones: %s vs %s" % results)
	_expect(results[0][2] == 3, "each queued Strike counted once (%d)" % results[0][2])


func _test_cleared_reservations() -> void:
	var combat = _combat("SIM4SEED55", 60)
	await combat.start()
	var shot = combat.add_card_to_hand("base:strike")
	while combat.state.piles.hand.size() < combat.state.piles.HAND_LIMIT:
		combat.add_card_to_hand("base:defend")
	combat.state.attack_limit_per_turn = 2
	combat.state.attacks_left_this_turn = 1
	shot.cost_override = 2
	combat.action_queue.enqueue("hold", func(): await get_tree().process_frame)
	combat.play_card(shot, combat.state.living_enemies()[0])
	_expect(combat.state.attacks_left_this_turn == 1, "a waiting shot has not consumed the limited attack")
	shot.cost_override = 0
	combat.restore_attack_allowance()
	await combat.draw_cards(1)
	_expect(combat.add_card_to_hand("base:defend") == null, "draw and create leave room for a queued refund")
	combat.action_queue.clear_pending()
	combat.action_queue.clear_pending()
	_expect(combat.state.piles.hand.size() == combat.state.piles.HAND_LIMIT
		and combat.state.piles.hand.has(shot), "the queue returns its reserved hand slot to the same card")
	_expect(combat.player.energy == 3 and combat.state.attacks_left_this_turn == 2,
		"clearing twice refunds the original price once and respects the intervening Reload")
	await _drain(combat)


## A card created into a full hand is not made (the old hand refused it).
func _test_created_cards_respect_hand_limit() -> void:
	var combat = _combat("SIM4SEED55", 60)
	await combat.start()
	while combat.state.piles.hand.size() < combat.state.piles.HAND_LIMIT:
		combat.add_card_to_hand("base:defend")
	_expect(combat.add_card_to_hand("base:reload") == null, "no card is created past the hand limit")
	_expect(combat.state.piles.hand.size() == combat.state.piles.HAND_LIMIT, "the hand stays at the limit")


## A turn draws the hero's hand draw (5 unless the hero says otherwise),
## changed by modify_hand_draw listeners (STS2 Hook.ModifyHandDraw).
func _test_turn_draw() -> void:
	var combat = _combat("DRAWFIVE01", 60)
	await combat.start()
	_expect(combat.state.piles.hand.cards.size() == 5, "a turn draws 5 cards (%d)" % combat.state.piles.hand.cards.size())
	var three = _combat_with({"hand_draw": 3})
	await three.start()
	_expect(three.state.piles.hand.cards.size() == 3, "a hero with hand_draw 3 draws 3 (%d)" % three.state.piles.hand.cards.size())
	var more = _combat("DRAWFIVE01", 60)
	more.combat_hooks.add_listener(DrawOneMore.new())
	await more.start()
	_expect(more.state.piles.hand.cards.size() == 6, "a draw listener adds a card (%d)" % more.state.piles.hand.cards.size())


func _combat_with(extra: Dictionary) -> RefCounted:
	RunManager.run_rng = RUN_RNG_SET.new("DRAWFIVE01")
	var player = CREATURE.player(60, 60)
	var combat = COMBAT_MANAGER.new()
	var config := {"player": player, "deck": STARTER, "encounter": ["base:trash_robot"], "relics": false}
	config.merge(extra, true)
	combat.setup(config)
	return combat


## Adding a card and an enemy that use existing effects must work by data alone,
## from drawing the card through resolving the enemy's move.
func _test_data_only_encounter() -> void:
	const CARD := "fixture:field_guard"
	const ENEMY := "fixture:training_drone"
	MODEL_DB.inject_dir("res://tests/fixtures/combat_extension", "fixture")
	var loaded := MODEL_DB.has("card", CARD) and MODEL_DB.has("monster", ENEMY)
	_expect(loaded, "the extra card and enemy load from their JSON files")
	if loaded:
		var combat = _combat_with({"deck": [CARD], "encounter": [ENEMY], "hand_draw": 1})
		await combat.start()
		var hand: Array = combat.state.piles.hand.cards
		var enemies: Array = combat.state.living_enemies()
		var matched: bool = (
			hand.size() == 1 and hand[0].model_id == CARD
			and enemies.size() == 1 and enemies[0].enemy_id == ENEMY
		)
		_expect(matched, "the combat starts with the configured card and enemy")
		if matched:
			var hp: int = combat.player.health
			var energy: int = combat.player.energy
			_expect(combat.play_card(hand[0], null), "the configured card is playable")
			await _drain(combat)
			_expect(combat.player.block == 4 and combat.player.energy == energy, "the card grants 4 block and refunds its 1 energy")
			_expect(combat.request_end_turn(), "the new enemy gets its turn")
			await _drain(combat)
			_expect(combat.player.health == hp - 3, "the configured 7-damage move deals 3 through 4 block")
	MODEL_DB.remove("card", CARD)
	MODEL_DB.remove("monster", ENEMY)

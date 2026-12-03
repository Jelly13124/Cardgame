extends Node

## Shows the combat piles (core/combat/piles.gd) with card-framework nodes: one
## card node per card instance, kept in the Deck / Hand / DiscardPile
## containers, and the draw, reshuffle and discard animations. The piles are
## the truth; this view follows their events, one animation batch at a time.

var screen: Node
var deck: Node
var discard_pile: Node
var hand: Node
var card_factory: Node

var _nodes: Dictionary = {}  # card instance -> card node
var _returning_discards: Dictionary = {}  # played nodes still flying to the right pile
var _busy := false
var _queue: Array = []  # [kind, payload]


## Card nodes for every card in the draw pile (hidden in the Deck container).
func build(piles: RefCounted) -> void:
	deck.clear_cards()
	discard_pile.clear_cards()
	for card in piles.draw.cards:
		create_node(card, "draw")
	screen._update_ui_labels()


func node_of(card: Object) -> Node:
	var node = _nodes.get(card)
	return node if node != null and is_instance_valid(node) else null


func forget(card: Object) -> void:
	_nodes.erase(card)


## A node for `card` in the container of `pile` ("hand", "draw", "discard").
func create_node(card: Object, pile: String) -> Node:
	var container: Node = hand if pile == "hand" else (deck if pile == "draw" else discard_pile)
	var node = card_factory.create_card(card.model_id, container)
	if node == null:
		return null
	node.instance = card
	if node.has_method("set_card_data"):
		node.set_card_data(card.card_info)
	_nodes[card] = node
	screen._update_ui_labels()
	return node


## A resolved play always completes its visible trip to discard. A queued
## reshuffle can then take the same card out, even if the rules have moved on.
func finish_played_discard(node: Control) -> void:
	_returning_discards[node] = true
	await screen.card_animator.fly_to_discard(node)
	if is_instance_valid(node) and is_inside_tree():
		discard_pile.add_card(node)
	_returning_discards.erase(node)


## Play a draw's events (core/combat/piles.gd) after any batch still running.
func animate_draw(events: Array) -> void:
	await _run_queued("draw", events)


## End of turn: each discarded hand card flies to the discard pile.
func animate_discard(cards: Array, overlap_enemy_turn := false) -> void:
	await _run_queued("discard", cards, overlap_enemy_turn)


func _run_queued(kind: String, payload: Array, overlap_enemy_turn := false) -> void:
	var done := [false]
	_queue.append([kind, payload, done, overlap_enemy_turn])
	if not _busy:
		_drain()
	while not done[0] and is_inside_tree():
		await get_tree().process_frame


func _drain() -> void:
	_busy = true
	while not _queue.is_empty():
		var item: Array = _queue.pop_front()
		if item[0] == "draw":
			await _play_draw(item[1])
		else:
			await _play_discard(item[1], item[2] if item[3] else [])
		item[2][0] = true
	_busy = false


## Consecutive draws overlap; a reshuffle is a barrier between two deals.
func _play_draw(events: Array) -> void:
	var i := 0
	while i < events.size():
		var event: Dictionary = events[i]
		if event.kind == "draw":
			var nodes: Array = []
			while i < events.size() and events[i].kind == "draw":
				var node := node_of(events[i].card)
				if node != null and deck.has_card(node):
					nodes.append(node)
				i += 1
			if not nodes.is_empty():
				await _fly_batch(nodes, true)
			continue
		if event.kind == "reshuffle":
			var returning: Array = []
			for card in event.cards:
				var node := node_of(card)
				if node != null:
					returning.append(node)
			# Played-card discard flights run alongside the action queue.
			# Leave those cards alone until they actually reach the right pile.
			while returning.any(func(node) -> bool: return _returning_discards.has(node)):
				await get_tree().process_frame
			returning = returning.filter(discard_pile.has_card)
			if not returning.is_empty():
				await _fly_batch(returning, false)
		elif event.kind == "hand_full":
			screen.show_notification("HAND FULL", Color(1, 0.4, 0.4))
		i += 1


## Transfer the actual nodes. A card counts in its source up to departure,
## in neither pile in flight, and in its destination only after it lands.
func _fly_batch(nodes: Array, drawing: bool) -> void:
	var source: Node = deck if drawing else discard_pile
	var duration := 0.38 if drawing else 0.50
	var stagger := 0.075 if drawing else minf(0.045, 0.23 / maxi(1, nodes.size() - 1))
	var elapsed := 0.0
	var launched := 0
	var landed := 0
	if drawing:
		var order: Array = hand.get_cards().duplicate()
		order.append_array(nodes)
		# A rule may also grant a card directly to hand while this batch is
		# queued. Insert the deal before that later grant, in the model's order.
		# An end-turn command can already have emptied the logical hand.
		var model_order: Array = []
		for card in screen.combat.state.piles.hand.cards:
			var node := node_of(card)
			if order.has(node):
				model_order.append(node)
		hand.reserve_deal(model_order if model_order.size() == order.size() else order)
	while landed < nodes.size() and is_inside_tree():
		var start: Vector2 = screen.card_animator.pile_center(source)
		var target := {
			"center": screen.card_animator.pile_center(deck),
			"angle_deg": 0.0,
			"scale": screen.card_animator.FLIGHT_END_SCALE,
		}
		for i in range(landed, nodes.size()):
			var age := elapsed - i * stagger
			if age < 0.0:
				break
			var node: Control = nodes[i]
			if i >= launched:
				source.remove_card(node)
				screen.card_animator.start_pile_flight(node)
				launched += 1
			if drawing:
				target = hand.target_of(node)
			screen.card_animator.pose_pile_flight(node, start, target, minf(1.0, age / duration), drawing)
			if age >= duration:
				screen.card_animator.end_pile_flight(node)
				if drawing:
					hand.receive_dealt_card(node)
				else:
					deck.add_card(node)
				landed += 1
				screen._update_ui_labels()
		if landed < nodes.size():
			await get_tree().process_frame
			elapsed += get_process_delta_time()
	if drawing:
		hand.finish_deal()


## The enemy can prepare during the last two flights. The hand keeps ownership
## of the entire batch so the next draw never overtakes a card on its way out.
func _play_discard(cards: Array, ready_for_enemy: Array) -> void:
	const STAGGER := 0.055
	var landed := [0]
	var flying := 0
	for k in range(cards.size()):
		var node = node_of(cards[k])
		if node == null:
			continue
		# Detach from the hand first so the other cards re-fan around the gap.
		if node.card_container and node.card_container.has_card(node):
			node.card_container.remove_card(node)
		flying += 1
		_discard_after_flight(node, landed)
		if k < cards.size() - 1:
			await _wait(STAGGER)
	while landed[0] < flying and is_inside_tree():
		if not ready_for_enemy.is_empty() and flying - landed[0] <= 2:
			ready_for_enemy[0] = true
		await get_tree().process_frame


func _discard_after_flight(node: Node, landed: Array) -> void:
	# The simultaneous end-of-turn fan has a shorter flight than one just-played card.
	await screen.card_animator.fly_to_discard(node, 1.25)
	if is_instance_valid(node):
		discard_pile.add_card(node)
	landed[0] += 1


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

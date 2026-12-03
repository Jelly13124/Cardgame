extends "res://core/combat/combat_presenter.gd"

## The battle screen's presenter (STS2 Nodes reacting to commands): plays every
## animation and pause the combat rules ask for, on the screen's views. Rules
## state has already changed when these run; nothing here changes it.

const COMBAT_FX = preload("uid://dx2h4lk8uoasg")  # res://ui/battle/combat_fx.gd
const COMBAT_SOURCE = preload("uid://jgs131055xrk")  # res://core/combat/combat_source.gd
const GUNSHOT_FX = preload("uid://dtbv0rkg6jr40")  # res://ui/battle/gunshot_fx.gd

## The battle screen (battle_scene.gd): views, hand view, animator, HUD.
var screen: Node = null
var _raised_card: Object
var _raise_timer: SceneTreeTimer


func _init(p_screen: Node) -> void:
	screen = p_screen


func wait(seconds: float) -> void:
	if _alive():
		await screen.get_tree().create_timer(seconds).timeout


func notify(text: String, color: Color = Color.WHITE) -> void:
	if _alive():
		screen.show_notification(text, color)


func sfx(name: String, volume_db := 0.0, pitch := 1.0, variance := 0.0) -> void:
	AudioManager.play_sfx(name, volume_db, pitch, variance)


func refresh() -> void:
	if _alive():
		screen._update_ui_labels()


func update_polarity() -> void:
	if _alive():
		screen.update_polarity_hud()


func set_callout(set_id: String, color: Color) -> void:
	if _alive():
		screen.show_set_callout(set_id, color)


func creature_added(creature: Object) -> void:
	if _alive() and not creature.is_player():
		screen.spawn_enemy_view(creature)


func creature_removed(creature: Object) -> void:
	var view = screen.view_of(creature) if _alive() else null
	if view != null:
		view.queue_free()


func card_windup(dealer: Object, target: Object, card: Object = null) -> void:
	var shooter = screen.view_of(dealer) if _alive() else null
	var victim = screen.view_of(target) if _alive() else null
	if shooter == null or victim == null:
		return
	var timer := _raise_timer if card != null and card == _raised_card else null
	_raise_timer = null
	_raised_card = null
	await GUNSHOT_FX.play(screen, shooter, victim, card != null and card.model_id == "base:charged_shot", timer)


func card_status_contact(target: Object, status: String) -> void:
	var view = screen.view_of(target) if _alive() else null
	if view != null:
		view.play_status_contact(status)


func hit(target: Object, result: Object, tags: Dictionary) -> void:
	var view = screen.view_of(target) if _alive() else null
	if view == null:
		return
	if str(tags.get("source", "")) in COMBAT_SOURCE.DETACHED_FEEDBACK_KINDS:
		view.play_hit(result, tags)
	else:
		await view.play_hit(result, tags)
	if result.killed and is_instance_valid(view) and view.has_method("play_death"):
		view.play_death()


func hp_lost(creature: Object, amount: int) -> void:
	var view = screen.view_of(creature) if _alive() else null
	if view == null:
		return
	view.play_hp_loss(amount)
	if not creature.is_alive() and view.has_method("play_death"):
		view.play_death()


func pulse(creature: Object, property: String, peak: Variant, rest: Variant, seconds: float) -> void:
	var view = screen.view_of(creature) if _alive() else null
	if view == null or not view.is_inside_tree():
		return
	var tween: Tween = view.create_tween()
	tween.tween_property(view, property, peak, seconds)
	tween.tween_property(view, property, rest, seconds)
	await tween.finished


func enemy_attack(enemy: Object) -> void:
	var view = screen.view_of(enemy) if _alive() else null
	if view == null:
		return
	if view.has_method("play_attack") and view.has_attack_animation():
		view.play_attack()
		# Damage lands on the hit frame; the recoil keeps playing underneath it.
		await view.attack_contact
		return
	await wait(0.22 / COMBAT_FX.ATTACK_PLAYBACK_RATE)


## Frame-based enemies keep their existing pacing. The four articulated
## characters act with their bodies while the UI stays in its own layer.
const ENEMY_POSES := {
	"block": ["scale", Vector2(1.2, 1.2), Vector2.ONE, 0.10],
	"breakable_block": ["scale", Vector2(1.16, 1.16), Vector2.ONE, 0.10],
	"reflective_plating": ["modulate", Color(1.25, 1.35, 1.5), Color.WHITE, 0.16],
	"telegraph": ["modulate", Color(1.4, 1.1, 0.4), Color.WHITE, 0.25],
	"summon": ["scale", Vector2(1.15, 1.15), Vector2.ONE, 0.12],
	"buff_self": ["modulate", Color(1.5, 0.7, 0.7), Color.WHITE, 0.20],
	"add_curse": ["modulate", Color(0.85, 0.6, 1.2), Color.WHITE, 0.15],
	"interrupt": ["scale", Vector2(0.9, 1.1), Vector2.ONE, 0.10],
}


func enemy_pose(enemy: Object, kind: String) -> void:
	var view = screen.view_of(enemy) if _alive() else null
	if view == null:
		return
	if kind == "stunned":
		# The common stun skip already has its short pause in the turn runner.
		view.play_body_action("interrupt")
		return
	var cue: Array = ENEMY_POSES[kind]
	if view.play_body_action(kind):
		await wait(2.0 * float(cue[3]))
	else:
		await pulse(enemy, cue[0], cue[1], cue[2], cue[3])


func card_play_started(card: Object) -> void:
	var node = screen.hand_view.node_of(card) if _alive() else null
	if node == null:
		return
	if node.card_container and node.card_container.has_card(node):
		node.card_container.remove_card(node)
	screen.card_animator.prepare_for_play(node)
	screen.card_animator.enqueue_card(node)


func card_play_refused(card: Object) -> void:
	var node = screen.hand_view.node_of(card) if _alive() else null
	if node != null:
		screen.hand.add_card(node)
		screen.ui_manager.flash_refused_card(node)


func turn_banner(side: String) -> void:
	if _alive():
		screen.ui_manager.show_turn_banner(side)


func energy_denied() -> void:
	if _alive():
		screen.ui_manager.deny_energy()


func card_resolving(card: Object) -> void:
	var node = screen.hand_view.node_of(card) if _alive() else null
	_raised_card = null
	_raise_timer = null
	if node != null:
		if card.type() == "attack" and card.requires_enemy_target():
			_raised_card = card
			_raise_timer = GUNSHOT_FX.raise_gun(screen, screen.player, card.model_id == "base:charged_shot")
		await screen.card_animator.begin_resolving(node)


func card_finished(card: Object, pile: String) -> void:
	_release_unused_aim(card)
	var node = screen.hand_view.node_of(card) if _alive() else null
	if node == null:
		return
	if node.card_container and node.card_container.has_card(node):
		node.card_container.remove_card(node)
	if pile == "exhaust":
		await screen.card_animator.burn_exhaust(node)
		screen.hand_view.forget(card)
		if is_instance_valid(node):
			node.queue_free()
	else:
		await screen.hand_view.finish_played_discard(node)
	if _alive():
		screen._update_ui_labels()


func card_play_cancelled(card: Object) -> void:
	_release_unused_aim(card)
	var node = screen.hand_view.node_of(card) if _alive() else null
	if node != null:
		screen.card_animator.return_to_hand(node)


func _release_unused_aim(card: Object) -> void:
	if card != _raised_card:
		return
	_raised_card = null
	_raise_timer = null
	if _alive() and is_instance_valid(screen.player):
		screen.player.cancel_attack()


func cards_drawn(events: Array) -> void:
	if _alive():
		await screen.hand_view.animate_draw(events)


func hand_discarded(cards: Array) -> void:
	if _alive():
		await screen.hand_view.animate_discard(cards, true)


func card_created(card: Object, pile: String) -> void:
	if _alive():
		screen.hand_view.create_node(card, pile)


func discover(ids: Array, pool: String) -> String:
	if not _alive():
		return ""
	return await screen.open_discover_modal(ids, pool)


func _alive() -> bool:
	return screen != null and is_instance_valid(screen) and screen.is_inside_tree()

extends Node

const BATTLE = preload("uid://dnhj5pp3c1v2l")  # res://ui/battle/battle_screen.tscn
const TEST_SAVE_ROOT = preload("uid://c5pfll7nw68un")  # res://tests/support/test_save_root.gd
const ENCOUNTERS = preload("uid://mlx3xqfjwlpq")  # res://core/run/encounters.gd
const ROOMS := [
	"base:glowtail_scorpion", "base:bald_buzzard", "base:sinkhole_mole",
]
## Zero-based contact cels from the approved SpriteCast performances.
const CONTACT := {
	"base:glowtail_scorpion": 11, "base:bald_buzzard": 12, "base:sinkhole_mole": 11,
}

var failures: Array[String] = []

func _ready() -> void:
	TEST_SAVE_ROOT.use("spritecast_battle")
	call_deferred("_run")

func _exit_tree() -> void:
	TEST_SAVE_ROOT.release()

func _expect(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)
		print("[FAIL] ", message)

func _run() -> void:
	RunManager.start_new_run("base:cowboy_bill", [], 0, "CAST1203")
	MetaProgress.tutorial_seen = true
	for room in ROOMS:
		await _fight(room)
	if failures.is_empty():
		print("[OK] All eight SpriteCast attacks land once and return to rest in battle")
	get_tree().quit(0 if failures.is_empty() else 1)

func _fight(room: String) -> void:
	RunManager.current_encounter = ENCOUNTERS.monsters_of(room)
	RunManager.current_health = RunManager.max_health
	var battle = BATTLE.instantiate()
	get_tree().root.add_child(battle)
	get_tree().current_scene = battle
	await get_tree().process_frame
	var contacts := {}
	for actor in battle.combat.state.living_enemies():
		var id: String = actor.enemy_id
		var view = battle.view_of(actor)
		var sprite: AnimatedSprite2D = view._sprite
		var frames := sprite.sprite_frames
		_expect(frames.get_frame_count(&"attack") == 24 and frames.get_animation_speed(&"attack") == 60.0
			and not frames.get_animation_loop(&"attack"), id + " preserves the 24 original cels at their authored frame rate")
		var rest := frames.get_frame_texture(&"attack", 0)
		_expect(rest.get_size() == Vector2(256, 256) and rest.get_image().get_used_rect().end.y in [252, 253],
			id + " uses the approved scale and shared ground line")
		var rest_x := sprite.position.x
		contacts[id] = []
		view.attack_contact.connect(func():
			contacts[id].append(sprite.frame)
			var effective_fps := frames.get_animation_speed(&"attack") * sprite.get_playing_speed()
			_expect(is_equal_approx(effective_fps, 66.0), id + " plays its attack at 66 cels per battle second")
			_expect(is_equal_approx(sprite.position.x, rest_x), id + " keeps its base planted"))
		# Advance just the opening telegraphs so this round exercises a real damaging move.
		while actor.moves.peek().type == "telegraph":
			actor.moves.consume()
	var round_before: int = battle.combat.state.current_round
	var hp_before: int = battle.player.health
	battle._on_end_round_button_pressed()
	var deadline := Time.get_ticks_msec() + 15000
	while battle.combat.state.current_round == round_before and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	_expect(battle.combat.state.current_round == round_before + 1 and battle.player.health < hp_before,
		room + " resolves attacks and opens the next player turn")
	if room == "base:glowtail_scorpion":
		_expect(battle.player.health == hp_before - 5 and battle.player.get_status_stacks("poison") == 1,
			"the sting deals 3, then 2 poison damage and leaves one stack at the next player turn")
	await get_tree().create_timer(0.40).timeout
	for actor in battle.combat.state.living_enemies():
		var id: String = actor.enemy_id
		var sprite: AnimatedSprite2D = battle.view_of(actor)._sprite
		_expect(contacts[id] == [CONTACT[id]], id + " emits one contact on the authored frame")
		_expect(sprite.frame == 0 and not sprite.is_playing(), id + " returns to its rest frame")
	get_tree().current_scene = self
	battle.queue_free()
	await get_tree().process_frame

extends Node

## Every creature in battle stands on a contact shadow (docs/art-style-reference.md,
## "Grounding and focus"): one flat dark ellipse under its feet, drawn at runtime
## behind the body, about as wide as its stance and a quarter as tall. A dying
## enemy's shadow fades with its dissolving body instead of vanishing at once.

const BATTLE_SCENE = preload("uid://dnhj5pp3c1v2l")  # res://ui/battle/battle_screen.tscn
const TEST_SAVE_ROOT = preload("uid://c5pfll7nw68un")  # res://tests/support/test_save_root.gd

var failures: PackedStringArray = []


func _ready() -> void:
	call_deferred("_run")


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	failures.append(message)
	print("[FAIL] ", message)


func _run() -> void:
	TEST_SAVE_ROOT.use("contact_shadow")
	await _test_creatures_stand_on_shadows()
	TEST_SAVE_ROOT.release()
	if failures.is_empty():
		print("[OK] contact shadow passed")
		get_tree().quit(0)
		return
	push_error("contact shadow failed: %s" % "; ".join(failures))
	get_tree().quit(1)


func _test_creatures_stand_on_shadows() -> void:
	RunManager.start_new_run("base:cowboy_bill", [], 0, "SHADOW01")
	RunManager.current_encounter = ["base:rust_brute", "base:scrap_rat"]
	RunManager.last_battle_node_type = "enemy"
	MetaProgress.tutorial_seen = true
	var battle = BATTLE_SCENE.instantiate()
	get_tree().root.add_child(battle)
	get_tree().current_scene = battle
	for _i in range(30):
		await get_tree().process_frame

	var player: Node2D = battle.player
	var feet: Vector2 = player.to_global(Vector2(0, player.FOOT_BASELINE_Y))
	_check_shadow(player, feet, player.TARGET_DISPLAY_HEIGHT * player.global_scale.x, "Bill")
	for enemy in battle.enemy_container.get_children():
		var size: Vector2 = enemy._display_size * enemy.global_scale
		var frame: Texture2D = enemy._sprite.sprite_frames.get_frame_texture("attack", 0)
		var padding: float = float(frame.get_height() - frame.get_image().get_used_rect().end.y) * enemy._sprite.scale.y
		_check_shadow(enemy, enemy.to_global(Vector2(0, -padding)), size.x, enemy.name)

	var dying: Node2D = battle.enemy_container.get_child(0)
	var shadow := dying.get_node_or_null("ContactShadow") as Node2D
	var spot := shadow.global_position if shadow else Vector2.ZERO
	dying.play_death()
	await get_tree().process_frame
	_expect(shadow != null and is_instance_valid(shadow) and shadow.get_parent() != battle.enemy_container,
		"a dying enemy leaves its shadow behind, outside the enemy container")
	if shadow and is_instance_valid(shadow):
		_expect(shadow.global_position.distance_to(spot) < 1.0, "the left shadow stays where the enemy stood")
		var start_alpha := shadow.modulate.a
		await get_tree().create_timer(0.8).timeout
		_expect(is_instance_valid(shadow) and shadow.modulate.a < start_alpha, "the left shadow fades with the body")
		await get_tree().create_timer(1.4).timeout
		_expect(not is_instance_valid(shadow), "the left shadow cleans itself up")

	get_tree().current_scene = null
	battle.queue_free()
	await get_tree().process_frame
	RunManager.is_run_active = false


func _check_shadow(actor: Node2D, feet: Vector2, body_width: float, label: String) -> void:
	var shadow := actor.get_node_or_null("ContactShadow") as Node2D
	_expect(shadow != null and shadow.is_visible_in_tree(), "%s stands on a visible contact shadow" % label)
	if shadow == null:
		return
	_expect(shadow.global_position.distance_to(feet) < 1.5,
		"%s's shadow sits at its feet (%s vs %s)" % [label, shadow.global_position, feet])
	var body := actor.get_node_or_null("HitReaction")
	_expect(body != null and shadow.get_index() < body.get_index(), "%s's shadow is drawn behind the body" % label)
	var width: float = shadow.width * shadow.global_scale.x
	_expect(width > body_width * 0.3 and width < body_width * 1.2,
		"%s's shadow is about as wide as the stance (%.0f px for a %.0f px body)" % [label, width, body_width])
	_expect(is_equal_approx(shadow.height, shadow.width * shadow.HEIGHT_RATIO), "%s's shadow is a flat ellipse" % label)
	var c: Color = shadow.color
	_expect(c.get_luminance() < 0.15 and c.a <= 0.4, "%s's shadow is a soft dark tone, not a black hole" % label)

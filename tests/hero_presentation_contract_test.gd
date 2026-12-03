extends Node

## Regression contract for Cowboy Bill's runtime presentation.
## The authored frames are high-resolution and opaque enough to survive the
## battle backdrop, while the runtime keeps the hero at the compact combat
## height.  Idle and attack must share one baseline and anchor system.

const HERO_DIR := "res://battle_scene/assets/images/heroes/cowboy_bill/"
const PLAYER_VIEW = preload("uid://dky1c70n7vcfn")  # res://ui/battle/player_view.gd
const BATTLE = preload("uid://dnhj5pp3c1v2l")  # res://ui/battle/battle_screen.tscn
const ENEMY_TURN = preload("uid://d4np8yrt1ml3v")  # res://core/combat/enemy_turn.gd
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
	TEST_SAVE_ROOT.use("bill_presentation")
	_test_frames_are_high_res_and_not_matte_faded()
	_test_runtime_uses_one_compact_scale_and_baseline()
	_test_runtime_keeps_combat_anchors_together()
	await _test_live_shot_raises_the_gun_over_planted_boots()
	TEST_SAVE_ROOT.release()
	if failures.is_empty():
		print("[OK] hero presentation contract passed")
		get_tree().quit(0)
		return
	push_error("hero presentation contract failed: %s" % "; ".join(failures))
	get_tree().quit(1)


func _test_live_shot_raises_the_gun_over_planted_boots() -> void:
	RunManager.start_new_run("base:cowboy_bill", [], 0, "BILLSHOT01")
	RunManager.current_encounter = ["base:rust_brute"]
	MetaProgress.tutorial_seen = true
	var battle = BATTLE.instantiate()
	get_tree().root.add_child(battle)
	get_tree().current_scene = battle
	await get_tree().create_timer(0.6).timeout
	var sprites: Array[Node] = battle.player.find_children("*", "AnimatedSprite2D", true, false)
	var sprite: AnimatedSprite2D = sprites.front() if not sprites.is_empty() else null
	_expect(sprite != null and sprite.is_visible_in_tree(), "normal battles mount Bill's drawn action cels")
	if sprite != null:
		var frames := sprite.sprite_frames
		_expect(frames.get_frame_count(&"attack") == 24 and not frames.get_animation_loop(&"attack"), "the shot plays 24 non-looping cels")
		for socket in [&"muzzles", &"chests"]:
			_expect(frames.get_meta(socket)[&"attack"].size() == 24, "the shot tracks its %s on every cel" % socket)
		var fire_frame := int(frames.get_meta(&"attack_fire_frame", 3))
		_test_registered_soles(frames)
		# A pre-shot trigger can outlast the normal card slide. There is no discharge yet.
		battle.player.play_attack()
		_expect(is_equal_approx(sprite.get_playing_speed(), 1.10), "only Bill's attack plays ten percent faster")
		await get_tree().create_timer(0.65).timeout
		_expect(sprite.animation == &"aim" and sprite.frame == fire_frame - 1 and not sprite.is_playing(), "delayed attacks hold the aimed cel until combat discharges")
		battle.player.creature.add_block(1)
		_expect(battle.player.has_node("BlockGain"), "passive block shows the same shield during an aimed shot")
		_expect(sprite.animation == &"aim" and sprite.frame == fire_frame - 1, "a passive shield cannot take an armed shot out of its aim")
		battle.player.cancel_attack()
		_expect(sprite.animation == &"idle", "cancelling an armed shot restores the rest pose")
		var enemy = battle.enemy_container.get_child(0)
		var hp: int = enemy.health
		var resting: Vector2 = battle.player.get_muzzle_global_position()
		var card = battle.hand_view.node_of(battle.combat.add_card_to_hand("base:strike"))
		var flashes: Array[int] = []
		battle.child_entered_tree.connect(func(node: Node):
			if node is Sprite2D and node.texture and node.texture.resource_path.ends_with("/muzzle_flash.png"):
				flashes.append(sprite.frame if sprite.animation == &"attack" else -1)
				_expect(is_equal_approx(sprite.get_playing_speed(), 1.10), "discharge keeps the attack rate")
		)
		var highest := resting.y
		var duration := 0.0
		battle.play_spell(card, enemy)
		var timeout := get_tree().create_timer(1.5)
		while timeout.time_left > 0.0:
			await get_tree().process_frame
			if sprite.animation in [&"aim", &"attack"]:
				duration += get_process_delta_time()
				highest = minf(highest, battle.player.get_muzzle_global_position().y)
		_expect(flashes == [fire_frame] and enemy.health < hp and resting.y - highest > 55.0,
			"Strike raises the pistol, shows its discharge and damages the chosen enemy")
		_expect(duration <= 0.46, "the ordinary shot settles within 0.46 s of acting (%.3f s)" % duration)
		_expect(sprite.animation == &"idle", "the shooter returns to his rest silhouette")
		await _test_defend_keeps_the_hud_still(battle, sprite)
		await _test_enemy_hit_reacts(battle, enemy, sprite)
	get_tree().current_scene = null
	battle.queue_free()
	await get_tree().process_frame
	RunManager.is_run_active = false


func _test_registered_soles(frames: SpriteFrames) -> void:
	var rest := frames.get_frame_texture(&"idle", 0).get_image()
	if rest == null or rest.is_empty():
		_expect(false, "the idle drawing can be inspected for ground registration")
		return
	var baseline := rest.get_used_rect().end.y
	var soles := Rect2i(0, baseline - 12, rest.get_width(), 12)
	var pixels := rest.get_region(soles).get_data()
	var crown := _opaque_rect(rest).position.y
	for clip in [&"attack", &"hit"]:
		_expect(frames.has_animation(clip), "Bill has a drawn %s reaction" % clip)
		if not frames.has_animation(clip):
			continue
		for index in frames.get_frame_count(clip):
			var image := frames.get_frame_texture(clip, index).get_image()
			_expect(image.get_size() == rest.get_size() and image.get_region(soles).get_data() == pixels,
				"%s cel %d keeps both inked soles registered to the resting feet" % [clip, index])
			_expect(absi(_opaque_rect(image).position.y - crown) <= 8,
				"%s cel %d keeps the hat within eight source pixels of its standing height" % [clip, index])
	var muzzles: Dictionary = frames.get_meta(&"muzzles")
	var shot: PackedVector2Array = muzzles[&"attack"]
	var fire := int(frames.get_meta(&"attack_fire_frame", 3))
	var aim_count := frames.get_frame_count(&"aim")
	_expect(aim_count == fire and not frames.get_animation_loop(&"aim"), "aim ends on the last cel before discharge")
	for index in aim_count:
		_expect(frames.get_frame_texture(&"aim", index) == frames.get_frame_texture(&"attack", index),
			"the held draw and the full shot share cel %d and its sockets" % index)
	var last: Vector2 = muzzles[&"idle"][0]
	var largest_step := 0.0
	for tip in shot:
		largest_step = maxf(largest_step, last.distance_to(tip))
		last = tip
	_expect(largest_step <= 28, "the muzzle follows a continuous arc on draw and recovery (largest step %.1f px)" % largest_step)
	_expect(shot[fire].distance_to(shot[fire + 1]) < 16.0, "recoil stays within a short wrist movement")
	var muzzle := Vector2i(shot[fire].round())
	var gun := frames.get_frame_texture(&"attack", fire).get_image()
	var joint := gun.get_pixel(233, 164)
	_expect(joint.a > 0.95 and joint.r > 0.5 and joint.r < 0.68 and absf(joint.r - joint.b) < 0.13,
		"the grey elbow bearing is visible between the firing arm's ivory sleeves")
	# At extension each ivory lip covers part of the bearing. A full grey
	# disc drawn between the two tubes exposes grey at both of these points.
	for lip in [Vector2i(228, 164), Vector2i(241, 164)]:
		var shell := gun.get_pixelv(lip)
		_expect(shell.a > 0.95 and shell.r > 0.78 and shell.b > 0.67,
			"the firing sleeve cups the bearing at %s" % lip)
	_expect(gun.get_pixelv(muzzle).a < 0.2 and gun.get_pixelv(muzzle + Vector2i(0, -5)).a > 0.9
		and gun.get_pixelv(muzzle + Vector2i(0, 5)).a > 0.9, "the flash begins between the painted barrel prongs")


func _test_defend_keeps_the_hud_still(battle: Node, sprite: AnimatedSprite2D) -> void:
	var hud := battle.player.find_child("HpFrame", true, false) as Control
	var origin := hud.get_global_rect()
	var initial: int = battle.player.block
	var shield_count := 0
	var posed := false
	var hud_motion := 0.0
	var checked_field_extent := false
	for play in 2:
		var card = battle.hand_view.node_of(battle.combat.add_card_to_hand("base:defend"))
		battle.play_spell(card, null)
		var showed_light := false
		var timer := get_tree().create_timer(0.9)
		while timer.time_left > 0.0:
			await get_tree().process_frame
			posed = posed or sprite.animation != &"idle"
			var light := battle.player.get_node_or_null("BlockGain") as Sprite2D
			showed_light = showed_light or light != null
			if light and light.frame == 2 and not checked_field_extent:
				var rgba := light.texture.get_image()
				var cel_size := rgba.get_height()
				var peak := rgba.get_region(Rect2i(2 * cel_size, 0, cel_size, cel_size)).get_used_rect()
				var height := peak.size.y * light.global_scale.y
				_expect(height > 230 and height < 300, "the projected shield covers Bill from hat brim to boots")
				checked_field_extent = true
			hud_motion = maxf(hud_motion, origin.size.distance_to(hud.get_global_rect().size))
		if showed_light:
			shield_count += 1
	_expect(checked_field_extent, "Defend presents the full-body shield at its peak")
	_expect(battle.player.block == initial + 10 and shield_count == 2 and not posed and hud_motion < 0.5,
		"both Defends show a local shield and add Block while the player and health bar stay still")
	_expect(not battle.player.has_node("BlockGain"), "the shield light clears after the gain")


func _test_enemy_hit_reacts(battle: Node, enemy: Node, sprite: AnimatedSprite2D) -> void:
	battle.player.creature.set_block(0)
	var start_hp: int = battle.player.health
	var reacted := false
	var timer := get_tree().create_timer(1.5)
	ENEMY_TURN.execute_action(battle.combat, enemy.creature, enemy.creature.moves.action_pattern[1])
	while timer.time_left > 0.0:
		await get_tree().process_frame
		if sprite.animation == &"hit" and battle.player.health < start_hp:
			reacted = true
	_expect(reacted and sprite.animation == &"idle", "incoming HP damage plays a drawn flinch and settles")


func _load_frame(animation: String, frame: int) -> Image:
	var path := "%s%s/cowboy_bill_%s_%d.png" % [HERO_DIR, animation, animation, frame]
	return Image.load_from_file(ProjectSettings.globalize_path(path))


func _test_frames_are_high_res_and_not_matte_faded() -> void:
	for animation in ["idle", "attack"]:
		for frame in range(8):
			var image := _load_frame(animation, frame)
			var label := "%s frame %d" % [animation, frame]
			_expect(image != null and not image.is_empty(), label + " loads")
			if image == null or image.is_empty():
				continue
			_expect(image.get_size() == Vector2i(384, 384), label + " keeps the authored 384px canvas")
			var opaque := 0
			var semi := 0
			for y in range(image.get_height()):
				for x in range(image.get_width()):
					var alpha := image.get_pixel(x, y).a
					if alpha >= 0.90:
						opaque += 1
					elif alpha > 0.0:
						semi += 1
			_expect(opaque > 0, label + " contains visible art")
			_expect(semi * 8 <= opaque, label + " does not rely on a translucent matte")


func _test_runtime_uses_one_compact_scale_and_baseline() -> void:
	var saved_data: Dictionary = RunManager.current_hero_data.duplicate(true)
	RunManager.current_hero_data = {"sprite_id": "cowboy_bill", "animate_idle": true, "tint": "#ffffff80"}  # bare-ok: sprite id
	var player: Node2D = PLAYER_VIEW.new()
	player.use_frame_sequence = true
	add_child(player)
	var sprite: AnimatedSprite2D = player.get("_sprite")
	_expect(sprite != null, "animated hero sprite is built")
	if sprite == null:
		RunManager.current_hero_data = saved_data
		return
	_expect(sprite.scale.x < 0.9 and sprite.scale.y < 0.9, "hero is not enlarged from the 384px source")
	_expect(is_equal_approx(sprite.scale.x, sprite.scale.y), "hero keeps uniform display scale")
	_expect(sprite.modulate.a >= 0.99, "idle/attack runtime tint stays fully opaque")
	var bounds := _opaque_rect(_load_frame("idle", 0))
	var feet := sprite.position.y + (bounds.end.y - 192.0) * sprite.scale.y
	_expect(absf(feet + 20.0) <= 1.0, "idle feet stay on the planted baseline")
	var attack_bounds := _opaque_rect(_load_frame("attack", 0))
	var attack_feet := sprite.position.y + (attack_bounds.end.y - 192.0) * sprite.scale.y
	_expect(absf(attack_feet - feet) <= 1.0, "attack feet share the idle baseline")
	var hud: Control = player.get("_hud")
	_expect(hud != null and hud.position == Vector2(-hud.size.x / 2.0, 28), "health bar remains centered below the hero")
	player.queue_free()
	RunManager.current_hero_data = saved_data


func _test_runtime_keeps_combat_anchors_together() -> void:
	var player: Node2D = PLAYER_VIEW.new()
	add_child(player)
	var constants: Dictionary = (player.get_script() as Script).get_script_constant_map()
	var target_height := float(constants.get("TARGET_DISPLAY_HEIGHT", 0.0))
	# Owner, 2026-11-29: creatures show 1.3x the old compact 256 px (STS2 proportions).
	_expect(target_height >= 325.0 and target_height <= 340.0, "combat hero display height is 1.3x the old compact size")
	var hit: Vector2 = player.call("get_hit_global_position")
	_expect(hit.y < -140.0 and hit.y > -153.0, "hit feedback follows the torso")
	var sprites := player.find_children("*", "AnimatedSprite2D", true, false)
	_expect(not sprites.is_empty(), "Bill exposes his drawn battle sprite")
	if sprites.is_empty():
		player.free()
		return
	var sprite: AnimatedSprite2D = sprites.front()
	player.play_recoil()
	var local_muzzle: Vector2 = player.get_muzzle_global_position()
	var chest_at_discharge: Vector2 = player.get_hit_global_position()
	var tex := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	var chest_pixel := Vector2i(sprite.to_local(chest_at_discharge) + tex.get_size() * 0.5)
	_expect(tex.get_image().get_pixelv(chest_pixel).a > 0.95, "contact is inside Bill's painted chest on discharge")
	player.position = Vector2(380, 700)
	player.scale = Vector2(0.8, 0.8)
	var world_muzzle: Vector2 = player.get_muzzle_global_position()
	_expect(world_muzzle.is_equal_approx(player.to_global(local_muzzle)), "the gunshot follows the scaled fighter on a crowded field")
	_expect(player.get_hit_global_position().is_equal_approx(player.to_global(chest_at_discharge)),
		"the chest hit point stays attached to Bill under the same field transform as his gun")
	player.free()


func _opaque_rect(image: Image) -> Rect2i:
	var left := image.get_width()
	var top := image.get_height()
	var right := 0
	var bottom := 0
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			if image.get_pixel(x, y).a < 0.90:
				continue
			left = mini(left, x)
			top = mini(top, y)
			right = maxi(right, x + 1)
			bottom = maxi(bottom, y + 1)
	return Rect2i(left, top, right - left, bottom - top)

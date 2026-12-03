extends Node

const BATTLE = preload("uid://dnhj5pp3c1v2l")  # res://ui/battle/battle_screen.tscn
const MONSTERS = preload("uid://dvu3etytjqum8")  # res://core/combat/monsters.gd
const SOURCE = preload("uid://jgs131055xrk")  # res://core/combat/combat_source.gd
const ENEMY = preload("uid://qtp7jvjqfbou")  # res://ui/battle/enemy_view.gd
const MODEL_DB = preload("uid://8k42t37sefpw")  # res://core/content/model_db.gd
const GUNSHOT = preload("uid://dtbv0rkg6jr40")  # res://ui/battle/gunshot_fx.gd
const SAVE_ROOT = preload("uid://c5pfll7nw68un")  # res://tests/support/test_save_root.gd

var failures: PackedStringArray = []


func _ready() -> void:
	SAVE_ROOT.use("combat_contact_regression")
	call_deferred("_run")


func _exit_tree() -> void:
	SAVE_ROOT.release()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		print("[FAIL] ", message)


func _run() -> void:
	RunManager.is_run_active = false
	RunManager.current_hero_id = "base:cowboy_bill"
	var battle = BATTLE.instantiate()
	add_child(battle)
	await get_tree().create_timer(0.6).timeout
	await _test_reinforcements(battle)
	await _test_crowded_recoil(battle)
	await _test_thorns_during_lunge(battle)
	_test_roster_contacts()
	await _test_surface_spark(battle)
	await _test_shot_resolution(battle)
	await _test_status_shots(battle)
	await _test_moving_projectile_target(battle)
	await _test_reduced_flash(battle)
	battle.queue_free()
	await get_tree().process_frame
	if failures.is_empty():
		print("[OK] combat contact regressions")
	get_tree().quit(0 if failures.is_empty() else 1)


func _test_reinforcements(battle) -> void:
	var enemy = battle.enemy_container.get_child(0).creature
	var shot = SOURCE.make("card", "player", battle.combat.player, battle.combat.make_card("base:strike"))
	Settings.screen_shake = 1.0
	await battle.combat_commands.damage(shot, [enemy], 3, 0)
	var previous: Vector2 = battle.player.position
	# Joining during an active punch must not let its tail rewrite the new formation.
	for i in 3:
		battle.combat.add_enemy(MONSTERS.create("base:scrap_shard"))
	var hero_home: Vector2 = battle.player.position
	var enemies_home: Vector2 = battle.enemy_container.position
	_expect(previous.distance_to(hero_home) > 30.0, "reinforcements visibly reflow the battlefield")
	await get_tree().create_timer(0.38).timeout
	await battle.combat_commands.damage(shot, [enemy], 3, 0)
	await get_tree().create_timer(0.38).timeout
	_expect(battle.player.position.is_equal_approx(hero_home) and battle.enemy_container.position.is_equal_approx(enemies_home), "two punches across a reinforcement keep the new hero and enemy homes")


func _test_crowded_recoil(battle) -> void:
	Settings.screen_shake = 0.0
	var enemy = battle.enemy_container.get_child(0)
	var before: Vector2 = enemy.get_hit_global_position()
	_expect(before.x > battle.player.position.x and before.x < get_viewport().get_visible_rect().size.x * 0.5, "the nearest foe stands between Bill and the centre")
	var shot = SOURCE.make("card", "player", battle.combat.player, battle.combat.make_card("base:strike"))
	battle.combat_commands.damage(shot, [enemy.creature], 3, 0)
	var peak_right := 0.0
	var peak_left := 0.0
	var timer := get_tree().create_timer(0.2)
	while timer.time_left > 0.0:
		var offset: float = enemy.get_hit_global_position().x - before.x
		peak_right = maxf(peak_right, offset)
		peak_left = maxf(peak_left, -offset)
		await get_tree().process_frame
	_expect(peak_right > 1.0 and peak_right > peak_left, "the nearest foe recoils right away from Bill, even on the left half of the screen")


func _test_thorns_during_lunge(battle) -> void:
	var foe = battle.enemy_container.get_child(1)
	var rest_x: float = foe.get_hit_global_position().x
	battle.combat.player.add_status("thorns", 2)
	var attack = SOURCE.make("enemy", "enemy", foe.creature)
	await battle.presenter.enemy_attack(foe.creature)
	await battle.combat_commands.damage(attack, [battle.combat.player], 3, 1)
	await get_tree().create_timer(0.55).timeout
	var shot = SOURCE.make("card", "player", battle.combat.player, battle.combat.make_card("base:strike"))
	await battle.combat_commands.damage(shot, [foe.creature], 1, 0)
	await get_tree().create_timer(0.3).timeout
	_expect(battle.combat.player.get_status_stacks("thorns") == 1, "the enemy's lunge actually triggered thorns")
	_expect(absf(foe.get_hit_global_position().x - rest_x) < 1.0, "a first hit from thorns during a lunge never changes the foe's resting position")


func _test_roster_contacts() -> void:
	var ids := MODEL_DB.ids("monster")
	_expect(ids.size() >= 20, "the original twenty enemies are represented")
	for id in ids:
		var enemy = ENEMY.create(id)
		add_child(enemy)
		var sprite: AnimatedSprite2D = enemy._sprite
		var poses := sprite.sprite_frames.get_frame_count("attack") if sprite.visible else 1
		for pose in poses:
			sprite.set_frame_and_progress(pose, 0.0)
			var texture := sprite.sprite_frames.get_frame_texture("attack", pose)
			var image := texture.get_image()
			var point := Vector2i(sprite.to_local(enemy.get_hit_global_position()) + texture.get_size() * 0.5 - sprite.offset)
			var body := image.get_used_rect()
			var on_body := body.has_point(point) and image.get_pixelv(point).a >= 0.80
			_expect(on_body and point.y < body.position.y + body.size.y * 0.72, "%s pose %d contact lands on visible upper-body paint" % [id, pose])
		enemy.free()


func _test_surface_spark(battle) -> void:
	var foe = battle.enemy_container.get_child(0)
	var shot = SOURCE.make("card", "player", battle.combat.player, battle.combat.make_card("base:strike"))
	for shake in [1.0, 0.0]:
		Settings.screen_shake = shake
		Settings.reduce_flash = is_zero_approx(shake)
		foe.creature.health = foe.creature.max_health
		battle.combat_commands.damage(shot, [foe.creature], 6, 0)
		var spark := battle.get_node_or_null("CombatHitSpark_laser_contact/LaserSpark") as Sprite2D
		_expect(spark != null, "a laser contact keeps its approved spark")
		if spark == null:
			return
		var widest := 0.0
		var samples := 0
		while is_instance_valid(spark) and not spark.is_queued_for_deletion():
			widest = maxf(widest, spark.global_position.distance_to(foe.get_hit_global_position()))
			samples += 1
			await get_tree().process_frame
		_expect(samples >= 1 and widest < 1.5, "the visible spark stays on its moving target with shake %.0f (drift %.1f px)" % [shake, widest])
		await get_tree().create_timer(0.35).timeout
	Settings.reduce_flash = false


func _test_shot_resolution(battle) -> void:
	var foe = battle.enemy_container.get_child(0).creature
	foe.max_health = 120
	for speed in [1.0, 2.0]:
		Settings.set_game_speed(speed)
		for id in ["base:strike", "base:charged_shot", "base:rebar_wave"]:
			foe.health = 120
			battle.combat.player.block = 0
			var events := {"bullets": 0, "spark": 0, "arrived": -90, "hp": -80, "gained": -70}
			var born := func(node):
				if node is Sprite2D and node.texture == GUNSHOT.BULLET_TEX:
					events.bullets += 1
					node.tree_exited.connect(func(): events.arrived = Engine.get_process_frames())
				if String(node.name).begins_with("CombatHitSpark_"):
					events.spark += 1
			var hp := func(_value): events.hp = Engine.get_process_frames()
			var shield := func(_value): events.gained = Engine.get_process_frames()
			battle.child_entered_tree.connect(born)
			foe.health_changed.connect(hp)
			battle.combat.player.block_changed.connect(shield)
			await battle.combat.resolve_card_effect(battle.combat.make_card(id), foe)
			await get_tree().process_frame
			battle.child_entered_tree.disconnect(born)
			foe.health_changed.disconnect(hp)
			battle.combat.player.block_changed.disconnect(shield)
			_expect(events.bullets == 1 and events.spark == 1 and absi(events.hp - events.arrived) <= 1,
				"%s at %.0fx: one bullet arrives on the HP/impact beat (HP frame %d, arrival %d)" % [id, speed, events.hp, events.arrived])
			if id == "base:rebar_wave":
				_expect(events.gained >= 0 and events.gained < events.hp, "Kinetic Rebound gains Block before its damage")
			await get_tree().create_timer(0.28).timeout
	Settings.set_game_speed(1.0)


func _test_status_shots(battle) -> void:
	var foe = battle.enemy_container.get_child(0).creature
	for id in ["base:bone_breaker", "base:recoil_shot"]:
		foe.health = foe.max_health
		foe.status_system.set_stacks("short_circuit", 0, foe)
		var events := {"sparks": [], "numbers": 0, "arrival": -90, "status": -80, "glint": -70}
		var born := func(node):
			if node is Sprite2D and node.texture == GUNSHOT.BULLET_TEX:
				node.tree_exited.connect(func(): events.arrival = Engine.get_process_frames())
			if String(node.name).begins_with("CombatHitSpark_"):
				events.sparks.append(String(node.name))
				events.glint = Engine.get_process_frames()
			if String(node.name).begins_with("CombatDamageNumber"):
				events.numbers += 1
		var updated := func(): events.status = Engine.get_process_frames()
		battle.child_entered_tree.connect(born)
		foe.status_changed.connect(updated)
		await battle.combat.resolve_card_effect(battle.combat.make_card(id), foe)
		await get_tree().process_frame
		battle.child_entered_tree.disconnect(born)
		foe.status_changed.disconnect(updated)
		_expect(foe.get_status_stacks("short_circuit") > 0, "%s applies its Short Circuit" % id)
		if id == "base:bone_breaker":
			_expect(events.sparks == ["CombatHitSpark_shock"] and absi(events.glint - events.status) <= 1 and absi(events.glint - events.arrival) <= 1, "a status-only laser catches the target when its stacks increase")
			_expect(foe.health == foe.max_health and events.numbers == 0, "a status-only contact shows no HP damage")
		else:
			_expect(events.sparks == ["CombatHitSpark_laser_contact"] and events.numbers == 1, "damage plus Short Circuit produces one contact for one shot")
		await get_tree().create_timer(0.35).timeout


func _test_moving_projectile_target(battle) -> void:
	var victim = battle.enemy_container.get_child(0)
	var add = battle.enemy_container.get_child(-1)
	await battle.combat_commands.raw_hit(SOURCE.make("debug", "player"), add.creature, 999, {"source": "debug"})
	await get_tree().create_timer(0.4).timeout
	var state := {"bullet": null, "launch": Vector2.ZERO, "travel": 0.0, "miss": INF}
	var launched := func(node):
		if node is Sprite2D and node.texture == GUNSHOT.BULLET_TEX:
			state.bullet = node
			state.launch = victim.get_hit_global_position()
			get_tree().create_timer(0.04).timeout.connect(func():
				battle.combat.summon_adds(victim.creature, {"enemy_ids": ["base:scrap_shard"], "count": 1})
			)
	var hit := func(_hp):
		var bullet: Sprite2D = state.bullet
		if is_instance_valid(bullet):
			var paint := bullet.texture.get_image().get_used_rect()
			var tip := Vector2(paint.end.x - 0.5, paint.get_center().y)
			var drawn_tip := bullet.to_global(tip - bullet.texture.get_size() * 0.5 + bullet.offset)
			state.travel = state.launch.distance_to(victim.get_hit_global_position())
			state.miss = drawn_tip.distance_to(victim.get_hit_global_position())
	battle.child_entered_tree.connect(launched)
	victim.creature.health_changed.connect(hit)
	await battle.combat.resolve_card_effect(battle.combat.make_card("base:strike"), victim.creature)
	battle.child_entered_tree.disconnect(launched)
	victim.creature.health_changed.disconnect(hit)
	_expect(state.travel > 20.0 and state.miss < 2.0, "the drawn bullet tip meets a target that reflowed during flight (moved %.1f, missed %.1f px)" % [state.travel, state.miss])


func _test_reduced_flash(battle) -> void:
	var samples := []
	for reduced in [false, true]:
		Settings.reduce_flash = reduced
		var nodes := {}
		var born := func(node):
			if String(node.name).begins_with("CombatHitSpark_blunt"):
				nodes.spark = node
			if String(node.name).begins_with("EnemyDeathVfx"):
				nodes.death = node
		battle.child_entered_tree.connect(born)
		var foe = battle.enemy_container.get_child(-1).creature
		await battle.combat_commands.raw_hit(SOURCE.make("debug", "player"), foe, 999, {"source": "debug", "vfx": "blunt"})
		battle.child_entered_tree.disconnect(born)
		_expect(nodes.has("spark") and nodes.has("death"), "a lethal hit shows a contact and a body dissolve")
		if nodes.has("spark") and nodes.has("death"):
			samples.append([nodes.spark.get_node("Star").modulate.a, nodes.death.get_node("Body").modulate.r])
		await get_tree().create_timer(0.4).timeout
	Settings.reduce_flash = false
	if samples.size() == 2:
		_expect(samples[1][0] > 0.0 and samples[1][0] <= samples[0][0] * 0.65, "Reduce Flashing subdues the visible non-laser impact")
		_expect(samples[1][1] <= 1.05 and samples[0][1] > 1.2, "Reduce Flashing removes the bright whole-body death flash")

extends Node

const COMBAT_SOURCE = preload("uid://jgs131055xrk")  # res://core/combat/combat_source.gd
const BATTLE_SCENE = preload("uid://dnhj5pp3c1v2l")  # res://ui/battle/battle_screen.tscn
const FEEDBACK_CONTROLLER = preload("uid://po237gnjpbo0")  # res://ui/battle/combat_feedback_controller.gd
const MONSTERS = preload("uid://dvu3etytjqum8")  # res://core/combat/monsters.gd

static var DEBUG_SOURCE = COMBAT_SOURCE.make("debug", "player", null)

var _failures: PackedStringArray = []
var _profiles: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	_failures.append(message)
	print("[FAIL] ", message)


func _run() -> void:
	# This test instantiates the battle scene directly instead of entering through
	# RunManager.start_new_run(). Seed the active profession so visual captures use
	# Cowboy Bill's production card skin rather than the legacy compatibility face.
	RunManager.is_run_active = false
	RunManager.current_hero_id = "base:cowboy_bill"
	RunManager.current_hero_data = {"card_ui_skin": "cowboy_bill"}  # bare-ok: skin asset key

	var battle := BATTLE_SCENE.instantiate()
	add_child(battle)
	for _frame in range(14):
		await get_tree().process_frame

	_expect(battle.player != null, "battle exposes a live player")
	_expect(battle.enemy_container.get_child_count() > 0, "battle spawns an enemy")
	if battle.player == null or battle.enemy_container.get_child_count() == 0:
		_finish()
		return

	var enemy = battle.enemy_container.get_child(0)
	# hit_spark_by_source: an enemy's blow, an area blast and a player's shot.
	var spark_enemy = battle.view_of(battle.combat.add_enemy(MONSTERS.create("base:scrap_rat")))
	spark_enemy.health = 40
	battle.player.health = 50
	await _real_seconds(0.6)  # earlier sparks burn out first
	await battle.combat.combat_commands.damage(
		COMBAT_SOURCE.make("enemy", "enemy", spark_enemy.creature), [battle.player.creature], 3, 0
	)
	_expect(_has_spark(battle, "blunt"), "an enemy hit throws a blunt spark")
	await battle.combat.execute_effect(
		{"type": "deal_damage_all", "amount": 2, "no_str": true},
		null,
		COMBAT_SOURCE.make("card", "player", battle.player.creature)
	)
	_expect(_has_spark(battle, "blast"), "area damage throws a blast")
	await _real_seconds(0.6)
	await battle.combat.execute_effect(
		{"type": "deal_damage", "amount": 2, "no_str": true},
		spark_enemy.creature,
		COMBAT_SOURCE.make("card", "player", battle.player.creature)
	)
	_expect(_has_spark(battle, "shot"), "a card shot throws a shot spark")
	await _test_laser_contact(battle, spark_enemy)
	battle.combat.combat_commands.raw_hit(DEBUG_SOURCE, spark_enemy.creature, 999, {"source": "test"})
	await _real_seconds(0.3)

	await _test_shield_contacts(battle, enemy, "attack_hit")
	await _test_shield_contacts(battle, battle.player, "player_hurt")
	var controller: Node = FEEDBACK_CONTROLLER.ensure(battle)
	controller.feedback_started.connect(
		func(profile: String) -> void: _profiles.append(profile)
	)

	# No-await calls are intentional here. Damage owners promise that logical HP
	# and Block mutate before their first presentation await.
	enemy.health = 30
	enemy.block = 0
	battle.combat.combat_commands.raw_hit(DEBUG_SOURCE, enemy.creature, 5, {"source": "test"})
	_expect(enemy.health == 25, "normal hit mutates HP synchronously")
	await _real_seconds(0.08)
	await _capture_if_rendered(
		"res://tmp/combat-feedback-normal-runtime.png", "normal feedback"
	)

	enemy.block = 5
	var hp_before_block: int = enemy.health
	battle.combat.combat_commands.raw_hit(DEBUG_SOURCE, enemy.creature, 5, {"source": "test"})
	_expect(enemy.health == hp_before_block, "fully blocked hit preserves HP")
	_expect(enemy.block == 0, "fully blocked hit consumes Block synchronously")
	await _real_seconds(0.08)
	await _capture_if_rendered(
		"res://tmp/combat-feedback-blocked-runtime.png", "blocked feedback"
	)

	enemy.health = 30
	battle.combat.combat_commands.raw_hit(DEBUG_SOURCE, enemy.creature, 
		12,
		{"source": "test", "heavy": false, "critical": true}
	)
	_expect(enemy.health == 18, "heavy/critical hit mutates HP synchronously")
	await _real_seconds(0.11)
	for _frame in range(2):
		await get_tree().process_frame
	await _capture_if_rendered(
		"res://tmp/combat-feedback-heavy-runtime.png", "heavy feedback"
	)
	await _real_seconds(0.12)

	battle.player.health = 50
	battle.player.block = 0
	battle.combat.combat_commands.raw_hit(DEBUG_SOURCE, battle.player.creature, 
		12,
		{"source": "enemy", "heavy": true, "critical": false}
	)
	_expect(battle.player.health == 38, "enemy heavy hit mutates player HP synchronously")
	await _real_seconds(0.11)

	# Let prior floating numbers clear so the kill capture judges the kill tier by
	# itself rather than a stack of earlier test readouts.
	await _real_seconds(0.70)
	var clean_death_count := [0]
	enemy.creature.died.connect(func() -> void: clean_death_count[0] += 1)
	enemy.health = 5
	enemy.block = 0
	battle.combat.combat_commands.raw_hit(DEBUG_SOURCE, enemy.creature, 20, {"source": "test", "heavy": true})
	_expect(enemy.health == 0, "lethal hit mutates HP synchronously")
	await _real_seconds(0.14)
	# In headless mode `_capture_if_rendered()` returns without yielding. Give
	# queue_free() its frame boundary before asserting physical deletion; rendered
	# runs already get this boundary from `frame_post_draw` inside the capture.
	if DisplayServer.get_name() == "headless":
		await get_tree().process_frame
	await _capture_if_rendered("res://tmp/combat-feedback-kill-runtime.png", "kill feedback")
	_expect(not is_instance_valid(enemy), "kill feedback completes before enemy frees")
	_expect(clean_death_count[0] == 1, "lethal hit settles death once")

	var parallel_enemy = battle.view_of(battle.combat.add_enemy(MONSTERS.create("base:trash_robot")))
	var parallel_death_count := [0]
	parallel_enemy.creature.died.connect(func() -> void: parallel_death_count[0] += 1)
	parallel_enemy.health = 20
	parallel_enemy.block = 0
	# Deliberately overlap a non-lethal coroutine with the lethal one. Only the
	# call that captured will_kill may settle rewards/signals/deletion.
	battle.combat.combat_commands.raw_hit(DEBUG_SOURCE, parallel_enemy.creature, 5, {"source": "test"})
	battle.combat.combat_commands.raw_hit(DEBUG_SOURCE, parallel_enemy.creature, 20, {"source": "test", "heavy": true})
	_expect(parallel_enemy.health == 0, "overlapping lethal hit mutates HP synchronously")
	await _real_seconds(0.18)
	var parallel_kill_complete: bool = (
		not is_instance_valid(parallel_enemy) or parallel_enemy.is_queued_for_deletion()
	)
	_expect(parallel_kill_complete, "overlapping kill feedback completes")
	_expect(
		parallel_death_count[0] == 1,
		"overlapping hit coroutines settle death exactly once"
	)
	_expect(
		_profiles == ["normal", "blocked", "heavy", "heavy", "kill", "normal", "kill"],
		"runtime emits four tiers and reuses heavy for enemy hits; got %s" % [_profiles]
	)

	# A boss death ends the encounter and may free its summons on the next frame.
	# AoE must stop at the boss instead of awaiting a soon-to-be-freed add.
	var boss = battle.view_of(battle.combat.add_enemy(MONSTERS.create("base:junkyard_tyrant")))
	var add = battle.view_of(battle.combat.add_enemy(MONSTERS.create("base:scrap_rat")))
	var add_hp_before: int = add.health
	await battle.combat.execute_effect(
		{"type": "deal_damage_all", "amount": 999, "no_str": true},
		null,
		COMBAT_SOURCE.make("card", "player", battle.player.creature)
	)
	_expect(add.health == add_hp_before, "AoE stops after a lethal boss hit")
	if is_instance_valid(add):
		add.queue_free()

	var status_enemy = battle.view_of(battle.combat.add_enemy(MONSTERS.create("base:scrap_rat")))
	status_enemy.health = 3
	var status_death_count := [0]
	status_enemy.creature.died.connect(func() -> void: status_death_count[0] += 1)
	battle.combat.combat_commands.raw_hit(DEBUG_SOURCE, status_enemy.creature, 3, {"source": "status", "status": "burn"})
	_expect(status_enemy.health == 0, "detached status feedback applies HP synchronously")
	_expect(status_enemy.is_queued_for_deletion(), "lethal status damage settles immediately")
	_expect(status_death_count[0] == 1, "lethal status damage emits death immediately")
	await _real_seconds(0.10)

	# heal_number: a heal that restores HP shows a green number; a full heal does not.
	battle.player.health = battle.player.max_health - 4
	var before_heal := _count_numbers(battle)
	battle.player.creature.heal(10)
	_expect(_count_numbers(battle) == before_heal + 1, "a heal shows its number")
	battle.player.creature.heal(10)
	_expect(_count_numbers(battle) == before_heal + 1, "healing at full HP shows nothing")

	var self_cost_death_count := [0]
	battle.player.creature.died.connect(func() -> void: self_cost_death_count[0] += 1)
	battle.player.health = 3
	battle.combat.combat_commands.lose_hp(DEBUG_SOURCE, battle.player.creature, 3)
	battle.combat.combat_commands.lose_hp(DEBUG_SOURCE, battle.player.creature, 3)
	_expect(self_cost_death_count[0] == 1, "parallel self-cost death emits exactly once")
	battle.queue_free()
	for _frame in range(3):
		await get_tree().process_frame
	_expect(is_equal_approx(Engine.time_scale, 1.0), "leaving battle restores normal time scale")

	_finish()


func _test_laser_contact(battle: Node, target: Node) -> void:
	var card = battle.combat.make_card("base:strike")
	var source = COMBAT_SOURCE.make("card", "player", battle.player.creature, card)
	var commands = battle.combat.combat_commands
	var targets := [target.creature]
	var material: ShaderMaterial = target._sprite.material
	var at_rest: Variant = material.get_shader_parameter("phase")
	var reduced := Settings.reduce_flash
	Settings.reduce_flash = false
	target.block = 4
	await commands.damage(source, targets, 3, 0)
	_expect(material.get_shader_parameter("phase") == at_rest, "a fully blocked shot only lights the shield")
	var shield_layer := battle.get_node_or_null("CombatHitSpark_laser_deflection")
	var deflection := shield_layer.find_child("LaserSpark", true, false) as Sprite2D if shield_layer else null
	_expect(deflection != null and deflection.frame >= deflection.hframes
		and not _has_spark(battle, "laser_contact"), "a fully blocked laser keeps its reflected cels")
	_expect(shield_layer != null and shield_layer.find_children("*", "GPUParticles2D", true, false).size() == 4,
		"the reflected laser and the shared shield burst start at one contact")
	Settings.reduce_flash = true
	await commands.damage(source, targets, 3, 0)
	_expect(material.get_shader_parameter("phase") == at_rest, "reduced flashing skips the contact light on HP loss")
	var spark := battle.get_node_or_null("CombatHitSpark_laser_contact/LaserSpark") as Sprite2D
	_expect(spark != null and spark.frame < spark.hframes and spark.modulate.a < 0.65,
		"damage through block uses the subdued warm cels when flashing is reduced")
	Settings.reduce_flash = false
	target.block = 1
	await commands.damage(source, targets, 3, 0)
	_expect(material.get_shader_parameter("phase") == 0.0, "a shot that gets through lights the contact point immediately")
	await get_tree().create_timer(target.LASER_CONTACT_SECONDS * 0.5).timeout
	await commands.damage(source, targets, 3, 0)
	_expect(material.get_shader_parameter("phase") == 0.0, "a second shot restarts the light")
	await get_tree().create_timer(target.LASER_CONTACT_SECONDS + 0.05).timeout
	_expect(material.get_shader_parameter("phase") == 1.0, "the last contact light clears")
	_expect(not is_instance_valid(deflection) and not is_instance_valid(spark),
		"each laser sprite retires after its own last cel")
	await get_tree().create_timer(1.1).timeout
	_expect(not is_instance_valid(shield_layer), "the shield burst retires after its particle tail")
	Settings.reduce_flash = reduced


func _test_shield_contacts(battle: Node, target: Node, hurt_sound: String) -> void:
	var previous_reduce_flash := Settings.reduce_flash
	for block in [5, 3, 2]:
		Settings.reduce_flash = block == 3
		target.block = block
		var previous_effects := battle.get_children()
		var before := AudioManager._sfx_idx
		var hp: int = target.health
		await battle.combat.combat_commands.raw_hit(DEBUG_SOURCE, target.creature, 3, {"source": "test"})
		var hp_lost := maxi(0, 3 - block)
		var particles: Array[Node] = []
		var labels: Array[String] = []
		var damage_stars := 0
		for effect in battle.get_children():
			if previous_effects.has(effect):
				continue
			particles.append_array(effect.find_children("*", "GPUParticles2D", true, false))
			damage_stars += effect.find_children("Star", "Node2D", true, false).size()
			if String(effect.name).begins_with("CombatDamageNumber"):
				labels.append((effect.find_child("Label", true, false) as Label).text)
		var expected_particles := 4 if hp_lost == 0 else 0
		_expect(particles.size() == expected_particles and particles.all(func(p): return p.one_shot),
			"%d Block against 3 damage emits %d shield particle layers, got %d" % [block, expected_particles, particles.size()])
		_expect(damage_stars == (1 if hp_lost > 0 else 0), "only damage through Block shows the ordinary impact star")
		if not particles.is_empty():
			var burst := particles[0].get_parent() as Node2D
			_expect(burst.global_position.distance_to(target.get_hit_global_position()) < 1.5,
				"the shield wave starts on the defending character's contact point")
			if Settings.reduce_flash:
				_expect(not burst.get_node("Flash").visible and burst.modulate.a <= 0.65,
					"Reduce Flashing omits the central flash and dims the remaining shield particles")
		_expect(labels == [tr("UI_COMBAT_BLOCKED") if hp_lost == 0 else str(hp_lost)],
			"one result label reports only the outcome of this hit, got %s" % [labels])
		_expect(target._hud.has_node("BlockBreak") == (block <= 3) and target.block == maxi(0, block - 3),
			"the HUD breaks only when this hit consumes the last Block")
		var played: Array[String] = []
		var index := before
		while index != AudioManager._sfx_idx:
			var stream: AudioStream = AudioManager._sfx_players[index].stream
			played.append(stream.resource_path.get_file().get_basename())
			index = (index + 1) % AudioManager.SFX_POOL
		var expected := ["block_hit"] if hp_lost == 0 else ["block_break"]
		if block < 3:
			expected.append(hurt_sound)
		_expect(played == expected and target.health == hp - hp_lost,
			"%d Block against 3 damage plays %s, got %s" % [block, expected, played])
	Settings.reduce_flash = previous_reduce_flash


func _count_numbers(battle: Node) -> int:
	return battle.get_children().filter(func(c): return String(c.name).begins_with("CombatDamageNumber")).size()


func _has_spark(battle: Node, kind: String) -> bool:
	for child in battle.get_children():
		if String(child.name).begins_with("CombatHitSpark_" + kind):
			return true
	return false


func _real_seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _capture_if_rendered(path: String, label: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var viewport_texture := get_viewport().get_texture()
	var capture_image := viewport_texture.get_image() if viewport_texture else null
	if capture_image:
		var capture_error := capture_image.save_png(ProjectSettings.globalize_path(path))
		_expect(capture_error == OK, "%s runtime capture saves" % label)


func _finish() -> void:
	if _failures.is_empty():
		print("[OK] Combat feedback runtime passed")
		get_tree().quit(0)
		return
	push_error("Combat feedback runtime failed: %s" % "; ".join(_failures))
	get_tree().quit(1)

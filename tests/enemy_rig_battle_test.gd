extends Node

const BATTLE_SCENE = preload("uid://dnhj5pp3c1v2l")  # res://ui/battle/battle_screen.tscn
const TEST_SAVE_ROOT = preload("uid://c5pfll7nw68un")  # res://tests/support/test_save_root.gd
const ENEMY = preload("uid://qtp7jvjqfbou")  # res://ui/battle/enemy_view.gd
const COMBAT_SOURCE = preload("uid://jgs131055xrk")  # res://core/combat/combat_source.gd

var failures: PackedStringArray = []


func _test_rig_contact_clock() -> void:
	var titan := ENEMY.create("base:rust_titan")
	add_child(titan)
	var rig := titan._rig
	var contacts: Array[int] = []
	rig.attack_contact.connect(func(): contacts.append(1))
	rig.play("attack")
	rig._process(0.199)
	_expect(contacts.is_empty(), "the skeleton is still winding up before 200 ms")
	rig._process(0.002)
	_expect(contacts.size() == 1, "the skeleton strikes once at 200 ms")
	rig._process(0.162)
	_expect(rig.action == "attack", "the skeleton still has its final recovery pose")
	rig._process(0.002)
	_expect(rig.action == "idle" and contacts.size() == 1, "the skeleton finishes recovery in 364 ms")
	rig._process(0.10)
	_expect(is_equal_approx(rig._elapsed, 0.10), "idle uses normal battle time after the attack")
	titan.free()


func _ready() -> void:
	TEST_SAVE_ROOT.use("enemy_rig_battle")
	call_deferred("_run")


func _exit_tree() -> void:
	TEST_SAVE_ROOT.release()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		print("[FAIL] ", message)


func _run() -> void:
	_test_rig_contact_clock()
	RunManager.start_new_run("base:cowboy_bill", [], 0, "RIG00001")
	MetaProgress.tutorial_seen = true
	var battle = await _battle(RunManager.select_encounter("boss", RunManager.floors_per_act() - 1), "boss")
	await _titan_telegraphs_across_the_player_turn(battle)
	await _titan_enters_its_thorn_phase(battle)
	await _close(battle)
	await _four_attacks_use_their_own_limbs()
	await _lobber_holds_its_fuse_warning()
	if failures.is_empty():
		print("[OK] enemy skeletons in battle")
	get_tree().quit(0 if failures.is_empty() else 1)


func _battle(encounter: Array[String], room: String) -> Node:
	RunManager.current_encounter = encounter
	RunManager.last_battle_node_type = room
	RunManager.max_health = 500
	RunManager.current_health = 500
	var battle = BATTLE_SCENE.instantiate()
	get_tree().root.add_child(battle)
	get_tree().current_scene = battle
	await get_tree().process_frame
	return battle


func _close(battle: Node) -> void:
	get_tree().current_scene = self
	battle.queue_free()
	await get_tree().process_frame


func _end_round(battle: Node) -> void:
	var round_before: int = battle.combat.state.current_round
	battle._on_end_round_button_pressed()
	var deadline := Time.get_ticks_msec() + 20000
	while battle.combat.state.current_round == round_before and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	_expect(battle.combat.state.current_round == round_before + 1, "the next player turn opens")


func _titan_telegraphs_across_the_player_turn(battle: Node) -> void:
	var actor = battle.combat.state.living_enemies()[0]
	var view = battle.view_of(actor)
	_expect(actor.enemy_id == "base:rust_titan", "the demo boss is Rust Titan")
	for _i in 4:
		await _end_round(battle)
	_expect(actor.moves.peek().type == "telegraph", "turn five is the advertised wind-up")
	var rest: Vector2 = view.to_local(view.get_hit_global_position())
	var hp_before: int = battle.player.health
	await _end_round(battle)
	var charging: Vector2 = view.to_local(view.get_hit_global_position())
	_expect(rest.distance_to(charging) >= 7.0, "the Titan holds a visibly different upper-body pose while the player can interrupt")
	_expect(battle.player.health == hp_before, "winding up deals no damage")
	_expect(actor.moves.peek().get("interruptible", false), "the charged strike remains interruptible")
	actor.add_status("stun", 1)
	await _end_round(battle)
	_expect(battle.player.health == hp_before, "interrupting the charged strike makes no contact")
	_expect(view.to_local(view.get_hit_global_position()).distance_to(rest) < 5.0, "an interrupted Titan releases its charge and regains its stance")


func _lobber_holds_its_fuse_warning() -> void:
	var battle := await _battle(["base:mortar_cart"], "monster")
	var actor = battle.combat.state.living_enemies()[0]
	var view = battle.view_of(actor)
	var sprite: AnimatedSprite2D = view._sprite
	var frames := sprite.sprite_frames
	_expect(frames.has_animation(&"charge") and frames.get_frame_count(&"charge") == 2,
		"the active lobber loads both fuse-warning cels")
	await _end_round(battle)  # block
	var holds: Array[int] = []
	var sample := func():
		if sprite.animation == &"charge":
			if not holds.has(sprite.frame):
				holds.append(sprite.frame)
	get_tree().process_frame.connect(sample)
	var hp_before: int = battle.player.health
	await _end_round(battle)  # telegraph
	get_tree().process_frame.disconnect(sample)
	_expect(battle.player.health == hp_before and actor.moves.peek().get("interruptible", false),
		"the tell advertises the real interruptible throw without dealing damage")
	_expect(holds.has(0) and holds.has(1) and sprite.animation == &"charge" and sprite.frame == 1,
		"the lobber raises and holds the short-fuse expression (cels %s, held %s/%d)" % [
			holds, sprite.animation, sprite.frame])
	var restored = view.get_script().for_creature(actor)
	add_child(restored)
	_expect(restored._sprite.animation == &"charge" and restored._sprite.frame == 1,
		"rebuilding a view for an armed lobber restores its held cel")
	restored.free()
	actor.add_status("stun", 1)
	await _end_round(battle)
	_expect(sprite.animation == &"attack" and sprite.frame == 0 and battle.player.health == hp_before,
		"interrupting the lobber lowers the bomb without landing its hit")
	await _end_round(battle)  # Last block of the interrupted cycle.
	await _end_round(battle)  # First block of the next cycle.
	await _end_round(battle)  # Repeat the wind-up and let this throw land.
	var contacts: Array[Texture2D] = []
	view.attack_contact.connect(func():
		contacts.append(frames.get_frame_texture(sprite.animation, 0)))
	var damage: int = view.intent_attack_damage(actor.moves.peek())
	await _end_round(battle)
	_expect(contacts == [frames.get_frame_texture(&"charge", 1)]
			and battle.player.health == hp_before - damage,
		"the throw releases from the raised cel and deals the advertised damage once")
	_expect(sprite.animation == &"attack" and sprite.frame == 0,
		"the charged throw returns to the regular rest pose")
	await _close(battle)


## Measure the knuckles, hammer head, baton tip and muzzle on the actual
## painted characters. The root/boot line must not supply the weapon motion.
func _four_attacks_use_their_own_limbs() -> void:
	var sockets := {
		"base:rust_titan": ["Gauntlet", Vector2(-29, 74)],
		"base:armored_patrol": ["Hammer", Vector2(-19, -49)],
		"base:chrome_warden": ["Baton", Vector2(-40, 0)],
		"base:siege_breaker": ["Barrel", Vector2(-149, -18)],
	}
	var rooms := {"base:rust_titan": RunManager.select_encounter("boss", RunManager.floors_per_act() - 1)}
	for i in 60:
		if rooms.size() == sockets.size():
			break
		var encounter: Array[String] = RunManager.select_encounter("elite", 6)
		rooms[encounter[0]] = encounter
	_expect(rooms.size() == sockets.size(), "the three elites and boss come from the active map")
	for id in sockets:
		if not rooms.has(id):
			continue
		var battle = await _battle(rooms[id], "boss" if id == "base:rust_titan" else "elite")
		var actor = battle.combat.state.living_enemies()[0]
		var view = battle.view_of(actor)
		var painting := view.find_child("Painting", true, false) as Polygon2D
		if painting:
			_expect(_keyed_edge_pixels(painting.texture.get_image()) == 0, "%s has no magenta backing along its painted silhouette" % id)
		var limbs := view.find_children(str(sockets[id][0]), "Bone2D", true, false) as Array
		_expect(limbs.size() == 1, "%s has its own painted attack limb" % id)
		if limbs.size() == 1:
			# Each elite opens with its own defence or charge.
			if actor.moves.peek().type in ["breakable_block", "reflective_plating"]:
				await _shield_move(battle, actor, view)
			elif actor.moves.peek().type == "telegraph":
				await _end_round(battle)
			var limb := limbs.front() as Bone2D
			var local_point: Vector2 = sockets[id][1]
			var before: Vector2 = view.to_local(limb.to_global(local_point))
			var base: Bone2D = view.find_children("Base", "Bone2D", true, false)[0]
			var feet: Vector2 = view.to_local(base.global_position)
			var motion := [0.0, 0.0, 0]
			var sample := func():
				motion[0] = maxf(motion[0], before.distance_to(view.to_local(limb.to_global(local_point))))
				motion[1] = maxf(motion[1], feet.distance_to(view.to_local(base.global_position)))
			get_tree().process_frame.connect(sample)
			view.attack_contact.connect(func(): motion[2] += 1)
			var hp_before: int = battle.player.health
			var damage: int = view.intent_attack_damage(actor.moves.peek())
			await _end_round(battle)
			get_tree().process_frame.disconnect(sample)
			_expect(motion[0] >= 11.0 and motion[1] <= 0.6, "%s attacks with the marked limb and planted feet (%.1f / %.1f px)" % [id, motion[0], motion[1]])
			_expect(motion[2] == 1 and battle.player.health == hp_before - damage, "%s lands exactly one advertised hit" % id)
			if id == "base:armored_patrol":
				await _struck_and_defeated(battle, actor, view)
		await _close(battle)


func _shield_move(battle: Node, actor: RefCounted, view: Node2D) -> void:
	var shield: Bone2D = view.find_children("Shield", "Bone2D", true, false)[0]
	var edge := Vector2(-18, 88)
	var rest := view.to_local(shield.to_global(edge))
	var extrema := [0.0, 0.0, 0.0]
	var sample := func():
		extrema[0] = maxf(extrema[0], rest.distance_to(view.to_local(shield.to_global(edge))))
		extrema[1] = maxf(extrema[1], view.scale.distance_to(Vector2.ONE))
		extrema[2] = maxf(extrema[2], absf(view.modulate.b - 1.0))
	get_tree().process_frame.connect(sample)
	var move: Dictionary = actor.moves.peek()
	await _end_round(battle)
	get_tree().process_frame.disconnect(sample)
	_expect(extrema[0] >= 8 and extrema[1] < 0.01 and extrema[2] < 0.01,
		"%s raises the physical shield while its HUD stays still (%.1f px)" % [actor.enemy_id, extrema[0]])
	_expect(actor.block == int(move.amount), "the shown shield gain matches the move")
	if move.type == "reflective_plating":
		_expect(actor.get_status_stacks("thorns") == int(move.thorns), "reflective plating arms its advertised thorns")


func _keyed_edge_pixels(image: Image) -> int:
	var count := 0
	var bounds := Rect2i(Vector2i.ZERO, image.get_size())
	for y in image.get_height():
		for x in image.get_width():
			var color := image.get_pixel(x, y)
			if color.a < 0.38 or minf(color.r, color.b) - color.g <= 0.16:
				continue
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var outside := Vector2i(x, y) + 3 * step
				if not bounds.has_point(outside) or image.get_pixelv(outside).a <= 0.03:
					count += 1
					break
	return count


func _struck_and_defeated(battle: Node, actor: RefCounted, view: Node2D) -> void:
	# Another living enemy keeps the battle open while its neighbour dissolves.
	battle.combat.summon_adds(actor, {"enemy_ids": ["base:scrap_rat"], "count": 1})
	await _end_round(battle)
	await _end_round(battle)
	var source = COMBAT_SOURCE.make("tool", "player", battle.combat.player)
	var helmet: Bone2D = view.find_children("Bucket", "Bone2D", true, false)[0]
	var shield: Bone2D = view.find_children("Shield", "Bone2D", true, false)[0]
	var heading := helmet.rotation_degrees - shield.rotation_degrees
	var widest := [0.0]
	var sample := func():
		var current := helmet.rotation_degrees - shield.rotation_degrees
		widest[0] = maxf(widest[0], absf(current - heading))
	get_tree().process_frame.connect(sample)
	var results: Array = await battle.combat.combat_commands.damage(source, [actor], actor.block + 1, 0)
	await get_tree().create_timer(0.38).timeout
	get_tree().process_frame.disconnect(sample)
	_expect(results[0].armor_broken and actor.get_status_stacks("vulnerable") == 2, "breaking the patrol shield applies the real exposure")
	_expect(widest[0] > 9.0, "the broken shield flings away from the helmet on the visible body")
	await battle.combat.combat_commands.damage(source, [actor], actor.max_health * 2, 0)
	var death: Node = battle.find_child("EnemyDeathVfx*", true, false)
	var frozen: Polygon2D = death.get_node_or_null("Body") as Polygon2D if death else null
	_expect(frozen != null and frozen.texture != null and frozen.polygon != frozen.uv,
		"a defeated patrol dissolves the deformed painting it was showing at contact")


func _titan_enters_its_thorn_phase(battle: Node) -> void:
	var actor = battle.combat.state.living_enemies()[0]
	var view = battle.view_of(actor)
	var tire: Bone2D = view.find_children("Tire", "Bone2D", true, false)[0]
	var source = COMBAT_SOURCE.make("tool", "player", battle.combat.player)
	await battle.combat.combat_commands.damage(source, [actor], 45, 0)
	await get_tree().create_timer(0.45).timeout
	_expect(actor.health == 45 and actor.moves.peek().type == "attack", "exact half health keeps the old move pattern")
	var ordinary_shoulder := tire.rotation_degrees
	await battle.combat.combat_commands.damage(source, [actor], 1, 0)
	await get_tree().create_timer(0.45).timeout
	_expect(absf(tire.rotation_degrees - ordinary_shoulder) >= 4.0, "the Titan presents its spiked shoulder after crossing half health")
	_expect(actor.moves.peek().type == "telegraph" and actor.get_status_stacks("thorns") == 0,
		"the new intent is immediate while the phase effect waits for the enemy turn")
	await _end_round(battle)
	_expect(actor.get_status_stacks("thorns") == 6 and int(actor.moves.peek().amount) == 22, "the phase grants thorns once and announces the stronger strike")

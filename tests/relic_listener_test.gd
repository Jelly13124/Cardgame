extends Node

## Relics are per-battle listener instances: a new trigger needs only data + a
## small script (fixture "every third attack grants 3 Block"), instances are
## built once per battle, and once-per-combat effects are spent by real hits
## only.

const BATTLE_SCENE = preload("uid://dnhj5pp3c1v2l")  # res://ui/battle/battle_screen.tscn
const MODEL_DB = preload("uid://8k42t37sefpw")  # res://core/content/model_db.gd
const HOOK_VALUE = preload("uid://npewr2krgrm6")  # res://core/combat/hook_value.gd
const FAKE_BATTLE = preload("uid://j25pi73kmisn")  # res://tests/support/fake_battle.gd
const COMBAT_SOURCE = preload("uid://jgs131055xrk")  # res://core/combat/combat_source.gd
const RELIC_EFFECT_SYSTEM = preload("uid://b4d2o08tofxey")  # res://core/combat/relic_listeners.gd

var failures: PackedStringArray = []


func _ready() -> void:
	call_deferred("_run")


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	failures.append(message)
	print("[FAIL] ", message)


func _battle() -> Node:
	var battle = BATTLE_SCENE.instantiate()
	get_tree().root.add_child(battle)
	get_tree().current_scene = battle
	for _i in range(4):
		await get_tree().process_frame
	for enemy in battle.enemy_container.get_children():
		enemy.health = 999
		enemy.max_health = 999
	return battle


func _wait_until(condition: Callable, seconds: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(seconds * 1000.0)
	while not condition.call():
		if Time.get_ticks_msec() > deadline:
			return false
		await get_tree().process_frame
	return true


func _run() -> void:
	MODEL_DB.inject_dir("res://tests/fixtures/relic_mod/", "testmod")
	RunManager.start_new_run("base:cowboy_bill", [], 0, "RELICTEST1")
	RunManager.is_run_active = true
	RunManager.relics = ["testmod:third_attack_block"]

	var battle = await _battle()
	var relic_listeners: Array = battle.combat.relic_effect_system.current_listeners(battle.combat_hooks)
	_expect(relic_listeners.size() == 1, "one listener per held relic")
	var first = relic_listeners[0] if not relic_listeners.is_empty() else null
	battle.combat_hooks.compute("modify_hand_draw", HOOK_VALUE.make(3))
	_expect(battle.combat.relic_effect_system.current_listeners(battle.combat_hooks)[0] == first,
		"relic listeners are not rebuilt per query")

	var enemy: Node = battle.enemy_container.get_child(0)
	var blocks: Array = []
	var activations: Array[String] = []
	battle.combat.relic_effect_system.relic_activated.connect(func(id: String): activations.append(id))
	var chip = battle.get_node("TopBarLayer/TopBar/RunTopBar").find_child("RelicShelf", true, false).get_child(0)
	for i in 6:
		battle.player.energy = 10
		battle.player.block = 0
		var card = battle.hand_view.node_of(battle.combat.add_card_to_hand("base:strike"))
		await get_tree().process_frame
		battle.play_spell(card, enemy)
		await _wait_until(func() -> bool: return battle.discard_pile.get_card_count() >= i + 1, 10.0)
		await get_tree().create_timer(0.2).timeout
		blocks.append(int(battle.player.block))
		_expect(activations.size() == floori(float(i + 1) / 3), "only a resolved third attack signals its relic")
	_expect(blocks == [0, 0, 3, 0, 0, 3], "every third attack grants 3 Block: %s" % [blocks])
	_expect(activations == ["testmod:third_attack_block", "testmod:third_attack_block"] and chip.pulse != null,
		"actual relic triggers reach their matching medallion")

	# Player-only power reactions ignore an enemy bearer.
	var foe: Node = battle.enemy_container.get_child(0)
	foe.block = 0
	foe.creature.add_status("feel_no_pain", 3)
	foe.creature.add_status("covering_reload", 1)
	await battle.combat_hooks.react("after_card_exhausted", null)
	await battle.combat_hooks.react("after_reload", null)
	_expect(int(foe.block) == 0, "enemy Feel No Pain / Covering Reload ignore the player's Exhaust and Reload (block %d)" % foe.block)

	RunManager.relics = ["base:" + _once_relic()]
	var once = battle.combat.relic_effect_system.current_listeners(battle.combat_hooks)[0]
	var pair: Array = []
	var effects: Array = once.data.get("effects", [])
	for i in effects.size():
		if bool(effects[i].get("once_per_combat", false)):
			pair = [i, effects[i]]
	_expect(not pair.is_empty(), "found a once-per-combat relic effect")
	if not pair.is_empty():
		_expect(once.can_use(pair), "unspent at battle start")
		once.mark_used(pair)
		_expect(not once.can_use(pair), "spent after use")
		RunManager.relics = []
		battle.combat.relic_effect_system.current_listeners(battle.combat_hooks)
		RunManager.relics = ["base:" + _once_relic()]
		battle.combat.relic_effect_system.setup(battle.combat)
		var fresh = battle.combat.relic_effect_system.current_listeners(battle.combat_hooks)[0]
		_expect(fresh.can_use(pair), "a new battle resets once-per-combat")

	get_tree().current_scene = null
	battle.queue_free()
	await get_tree().process_frame
	RunManager.is_run_active = false
	RunManager.clear_run_save()
	MODEL_DB.reset()
	await _test_capacitor_coils()
	if failures.is_empty():
		print("[OK] relic listener passed")
		get_tree().quit(0)
		return
	push_error("relic listener failed: %s" % "; ".join(failures))
	get_tree().quit(1)


## Entry of a shipped relic with a once_per_combat effect.
func _once_relic() -> String:
	for id in MODEL_DB.ids("relic"):
		for effect in MODEL_DB.data("relic", id).get("effects", []):
			if bool(effect.get("once_per_combat", false)):
				return str(id).trim_prefix("base:")
	return ""


## A fake battle holding `relic` (a base id) with three enemies on `charges`.
func _coil_battle(relic: String, charges: Array, extra_relic := ""):
	RunManager.is_run_active = true
	RunManager.relics.clear()
	if relic != "":
		RunManager.relics.append(relic)
	if extra_relic != "":
		RunManager.relics.append(extra_relic)
	var fake = FAKE_BATTLE.new()
	add_child(fake)
	var relics = RELIC_EFFECT_SYSTEM.new()
	relics.setup(fake)
	fake.relic_effect_system = relics
	fake.setup()
	for charge in charges:
		fake.add_enemy().add_status("short_circuit", int(charge))
	fake.state.current_round = 1
	return fake


func _overload(fake) -> void:
	var source = COMBAT_SOURCE.make("card", "player", fake.player, null, "test:overload")
	await fake.execute_effect({"type": "overload"}, null, source)


func _coil_state(fake) -> Array:
	var out: Array = []
	for enemy in fake.state.enemies:
		out.append([enemy.damage_received, enemy.get_status_stacks("short_circuit")])
	return out


func _test_capacitor_coils() -> void:
	var plain = _coil_battle("", [10, 7, 1])
	await _overload(plain)
	_expect(_coil_state(plain) == [[10, 0], [7, 0], [1, 0]], "without a coil Overload keeps nothing: %s" % [_coil_state(plain)])
	plain.free()

	var coil = _coil_battle("base:capacitor_coil", [10, 7, 1])
	await _overload(coil)
	_expect(_coil_state(coil) == [[10, 5], [7, 3], [1, 0]], "Capacitor Coil keeps half rounded down: %s" % [_coil_state(coil)])
	coil.free()

	var surge = _coil_battle("base:capacitor_coil_surge", [10])
	await _overload(surge)
	var enemy = surge.state.enemies[0]
	_expect(enemy.damage_received == 15 and enemy.get_status_stacks("short_circuit") == 5,
		"Surge Coil: first Overload deals x1.5 (dealt %d, kept %d)" % [enemy.damage_received, enemy.get_status_stacks("short_circuit")])
	await _overload(surge)
	_expect(enemy.damage_received == 20 and enemy.get_status_stacks("short_circuit") == 2,
		"Surge Coil: a second Overload the same round is x1 (total %d, kept %d)" % [enemy.damage_received, enemy.get_status_stacks("short_circuit")])
	enemy.add_status("short_circuit", 8)
	surge.state.current_round = 2
	await _overload(surge)
	_expect(enemy.damage_received == 35, "Surge Coil: the next round's first Overload is x1.5 again (total %d)" % enemy.damage_received)
	surge.free()

	var static_coil = _coil_battle("base:capacitor_coil_static", [0, 0])
	await static_coil.combat_hooks.react("after_turn_start", "player", 1)
	var charged: Array = static_coil.state.enemies.map(func(e): return e.get_status_stacks("short_circuit"))
	_expect(charged == [4, 4], "Static Coil shocks every enemy at the start of round 1: %s" % [charged])
	await static_coil.combat_hooks.react("after_turn_start", "player", 2)
	charged = static_coil.state.enemies.map(func(e): return e.get_status_stacks("short_circuit"))
	_expect(charged == [4, 4], "Static Coil does nothing on round 2: %s" % [charged])
	static_coil.free()

	var lethal = _coil_battle("base:capacitor_coil", [])
	var doomed = lethal.add_enemy(5)
	doomed.add_status("short_circuit", 10)
	await _overload(lethal)
	_expect(lethal.state.enemies.size() == 0 or doomed.get_status_stacks("short_circuit") == 0,
		"a lethal Overload with Capacitor Coil leaves no Short Circuit on the dead enemy")
	lethal.free()

	var servo = _coil_battle("base:capacitor_coil", [10], "base:brutal_servo")
	var servo_enemy = servo.state.enemies[0]
	_expect(servo_enemy.get_status_stacks("short_circuit") == 10, "servo fixture starts on 10 stacks")
	await _overload(servo)
	_expect(servo_enemy.get_status_stacks("short_circuit") == 5, "Capacitor Coil + Surge Servo keeps exactly 5, not 7: %d" % servo_enemy.get_status_stacks("short_circuit"))
	servo.free()

	await _test_legacy_attack_limit()

	var cowboy: Dictionary = MODEL_DB.data("character", "base:cowboy_bill")
	_expect(cowboy.get("start_relics", []) == ["base:crit_clip", "base:capacitor_coil"], "Bill starts with Crit Lens + Capacitor Coil: %s" % [cowboy.get("start_relics")])
	var pool: Array = MODEL_DB.data("relic_pool", str(cowboy.get("relic_pool"))).get("relics", [])
	_expect(not pool.any(func(r): return str(r).begins_with("double_fire_clip") or str(r).begins_with("base:double_fire_clip")), "the cowboy pool dropped the Double-Fire Clips")  # bare-ok: retired relic id check
	for id in ["base:capacitor_coil", "base:capacitor_coil_surge", "base:capacitor_coil_static"]:
		_expect(_pool_has(pool, id), "the cowboy pool has %s" % id)
	for offer in cowboy.get("act_start_upgrades", []):
		_expect(not str(offer.get("offer", [])).contains("double_fire_clip"), "no act-start offer names the Double-Fire Clip")  # bare-ok: retired relic id check
	_expect(not MODEL_DB.data("relic", "base:double_fire_clip").is_empty(), "old saves still find double_fire_clip")
	RunManager.relics.clear()
	RunManager.is_run_active = false


## A legacy save holding double_fire_clip: Quick Charge hands the attack back.
func _test_legacy_attack_limit() -> void:
	var legacy = _coil_battle("base:double_fire_clip", [])
	legacy.state.attack_limit_per_turn = int(legacy.combat_hooks.compute("modify_attack_limit", HOOK_VALUE.make(0, {"round": 1})))
	_expect(legacy.state.attack_limit_per_turn == 1, "double_fire_clip still limits attacks to 1")
	legacy.state.attacks_left_this_turn = 0
	var source = COMBAT_SOURCE.make("card", "player", legacy.player, null, "test:quick_charge")
	await legacy.execute_effect({"type": "quick_charge_signal"}, null, source)
	_expect(legacy.state.attacks_left_this_turn == 1, "Quick Charge restores the attack allowance for legacy double_fire_clip saves")
	legacy.free()


## Pool entries are stored bare in the pool file; `id` may be a full base: id.
func _pool_has(pool: Array, id: String) -> bool:
	return pool.has(id) or pool.has(id.trim_prefix("base:"))

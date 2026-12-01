extends Node

const STATUS_SYSTEM = preload("uid://cq4eulp4ci8is")  # res://core/combat/status_effects.gd
const CARD_PLAY = preload("uid://bxaw24a7fumhm")  # res://core/combat/card_play.gd
const FAKE_BATTLE = preload("uid://j25pi73kmisn")  # res://tests/support/fake_battle.gd
const COMBAT_SOURCE = preload("uid://jgs131055xrk")  # res://core/combat/combat_source.gd
const VALUE_PROPS = preload("uid://cccfcqt180t4x")  # res://core/combat/value_props.gd
const CARD_UPGRADE = preload("uid://d2e2bfj6oa3yp")  # res://core/run/card_upgrade.gd

const MODEL_DB = preload("uid://8k42t37sefpw")  # res://core/content/model_db.gd

var failures: PackedStringArray = []


class FakePlayer:
	extends Node
	var status_system = STATUS_SYSTEM.new()

	func add_status(status: String, stacks: int) -> void:
		status_system.add_status(status, stacks, self)

	func get_status_stacks(status: String) -> int:
		return status_system.get_stacks(status)


func _ready() -> void:
	call_deferred("_run")


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	failures.append(message)
	print("[FAIL] ", message)


func _run() -> void:
	_test_loaded_resource()
	await _test_charge_applies_short_circuit()
	_test_starter_curve()
	_test_weak_rule()
	await _test_reload_package()
	_test_strength_finishers()
	_test_crit_loop_data()
	_test_upgrade_power_bounds()
	if failures.is_empty():
		print("[OK] Gunslinger contract passed")
		get_tree().quit(0)
		return
	push_error("Gunslinger contract failed: %s" % "; ".join(failures))
	get_tree().quit(1)


func _test_loaded_resource() -> void:
	var player := FakePlayer.new()
	add_child(player)
	player.add_status("loaded", 4)
	player.status_system.on_turn_start(player)
	player.status_system.on_turn_end(player)
	_expect(player.get_status_stacks("loaded") == 4, "Loaded persists until Bill fires")
	var play = CARD_PLAY.new()
	_expect(play.take_loaded(player) == 4, "next damage effect receives all Loaded")
	_expect(player.get_status_stacks("loaded") == 0, "firing removes all Loaded")
	_expect(play.take_loaded(player) == 0, "Replay cannot spend the same Loaded twice")
	player.free()


class FakeCard:
	extends RefCounted
	var card_info := {"type": "attack"}


func _charge_hit(battle, effect_type: String, targets: Array, play) -> void:
	var source = COMBAT_SOURCE.make("card", "player", battle.player, FakeCard.new())
	play.dealer = battle.player
	await battle.execute_effect({"type": effect_type, "amount": 5}, targets[0], source, play)


func _test_charge_applies_short_circuit() -> void:
	var battle = FAKE_BATTLE.new()
	add_child(battle)
	battle.setup()
	var enemy = battle.add_enemy()
	battle.player.add_status("loaded", 3)
	await _charge_hit(battle, "deal_damage", [enemy], CARD_PLAY.new())
	_expect(enemy.get_status_stacks("short_circuit") == 3, "Charge puts its stacks on the enemy hit as Short Circuit")
	_expect(battle.player.get_status_stacks("loaded") == 0, "a Charge hit spends all Charge")
	var a = battle.add_enemy()
	var b = battle.add_enemy()
	battle.player.add_status("loaded", 3)
	await _charge_hit(battle, "deal_damage_all", [a], CARD_PLAY.new())
	_expect(
		a.get_status_stacks("short_circuit") == 3 and b.get_status_stacks("short_circuit") == 3,
		"an all-enemy Charge hit shocks every enemy it damaged"
	)
	var armored = battle.add_enemy()
	armored.add_block(50)
	battle.player.add_status("loaded", 3)
	await _charge_hit(battle, "deal_damage", [armored], CARD_PLAY.new())
	_expect(armored.get_status_stacks("short_circuit") == 3, "Charge still shocks when Block absorbs the hit")
	var weak_enemy = battle.add_enemy(3)
	battle.player.add_status("loaded", 3)
	await _charge_hit(battle, "deal_damage", [weak_enemy], CARD_PLAY.new())
	_expect(weak_enemy.get_status_stacks("short_circuit") == 0, "a target killed by the hit gets no Short Circuit")
	var preview_enemy = battle.add_enemy()
	battle.player.add_status("loaded", 3)
	var preview_play = CARD_PLAY.new()
	preview_play.preview = true
	await _charge_hit(battle, "deal_damage", [preview_enemy], preview_play)
	_expect(battle.player.get_status_stacks("loaded") == 3, "a preview keeps Charge")
	_expect(preview_enemy.get_status_stacks("short_circuit") == 0, "a preview applies no Short Circuit")
	battle.free()


func _test_starter_curve() -> void:
	var shoot := _load_card("base:strike")
	_expect(str(shoot.get("title", "")) == "Shoot", "starter Strike is now Shoot")
	_expect(_effect_value(shoot, "deal_damage", "amount") == 3, "Shoot deals 3 base damage")
	var weak_shot := _load_card("base:weak_strike")
	_expect(
		_effect_value(weak_shot, "deal_damage", "amount") == 4,
		"Weakening Shot deals 4 base damage"
	)
	_expect(
		_effect_value(weak_shot, "apply_status", "stacks") == 1,
		"Weakening Shot applies one Weak"
	)
	var piston_jab := _load_card("base:piston_jab")
	_expect(int(piston_jab.get("cost", -1)) == 0, "Piston Jab is the free fixed-damage jab")
	_expect(_effect_value(piston_jab, "deal_damage", "amount") == 4, "Piston Jab deals 4 fixed damage")
	_expect(
		_effect_value(CARD_UPGRADE.resolve(piston_jab), "deal_damage", "amount") == 6,
		"Upgraded Piston Jab deals 6 fixed damage"
	)


func _test_weak_rule() -> void:
	var battle = FAKE_BATTLE.new()
	add_child(battle)
	battle.setup()
	var entity = battle.player
	var enemy = battle.add_enemy()
	var shot = COMBAT_SOURCE.make("card", "player", entity)
	var hit := func() -> int:
		return battle.combat_commands.preview_damage(shot, enemy, 10, VALUE_PROPS.POWERED)
	entity.add_status("weak", 2)
	_expect(hit.call() == 5, "Weak reduces outgoing attack damage by 50%")
	entity.status_system.on_turn_end(entity)
	_expect(hit.call() == 5, "additional Weak stacks extend duration instead of compounding the penalty")
	entity.status_system.on_turn_end(entity)
	_expect(hit.call() == 10, "Weak ends after its final duration stack decays")
	battle.free()


func _test_reload_package() -> void:
	var reload := _load_card("base:reload")
	_expect(_effect_value(reload, "apply_status_self", "stacks") == 2, "Reload grants 2 Loaded")
	_expect(_has_effect(reload, "draw_cards"), "Reload cycles one card")
	_expect(_has_effect(reload, "quick_charge_signal"), "Quick Charge signals the reload hook")
	_expect(not _has_effect(reload, "restore_attack_allowance"), "Quick Charge no longer refreshes the attack allowance")
	_expect(_has_effect(reload, "exhaust_self"), "Reload remains temporary")
	_expect(str(reload.get("title", "")) == "Quick Charge", "base:reload is titled Quick Charge")
	_expect(str(_load_card("base:load_up").get("title", "")) == "Spare Cells", "base:load_up is titled Spare Cells")
	_expect(str(_load_card("base:covering_reload").get("title", "")) == "Covering Charge", "base:covering_reload is titled Covering Charge")
	var old_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("zh")
	_expect(TranslationServer.translate("UI_COMBAT_STATUS_LOADED") == "充能", "zh Loaded status reads 充能")
	TranslationServer.set_locale(old_locale)
	var quickdraw := _load_card("base:chain_link")
	_expect(str(quickdraw.get("title", "")) == "Quickdraw", "Chain Link is now Quickdraw")
	_expect(_effect_value(quickdraw, "deal_damage", "amount") == 4, "Quickdraw deals 4 base damage")
	_expect(_has_effect(quickdraw, "draw_cards"), "Quickdraw keeps the gun cycle moving")
	await _test_quick_charge_covering()


func _test_quick_charge_covering() -> void:
	var battle = FAKE_BATTLE.new()
	add_child(battle)
	battle.setup()
	battle.add_enemy()
	battle.player.add_status("covering_reload", 1)
	var before: int = int(battle.player.block)
	var source = COMBAT_SOURCE.make("card", "player", battle.player, FakeCard.new())
	await battle.execute_effect({"type": "quick_charge_signal"}, null, source, CARD_PLAY.new())
	_expect(int(battle.player.block) - before == 3, "Quick Charge with Covering Reload gains 3 Block (got %d)" % (int(battle.player.block) - before))
	battle.free()


func _test_strength_finishers() -> void:
	var charged := _load_card("base:charged_shot")
	_expect(_effect_value(charged, "deal_damage_str_mult", "base") == 6, "Charged Shot has a useful base")
	_expect(_effect_value(charged, "deal_damage_str_mult", "mult") == 2, "Charged Shot scales at 2x STR")
	var salvo := _load_card("base:cascade")
	_expect(str(salvo.get("title", "")) == "Final Salvo", "Cascade is now Final Salvo")
	_expect(_effect_value(salvo, "scale_damage_by_attacks", "base") == 5, "Final Salvo is live on turn one")
	_expect(_effect_value(salvo, "scale_damage_by_attacks", "per") == 1, "Final Salvo grows per prior Attack")


func _test_crit_loop_data() -> void:
	var deadeye := _load_card("base:lucky_streak")
	_expect(str(deadeye.get("title", "")) == "Deadeye", "Luck setup has a deterministic Crit identity")
	_expect(_effect_value(deadeye, "gain_luck", "amount") == 1, "Deadeye still grows Bill's Luck")
	_expect(_effect_value(deadeye, "apply_status_self", "stacks") == 1, "Deadeye guarantees the next Crit")
	var hot_streak := _load_card("base:hot_streak")
	_expect(_has_effect(hot_streak, "apply_status_self"), "Hot Streak remains a combat power")
	_expect(
		str(hot_streak.get("description", "")).contains("2 Charge"),
		"Hot Streak feeds Crits back into Charge"
	)
	var all_in := _load_card("base:all_in")
	_expect(
		not str(all_in.get("description", "")).contains("deal 0"),
		"All In no longer deletes non-Crit damage"
	)
	_expect(
		str(all_in.get("description", "")).contains("2 Charge"),
		"All In turns non-Crits into setup"
	)


func _test_upgrade_power_bounds() -> void:
	var hot_swap := _load_card("base:hot_swap")
	var hot_swap_upgraded: Dictionary = CARD_UPGRADE.resolve(hot_swap)
	_expect(int(hot_swap_upgraded.get("cost", -1)) == 1, "Hot Swap+ keeps an energy cost")
	_expect(
		_effect_value(hot_swap_upgraded, "draw_cards", "amount") == 3,
		"Hot Swap+ draws three without creating a zero-cost loop"
	)

	var afterburner := _load_card("base:adrenaline")
	var afterburner_upgraded: Dictionary = CARD_UPGRADE.resolve(afterburner)
	_expect(
		_effect_value(afterburner_upgraded, "gain_energy", "amount") == 2,
		"Afterburner+ stays at two free Energy"
	)
	_expect(
		_effect_value(afterburner_upgraded, "draw_cards", "amount") == 2,
		"Afterburner+ spends its upgrade on one additional draw"
	)
	_expect(_has_effect(afterburner_upgraded, "exhaust_self"), "Afterburner+ still Exhausts")


func _load_card(card_id: String) -> Dictionary:
	var data := MODEL_DB.mutable("card", card_id)
	_expect(not data.is_empty(), "card is registered: %s" % card_id)
	return data


func _effect_value(card: Dictionary, effect_type: String, field: String) -> int:
	for effect in card.get("effects", []):
		if str(effect.get("type", "")) == effect_type:
			return int(effect.get(field, -1))
	return -1


func _has_effect(card: Dictionary, effect_type: String) -> bool:
	for effect in card.get("effects", []):
		if str(effect.get("type", "")) == effect_type:
			return true
	return false

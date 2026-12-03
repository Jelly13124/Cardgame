extends Node

## Battle feel pass (2026-11-26, game-feel skill): the punch pushes away from
## the attacker, the screen-shake setting scales or disables it, a finishing
## blow holds longer than a kill and time always returns to 1.0, enemies breathe
## on their feet, energy denial shakes the orb back to rest, and the turn banner
## shows and clears itself.

const BATTLE_SCENE = preload("uid://dnhj5pp3c1v2l")  # res://ui/battle/battle_screen.tscn
const FEEDBACK_CONTROLLER = preload("uid://po237gnjpbo0")  # res://ui/battle/combat_feedback_controller.gd
const MONSTERS = preload("uid://dvu3etytjqum8")  # res://core/combat/monsters.gd
const RUN_TOP_BAR = preload("uid://dd4fkkrkiwgrj")  # res://ui/common/run_top_bar.gd
const TEST_SAVE_ROOT = preload("uid://c5pfll7nw68un")  # res://tests/support/test_save_root.gd

var _failures: PackedStringArray = []
var _saved_shake := 1.0
var _saved_flash := false


func _ready() -> void:
	TEST_SAVE_ROOT.use("battle_feel_test")
	call_deferred("_run")


func _exit_tree() -> void:
	TEST_SAVE_ROOT.release()


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	_failures.append(message)
	print("[FAIL] ", message)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _real_seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _run() -> void:
	_saved_shake = Settings.screen_shake
	_saved_flash = Settings.reduce_flash
	RunManager.is_run_active = false
	RunManager.current_hero_id = "base:cowboy_bill"
	RunManager.current_hero_data = {"card_ui_skin": "cowboy_bill"}  # bare-ok: skin asset key
	var battle := BATTLE_SCENE.instantiate()
	add_child(battle)
	await _frames(14)
	var controller = FEEDBACK_CONTROLLER.ensure(battle)
	var vp_x: float = battle.get_viewport().get_visible_rect().size.x

	# Direction: away from the attacker, with a small jitter only.
	for i in 12:
		var right: float = controller.punch_angle_for(battle, Vector2(vp_x * 0.75, 400))
		var left: float = controller.punch_angle_for(battle, Vector2(vp_x * 0.25, 400))
		_expect(right <= FEEDBACK_CONTROLLER.PUNCH_JITTER_DEGREES or right >= 360.0 - FEEDBACK_CONTROLLER.PUNCH_JITTER_DEGREES,
			"a hit on the right pushes right (got %.1f)" % right)
		_expect(absf(left - 180.0) <= FEEDBACK_CONTROLLER.PUNCH_JITTER_DEGREES,
			"a hit on the left pushes left (got %.1f)" % left)

	# Screen-shake setting: 0 disables the punch entirely.
	var bg := battle.get_node_or_null("BattleBackground") as CanvasItem
	_expect(bg != null, "battle has a BattleBackground to punch")
	if bg != null:
		Settings.screen_shake = 0.0
		var rest: Vector2 = bg.get("position")
		controller.call("_play_camera_shake", battle, 40.0, 0.0)
		await _frames(3)
		_expect(bg.get("position") == rest, "screen shake 0 leaves the battlefield still")
		Settings.screen_shake = 1.0
		controller.set_meta("_combat_feedback_last_screen_shake_msec", -1000000)
		battle.set_meta("_combat_feedback_last_screen_shake_msec", -1000000)
		controller.call("_play_camera_shake", battle, 40.0, 0.0)
		await _frames(3)
		_expect(bg.get("position") != rest, "screen shake 1 punches the battlefield")
		await _real_seconds(0.5)
		_expect(bg.get("position") == rest, "the punch returns exactly to rest")

	# Finishing blow: longer hold than a plain kill, time back to 1.0 after both,
	# even when two overlap.
	_expect(FEEDBACK_CONTROLLER.FINISHER_HITSTOP_SECONDS >= 0.10
		and FEEDBACK_CONTROLLER.FINISHER_HITSTOP_SECONDS <= 0.15, "finisher hold is in the large tier")
	_expect(float(FEEDBACK_CONTROLLER.PROFILES["kill"]["hitstop_seconds"]) < FEEDBACK_CONTROLLER.FINISHER_HITSTOP_SECONDS,
		"a finishing blow holds longer than a plain kill")
	var dummy := Node2D.new()
	battle.add_child(dummy)
	controller.play_hit(battle, dummy, Vector2(vp_x * 0.75, 400), 30, 0, "kill", func(): pass, "shot", true)
	await _real_seconds(0.03)
	controller.play_hit(battle, dummy, Vector2(vp_x * 0.75, 400), 12, 0, "heavy", func(): pass, "shot", false)
	_expect(Engine.time_scale < 0.5, "hit-stop slows time during the hold")
	await _real_seconds(0.25)
	_expect(is_equal_approx(Engine.time_scale, 1.0), "overlapping finisher and heavy stops restore time to 1.0")
	dummy.queue_free()

	# Enemy breathing: the sprite stretches but its feet stay put.
	var enemy = battle.enemy_container.get_child(0)
	var sprite := enemy.get("_sprite") as AnimatedSprite2D
	_expect(sprite != null and sprite.sprite_frames != null, "the enemy has a rendered rest pose")
	if sprite != null and sprite.sprite_frames != null:
		var base := float(enemy.get("_breath_scale"))
		var tex := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
		var half := float(tex.get_height()) * 0.5
		var feet_rest := half * base
		var seen_stretch := false
		var seen_rest := false
		# Each enemy starts at a random phase. At headless frame rates, eighty
		# frames can fit entirely in the trough of a 3.3-second breath.
		var cycle := get_tree().create_timer(float(enemy.get("_breath_period")) + 0.1)
		while cycle.time_left > 0.0:
			await get_tree().process_frame
			var feet := (half + sprite.offset.y) * sprite.scale.y
			_expect(absf(feet - feet_rest) < 0.5, "breathing keeps the enemy's feet planted")
			if sprite.scale.y > base * 1.004:
				seen_stretch = true
			if sprite.scale.y < base * 1.001:
				seen_rest = true
			if seen_stretch and seen_rest:
				break
		_expect(seen_stretch and seen_rest, "an idle enemy breathes")

	# Energy denial: the orb shakes and returns exactly to rest.
	var ui = battle.ui_manager
	var orb := ui.get("_energy_display") as Control
	_expect(orb != null, "battle has the energy display")
	if orb != null:
		var orb_rest := orb.position.x
		ui.deny_energy()
		ui.deny_energy()  # a second denial mid-shake must not drift the orb
		await _frames(2)
		_expect(orb.position.x != orb_rest or orb.modulate != Color.WHITE, "energy denial reacts")
		await _real_seconds(0.5)
		_expect(is_equal_approx(orb.position.x, orb_rest), "the orb returns exactly to rest")
		_expect(orb.modulate == Color.WHITE, "the orb returns to its colour")

	# Either side gets the full-width comic strip, including during a quick handoff.
	for side in ["player", "enemy"]:
		ui.show_turn_banner(side)
		await _real_seconds(0.28)
		var band := battle.get_node_or_null("TurnBannerLayer/TurnBanner") as Control
		_expect(band != null, "the %s turn banner appears" % side)
		if band == null:
			continue
		var rect := band.get_global_rect()
		_expect(rect.is_equal_approx(Rect2(0.0, 330.0, vp_x, 120.0)),
			"the %s turn banner spans both screen edges at its original position and height (got %s)" % [side, rect])
		_expect(band.mouse_filter == Control.MOUSE_FILTER_IGNORE, "the banner never blocks input")
	await _real_seconds(1.2)
	_expect(battle.get_node_or_null("TurnBannerLayer/TurnBanner") == null, "the banner clears itself")
	var titan = battle.view_of(battle.combat.add_enemy(MONSTERS.create("base:rust_titan")))
	ui.show_turn_banner("enemy")
	await _real_seconds(0.28)
	var message := battle.get_node("TurnBannerLayer/TurnBanner") as Control
	var bounds := message.get_global_rect()
	var intent: Control = titan.get_node("IntentDisplay")
	_expect(bounds.position.y >= RUN_TOP_BAR.BAR_HEIGHT
		and message.get_canvas() == titan.get_canvas() and titan.is_greater_than(message)
		and intent.get_canvas() == message.get_canvas() and intent.z_index > message.z_index,
		"the first-act boss and his attack intent draw in front of the enemy-turn banner")

	battle.queue_free()
	await _frames(3)
	_expect(is_equal_approx(Engine.time_scale, 1.0), "leaving battle restores normal time scale")
	_finish()


func _finish() -> void:
	Settings.screen_shake = _saved_shake
	Settings.reduce_flash = _saved_flash
	if _failures.is_empty():
		print("[OK] battle feel passed")
		get_tree().quit(0)
		return
	push_error("battle feel failed: %s" % "; ".join(_failures))
	get_tree().quit(1)

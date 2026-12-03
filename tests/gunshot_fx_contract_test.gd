extends Node

const GUNSHOT = preload("uid://dtbv0rkg6jr40")  # res://ui/battle/gunshot_fx.gd
var failures: PackedStringArray = []
var _muzzle_sounds: Array[String] = []


class Shooter:
	extends Node2D
	var raises := 0
	var recoils := 0
	var speed := 1.0

	func play_attack(playback_speed: float) -> void:
		raises += 1
		speed = playback_speed

	func play_recoil() -> void:
		recoils += 1


func _ready() -> void:
	call_deferred("_run")


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	failures.append(message)
	print("[FAIL] ", message)


func _run() -> void:
	var shooter := Shooter.new()
	var target := Node2D.new()
	add_child(shooter)
	add_child(target)
	target.position = Vector2(800, 300)
	child_entered_tree.connect(func(node: Node):
		if node is Sprite2D and node.texture == GUNSHOT.MUZZLE_FLASH_TEX:
			_muzzle_sounds.append(_latest_sound())
	)
	var raise := GUNSHOT.raise_gun(self, shooter, false)
	var release_to_hit := maxf(0.20, raise.time_left) + GUNSHOT.FLIGHT_SECONDS
	_expect(is_equal_approx(raise.time_left, 0.20) and is_equal_approx(release_to_hit, 0.38 / 1.10),
		"the ordinary shot raises in 200 ms and reaches its target in 345 ms at normal battle speed")
	await get_tree().create_timer(0.20).timeout
	await GUNSHOT.play(self, shooter, target, false, raise)
	_expect(shooter.raises == 1 and shooter.recoils == 1, "card slide and shot share one raise and one recoil")
	_expect(_muzzle_sounds == ["gun_fire"], "the discharge sound plays on the muzzle frame")
	var charge := GUNSHOT.raise_gun(self, shooter, true)
	_expect(is_equal_approx(charge.time_left, 0.40) and is_equal_approx(shooter.speed, 0.5),
		"charged shot stretches the aim pose and holds before firing")
	_expect(_latest_sound() == "gun_charge", "charged shot sounds its capacitor before the muzzle")
	await GUNSHOT.play(self, shooter, target, true, charge)
	_expect(shooter.raises == 2 and _muzzle_sounds == ["gun_fire", "gun_fire"], "charged shot fires the same company gun once")
	await GUNSHOT.play(self, shooter, target, false, null)
	_expect(shooter.raises == 3 and shooter.recoils == 3, "a replay without a card slide gets a fresh raise and contact")
	if failures.is_empty():
		print("[OK] gunshot timing contract")
		get_tree().quit(0)
		return
	push_error("gunshot timing contract failed: %s" % "; ".join(failures))
	get_tree().quit(1)


func _latest_sound() -> String:
	var index := posmod(AudioManager._sfx_idx - 1, AudioManager.SFX_POOL)
	var stream: AudioStream = AudioManager._sfx_players[index].stream
	return stream.resource_path.get_file().get_basename() if stream else ""

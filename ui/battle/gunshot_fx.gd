extends RefCounted

## The player's gunshot before an attack card resolves: attack pose, wind-up,
## muzzle flash and a bullet flying to the target. Contact is the hit feedback
## the presenter plays next.

const COMBAT_FX = preload("uid://dx2h4lk8uoasg")  # res://ui/battle/combat_fx.gd
const MUZZLE_FLASH_TEX = preload("uid://cubpm0ij26f63")  # res://battle_scene/assets/images/fx/gunshot/muzzle_flash.png
const BULLET_TEX = preload("uid://bwarkguw2wf6m")  # res://battle_scene/assets/images/fx/gunshot/bullet.png
const PLAYER_GUNSHOT_WINDUP_SECONDS := 0.22 / COMBAT_FX.ATTACK_PLAYBACK_RATE
const CHARGED_WINDUP_SECONDS := 0.44 / COMBAT_FX.ATTACK_PLAYBACK_RATE
## The flare clears while the barrel is still in its discharge pose.
const PLAYER_GUNSHOT_FLASH_SECONDS := 0.07 / COMBAT_FX.ATTACK_PLAYBACK_RATE
const FLIGHT_SECONDS := 0.16 / COMBAT_FX.ATTACK_PLAYBACK_RATE
## Rightmost painted tip of the 128px tracer, relative to its image centre.
const BULLET_TIP := Vector2(51.5, 0.0)
const BULLET_SCALE := 0.42


## May start as the card leaves the queue. The timer follows combat speed, even
## when it changes during the card slide.
static func raise_gun(screen: Node, shooter: Node, charged: bool) -> SceneTreeTimer:
	var duration := CHARGED_WINDUP_SECONDS if charged else PLAYER_GUNSHOT_WINDUP_SECONDS
	if shooter and shooter.has_method("play_attack"):
		shooter.play_attack(PLAYER_GUNSHOT_WINDUP_SECONDS / duration)
	if charged:
		AudioManager.play_sfx("gun_charge", -3.0, Settings.game_speed, 0.0)
	return screen.get_tree().create_timer(duration, false)


static func play(screen: Node, shooter: Node, target: Node, charged: bool, windup: SceneTreeTimer) -> void:
	if windup == null:
		windup = raise_gun(screen, shooter, charged)
	if windup.time_left > 0.0:
		await windup.timeout
	# The target view can be freed during the wind-up: nothing left to shoot at.
	if not is_instance_valid(target) or target.is_queued_for_deletion() or not is_instance_valid(screen) or not screen.is_inside_tree():
		if is_instance_valid(shooter) and shooter.has_method("cancel_attack"):
			shooter.cancel_attack()
		return
	if is_instance_valid(shooter) and shooter.has_method("play_recoil"):
		shooter.play_recoil()
	var origin := _muzzle_position(shooter)
	var hit := _hit_position(target)
	var shot_vector := hit - origin
	var direction := Vector2.RIGHT
	if shot_vector.length_squared() > 0.001:
		direction = shot_vector.normalized()

	AudioManager.play_sfx("gun_fire", -1.5, 0.90 if charged else 1.0, 0.025)
	_flash_muzzle(screen, shooter, origin, direction)
	var launch := origin + direction * (18.0 + BULLET_TIP.x * BULLET_SCALE)
	var bullet := _make_fx_sprite(screen, BULLET_TEX, launch, Vector2.ONE * BULLET_SCALE)
	bullet.offset = -BULLET_TIP
	if Settings.reduce_flash:
		bullet.modulate.a = 0.65
	bullet.rotation = direction.angle()
	# A summon, recoil or a change of pose can move the drawn surface in flight.
	# The tracer's transform follows the painted tip, including on its last frame.
	var travel := func(progress: float) -> void:
		if not is_instance_valid(target) or target.is_queued_for_deletion():
			bullet.hide()
			return
		var contact := _hit_position(target)
		bullet.rotation = (contact - launch).angle()
		bullet.global_position = launch.lerp(contact, progress)
	var flight := screen.create_tween()
	flight.tween_method(travel, 0.0, 1.0, FLIGHT_SECONDS)
	await flight.finished
	if is_instance_valid(bullet):
		bullet.queue_free()


static func _flash_muzzle(screen: Node, shooter: Node, origin: Vector2, direction: Vector2) -> void:
	var muzzle := _make_fx_sprite(screen, MUZZLE_FLASH_TEX, origin, Vector2.ONE * 0.62)
	# The emitter sits at (12, 64) in the 128 px drawing.
	muzzle.offset = Vector2(52, 0)
	muzzle.rotation = direction.angle()
	muzzle.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var brightness := 0.6 if Settings.reduce_flash else 1.0
	muzzle.modulate.a = brightness
	var retract := func(progress: float) -> void:
		if is_instance_valid(shooter):
			muzzle.global_position = _muzzle_position(shooter)
		var closing := smoothstep(0.26, 1.0, progress)
		muzzle.scale.x = lerpf(0.62, 0.24, closing)
		muzzle.modulate.a = brightness * (1.0 - closing)
	var tween := muzzle.create_tween()
	tween.tween_method(retract, 0.0, 1.0, PLAYER_GUNSHOT_FLASH_SECONDS)
	tween.tween_callback(muzzle.queue_free)


static func _muzzle_position(shooter: Node) -> Vector2:
	if not is_instance_valid(shooter):
		return Vector2.ZERO
	if shooter.has_method("get_muzzle_global_position"):
		return shooter.get_muzzle_global_position()
	return shooter.global_position + Vector2(98, -104)


static func _hit_position(target: Node) -> Vector2:
	if target and target.has_method("get_hit_global_position"):
		return target.get_hit_global_position()
	if target:
		return target.global_position + Vector2(-60, -100)
	return Vector2.ZERO


static func _make_fx_sprite(screen: Node, texture: Texture2D, pos: Vector2, sprite_scale: Vector2) -> Sprite2D:
	var sprite = Sprite2D.new()
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.global_position = pos
	sprite.scale = sprite_scale
	sprite.z_index = 80
	screen.add_child(sprite)
	return sprite

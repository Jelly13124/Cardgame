extends Node2D
class_name PlayerEntity

## Combat state lives in the creature (core/combat/creature.gd); this node
## shows it and plays the hero's animations.
var creature = _new_creature()

var max_health: int:
	get:
		return creature.max_health
	set(value):
		creature.max_health = value
		_refresh_hud()
var health: int:
	get:
		return creature.health
	set(value):
		creature.health = value
		_refresh_hud()
var max_energy: int:
	get:
		return creature.max_energy
	set(value):
		creature.max_energy = value
var energy: int:
	get:
		return creature.energy
	set(value):
		creature.energy = value
var block: int:
	get:
		return creature.block
	set(value):
		creature.block = value

var strength: int:
	get:
		return creature.strength
	set(value):
		creature.strength = value
var constitution: int:
	get:
		return creature.constitution
	set(value):
		creature.constitution = value
var intelligence: int:
	get:
		return creature.intelligence
	set(value):
		creature.intelligence = value
var luck: int:
	get:
		return creature.luck
	set(value):
		creature.luck = value
var charm: int:
	get:
		return creature.charm
	set(value):
		creature.charm = value


const HUD_SCRIPT = preload("uid://dqn0nfitycf2d")  # res://ui/battle/character_hud.gd
const COMBAT_SOURCE = preload("uid://jgs131055xrk")  # res://core/combat/combat_source.gd
const CREATURE = preload("uid://kab2636ev63e")  # res://core/combat/creature.gd
const CREATURE_LAYOUT = preload("uid://bnx6w7s37vqt7")  # res://ui/battle/sts2_creature_layout.gd
const COMBAT_FEEDBACK_CONTROLLER = preload("uid://po237gnjpbo0")  # res://ui/battle/combat_feedback_controller.gd
const COMBAT_FX = preload("uid://dx2h4lk8uoasg")  # res://ui/battle/combat_fx.gd
const DAMAGE_NUMBER = preload("uid://clps6my10jkri")  # res://ui/battle/damage_number_vfx.gd
const BILL_FRAMES = preload("uid://dmqyxvy0jccmw")  # res://battle_scene/assets/images/heroes/cowboy_bill/spritecast/bill.tres
const BLOCK_GAIN_SHEET = preload("uid://b50k3djaab1q8")  # res://battle_scene/assets/images/fx/combat_feedback/block_gain.png
const CONTACT_SHADOW = preload("uid://c7ej2f8wl1jkk")  # res://ui/battle/contact_shadow.gd
const HERO_DIR = "res://battle_scene/assets/images/heroes/"
const DEFAULT_HERO_SPRITE_ID = "cowboy_bill"  # fallback when no hero data loaded  # bare-ok: sprite id
## Bill's source frames are authored at 384px. The combat board shows the hero
## canvas at 256 px times the shared creature scale (1.3 since 2026-11-29), the
## same factor as the enemies, so their silhouettes stay comparable.
const TARGET_DISPLAY_HEIGHT := 256.0 * CREATURE_LAYOUT.CREATURE_SCALE
const FOOT_BASELINE_Y := -20.0
## Centre of the open barrel in each authored 384px frame. The hat projects
## further forward than the pistol when Bill rests his hand beside his thigh.
const BILL_ATTACK_MUZZLES := [
	Vector2(271, 305), Vector2(292, 218), Vector2(346, 160), Vector2(375, 144),
	Vector2(295, 122), Vector2(292, 218), Vector2(298, 283), Vector2(271, 305),
]
## Reference point for unregistered hero sheets and the block fallback.
const MUZZLE_NATIVE_POSITION := Vector2(334, 220)
const MUZZLE_REFERENCE_FRAME := 0
const MAX_ANIMATION_FRAMES := 16
## The still rest pose breathes: a slow vertical stretch pivoted on the feet.
const BREATH_PERIOD := 2.8
const BREATH_STRETCH := 0.016
const BILL_BREATH_STRETCH := 0.006
## Timing for the original loose-sheet comparison. Live SpriteCast timings and
## the discharge cel are authored with its artwork.
const ATTACK_FRAME_SECONDS := [0.0, 0.08, 0.14, 0.07, 0.15, 0.09, 0.09, 0.0]
const ATTACK_FIRST_FRAME := 1
const ATTACK_FIRE_FRAME := 3
const ATTACK_FPS := 100.0
## Fallback recoil for sheets without Bill's drawn shoulder and elbow action.
const RECOIL_PIXELS := 9.0
const RECOIL_OUT_SECONDS := 0.05
const RECOIL_BACK_SECONDS := 0.24

var _sprite: AnimatedSprite2D
## The historical rig comparison scene requests Bill's original eight drawings.
var use_frame_sequence := false
var _uses_bill_poses := false
var _uses_spritecast := false
var _awaiting_shot := false
var _fire_frame := ATTACK_FIRE_FRAME
var _base_scale := Vector2.ONE
var _base_position := Vector2.ZERO
## Native distance from the canvas centre down to the visible feet.
var _feet_native := 0.0
var _breath_time := 0.0
var _recoil := 0.0
var _recoil_tween: Tween
var _barrel_tips := {}
var _fallback_sprite: Sprite2D
var _hud: Node
var status_system:
	get:
		return creature.status_system
	set(value):
		creature.status_system = value

# ─── Yin/Yang polarity (Feng Shui Master hero) ────────────────────────────────
## Rules in core/combat/creature.gd; the HUD reads them here.
var current_polarity: String:
	get:
		return creature.current_polarity
var harmony_active: bool:
	get:
		return creature.harmony_active


# ──────────────────────────────────────────────────────────────────────────────


## Sprite folder id for the current run's hero. Falls back to cowboy_bill
## if no hero data is loaded (e.g. battle scene opened standalone in editor).
func _hero_sprite_id() -> String:
	if RunManager.current_hero_data.has("sprite_id"):
		return str(RunManager.current_hero_data["sprite_id"])
	return DEFAULT_HERO_SPRITE_ID


## Modulate tint to apply to the sprite. Hero JSON's `tint` is a hex
## string like "#dd5555" — invalid / missing → white (no tint).
func _hero_tint() -> Color:
	if not RunManager.current_hero_data.has("tint"):
		return Color.WHITE
	var hex := str(RunManager.current_hero_data["tint"])
	if hex == "" or not hex.begins_with("#"):
		return Color.WHITE
	if not Color.html_is_valid(hex):
		return Color.WHITE
	var tint := Color.html(hex)
	# Tint is a colour choice, never a visibility control.  A stale save or a
	# six/eight-digit editor value must not make the static idle pose ghosted.
	tint.a = 1.0
	return tint


## Frame-based heroes may hold the first idle cel. The original Bill sequence
## uses this in the comparison scene. His live rest pose breathes from the soles.
func _should_animate_idle() -> bool:
	if RunManager.current_hero_data.has("animate_idle"):
		return bool(RunManager.current_hero_data["animate_idle"])
	return _hero_sprite_id() != DEFAULT_HERO_SPRITE_ID


static func _new_creature() -> RefCounted:
	var c = CREATURE.player(100, 100)
	for attr in ["strength", "constitution", "intelligence", "luck", "charm"]:
		c.set(attr, 3)
	return c


func _ready() -> void:
	# Tag the player so per-entity combat systems can distinguish the hero from enemies.
	add_to_group("player_entity")
	creature.healed.connect(_on_healed)
	_build_visual()
	if _uses_spritecast:
		creature.block_gained.connect(play_block_pulse.unbind(1))
	else:
		creature.pulse_requested.connect(func(kind: String):
			if kind == "block":
				play_block_pulse()
		)


func _build_visual() -> void:
	if _hero_sprite_id() == DEFAULT_HERO_SPRITE_ID and not use_frame_sequence:
		_build_animated_visual(BILL_FRAMES)
	elif _has_animation_frames():
		_build_animated_visual()
	else:
		_build_fallback_visual()
	CONTACT_SHADOW.new().attach(self, Vector2(0, FOOT_BASELINE_Y), _stance_width())

	_hud = HUD_SCRIPT.new()
	_hud.max_health = max_health
	_hud.current_health = health
	_hud.current_block = block
	_hud.is_player_hud = true
	_hud.position = Vector2(-float(HUD_SCRIPT.HP_SIZE.x) * 0.5, 28)
	_hud.bind(creature)
	add_child(_hud)


## Measure the resting feet once for the contact shadow.
func _stance_width() -> float:
	if _sprite:
		return CONTACT_SHADOW.stance_width(_first_frame_texture(_sprite.sprite_frames), _sprite.scale.x)
	if _fallback_sprite:
		return CONTACT_SHADOW.stance_width(_fallback_sprite.texture, _fallback_sprite.scale.x)
	var sid := _hero_sprite_id()
	var idle := _load_texture(HERO_DIR + "%s/idle/%s_idle_0.png" % [sid, sid])
	if idle == null:
		return TARGET_DISPLAY_HEIGHT * 0.4
	return CONTACT_SHADOW.stance_width(idle, TARGET_DISPLAY_HEIGHT / float(idle.get_height()))


func _has_animation_frames() -> bool:
	var dir = HERO_DIR + _hero_sprite_id() + "/"
	return (
		_asset_exists(dir + "idle/%s_idle_0.png" % _hero_sprite_id())
		or _asset_exists(dir + "attack/%s_attack_0.png" % _hero_sprite_id())
	)


func _build_animated_visual(authored: SpriteFrames = null) -> void:
	_sprite = AnimatedSprite2D.new()
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_sprite.scale = Vector2.ONE
	_sprite.position = Vector2(0, -120)
	_sprite.flip_h = false

	_uses_spritecast = authored != null
	var frames := authored if authored else SpriteFrames.new()
	_sprite.sprite_frames = frames
	if authored:
		_fire_frame = int(authored.get_meta(&"attack_fire_frame"))
	else:
		_add_animation_frames(frames, "idle", _should_animate_idle(), 6.0)
		_add_animation_frames(frames, "attack", false, 18.0)
		_apply_attack_timing(frames)
	_uses_bill_poses = _uses_spritecast or (
		_hero_sprite_id() == DEFAULT_HERO_SPRITE_ID
		and frames.get_frame_count("attack") == BILL_ATTACK_MUZZLES.size()
		and frames.get_frame_texture("attack", ATTACK_FIRE_FRAME).get_size() == Vector2(384, 384)
	)
	_sprite.animation_finished.connect(_on_action_finished)
	if _has_attack_timing():
		_sprite.frame_changed.connect(_on_attack_frame_changed)
	_apply_display_scale(frames)
	_sprite.modulate = _hero_tint()
	COMBAT_FX.add_actor_visual(self, _sprite)
	_show_rest_pose()


func _build_fallback_visual() -> void:
	var sid := _hero_sprite_id()
	# Try hero-specific block sprite first, then fall back to bill's so
	# new heroes without dedicated frames still render something visible.
	var tex_path = HERO_DIR + sid + "/%s_block_0.png" % sid
	if not ResourceLoader.exists(tex_path):
		tex_path = HERO_DIR + DEFAULT_HERO_SPRITE_ID + "/cowboy_bill_block_0.png"
	_fallback_sprite = Sprite2D.new()
	_fallback_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_fallback_sprite.scale = Vector2.ONE
	_fallback_sprite.position = Vector2(0, -96)
	_fallback_sprite.flip_h = true
	if ResourceLoader.exists(tex_path):
		_fallback_sprite.texture = load(tex_path) as Texture2D
		_apply_fallback_display_scale()
	else:
		push_warning("PlayerEntity: missing sprite '%s'" % tex_path)
	_fallback_sprite.modulate = _hero_tint()
	COMBAT_FX.add_actor_visual(self, _fallback_sprite)


func _add_animation_frames(
	frames: SpriteFrames, anim_name: String, loops: bool, speed: float
) -> void:
	frames.add_animation(anim_name)
	frames.set_animation_loop(anim_name, loops)
	frames.set_animation_speed(anim_name, speed)

	# Hero frames live in per-animation subfolders:
	#   heroes/{hero_id}/{anim}/{hero_id}_{anim}_N.png
	var dir = HERO_DIR + _hero_sprite_id() + "/"
	for idx in range(MAX_ANIMATION_FRAMES):
		var path = dir + "%s/%s_%s_%d.png" % [anim_name, _hero_sprite_id(), anim_name, idx]
		if not _asset_exists(path):
			break
		var tex = _load_texture(path)
		if tex:
			frames.add_frame(anim_name, tex)


func _apply_attack_timing(frames: SpriteFrames) -> void:
	if frames.get_frame_count("attack") != ATTACK_FRAME_SECONDS.size():
		return
	frames.set_animation_speed("attack", ATTACK_FPS)
	for idx in range(ATTACK_FRAME_SECONDS.size()):
		var duration := maxf(float(ATTACK_FRAME_SECONDS[idx]) * ATTACK_FPS, 1.0)
		frames.set_frame("attack", idx, frames.get_frame_texture("attack", idx), duration)


func _has_attack_timing() -> bool:
	var frames := _sprite.sprite_frames
	return _uses_spritecast or frames.get_frame_count("attack") == ATTACK_FRAME_SECONDS.size()


func _apply_display_scale(frames: SpriteFrames) -> void:
	var tex := _first_frame_texture(frames)
	if not tex:
		return
	var height := float(tex.get_height())
	if height <= 0.0:
		return
	var display_scale := TARGET_DISPLAY_HEIGHT / height
	_sprite.scale = Vector2(display_scale, display_scale)
	_sprite.position = Vector2(0, _position_for_foot_baseline(tex, display_scale))
	_base_scale = _sprite.scale
	_base_position = _sprite.position
	var image := tex.get_image()
	if image and not image.is_empty():
		var used := image.get_used_rect()
		_feet_native = float(used.position.y + used.size.y) - height * 0.5


func _apply_fallback_display_scale() -> void:
	if not _fallback_sprite.texture:
		return
	var height := float(_fallback_sprite.texture.get_height())
	if height <= 0.0:
		return
	var display_scale := TARGET_DISPLAY_HEIGHT / height
	_fallback_sprite.scale = Vector2(display_scale, display_scale)
	_fallback_sprite.position = Vector2(
		0, _position_for_foot_baseline(_fallback_sprite.texture, display_scale)
	)


func _position_for_foot_baseline(tex: Texture2D, display_scale: float) -> float:
	var image := tex.get_image()
	if image == null or image.is_empty():
		return -TARGET_DISPLAY_HEIGHT * 0.5
	var used := image.get_used_rect()
	if used.size.y <= 0:
		return -TARGET_DISPLAY_HEIGHT * 0.5
	var native_center := float(tex.get_height()) * 0.5
	var visible_bottom := (float(used.position.y + used.size.y) - native_center) * display_scale
	return FOOT_BASELINE_Y - visible_bottom


func _first_frame_texture(frames: SpriteFrames) -> Texture2D:
	if frames.has_animation("idle") and frames.get_frame_count("idle") > 0:
		return frames.get_frame_texture("idle", 0)
	if frames.has_animation("attack") and frames.get_frame_count("attack") > 0:
		return frames.get_frame_texture("attack", 0)
	return null


func _asset_exists(path: String) -> bool:
	if ResourceLoader.exists(path):
		return true
	if path.begins_with("res://"):
		return FileAccess.file_exists(ProjectSettings.globalize_path(path))
	return FileAccess.file_exists(path)


func _load_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D

	var file_path = path
	if path.begins_with("res://"):
		file_path = ProjectSettings.globalize_path(path)

	var image = Image.new()
	if image.load(file_path) == OK:
		return ImageTexture.create_from_image(image)

	push_warning("PlayerEntity: missing frame '%s'" % path)
	return null


func _show_rest_pose() -> void:
	if not _sprite or not is_instance_valid(_sprite):
		return
	var frames = _sprite.sprite_frames
	if frames and frames.has_animation("idle") and frames.get_frame_count("idle") > 0:
		_sprite.play("idle")
		_sprite.frame = 0
		if not _should_animate_idle():
			_sprite.pause()
		return
	if frames and frames.has_animation("attack") and frames.get_frame_count("attack") > 0:
		_sprite.play("attack")
		_sprite.pause()
		_sprite.frame = 0


func play_attack(playback_speed := 1.0) -> void:
	if not _sprite or not is_instance_valid(_sprite):
		return
	var frames = _sprite.sprite_frames
	if not frames or not frames.has_animation("attack") or frames.get_frame_count("attack") == 0:
		return
	_awaiting_shot = _uses_spritecast
	# The non-looping aim track ends at the sighted cel, even if a slow render
	# tick advances several cels before combat has authorised the discharge.
	_sprite.play(&"aim" if _uses_spritecast else &"attack", playback_speed * COMBAT_FX.ATTACK_PLAYBACK_RATE)
	var start := ATTACK_FIRST_FRAME if _has_attack_timing() and not _uses_spritecast else 0
	_sprite.set_frame_and_progress(start, 0.0)


## Return control to the idle animation as the gun reaches its resting position.
func _on_attack_frame_changed() -> void:
	if _sprite.animation != &"attack":
		return
	if _sprite.frame == _sprite.sprite_frames.get_frame_count(&"attack") - 1:
		_show_rest_pose()


func _on_action_finished() -> void:
	if _sprite.animation != &"idle" and not _awaiting_shot:
		_show_rest_pose()


func cancel_attack() -> void:
	if _awaiting_shot:
		_awaiting_shot = false
		_show_rest_pose()


## Synchronise the drawn contact pose with the flash, including delayed shots.
func play_recoil() -> void:
	if is_instance_valid(_sprite) and _has_attack_timing():
		# A play trigger can postpone the shot past the raise. Sample the barrel
		# from the firing pose even then; the slide never dictates its position.
		_awaiting_shot = false
		_sprite.play(&"attack", COMBAT_FX.ATTACK_PLAYBACK_RATE)
		_sprite.set_frame_and_progress(_fire_frame, 0.0)
	if _uses_bill_poses:
		return
	if _recoil_tween and _recoil_tween.is_valid():
		_recoil_tween.kill()
	_recoil_tween = create_tween().set_speed_scale(COMBAT_FX.ATTACK_PLAYBACK_RATE)
	_recoil_tween.tween_property(self, "_recoil", 1.0, RECOIL_OUT_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_recoil_tween.tween_property(self, "_recoil", 0.0, RECOIL_BACK_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	if not _sprite or not is_instance_valid(_sprite) or _base_scale == Vector2.ONE and _base_position == Vector2.ZERO:
		return
	var stretch := 0.0
	if _sprite.animation == "idle" and not _sprite.is_playing():
		_breath_time += delta
		var amplitude := BILL_BREATH_STRETCH if _uses_bill_poses else BREATH_STRETCH
		stretch = amplitude * (0.5 - 0.5 * cos(TAU * _breath_time / BREATH_PERIOD))
	else:
		_breath_time = 0.0
	var scale_y := _base_scale.y * (1.0 + stretch)
	_sprite.scale = Vector2(_base_scale.x, scale_y)
	# Keep the feet planted while the body stretches up from them.
	_sprite.position = Vector2(
		_base_position.x - RECOIL_PIXELS * _recoil,
		_base_position.y - _feet_native * (scale_y - _base_scale.y)
	)


func get_muzzle_global_position() -> Vector2:
	if _uses_spritecast:
		return _spritecast_socket(&"muzzles")
	var tex := _current_sprite_texture()
	if _sprite and is_instance_valid(_sprite) and tex:
		var native_origin := Vector2(tex.get_width(), tex.get_height()) * 0.5
		return _sprite.to_global(_muzzle_anchor_for_texture(tex) - native_origin)
	if _fallback_sprite and is_instance_valid(_fallback_sprite) and _fallback_sprite.texture:
		var native_origin := (
			Vector2(_fallback_sprite.texture.get_width(), _fallback_sprite.texture.get_height())
			* 0.5
		)
		return _fallback_sprite.to_global(
			_muzzle_anchor_for_texture(_fallback_sprite.texture) - native_origin
		)
	return global_position + Vector2(TARGET_DISPLAY_HEIGHT * 0.38, -TARGET_DISPLAY_HEIGHT * 0.41)


func _muzzle_anchor_for_texture(tex: Texture2D) -> Vector2:
	if _uses_bill_poses:
		var frame := _sprite.frame if _sprite.animation == "attack" else 0
		return BILL_ATTACK_MUZZLES[frame]
	if tex == null or tex.get_width() <= 0:
		return MUZZLE_NATIVE_POSITION
	var reference := _muzzle_reference_texture()
	if _sprite and is_instance_valid(_sprite) and reference and tex.get_width() == reference.get_width():
		var tip := _barrel_tip(tex)
		var reference_tip := _barrel_tip(reference)
		if tip != Vector2.INF and reference_tip != Vector2.INF:
			return MUZZLE_NATIVE_POSITION + tip - reference_tip
	# The block fallback is still a 256px frame.  Preserve the authored barrel
	# proportion instead of applying the 384px coordinate literally.
	return MUZZLE_NATIVE_POSITION * (float(tex.get_width()) / 384.0)


func _muzzle_reference_texture() -> Texture2D:
	var frames := _sprite.sprite_frames if _sprite and is_instance_valid(_sprite) else null
	if frames and frames.get_frame_count("attack") > MUZZLE_REFERENCE_FRAME:
		return frames.get_frame_texture("attack", MUZZLE_REFERENCE_FRAME)
	return null


## Unregistered sheets use the furthest opaque pixel in the chest band.
func _barrel_tip(tex: Texture2D) -> Vector2:
	var key := tex.get_rid()
	if _barrel_tips.has(key):
		return _barrel_tips[key]
	var tip := Vector2.INF
	var image := tex.get_image()
	if image and not image.is_empty():
		var top := int(image.get_height() * 0.25)
		var bottom := int(image.get_height() * 0.65)
		for x in range(image.get_width() - 1, -1, -1):
			for y in range(top, bottom):
				if image.get_pixel(x, y).a > 0.5:
					tip = Vector2(x, y)
					break
			if tip != Vector2.INF:
				break
	_barrel_tips[key] = tip
	return tip


func get_hit_global_position() -> Vector2:
	if _uses_spritecast:
		return _spritecast_socket(&"chests")
	var body := get_node_or_null(NodePath(COMBAT_FX.REACTION_NODE)) as Node2D
	return (body if body else self).to_global(Vector2(0, -TARGET_DISPLAY_HEIGHT * 0.44))


func _spritecast_socket(socket: StringName) -> Vector2:
	var poses: Dictionary = BILL_FRAMES.get_meta(socket)
	# Aim references the opening cels of the full attack, including their sockets.
	var clip := &"attack" if _sprite.animation == &"aim" else _sprite.animation
	var point: Vector2 = poses[clip][_sprite.frame]
	return _sprite.to_global(point - _current_sprite_texture().get_size() * 0.5)


func _play_hit_pose() -> void:
	if _uses_spritecast and not _awaiting_shot:
		_sprite.play(&"hit")
		_sprite.set_frame_and_progress(0, 0.0)


## The feedback controller acts on the visible body while the HUD stays steady.
func _visible_sprite() -> Node2D:
	if _current_sprite_texture():
		return _sprite
	if _fallback_sprite and is_instance_valid(_fallback_sprite) and _fallback_sprite.texture:
		return _fallback_sprite
	return null


func _current_sprite_texture() -> Texture2D:
	if not _sprite or not is_instance_valid(_sprite):
		return null
	var frames := _sprite.sprite_frames
	if not frames:
		return null
	var anim := _sprite.animation
	if anim == "" or not frames.has_animation(anim) or frames.get_frame_count(anim) == 0:
		anim = "idle"
	if not frames.has_animation(anim) or frames.get_frame_count(anim) == 0:
		anim = "attack"
	if not frames.has_animation(anim) or frames.get_frame_count(anim) == 0:
		return null
	var frame_idx = clampi(_sprite.frame, 0, frames.get_frame_count(anim) - 1)
	return frames.get_frame_texture(anim, frame_idx)


## Hit feedback for a hit already applied to the creature (`result`:
## core/combat/damage_result.gd): the shared four-tier feedback controller.
func play_hit(result: Object, feedback_tags: Dictionary = {}) -> void:
	var scene := COMBAT_FEEDBACK_CONTROLLER.scene_root_for(self)
	var controller: Node = COMBAT_FEEDBACK_CONTROLLER.ensure(scene)
	if controller == null:
		return
	var profile := str(
		controller.call(
			"profile_for_hit",
			result.hp_lost,
			result.blocked,
			result.killed,
			bool(feedback_tags.get("heavy", false)),
			bool(feedback_tags.get("critical", false))
		)
	)
	if result.blocked > 0 and is_instance_valid(_hud):
		_hud.play_block_impact(result.block_broken, feedback_tags.get("source", "") != "status", result.hp_lost)
	if result.hp_lost > 0:
		_play_hit_audio(profile, feedback_tags)
		_play_hit_pose()
	var reaction_target: Node2D = _visible_sprite()
	if reaction_target == null:
		reaction_target = self
	await controller.call(
		"play_hit", scene, reaction_target, get_hit_global_position(), result.hp_lost, result.blocked, profile, func(): pass,
		str(feedback_tags.get("vfx", "shot")), false, controller.outward_for(scene, self, result, -1.0), self
	)


func _play_hit_audio(profile: String, feedback_tags: Dictionary) -> void:
	if str(feedback_tags.get("source", "")) == "status":
		return
	var pitch := 0.84 if profile in ["heavy", "kill"] else 1.0
	AudioManager.play_sfx("player_hurt", 0.0, pitch, 0.04)


## Red flash on the rendered sprite when hit — mirrors EnemyEntity. Tweens back
## to the hero tint (not pure white) so the character's colour is preserved.
func _hit_flash() -> void:
	var spr: Node2D = _visible_sprite()
	if spr == null or not is_instance_valid(spr):
		return
	var flash := Color(1.7, 0.55, 0.5)
	if Settings.reduce_flash:
		flash = _hero_tint().lerp(flash, 0.35)
	spr.modulate = flash
	var tw := create_tween()
	tw.tween_property(spr, "modulate", _hero_tint(), 0.22).set_trans(Tween.TRANS_QUAD)


func _on_healed(amount: int) -> void:
	var scene := COMBAT_FEEDBACK_CONTROLLER.scene_root_for(self) if is_inside_tree() else null
	if scene:
		DAMAGE_NUMBER.spawn_heal(scene, global_position + Vector2(0, -TARGET_DISPLAY_HEIGHT * 0.5), amount)


## Direct HP loss already applied (cards, events, curses): flash and a floating
## damage number.
func play_hp_loss(amount: int) -> void:
	if amount > 0:
		_play_hit_pose()
	_hit_flash()
	var scene := get_tree().current_scene if is_inside_tree() else null
	if scene:
		var spawn_pos: Vector2 = global_position + Vector2(0, -TARGET_DISPLAY_HEIGHT * 0.5)
		DAMAGE_NUMBER.spawn(scene, spawn_pos, amount)


## Legacy hero sheets use a scale pulse. Bill's shield has its own visual.
var _block_pulse_tween: Tween


func play_block_pulse() -> void:
	if _uses_spritecast:
		_show_block_light()
		return
	if _block_pulse_tween and _block_pulse_tween.is_valid():
		_block_pulse_tween.kill()
	scale = Vector2.ONE
	_block_pulse_tween = create_tween()
	_block_pulse_tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.1)
	_block_pulse_tween.tween_property(self, "scale", Vector2.ONE, 0.1)


func _show_block_light() -> void:
	var previous := get_node_or_null("BlockGain")
	if previous:
		remove_child(previous)
		previous.queue_free()
	var light := Sprite2D.new()
	light.name = "BlockGain"
	light.texture = BLOCK_GAIN_SHEET
	light.hframes = 6
	light.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	# The sheet has clear padding. Its painted peak spans Bill from brim to boot tops.
	light.scale = Vector2.ONE * (TARGET_DISPLAY_HEIGHT * 1.10 / BLOCK_GAIN_SHEET.get_height())
	light.position = to_local(get_hit_global_position()) + Vector2(0, -15)
	light.z_index = 2
	light.modulate.a = 0.54 if Settings.reduce_flash else 0.94
	add_child(light)
	var tween := light.create_tween()
	tween.tween_method(func(cel: float):
		light.frame = mini(floori(cel), light.hframes - 1)
	, 0.0, float(light.hframes), 0.36)
	tween.tween_callback(light.queue_free)


func _refresh_hud() -> void:
	if _hud and is_instance_valid(_hud):
		_hud.update_stats(health, max_health, block)


func get_status_stacks(status_name: String) -> int:
	return creature.get_status_stacks(status_name)

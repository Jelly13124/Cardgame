extends Node2D

## Isolated comparison. The left side runs the live enemy's rig and attack clock.
const ENEMY_RIG = preload("uid://bqjtf7p8n6hga")  # res://ui/battle/enemy_rig.gd
const SHADOW = preload("uid://c7ej2f8wl1jkk")  # res://ui/battle/contact_shadow.gd
const BATTLE = preload("uid://cf56ce8uvkmha")  # res://ui/battle/battle_screen.gd
const FIELD = preload("uid://drhxhy60vq5p7")  # res://battle_scene/assets/images/backgrounds/wasteland_battlefield_act1_v1.png
const ORIGINAL = preload("uid://qieks28wm0x7")  # res://battle_scene/assets/images/enemies/siege_breaker/attack/siege_breaker_attack_0.png
const FRAMES = preload("uid://bv4nfg38tcxyu")  # res://tests/fixtures/siege_breaker_threejs/attack.tres
const FONT = preload("uid://bme76c80tbcw")  # res://assets/fonts/NotoSansCJKsc-Regular.otf
const RIG_DATA := "res://battle_scene/assets/images/enemies/siege_breaker/rig.json"
const SHOT_INTERVAL := 1.85
const FIRST_SHOT := 0.95
const ACTOR_SCALE := 1.45
const FEET := Vector2(232, 376)
const LABEL_COLOR := Color("#fbefdd")
const QUIET_COLOR := Color("#d8c9b7")
const CONTACT_COLOR := Color("#ffce75")

var _rig := ENEMY_RIG.new()
var _sprite := AnimatedSprite2D.new()
var _until_shot := FIRST_SHOT
var _frame_starts := PackedFloat64Array()
var _shots := 0


func _ready() -> void:
	# Sample the same post-animation pose that the renderer will show this frame.
	process_priority = 5
	var background := Sprite2D.new()
	background.texture = FIELD
	background.centered = false
	background.z_index = -5
	var shader := Shader.new()
	shader.code = BATTLE.BACKDROP_VEIL_SHADER
	var veil := ShaderMaterial.new()
	veil.shader = shader
	veil.set_shader_parameter("saturation", BATTLE.BACKDROP_SATURATION)
	veil.set_shader_parameter("value", BATTLE.BACKDROP_VALUE)
	background.material = veil
	add_child(background)
	var left := _place_actor(Vector2(555, 795))
	left.add_child(_rig)
	_rig.build(ORIGINAL, JSON.parse_string(FileAccess.get_file_as_string(RIG_DATA)), null)
	_rig.attack_contact.connect(_on_contact)

	var right := _place_actor(Vector2(1450, 795))
	right.add_child(_sprite)
	_sprite.centered = false
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_sprite.sprite_frames = FRAMES
	_sprite.animation = &"attack"
	var elapsed := 0.0
	for frame_index in FRAMES.get_frame_count(&"attack"):
		_frame_starts.append(elapsed)
		elapsed += FRAMES.get_frame_duration(&"attack", frame_index) / FRAMES.get_animation_speed(&"attack")
	assert(_frame_starts.size() == 8)
	assert(is_equal_approx(elapsed, ENEMY_RIG.ATTACK_LENGTH))
	assert(is_equal_approx(_frame_starts[4], ENEMY_RIG.CONTACT_TIME))


func _place_actor(feet_on_field: Vector2) -> Node2D:
	var actor := Node2D.new()
	actor.position = feet_on_field - FEET * ACTOR_SCALE
	actor.scale = Vector2.ONE * ACTOR_SCALE
	add_child(actor)
	var shadow := SHADOW.new()
	shadow.attach(actor, FEET, SHADOW.stance_width(ORIGINAL, 1.0))
	return actor


func _process(delta: float) -> void:
	_until_shot -= delta
	if _until_shot <= 0.00001:
		_until_shot += SHOT_INTERVAL
		_rig.play("attack")
	_sync_sequence()
	queue_redraw()


func _sync_sequence() -> void:
	var cel := 0
	if _rig.action == "attack":
		for index in range(1, _frame_starts.size()):
			if _rig._elapsed + 0.000001 < _frame_starts[index]:
				break
			cel = index
	_sprite.frame = cel


func _on_contact() -> void:
	_sync_sequence()
	_shots += 1
	print("Siege A/B contact %d: t=%.3f cel=%d" % [_shots, _rig._elapsed, _sprite.frame + 1])
	AudioManager.play_sfx("gun_fire", -6.0, 0.86, 0.0)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1920, 136), Color("#292322"))
	draw_string(FONT, Vector2(82, 90), "破城炮手   /   攻击动作对比", HORIZONTAL_ALIGNMENT_LEFT, -1, 51, LABEL_COLOR)
	draw_string(FONT, Vector2(1275, 86), "原速  1×", HORIZONTAL_ALIGNMENT_RIGHT, 555, 36, LABEL_COLOR)
	draw_string(FONT, Vector2(225, 241), "原版  ·  骨骼动画", HORIZONTAL_ALIGNMENT_CENTER, 560, 40, LABEL_COLOR)
	draw_string(FONT, Vector2(1119, 241), "Three.js  ·  八帧序列", HORIZONTAL_ALIGNMENT_CENTER, 560, 40, LABEL_COLOR)

	var left := 320.0
	var right := 1610.0
	var y := 986.0
	var progress := 0.0
	if _rig.action == "attack":
		progress = _rig._elapsed / ENEMY_RIG.ATTACK_LENGTH
	var current := lerpf(left, right, progress)
	var contact := lerpf(left, right, ENEMY_RIG.CONTACT_TIME / ENEMY_RIG.ATTACK_LENGTH)
	draw_string(FONT, Vector2(85, y + 11), "动作时间", HORIZONTAL_ALIGNMENT_LEFT, -1, 31, QUIET_COLOR)
	draw_line(Vector2(left, y), Vector2(right, y), Color("#826e60"), 3.0)
	draw_line(Vector2(left, y), Vector2(current, y), Color("#eccf9c"), 4.0)
	draw_line(Vector2(contact, y - 11), Vector2(contact, y + 12), CONTACT_COLOR, 3.0)
	draw_circle(Vector2(current, y), 7.0, LABEL_COLOR)
	draw_string(FONT, Vector2(contact - 128, y - 26), "开火  0.36 s", HORIZONTAL_ALIGNMENT_CENTER, 256, 28, CONTACT_COLOR)
	draw_string(FONT, Vector2(right + 26, y + 10), "0.66 s", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, QUIET_COLOR)

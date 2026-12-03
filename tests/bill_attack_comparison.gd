extends Node2D

## Play this scene to compare both native actors on the battle shot clock.
const PLAYER_VIEW = preload("uid://dky1c70n7vcfn")  # res://ui/battle/player_view.gd
const HERO_RIG = preload("uid://vp35rja7gdb2")  # res://ui/battle/hero_rig.gd
const GUNSHOT_FX = preload("uid://dtbv0rkg6jr40")  # res://ui/battle/gunshot_fx.gd
const FIELD := preload("uid://drhxhy60vq5p7")  # res://battle_scene/assets/images/backgrounds/wasteland_battlefield_act1_v1.png
const FONT := preload("uid://bme76c80tbcw")  # res://assets/fonts/NotoSansCJKsc-Regular.otf
const MANIFEST := "res://battle_scene/assets/images/heroes/cowboy_bill/rig/rig_parts.json"
const TAKE_SECONDS := 1.30
const LEAD_SECONDS := 0.35
const SPEEDS := [1.0, 1.0, 0.5, 0.5]
const ACTOR_HEIGHT := 525.0
const FLOOR_Y := 844.0
const PAPER := Color("#f4ebdc")
const MINT := Color("#a8d9c3")
const MUTED := Color("#b0c0bd")

## Use the combat player's sprite builder, attack timing, recoil and idle breath.
## Pin Bill's identity for the comparison even if another employee is selected.
class SequenceBill extends PLAYER_VIEW:
	func _hero_sprite_id() -> String:
		return DEFAULT_HERO_SPRITE_ID

	func _should_animate_idle() -> bool:
		return false

	func _hero_tint() -> Color:
		return Color.WHITE

	func _build_visual() -> void:
		use_frame_sequence = true
		super()
		_hud.hide()

	func place_on(mark: Vector2, height: float) -> void:
		var texture := _sprite.sprite_frames.get_frame_texture("idle", 0)
		var bounds := texture.get_image().get_used_rect()
		scale = Vector2.ONE * height / (bounds.size.y * _sprite.scale.y)
		var soles := Vector2(175.0, bounds.end.y) - texture.get_size() * 0.5
		global_position += mark - _sprite.to_global(soles)

var _sequence := SequenceBill.new()
var _rig := HERO_RIG.new()
var _take := 0
var _elapsed := 0.0
var _started := false
var _prior_speed := 1.0


func _ready() -> void:
	_prior_speed = Engine.time_scale
	Engine.time_scale = SPEEDS[0]
	add_child(_sequence)
	_sequence.place_on(Vector2(423, FLOOR_Y), ACTOR_HEIGHT)
	add_child(_rig)
	_rig.muzzle_flash_texture = GUNSHOT_FX.MUZZLE_FLASH_TEX
	_rig.build(MANIFEST)
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	_rig.scale = Vector2.ONE * ACTOR_HEIGHT / float(manifest["rest_height"])
	_rig.position = Vector2(1351, FLOOR_Y)
	_rig.fired.connect(_on_shot)


func _exit_tree() -> void:
	Engine.time_scale = _prior_speed


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed + 0.00001 >= TAKE_SECONDS:
		_elapsed = maxf(0.0, _elapsed - TAKE_SECONDS)
		_take = (_take + 1) % SPEEDS.size()
		Engine.time_scale = SPEEDS[_take]
		_started = false
	if not _started and _elapsed + 0.00001 >= LEAD_SECONDS:
		_started = true
		_sequence.play_attack()
		_rig.play(HERO_RIG.ATTACK)
	queue_redraw()


func _on_shot() -> void:
	_sequence.play_recoil()
	var spark := Sprite2D.new()
	spark.texture = GUNSHOT_FX.MUZZLE_FLASH_TEX
	spark.position = _sequence.get_muzzle_global_position()
	spark.scale = _rig.get_muzzle_global_transform().get_scale()
	spark.offset = HERO_RIG.FLASH_IMAGE_OFFSET
	spark.z_index = 100
	add_child(spark)
	var fade := spark.create_tween()
	fade.tween_property(spark, "modulate:a", 0.0, GUNSHOT_FX.PLAYER_GUNSHOT_FLASH_SECONDS)
	fade.tween_callback(spark.queue_free)
	AudioManager.play_sfx("gun_fire", -7.0, 1.0, 0.0)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color("#202b2e"))
	draw_string(FONT, Vector2(50, 96), "比尔  /  射击动作对比", HORIZONTAL_ALIGNMENT_LEFT, -1, 51, PAPER)
	var speed_text := "原速   1×" if SPEEDS[_take] == 1.0 else "半速   0.5×"
	draw_string(FONT, Vector2(1460, 91), speed_text, HORIZONTAL_ALIGNMENT_RIGHT, 407, 37, MINT)
	for i in 2:
		var x := 48.0 + i * 928.0
		draw_texture_rect_region(FIELD, Rect2(x, 154, 896, 735), Rect2(280, 50, 1248, 1024))
		var title := "原版  ·  八帧序列" if i == 0 else "新版  ·  骨骼动画"
		draw_string(FONT, Vector2(x + 29, 218), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, PAPER)
		draw_line(Vector2(x + 260, FLOOR_Y + 2), Vector2(x + 535, FLOOR_Y + 2), Color("#88756b"), 1.0)
	var left := 279.0
	var right := 1670.0
	var y := 984.0
	var duration := HERO_RIG.ATTACK_LENGTH
	var progress := clampf((_elapsed - LEAD_SECONDS) / duration, 0.0, 1.0)
	var x := lerpf(left, right, progress)
	var fire_x := lerpf(left, right, HERO_RIG.ATTACK_FIRE / duration)
	draw_string(FONT, Vector2(51, y + 9), "动作进度", HORIZONTAL_ALIGNMENT_LEFT, -1, 29, MUTED)
	draw_line(Vector2(left, y), Vector2(right, y), Color("#53615f"), 4.0)
	draw_line(Vector2(left, y), Vector2(x, y), MINT, 4.0)
	draw_line(Vector2(fire_x, y - 16), Vector2(fire_x, y + 15), Color("#f3c36b"), 3.0)
	draw_circle(Vector2(x, y), 7.0, MINT)
	draw_string(FONT, Vector2(fire_x - 85, y - 24), "开火  %.2f s" % HERO_RIG.ATTACK_FIRE, HORIZONTAL_ALIGNMENT_CENTER, 170, 25, Color("#f3c36b"))
	draw_string(FONT, Vector2(right + 30, y + 9), "%.2f s" % duration, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, MUTED)

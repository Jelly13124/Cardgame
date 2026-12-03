extends RefCounted

## A one-shot effect pinned to the contact point. A shield catches every kind
## of attack and Bill's laser adds its reflected sliver to the same burst.

const KIND_SHOT := "shot"
const KIND_BLAST := "blast"
const KIND_SHOCK := "shock"
const KIND_BLUNT := "blunt"
const KIND_LASER := "laser_contact"
const KIND_DEFLECTION := "laser_deflection"
const KIND_BLOCK := "block"

const BLOCK_SPARK = preload("uid://bkffolq4t8qds")  # res://ui/battle/block_spark.tscn
const LASER_SHEET := preload("uid://cs02hojfrmxlk")  # res://battle_scene/assets/images/fx/gunshot/laser_sparks.png
## Instant catch, longer split and travel, then two cooling cels.
const LASER_CEL_SECONDS := [0.020, 0.033, 0.034, 0.032, 0.027]

const INK := Color("#1f1610")
const OUTLINE_WIDTH := 4.0
## Outer radius of a plain shot at emphasis 1.
const BASE_RADIUS := 46.0
const POP_SECONDS := 0.06
const HOLD_SECONDS := 0.06
const FADE_SECONDS := 0.14


## The surface can change pose while the outer battle container is shaking.
## RemoteTransform propagates the latter in the same transform update, including
## tweens that run after _process. The effect retains its screen-space size.
class SurfacePin extends RemoteTransform2D:
	var actor: Node2D

	func _process(_delta: float) -> void:
		global_position = actor.get_hit_global_position()


static func follow_surface(effect: Node2D, actor: Node2D, visual: Node2D) -> void:
	if effect == null or not is_instance_valid(actor) or not is_instance_valid(visual):
		return
	var pin := SurfacePin.new()
	pin.actor = actor
	pin.update_rotation = false
	pin.update_scale = false
	visual.add_child(pin)
	pin.global_position = effect.global_position
	pin.remote_path = pin.get_path_to(effect)
	effect.tree_exiting.connect(pin.queue_free, CONNECT_ONE_SHOT)

## Per kind: spike count, size multiplier, speed marks, star fill, accent fill.
const KINDS := {
	KIND_SHOT: {
		"spikes": 8, "size": 1.0, "marks": 3,
		"fill": Color("#ffe7a3"), "accent": Color("#f08a2c"),
	},
	KIND_BLAST: {
		"spikes": 11, "size": 1.3, "marks": 5,
		"fill": Color("#ffc163"), "accent": Color("#e2512a"),
	},
	KIND_SHOCK: {
		"spikes": 7, "size": 0.95, "marks": 4,
		"fill": Color("#c9f4ff"), "accent": Color("#3fa9f5"),
	},
	KIND_BLUNT: {
		"spikes": 6, "size": 1.15, "marks": 3,
		"fill": Color("#f6ead0"), "accent": Color("#d9a05b"),
	},
}


## Returns the effect node. Its parent layer identifies the kind for overlapping hits.
static func spawn(scene_root: Node, world_pos: Vector2, kind: String, emphasis := 1.0) -> Node2D:
	if not is_instance_valid(scene_root) or scene_root.get_tree() == null:
		return null
	var shield_contact := kind == KIND_BLOCK or kind == KIND_DEFLECTION
	var resolved := kind if shield_contact or kind == KIND_LASER or KINDS.has(kind) else KIND_SHOT
	var size_scale := sqrt(maxf(emphasis, 0.1))

	var layer := CanvasLayer.new()
	layer.name = "CombatHitSpark_%s" % resolved
	layer.layer = 50
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	scene_root.add_child(layer, true)  # readable names keep the kind when bursts overlap
	if shield_contact:
		return _add_block_spark(layer, world_pos, size_scale, resolved == KIND_DEFLECTION)
	if resolved == KIND_LASER:
		var laser := _add_laser_cels(layer, world_pos, size_scale, false)
		laser.tree_exiting.connect(layer.queue_free, CONNECT_ONE_SHOT)
		return laser

	var settings: Dictionary = KINDS[resolved]
	var radius := BASE_RADIUS * float(settings["size"]) * size_scale
	var star := Node2D.new()
	star.name = "Star"
	star.position = world_pos
	star.rotation = randf() * TAU
	if Settings.reduce_flash:
		star.modulate.a = 0.55
	star.set_meta("radius", radius)
	layer.add_child(star)
	var spikes := int(settings["spikes"])
	_add_star(star, "Fill", spikes, radius, settings["fill"])
	_add_star(star, "Accent", spikes, radius * 0.48, settings["accent"])
	_add_marks(star, int(settings["marks"]), radius)

	star.scale = Vector2.ONE * 0.4
	var tween := star.create_tween()
	tween.tween_property(star, "scale", Vector2.ONE, POP_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_interval(HOLD_SECONDS)
	tween.set_parallel(true)
	tween.tween_property(star, "scale", Vector2.ONE * 1.12, FADE_SECONDS)
	tween.tween_property(star, "modulate:a", 0.0, FADE_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# Game time, so a hitstop holds the star frozen with everything else.
	scene_root.get_tree().create_timer(POP_SECONDS + HOLD_SECONDS + FADE_SECONDS + 0.05).timeout.connect(layer.queue_free)
	return star


static func _add_block_spark(layer: CanvasLayer, contact: Vector2, size_scale: float, deflected: bool) -> Node2D:
	var burst := BLOCK_SPARK.instantiate() as Node2D
	burst.position = contact
	burst.scale = Vector2.ONE * size_scale
	if Settings.reduce_flash:
		burst.modulate.a = 0.55
		burst.get_node("Flash").hide()
	layer.add_child(burst)
	var tail := 0.0
	for emitter: GPUParticles2D in burst.get_children():
		emitter.restart()
		tail = maxf(tail, emitter.lifetime)
	if deflected:
		_add_laser_cels(burst, Vector2.ZERO, 1.0, true)
	# A scene-bound clock also retires offscreen bursts when GPU simulation is culled.
	var cleanup := burst.create_tween()
	cleanup.tween_interval(tail + 0.05)
	cleanup.tween_callback(layer.queue_free)
	return burst


static func _add_laser_cels(parent: Node, contact: Vector2, size_scale: float, deflected: bool) -> Sprite2D:
	var spark := Sprite2D.new()
	spark.name = "LaserSpark"
	spark.texture = LASER_SHEET
	spark.hframes = LASER_CEL_SECONDS.size()
	spark.vframes = 2
	var first := spark.hframes if deflected else 0
	spark.frame = first
	spark.position = contact
	spark.scale = Vector2.ONE * size_scale
	# Sparks peel back towards Bill, with a small variation along the surface.
	spark.rotation = randf_range(-0.04, 0.04)
	spark.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if Settings.reduce_flash and not deflected:
		spark.modulate.a = 0.55
	parent.add_child(spark)
	var tween := spark.create_tween()
	for cel in LASER_CEL_SECONDS.size():
		tween.tween_callback(spark.set_frame.bind(first + cel))
		tween.tween_interval(LASER_CEL_SECONDS[cel])
	tween.tween_callback(spark.queue_free)
	return spark


## The star's points: outer tips of slightly uneven length between inner notches.
static func star_points(spikes: int, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in spikes * 2:
		var angle := TAU * float(i) / float(spikes * 2)
		var r := radius * 0.46
		if i % 2 == 0:
			r = radius * (0.86 + 0.14 * float((i * 7) % 5) / 4.0)
		points.append(Vector2.from_angle(angle) * r)
	return points


static func _add_star(parent: Node2D, part_name: String, spikes: int, radius: float, fill: Color) -> void:
	var points := star_points(spikes, radius)
	var poly := Polygon2D.new()
	poly.name = part_name
	poly.polygon = points
	poly.color = fill
	parent.add_child(poly)
	var outline := Line2D.new()
	outline.name = part_name + "Outline"
	outline.points = points
	outline.closed = true
	outline.width = OUTLINE_WIDTH if part_name == "Fill" else OUTLINE_WIDTH * 0.6
	outline.default_color = INK
	outline.joint_mode = Line2D.LINE_JOINT_ROUND
	outline.antialiased = true
	parent.add_child(outline)


## A few short ink dashes just outside the star, spaced around it.
static func _add_marks(parent: Node2D, count: int, radius: float) -> void:
	for i in count:
		var angle := TAU * (float(i) + 0.5) / float(count)
		var dir := Vector2.from_angle(angle)
		var mark := Line2D.new()
		mark.name = "Mark%d" % i
		mark.points = PackedVector2Array([dir * radius * 1.18, dir * radius * 1.5])
		mark.width = OUTLINE_WIDTH
		mark.default_color = INK
		mark.begin_cap_mode = Line2D.LINE_CAP_ROUND
		mark.end_cap_mode = Line2D.LINE_CAP_ROUND
		mark.antialiased = true
		parent.add_child(mark)

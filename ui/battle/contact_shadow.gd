extends Node2D

## The contact shadow a creature stands on (docs/art-style-reference.md,
## "Grounding and focus", owner 2026-12-02): one flat dark ellipse under the
## feet, about as wide as the stance and a quarter as tall, with one softer
## rim. The runtime draws it, so sprite frames stay transparent. The actor adds
## it as its first child so it is drawn behind the body.

const HEIGHT_RATIO := 0.24
## Share of the figure, from the soles up, measured for the stance width.
const FEET_BAND := 0.1
## The shadow reaches a little past the outer boots.
const STANCE_PADDING := 1.15
const MIN_WIDTH := 48.0
const RIM_GROWTH := 1.12
const RIM_ALPHA := 0.45
const SEGMENTS := 40

var color := Color(0.07, 0.06, 0.05, 0.34)
var width := MIN_WIDTH
var height := MIN_WIDTH * HEIGHT_RATIO


## Put this shadow under `actor`, centred on `feet` (actor-local), `display_width` wide.
func attach(actor: Node2D, feet: Vector2, display_width: float) -> void:
	name = "ContactShadow"
	position = feet
	set_width(display_width)
	actor.add_child(self)
	actor.move_child(self, 0)


## Width of the opaque pixels in the bottom band of `texture`, times `display_scale`.
static func stance_width(texture: Texture2D, display_scale: float) -> float:
	if texture == null:
		return MIN_WIDTH
	var image := texture.get_image()
	if image == null or image.is_empty():
		return MIN_WIDTH
	if image.is_compressed():
		image.decompress()
	var used := image.get_used_rect()
	if used.size.y <= 0:
		return MIN_WIDTH
	var band := maxi(2, int(float(used.size.y) * FEET_BAND))
	var left := used.end.x
	var right := used.position.x
	for y in range(used.end.y - band, used.end.y):
		for x in range(used.position.x, used.end.x):
			if image.get_pixel(x, y).a >= 0.5:
				left = mini(left, x)
				right = maxi(right, x + 1)
	if right <= left:
		return MIN_WIDTH
	return float(right - left) * display_scale * STANCE_PADDING


## Offset from the canvas bottom up to the lowest opaque pixel of `texture`,
## times `display_scale` (zero or negative): frames often leave padding under the soles.
static func sole_offset(texture: Texture2D, display_scale: float) -> float:
	if texture == null:
		return 0.0
	var image := texture.get_image()
	if image == null or image.is_empty():
		return 0.0
	var used := image.get_used_rect()
	if used.size.y <= 0:
		return 0.0
	return -float(image.get_height() - used.end.y) * display_scale


func set_width(value: float) -> void:
	width = maxf(value, MIN_WIDTH)
	height = width * HEIGHT_RATIO
	queue_redraw()


## The actor is leaving (an enemy's death): stay on the floor under `host`
## while the body dissolves, fade out over `seconds`, then free.
func leave_behind(host: Node, seconds: float) -> void:
	if host == null:
		queue_free()
		return
	var spot := global_transform
	get_parent().remove_child(self)
	host.add_child(self)
	global_transform = spot
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, seconds).set_ease(Tween.EASE_IN)
	tween.tween_callback(queue_free)


func _draw() -> void:
	var rim := color
	rim.a *= RIM_ALPHA
	draw_colored_polygon(_ellipse(width * 0.5 * RIM_GROWTH, height * 0.5 * RIM_GROWTH), rim)
	draw_colored_polygon(_ellipse(width * 0.5, height * 0.5), color)


func _ellipse(rx: float, ry: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in SEGMENTS:
		var a := TAU * float(i) / float(SEGMENTS)
		points.append(Vector2(cos(a) * rx, sin(a) * ry))
	return points

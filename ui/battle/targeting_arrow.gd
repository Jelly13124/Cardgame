extends Node2D

## The card and cursor are the two live ends of the aim curve. Individual
## painted sections leave the battlefield visible between them.
const TOOL_Z := 400
const SEGMENT_COUNT := 19
const ENEMY_COLOR := Color("#e61e1b")
const IDLE_COLOR := Color.WHITE
const HEAD_IDLE_SCALE := 0.95
const HEAD_HOVER_SCALE := 1.05

# Original right-facing silhouettes. The head's leading point is its hotspot.
static var _segment_body := PackedVector2Array([
	Vector2(58, 0), Vector2(28, -29), Vector2(-6, -46), Vector2(-45, -43),
	Vector2(-34, -13), Vector2(-42, 1), Vector2(-35, 14), Vector2(-44, 43),
	Vector2(-7, 45), Vector2(28, 27),
])
static var _segment_light := PackedVector2Array([
	Vector2(52, 0), Vector2(25, -24), Vector2(-7, -40), Vector2(-35, -38),
	Vector2(-13, -20), Vector2(6, -9),
])
static var _head_body := PackedVector2Array([
	Vector2.ZERO, Vector2(-9, -5), Vector2(-105, -48), Vector2(-119, -49),
	Vector2(-100, -9), Vector2(-98, 0), Vector2(-100, 9), Vector2(-119, 49),
	Vector2(-106, 47), Vector2(-9, 5),
])
static var _head_light := PackedVector2Array([
	Vector2(-8, -1), Vector2(-106, -42), Vector2(-95, -28), Vector2(-69, -15),
])
const INK := Color("#25242b")
const FACE := Color("#b5b5b7")
const LIGHT := Color("#dedcda")

var focus_target: Node2D
var pointer_position := Vector2.INF
var origin := Vector2.ZERO
var is_active := false
var target_is_valid := false
var cursor_hidden := false

var _source_card: WeakRef
var _focus_position := Vector2.INF
var _segments := PackedVector2Array()
var _segment_angles := PackedFloat32Array()
var _head_position := Vector2.ZERO
var _head_angle := 0.0
var _head_scale := HEAD_IDLE_SCALE
var _span_scale := 1.0
var _head_tween: Tween


func _ready() -> void:
	z_as_relative = false
	_segments.resize(SEGMENT_COUNT)
	_segment_angles.resize(SEGMENT_COUNT)
	hide()
	set_process(false)


func _exit_tree() -> void:
	_restore_cursor()


func start_from_card(card: Control, pointer := Vector2.INF) -> void:
	start(card.get_global_transform() * (card.size * 0.5))
	# The hand raises its picked-up card above ordinary battle effects.
	z_index = card.z_index + 1
	_source_card = weakref(card)
	pointer_position = pointer
	if pointer_position.is_finite():
		_update_curve(pointer_position)


## Tools aim from a fixed icon. Cards use start_from_card so their origin
## follows the actual fan-to-aim movement, including rotation and scale.
func start(from_position: Vector2) -> void:
	z_index = TOOL_Z
	_source_card = null
	pointer_position = Vector2.INF
	_focus_position = Vector2.INF
	origin = from_position
	is_active = true
	target_is_valid = false
	if _head_tween:
		_head_tween.kill()
	_head_scale = HEAD_IDLE_SCALE
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	cursor_hidden = true
	show()
	set_process(true)
	_update_curve(get_global_mouse_position())


func stop() -> void:
	is_active = false
	target_is_valid = false
	_source_card = null
	pointer_position = Vector2.INF
	focus_target = null
	if _head_tween:
		_head_tween.kill()
	_head_scale = HEAD_IDLE_SCALE
	hide()
	set_process(false)
	_restore_cursor()


func set_target_valid(value: bool) -> void:
	if target_is_valid == value:
		return
	target_is_valid = value
	if _head_tween:
		_head_tween.kill()
	if value and is_inside_tree():
		_head_tween = create_tween()
		_head_tween.tween_method(_set_head_scale, _head_scale, HEAD_HOVER_SCALE, 1.0).set_ease(
			Tween.EASE_OUT
		).set_trans(Tween.TRANS_ELASTIC)
	else:
		_head_scale = HEAD_HOVER_SCALE if value else HEAD_IDLE_SCALE
	queue_redraw()


func current_color() -> Color:
	return ENEMY_COLOR if target_is_valid else IDLE_COLOR


func segment_positions() -> PackedVector2Array:
	return _segments


func head_position() -> Vector2:
	return _head_position


func head_scale() -> float:
	return _head_scale


func _process(delta: float) -> void:
	if not is_active:
		return
	if _source_card != null:
		var card := _source_card.get_ref() as Control
		if not is_instance_valid(card) or not card.is_inside_tree():
			stop()
			return
		origin = card.get_global_transform() * (card.size * 0.5)
	var aim := pointer_position if pointer_position.is_finite() else get_global_mouse_position()
	if is_instance_valid(focus_target):
		var focused: Vector2 = focus_target.get_targeting_rect().get_center()
		if _focus_position == Vector2.INF:
			_focus_position = origin
		_focus_position = _focus_position.lerp(focused, 1.0 - exp(-14.0 * delta))
		aim = _focus_position
	else:
		_focus_position = Vector2.INF
	_update_curve(aim)


func _update_curve(target: Vector2) -> void:
	_head_position = target
	_span_scale = minf(1.0, origin.distance_to(target) / 200.0)
	var heading := origin.direction_to(target)
	var control := origin
	# The reference places the bend relative to the back of its rotating head.
	# Resolve that heading here to avoid a one-frame wobble on quick turns.
	for _pass in 3:
		var head_center := target - heading * (88.0 * _span_scale)
		control.x = origin.x - (head_center.x - origin.x) * 0.25
		if origin.y > get_viewport_rect().size.y * 0.5:
			control.y = head_center.y + (head_center.y - origin.y) * 0.5
		else:
			control.y = lerpf(origin.y, head_center.y, 0.75)
		heading = control.direction_to(target)
	_head_angle = heading.angle()
	var end := target - heading * (40.0 * _span_scale)
	for i in SEGMENT_COUNT:
		var t := float(i) / 20.0
		_segments[i] = origin.lerp(control, t).lerp(control.lerp(end, t), t)
		if i > 0:
			_segment_angles[i] = (_segments[i] - _segments[i - 1]).angle()
	_segment_angles[0] = _segment_angles[1]
	queue_redraw()


func _draw() -> void:
	if not is_active or _span_scale <= 0.001:
		return
	var tint := current_color()
	for i in SEGMENT_COUNT:
		var width := lerpf(0.28, 0.42, i * 2.0 / SEGMENT_COUNT) * _span_scale
		draw_set_transform(to_local(_segments[i]), _segment_angles[i], Vector2.ONE * width)
		_draw_section(_segment_body, _segment_light, tint)
	draw_set_transform(to_local(_head_position), _head_angle, Vector2.ONE * _head_scale * _span_scale)
	_draw_section(_head_body, _head_light, tint)


func _draw_section(body: PackedVector2Array, facet: PackedVector2Array, tint: Color) -> void:
	draw_colored_polygon(body, FACE * tint)
	draw_colored_polygon(facet, LIGHT * tint)
	draw_polyline(body, INK * tint, 4.0, true)
	draw_line(body[-1], body[0], INK * tint, 4.0, true)


func _set_head_scale(value: float) -> void:
	_head_scale = value
	queue_redraw()


func _restore_cursor() -> void:
	if cursor_hidden:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		cursor_hidden = false

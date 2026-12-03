extends Node2D

## The roster painting is a single skinned surface. Each artist-placed pin gives
## its nearest joints influence over the ink around it. Both boots are bound to
## the stationary base. Sockets use the same weights as the visible surface.
signal attack_contact
signal attack_finished

const COMBAT_FX = preload("uid://dx2h4lk8uoasg")  # res://ui/battle/combat_fx.gd
const CONTACT_TIME := 0.22
const ATTACK_LENGTH := 0.40

var action := "idle"
var _contact_sent := true
var _skeleton := Skeleton2D.new()
var _skin := Polygon2D.new()
var _bones: Array[Bone2D] = []
var _pivots := PackedVector2Array()
var _pins: Array[PackedVector2Array] = []
var _poses := {}
var _current := PackedVector3Array()
var _start := PackedVector3Array()
var _elapsed := 0.0
var _breath := 0.0
var _plant := Vector2.ZERO
var _contact := Vector2.ZERO
var _contact_weights := PackedFloat32Array()
var _weights: Array[PackedFloat32Array] = []
var _reaction: PackedVector3Array
var _reaction_time := 0.0
var _phase_progress := -1.0


func build(texture: Texture2D, data: Dictionary, contact_material: ShaderMaterial) -> void:
	name = "EnemyRig"
	_skeleton.name = "Skeleton"
	add_child(_skeleton)
	var named := {}
	for entry: Dictionary in data.bones:
		var bone := Bone2D.new()
		bone.name = entry.name
		bone.set_autocalculate_length_and_angle(false)
		var pivot := _point(entry.pivot)
		var parent: Bone2D = named.get(entry.get("parent", ""))
		var origin := pivot
		if parent:
			origin -= _pivots[_bones.find(parent)]
			parent.add_child(bone)
		else:
			_skeleton.add_child(bone)
		bone.rest = Transform2D(0.0, origin)
		bone.transform = bone.rest
		var pins := PackedVector2Array()
		for point in entry.get("pins", []):
			pins.append(_point(point))
		_pins.append(pins)
		_pivots.append(pivot)
		_bones.append(bone)
		named[entry.name] = bone
		_current.append(Vector3.ZERO)
		_start.append(Vector3.ZERO)
	_plant = _point(data.plant)
	_contact = _point(data.contact)
	_contact_weights = _weights_at(_contact)
	for key in data.poses:
		var channels := PackedVector3Array()
		for bone in _bones:
			var value: Variant = data.poses[key].get(str(bone.name), 0.0)
			if value is Array:
				channels.append(Vector3(float(value[0]), float(value[1]), float(value[2])))
			else:
				channels.append(Vector3(0.0, 0.0, float(value)))
		_poses[key] = channels
	_skin.name = "Painting"
	_skin.texture = texture
	_skin.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_skin.material = contact_material
	add_child(_skin)
	_skin.skeleton = _skin.get_path_to(_skeleton)
	_bind_surface(texture.get_size())


static func _point(pair: Array) -> Vector2:
	return Vector2(float(pair[0]), float(pair[1]))


## Three painted regions can meet along a sleeve. The fourth-nearest distance
## gives a continuous cut-off when their ordering swaps across a mesh edge.
func _weights_at(point: Vector2) -> PackedFloat32Array:
	var weights := PackedFloat32Array()
	weights.resize(_bones.size())
	var scores := PackedFloat32Array()
	for i in range(1, _bones.size()):
		var dist := INF
		for pin: Vector2 in _pins[i]:
			dist = minf(dist, point.distance_squared_to(pin))
		weights[i] = 1.0 / (400.0 + dist)
		scores.append(weights[i])
	scores.sort()
	var cutoff := scores[scores.size() - 4] if scores.size() >= 4 else 0.0
	var total := 0.0
	for i in range(1, weights.size()):
		var strength := maxf(0.0, weights[i] - cutoff)
		weights[i] = strength * strength
		total += weights[i]
	var fixed := smoothstep(_plant.x, _plant.y, point.y)
	if total <= 0.0:
		weights[0] = 1.0
		return weights
	weights[0] = fixed
	for i in range(1, weights.size()):
		weights[i] *= (1.0 - fixed) / total
	return weights


func _bind_surface(size: Vector2) -> void:
	var cols := ceili(size.x / 12.0)
	var rows := ceili(size.y / 12.0)
	var points := PackedVector2Array()
	var faces: Array[PackedInt32Array] = []
	for y in range(rows + 1):
		for x in range(cols + 1):
			var p := Vector2(x * size.x / cols, y * size.y / rows)
			points.append(p)
			_weights.append(_weights_at(p))
			if x < cols and y < rows:
				var i := y * (cols + 1) + x
				faces.append(PackedInt32Array([i, i + 1, i + cols + 2, i + cols + 1]))
	_skin.polygon = points
	_skin.uv = points
	_skin.polygons = faces
	for i in _bones.size():
		var channel := PackedFloat32Array()
		for weights in _weights:
			channel.append(weights[i])
		_skin.add_bone(_skeleton.get_path_to(_bones[i]), channel)


func hit_position() -> Vector2:
	return to_global(_deform(_contact, _contact_weights))


func contact_on_painting() -> Vector2:
	return _contact


## The dissolving body keeps its actual pose even if the battle reflows or
## removes this creature. The frozen mesh no longer needs a live skeleton.
func frozen_painting() -> Polygon2D:
	var copy := Polygon2D.new()
	var bind := _skin.polygon
	var vertices := PackedVector2Array()
	var transforms: Array[Transform2D] = []
	var local := global_transform.affine_inverse()
	for i in _bones.size():
		transforms.append(local * _bones[i].global_transform * Transform2D(0.0, -_pivots[i]))
	for i in bind.size():
		var point := Vector2.ZERO
		for joint in transforms.size():
			if _weights[i][joint] > 0.0:
				point += (transforms[joint] * bind[i]) * _weights[i][joint]
		vertices.append(point)
	copy.polygon = vertices
	copy.uv = _skin.uv
	copy.polygons = _skin.polygons
	copy.texture = _skin.texture
	copy.texture_filter = _skin.texture_filter
	return copy


func _deform(point: Vector2, weights: PackedFloat32Array) -> Vector2:
	var result := Vector2.ZERO
	for i in weights.size():
		if weights[i] > 0.0:
			result += to_local(_bones[i].to_global(point - _pivots[i])) * weights[i]
	return result


func play(kind: String) -> void:
	_start = _current.duplicate()
	action = kind
	_elapsed = 0.0
	if kind == "attack":
		_contact_sent = false


func can_play(kind: String) -> bool:
	return _poses.has(kind)


## Independent from a move's contact clock. Thorns, burn or a rapid second
## card can hit during another animation without cancelling its one contact.
func react(kind: String) -> void:
	_reaction = _poses.get(kind, _poses.hit)
	_reaction_time = 0.0
	_apply_pose()


func enter_phase() -> void:
	if _poses.has("phase"):
		_phase_progress = 0.0


func _process(delta: float) -> void:
	_elapsed += delta * COMBAT_FX.ATTACK_PLAYBACK_RATE if action == "attack" else delta
	_breath = fmod(_breath + delta, 3.1)
	_reaction_time += delta
	if _phase_progress >= 0.0:
		_phase_progress = minf(_phase_progress + delta / 0.32, 1.0)
	_apply_pose()
	if action == "attack":
		if not _contact_sent and _elapsed >= CONTACT_TIME:
			_contact_sent = true
			attack_contact.emit()
		if _elapsed >= ATTACK_LENGTH:
			play("idle")
			attack_finished.emit()


func _apply_pose() -> void:
	var reaction_mix := 1.0 - smoothstep(0.055, 0.30, _reaction_time)
	for i in _bones.size():
		var resting: Vector3 = _poses.idle[i] * sin(TAU * _breath / 3.1)
		var pose := _pose_at(i, resting)
		_current[i] = pose
		if _phase_progress >= 0.0:
			pose += _poses.phase[i] * smoothstep(0.0, 1.0, _phase_progress)
		if not _reaction.is_empty() and reaction_mix > 0.0:
			pose += _reaction[i] * reaction_mix
		_bones[i].position = _bones[i].rest.origin + Vector2(pose.x, pose.y)
		_bones[i].rotation = deg_to_rad(pose.z)


func _pose_at(i: int, resting: Vector3) -> Vector3:
	if action == "attack":
		var prep: Vector3 = _poses.windup[i]
		var strike: Vector3 = _poses.attack[i]
		var kick: Vector3 = _poses.recoil[i]
		if _elapsed < 0.15:
			return _start[i].lerp(prep, smoothstep(0.0, 0.12, _elapsed))
		if _elapsed < CONTACT_TIME:
			return prep.lerp(strike, smoothstep(0.15, CONTACT_TIME, _elapsed))
		if _elapsed < 0.28:
			return strike.lerp(kick, smoothstep(CONTACT_TIME, 0.28, _elapsed))
		return kick.lerp(resting, smoothstep(0.28, ATTACK_LENGTH, _elapsed))
	var goal: Vector3 = _poses[action][i] if action != "idle" else resting
	if action in ["interrupt", "buff_self"]:
		if _elapsed > 0.20:
			return goal.lerp(resting, smoothstep(0.20, 0.41, _elapsed))
		return _start[i].lerp(goal, smoothstep(0.0, 0.12, _elapsed))
	return _start[i].lerp(goal, smoothstep(0.0, 0.24, _elapsed))

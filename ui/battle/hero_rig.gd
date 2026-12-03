extends Node2D

## A hero drawn as a 2D cutout rig (owner, 2026-12-01: skeletal animation for Bill,
## like Slay the Spire 2's Spine rigs). Built from a Codex parts manifest
## (`rig_parts.json`: per part `file`, `pivot`, `rest`, `z`; per instance `parent`):
## one pivot Node2D per instance, named after it, holding a Sprite2D "Art". The node's
## origin is the point between the boot soles. Animations (idle, attack, block, hit)
## are built in code on an AnimationPlayer; one-shots return to idle.

signal fired  ## the attack's shot frame, for gunshot FX and damage timing

const IDLE := "idle"
const ATTACK := "attack"
const BLOCK := "block"
const HIT := "hit"
## Barrel tip in the `hand_front_gun` part, relative to its pivot (measured on the art).
const MUZZLE_FROM_GUN_HAND := Vector2(138, -55)
const FLASH_IMAGE_OFFSET := Vector2(52, 0)

var manifest_path := ""
var rest_height := 1.0
var muzzle_flash_texture: Texture2D = null
## Base z_index for the deepest part; the manifest's `z` adds to it.
var base_z := 0

var _parts: Dictionary = {}  # part name -> manifest part data
var _textures: Dictionary = {}  # part name -> Texture2D
var _nodes: Dictionary = {}  # instance name -> pivot Node2D
var _rest: Dictionary = {}  # instance name -> rest Vector2 (manifest coordinates)
var _player: AnimationPlayer
var _flash: Sprite2D
var _chest_local := Vector2.ZERO
var _waiting_for_shot := false
var _shot_emitted := false
## Clips only contain relative bone paths and the manifest's rest transforms.
## Each actor has its own player and sockets, and can share the baked curves.
static var _pose_libraries: Dictionary[String, AnimationLibrary] = {}
static var _part_textures: Dictionary[String, Dictionary] = {}


func _ready() -> void:
	if manifest_path != "":
		build(manifest_path)


func build(path: String) -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(data) != TYPE_DICTIONARY:
		push_error("HeroRig: cannot read %s" % path)
		return
	var dir := path.get_base_dir()
	rest_height = maxf(1.0, float(data["rest_height"]))
	_parts = data.get("parts", {})
	if not _part_textures.has(path):
		var textures := {}
		for part_name in _parts:
			textures[part_name] = load(dir.path_join(str(_parts[part_name]["file"])))
		_part_textures[path] = textures
	_textures = _part_textures[path]
	for entry in data.get("rest_pose", []):
		_add_instance(entry)
	var chest: Dictionary = _parts["torso"]
	if chest.get("sockets", {}).has("hit"):
		_chest_local = _vec(chest["sockets"]["hit"]) - _vec(chest["pivot"])
	_add_flash()
	_build_animations(path)
	_player.play(IDLE)


## Rotation of one instance, in degrees (clockwise on screen); for poses outside the
## built-in animations.
func set_rotation_of(instance: String, degrees: float) -> void:
	_nodes[instance].rotation_degrees = degrees


func get_muzzle_global_transform() -> Transform2D:
	return _flash.global_transform


func get_hit_global_position() -> Vector2:
	return _nodes["torso"].to_global(_chest_local)


func play(anim: String) -> void:
	_waiting_for_shot = false
	_shot_emitted = false
	_player.speed_scale = 1.0
	var blend := 0.055 if _player.current_animation == IDLE and anim == ATTACK else 0.0
	if _player.current_animation == anim:
		_player.stop(true)
	_flash.hide()
	_player.play(anim, blend)


## The combat clock owns discharge. Hold the sight line if an intervening card
## effect outlasts the arm raise, then play the recoil at its authored speed.
func raise_gun(speed: float) -> void:
	play(ATTACK)
	_waiting_for_shot = true
	_player.speed_scale = speed


func discharge() -> void:
	if not _waiting_for_shot:
		play(ATTACK)
	_waiting_for_shot = false
	_player.speed_scale = 1.0
	_player.play(ATTACK)
	_player.seek(ATTACK_FIRE, true, true)
	_on_fire()


func react(pose: String) -> void:
	if not _waiting_for_shot:
		play(pose)


func _add_instance(entry: Dictionary) -> void:
	var name := str(entry["name"])
	var part := str(entry["part"])
	var data: Dictionary = _parts[part]
	var rest := _vec(entry.get("rest", data["rest"]))
	var parent_name := str(entry.get("parent", ""))
	var pivot := Node2D.new()
	pivot.name = name
	if parent_name == "":
		add_child(pivot)
		pivot.position = rest
	else:
		_nodes[parent_name].add_child(pivot)
		pivot.position = rest - _rest[parent_name]
	var art := Sprite2D.new()
	art.name = "Art"
	art.texture = _textures[part]
	art.centered = false
	art.offset = -_vec(data["pivot"])
	art.z_as_relative = false
	art.z_index = base_z + int(entry.get("z", data["z"]))
	pivot.add_child(art)
	_nodes[name] = pivot
	_rest[name] = rest


func _add_flash() -> void:
	_flash = Sprite2D.new()
	_flash.name = "MuzzleFlash"
	_flash.texture = muzzle_flash_texture
	var hand: Dictionary = _parts["hand_front_gun"]
	var sockets: Dictionary = hand.get("sockets", {})
	_flash.position = _vec(sockets["muzzle"]) - _vec(hand["pivot"]) if sockets.has("muzzle") else MUZZLE_FROM_GUN_HAND
	_flash.offset = FLASH_IMAGE_OFFSET
	_flash.scale = Vector2.ONE * 0.9
	_flash.z_as_relative = false
	_flash.z_index = base_z + 100
	_flash.visible = false
	_nodes["hand_front_gun"].add_child(_flash)


func _on_fire() -> void:
	if _waiting_for_shot:
		_player.pause()
	elif not _shot_emitted:
		_shot_emitted = true
		fired.emit()


func _on_finished(anim: StringName) -> void:
	if anim != IDLE:
		_player.play(IDLE)


# --- animations ---------------------------------------------------------------
# Each action is a pose function of time (degrees for "<instance>:rot", pixels for
# "<instance>:pos" offsets, a factor for "<instance>:scale"). The shot uses a
# finer sampling interval so its short recoil arc also reads at half speed.

const BAKE_STEP := 1.0 / 60.0
const IDLE_LENGTH := 2.6
## Matches the six moving frame holds of Bill's eight-frame attack (frames 0/7 are idle).
const ATTACK_LENGTH := 0.62
## The first two moving cels hold for 80 and 140 ms. Cel 3 is the discharge.
const ATTACK_FIRE := 0.22
const FLASH_SECONDS := 0.07
const BLOCK_LENGTH := 0.42
const HIT_LENGTH := 0.36

## Time, angles in degrees, and their tangents in degrees per second. The three
## channels are shoulder, elbow and barrel pitch in Bill's coordinate system.
## A shared tangent carries momentum through each pose, including the fire cue.
const SHOT_ARM_KEYS := [
	[0.00, Vector3.ZERO, Vector3.ZERO],
	[0.052, Vector3(3.6, -5.5, 2.8), Vector3(-12, 8, -9)],  # Draw the elbow in.
	[0.112, Vector3(-13.0, 2.0, -4.8), Vector3(-575, 245, -125)],
	[0.172, Vector3(-51.5, 23.0, -6.5), Vector3(-485, 250, 76)],
	[ATTACK_FIRE, Vector3(-68.0, 33.0, -3.0), Vector3(-38, 26, -9)],  # Long, level sight line.
	[0.252, Vector3(-62.0, 19.0, -18.0), Vector3(280, -490, -485)],
	[0.285, Vector3(-54.0, 7.0, -26.5), Vector3(135, -185, -120)],
	[0.308, Vector3(-51.5, 5.2, -27.5), Vector3(83, 3, 25)],  # Catch the kick.
	[0.35, Vector3(-45.3, 5.4, -24.0), Vector3(220, 13, 110)],
	[0.45, Vector3(-19.0, 5.5, -10.0), Vector3(240, -25, 139)],
	[0.54, Vector3(-3.1, 0.8, -1.2), Vector3(85, -16, 44)],
	[ATTACK_LENGTH, Vector3.ZERO, Vector3.ZERO],
]


func _build_animations(path: String) -> void:
	_player = AnimationPlayer.new()
	_player.name = "AnimationPlayer"
	_player.callback_mode_method = AnimationMixer.ANIMATION_CALLBACK_MODE_METHOD_IMMEDIATE
	add_child(_player)
	if not _pose_libraries.has(path):
		_pose_libraries[path] = _bake_library()
	_player.add_animation_library("", _pose_libraries[path])
	_player.animation_finished.connect(_on_finished)


func _bake_library() -> AnimationLibrary:
	var library := AnimationLibrary.new()
	library.add_animation(IDLE, _bake(IDLE_LENGTH, true, _idle_pose))
	var attack := _bake(ATTACK_LENGTH, false, _attack_pose, 0.005)
	_add_shot_flash(attack)
	var m := attack.add_track(Animation.TYPE_METHOD)
	attack.track_set_path(m, NodePath("."))
	attack.track_insert_key(m, ATTACK_FIRE, {"method": "_on_fire", "args": []})
	library.add_animation(ATTACK, attack)
	library.add_animation(BLOCK, _bake(BLOCK_LENGTH, false, _block_pose))
	library.add_animation(HIT, _bake(HIT_LENGTH, false, _hit_pose))
	return library


## Every channel any action moves, at rest; each baked action keys all of them so one
## action never leaves another's limb out of place.
func _rest_pose() -> Dictionary:
	var p := {}
	for n in ["torso", "head", "upper_arm_front", "forearm_front", "hand_front_gun", "upper_arm_back",
			"forearm_back", "thigh_front", "shin_front", "thigh_back", "shin_back", "cape", "scarf_tail"]:
		p[n + ":rot"] = 0.0
	p["torso:pos"] = Vector2.ZERO
	p["torso:scale"] = Vector2.ONE
	p["thigh_front:pos"] = Vector2.ZERO
	p["thigh_back:pos"] = Vector2.ZERO
	p["eye_open:scale"] = Vector2.ONE
	return p


## The boots and shins share one piece of art per leg. Rotate each thigh about
## its stationary knee, then undo the moving pelvis transform at the hip.
func _plant_legs(p: Dictionary) -> void:
	var undo_lean := -float(p["torso:rot"])
	var shift: Vector2 = p["torso:pos"]
	for side: String in ["front", "back"]:
		var thigh := "thigh_" + side
		var shin := "shin_" + side
		var bend := float(p[thigh + ":rot"])
		var hip: Vector2 = _rest[thigh] - _rest["torso"]
		var to_knee: Vector2 = _rest[shin] - _rest[thigh]
		var hip_motion := to_knee - to_knee.rotated(deg_to_rad(bend))
		p[thigh + ":pos"] = (hip + hip_motion - shift).rotated(deg_to_rad(undo_lean)) - hip
		p[thigh + ":rot"] = bend + undo_lean
		p[shin + ":rot"] = -bend


## The chest rises a little over planted boots; the brim settles before the scarf.
func _idle_pose(t: float) -> Dictionary:
	var p := _rest_pose()
	var phase := TAU * t / IDLE_LENGTH
	var breath := 0.5 - 0.5 * cos(phase)
	var lag := sin(phase) * breath
	p["torso:pos"] = Vector2(0.0, -2.0 * breath)
	p["torso:rot"] = 0.45 * breath
	p["head:rot"] = -0.95 * breath
	p["upper_arm_front:rot"] = -0.9 * breath
	p["hand_front_gun:rot"] = 0.7 * breath
	p["upper_arm_back:rot"] = 1.1 * lag
	p["cape:rot"] = -1.8 * lag
	p["scarf_tail:rot"] = 2.6 * lag
	_plant_legs(p)
	return p


func _shot_arm_angles(t: float) -> Vector3:
	for i in range(1, SHOT_ARM_KEYS.size()):
		var next: Array = SHOT_ARM_KEYS[i]
		if t <= float(next[0]):
			var prev: Array = SHOT_ARM_KEYS[i - 1]
			var span := float(next[0]) - float(prev[0])
			var start: Vector3 = prev[1]
			var end: Vector3 = next[1]
			var tangent_scale := span / 3.0
			return start.bezier_interpolate(start + prev[2] * tangent_scale,
					end - next[2] * tangent_scale, end, (t - float(prev[0])) / span)
	return Vector3.ZERO


## A single impulse with a shorter rise and longer release. Different onset
## times let the head, cape and loose scarf tip follow the gun arm in sequence.
func _shot_pulse(t: float, onset: float, peak: float, end: float) -> float:
	return smoothstep(onset, peak, t) * (1.0 - smoothstep(peak, end, t))


## Bill sights the mark, folds his elbow into the kick and lowers the arm in
## one sweep. The wrist controls muzzle pitch as the shoulder and chest move.
func _attack_pose(t: float) -> Dictionary:
	var p := _rest_pose()
	var arm := _shot_arm_angles(t)
	var sight := smoothstep(0.0, 0.11, t) * (1.0 - smoothstep(0.37, 0.58, t))
	var dip := _shot_pulse(t, 0.0, 0.06, 0.145)
	var aim := smoothstep(0.05, 0.21, t) * (1.0 - smoothstep(0.30, 0.58, t))
	var chest_kick := _shot_pulse(t, ATTACK_FIRE + 0.006, 0.295, 0.505)
	var head_kick := _shot_pulse(t, ATTACK_FIRE + 0.022, 0.323, 0.50)
	var cape_kick := _shot_pulse(t, ATTACK_FIRE + 0.023, 0.335, 0.50)
	var scarf_kick := _shot_pulse(t, ATTACK_FIRE + 0.045, 0.36, 0.535)
	var cloth_return := _shot_pulse(t, 0.395, 0.50, ATTACK_LENGTH)
	p["eye_open:scale"] = Vector2(1.0, 1.0 - 0.28 * sight)
	p["head:rot"] = -2.6 * sight + 2.5 * chest_kick - 4.2 * head_kick
	var lean := 4.7 * aim - 1.4 * dip - 10.0 * chest_kick
	p["torso:rot"] = lean
	p["torso:pos"] = Vector2(7.0 * aim - 15.0 * chest_kick, 2.2 * dip - 1.6 * aim + 3.0 * chest_kick)
	p["thigh_front:rot"] = 4.0 * aim - 10.0 * chest_kick
	p["thigh_back:rot"] = 3.6 * aim - 8.5 * chest_kick
	p["upper_arm_front:rot"] = arm.x
	p["forearm_front:rot"] = arm.y
	p["hand_front_gun:rot"] = arm.z - arm.x - arm.y - lean
	p["upper_arm_back:rot"] = 15.0 * aim - 10.5 * chest_kick
	p["forearm_back:rot"] = 2.0 * aim - 4.0 * cape_kick
	p["cape:rot"] = -2.0 * aim + 6.5 * cape_kick - 2.0 * cloth_return
	p["scarf_tail:rot"] = 2.4 * aim + 11.0 * scarf_kick - 3.8 * cloth_return
	_plant_legs(p)
	return p


## Crouch behind the gun arm raised across the face, then spring back up.
func _block_pose(t: float) -> Dictionary:
	var p := _rest_pose()
	var g := _ease_out_back(clampf(t / 0.09, 0.0, 1.0)) * (1.0 - _smooth(clampf((t - 0.24) / 0.18, 0.0, 1.0)))
	p["upper_arm_front:rot"] = -46.0 * g
	p["forearm_front:rot"] = -58.0 * g
	p["hand_front_gun:rot"] = 44.0 * g  # gun held at the chest, clear of the eye
	p["upper_arm_back:rot"] = -20.0 * g
	p["forearm_back:rot"] = -40.0 * g
	p["torso:rot"] = 5.0 * g
	p["torso:pos"] = Vector2(3.0 * g, 9.0 * g)
	p["head:rot"] = 7.0 * g
	p["thigh_front:rot"] = -7.0 * g
	p["thigh_back:rot"] = -5.0 * g
	p["cape:rot"] = 7.0 * g
	p["scarf_tail:rot"] = 9.0 * g
	_plant_legs(p)
	return p


## Knocked back hard, then a damped spring returns to rest.
func _hit_pose(t: float) -> Dictionary:
	var p := _rest_pose()
	var s := sin(minf(t / 0.05, 1.0) * PI * 0.5) * exp(-maxf(t - 0.05, 0.0) / 0.09) * cos(maxf(t - 0.05, 0.0) * 14.0)
	p["torso:rot"] = -12.0 * s
	p["torso:pos"] = Vector2(-16.0 * s, 2.0 * absf(s))
	p["head:rot"] = -15.0 * s
	p["upper_arm_front:rot"] = 30.0 * s
	p["forearm_front:rot"] = 16.0 * s
	p["upper_arm_back:rot"] = -34.0 * s
	p["forearm_back:rot"] = -26.0 * s
	p["thigh_front:rot"] = -5.0 * s
	p["thigh_back:rot"] = -3.0 * s
	p["cape:rot"] = -16.0 * s
	p["scarf_tail:rot"] = -22.0 * s
	_plant_legs(p)
	return p


func _bake(length: float, loops: bool, pose: Callable, step: float = BAKE_STEP) -> Animation:
	var a := Animation.new()
	a.length = length
	a.loop_mode = Animation.LOOP_LINEAR if loops else Animation.LOOP_NONE
	var tracks := {}
	var steps := int(ceil(length / step))
	for s in range(steps + 1):
		var t := minf(s * step, length)
		var values: Dictionary = pose.call(t)
		for channel in values:
			if not tracks.has(channel):
				tracks[channel] = _channel_track(a, str(channel))
			a.track_insert_key(tracks[channel], t, _channel_value(str(channel), values[channel]))
	return a


func _channel_track(a: Animation, channel: String) -> int:
	var parts := channel.split(":")
	var prop: String = {"rot": "rotation", "pos": "position", "scale": "scale"}[parts[1]]
	var i := a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(i, NodePath(_path(parts[0]) + ":" + prop))
	a.track_set_interpolation_type(i, Animation.INTERPOLATION_LINEAR)
	return i


func _channel_value(channel: String, value: Variant) -> Variant:
	var parts := channel.split(":")
	match parts[1]:
		"rot":
			return deg_to_rad(float(value))
		"pos":
			return _nodes[parts[0]].position + value  # rest position plus the offset
	return value


func _add_shot_flash(a: Animation) -> void:
	var path := _path("hand_front_gun") + "/MuzzleFlash"
	var end := ATTACK_FIRE + FLASH_SECONDS
	var visible_track := a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(visible_track, NodePath(path + ":visible"))
	a.value_track_set_update_mode(visible_track, Animation.UPDATE_DISCRETE)
	a.track_insert_key(visible_track, 0.0, false)
	a.track_insert_key(visible_track, ATTACK_FIRE, true)
	a.track_insert_key(visible_track, end, false)
	var fade := a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(fade, NodePath(path + ":modulate:a"))
	a.track_insert_key(fade, 0.0, 1.0)
	a.track_insert_key(fade, ATTACK_FIRE, 1.0)
	a.track_insert_key(fade, end, 0.0)


func _path(instance: String) -> String:
	return str(get_path_to(_nodes[instance]))


static func _ease_out_back(x: float) -> float:
	var c1 := 1.70158
	return 1.0 + (c1 + 1.0) * pow(x - 1.0, 3.0) + c1 * pow(x - 1.0, 2.0)


static func _smooth(x: float) -> float:
	return x * x * (3.0 - 2.0 * x)


static func _vec(v: Variant) -> Vector2:
	return Vector2(float(v[0]), float(v[1]))

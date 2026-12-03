## EnemyEntity — loads its stats and action pattern from a JSON data file.
## Spawn via: EnemyEntity.create("trash_robot")
## The action_pattern cycles each turn. Intent is shown above the HUD.
extends Node2D
class_name EnemyEntity

const HUD_SCRIPT = preload("uid://dqn0nfitycf2d")  # res://ui/battle/character_hud.gd
const ENEMY_RIG = preload("uid://bqjtf7p8n6hga")  # res://ui/battle/enemy_rig.gd
const CONTACT_SHADOW = preload("uid://c7ej2f8wl1jkk")  # res://ui/battle/contact_shadow.gd
const LASER_CONTACT_SHADER := preload("res://ui/battle/laser_contact.gdshader")
const LASER_CONTACT_SECONDS := 0.10
const COMBAT_SOURCE = preload("uid://jgs131055xrk")  # res://core/combat/combat_source.gd
const MODEL_DB = preload("uid://8k42t37sefpw")  # res://core/content/model_db.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd
const STATUS_SYS = preload("uid://cq4eulp4ci8is")  # res://core/combat/status_effects.gd
const MONSTERS = preload("uid://dvu3etytjqum8")  # res://core/combat/monsters.gd
const ENEMY_TURN = preload("uid://d4np8yrt1ml3v")  # res://core/combat/enemy_turn.gd
const MONSTER_MOVES = preload("uid://bqwa1txur3b52")  # res://core/combat/monster_moves.gd
const INTENTS = preload("uid://crt5cmvargkpn")  # res://core/combat/intents.gd
const CREATURE = preload("uid://kab2636ev63e")  # res://core/combat/creature.gd
const SELECTION_RETICLE = preload("uid://c6dicaops28n6")  # res://ui/battle/selection_reticle.gd
const COMBAT_EFFECTS = preload("uid://do16of5onpg33")  # res://core/combat/combat_effects.gd
const COMBAT_FEEDBACK_CONTROLLER = preload("uid://po237gnjpbo0")  # res://ui/battle/combat_feedback_controller.gd
const COMBAT_FX = preload("uid://dx2h4lk8uoasg")  # res://ui/battle/combat_fx.gd
const HIT_SPARK = preload("uid://c81e6d5uadhem")  # res://ui/battle/hit_spark_vfx.gd
const DAMAGE_NUMBER = preload("uid://clps6my10jkri")  # res://ui/battle/damage_number_vfx.gd
const ENEMY_DEATH_VFX = preload("uid://cayme2wbim86o")  # res://ui/battle/enemy_death_vfx.gd

# Three original sword silhouettes carry attack severity; the number remains a
# separate label so the icon stays readable at a glance.
const INTENT_ATTACK_TEXTURES := [
	preload("uid://cnl4xvglknbpx"),  # res://battle_scene/assets/images/ui/combat/intents/attack_1.png
	preload("uid://bn6puo60siu16"),  # res://battle_scene/assets/images/ui/combat/intents/attack_2.png
	preload("uid://b17fj0m5wl32q"),  # res://battle_scene/assets/images/ui/combat/intents/attack_3.png
]
const INTENT_ICON_BLOCK = preload("uid://cgifa8t5ypwb4")  # res://battle_scene/assets/images/ui/combat/intents/block.png
const INTENT_ICON_BUFF = preload("uid://cudrvv4ubwpbc")  # res://battle_scene/assets/images/ui/combat/intents/buff.png
const INTENT_ICON_CHARGE = preload("uid://imyhsfwxky1u")  # res://battle_scene/assets/images/ui/combat/intents/charge.png
const INTENT_ICON_DEBUFF = preload("uid://bv4asgcdcdnlm")  # res://battle_scene/assets/images/ui/combat/intents/debuff.png
const INTENT_ICON_CARD_DEBUFF = preload("uid://bn1g0lxqed2sj")  # res://battle_scene/assets/images/ui/combat/intents/card_debuff.png
const INTENT_ICON_DEATH_BLOW = preload("uid://b3h2emm5j0q41")  # res://battle_scene/assets/images/ui/combat/intents/death_blow.png
const INTENT_ICON_HEAL = preload("uid://cghvbnbgpivxw")  # res://battle_scene/assets/images/ui/combat/intents/heal.png
const INTENT_ICON_SLEEP = preload("uid://c1fj5e0as1ft6")  # res://battle_scene/assets/images/ui/combat/intents/sleep.png
const INTENT_ICON_STATUS = preload("uid://bwa6n0ann7ts")  # res://battle_scene/assets/images/ui/combat/intents/status.png
const INTENT_ICON_STUN = preload("uid://bmeg1mrrwqv8s")  # res://battle_scene/assets/images/ui/combat/intents/stun.png
const INTENT_ICON_UNKNOWN = preload("uid://b21njwpfhuxut")  # res://battle_scene/assets/images/ui/combat/intents/unknown.png
const INTENT_ICON_ESCAPE = preload("uid://c5tc5skq1j7cg")  # res://battle_scene/assets/images/ui/combat/intents/escape.png
const INTENT_ICON_SUMMON = preload("uid://dpqqq3hyykbv")  # res://battle_scene/assets/images/ui/combat/intents/summon.png
const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const RUN_TOP_BAR = preload("uid://dd4fkkrkiwgrj")  # res://ui/common/run_top_bar.gd
const CREATURE_LAYOUT = preload("uid://bnx6w7s37vqt7")  # res://ui/battle/sts2_creature_layout.gd
## Canvas display heights, times the shared creature scale (1.3 since 2026-11-29).
const NORMAL_DISPLAY_HEIGHT := 256.0 * CREATURE_LAYOUT.CREATURE_SCALE
const ELITE_DISPLAY_HEIGHT := 320.0 * CREATURE_LAYOUT.CREATURE_SCALE
const BOSS_DISPLAY_HEIGHT := 384.0 * CREATURE_LAYOUT.CREATURE_SCALE
## Rest, wind-up, contact and recoil for the painted four-cel attacks.
const ATTACK_FRAME_SECONDS := [0.05, 0.13, 0.09, 0.13]
const ATTACK_FPS := 100.0
const ATTACK_CONTACT_FRAME := 2
const CHARGED_THROW := &"charged_throw"
## Code motion over the frames: lean back on the wind-up, lunge on the hit.
const WINDUP_PIXELS := 10.0
const LUNGE_PIXELS := 30.0
const LUNGE_SECONDS := 0.04
## The still rest pose breathes like the hero's (a slow vertical stretch kept on
## the feet), each enemy on its own period and phase so a group never pulses in
## step. Code only: no idle frames are drawn (see docs/enemy-art-direction.md).
const BREATH_STRETCH := 0.014
const BREATH_PERIOD_RANGE := Vector2(2.5, 3.3)
const MAX_ANIMATION_FRAMES := 24
const INTENT_BADGE_WIDTH := 200.0
const INTENT_BADGE_HEIGHT := 112.0
const ATTACK_BLOCK_CELL_SIZE := Vector2(88, INTENT_BADGE_HEIGHT)
const COMPACT_INTENT_CELL_SIZE := Vector2(52, 72)
const INTENT_BOB_PERIOD := 2.0
## STS2's 10px envelope is peak-to-peak; the local offset is therefore 5px.
const INTENT_BOB_AMPLITUDE := 5.0
const INTENT_BOB_BASE := -4.0
const INTENT_PHASE_STEP := 0.3
const INTENT_APPEAR_SECONDS := 1.0
const INTENT_DISAPPEAR_SECONDS := 0.5

# ─── Stats ────────────────────────────────────────────────────────────────────
## Combat state lives in the creature (core/combat/creature.gd); this node
## shows it, its intent and its animations.
var creature = CREATURE.new()

var enemy_id: String:
	get:
		return creature.enemy_id
	set(value):
		creature.enemy_id = value
var enemy_name: String:
	get:
		return creature.enemy_name
	set(value):
		creature.enemy_name = value
var is_elite: bool:
	get:
		return creature.is_elite
	set(value):
		creature.is_elite = value
## True for act bosses (spec A3). A boss dying ends the fight even if summoned
## adds remain (enemy_ai._on_enemy_died frees the rest + declares victory).
## Bosses are always solo-spawned at the act top, so "a boss died" = "the act
## boss died". Summoned adds are never bosses.
var is_boss: bool:
	get:
		return creature.is_boss
	set(value):
		creature.is_boss = value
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
var block: int:
	get:
		return creature.block
	set(value):
		creature.block = value
		_refresh_hud()
var _death_settled: bool = false
## ID used to locate sprite frames: e.g. "trash_robot" -> trash_robot_attack_0.png
var sprite_id: String = ""

## Composed status effect system
var status_system:
	get:
		return creature.status_system
	set(value):
		creature.status_system = value
## The combat this enemy fights in (core/combat/combat_manager.gd), for the
## intent numbers; set by the battle screen.
var combat: Object = null

# ─── Moves ────────────────────────────────────────────────────────────────────
## The move state machine lives on the creature (core/combat/monster_moves.gd).
var action_pattern: Array:
	get:
		return creature.moves.action_pattern
	set(value):
		creature.moves.action_pattern = value
var phases: Array:
	get:
		return creature.moves.phases
	set(value):
		creature.moves.phases = value

signal status_changed
signal attack_animation_finished
## The hit frame of an attack: damage resolves here, while recoil still plays.
signal attack_contact

# ─── Internal Nodes ───────────────────────────────────────────────────────────
var _hud: Node
## Reference to the animated sprite (replaces old ColorRect body)
var _sprite: AnimatedSprite2D
var _rig: ENEMY_RIG
var _contact_shadow: CONTACT_SHADOW
var _laser_contact: ShaderMaterial
var _laser_contact_tween: Tween
var _sprite_rest_x := 0.0
var _breath_scale := 0.0
var _breath_period := 2.8
var _breath_time := 0.0
var _attack_tween: Tween
var _contact_sent := true
var _authored_contact_index := -1
var _intent_cells: HBoxContainer
var _intent_bg: Control
var _intent_time := 0.0
var _active_intents: Array[Control] = []
var _displayed_intent_action: Dictionary = {}
var _retiring_intents: Array[Control] = []
var _intent_anchor := Vector2.ZERO
var _intent_tooltip: String = ""
var _display_size := Vector2(NORMAL_DISPLAY_HEIGHT, NORMAL_DISPLAY_HEIGHT)
var _content_height := NORMAL_DISPLAY_HEIGHT

## Base path for enemy sprite assets — each enemy gets its own subfolder: {ENEMIES_DIR}{sprite_id}/
const ENEMIES_DIR = "res://battle_scene/assets/images/enemies/"

# ─── Factory ──────────────────────────────────────────────────────────────────


## A view for a new enemy creature of monster `id` (core/combat/monsters.gd).
static func create(id: String) -> EnemyEntity:
	return for_creature(MONSTERS.create(id))


## A view showing `c` (an enemy creature).
static func for_creature(c: RefCounted) -> EnemyEntity:
	var entity = EnemyEntity.new()
	entity.creature = c
	entity.sprite_id = MONSTERS.sprite_id(c.enemy_id)
	return entity


# ─── Lifecycle ────────────────────────────────────────────────────────────────


func _init() -> void:
	creature.side = "enemy"
	creature.max_health = 30
	creature.health = 30
	creature.moves = MONSTER_MOVES.new()


func _ready() -> void:
	creature.healed.connect(_on_healed)
	creature.phase_entered.connect(func():
		if _rig:
			_rig.enter_phase()
	)
	creature.block_changed.connect(func(amount: int):
		if amount == 0 and _rig and _rig.action in ["block", "breakable_block", "reflective_plating"]:
			_rig.play("idle")
	)
	creature.status_changed.connect(func(): status_changed.emit())
	creature.intent_changed.connect(_update_intent_display)
	_build_visual()
	# A rebuilt view can first encounter the creature already holding the bomb.
	if (not _rig and _sprite and _sprite.sprite_frames.has_animation(&"charge")
			and peek_next_action().get("interruptible", false)):
		_sprite.animation = &"charge"
		_sprite.frame = _sprite.sprite_frames.get_frame_count(&"charge") - 1
		_sprite.pause()
	_update_intent_display()
	_start_intent_float_anim()
	# Refresh intent whenever this enemy's own status changes (e.g. stun /
	# weak landed). Player-status changes (e.g. vulnerable applied to player)
	# are broadcast by BattleScene to every enemy via update_intent_display().
	status_changed.connect(_update_intent_display)


func _build_visual() -> void:
	if sprite_id != "":
		_build_sprite_visual(sprite_id)
	else:
		_build_placeholder_visual()
	var stance := _display_size.x * 0.5
	var soles := 0.0
	if _sprite and _sprite.sprite_frames:
		var rest := _first_frame_texture(_sprite.sprite_frames)
		stance = CONTACT_SHADOW.stance_width(rest, _sprite.scale.x)
		soles = CONTACT_SHADOW.sole_offset(rest, _sprite.scale.y)
	_contact_shadow = CONTACT_SHADOW.new()
	_contact_shadow.attach(self, Vector2(0, soles), stance)


## Build an AnimatedSprite2D from generated attack frames.
## Frame files must be: enemies/{sid}/attack/{sid}_attack_N.png
func _build_sprite_visual(sid: String) -> void:
	_sprite = AnimatedSprite2D.new()
	_laser_contact = ShaderMaterial.new()
	_laser_contact.shader = LASER_CONTACT_SHADER
	_sprite.material = _laser_contact
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_sprite.scale = Vector2.ONE
	_sprite.position = Vector2(0, -96)
	_sprite.flip_h = false  # enemy PNGs already face left toward the player

	var frames = SpriteFrames.new()
	_sprite.sprite_frames = frames

	var _load_tex = func(path: String, warn_missing: bool) -> Texture2D:
		if ResourceLoader.exists(path):
			return load(path)
		if FileAccess.file_exists(path):
			var image := Image.load_from_file(path)
			if image:
				return ImageTexture.create_from_image(image)
		if warn_missing:
			push_warning("EnemyEntity: missing frame '%s'" % path)
		return null

	# Per-enemy subfolder, animations live in attack/ subfolders
	# (and charge/ for a painted telegraph):
	#   enemies/{sprite_id}/attack/{sprite_id}_attack_N.png
	#   enemies/{sprite_id}/charge/{sprite_id}_charge_N.png  (optional)
	var dir: String = ENEMIES_DIR + sid + "/"

	# ── Attack (one-shot, non-looping) ────────────────────────────────────────
	frames.add_animation("attack")
	frames.set_animation_loop("attack", false)
	frames.set_animation_speed("attack", 12.0)
	for idx in range(MAX_ANIMATION_FRAMES):
		var tex = _load_tex.call(dir + "attack/%s_attack_%d.png" % [sid, idx], idx == 0)
		if tex:
			frames.add_frame("attack", tex)
		elif idx > 0:
			break

	# ── Charge (optional, one-shot held until release or interruption) ──────
	var charge_frames: Array[Texture2D] = []
	for idx in range(MAX_ANIMATION_FRAMES):
		var tex = _load_tex.call(dir + "charge/%s_charge_%d.png" % [sid, idx], false)
		if tex:
			charge_frames.append(tex)
		elif idx > 0:
			break
	if not charge_frames.is_empty():
		frames.add_animation("charge")
		frames.set_animation_loop("charge", false)
		frames.set_animation_speed("charge", 6.0)
		for tex in charge_frames:
			frames.add_frame("charge", tex)

	var timing_path := dir + "attack/timing.json"
	if FileAccess.file_exists(timing_path):
		var timing: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(timing_path))
		_authored_contact_index = int(timing["contact_index"])
		frames.set_animation_speed(&"attack", float(timing["fps"]))
	elif frames.get_frame_count("attack") == ATTACK_FRAME_SECONDS.size():
		frames.set_animation_speed("attack", ATTACK_FPS)
		for idx in range(ATTACK_FRAME_SECONDS.size()):
			var duration := float(ATTACK_FRAME_SECONDS[idx]) * ATTACK_FPS
			frames.set_frame("attack", idx, frames.get_frame_texture("attack", idx), duration)
		if not charge_frames.is_empty():
			# Release from the raised pose. Keep contact and recoil on the same
			# frames as the regular throw, without briefly lowering the bomb.
			frames.add_animation(CHARGED_THROW)
			frames.set_animation_loop(CHARGED_THROW, false)
			frames.set_animation_speed(CHARGED_THROW, ATTACK_FPS)
			for idx in ATTACK_FRAME_SECONDS.size():
				var cel: Texture2D = frames.get_frame_texture(&"attack", idx)
				if idx < ATTACK_CONTACT_FRAME:
					cel = charge_frames.back()
				frames.add_frame(CHARGED_THROW, cel, frames.get_frame_duration(&"attack", idx))

	# Hurt frames are no longer used — hit feedback is a red flash (see _hit_flash).

	var display_height := _apply_display_scale(frames)
	COMBAT_FX.add_actor_visual(self, _sprite)
	_show_rest_pose()
	var rig_path: String = dir + "rig.json"
	if FileAccess.file_exists(rig_path) and frames.get_frame_count("attack") > 0:
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(rig_path))
		if data is Dictionary:
			var texture := frames.get_frame_texture("attack", 0)
			_rig = ENEMY_RIG.new()
			COMBAT_FX.add_actor_visual(self, _rig)
			_rig.position = _sprite.position - texture.get_size() * _sprite.scale * 0.5
			_rig.scale = _sprite.scale
			_rig.build(texture, data, _laser_contact)
			_rig.attack_contact.connect(_send_contact)
			_rig.attack_finished.connect(func(): attack_animation_finished.emit())
			_sprite.hide()

	_build_intent_badge(Vector2(-INTENT_BADGE_WIDTH * 0.5, -display_height - INTENT_BADGE_HEIGHT - 10.0))
	_build_health_bar(Vector2(-112.5, 28))


## Scales the sprite to a target display height and returns the **content** height
## from the entity baseline (feet at y=0) to the topmost visible (non-transparent)
## pixel. This is what callers should use for placing the intent badge — basing
## it on the raw canvas height makes the badge "float" above small enemies
## (e.g. scrap_rat) whose content fills only the bottom of the canvas.
func _apply_display_scale(frames: SpriteFrames) -> float:
	var tex := _first_frame_texture(frames)
	if not tex:
		return NORMAL_DISPLAY_HEIGHT
	var native_height := float(tex.get_height())
	if native_height <= 0.0:
		return NORMAL_DISPLAY_HEIGHT
	var target_height := NORMAL_DISPLAY_HEIGHT
	if is_boss:
		target_height = BOSS_DISPLAY_HEIGHT
	elif is_elite:
		target_height = ELITE_DISPLAY_HEIGHT
	var display_scale := target_height / native_height
	_sprite.scale = Vector2(display_scale, display_scale)
	_sprite.position = Vector2(0, -target_height * 0.5)
	_sprite_rest_x = _sprite.position.x
	_breath_scale = display_scale
	_breath_period = randf_range(BREATH_PERIOD_RANGE.x, BREATH_PERIOD_RANGE.y)
	_breath_time = randf() * _breath_period
	_display_size = Vector2(float(tex.get_width()) * display_scale, target_height)

	# Detect where the actual sprite content starts (vs how big the canvas is).
	# get_used_rect returns the bounding box of non-transparent pixels in
	# native pixel coordinates. Multiply by display_scale to convert to the
	# displayed dimension. If the sprite fills the whole canvas (e.g. a tall
	# humanoid), top_offset_displayed is 0 and content_height == target_height
	# (no behavioral change vs the old version).
	var top_offset_displayed := 0.0
	var img := tex.get_image()
	if img:
		var used := img.get_used_rect()
		top_offset_displayed = float(used.position.y) * display_scale
	_content_height = target_height - top_offset_displayed
	return _content_height


func _first_frame_texture(frames: SpriteFrames) -> Texture2D:
	for anim_name in ["attack", "charge"]:
		if frames.has_animation(anim_name) and frames.get_frame_count(anim_name) > 0:
			return frames.get_frame_texture(anim_name, 0)
	return null


static var _contact_pixels := {}


func get_hit_global_position() -> Vector2:
	if _rig:
		return _rig.hit_position()
	if not _sprite or not is_instance_valid(_sprite):
		return global_position + Vector2(-60, -100)
	var tex := _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame)
	if not tex:
		return global_position + Vector2(-60, -100)
	var key := tex.get_rid()
	if not _contact_pixels.has(key):
		_contact_pixels[key] = _body_contact_pixel(tex)
	return _sprite.to_global(_contact_pixels[key] - tex.get_size() * 0.5 + _sprite.offset)


## Aim just inside a broad, solid cross-section of the chest. A weapon tip or
## detached scrap is a much shorter run of paint. Each texture is sampled once.
static func _body_contact_pixel(texture: Texture2D) -> Vector2:
	var image := texture.get_image()
	if image == null or image.is_empty():
		return texture.get_size() * 0.5
	var bounds := image.get_used_rect()
	var best := Vector2(bounds.get_center())
	var best_score := -INF
	for height: float in [0.43, 0.38, 0.48, 0.33, 0.53, 0.58]:
		var y := bounds.position.y + floori((bounds.size.y - 1) * height)
		var start := bounds.position.x
		for x in range(start, bounds.end.x + 1):
			if x < bounds.end.x and image.get_pixel(x, y).a >= 0.85:
				continue
			var width := x - start
			var score := width - absf(height - 0.43) * bounds.size.x
			if width > 0 and score > best_score:
				best_score = score
				best = Vector2(start + floori(width * 0.35) + 0.5, y + 0.5)
			start = x + 1
	return best


## Target reticle (STS2 NSelectionReticle) around the targeting rect; created
## on first use so its rect matches the built sprite.
var _reticle: Node2D


func show_reticle() -> void:
	if _reticle == null:
		_reticle = SELECTION_RETICLE.new()
		add_child(_reticle)
	var rect := get_targeting_rect()
	var local_rect := Rect2(rect.position - global_position, rect.size)
	if global_scale != Vector2.ZERO:
		local_rect = Rect2(local_rect.position / global_scale, local_rect.size / global_scale)
	_reticle.set_rect(local_rect)
	_reticle.show_reticle()


func hide_reticle() -> void:
	if _reticle:
		_reticle.hide_reticle()


func reticle_shown() -> bool:
	return _reticle != null and _reticle.is_shown()


func get_targeting_rect() -> Rect2:
	var width: float = _display_size.x * 0.75
	if width < 84.0:
		width = 84.0
	var height: float = _content_height
	if height < 84.0:
		height = 84.0
	# The field may shrink the enemy container (sts2_creature_layout.gd).
	width *= global_scale.x
	height *= global_scale.y
	return Rect2(global_position.x - width * 0.5, global_position.y - height, width, height)


## Fallback: procedural colored rectangle for enemies without sprite art yet.
func _build_placeholder_visual() -> void:
	var body = ColorRect.new()
	body.color = Color(0.7, 0.15, 0.15)
	body.size = Vector2(256, 256)
	body.position = Vector2(-128, -256)
	add_child(body)
	_display_size = body.size
	_content_height = body.size.y
	_build_intent_badge(Vector2(-INTENT_BADGE_WIDTH * 0.5, -256.0 - INTENT_BADGE_HEIGHT - 10.0))
	_build_health_bar(Vector2(-112.5, 28))


## Builds a compact STS2-style category-intent group above the sprite.
## intent_pos is the top-left position in entity-local space.
func _build_intent_badge(intent_pos: Vector2) -> void:
	_intent_bg = Control.new()
	_intent_bg.size = Vector2(INTENT_BADGE_WIDTH, INTENT_BADGE_HEIGHT)
	_intent_bg.name = "IntentDisplay"
	_intent_bg.position = intent_pos
	_intent_anchor = intent_pos
	# STOP (not IGNORE) so the badge can detect hover for its tooltip.
	_intent_bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_intent_bg.z_index = 20
	add_child(_intent_bg)
	# Tooltip on hover: a plain-language read of what the enemy will do next.
	# Same stale-guard pattern as the status badges.
	var bg_ref: Control = _intent_bg
	var bg_id: int = _intent_bg.get_instance_id()
	_intent_bg.mouse_entered.connect(
		func():
			if not is_instance_valid(bg_ref) or _intent_tooltip == "":
				return
			Tooltip.show(
				_intent_tooltip, bg_ref.global_position + Vector2(bg_ref.size.x * 0.5, 0), bg_id
			)
	)
	_intent_bg.mouse_exited.connect(Tooltip.hide_if_owner.bind(bg_id))
	_intent_bg.tree_exited.connect(Tooltip.hide_if_owner.bind(bg_id))

	_intent_cells = HBoxContainer.new()
	_intent_cells.name = "IntentCells"
	_intent_cells.alignment = BoxContainer.ALIGNMENT_CENTER
	_intent_cells.add_theme_constant_override("separation", 7)
	_intent_cells.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intent_cells.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intent_bg.add_child(_intent_cells)


## Builds the health bar (CharacterHUD) below the sprite. Every enemy uses the
## same health-bar footprint as the player; encounter weight stays in
## sprite scale and intent presentation rather than HUD chrome.
func _build_health_bar(hud_pos: Vector2) -> void:
	var hud_size := _health_bar_size()
	_hud = HUD_SCRIPT.new()
	_hud.max_health = max_health
	_hud.current_health = health
	_hud.current_block = block
	_hud.bar_width = hud_size.x
	_hud.bar_height = hud_size.y
	_hud.position = Vector2(-float(hud_size.x) * 0.5, hud_pos.y)
	_hud.bind(creature)
	add_child(_hud)


func _health_bar_size() -> Vector2i:
	return Vector2i(HUD_SCRIPT.HP_SIZE)


# ─── Action Pattern ───────────────────────────────────────────────────────────


## Returns the current action without advancing the index.
func peek_next_action() -> Dictionary:
	return creature.moves.displayed()


## Refreshes the intent badge to show what this enemy will do NEXT turn.
## Public — called by BattleScene to broadcast player-status changes
## (e.g. vulnerable applied to player) to every enemy.
func update_intent_display() -> void:
	_update_intent_display()


## Damage the player would take from `action` right now, computed by the
## shared pipeline in preview mode (the same calculation the attack uses).
## Before the battle attaches this enemy, the move's printed amount.
func intent_attack_damage(action: Dictionary) -> int:
	if combat != null:
		return ENEMY_TURN.intent_damage(combat, creature, action)
	return int(action.get("amount", 0))


## Three tiers classify the complete projected move, including repeats.
## The combat pipeline still supplies one projected hit; UI never edits it.
static func attack_intent_tier(total_damage: int) -> int:
	if total_damage < 5:
		return 1
	if total_damage < 20:
		return 2
	return 3


func _attack_intent_entry(action: Dictionary) -> Dictionary:
	var damage := intent_attack_damage(action)
	# Existing moves are single hits. Optional `hits` is display metadata for a
	# multi-hit move; `attack_all` means targets, never an implicit repeat count.
	var hits := maxi(1, int(action.get("hits", 1)))
	return {
		"kind": "Attack",
		"texture": INTENT_ATTACK_TEXTURES[attack_intent_tier(damage * hits) - 1],
		"value": "%d×%d" % [damage, hits] if hits > 1 else str(damage),
	}


func _intent_entry(kind: String, texture: Texture2D, value: String = "") -> Dictionary:
	return {"kind": kind, "texture": texture, "value": value}


func _intent_entries(action: Dictionary) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var action_type := str(action.get("type", ""))
	match action_type:
		"attack", "attack_ramp", "attack_all":
			entries.append(_attack_intent_entry(action))
		"attack_status":
			entries.append(_attack_intent_entry(action))
			entries.append(_intent_entry("Debuff", INTENT_ICON_DEBUFF))
		"block", "breakable_block":
			entries.append(_intent_entry("Block", INTENT_ICON_BLOCK, str(int(action.get("amount", 0)))))
		"reflective_plating":
			entries.append(_intent_entry("Block", INTENT_ICON_BLOCK, str(int(action.get("amount", 0)))))
			entries.append(_intent_entry("Buff", INTENT_ICON_BUFF, str(int(action.get("thorns", 0)))))
		"heal":
			var heal_amount := int(action.get("amount", 0))
			entries.append(_intent_entry("Heal", INTENT_ICON_HEAL, str(heal_amount) if heal_amount > 0 else ""))
		"buff", "buff_self":
			var amount := int(action.get("amount", action.get("stacks", 0)))
			entries.append(_intent_entry("Buff", INTENT_ICON_BUFF, str(amount) if amount > 0 else ""))
		"add_curse":
			entries.append(_intent_entry("CardDebuff", INTENT_ICON_CARD_DEBUFF))
		"death_blow":
			entries.append(_intent_entry("DeathBlow", INTENT_ICON_DEATH_BLOW))
		"sleep":
			entries.append(_intent_entry("Sleep", INTENT_ICON_SLEEP))
		"status":
			entries.append(_intent_entry("Status", INTENT_ICON_STATUS, str(int(action.get("stacks", 0)))))
		"stun":
			entries.append(_intent_entry("Stun", INTENT_ICON_STUN))
		"card_debuff":
			entries.append(_intent_entry("CardDebuff", INTENT_ICON_CARD_DEBUFF))
		"telegraph":
			entries.append(_intent_entry("Charge", INTENT_ICON_CHARGE))
		"summon":
			entries.append(_intent_entry("Summon", INTENT_ICON_SUMMON))
		"escape":
			entries.append(_intent_entry("Escape", INTENT_ICON_ESCAPE))
		_:
			entries.append(_intent_entry("Unknown", INTENT_ICON_UNKNOWN))
	return entries


func _add_intent_cell(entry: Dictionary, index: int) -> Control:
	var cell := Control.new()
	cell.name = "Intent%s" % entry["kind"]
	var is_attack_or_block: bool = entry["kind"] in ["Attack", "Block"]
	cell.custom_minimum_size = ATTACK_BLOCK_CELL_SIZE if is_attack_or_block else COMPACT_INTENT_CELL_SIZE
	cell.size_flags_vertical = Control.SIZE_SHRINK_END
	cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.modulate.a = 0.0
	cell.set_meta("fade_elapsed", 0.0)
	cell.set_meta("fade_from", 0.0)
	cell.set_meta("fade_to", 1.0)
	cell.set_meta("fade_duration", INTENT_APPEAR_SECONDS)
	cell.set_meta("intent_phase", float(index) * INTENT_PHASE_STEP)

	var floating := Control.new()
	floating.name = "Floating"
	floating.size = cell.custom_minimum_size
	floating.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(floating)
	var icon := TextureRect.new()
	icon.name = "Icon"
	icon.size = Vector2.ONE * cell.custom_minimum_size.x
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	floating.add_child(icon)

	var label := Label.new()
	label.name = "IntentValue"
	if is_attack_or_block:
		# Damage sits left of the hilt. Block is centered below the shield.
		label.position = Vector2(-35, 53) if entry["kind"] == "Attack" else Vector2(-16, 70)
		label.size = Vector2(120, 36)
		label.add_theme_font_override("font", T.combat_font(700))
		label.add_theme_font_size_override("font_size", 26)
		label.add_theme_color_override("font_outline_color", Color("#203645") if entry["kind"] == "Block" else Color(0, 0, 0, 0.5))
		label.add_theme_color_override("font_color", Color("#FFF6E2"))
	else:
		label.position = Vector2(-12, 42)
		label.size = Vector2(76, 28)
		label.add_theme_font_size_override("font_size", 22)
		label.add_theme_color_override("font_outline_color", T.COMBAT_TRACK_BG)
		label.add_theme_color_override("font_color", Color.WHITE)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_constant_override("outline_size", 4 if entry["kind"] == "Block" else 12)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	floating.add_child(label)

	# Install the complete new visual before the cell can enter a drawn frame.
	_update_intent_cell(cell, entry)
	_intent_cells.add_child(cell, true)
	_active_intents.append(cell)
	return cell


func _update_intent_cell(cell: Control, entry: Dictionary) -> void:
	var floating := cell.get_node("Floating") as Control
	(floating.get_node("Icon") as TextureRect).texture = entry["texture"]
	var label := floating.get_node("IntentValue") as Label
	label.text = entry["value"]
	label.visible = not label.text.is_empty()


func _retire_intent_cells() -> void:
	for cell in _active_intents:
		# Leave the layout while preserving the outgoing slot position and phase.
		# Its icon and value belong to the old move until the exit fade finishes.
		cell.reparent(_intent_bg)
		cell.name = "Retiring%s" % cell.name
		cell.set_meta("fade_elapsed", 0.0)
		cell.set_meta("fade_from", cell.modulate.a)
		cell.set_meta("fade_to", 0.0)
		cell.set_meta("fade_duration", INTENT_DISAPPEAR_SECONDS)
		_retiring_intents.append(cell)
	_active_intents.clear()


func _update_intent_display() -> void:
	var next := peek_next_action()
	if next.get("type") != "telegraph" and not next.get("interruptible", false):
		if _rig and _rig.action == "telegraph":
			_rig.play("idle")
		elif _sprite and _sprite.animation == &"charge":
			_show_rest_pose()
	if not _intent_cells:
		return
	var entries := _intent_entries(next)
	# A move change reveals a new ordered group even when its kinds match.
	# Status-only prediction refreshes keep the current slots and fade progress.
	if next != _displayed_intent_action:
		_retire_intent_cells()
		_displayed_intent_action = next.duplicate(true)
	for idx in range(entries.size()):
		if idx >= _active_intents.size():
			_add_intent_cell(entries[idx], idx)
		else:
			_update_intent_cell(_active_intents[idx], entries[idx])
	_intent_tooltip = intent_text(next)
	_update_intent_float_positions()


## Plain-language description of an action (the intent tooltip, and the
## interrupt message): core/combat/intents.gd with this enemy's attack damage.
func intent_text(next: Dictionary, with_tips: bool = true) -> String:
	return INTENTS.text(next, intent_attack_damage(next), with_tips)


func _start_intent_float_anim() -> void:
	_intent_time = 0.0
	_update_intent_float_positions()


func _process(delta: float) -> void:
	_breathe(delta)
	if not _intent_bg:
		return
	_intent_time = fmod(_intent_time + delta, INTENT_BOB_PERIOD)
	for cell in _active_intents:
		_advance_intent_fade(cell, delta)
	for idx in range(_retiring_intents.size() - 1, -1, -1):
		var cell := _retiring_intents[idx]
		_advance_intent_fade(cell, delta)
		if float(cell.get_meta("fade_elapsed")) >= INTENT_DISAPPEAR_SECONDS:
			_retiring_intents.remove_at(idx)
			cell.queue_free()
	_update_intent_float_positions()


## Rest-pose breathing: stretch scale.y and shift the texture offset so the feet
## (the canvas bottom) stay planted. Paused while authored frames play.
func _breathe(delta: float) -> void:
	if _rig:
		return
	if _breath_scale <= 0.0 or not is_instance_valid(_sprite) or _sprite.sprite_frames == null:
		return
	if _sprite.is_playing():
		_sprite.scale.y = _breath_scale
		_sprite.offset.y = 0.0
		return
	_breath_time = fmod(_breath_time + delta, _breath_period)
	var stretch := BREATH_STRETCH * (0.5 - 0.5 * cos(TAU * _breath_time / _breath_period))
	var scale_y := _breath_scale * (1.0 + stretch)
	_sprite.scale.y = scale_y
	var tex := _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame)
	var feet := float(tex.get_height()) * 0.5 if tex != null else 0.0
	_sprite.offset.y = feet * (_breath_scale / scale_y - 1.0)


func _advance_intent_fade(cell: Control, delta: float) -> void:
	var duration := float(cell.get_meta("fade_duration"))
	var elapsed := minf(float(cell.get_meta("fade_elapsed")) + delta, duration)
	cell.set_meta("fade_elapsed", elapsed)
	cell.modulate.a = lerpf(float(cell.get_meta("fade_from")), float(cell.get_meta("fade_to")), elapsed / duration)


func _update_intent_float_positions() -> void:
	if not _intent_bg:
		return
	# Combat pulses can scale the actor and its ancestors. Measure the complete
	# bob envelope in viewport space, then move only the badge by the inverse
	# transformed shortfall. A pixel of clearance absorbs transform rounding.
	var actor_to_viewport := get_global_transform_with_canvas()
	var bob_bounds := Rect2(
		_intent_anchor + Vector2(0.0, INTENT_BOB_BASE - INTENT_BOB_AMPLITUDE),
		Vector2(INTENT_BADGE_WIDTH, INTENT_BADGE_HEIGHT + INTENT_BOB_AMPLITUDE * 2.0)
	)
	var viewport_bounds: Rect2 = actor_to_viewport * bob_bounds
	var shortfall := float(RUN_TOP_BAR.BAR_HEIGHT) + 1.0 - viewport_bounds.position.y
	_intent_bg.position = _intent_anchor
	if shortfall > 0.0 and not is_zero_approx(actor_to_viewport.determinant()):
		var viewport_to_actor := actor_to_viewport.affine_inverse()
		_intent_bg.position += viewport_to_actor * Vector2(0.0, shortfall) - viewport_to_actor.origin
	var cells: Array = _active_intents + _retiring_intents
	for cell in cells:
		var floating := cell.get_node("Floating") as Control
		var phase := float(cell.get_meta("intent_phase", 0.0))
		floating.position.y = INTENT_BOB_BASE - sin(_intent_time * TAU / INTENT_BOB_PERIOD + phase) * INTENT_BOB_AMPLITUDE


# ─── Combat ───────────────────────────────────────────────────────────────────


## Hit feedback for a hit already applied to the creature (`result`:
## core/combat/damage_result.gd).
func play_hit(result: Object, feedback_tags: Dictionary = {}) -> void:
	var scene := COMBAT_FEEDBACK_CONTROLLER.scene_root_for(self)
	var controller: Node = COMBAT_FEEDBACK_CONTROLLER.ensure(scene)
	if controller:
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
		var contact := get_hit_global_position()
		var hit_vfx := str(feedback_tags.get("vfx", HIT_SPARK.KIND_SHOT))
		if result.blocked > 0 and is_instance_valid(_hud):
			_hud.play_block_impact(result.block_broken, feedback_tags.get("source", "") != "status", result.hp_lost)
		if result.hp_lost > 0:
			_play_hit_audio(profile, feedback_tags)
		var source = result.source
		if (hit_vfx == HIT_SPARK.KIND_SHOT and feedback_tags.get("source") == "player"
				and source and source.is_card() and source.card_type() == "attack"
				and source.card.requires_enemy_target()):
			if result.hp_lost > 0:
				hit_vfx = HIT_SPARK.KIND_LASER
				_play_laser_contact(contact)
			elif result.blocked > 0:
				hit_vfx = HIT_SPARK.KIND_DEFLECTION
		var reaction_target: Node2D = _sprite if is_instance_valid(_sprite) else self
		if _rig:
			reaction_target = _rig
			if result.armor_broken:
				_rig.react("armor_break")
			elif result.hp_lost > 0:
				_rig.react("hit")
			elif result.blocked > 0:
				_rig.react("blocked")
		await controller.call(
			"play_hit", scene, reaction_target, contact, result.hp_lost, result.blocked, profile, func(): pass,
			hit_vfx, result.killed and is_finishing_blow(), controller.outward_for(scene, self, result, 1.0), self
		)
	if result.armor_broken and not result.killed and is_instance_valid(self):
		_play_armor_break_reaction()


## A status-only shot marks the applied effect without inventing an HP hit.
func play_status_contact(status: String) -> void:
	var scene := COMBAT_FEEDBACK_CONTROLLER.scene_root_for(self)
	var kind := HIT_SPARK.KIND_SHOCK if status == "short_circuit" else HIT_SPARK.KIND_LASER
	var spark := HIT_SPARK.spawn(scene, get_hit_global_position(), kind, 0.45)
	HIT_SPARK.follow_surface(spark, self, _rig if _rig else _sprite)


## A company laser briefly lights the paint around its contact point. The
## material follows the live frame and recoil, including during repeated hits.
func _play_laser_contact(contact: Vector2) -> void:
	if Settings.reduce_flash or not is_instance_valid(_sprite) or _laser_contact == null:
		return
	var frame := _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame)
	if frame == null:
		return
	if _laser_contact_tween:
		_laser_contact_tween.kill()
	if _rig:
		_laser_contact.set_shader_parameter("on_skinned_painting", true)
		_laser_contact.set_shader_parameter("contact_local", _rig.contact_on_painting())
	else:
		_laser_contact.set_shader_parameter("contact_local", _sprite.to_local(contact))
	_laser_contact.set_shader_parameter("radius", minf(frame.get_width(), frame.get_height()) * 0.34)
	_laser_contact.set_shader_parameter("phase", 0.0)
	_laser_contact_tween = _sprite.create_tween()
	_laser_contact_tween.tween_property(_laser_contact, "shader_parameter/phase", 1.0, LASER_CONTACT_SECONDS)


## True when this enemy dying ends the fight's big beat: it is a boss, or no other
## enemy on the field is still alive. Its kill gets the longer finisher hold.
func is_finishing_blow() -> bool:
	if is_boss:
		return true
	var parent := get_parent()
	if parent == null:
		return true
	for other in parent.get_children():
		if other == self or other.is_queued_for_deletion():
			continue
		var other_creature = other.get("creature")
		if other_creature != null and other_creature.is_alive():
			return false
	return true


func _on_healed(amount: int) -> void:
	var scene := COMBAT_FEEDBACK_CONTROLLER.scene_root_for(self) if is_inside_tree() else null
	if scene:
		DAMAGE_NUMBER.spawn_heal(scene, get_hit_global_position(), amount)


## Direct HP loss already applied: a floating damage number.
func play_hp_loss(amount: int) -> void:
	var scene := get_tree().current_scene if is_inside_tree() else null
	if scene:
		DAMAGE_NUMBER.spawn(scene, get_hit_global_position(), amount)


## The creature died (once): death sound, a dissolving snapshot of the body
## stays behind, and the view itself leaves at once.
func play_death() -> void:
	if _death_settled:
		return
	_death_settled = true
	AudioManager.play_sfx("enemy_death")
	if _rig:
		ENEMY_DEATH_VFX.spawn_painting(self, _rig.frozen_painting(), _rig.global_transform)
	else:
		ENEMY_DEATH_VFX.spawn(self, _sprite)
	# The shadow stays on the floor and fades with the dissolving body.
	if is_instance_valid(_contact_shadow) and get_parent():
		_contact_shadow.leave_behind(
			get_parent().get_parent(), ENEMY_DEATH_VFX.DELAY_SECONDS + ENEMY_DEATH_VFX.DISSOLVE_SECONDS
		)
	queue_free()


func _play_armor_break_reaction() -> void:
	if _rig:
		return  # Its shield already opened at the hit boundary.
	if not _sprite or not is_instance_valid(_sprite):
		return
	var tw := create_tween()
	var flash := Color(1.5, 0.62, 0.38)
	if Settings.reduce_flash:
		flash = Color.WHITE.lerp(flash, 0.35)
	tw.tween_property(_sprite, "modulate", flash, 0.08)
	tw.tween_property(_sprite, "modulate", Color.WHITE, 0.18)


func _play_hit_audio(profile: String, feedback_tags: Dictionary) -> void:
	if str(feedback_tags.get("source", "")) == "status":
		return
	var pitch := 0.84 if profile in ["heavy", "kill"] else 1.0
	AudioManager.play_sfx("attack_hit", 0.0, pitch, 0.04)
	if bool(feedback_tags.get("critical", false)):
		AudioManager.play_sfx("crit", -1.5, 1.0, 0.0)


func _refresh_hud() -> void:
	if _hud and is_instance_valid(_hud):
		_hud.update_stats(health, max_health, block)


func get_status_stacks(status_name: String) -> int:
	return creature.get_status_stacks(status_name)


# ─── Animation Helpers ────────────────────────────────────────────────────────


func play_body_action(kind: String) -> bool:
	if _rig:
		if not _rig.can_play(kind):
			return false
		_rig.play(kind)
		return true
	if _sprite and kind == "telegraph" and _sprite.sprite_frames.has_animation(&"charge"):
		_sprite.play(&"charge")
		return true
	if _sprite and kind == "interrupt" and _sprite.animation == &"charge":
		_show_rest_pose()
	return false


func has_attack_animation() -> bool:
	return (
		_sprite
		and is_instance_valid(_sprite)
		and _sprite.sprite_frames.has_animation("attack")
		and _sprite.sprite_frames.get_frame_count("attack") > 0
	)


## Play the attack animation once, then return to the static rest pose.
func play_attack() -> void:
	if _rig:
		_contact_sent = false
		_rig.play("attack")
		return
	if not has_attack_animation():
		emit_signal("attack_animation_finished")
		return
	if not _sprite.animation_finished.is_connected(_on_attack_finished):
		_sprite.animation_finished.connect(_on_attack_finished, CONNECT_ONE_SHOT)
	if not _sprite.frame_changed.is_connected(_on_attack_frame_changed):
		_sprite.frame_changed.connect(_on_attack_frame_changed)
	_contact_sent = false
	var animation := &"attack"
	if _sprite.animation == &"charge" and _sprite.sprite_frames.has_animation(CHARGED_THROW):
		animation = CHARGED_THROW
	_sprite.stop()
	_sprite.play(animation, COMBAT_FX.ATTACK_PLAYBACK_RATE)


func _on_attack_frame_changed() -> void:
	if _sprite.animation not in [&"attack", CHARGED_THROW] or not _sprite.is_playing():
		return
	var frame := _sprite.frame
	if _authored_contact_index >= 0:
		# The authored cels include the wind-up, strike and recoil.
		if frame >= _authored_contact_index:
			_send_contact()
		return
	if frame == ATTACK_CONTACT_FRAME - 1:
		_move_sprite_x(_sprite_rest_x + WINDUP_PIXELS, float(ATTACK_FRAME_SECONDS[frame]), Tween.TRANS_SINE)
	elif frame == ATTACK_CONTACT_FRAME:
		# Damage lands when the lunge reaches the player, not as it sets off.
		_move_sprite_x(_sprite_rest_x - LUNGE_PIXELS, LUNGE_SECONDS, Tween.TRANS_QUAD)
		_attack_tween.tween_callback(_send_contact)
	elif frame > ATTACK_CONTACT_FRAME:
		_send_contact()
		_move_sprite_x(_sprite_rest_x, float(ATTACK_FRAME_SECONDS[mini(frame, ATTACK_FRAME_SECONDS.size() - 1)]), Tween.TRANS_BACK)


func _move_sprite_x(x: float, seconds: float, trans: Tween.TransitionType) -> void:
	if _attack_tween and _attack_tween.is_valid():
		_attack_tween.kill()
	_attack_tween = create_tween().set_speed_scale(COMBAT_FX.ATTACK_PLAYBACK_RATE)
	_attack_tween.tween_property(_sprite, "position:x", x, seconds).set_trans(trans).set_ease(Tween.EASE_OUT)


func _send_contact() -> void:
	if _contact_sent:
		return
	_contact_sent = true
	attack_contact.emit()


func _on_attack_finished() -> void:
	if _sprite.frame_changed.is_connected(_on_attack_frame_changed):
		_sprite.frame_changed.disconnect(_on_attack_frame_changed)
	if _attack_tween and _attack_tween.is_valid():
		_attack_tween.kill()
	_sprite.position.x = _sprite_rest_x
	_send_contact()
	_show_rest_pose()
	emit_signal("attack_animation_finished")


func _show_rest_pose() -> void:
	if not _sprite or not is_instance_valid(_sprite):
		return
	if (
		not _sprite.sprite_frames.has_animation("attack")
		or _sprite.sprite_frames.get_frame_count("attack") == 0
	):
		return
	_sprite.play("attack")
	_sprite.pause()
	_sprite.frame = 0

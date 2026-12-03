## CharacterHUD — independently readable HP, delayed damage, Block and statuses.
extends Control
class_name CharacterHUD

const HP_FRAME_TEXTURE = preload("uid://b2u0iqtxuidao")  # res://battle_scene/assets/images/ui/combat/hp_frame.png
const HP_TRACK_TEXTURE = preload("uid://gv1jempqnjx")  # res://battle_scene/assets/images/ui/combat/hp_track.png
const HP_FILL_TEXTURE = preload("uid://d2155rjnybhx8")  # res://battle_scene/assets/images/ui/combat/hp_fill.png
const HP_LOSS_TEXTURE = preload("uid://dhfm1ghrfe5f2")  # res://battle_scene/assets/images/ui/combat/hp_loss.png
const BLOCK_BADGE_TEXTURE = preload("uid://cgifa8t5ypwb4")  # res://battle_scene/assets/images/ui/combat/intents/block.png
const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const STATUS_BADGES_VIEW = preload("uid://3i0uuprky2dc")  # res://ui/battle/status_badges_view.gd
const HP_SIZE := Vector2(250, 16)
const HP_INSET := Vector2(5, 3)
const MIN_LIVING_FILL := 12.0
const HP_NORMAL := Color("#f1373e")
const HP_GUARDED := Color("#3b6fa3")
const RIM_NORMAL := Color("#9097a2")
const RIM_GUARDED := Color("#b4e2ff")
const INK_NORMAL := Color("#541d26")
const INK_GUARDED := Color("#1b3045")
const BLOCK_SIZE := Vector2(40, 42)
const BLOCK_POSITION := Vector2(-20, -13)
const HP_LOSS_HOLD_SECONDS := 1.0
const HP_ECHO_SECONDS := 1.0


@export var max_health: int = 100
@export var current_health: int = 100
@export var current_block: int = 0
# Retained for callers which position this HUD from its dimensions.
@export var bar_width: int = 250
@export var bar_height: int = 16
@export var is_player_hud: bool = false

var _hp_frame: TextureRect
var _hp_track: TextureRect
var _hp_bar: TextureProgressBar
var _hp_loss: TextureProgressBar
var _hp_label: Label
var _block_badge: TextureRect
var _block_label: Label
var _block_break: TextureRect
var _status_badges: HFlowContainer
var _creature: Object = null
var _has_initialized_stats := false
# Store HP rather than a fraction so changing maximum HP cannot leave a tween
# heading towards a fraction calculated for the previous maximum.
var _hp_echo_health := 0.0
var _hp_echo_tween: Tween
var _block_appear_tween: Tween
var _block_break_tween: Tween


func _ready() -> void:
	_build_ui()
	update_stats(current_health, max_health, current_block)
	_on_creature_status_changed()


func _build_ui() -> void:
	bar_width = int(HP_SIZE.x)
	bar_height = int(HP_SIZE.y)
	size = HP_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_hp_frame = _texture_rect("HpFrame", HP_FRAME_TEXTURE, HP_SIZE)
	add_child(_hp_frame)

	_hp_track = _texture_rect("HpTrack", HP_TRACK_TEXTURE, HP_SIZE)
	_hp_track.show_behind_parent = true
	_hp_frame.add_child(_hp_track)

	_hp_loss = _health_fill("HpLoss", HP_LOSS_TEXTURE)
	_hp_frame.add_child(_hp_loss)
	_hp_bar = _health_fill("HpBar", HP_FILL_TEXTURE)
	_hp_frame.add_child(_hp_bar)

	# Both readouts use the same bold variable-font instance, with a 1 px glyph gap.
	var numerals := FontVariation.new()
	numerals.base_font = T.COMBAT_FONT_SRC
	var weight_tag := TextServerManager.get_primary_interface().name_to_tag("wght")
	numerals.variation_opentype = {weight_tag: 700}
	numerals.spacing_glyph = 1
	_hp_label = _number_label("HpLabel", numerals, 4)
	_hp_label.position = Vector2(0, -12)
	_hp_label.size = Vector2(HP_SIZE.x, 40)
	_hp_frame.add_child(_hp_label)

	_block_badge = TextureRect.new()
	_block_badge.name = "BlockBadge"
	var cropped_badge := AtlasTexture.new()
	cropped_badge.atlas = BLOCK_BADGE_TEXTURE
	cropped_badge.region = Rect2(15, 10, 98, 101)
	cropped_badge.filter_clip = true
	_block_badge.texture = cropped_badge
	_block_badge.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_block_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_block_badge.position = BLOCK_POSITION
	_block_badge.custom_minimum_size = Vector2.ZERO
	_block_badge.size = BLOCK_SIZE
	_block_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_block_badge.visible = false
	add_child(_block_badge)

	_block_label = _number_label("BlockLabel", numerals, 3)
	_block_label.position = Vector2(0, -2)
	_block_label.size = BLOCK_SIZE
	_block_label.add_theme_color_override("font_outline_color", INK_GUARDED)
	_block_badge.add_child(_block_label)

	_status_badges = HFlowContainer.new()
	_status_badges.name = "StatusBadges"
	_status_badges.position = Vector2(0, 30)
	_status_badges.size = Vector2(HP_SIZE.x, 40)
	_status_badges.alignment = FlowContainer.ALIGNMENT_CENTER
	_status_badges.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_badges.add_theme_constant_override("h_separation", 0)
	_status_badges.add_theme_constant_override("v_separation", 4)
	add_child(_status_badges)


func _number_label(node_name: String, face: Font, outline: int) -> Label:
	var label := Label.new()
	label.name = node_name
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", face)
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", Color("#fff6e2"))
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.25))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.add_theme_constant_override("outline_size", outline)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _texture_rect(node_name: String, texture: Texture2D, dimensions: Vector2) -> TextureRect:
	var image := TextureRect.new()
	image.name = node_name
	image.texture = texture
	image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.size = dimensions
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return image


func _health_fill(node_name: String, texture: Texture2D) -> TextureProgressBar:
	var fill := TextureProgressBar.new()
	fill.name = node_name
	fill.texture_progress = texture
	fill.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	fill.step = 0.0
	fill.position = HP_INSET
	fill.size = HP_SIZE - 2.0 * HP_INSET
	fill.show_behind_parent = true
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return fill


## Follow `creature` (core/combat/creature.gd): HP, Block and status badges
## refresh when it announces a change.
func bind(creature: Object) -> void:
	_creature = creature
	creature.health_changed.connect(_on_creature_changed.unbind(1))
	creature.block_changed.connect(_on_creature_changed.unbind(1))
	creature.status_changed.connect(_on_creature_status_changed)
	_on_creature_status_changed()


func _on_creature_changed() -> void:
	if _creature != null:
		update_stats(_creature.health, _creature.max_health, _creature.block)


func _on_creature_status_changed() -> void:
	if _creature != null and _status_badges != null:
		STATUS_BADGES_VIEW.rebuild(_status_badges, _creature.status_system.snapshot())


## Synchronize a newly restored combat state without presenting it as damage,
## healing or Block feedback. Subsequent update_stats calls animate normally.
func snap_stats(hp: int, max_hp: int, blk: int) -> void:
	current_health = maxi(0, hp)
	max_health = maxi(1, max_hp)
	current_block = maxi(0, blk)
	if not _hp_bar:
		return
	for transition in [_hp_echo_tween, _block_appear_tween]:
		if transition != null:
			transition.kill()
	_hp_echo_tween = null
	_block_appear_tween = null
	_cancel_block_break()
	_hp_bar.ratio = _visible_ratio(current_health)
	_set_echo_health(float(current_health))
	_update_value_labels()
	_block_badge.position = BLOCK_POSITION
	_block_badge.modulate.a = 1.0
	_block_badge.visible = current_block > 0
	_has_initialized_stats = true


func update_stats(hp: int, max_hp: int, blk: int) -> void:
	var previous_health := current_health
	var previous_block := current_block
	current_health = maxi(0, hp)
	max_health = maxi(1, max_hp)
	current_block = maxi(0, blk)
	if not _hp_bar:
		return
	_update_value_labels()
	if not _has_initialized_stats:
		snap_stats(current_health, max_health, current_block)
		return

	# Only the damage trail eases. The foreground always shows the settled HP.
	_hp_bar.ratio = _visible_ratio(current_health)
	_set_echo_health(_hp_echo_health)
	if current_health != previous_health:
		_refresh_health_echo(previous_health)
	_refresh_block(previous_block)


func _update_value_labels() -> void:
	var guarded := current_block > 0
	_hp_frame.self_modulate = RIM_GUARDED if guarded else RIM_NORMAL
	_hp_bar.tint_progress = HP_GUARDED if guarded else HP_NORMAL
	_hp_label.add_theme_color_override("font_outline_color", INK_GUARDED if guarded else INK_NORMAL)
	_hp_label.text = "%d/%d" % [current_health, max_health]
	_block_label.text = str(current_block)
	var face := _block_label.get_theme_font("font")
	var width := face.get_string_size(_block_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	_block_label.add_theme_font_size_override("font_size", mini(24, floori(24 * (BLOCK_SIZE.x - 4.0) / maxf(width, 1.0))))


func _visible_ratio(value: float) -> float:
	if current_health <= 0 or value <= 0:
		return 0.0
	return maxf(value / float(max_health), MIN_LIVING_FILL / _hp_bar.size.x)


func _set_echo_health(value: float) -> void:
	_hp_echo_health = value
	_hp_loss.ratio = _visible_ratio(value)


func _refresh_health_echo(previous_health: int) -> void:
	if _hp_echo_tween != null:
		_hp_echo_tween.kill()
		_hp_echo_tween = null
	if current_health <= 0:
		_set_echo_health(0)
		return
	if current_health < previous_health:
		_set_echo_health(maxf(_hp_echo_health, float(previous_health)))
	_hp_echo_tween = create_tween()
	if current_health < _hp_echo_health:
		_hp_echo_tween.tween_interval(HP_LOSS_HOLD_SECONDS)
	_hp_echo_tween.tween_method(
		_set_echo_health, _hp_echo_health, float(current_health), HP_ECHO_SECONDS
	).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_hp_echo_tween.tween_callback(func(): _hp_echo_tween = null)


func _refresh_block(previous_block: int) -> void:
	if current_block > 0:
		_cancel_block_break()
		_block_badge.visible = true
		if previous_block <= 0:
			_appear_block()
	elif previous_block > 0:
		if _block_appear_tween != null:
			_block_appear_tween.kill()
			_block_appear_tween = null
		_block_badge.visible = false
		_show_block_break()


func _appear_block() -> void:
	if _block_appear_tween != null:
		_block_appear_tween.kill()
	_block_badge.position = BLOCK_POSITION - Vector2(0, 20)
	_block_badge.modulate.a = 0.0
	_block_appear_tween = create_tween().set_parallel()
	_block_appear_tween.tween_property(
		_block_badge, "modulate:a", 1.0, 0.5
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_block_appear_tween.tween_property(
		_block_badge, "position", BLOCK_POSITION, 0.5
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _cancel_block_break() -> void:
	if _block_break_tween != null:
		_block_break_tween.kill()
	_block_break_tween = null
	if is_instance_valid(_block_break):
		remove_child(_block_break)
		_block_break.queue_free()
	_block_break = null


## A hit supplies sound and a nudge. The positive-to-zero transition owns the fragments.
func play_block_impact(broken: bool, audible := true, hp_lost := 0) -> void:
	if audible:
		AudioManager.play_sfx("block_break" if broken and hp_lost > 0 else "block_hit", -2.0, 1.0, 0.03)
	if _block_appear_tween != null:
		_block_appear_tween.kill()
		_block_appear_tween = null
	if broken or current_block <= 0:
		return
	_block_badge.modulate.a = 1.0
	_block_badge.position = BLOCK_POSITION + Vector2(0, 4)
	_block_appear_tween = create_tween()
	_block_appear_tween.tween_property(_block_badge, "position", BLOCK_POSITION, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _show_block_break() -> void:
	_cancel_block_break()
	_block_break = _block_badge.duplicate() as TextureRect
	_block_break.texture = null
	_block_break.name = "BlockBreak"
	_block_break.position = BLOCK_POSITION
	_block_break.pivot_offset = BLOCK_SIZE * 0.5
	_block_break.modulate.a = 1.0
	_block_break.visible = true
	add_child(_block_break)
	_block_break_tween = create_tween().set_parallel()
	var badge_atlas := _block_badge.texture as AtlasTexture
	var source_half := Vector2(badge_atlas.region.size.x * 0.5, badge_atlas.region.size.y)
	var display_half := Vector2(BLOCK_SIZE.x * 0.5, BLOCK_SIZE.y)
	for index in 2:
		var half := AtlasTexture.new()
		half.atlas = badge_atlas.atlas
		half.region = Rect2(badge_atlas.region.position + Vector2(index * source_half.x, 0), source_half)
		half.filter_clip = true
		var piece := _texture_rect("LeftHalf" if index == 0 else "RightHalf", half, display_half)
		piece.position.x = index * display_half.x
		piece.pivot_offset = display_half * 0.5
		_block_break.add_child(piece)
		_block_break.move_child(piece, index)
		var direction := -1.0 if index == 0 else 1.0
		_block_break_tween.tween_property(piece, "position:x", piece.position.x + direction * 14.0, 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_block_break_tween.tween_property(piece, "position:y", 10.0, 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_block_break_tween.tween_property(piece, "rotation", direction * 0.36, 0.40)
	_block_break_tween.tween_property(_block_break.get_node("BlockLabel"), "modulate:a", 0.0, 0.12)
	_block_break_tween.tween_property(_block_break, "modulate:a", 0.0, 0.25).set_delay(0.35)
	_block_break_tween.chain().tween_callback(_cancel_block_break)

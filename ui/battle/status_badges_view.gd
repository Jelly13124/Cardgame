extends RefCounted

## Status badges under a creature's health bar (STS2 NPowerContainer): one icon
## per active status with its stack count and a tooltip.

const STATUS_EFFECTS = preload("uid://cq4eulp4ci8is")  # res://core/combat/status_effects.gd
const STATUS_ICON_DIR := "res://battle_scene/assets/images/ui/status/"
const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const STATUS_ICON_SIZE := 40.0
const STATUS_BADGE_SIZE := Vector2(48, 40)


class StatusBadge:
	extends Control
	var status: String
	var stacks: int
	var pulse: Tween


## Keep each surviving status in its existing slot. Only the icon whose count
## changed pulses; the tooltip and hitbox stay put while it moves.
static func rebuild(container: Node, statuses: Dictionary) -> void:
	if container == null or not is_instance_valid(container):
		return
	var existing := {}
	for badge: StatusBadge in container.get_children():
		if int(statuses.get(badge.status, 0)) > 0:
			existing[badge.status] = badge
		else:
			container.remove_child(badge)
			badge.queue_free()
	for status_name in statuses:
		var stacks: int = int(statuses[status_name])
		if stacks <= 0:
			continue
		var badge: StatusBadge = existing.get(status_name)
		if badge == null:
			badge = _make_status_badge(status_name)
			container.add_child(badge)
		elif badge.stacks == stacks:
			continue
		badge.stacks = stacks
		badge.get_node("StackCount").text = str(stacks)
		Tooltip.bind_hover(badge, _tooltip(status_name, stacks))
		var art := badge.get_child(0) as Control
		art.pivot_offset = art.size * 0.5
		if badge.pulse:
			badge.pulse.kill()
		art.scale = Vector2.ONE
		badge.pulse = badge.create_tween()
		badge.pulse.tween_property(art, "scale", Vector2.ONE * 1.24, 0.07)
		badge.pulse.tween_property(art, "scale", Vector2.ONE, 0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


static func _tooltip(status_name: String, stacks: int) -> String:
	var human_name: String = STATUS_EFFECTS.format_name_localized(status_name)
	var desc_key := "UI_COMBAT_STATUS_%s_DESC" % str(status_name).to_upper()
	var desc: String = TranslationServer.translate(desc_key)
	if desc == desc_key:
		desc = STATUS_EFFECTS.status_description(status_name)
	if desc != "":
		return TranslationServer.translate("UI_COMBAT_STATUS_TIP").format(
			{"name": human_name, "n": stacks, "desc": desc}
		)
	return TranslationServer.translate("UI_COMBAT_STATUS_TIP_NO_DESC").format(
		{"name": human_name, "n": stacks}
	)


static func _make_status_badge(status_name: String) -> StatusBadge:
	var badge := StatusBadge.new()
	badge.status = status_name
	badge.custom_minimum_size = STATUS_BADGE_SIZE
	badge.size = STATUS_BADGE_SIZE
	badge.mouse_filter = Control.MOUSE_FILTER_PASS

	var icon_texture := _load_status_icon(status_name)
	if icon_texture:
		var icon = TextureRect.new()
		icon.name = "Icon"
		icon.texture = icon_texture
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.size = Vector2(STATUS_ICON_SIZE, STATUS_ICON_SIZE)
		badge.add_child(icon)
	else:
		var fallback = Label.new()
		fallback.name = "Fallback"
		fallback.text = STATUS_EFFECTS.status_label(status_name)
		fallback.add_theme_font_size_override("font_size", 18)
		fallback.add_theme_color_override("font_color", STATUS_EFFECTS.status_color(status_name))
		fallback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fallback.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		fallback.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fallback.set_anchors_preset(Control.PRESET_FULL_RECT)
		badge.add_child(fallback)

	var stack_label = Label.new()
	stack_label.name = "StackCount"
	stack_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	stack_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	stack_label.add_theme_font_override("font", T.combat_font(700))
	stack_label.add_theme_font_size_override("font_size", 18)
	stack_label.add_theme_color_override("font_color", T.COMBAT_STATUS_TEXT)
	stack_label.add_theme_color_override("font_outline_color", T.COMBAT_STATUS_OUTLINE)
	stack_label.add_theme_constant_override("outline_size", 10)
	stack_label.anchor_left = 0.0
	stack_label.anchor_top = 0.0
	stack_label.anchor_right = 1.0
	stack_label.anchor_bottom = 1.0
	stack_label.offset_left = 0.0
	stack_label.offset_top = 0.0
	stack_label.offset_right = 0.0
	stack_label.offset_bottom = 0.0
	badge.add_child(stack_label)
	return badge


static func _load_status_icon(status_name: String) -> Texture2D:
	var path := "%s%s.png" % [STATUS_ICON_DIR, status_name]
	if not ResourceLoader.exists(path):
		return null
	var loaded = load(path)
	if loaded is Texture2D:
		return loaded
	return null

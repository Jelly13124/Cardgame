## Colors and controls used by the clinic, shop and workshop consoles.
extends RefCounted

const HUD = preload("uid://bce7d8t1gx9nr")  # res://ui/common/theme/bureau_hud.gd
const INK := Color("#19213a")
const PAPER := Color("#fff0de")
const WHITE := Color("#fff8eb")
const INSET := Color("#f6e7d7")
const MINT := Color("#78efc8")
const GOLD := Color("#ffd15c")
const SOFT := Color("#625e70")
const DISABLED := Color("#dad4cf")
const EDGE := Color("#69657b")

## The scalable cream shell keeps the curved corners at their drawn thickness.
static func shell(inner := false, tint := Color.WHITE, padding := 8) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = load("res://run_system/assets/images/ui/kit_ship/facility_inset.svg" if inner else "res://run_system/assets/images/ui/kit_ship/facility_shell.svg")
	box.modulate_color = tint
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		box.set_texture_margin(side, 14 if inner else 25)
		box.set_content_margin(side, padding)
	return box


static func plate(fill: Color, radius := 12, width := 2, padding := 8) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = INK
	box.set_border_width_all(width)
	box.set_corner_radius_all(radius)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		box.set_content_margin(side, padding)
	return box


static func label(text: String, px: int, color := INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", HUD.font())
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", color)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## A diagonal mint leading stripe and angled navy endcap like the room headers.
static func heading(title: String, px := 32) -> Control:
	var tag := MarginContainer.new()
	tag.add_theme_constant_override("margin_left", 46)
	tag.add_theme_constant_override("margin_right", 34)
	tag.add_theme_constant_override("margin_top", 1)
	tag.add_theme_constant_override("margin_bottom", 3)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tag.draw.connect(func():
		var w := tag.size.x
		var h := tag.size.y
		tag.draw_colored_polygon(PackedVector2Array([Vector2(0,h),Vector2(0,15),Vector2(10,0),Vector2(w,0),Vector2(w-18,h)]), INK)
		tag.draw_colored_polygon(PackedVector2Array([Vector2(3,h-6),Vector2(3,16),Vector2(12,3),Vector2(34,3)]), MINT)
	)
	tag.add_child(label(title, px, WHITE))
	return tag


static func button(b: Button, fill := GOLD, px := 24) -> void:
	b.add_theme_font_override("font", HUD.font())
	b.add_theme_font_size_override("font_size", px)
	b.add_theme_constant_override("outline_size", 0)
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:  # bare-ok: Godot button theme states
		var tint := fill
		match state:
			"hover": tint = fill.lightened(0.22)
			"pressed": tint = fill.darkened(0.10)
			"disabled": tint = DISABLED
			"focus": tint = MINT  # bare-ok: Godot button theme state
		var box := plate(tint, 12, 3, 5)
		box.border_width_bottom = 5 if state != "pressed" else 2
		b.add_theme_stylebox_override(state, box)
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		b.add_theme_color_override(key, INK)
	b.add_theme_color_override("font_disabled_color", SOFT)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


static func currency_art(holder: Control, currency: String, px: int, icon_px: int) -> void:
	var tex := HUD.symbol(currency)
	for node in holder.find_children("*", "TextureRect", true, false):
		var icon := node as TextureRect
		icon.texture = tex
		icon.custom_minimum_size = Vector2(icon_px, icon_px)
	for node in holder.find_children("*", "Label", true, false):
		var amount := node as Label
		amount.add_theme_font_override("font", HUD.font())
		amount.add_theme_font_size_override("font_size", px)
		amount.add_theme_color_override("font_color", INK)
		amount.add_theme_constant_override("outline_size", 0)


## A fully fitted facility displays its current tier as a stamped badge.
static func tier_style(b: Button) -> void:
	b.add_theme_stylebox_override("disabled", plate(INK, 23, 2, 6))
	b.add_theme_color_override("font_disabled_color", MINT)


## Native terminal keys keep their face colour when focused. The extra ring sits
## outside the key, leaving the selected/disabled state legible.
static func key(caption: String, fill := MINT, px := 24) -> Button:
	var result := Button.new()
	result.text = caption
	button(result, fill, px)
	result.focus_mode = Control.FOCUS_ALL
	var focus := HUD.box(Color.TRANSPARENT, 14, Color("#248778"), 3)
	focus.draw_center = false
	focus.set_expand_margin_all(3)
	result.add_theme_stylebox_override("focus", focus)  # bare-ok: Godot theme state
	result.mouse_entered.connect(func() -> void:
		if not result.disabled:
			AudioManager.play_sfx("ui_hover")
	)
	return result


static func rule(ink := EDGE) -> ColorRect:
	var line := ColorRect.new()
	line.color = ink
	line.custom_minimum_size.y = 2
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line


## A ship dialog sits above its current screen and keeps its title and actions in the console style.
static func dialog_body(overlay: ColorRect, title: String, width: float) -> VBoxContainer:
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(INK, 0.78)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = width
	panel.add_theme_stylebox_override("panel", shell(false, Color.WHITE, 26))
	center.add_child(panel)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 18)
	panel.add_child(body)
	body.add_child(heading(title, 35))
	return body


## An overlay can share a viewport with live bridge buttons underneath it.
## Set explicit traversal for its currently usable controls.
static func focus_loop(controls: Array[Control]) -> void:
	for i in controls.size():
		var item := controls[i]
		item.focus_previous = item.get_path_to(controls[posmod(i - 1, controls.size())])
		item.focus_next = item.get_path_to(controls[(i + 1) % controls.size()])
		item.focus_neighbor_left = item.focus_previous
		item.focus_neighbor_right = item.focus_next
		item.focus_neighbor_top = item.focus_previous
		item.focus_neighbor_bottom = item.focus_next

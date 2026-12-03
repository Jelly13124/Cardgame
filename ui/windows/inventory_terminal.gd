## Shared presentation for the employee sheet, carried bag and permanent storage.
extends RefCounted

const HUD = preload("uid://bce7d8t1gx9nr")  # res://ui/common/theme/bureau_hud.gd

const NAVY := Color("#182443")
const SECTION := Color("#28334e")
const WELL := Color("#37435c")
const INK := Color("#101b35")
const CREAM := Color("#fff1db")
const MUTED := Color("#cbcedb")
const EDGE := Color("#d5d6dc")
const MINT := Color("#59edcc")
const GOLD := Color("#ffcb53")


static func box(fill: Color, rim: Color, radius: int, width: int, margin := 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = rim
	style.set_corner_radius_all(radius)
	style.set_border_width_all(width)
	style.set_content_margin_all(margin)
	style.corner_detail = 8
	return style


static func label(caption: String, points: int, color := CREAM) -> Label:
	var result := Label.new()
	result.text = caption
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.add_theme_font_override("font", HUD.font())
	result.add_theme_font_size_override("font_size", points)
	result.add_theme_color_override("font_color", color)
	result.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return result


static func section(parent: Container, node_name: String, compact := false) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.name = node_name
	panel.add_theme_stylebox_override("panel", box(SECTION, EDGE, 21, 2, 10 if compact else 18))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6 if compact else 14)
	panel.add_child(column)
	return column


## Sloped tab, mint leading stripe and live localized heading.
static func tab(caption: String, compact := false, glyph: Texture2D = null) -> PanelContainer:
	var tab_panel := PanelContainer.new()
	tab_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tab_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tab_panel.custom_minimum_size.y = 36 if compact else 56
	var style := StyleBoxEmpty.new()
	style.content_margin_left = 26
	style.content_margin_right = 38
	tab_panel.add_theme_stylebox_override("panel", style)
	tab_panel.draw.connect(func():
		var s := tab_panel.size
		var shape := PackedVector2Array([Vector2(1, s.y - 2), Vector2(17, 2), Vector2(s.x - 2, 2),
			Vector2(s.x - 15, s.y - 2), Vector2(1, s.y - 2)])
		tab_panel.draw_colored_polygon(shape, NAVY)
		tab_panel.draw_polyline(shape, CREAM, 2, true)
		tab_panel.draw_colored_polygon(PackedVector2Array([Vector2(0, s.y), Vector2(15, 1),
			Vector2(24, 1), Vector2(8, s.y)]), MINT)
	)
	var contents := HBoxContainer.new()
	contents.add_theme_constant_override("separation", 8)
	if glyph:
		var icon := HUD.icon(glyph, Vector2(24, 24) if compact else Vector2(35, 35))
		icon.modulate = CREAM
		contents.add_child(icon)
	contents.add_child(label(caption, 22 if compact else 36))
	tab_panel.add_child(contents)
	return tab_panel


static func button(control: BaseButton, accent := false) -> void:
	control.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "disabled"]:
		var fill := GOLD if accent else CREAM
		var edge := INK
		if state == "hover":
			edge = MINT
			fill = Color("#fff4b5") if accent else Color.WHITE
		elif state == "pressed":
			fill = Color("#e5ad3c") if accent else Color("#c1d7d6")
		elif state == "disabled":
			fill = Color("#a3a7ad")
		var style := box(fill, edge, 12, 2, 5)
		style.content_margin_left = 13
		style.content_margin_right = 13
		control.add_theme_stylebox_override(state, style)
		control.add_theme_color_override("font_color" if state == "normal" else "font_" + state + "_color", INK)
	var focus := box(Color.TRANSPARENT, MINT, 12, 3)
	focus.draw_center = false
	control.add_theme_stylebox_override("focus", focus)  # bare-ok: Godot theme state
	control.add_theme_font_override("font", HUD.font())


static func tile() -> StyleBoxFlat:
	return box(WELL, EDGE, 12, 2)


## Keep the outline above the item art so a valid drop target is easy to see.
static func watch_cell(cell: Control) -> void:
	var hover := Panel.new()
	hover.name = "InventoryCellHighlight"
	hover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hover.add_theme_stylebox_override("panel", box(Color.TRANSPARENT, MINT, 12, 4))
	hover.z_index = 1
	hover.hide()
	cell.add_child(hover)
	cell.mouse_entered.connect(func(): hover.visible = (not cell.get_viewport().gui_is_dragging()
		or cell._can_drop_data(Vector2.ZERO, cell.get_viewport().gui_get_drag_data())))
	cell.mouse_exited.connect(hover.hide)

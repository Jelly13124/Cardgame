## Materials and glyphs shared by the ship's navigation and the field HUD.
extends RefCounted

const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const ATLAS := preload("res://run_system/assets/images/ui/topbar/bureau_symbols.svg")
const SYMBOLS := ["caps", "scrap", "medical", "shop", "bridge", "workshop", "storage", "settings", "heart", "deck", "timer"]
const TILE := 96
const NAVY := Color("#20283f")
const INK := Color("#10182e")
const CREAM := Color("#fff1da")
const MINT := Color("#86f3c5")
const MUTED := Color("#c1c7d5")
const CORAL := Color("#ff795f")
const HOVER := Color("#34415b")
const SOCKET := Color("#252f49")

static var _font: FontVariation
static var _icons: Dictionary = {}


static func font() -> FontVariation:
	if _font == null:
		var chinese := FontVariation.new()
		chinese.base_font = T.CJK_FALLBACK
		chinese.variation_embolden = 0.55
		_font = T.display_font(700)
		var weight := TextServerManager.get_primary_interface().name_to_tag("wght")
		_font.variation_opentype = {weight: 700}
		_font.fallbacks = [chinese]
	return _font


static func symbol(id: String) -> AtlasTexture:
	if not _icons.has(id):
		var column := SYMBOLS.find(id)
		if column < 0:
			push_error("Unknown Bureau HUD symbol: " + id)
			return null
		var glyph := AtlasTexture.new()
		glyph.atlas = ATLAS
		glyph.region = Rect2(column * TILE, 0, TILE, TILE)
		glyph.filter_clip = true
		_icons[id] = glyph
	return _icons[id]


static func box(fill: Color, radius: int, rim: Color = Color.TRANSPARENT, width: int = 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = rim
	style.set_corner_radius_all(radius)
	style.set_border_width_all(width)
	style.set_content_margin_all(0)
	return style


static func rail(height: float) -> Panel:
	var rail_panel := Panel.new()
	rail_panel.anchor_right = 1.0
	rail_panel.offset_bottom = height
	rail_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail_panel.add_theme_stylebox_override("panel", box(MINT, 22, INK, 3))
	var face := Panel.new()
	face.name = "NavyFace"
	face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	face.offset_bottom = -7
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.add_theme_stylebox_override("panel", box(NAVY, 18, Color("#303950"), 2))
	rail_panel.add_child(face)
	return rail_panel


static func divider(height: float) -> ColorRect:
	var line := ColorRect.new()
	line.custom_minimum_size = Vector2(3, height)
	line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.color = Color(CREAM, 0.85)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line


static func icon(texture: Texture2D, extent: Vector2) -> TextureRect:
	var rect := TextureRect.new()
	rect.custom_minimum_size = extent
	rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.texture = texture
	return rect


static func label(pixels: int, ink: Color = CREAM) -> Label:
	var result := Label.new()
	result.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result.add_theme_font_override("font", font())
	result.add_theme_font_size_override("font_size", pixels)
	result.add_theme_color_override("font_color", ink)
	return result


static func style_button(button: Button, rest: StyleBox, hover: StyleBox, pressed: StyleBox) -> void:
	button.add_theme_stylebox_override("normal", rest)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	var focus := box(Color.TRANSPARENT, 10, MINT, 2)
	focus.draw_center = false
	button.add_theme_stylebox_override("focus", focus)


static func settings_button(tooltip: String) -> Button:
	var gear := Button.new()
	gear.accessibility_name = tooltip
	gear.custom_minimum_size = Vector2(70, 62)
	gear.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gear.icon = symbol("settings")
	gear.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gear.expand_icon = true
	gear.add_theme_constant_override("icon_max_width", 49)
	style_button(gear, box(SOCKET, 12, INK, 2), box(HOVER, 12, MINT, 2), box(INK, 12, MINT, 2))
	gear.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	Tooltip.bind_hover(gear, tooltip)
	return gear

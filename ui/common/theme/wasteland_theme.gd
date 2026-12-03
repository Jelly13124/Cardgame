## Shared original PNG skin, palette and presentation helpers.
## All panel and button chrome resolves here so screens share fixed patch margins.
## Card fonts and illustrations have their own approved presentation contract.
extends RefCounted
class_name WastelandTheme

# ─── Base earth tones (sampled from actual sprites — see palette_report.md) ──
const RUST_PRIMARY = Color("#a05020")  # rank 1, 5.49% — dominant warm
const LEATHER_DARK = Color("#302010")  # rank 5, dark structural / outline
const SAND_LIGHT = Color("#e0d0a0")  # rank 30, light highlight / icon shine
const WARM_TAN = Color("#b08050")  # rank 17, mid warm
const DUSTY_TAUPE = Color("#605040")  # rank 40, neutral mid

# ─── Accent neons (from project-rules.md §1 prescription) ───────────────────
const ACCENT_NEON_BLUE = Color("#3bc7eb")  # primary highlight, hover edge
const ACCENT_NEON_GREEN = Color("#8ce04a")  # secondary, heal / positive
const ACCENT_DANGER = Color("#e07020")  # hits, warnings, attack intent

# ─── UI chrome (panel / border / text) ──────────────────────────────────────
const PANEL_BG_DARK = Color("#1a0e08")  # modal backdrop, inspect overlay
const PANEL_BG = Color("#2a1a10")  # standard panel bg
const PANEL_BORDER = Color("#6b3a1f")  # warm border
const TEXT_MAIN = Color("#f0d8a8")  # high-contrast text on dark
const TEXT_SECONDARY = Color("#b08060")  # dimmer text / subtitle
const SHADOW_COLOR = Color(0.00, 0.00, 0.00, 0.42)

# ─── Retained semantic palette used by existing information readouts ──────────
const GLASS_BG = Color(0.10, 0.075, 0.04, 0.96)  # panel / button surface
const GLASS_BG_TITLE = Color(0.13, 0.10, 0.055, 0.96)  # titlebar (a touch lighter)
const GLASS_BG_HOVER = Color(0.13, 0.098, 0.052, 0.96)  # ≈ surface ×1.3
const GLASS_BG_PRESSED = Color(0.07, 0.052, 0.028, 0.96)  # ≈ surface ×0.7
const GLASS_BG_DEEP = Color(0.06, 0.045, 0.025, 0.9)  # inset wells / empty equip slots
const GLASS_BG_CELL = Color(0.05, 0.038, 0.02, 0.9)  # empty backpack cells
const GLASS_BG_LOCKED = Color(0.035, 0.028, 0.016, 0.92)  # locked cells (near-black)
const GLASS_HAIRLINE = Color(0.34, 0.26, 0.15)  # the 1px border everywhere
const GLASS_HAIRLINE_DIM = Color(0.24, 0.18, 0.10)  # backpack cells / quiet edges
const GLASS_HAIRLINE_FAINT = Color(0.16, 0.12, 0.07)  # locked-cell border
const GLASS_GOLD = Color(0.78, 0.56, 0.22)  # accent stripe / hover border
const GLASS_GOLD_BRIGHT = Color(1.0, 0.81, 0.27)  # headline gold / hot hover

# ─── Text and information accents ───────────────────────────────────────────
const UI_WINDOW_BG = Color("#14100a")  # floating-window body
const UI_TITLEBAR_BG = Color("#221610")  # title-bar strip
const UI_BORDER_BRASS = Color("#6b5228")  # window / plate border
const UI_HEADER_GOLD = Color("#f2c56a")  # section headers, window title
const UI_LABEL_BROWN = Color("#9a7c4e")  # slot labels
const UI_LABEL_DIM = Color("#8a7050")  # dim labels (stat line, counts)
const UI_INSET_BG = Color("#0e0b07")  # recessed wells (paper-doll zone)
const UI_INSET_BORDER = Color("#3a2c18")  # inset border + thin dividers
const UI_SLOT_BORDER = Color("#55401f")  # empty equip-slot border
const UI_SLOT_ICON_TINT = Color("#6e5834")  # empty-slot glyph + header hints
const UI_BRASS_LIGHT = Color("#d9b06a")  # filled / hover brass
const UI_LOCKED_BG = Color("#0a0805")  # locked backpack cell
const UI_LOCKED_BORDER = Color("#241b10")
const UI_LOCKED_GLYPH = Color("#3d2f1b")  # flat padlock color
const UI_EMPTY_BG = Color("#0c0906")  # empty backpack cell
const UI_EMPTY_BORDER = Color("#2e2318")
const UI_NAMEPLATE_BG = Color("#1b1209")  # hero name plate
const UI_TOOL_BORDER = Color("#4a3820")  # tool slot ("optional") border
const UI_BAR_BG = Color("#1a1209")  # bottom HUD bar body
const UI_ACCENT_BG = Color(0.42, 0.13, 0.08, 0.96)  # accent (START) warm dark-red glass
const UI_ACCENT_BG_HOVER = Color(0.52, 0.17, 0.10, 0.96)
const UI_ACCENT_BG_PRESSED = Color(0.30, 0.09, 0.055, 0.96)
const UI_ACCENT_RIM = GLASS_GOLD  # accent gold rim (1px hairline)
const UI_ACCENT_TEXT = Color("#ffe8c0")  # accent button label

# ─── Combat readouts and page scrims ──────────────────────────────────────────
const COMBAT_TRACK_BG = Color("#211611")
const COMBAT_HP_TEXT = Color("#fff8e8")
const COMBAT_HP_OUTLINE = Color("#071018")
const COMBAT_BLOCK_TEXT = Color("#fff8e8")
const COMBAT_BLOCK_OUTLINE = Color("#10283b")
const COMBAT_STATUS_TEXT = Color("#fff0c7")
const COMBAT_STATUS_OUTLINE = Color("#0d0603")
const COMBAT_ASSET_DIR := "res://battle_scene/assets/images/ui/combat/"
static var _combat_textures: Dictionary = {}
const INTENT_ATTACK_LOW = Color("#ffe5d4")
const INTENT_ATTACK_MEDIUM = Color("#ffc69e")
const INTENT_ATTACK_HIGH = Color("#ff9d83")
const ENERGY_EMPTY_TINT = Color(0.57, 0.63, 0.62)
const REWARD_SCRIM = Color(0.035, 0.037, 0.043, 0.92)
const RESULT_SCRIM = Color(0.024, 0.027, 0.032, 0.94)


## ui_v2 minimal chrome (docs/handoffs/2026-11-14-codex-ui-art-handoff.md, B–H).
## Files are drawn at twice display size.
const UI_V2_CREAM = Color("#e8d6b0")
const UI_V2_RUST = Color("#a8432c")
const UI_V2_CHARCOAL = Color("#3a3a3c")
const UI_V2_INK = Color("#1a100a")
const UI_V2_DIR := "res://run_system/assets/images/ui_v2/"
## Zero margins mean the plate is shown at exactly half its 2x size, so it just
## scales; the end-turn button, reward rows and proceed sign have fixed sizes.
const V2_PATCH_MARGINS := {
	"hud/end_turn_base": Vector4(0, 0, 0, 0),
	"hud/enemy_nameplate": Vector4(24, 12, 24, 12),
	"rewards/reward_row": Vector4(0, 0, 0, 0),
	"rewards/reward_panel": Vector4(40, 40, 40, 40),
	"rewards/proceed_base": Vector4(0, 0, 0, 0),
	"events/option_9slice": Vector4(60, 30, 40, 30),
	"rest/choice_outline": Vector4(40, 40, 40, 40),
}
static var _v2_textures: Dictionary = {}


## Loads `ui_v2/<rel>.png`, e.g. v2_tex("hud/energy_orb_back").
static func v2_tex(rel: String) -> Texture2D:
	if _v2_textures.has(rel):
		return _v2_textures[rel]
	var path := UI_V2_DIR + rel + ".png"
	var texture: Texture2D = null
	if ResourceLoader.exists(path):
		texture = load(path) as Texture2D
	if texture == null:
		push_error("Missing ui_v2 texture: %s" % rel)
		return null
	_v2_textures[rel] = texture
	return texture


## Nine-slice StyleBox for a ui_v2 file with margins from V2_PATCH_MARGINS.
static func v2_box(rel: String, content_margins: Vector4 = Vector4(-1, -1, -1, -1)) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = v2_tex(rel)
	var m: Vector4 = V2_PATCH_MARGINS.get(rel, Vector4(24, 24, 24, 24))
	box.texture_margin_left = m.x
	box.texture_margin_top = m.y
	box.texture_margin_right = m.z
	box.texture_margin_bottom = m.w
	if content_margins.x >= 0:
		box.content_margin_left = content_margins.x
		box.content_margin_top = content_margins.y
		box.content_margin_right = content_margins.z
		box.content_margin_bottom = content_margins.w
	return box


static func combat_tex(asset_name: String) -> Texture2D:
	if _combat_textures.has(asset_name):
		return _combat_textures[asset_name]
	var texture := load(COMBAT_ASSET_DIR + asset_name + ".png") as Texture2D
	if texture == null:
		push_error("Missing original combat HUD texture: %s" % asset_name)
		return null
	_combat_textures[asset_name] = texture
	return texture


## The fixed socket stays below the moving keycap, caption and advance glyph.
static func apply_end_turn_button(button: Button, hud_font: Font) -> void:
	apply_action_button(button, "primary", Vector4.ZERO)
	var face := combat_tex("end_turn_flat")
	var profile := button_feedback_profile("primary")
	profile.merge({
		"role": "end_turn", "base_texture": face,
		"patch_margins": Vector4.ZERO, "show_shadow": false, "show_outline": false,
		"hover_scale": 1.0, "pressed_scale": 1.0, "pressed_offset": Vector2(0, 5),
		"press_seconds": 0.055, "release_seconds": 0.12, "exit_seconds": 0.12,
		"press_trans": Tween.TRANS_QUAD, "exit_trans": Tween.TRANS_QUAD,
		"face_tints": {"normal": Color("#81a9ad"), "hover": Color("#ffe792"),
			"pressed": Color("#ebb45a"), "disabled": Color("#9da9ae")},
	}, true)
	var socket := button.get_node_or_null("KeySocket") as TextureRect
	if socket == null:
		socket = TextureRect.new()
		socket.name = "KeySocket"
		socket.mouse_filter = Control.MOUSE_FILTER_IGNORE
		socket.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		socket.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		socket.show_behind_parent = true
		button.add_child(socket)
		button.move_child(socket, 0)
		socket.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		socket.offset_top = 6.0
		socket.offset_bottom = 6.0
		socket.texture = face
		socket.self_modulate = Color("#35465a")
	var visuals := button.get_node(NodePath(BUTTON_VISUALS_NAME))
	visuals.configure(button, profile)
	for key in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color",
			"font_hover_pressed_color", "font_disabled_color"]:
		button.add_theme_color_override(key, Color.TRANSPARENT)
	button.add_theme_constant_override("outline_size", 0)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var caption := visuals.get_node_or_null("Caption") as Label
	if caption == null:
		caption = Label.new()
		caption.name = "Caption"
		visuals.add_child(caption)
	caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caption.offset_left = 3.0
	caption.offset_right = -39.0
	caption.offset_bottom = -6.0
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.add_theme_font_override("font", hud_font)
	caption.add_theme_font_size_override("font_size", 27)
	caption.add_theme_color_override("font_color", Color("#19213a"))
	caption.text = button.text


## Gives `button` a ui_v2 base plate and rim outline (minimal chrome rule:
## hover/pressed only tint the fill, the outline shows on hover/focus).
## `ink_text` uses dark ink lettering for cream plates.
static func apply_v2_button(
	button: Button, base_rel: String, outline_rel: String,
	content_margins: Vector4 = Vector4(-1, -1, -1, -1), ink_text: bool = false
) -> void:
	apply_action_button(button, "primary", content_margins)
	var profile := button_feedback_profile("primary")
	profile["base_texture"] = v2_tex(base_rel)
	profile["outline_texture"] = v2_tex(outline_rel)
	profile["patch_margins"] = V2_PATCH_MARGINS.get(base_rel, Vector4(24, 24, 24, 24))
	profile["hover_scale"] = 1.0
	profile["pressed_scale"] = 1.0
	profile["hover_offset"] = Vector2(0, -2)
	profile["pressed_offset"] = Vector2(0, 3)
	profile["show_shadow"] = false
	profile["outline_tint"] = Color.WHITE
	profile["state_textures"] = {}
	profile["face_tints"] = {
		"normal": Color.WHITE,
		"hover": Color(1.10, 1.08, 1.06),
		"pressed": Color(0.84, 0.82, 0.80),
		"disabled": Color(0.58, 0.58, 0.60),
	}
	button.get_node(NodePath(BUTTON_VISUALS_NAME)).configure(button, profile)
	if ink_text:
		for key in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
			button.add_theme_color_override(key, UI_V2_INK)
		button.add_theme_constant_override("outline_size", 0)

# ─── Shared original UI kit ────────────────────────────────────────────────────
const KIT_DIR := "res://run_system/assets/images/ui/kit/"
const BUTTON_FEEDBACK = preload("uid://5f5teq5vofyg")  # res://ui/common/theme/button_feedback.gd
const KIT_PATCH_MARGINS := {
	"button_secondary_outline": Vector4(20, 16, 20, 16),
	"button_secondary_base": Vector4(20, 16, 20, 16),
	"button_primary_outline": Vector4(20, 16, 20, 16),
	"button_primary_base": Vector4(20, 16, 20, 16),
	"panel_hard_9slice": Vector4(24, 24, 24, 24),
	"panel_soft_9slice": Vector4(24, 24, 24, 24),
	"tooltip_panel_9slice": Vector4(55, 43, 91, 32),
	"tooltip_shadow_9slice": Vector4(55, 43, 91, 32),
	"dropdown_9slice": Vector4(20, 16, 20, 16),
	"input_9slice": Vector4(20, 16, 20, 16),
	"divider": Vector4(8, 0, 8, 0),
}
const TOOLTIP_CONTENT_MARGINS := Vector4(22, 16, 45, 28)
const TOOLTIP_BASE_SIZE := Vector2(400, 118)
const TOOLTIP_FONT_SIZE := 22
const INPUT_INVALID_TINT := Color(1.0, 0.48, 0.40)
const SKIN_HOVER_TINT := Color(1.10, 1.10, 1.06)
const SKIN_SELECTED_TINT := Color(1.15, 1.08, 0.83)
const SKIN_PRESSED_TINT := Color(0.82, 0.84, 0.80)
const SKIN_LOCKED_TINT := Color(0.54, 0.58, 0.55, 0.92)
const SKIN_DISABLED_TINT := Color(0.58, 0.58, 0.58, 0.92)

const BUTTON_VISUALS_NAME := "ActionVisuals"
const BUTTON_CONTENT_MARGINS := Vector4(18, 10, 18, 12)
const BUTTON_FONT_OUTLINE := Color(0.035, 0.028, 0.020, 0.96)
const BUTTON_DISABLED_TEXT := Color(0.72, 0.66, 0.58, 0.92)
const BUTTON_SHADOW_TINT := Color(0, 0, 0, 0.45)
const BUTTON_SHADOW_OFFSET := Vector2(0, 4)
const BUTTON_HOVER_SECONDS := 0.05
const BUTTON_EXIT_SECONDS := 0.5
const BUTTON_PRESS_SECONDS := 0.5
const BUTTON_RELEASE_SECONDS := 0.5
const BUTTON_ROLE_SCALES := {
	"primary": Vector2(1.05, 0.95), "secondary": Vector2(1.025, 0.975),
	"menu": Vector2.ONE, "list": Vector2.ONE,
}
const BUTTON_FONT_OUTLINE_SIZES := {"primary": 3, "secondary": 2, "menu": 4, "list": 2}
const MENU_MARKER_SIZE := Vector2(24, 24)
const MENU_MARKER_GAP := 12.0
const MENU_MARKER_ROTATION := -PI * 0.5
const BUTTON_FACE_TINTS := {
	"primary": {
		"normal": Color.WHITE, "hover": Color(1.4, 1.4, 1.4),
		"pressed": Color(0.72, 0.72, 0.72), "disabled": Color(0.55, 0.55, 0.55, 0.86),
	},
	"secondary": {
		"normal": Color.WHITE, "hover": Color(1.25, 1.25, 1.25),
		"pressed": Color(0.78, 0.78, 0.78), "disabled": Color(0.55, 0.55, 0.55, 0.86),
	},
	"list": {
		"normal": Color(0.9, 0.9, 0.9, 0.90), "hover": Color(1.1, 1.1, 1.1, 1.0),
		"pressed": Color(0.7, 0.7, 0.7, 1.0), "disabled": Color(0.55, 0.55, 0.55, 0.45),
	},
}
const LEGACY_BUTTON_SKINS := {
	"button_primary_normal": {"family": "primary", "state": "normal"},
	"button_primary_hover": {"family": "primary", "state": "hover"},
	"button_primary_pressed": {"family": "primary", "state": "pressed"},
	"button_primary_disabled": {"family": "primary", "state": "disabled"},
	"button_secondary_normal": {"family": "secondary", "state": "normal"},
	"button_secondary_hover": {"family": "secondary", "state": "hover"},
	"button_secondary_pressed": {"family": "secondary", "state": "pressed"},
	"button_secondary_disabled": {"family": "secondary", "state": "disabled"},
}

## Company-ship skin of the same kit (2026-11-27): same file names, sizes and patch
## margins, drawn in tools/svg_icons/ship_kit.py. A file missing here falls back to
## the wasteland kit.
const KIT_SHIP_DIR := "res://run_system/assets/images/ui/kit_ship/"

static var _kit_textures: Dictionary = {}
## "" = wasteland kit (planet screens); "ship" = the ship base. The home base sets it
## on entering the tree and clears it on leaving, so every panel and button built
## while the ship is on screen uses the ship kit. Styles already built keep theirs.
static var kit_skin := ""


## Section-header colour for light panels: rust on paper, deep teal while the ship
## skin is on (see kit_skin). Use this instead of PANEL_HEADER in base screens.
static func panel_header() -> Color:
	return SHIP_PANEL_HEADER if kit_skin == "ship" else PANEL_HEADER


## Mandatory original kit textures report a missing asset at the lookup boundary.
static func kit_tex(asset_name: String) -> Texture2D:
	if LEGACY_BUTTON_SKINS.has(asset_name):
		asset_name = "button_%s_base" % LEGACY_BUTTON_SKINS[asset_name]["family"]
	var cache_key := asset_name if kit_skin == "" else "%s:%s" % [kit_skin, asset_name]
	if _kit_textures.has(cache_key):
		return _kit_textures[cache_key]
	var path := KIT_DIR + asset_name + ".png"
	if kit_skin == "ship" and ResourceLoader.exists(KIT_SHIP_DIR + asset_name + ".png"):
		path = KIT_SHIP_DIR + asset_name + ".png"
	if not ResourceLoader.exists(path):
		push_error("Missing shared UI skin: %s" % path)
		return null
	var texture := load(path) as Texture2D
	if texture == null:
		push_error("Invalid shared UI skin: %s" % path)
		return null
	_kit_textures[cache_key] = texture
	return texture


## Vector4 values are left, top, right, bottom. Texture patches stay centralized.
static func kit_box(
	asset_name: String, content_margins: Vector4 = Vector4.ZERO
) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	var resolved_name := asset_name
	if LEGACY_BUTTON_SKINS.has(asset_name):
		var legacy: Dictionary = LEGACY_BUTTON_SKINS[asset_name]
		resolved_name = "button_%s_base" % legacy["family"]
		style.modulate_color = BUTTON_FACE_TINTS[legacy["family"]][legacy["state"]]
	style.texture = kit_tex(resolved_name)
	var patches: Vector4 = KIT_PATCH_MARGINS.get(resolved_name, Vector4.ZERO)
	style.texture_margin_left = patches.x
	style.texture_margin_top = patches.y
	style.texture_margin_right = patches.z
	style.texture_margin_bottom = patches.w
	style.content_margin_left = content_margins.x
	style.content_margin_top = content_margins.y
	style.content_margin_right = content_margins.z
	style.content_margin_bottom = content_margins.w
	return style


## Quiet panels carry selection/rarity state through a tint on the shared artwork.
static func state_box(
	state: String = "normal", content_margin: float = 6.0, tint: Color = Color.WHITE
) -> StyleBoxTexture:
	var style := kit_box("panel_hard_9slice", Vector4.ONE * content_margin)
	var state_tint := Color.WHITE
	match state:
		"hover":
			state_tint = SKIN_HOVER_TINT
		"selected", "filled":
			state_tint = SKIN_SELECTED_TINT
		"pressed":
			state_tint = SKIN_PRESSED_TINT
		"locked":
			state_tint = SKIN_LOCKED_TINT
		"disabled":
			state_tint = SKIN_DISABLED_TINT
	style.modulate_color = state_tint * tint
	return style


## Solid-color data marks and progress fills remain semantic shapes in one place.
static func semantic_fill(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	return style


## Thin state borders leave the content beneath them unobscured.
static func semantic_outline(color: Color, width: int, radius: int) -> StyleBoxFlat:
	var style := semantic_fill(Color.TRANSPARENT)
	style.draw_center = false
	style.border_color = color
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	return style


static func input_box(invalid: bool = false) -> StyleBoxTexture:
	var style := kit_box("input_9slice", Vector4(14, 8, 14, 8))
	if invalid:
		style.modulate_color = INPUT_INVALID_TINT
	return style


static func dropdown_box(state: String = "normal") -> StyleBoxTexture:
	var style := kit_box("dropdown_9slice", Vector4(14, 8, 34, 8))
	if state == "hover":
		style.modulate_color = SKIN_HOVER_TINT
	elif state == "pressed":
		style.modulate_color = SKIN_PRESSED_TINT
	elif state == "disabled":
		style.modulate_color = SKIN_DISABLED_TINT
	return style


static func apply_dropdown_theme(option: OptionButton) -> void:
	for state in ["normal", "hover", "pressed", "disabled"]:
		option.add_theme_stylebox_override(state, dropdown_box(state))
	option.add_theme_icon_override("arrow", kit_tex("dropdown_arrow"))
	# dropdown_9slice is cream paper: ink text.
	option.add_theme_color_override("font_color", PANEL_INK)
	option.add_theme_color_override("font_hover_color", panel_header())
	option.add_theme_color_override("font_pressed_color", PANEL_INK)
	var popup := option.get_popup()
	popup.add_theme_color_override("font_hover_color", PANEL_INK)  # cream hover plate
	var popup_styles := {
		"panel": kit_box("panel_hard_9slice"),
		"hover": kit_box("button_secondary_hover"),
	}
	for style_name in popup_styles:
		var previous := popup.get_theme_stylebox(style_name)
		var style: StyleBoxTexture = popup_styles[style_name]
		for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			style.set_content_margin(side, previous.get_margin(side))
		popup.add_theme_stylebox_override(style_name, style)


static func checkbox_tex(checked: bool, disabled: bool = false) -> Texture2D:
	var asset_name := "checkbox_checked" if checked else "checkbox_unchecked"
	if disabled:
		asset_name += "_disabled"
	return kit_tex(asset_name)


static func apply_checkbox_theme(button: CheckBox) -> void:
	button.add_theme_icon_override("checked", checkbox_tex(true))
	button.add_theme_icon_override("unchecked", checkbox_tex(false))
	button.add_theme_icon_override("checked_disabled", checkbox_tex(true, true))
	button.add_theme_icon_override("unchecked_disabled", checkbox_tex(false, true))
	button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	button.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	button.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	var focus := semantic_outline(UI_HEADER_GOLD, 2, 4)
	button.add_theme_stylebox_override("focus", focus)


# ─── Compatible panel and button entry points ──────────────────────────────────
## Legacy color/radius arguments remain accepted while the artwork owns the skin.
static func panel_with_shadow(
	_bg: Color, _border: Color, _radius: int = 4, _border_width: int = 3
) -> StyleBoxTexture:
	return kit_box("panel_hard_9slice")


static func panel_flat(
	_bg: Color, _border: Color, _radius: int = 8, _border_width: int = 3
) -> StyleBoxTexture:
	return kit_box("panel_hard_9slice")


static func rounded_button(
	_bg: Color, _border: Color, _radius: int = 6, _border_width: int = 1
) -> StyleBoxTexture:
	return button_textured()


static func reward_row_style(_bg: Color, _border: Color) -> StyleBoxTexture:
	return kit_box("button_secondary_normal", Vector4(12, 8, 12, 8))


static func icon_frame_style() -> StyleBoxTexture:
	return state_box("normal", 3)


## Text colours for content on the cream shared kit panels (panel_textured).
## Contrast on the #e8d6b0 paper: ink 13:1, soft 6.2:1, header rust 5.7:1.
## The gold/cream TEXT_MAIN / UI_HEADER_GOLD family is for dark surfaces only.
const PANEL_INK = Color("#1a100a")
const PANEL_INK_SOFT = Color("#5a4636")
const PANEL_HEADER = Color("#8a3220")
## Section-header ink on the light ship panels (2026-11-28): deep company teal.
const SHIP_PANEL_HEADER = Color("#174a42")


static func panel_textured(variant: String = "default") -> StyleBoxTexture:
	var asset_name := "panel_soft_9slice" if variant == "soft" else "panel_hard_9slice"
	return kit_box(asset_name, Vector4.ONE * 16)


static func button_textured(state: String = "normal") -> StyleBoxTexture:
	return ll_button_olive(state)


## Role profiles keep source art, feedback rhythm and colors in one place.
static func button_feedback_profile(role: String = "secondary") -> Dictionary:
	if role == "quiet":
		role = "list"
	elif role == "menu_text":
		role = "menu"
	if role not in ["primary", "secondary", "menu", "list"]:
		push_warning("Unknown button role: %s" % role)
		role = "secondary"
	var family := "primary" if role == "primary" else "secondary"
	var tint_family := "list" if role == "list" else family
	return {
		"role": role,
		"base_texture": kit_tex("button_%s_base" % family),
		"outline_texture": kit_tex("button_%s_outline" % family),
		"patch_margins": KIT_PATCH_MARGINS["button_%s_base" % family],
		"face_tints": BUTTON_FACE_TINTS[tint_family].duplicate(),
		"show_face": role != "menu",
		"show_outline": role != "menu",
		"show_shadow": role in ["primary", "secondary"],
		"shadow_offset": BUTTON_SHADOW_OFFSET,
		"shadow_tint": BUTTON_SHADOW_TINT,
		"outline_tint": UI_HEADER_GOLD,
		"hover_scale": BUTTON_ROLE_SCALES[role].x,
		"pressed_scale": BUTTON_ROLE_SCALES[role].y,
		"hover_seconds": BUTTON_HOVER_SECONDS,
		"exit_seconds": BUTTON_EXIT_SECONDS,
		"press_seconds": BUTTON_PRESS_SECONDS,
		"release_seconds": BUTTON_RELEASE_SECONDS,
		"hover_trans": Tween.TRANS_LINEAR,
		"hover_ease": Tween.EASE_OUT,
		"exit_trans": Tween.TRANS_EXPO,
		"exit_ease": Tween.EASE_OUT,
		"press_trans": Tween.TRANS_EXPO,
		"press_ease": Tween.EASE_OUT,
		"hover_sound": "ui_hover",
		"font_outline_size": BUTTON_FONT_OUTLINE_SIZES[role],
		"marker_texture": kit_tex("dropdown_arrow"),
		"marker_size": MENU_MARKER_SIZE,
		"marker_gap": MENU_MARKER_GAP,
		"marker_rotation": MENU_MARKER_ROTATION,
		"marker_tint": Color.WHITE,
	}


## The native Button owns input and content; its independent child owns movement.
static func apply_action_button(
	button: Button, role: String = "secondary",
	content_margins: Vector4 = Vector4(-1, -1, -1, -1)
) -> void:
	var profile := button_feedback_profile(role)
	if content_margins.x < 0:
		content_margins = BUTTON_CONTENT_MARGINS
		if button.has_theme_stylebox_override("normal"):
			var previous := button.get_theme_stylebox("normal")
			content_margins = Vector4(
				previous.get_margin(SIDE_LEFT), previous.get_margin(SIDE_TOP),
				previous.get_margin(SIDE_RIGHT), previous.get_margin(SIDE_BOTTOM)
			)
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:  # bare-ok: Godot theme states
		var empty := StyleBoxEmpty.new()
		empty.content_margin_left = content_margins.x
		empty.content_margin_top = content_margins.y
		empty.content_margin_right = content_margins.z
		empty.content_margin_bottom = content_margins.w
		button.add_theme_stylebox_override(state, empty)
	if profile["role"] in ["secondary", "list"]:
		# Cream paper plate (button_secondary_base): ink text, no outline.
		button.add_theme_color_override("font_color", PANEL_INK)
		button.add_theme_color_override("font_hover_color", PANEL_HEADER)
		button.add_theme_color_override("font_focus_color", PANEL_HEADER)
		button.add_theme_color_override("font_pressed_color", PANEL_INK)
		button.add_theme_color_override("font_hover_pressed_color", PANEL_INK)
		button.add_theme_color_override("font_disabled_color", PANEL_INK_SOFT)
		button.add_theme_constant_override("outline_size", 0)
	else:
		button.add_theme_color_override("font_color", TEXT_MAIN)
		var highlighted_text := UI_HEADER_GOLD if profile["role"] == "menu" else SAND_LIGHT
		button.add_theme_color_override("font_hover_color", highlighted_text)
		button.add_theme_color_override("font_focus_color", highlighted_text)
		button.add_theme_color_override("font_pressed_color", SAND_LIGHT)
		button.add_theme_color_override("font_hover_pressed_color", SAND_LIGHT)
		button.add_theme_color_override("font_disabled_color", BUTTON_DISABLED_TEXT)
		button.add_theme_constant_override("outline_size", int(profile["font_outline_size"]))
	button.add_theme_color_override("font_outline_color", BUTTON_FONT_OUTLINE)
	var visuals := button.get_node_or_null(NodePath(BUTTON_VISUALS_NAME))
	if visuals == null:
		visuals = BUTTON_FEEDBACK.new()
		visuals.name = BUTTON_VISUALS_NAME
		button.add_child(visuals)
		visuals.configure(button, profile)
	else:
		visuals.configure(button, profile)


static func apply_menu_text_button(button: Button) -> void:
	apply_action_button(button, "menu")


static func apply_quiet_button(button: Button) -> void:
	apply_action_button(button, "list")


static func apply_button_theme(
	button: Button, _bg: Color = Color.WHITE, _border: Color = Color.WHITE, _radius: int = 4
) -> void:
	apply_action_button(button, "secondary", BUTTON_CONTENT_MARGINS)

static func fade_in(control: Control, dur: float = 0.16) -> void:
	if not is_instance_valid(control) or not control.is_inside_tree():
		return
	control.modulate.a = 0.0
	control.create_tween().tween_property(control, "modulate:a", 1.0, dur)


static func style_slider(slider: HSlider, accent: Color = Color(0.82, 0.58, 0.25)) -> void:
	slider.focus_mode = Control.FOCUS_NONE
	var track := semantic_fill(GLASS_BG_DEEP)
	track.set_corner_radius_all(4)
	# Without a height the empty track vanishes and only the grabber shows.
	track.content_margin_top = 4
	track.content_margin_bottom = 4
	slider.add_theme_stylebox_override("slider", track)
	var fill := semantic_fill(accent)
	fill.set_corner_radius_all(4)
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill)


## Slider for cream paper panels: a faint ink groove, a rust fill and a mint console
## knob (slider_knob, drawn in tools/svg_icons/gen.py).
static func style_paper_slider(slider: HSlider) -> void:
	slider.focus_mode = Control.FOCUS_NONE
	var groove := semantic_fill(Color(PANEL_INK, 0.16))
	groove.set_corner_radius_all(5)
	groove.border_color = Color(PANEL_INK, 0.55)
	groove.set_border_width_all(2)
	groove.content_margin_top = 5
	groove.content_margin_bottom = 5
	slider.add_theme_stylebox_override("slider", groove)
	var fill := semantic_fill(RUST_PRIMARY)
	fill.set_corner_radius_all(5)
	fill.border_color = PANEL_INK
	fill.set_border_width_all(2)
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill)
	var knob := lightline_tex("slider_knob")
	if knob != null:
		for icon_name in ["grabber", "grabber_highlight", "grabber_disabled"]:  # bare-ok: Godot theme icons
			slider.add_theme_icon_override(icon_name, knob)


# ─── Existing fonts and currency content ────────────────────────────────────────
const DISPLAY_FONT_SRC = preload("res://assets/fonts/Oswald.ttf")
const CJK_FALLBACK = preload("res://assets/fonts/NotoSansCJKsc-Regular.otf")
const COMBAT_FONT_SRC = preload("res://assets/fonts/Kreon-VariableFont_wght.ttf")
## Chinese text (owner, 2026-11-29): Source Han Serif SC, the face Slay the Spire 2
## uses for Simplified Chinese (SIL OFL, assets/fonts/OFL-SourceHanSerif.txt). Bold
## carries titles, buttons and numbers; Medium is the body text. Noto stays as the
## last fallback and as the English body font.
const CJK_SERIF_BOLD = preload("uid://bf71qnashrbe6")  # res://assets/fonts/SourceHanSerifSC-Bold.otf
const CJK_SERIF_MEDIUM = preload("uid://f2sj4x82b645")  # res://assets/fonts/SourceHanSerifSC-Medium.otf


## A condensed Oswald FontVariation at the given weight (100–700). Apply with
## label.add_theme_font_override("font", T.display_font(600)). The wasteland HUD
## look comes from this + tight letter-spacing.
static func display_font(weight: int = 600) -> FontVariation:
	var fv := FontVariation.new()
	fv.base_font = DISPLAY_FONT_SRC
	fv.variation_opentype = {"wght": weight}
	fv.fallbacks = [CJK_SERIF_BOLD, CJK_FALLBACK]
	return fv


## Serif combat readout inspired by Slay the Spire 2's compact numeric HUD.
## Kreon is bundled under the SIL Open Font License; Chinese falls back to
## Source Han Serif Bold, then Noto, so mixed-language combat labels are safe.
static func combat_font(weight: int = 700) -> FontVariation:
	var fv := FontVariation.new()
	fv.base_font = COMBAT_FONT_SRC
	fv.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
	fv.fallbacks = [CJK_SERIF_BOLD, CJK_FALLBACK]
	return fv


## Game text in the Slay the Spire 2 manner (owner, 2026-11-29): a cream fill, a
## thick dark outline and a soft drop shadow, for titles, numbers, banners and card
## names over pictures. Sizes follow STS2 (title 44/16, rest title 36/15, HP 24/16,
## intent 22/12, card title 26/12): the outline is about 0.42 of the font size.
## Text on cream paper keeps the ink tokens instead (AGENTS.md UI gate).
const GAME_TEXT := Color("#FFF6E2")
const GAME_TEXT_OUTLINE := Color("#22160e")
const GAME_TEXT_GOLD := Color("#EFC851")
const GAME_TEXT_UPGRADED := Color("#7FFF00")
const GAME_TEXT_UPGRADED_OUTLINE := Color("#1B6131")
const GAME_TEXT_SHADOW := Color(0, 0, 0, 0.35)


## Style a Label, RichTextLabel or Button as game text. `size` < 0 keeps the
## control's current font size; `outline_px` < 0 derives it from the size.
static func game_text(
	control: Control, size: int = -1, fill: Color = GAME_TEXT,
	outline: Color = GAME_TEXT_OUTLINE, outline_px: int = -1, shadow: bool = true
) -> void:
	var rich := control is RichTextLabel
	var size_key := "normal_font_size" if rich else "font_size"
	if size > 0:
		control.add_theme_font_size_override(size_key, size)
	var font_size := size if size > 0 else control.get_theme_font_size(size_key)
	var px := outline_px if outline_px >= 0 else clampi(int(round(font_size * 0.42)), 4, 16)
	control.add_theme_color_override("default_color" if rich else "font_color", fill)
	control.add_theme_color_override("font_outline_color", outline)
	control.add_theme_constant_override("outline_size", px)
	if control is Button or not shadow:
		return
	var offset := maxi(2, int(round(font_size * 0.12)))
	control.add_theme_color_override("font_shadow_color", GAME_TEXT_SHADOW)
	control.add_theme_constant_override("shadow_offset_x", offset)
	control.add_theme_constant_override("shadow_offset_y", offset)
	control.add_theme_constant_override("shadow_outline_size", px)


## The Chinese serif face on its own: Bold for short labels (card type tags,
## plaques), Medium for running text.
static func cjk_font(bold: bool = true) -> FontVariation:
	var fv := FontVariation.new()
	fv.base_font = CJK_SERIF_BOLD if bold else CJK_SERIF_MEDIUM
	fv.fallbacks = [CJK_FALLBACK]
	return fv


## Point the default body font at the language: Chinese reads in Source Han Serif
## Medium (with Noto behind it), English keeps the project font (Noto). Settings
## calls this before the first scene and on a language switch; controls built
## afterwards pick it up.
static func apply_locale_fonts(locale: String) -> void:
	var body: Font = CJK_FALLBACK
	if locale.begins_with("zh"):
		var fv := FontVariation.new()
		fv.base_font = CJK_SERIF_MEDIUM
		fv.fallbacks = [CJK_FALLBACK]
		body = fv
	ThemeDB.get_default_theme().default_font = body
	ThemeDB.fallback_font = body


## Apply the display font + size (+ optional letter spacing) to a Label in one call.
static func style_display(label: Label, size: int, weight: int = 600, spacing: int = 0) -> void:
	label.add_theme_font_override("font", display_font(weight))
	label.add_theme_font_size_override("font_size", size)
	if spacing != 0:
		label.add_theme_constant_override("font_spacing_glyph", spacing)


const _CURRENCY_ICON_DIR := "res://run_system/assets/images/home/currency/"

## Currency display fallback names (used only if the icon PNG is missing, so
## a regressed art pipeline never leaves the number without a unit).
const _CURRENCY_FALLBACK_NAME := {
	"caps": {"zh": "信用点", "en": "Credits"},
	"scrap": {"zh": "材料", "en": "Materials"},
}


## Amount + currency ICON row: an HBoxContainer with a number Label followed by a
## small TextureRect icon (`home/currency/{currency}.png`; currency ∈ caps/scrap).
## Falls back to "<amount> <currency-word>" text if the icon PNG is
## missing so a regressed art pipeline never leaves a bare, unlabeled number.
## `icon_size` controls the icon's square size (20–24px fits inline with body text).
## `prefix` optionally prepends a label before the row (e.g. "花费: <row>") — pass
## the already-translated prefix text; empty string omits it.
static func currency_row(
	amount: int, currency: String, font_size: int = 20, icon_size: int = 22, prefix: String = "",
	text_color: Color = TEXT_MAIN
) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE

	if prefix != "":
		var prefix_lbl := Label.new()
		prefix_lbl.text = prefix
		prefix_lbl.add_theme_font_size_override("font_size", font_size)
		prefix_lbl.add_theme_color_override("font_color", text_color)
		prefix_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(prefix_lbl)

	var icon_path := "%s%s.png" % [_CURRENCY_ICON_DIR, currency]
	var icon_tex: Texture2D = null
	if ResourceLoader.exists(icon_path):
		var loaded = load(icon_path)
		if loaded is Texture2D:
			icon_tex = loaded

	var amount_lbl := Label.new()
	amount_lbl.text = str(amount)
	amount_lbl.add_theme_font_size_override("font_size", font_size)
	amount_lbl.add_theme_color_override("font_color", text_color)
	amount_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	amount_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(amount_lbl)
	# Stable handle regardless of child order (the optional prefix Label, when
	# present, sits BEFORE this one) — callers that need to live-update the
	# number should fetch `row.get_meta("amount_label")` rather than assuming
	# a child index.
	row.set_meta("amount_label", amount_lbl)

	if icon_tex:
		var icon := TextureRect.new()
		icon.texture = icon_tex
		icon.custom_minimum_size = Vector2(icon_size, icon_size)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)
	else:
		# Missing-art fallback: show the currency word so the number still reads.
		var zh := Settings.language == "zh"
		var names: Dictionary = _CURRENCY_FALLBACK_NAME.get(
			currency, {"zh": currency, "en": currency}
		)
		var word_lbl := Label.new()
		word_lbl.text = str(names.get("zh" if zh else "en", currency))
		word_lbl.add_theme_font_size_override("font_size", font_size)
		word_lbl.add_theme_color_override("font_color", TEXT_SECONDARY)
		word_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(word_lbl)

	return row


## Put a currency row in the visual centre of a Button.  This is the shared
## implementation for the compact price plaques in the accepted building
## concepts: no redundant "Buy" verb and no absolute right-edge badge.  Some
## concepts use icon -> amount (Clinic / Outpost), while the Market keeps the
## amount -> icon ordering shown on its merchandise cards.
static func centered_currency_button_content(
	button: Button,
	amount: int,
	currency: String,
	font_size: int = 18,
	icon_size: int = 20,
	icon_first: bool = true,
	separation: int = 4
) -> Control:
	var holder := CenterContainer.new()
	holder.name = "CenteredCurrencyContent"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Follow the plate: ink on the cream secondary plate, light on the rust one.
	var text_color := button.get_theme_color("font_color") if button.has_theme_color_override("font_color") else TEXT_MAIN
	var row := currency_row(amount, currency, font_size, icon_size, "", text_color)
	row.add_theme_constant_override("separation", separation)
	if icon_first:
		for child in row.get_children():
			if child is TextureRect:
				row.move_child(child, 0)
				break
	holder.add_child(row)
	button.add_child(holder)
	button.set_meta("concept_price_button", true)
	button.set_meta("currency_order", "icon_first" if icon_first else "amount_first")
	return holder


## A currency_row anchored as a right-edge overlay badge on a parent Control (a
## Button that already has left-aligned verb text, typically) — e.g. "Reforge"
## text on the left, a Scrap amount+icon badge overlaid on the right. Anchors to
## the FULL right column (top=0, bottom=1) and wraps the row in a CenterContainer
## so it is reliably vertically centered regardless of the parent's height —
## anchoring the row itself to a zero-height center-right point would collapse
## its rect and rely on min-size clamping, which is fragile. `right_inset` /
## `left_inset` are negative pixel offsets from the parent's right edge (e.g.
## -8 / -66 reserves a ~58px-wide badge column, 8px from the edge).
static func overlay_cost_badge(
	amount: int, currency: String, font_size: int, icon_size: int, right_inset: int, left_inset: int,
	text_color: Color = TEXT_MAIN
) -> Control:
	var holder := CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.anchor_left = 1.0
	holder.anchor_right = 1.0
	holder.anchor_top = 0.0
	holder.anchor_bottom = 1.0
	holder.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	holder.offset_right = right_inset
	holder.offset_left = left_inset
	holder.offset_top = 0
	holder.offset_bottom = 0
	holder.add_child(currency_row(amount, currency, font_size, icon_size, "", text_color))
	return holder


# ─── Shared window, selection and action hooks ─────────────────────────────────
static func close_x_button() -> Button:
	return ll_close_button(48.0)


static func ui_panel() -> StyleBoxTexture:
	return kit_box("panel_hard_9slice")


static func ui_titlebar() -> StyleBoxTexture:
	return kit_box("panel_hard_9slice", Vector4(12, 0, 8, 0))


static func ui_inset_panel() -> StyleBoxTexture:
	return state_box()


static func ui_slot_box(
	state: String = "empty", border_override: Color = Color(0, 0, 0, 0)
) -> StyleBoxTexture:
	var tint := border_override if border_override.a > 0.0 else Color.WHITE
	return state_box(state, 3, tint)


static func ui_nameplate_box() -> StyleBoxTexture:
	return kit_box("panel_hard_9slice", Vector4(10, 3, 10, 3))


static func ui_header_label(text: String, size: int = 14) -> Label:
	var l := Label.new()
	l.text = text
	var fv := display_font(700)
	fv.spacing_glyph = 2
	l.add_theme_font_override("font", fv)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", panel_header())
	return l


static func ui_bottom_bar() -> StyleBoxTexture:
	return kit_box("panel_hard_9slice")


static func ui_button_brass(state: String = "normal") -> StyleBoxTexture:
	return kit_box("button_secondary_" + state, Vector4(16, 10, 16, 10))


static func ui_button_accent(state: String = "normal") -> StyleBoxTexture:
	return kit_box("button_primary_" + state)


static func ui_divider() -> Control:
	var line := Panel.new()
	line.custom_minimum_size = Vector2(0, 8)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_stylebox_override("panel", kit_box("divider"))
	return line


static func ll_panel() -> StyleBoxTexture:
	return ui_panel()


static func ll_titlebar() -> StyleBoxTexture:
	return ui_titlebar()


static func ll_section() -> StyleBoxTexture:
	return kit_box("panel_hard_9slice")


static func ll_inset() -> StyleBoxTexture:
	return state_box()


static func ll_button(state: String = "normal") -> StyleBoxTexture:
	return kit_box("button_primary_" + state, Vector4(18, 10, 18, 12))


static func ll_button_olive(state: String = "normal") -> StyleBoxTexture:
	return kit_box("button_secondary_" + state, Vector4(18, 10, 18, 12))


static func ll_button_dark(state: String = "normal") -> StyleBoxTexture:
	return ll_button_olive(state)


static func concept_price_button(variant: String, state: String = "normal") -> StyleBoxTexture:
	var kind := "secondary" if variant == "olive" else "primary"
	return kit_box("button_%s_%s" % [kind, state], Vector4(14, 8, 14, 9))


static func apply_concept_price_button(button: Button, variant: String) -> void:
	var role := "secondary" if variant == "olive" else "primary"
	apply_action_button(button, role, Vector4(14, 8, 14, 9))

static func ll_charcoal_panel() -> StyleBoxTexture:
	return kit_box("panel_hard_9slice", Vector4(16, 12, 16, 12))


static func ll_titleplate() -> StyleBoxTexture:
	return kit_box("panel_hard_9slice", Vector4(20, 6, 20, 6))


static func ll_close_button(px: float = 48.0) -> Button:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.custom_minimum_size = Vector2(px, px)
	apply_action_button(button, "secondary", Vector4.ZERO)
	# Hand-inked × glyph (tools/svg_icons/gen.py); text × is the fallback.
	var glyph := lightline_tex("glyph_close")
	if glyph != null:
		button.icon = glyph
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var pad := int(round(px * 0.19))
		for state in ["normal", "hover", "pressed", "disabled"]:  # focus_mode is NONE
			var box := button.get_theme_stylebox(state)
			if box != null:
				box = box.duplicate()
				box.content_margin_left = pad
				box.content_margin_right = pad
				box.content_margin_top = pad
				box.content_margin_bottom = pad
				button.add_theme_stylebox_override(state, box)
		# the glyph is white: tint it ink, rust on hover
		button.add_theme_color_override("icon_normal_color", PANEL_INK)
		button.add_theme_color_override("icon_focus_color", PANEL_INK)
		button.add_theme_color_override("icon_hover_color", PANEL_HEADER)
		button.add_theme_color_override("icon_pressed_color", PANEL_HEADER)
		button.add_theme_color_override("icon_hover_pressed_color", PANEL_HEADER)
		button.add_theme_color_override("icon_disabled_color", PANEL_INK_SOFT)
	else:
		button.text = "×"
		button.add_theme_font_override("font", display_font(600))
		button.add_theme_font_size_override("font_size", int(px * 0.45))
	return button

static func ll_slot(state: String = "normal") -> StyleBoxTexture:
	return state_box(state, 3)


static func ll_inset_thin() -> StyleBoxTexture:
	return state_box()


static func apply_choice_button(button: Button) -> void:
	apply_action_button(button, "list", BUTTON_CONTENT_MARGINS)

# ─── Retained original icon sources ────────────────────────────────────────────
const UI_KIT_DIR := "res://run_system/assets/images/ui_kit/"
const LIGHTLINE_DIR := "res://run_system/assets/images/ui_kit_lightline/"
const INK_SET := "lw"
const CONCEPT_UI_DIR := "res://run_system/assets/images/ui/concept_dark_panel/"
static var _concept_tex_cache: Dictionary = {}


static func ui_kit_tex(kit_name: String) -> Texture2D:
	var path := UI_KIT_DIR + kit_name + ".png"
	if ResourceLoader.exists(path):
		var tex = load(path)
		if tex is Texture2D:
			return tex
	return null


static func attribute_icon(id: String) -> Texture2D:
	var path := "res://battle_scene/assets/images/ui/attributes/%s.png" % id
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


static func lightline_tex(tex_name: String) -> Texture2D:
	var path := LIGHTLINE_DIR + tex_name + ".png"
	if ResourceLoader.exists(path):
		var tex = load(path)
		if tex is Texture2D:
			return tex
	return null


static func concept_tex(asset_name: String) -> Texture2D:
	if _concept_tex_cache.has(asset_name):
		return _concept_tex_cache[asset_name]
	var path := CONCEPT_UI_DIR + asset_name + ".png"
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		var res = load(path)
		if res is Texture2D:
			tex = res
	if tex == null:
		var image := Image.new()
		if image.load(ProjectSettings.globalize_path(path)) == OK:
			tex = ImageTexture.create_from_image(image)
	if tex != null:
		_concept_tex_cache[asset_name] = tex
	return tex


## Existing chrome callers pass a shared textured fallback during migration.
static func lightline_box(
	_box_name: String, fallback: StyleBox, _mh: int = 24, _mv: int = -1
) -> StyleBoxTexture:
	if fallback is StyleBoxTexture:
		return fallback
	return kit_box("panel_hard_9slice")


static func concept_box(
	_asset_name: String,
	fallback: StyleBox,
	_margin_h: int = 0,
	_margin_v: int = -1,
	_content_margin: int = 0
) -> StyleBoxTexture:
	if fallback is StyleBoxTexture:
		return fallback
	return kit_box("panel_hard_9slice")

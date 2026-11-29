## One permanent base upgrade as a self-updating row (2026-11-28: the Outpost
## building is gone and its upgrades moved into the ship rooms). Icon, name, the
## next level's effect, level dots and a Caps buy button, or a MAX chip once the
## upgrade is full. It repaints itself on MetaProgress.upgrades_changed and
## caps_changed, so a room only adds it. No building tier gates it.
##
##   const SHIP_UPGRADE_ROW = preload("uid://…")  # res://ui/common/ship_upgrade_row.gd
##   panel.add_child(SHIP_UPGRADE_ROW.new("base:blacksmith", "icon_lock"))
##
## `compact` stacks the buy button under the text for narrow columns.
extends PanelContainer

const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const MODEL_DB = preload("uid://8k42t37sefpw")  # res://core/content/model_db.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd

const ICON_SIZE := 30.0
const DOT_SIZE := 16.0
const BUY_SIZE := Vector2(112, 46)
const DOT_EMPTY_TINT := Color(0.42, 0.42, 0.42, 0.85)

var upgrade_id := ""
var icon_name := ""
## Optional translation key for the row's name; the upgrade's own name otherwise.
var title_key := ""
var compact := false


func _init(id: String = "", icon: String = "", title: String = "", is_compact: bool = false) -> void:
	upgrade_id = id
	icon_name = icon
	title_key = title
	compact = is_compact
	name = "UpgradeRow_%s" % MODEL_ID.key_entry(id) if id != "" else "UpgradeRow"
	add_theme_stylebox_override("panel", T.ll_inset())
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _ready() -> void:
	MetaProgress.upgrades_changed.connect(_rebuild)
	MetaProgress.caps_changed.connect(_on_caps_changed)
	_rebuild()


func _on_caps_changed(_value: int) -> void:
	_rebuild()


## The buy button, or null when the upgrade is full (tests and hosts use it).
func buy_button() -> Button:
	return find_child("UpgradeBuyButton", true, false) as Button


func _rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var def: Dictionary = MODEL_DB.data("base_upgrade", upgrade_id)
	var margin := MarginContainer.new()
	for side in ["margin_left", "margin_right"]:
		margin.add_theme_constant_override(side, 12)
	for side in ["margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, 8)
	add_child(margin)
	if def.is_empty():
		margin.add_child(_label(tr("UI_OUTPOST_UPGRADE_MISSING").format({"id": upgrade_id}), 15, T.PANEL_INK_SOFT))
		return
	var tiers: Array = def.get("tiers", [])
	var lvl := MetaProgress.get_upgrade_level(upgrade_id)
	var full := lvl >= tiers.size()

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	margin.add_child(row)
	row.add_child(_icon())

	var mid := VBoxContainer.new()
	mid.add_theme_constant_override("separation", 3)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(mid)
	var title := tr(title_key) if title_key != "" else Settings.t(
		"UPGRADE_%s_NAME" % MODEL_ID.key_entry(upgrade_id), str(def.get("name", upgrade_id))
	)
	var name_label := _label(title, 18, T.PANEL_INK)
	name_label.name = "UpgradeName"
	name_label.add_theme_font_override("font", T.display_font(700))
	mid.add_child(name_label)
	var effect := tr("UI_HOME_UPGRADE_FULLY_UPGRADED")
	if not full:
		var next_tier: Dictionary = tiers[lvl]
		effect = tr("UI_HOME_UPGRADE_NEXT").format({"text": Settings.t(
			"UPGRADE_%s_TIER%d" % [MODEL_ID.key_entry(upgrade_id), int(next_tier.get("level", lvl + 1))],
			str(next_tier.get("effect_text", ""))
		)})
	var effect_label := _label(effect, 14, T.PANEL_INK_SOFT)
	effect_label.name = "UpgradeEffect"
	effect_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mid.add_child(effect_label)
	mid.add_child(_dots(lvl, tiers.size()))

	var action: Control = _maxed_chip() if full else _buy(def, tiers[lvl])
	if compact:
		action.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		mid.add_child(action)
	else:
		action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(action)


func _buy(def: Dictionary, next_tier: Dictionary) -> Button:
	var buy := Button.new()
	buy.name = "UpgradeBuyButton"
	buy.focus_mode = Control.FOCUS_NONE
	buy.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	buy.custom_minimum_size = BUY_SIZE
	T.apply_concept_price_button(buy, "orange")
	T.centered_currency_button_content(buy, int(next_tier.get("cost", 0)), "caps", 20, 26, true, 7)
	buy.disabled = not MetaProgress.can_purchase(upgrade_id, def)
	# purchase_upgrade emits caps_changed + upgrades_changed, which repaint the row.
	buy.pressed.connect(func() -> void: MetaProgress.purchase_upgrade(upgrade_id, def))
	return buy


func _maxed_chip() -> Control:
	var chip := PanelContainer.new()
	chip.name = "UpgradeMaxedChip"
	chip.add_theme_stylebox_override("panel", T.ll_slot("locked"))
	chip.custom_minimum_size = BUY_SIZE
	var center := CenterContainer.new()
	chip.add_child(center)
	center.add_child(_label(tr("UI_HOME_UPGRADE_MAXED"), 15, T.PANEL_INK))
	return chip


func _icon() -> Control:
	var tex := T.lightline_tex(icon_name)
	if tex == null:
		var spacer := Control.new()
		spacer.custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE)
		return spacer
	var rect := TextureRect.new()
	rect.name = "UpgradeIcon"
	rect.texture = tex
	rect.custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


## `cur` filled cyan dots out of `total`; text dots when the PNG is missing.
func _dots(cur: int, total: int) -> Control:
	var row := HBoxContainer.new()
	row.name = "UpgradeDots"
	row.add_theme_constant_override("separation", 5)
	var dot_tex := T.lightline_tex("icon_dot_cyan")
	for i in range(total):
		if dot_tex == null:
			row.add_child(_label("●" if i < cur else "○", 14, T.PANEL_INK_SOFT))
			continue
		var dot := TextureRect.new()
		dot.texture = dot_tex
		dot.custom_minimum_size = Vector2(DOT_SIZE, DOT_SIZE)
		dot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		dot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if i >= cur:
			dot.modulate = DOT_EMPTY_TINT
		row.add_child(dot)
	return row


func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

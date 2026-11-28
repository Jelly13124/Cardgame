## The one panel a locked ship room shows: "this room is broken, repair it for
## N Scrap". Repairing is the old building unlock (MetaProgress.unlock_building).
## Emits `repaired` on success; with too little Scrap it shows the shortfall.
extends PanelContainer

const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const S = preload("uid://fkx0uegvv1ot")  # res://ui/common/theme/ship_theme.gd

signal repaired

var building_id := ""
var room_name := ""

var _button: Button
var _short: Label


func _ready() -> void:
	name = "RoomRepairPanel"
	custom_minimum_size = Vector2(620, 0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var box := S.plaque_box(S.PANEL)
	box.content_margin_left = 40
	box.content_margin_right = 40
	box.content_margin_top = 32
	box.content_margin_bottom = 32
	box.set_corner_radius_all(22)
	add_theme_stylebox_override("panel", box)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	add_child(col)

	var title := Label.new()
	title.name = "RepairTitle"
	title.text = tr("UI_SHIP_REPAIR_TITLE").format({"room": room_name})
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", T.display_font(800))
	title.add_theme_font_size_override("font_size", 38)
	title.add_theme_color_override("font_color", T.panel_header())
	col.add_child(title)

	var body := Label.new()
	body.text = tr("UI_SHIP_REPAIR_BODY")
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_override("font", T.display_font(600))
	body.add_theme_font_size_override("font_size", 24)
	body.add_theme_color_override("font_color", T.PANEL_INK)
	col.add_child(body)

	var cost := MetaProgress.next_building_cost(building_id)
	_button = Button.new()
	_button.name = "RepairButton"
	_button.text = tr("UI_SHIP_REPAIR_BUTTON").format({"cost": cost})
	_button.custom_minimum_size = Vector2(380, 76)
	_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_button.focus_mode = Control.FOCUS_NONE
	_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_button.add_theme_font_override("font", T.display_font(700))
	_button.add_theme_font_size_override("font_size", 28)
	T.apply_action_button(_button, "primary")
	_button.pressed.connect(_on_repair)
	col.add_child(_button)

	_short = Label.new()
	_short.name = "RepairShortfallLabel"
	_short.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_short.add_theme_font_override("font", T.display_font(700))
	_short.add_theme_font_size_override("font_size", 22)
	_short.add_theme_color_override("font_color", Color("#a8352c"))
	col.add_child(_short)
	MetaProgress.scrap_changed.connect(_refresh_short)
	_refresh_short(MetaProgress.scrap)


func _refresh_short(_value: int) -> void:
	var missing := MetaProgress.next_building_cost(building_id) - MetaProgress.scrap
	_short.text = tr("UI_SHIP_REPAIR_SHORT").format({"n": missing}) if missing > 0 else ""


func _on_repair() -> void:
	if MetaProgress.unlock_building(building_id):
		AudioManager.play_sfx("reward")
		repaired.emit()
	else:
		AudioManager.play_sfx("ui_back")
		_refresh_short(MetaProgress.scrap)

## A work order for a locked room. The parts counter and repair key both use
## the live scrap wallet; the same building unlock opens its T1 service.
extends PanelContainer

const FC = preload("uid://cdx4fac7r0om2")  # res://ui/base/facility_console.gd

signal repaired

var building_id := ""
var room_id := ""
var _button: Button
var _short: Label
var _parts: Label
var _gauge: ProgressBar


func _ready() -> void:
	name = "RoomRepairPanel"
	custom_minimum_size.x = 632
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", FC.shell(false, Color.WHITE, 26))
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 17)
	add_child(stack)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	stack.add_child(header)
	var title := FC.heading(tr("UI_SHIP_REPAIR_ORDER"), 31)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var status := FC.label(tr("UI_SHIP_REPAIR_OFFLINE"), 21, Color("#993d35"))
	header.add_child(status)

	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", FC.plate(FC.HUD.NAVY, 12, 2, 17))
	stack.add_child(plate)
	var room := HBoxContainer.new()
	room.add_theme_constant_override("separation", 22)
	plate.add_child(room)
	var glyph := FC.HUD.icon(FC.HUD.symbol(room_id), Vector2(70, 70))
	glyph.self_modulate = FC.MINT
	room.add_child(glyph)
	var nameplate := FC.label(tr("UI_SHIP_ROOM_%s" % room_id.to_upper()), 42, FC.WHITE)
	nameplate.name = "RepairTitle"
	room.add_child(nameplate)
	var service := FC.label(tr("UI_SHIP_REPAIR_SERVICE_%s" % building_id.to_upper()), 24)
	service.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(service)
	stack.add_child(FC.rule())

	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 12)
	stack.add_child(line)
	line.add_child(FC.HUD.icon(FC.HUD.symbol("scrap"), Vector2(43, 39)))
	var label := FC.label(tr("UI_SHIP_REPAIR_PARTS"), 24)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(label)
	_parts = FC.label("", 32)
	_parts.name = "RepairMaterials"
	line.add_child(_parts)
	_gauge = ProgressBar.new()
	_gauge.custom_minimum_size.y = 15
	_gauge.show_percentage = false
	_gauge.add_theme_stylebox_override("background", FC.HUD.box(FC.HUD.SOCKET, 6))
	_gauge.add_theme_stylebox_override("fill", FC.HUD.box(Color("#299e83"), 6))
	stack.add_child(_gauge)
	_short = FC.label("", 23, FC.SOFT)
	_short.name = "RepairShortfallLabel"
	stack.add_child(_short)

	_button = FC.key(tr("UI_SHIP_REPAIR_AUTHORIZE"), FC.GOLD, 28)
	_button.custom_minimum_size.y = 70
	_button.name = "RepairButton"
	_button.pressed.connect(_on_repair)
	stack.add_child(_button)
	MetaProgress.scrap_changed.connect(_refresh)
	_refresh(MetaProgress.scrap)


func _refresh(wallet: int) -> void:
	var cost := MetaProgress.next_building_cost(building_id)
	var missing := maxi(cost - wallet, 0)
	_parts.text = "%d / %d" % [mini(wallet, cost), cost]
	_parts.accessibility_name = tr("UI_SHIP_REPAIR_BUTTON").format({"cost": cost})
	_gauge.max_value = maxi(cost, 1)
	_gauge.value = mini(wallet, cost)
	_short.text = tr("UI_SHIP_REPAIR_SHORT").format({"n": missing}) if missing > 0 else tr("UI_SHIP_REPAIR_READY")
	_button.disabled = missing > 0 or MetaProgress.get_building_tier(building_id) > 0


func _on_repair() -> void:
	if MetaProgress.unlock_building(building_id):
		AudioManager.play_sfx("reward")
		repaired.emit()

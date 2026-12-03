## The onboard manual, also accessible through the title screen and the field
## pause menu. All rules come from the same localized pages in either setting.
extends Control

const FC = preload("uid://cdx4fac7r0om2")  # res://ui/base/facility_console.gd
const CHAPTERS := {
	"COMBAT": ["RULES_ENERGY", "RULES_CARDS", "RULES_BATTLE_INPUT", "RULES_BLOCK", "RULES_INTENT", "RULES_CRIT"],
	"STAFF": ["RULES_ATTRS", "RULES_TOOLS", "RULES_EQUIPMENT", "RULES_RELICS"],
	"SHIP": ["RULES_BACKPACK", "RULES_BASE"],
}
const CHAPTER_ICONS := {"COMBAT": "deck", "STAFF": "heart", "SHIP": "bridge"}

var _pages: VBoxContainer
var _scroll: ScrollContainer
var _previous_focus: Control
var _shell: PanelContainer


func _ready() -> void:
	_previous_focus = get_viewport().gui_get_focus_owner()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(FC.HUD.INK, 0.79)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_shell = PanelContainer.new()
	_shell.add_theme_stylebox_override("panel", FC.shell(false, Color.WHITE, 28))
	center.add_child(_shell)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 19)
	_shell.add_child(body)
	var header := HBoxContainer.new()
	body.add_child(header)
	var title := FC.heading(tr("RULES_TITLE"), 37)
	header.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var close := FC.key(tr("RULES_CLOSE"), FC.WHITE, 23)
	close.custom_minimum_size = Vector2(150, 54)
	close.name = "ManualClose"
	close.pressed.connect(_dismiss)
	header.add_child(close)
	body.add_child(FC.rule())

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 23)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(columns)
	var nav := VBoxContainer.new()
	nav.add_theme_constant_override("separation", 11)
	columns.add_child(nav)
	var group := ButtonGroup.new()
	var first: Button
	for chapter: String in CHAPTERS:
		var tab := FC.key(tr("UI_MANUAL_" + chapter), FC.WHITE, 23)
		tab.name = "Manual_" + chapter
		tab.icon = FC.HUD.symbol(CHAPTER_ICONS[chapter])
		tab.expand_icon = true
		tab.add_theme_constant_override("icon_max_width", 32)
		tab.add_theme_color_override("icon_normal_color", FC.INK)
		tab.add_theme_color_override("icon_hover_color", FC.INK)
		tab.add_theme_color_override("icon_pressed_color", FC.INK)
		tab.custom_minimum_size = Vector2(235, 63)
		tab.toggle_mode = true
		tab.button_group = group
		tab.add_theme_stylebox_override("pressed", FC.plate(FC.MINT))
		tab.pressed.connect(_show_chapter.bind(chapter))
		nav.add_child(tab)
		if first == null:
			first = tab
	var paper := PanelContainer.new()
	paper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paper.add_theme_stylebox_override("panel", FC.shell(true, Color.WHITE, 20))
	columns.add_child(paper)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	paper.add_child(_scroll)
	_pages = VBoxContainer.new()
	_pages.name = "ManualText"
	_pages.add_theme_constant_override("separation", 16)
	_pages.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_pages)
	first.button_pressed = true
	_show_chapter("COMBAT")
	first.grab_focus()


func _show_chapter(id: String) -> void:
	_shell.custom_minimum_size = Vector2(1250, 380 + 60 * CHAPTERS[id].size())
	for child in _pages.get_children():
		_pages.remove_child(child)
		child.queue_free()
	for key in CHAPTERS[id]:
		var line := FC.label(tr(key), 23)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.name = key
		_pages.add_child(line)
	_scroll.scroll_vertical = 0


func _dismiss() -> void:
	AudioManager.play_sfx("ui_back")
	if is_instance_valid(_previous_focus) and _previous_focus.is_visible_in_tree():
		_previous_focus.grab_focus()
	queue_free()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_dismiss()

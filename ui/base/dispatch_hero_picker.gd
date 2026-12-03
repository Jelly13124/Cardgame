## Employee selection on a departure order. A choice is provisional until confirmed.
extends ColorRect

signal confirmed(hero_id: String)

const FC = preload("uid://cdx4fac7r0om2")  # res://ui/base/facility_console.gd
const HUD = preload("uid://bce7d8t1gx9nr")  # res://ui/common/theme/bureau_hud.gd
const MODEL_DB = preload("uid://8k42t37sefpw")  # res://core/content/model_db.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd
const PORTRAIT_DIR := "res://battle_scene/assets/images/heroes/"

var roster: Array[String]
var assigned: String
var _selected: String
var _portrait: TextureRect
var _employee_name: Label
var _current: Label
var _stats: Label


static func employee_name(id: String) -> String:
	if id.is_empty():
		return "—"
	var data := MODEL_DB.data("character", id)
	return Settings.t("HERO_%s_NAME" % MODEL_ID.key_entry(id), str(data.get("name", id)))


func _ready() -> void:
	name = "DispatchHeroPicker"
	var body := FC.dialog_body(self, tr("UI_DISPATCH_CHANGE_HERO"), 610)

	var controls: Array[Control] = []
	if roster.size() > 1:
		var choices := OptionButton.new()
		choices.name = "HeroChoices"
		FC.button(choices, FC.WHITE, 25)
		for id in roster:
			choices.add_item(employee_name(id))
		choices.select(roster.find(assigned))
		choices.item_selected.connect(func(i: int) -> void: _show_employee(roster[i]))
		body.add_child(choices)
		controls.append(choices)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", FC.plate(FC.INSET, 12, 2, 12))
	body.add_child(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	card.add_child(row)
	_portrait = HUD.icon(null, Vector2(146, 146))
	row.add_child(_portrait)
	var info := VBoxContainer.new()
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(info)
	_current = FC.label(tr("UI_DISPATCH_CURRENT_HERO"), 20, FC.SOFT)
	_employee_name = FC.label("", 35)
	_stats = FC.label("", 22, FC.SOFT)
	info.add_child(_current)
	info.add_child(_employee_name)
	info.add_child(_stats)
	_show_employee(assigned)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 14)
	body.add_child(actions)
	var back := FC.key(tr("UI_DISPATCH_RETURN_ORDER"), FC.WHITE)
	back.name = "BackToOrder"
	back.custom_minimum_size = Vector2(130, 50)
	back.pressed.connect(dismiss)
	actions.add_child(back)
	var confirm := FC.key(tr("UI_DISPATCH_CONFIRM_HERO"), FC.MINT)
	confirm.name = "ConfirmEmployee"
	confirm.custom_minimum_size = Vector2(194, 50)
	confirm.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		confirmed.emit(_selected)
		queue_free()
	)
	actions.add_child(confirm)
	controls.append(back)
	controls.append(confirm)
	FC.focus_loop(controls)
	confirm.grab_focus()


func _show_employee(id: String) -> void:
	_selected = id
	var hero := MODEL_DB.data("character", id)
	_employee_name.text = employee_name(id)
	_current.visible = id == assigned
	_stats.text = tr("UI_DISPATCH_HERO_STATS").format({
		"hp": int(hero.get("max_health", 50)), "draw": int(hero.get("hand_draw", 5)),
	})
	var sprite := str(hero.get("sprite_id", MODEL_ID.key_entry(id)))
	var path := "%s%s/%s_portrait.png" % [PORTRAIT_DIR, sprite, sprite]
	_portrait.texture = load(path) if ResourceLoader.exists(path) else null
	_portrait.visible = _portrait.texture != null


func dismiss() -> void:
	AudioManager.play_sfx("ui_back")
	queue_free()

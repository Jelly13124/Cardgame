## One rebindable key row: "<action label> …… [current key]". Clicking the key
## button listens for the next key press and saves it via Settings.set_key.
## Instanced (not static) because it needs _input to capture the key press.
## No class_name per project convention.
extends HBoxContainer

const FC = preload("uid://cdx4fac7r0om2")  # res://ui/base/facility_console.gd

var _action: String = ""
var _btn: Button = null
var _listening: bool = false


func setup(action: String, label_text: String) -> void:
	_action = action
	add_theme_constant_override("separation", 12)
	custom_minimum_size.y = 46
	var l := FC.label(label_text, 20)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(l)
	# Cream key cap with ink text (the secondary plate), like every paper button.
	_btn = FC.key("", FC.WHITE, 18)
	_btn.name = "Rebind_" + action
	_btn.custom_minimum_size = Vector2(150, 42)
	_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_btn.pressed.connect(func() -> void: AudioManager.play_sfx("ui_click"))
	_btn.pressed.connect(_start_listening)
	add_child(_btn)
	refresh()


## Re-read the bound key onto the button (public so a "reset" button can refresh).
func refresh() -> void:
	if _btn == null:
		return
	if _listening:
		_btn.text = TranslationServer.translate("SETTINGS_PRESS_KEY")
		return
	var key_name := OS.get_keycode_string(Settings.get_key(_action))
	_btn.text = key_name if key_name != "" else "?"


func _start_listening() -> void:
	_listening = true
	refresh()


func _input(event: InputEvent) -> void:
	if not _listening:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key := event as InputEventKey
		if key.keycode == KEY_ESCAPE:
			_listening = false
			refresh()
			get_viewport().set_input_as_handled()
			return
		_listening = false
		Settings.set_key(_action, key.keycode)
		refresh()
		get_viewport().set_input_as_handled()

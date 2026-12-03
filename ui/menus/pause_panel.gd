## Unified pause / settings overlay. ESC and the ⚙ gear both open it. Top level:
## Resume · Settings · (Abandon) · Quit. "Settings" swaps to the detailed audio /
## key-binding / display controls; Abandon (red, only while a run is active) and Quit
## (red) each ask for confirmation first. Abandon discards the run and returns to the
## home base; Quit exits the application.
##
## No class_name (project convention): owner instances with `.new()`, optionally sets `on_resume`
## and `show_abandon`, then add_childs it (ideally on a high CanvasLayer).
extends Control

const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const FC = preload("uid://cdx4fac7r0om2")  # res://ui/base/facility_console.gd
const SETTINGS_PANEL = preload("uid://ledls51ku43w")  # res://ui/menus/settings_panel.gd
const RULES_PANEL = preload("uid://35njcmwpab3t")  # res://ui/menus/rules_panel.gd
const HOME_BASE_PATH := "uid://c6bvuu6kbx0pq"  # res://ui/base/home_base_scene.tscn

## Called when the player resumes (lets the opener unpause / clear its guard). Optional.
var on_resume: Callable = Callable()
## Show the Abandon → base option (true mid-run; false at the home base where it's moot).
var show_abandon: bool = true

var _body: VBoxContainer  # swapped between the menu, settings, and confirm views
var _shell: PanelContainer
var _at_menu := true
var _return_focus: Control


## Convenience opener: drop the panel on a fresh high CanvasLayer under `host`. No-op if
## one is already open. `abandon` shows the Abandon option (pass RunManager.is_run_active).
static func open(host: Node, abandon: bool, on_resume: Callable = Callable()) -> void:
	if host.get_node_or_null("PauseLayer") != null:
		return
	var layer := CanvasLayer.new()
	layer.name = "PauseLayer"
	layer.layer = 160
	host.add_child(layer)
	var panel = load("uid://dggg8eoy0notq").new()  # res://ui/menus/pause_panel.gd
	panel.show_abandon = abandon
	panel.on_resume = on_resume
	panel._return_focus = host.get_viewport().gui_get_focus_owner()
	panel.tree_exited.connect(layer.queue_free)
	layer.add_child(panel)


func _ready() -> void:
	# and_offsets variant: plain set_anchors_preset AFTER entering the tree recomputes
	# the offsets to preserve the current (0×0) rect, collapsing the panel to the
	# top-left corner and killing the dim overlay.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_frame()
	_show_menu()
	T.fade_in(self)


func _build_frame() -> void:
	var dim := ColorRect.new()
	dim.color = Color(FC.HUD.INK, 0.74)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_shell = PanelContainer.new()
	_shell.name = "PauseConsole"
	_shell.add_theme_stylebox_override("panel", FC.shell(false, Color.WHITE, 28))
	center.add_child(_shell)

	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 14)
	_body.alignment = BoxContainer.ALIGNMENT_CENTER
	_shell.add_child(_body)


func _clear_body() -> void:
	for c in _body.get_children():
		_body.remove_child(c)
		c.queue_free()


# --- Top-level menu ---------------------------------------------------------
func _show_menu() -> void:
	_clear_body()
	_at_menu = true
	_shell.custom_minimum_size.x = 518
	_body.add_child(FC.heading(tr("PAUSE_TITLE"), 38))
	_body.add_child(FC.rule())
	var first := _menu_button("PAUSE_RESUME", _resume, FC.GOLD)
	_body.add_child(first)
	_body.add_child(_menu_button("PAUSE_SETTINGS", _show_settings))
	_body.add_child(_menu_button("MENU_HOWTO", _open_howto))
	if show_abandon:
		_body.add_child(_menu_button("PAUSE_ABANDON", _confirm_abandon, FC.WHITE))
	_body.add_child(_menu_button("PAUSE_QUIT", _confirm_quit, FC.WHITE))
	var keys: Array[Control] = []
	for child in _body.get_children():
		if child is Button:
			keys.append(child)
	FC.focus_loop(keys)
	first.grab_focus()


# --- Settings sub-view (the detailed controls) ------------------------------
func _show_settings() -> void:
	_clear_body()
	_at_menu = false
	_shell.custom_minimum_size.x = 1130
	_body.add_child(FC.heading(tr("SETTINGS_TITLE"), 38))
	_body.add_child(FC.rule())
	_body.add_child(SETTINGS_PANEL.build_columns(_show_settings.call_deferred))
	var back := _menu_button("PAUSE_BACK", _show_menu)
	_body.add_child(back)
	back.grab_focus()


# --- Confirmations ----------------------------------------------------------
func _confirm_abandon() -> void:
	_show_confirm(tr("PAUSE_ABANDON_CONFIRM"), _do_abandon)


func _confirm_quit() -> void:
	_show_confirm(tr("PAUSE_QUIT_CONFIRM"), _do_quit)


func _show_confirm(text: String, on_yes: Callable) -> void:
	_clear_body()
	_at_menu = false
	_shell.custom_minimum_size.x = 544
	_body.add_child(FC.heading(tr("PAUSE_CONFIRM_TITLE"), 33))
	var lbl := FC.label(text, 23)
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.custom_minimum_size = Vector2(440, 0)
	_body.add_child(lbl)
	_body.add_child(FC.rule())
	var yes := _menu_button("PAUSE_CONFIRM_YES", on_yes, Color("#f6aa97"))
	var cancel := _menu_button("PAUSE_CONFIRM_NO", _show_menu)
	_body.add_child(yes)
	_body.add_child(cancel)
	FC.focus_loop([yes, cancel])
	cancel.grab_focus()


func _do_abandon() -> void:
	AudioManager.play_sfx("ui_back")
	Engine.time_scale = 1.0  # in case a battle set a fast-forward
	RunManager.abandon_run()
	SceneTransition.change_to(HOME_BASE_PATH)


func _do_quit() -> void:
	# Save an active run first so "Quit" never destroys progress — the title screen's
	# Continue can resume it next launch. (The player still perceives a direct exit.)
	if RunManager.is_run_active:
		RunManager.save_run()
	get_tree().quit()


func _open_howto() -> void:
	if has_node("RulesLayer"):
		return
	var layer := CanvasLayer.new()
	layer.name = "RulesLayer"
	layer.layer = 170
	add_child(layer)
	var panel = RULES_PANEL.new()
	panel.tree_exited.connect(layer.queue_free)
	layer.add_child(panel)


func _resume() -> void:
	AudioManager.play_sfx("ui_back")
	if is_instance_valid(_return_focus) and _return_focus.is_visible_in_tree():
		_return_focus.grab_focus()
	if on_resume.is_valid():
		on_resume.call()
	queue_free()


# ESC backs out one level (settings/confirm → menu, menu → resume).
func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel") or has_node("RulesLayer"):
		return
	get_viewport().set_input_as_handled()
	if _at_menu:
		_resume()
	else:
		_show_menu()


# --- Small widget helpers ---------------------------------------------------
func _menu_button(key: String, cb: Callable, fill := FC.MINT) -> Button:
	var b := FC.key(tr(key), fill, 25)
	b.name = key
	b.custom_minimum_size.y = 60
	b.pressed.connect(func() -> void: AudioManager.play_sfx("ui_click"))
	b.pressed.connect(cb)
	return b

## DraggableWindow — base for the floating base-UI windows (character / forge).
## Title-bar drag (clamped to viewport), ✕ close, click-to-front, optional
## title-bar icon buttons (add_title_button). Subclass via
## `extends "res://ui/windows/draggable_window.gd"` (no class_name,
## the project preload convention), call `init_window(title, size)` in _ready, then add content into
## `content_root`. Windows that build their OWN header (show_title_bar=false)
## put it into `header_root` — the fixed strip ABOVE the content scroll — and
## mark it draggable with bind_drag_area(). Hosted by window_layer.gd (which
## owns z-order + ESC-close). Chrome uses the v2 scrap-brown + brass theme
## (T.ui_panel / T.ui_titlebar — programmatic fallbacks until the Codex ui_kit
## lands).
extends PanelContainer

const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const S = preload("uid://fkx0uegvv1ot")  # res://ui/common/theme/ship_theme.gd
## Gap kept between a ship-room window and the ship top bar / the screen bottom.
const SHIP_ROOM_MARGIN := 12.0

signal closed

## Scrolled body: content beyond the viewport-capped height scrolls.
var content_root: VBoxContainer
## Fixed strip between the (optional) stock title bar and the content scroll —
## custom headers mounted here stay put (and stay draggable) while the body
## scrolls. Empty (zero-height) unless a subclass adds to it.
var header_root: VBoxContainer
var _drag_active := false
var _drag_offset := Vector2.ZERO
var _title_bar: PanelContainer
var _title_bar_box: HBoxContainer
var _close_btn: Button
## Opened as part of a ship room (workshop, storage; 2026-11-27). The room tabs and
## Esc leave the room, and the ship top bar shows the room name and Caps, so the
## window hides its own close button and any repeated room chrome. Set before
## WindowLayer.open().
var ship_room := false


func init_window(title: String, win_size: Vector2, show_title_bar: bool = true) -> void:
	# Cap to the canvas: a window taller/wider than the viewport can never be
	# closed or dragged sensibly (2026-07-08 owner report: forge + character
	# windows overflowed the bottom). Content beyond the cap scrolls — see
	# _add_scrolled_content, which is also what stops content minimums from
	# growing the PanelContainer past this size.
	var vp := get_viewport_rect().size
	if vp.y > 0.0:
		var max_h := vp.y - 48.0
		if ship_room:  # stay below the ship top bar (content scrolls)
			max_h = vp.y - _top_limit() - SHIP_ROOM_MARGIN
		win_size = Vector2(minf(win_size.x, vp.x - 48.0), minf(win_size.y, max_h))
	custom_minimum_size = win_size
	size = win_size
	add_theme_stylebox_override("panel", T.ui_panel())
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 0)
	add_child(vbox)
	# Openers set position right after WindowLayer.open(); pull the whole frame
	# on-screen once that has happened.
	call_deferred("_clamp_into_viewport")
	if not show_title_bar:
		_add_scrolled_content(vbox)
		gui_input.connect(_on_window_input)
		return

	_title_bar = PanelContainer.new()
	_title_bar.custom_minimum_size = Vector2(0, 42)
	_title_bar.add_theme_stylebox_override("panel", T.ui_titlebar())
	bind_drag_area(_title_bar)
	vbox.add_child(_title_bar)

	_title_bar_box = HBoxContainer.new()
	_title_bar.add_child(_title_bar_box)
	var lbl := Label.new()
	lbl.text = title
	lbl.add_theme_font_size_override("font_size", 20)
	lbl.add_theme_color_override("font_color", T.panel_header())
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_bar_box.add_child(lbl)
	# Square lightline ✕ at its native aspect (owner: no stretched close buttons).
	_close_btn = T.ll_close_button(32.0)
	_close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_close_btn.pressed.connect(close)
	_title_bar_box.add_child(_close_btn)

	_add_scrolled_content(vbox)

	# Click anywhere on the window body → bring to front.
	gui_input.connect(_on_window_input)


## The window body: a fixed header_root strip, then content_root inside a
## v-scroll. The scroll is what makes the viewport cap safe — a tab whose
## content minimum outgrows the window scrolls instead of pushing the frame
## off-screen. When content fits, the scrollbar never shows and the layout is
## identical to the pre-scroll version. header_root sits OUTSIDE the scroll so
## custom headers (char/stash) never scroll away from under the cursor.
func _add_scrolled_content(vbox: VBoxContainer) -> void:
	header_root = VBoxContainer.new()
	header_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(header_root)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	content_root = VBoxContainer.new()
	content_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(content_root)


## Pull the window fully inside the viewport (deferred from init_window so the
## opener's position assignment lands first).
func _clamp_into_viewport() -> void:
	if not is_inside_tree():
		return
	var vp := get_viewport_rect().size
	var min_pos := Vector2(8.0, _top_limit())
	var max_pos := (vp - size - Vector2(8.0, 8.0)).max(min_pos)
	position = position.clamp(min_pos, max_pos)


## Highest y a window may reach: just under the ship top bar in a ship room.
func _top_limit() -> float:
	return S.BAR_HEIGHT + SHIP_ROOM_MARGIN if ship_room else 8.0


## Insert a small flat icon button into the title bar, BEFORE the ✕ close
## button (e.g. the CharacterWindow's Stash toggle). `text_or_icon` is a short
## glyph string ("▣"); `tooltip` is already-translated hover text. Returns the
## Button so callers can rename / restyle it. Call AFTER init_window.
func add_title_button(text_or_icon: String, tooltip: String, cb: Callable) -> Button:
	var b := Button.new()
	if _title_bar_box == null:
		push_warning("add_title_button called on a window without a title bar.")
		return b
	b.text = text_or_icon
	Tooltip.bind_hover(b, tooltip)
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.custom_minimum_size = Vector2(34, 0)
	b.add_theme_font_size_override("font_size", 17)
	b.add_theme_color_override("font_color", T.PANEL_INK_SOFT)
	b.add_theme_color_override("font_hover_color", T.panel_header())
	b.pressed.connect(cb)
	_title_bar_box.add_child(b)
	if is_instance_valid(_close_btn):
		_title_bar_box.move_child(b, _close_btn.get_index())
	return b


func bind_drag_area(area: Control) -> void:
	area.mouse_filter = Control.MOUSE_FILTER_STOP
	area.gui_input.connect(_on_title_input.bind(area))


func close() -> void:
	closed.emit()
	queue_free()


func _on_window_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var wl := get_parent()
		if wl and wl.has_method("bring_to_front"):
			wl.bring_to_front(self)


## Drag math is EVENT-driven on purpose: `event.position` is local to `area`
## (the bound control the signal fired on), lifted into layer space via the
## area's global transform — the same space as this window's global_position.
## The old get_global_mouse_position() polled the OS cursor through the
## DisplayServer, which desyncs from the delivered gui events under the
## viewport-stretch transform, touch emulation (finger drag moves no OS
## cursor), pen input, and synthetic/injected events — presses landed
## (_drag_active flipped) but the move resolved to `pos = mouse - (mouse -
## pos)` = frozen window (2026-07-08 "can't drag any base window" report).
func _on_title_input(event: InputEvent, area: Control) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_drag_active = event.pressed
		_drag_offset = area.get_global_transform() * event.position - global_position
		if event.pressed:
			var wl := get_parent()
			if wl and wl.has_method("bring_to_front"):
				wl.bring_to_front(self)
	elif event is InputEventMouseMotion and _drag_active:
		var mouse: Vector2 = area.get_global_transform() * event.position
		var vp := get_viewport_rect().size
		# .max guards a window larger than the viewport: a negative clamp range
		# would invert (max < min) and pin the window off-screen.
		var min_pos := Vector2(0.0, _top_limit() if ship_room else 0.0)
		var max_pos := (vp - size).max(min_pos)
		global_position = (mouse - _drag_offset).clamp(min_pos, max_pos)

## The bridge's work orders. Today's contracts retain their own illustrations;
## the monitor beside them follows every held contract, including older orders.
extends "res://ui/base/building_screen_base.gd"

const HUD = preload("uid://bce7d8t1gx9nr")  # res://ui/common/theme/bureau_hud.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd

var _shelf: HBoxContainer
var _held: VBoxContainer
var _occupied: Label
var _back: Button
var _take_buttons: Array[Control] = []


func _build() -> void:
	MetaProgress.refresh_bounty_shelf_if_stale()
	_add_scene_background()
	var veil := ColorRect.new()
	veil.color = Color(HUD.INK, 0.43)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(veil)

	var shell := PanelContainer.new()
	shell.name = "JobBoardBountyPanel"
	shell.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shell.offset_left = 66
	shell.offset_right = -66
	shell.offset_top = S.BAR_HEIGHT + 43
	shell.offset_bottom = -58
	shell.add_theme_stylebox_override("panel", FC.shell(false, Color.WHITE, 30))
	add_child(shell)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 18)
	shell.add_child(body)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 18)
	body.add_child(header)
	var title := FC.heading(tr("UI_SHIP_BOARD_TITLE"), 43)
	title.get_child(0).name = "BuildingTopBarTitle"
	header.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	_back = FC.key("←  " + tr("UI_PLANET_BACK"), FC.MINT, 23)
	_back.name = "BuildingCloseButton"
	_back.custom_minimum_size = Vector2(250, 60)
	_back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_back.pressed.connect(_on_close_pressed)
	header.add_child(_back)
	body.add_child(FC.rule())

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 28)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(columns)
	var offers := VBoxContainer.new()
	offers.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	offers.size_flags_stretch_ratio = 2.85
	offers.add_theme_constant_override("separation", 12)
	columns.add_child(offers)
	offers.add_child(FC.label(tr("UI_DISPATCH_DAILY"), 34))
	_shelf = HBoxContainer.new()
	_shelf.name = "JobBoardBountyShelf"
	_shelf.add_theme_constant_override("separation", 14)
	_shelf.size_flags_vertical = Control.SIZE_EXPAND_FILL
	offers.add_child(_shelf)
	_add_active_monitor(columns)

	MetaProgress.bounties_changed.connect(_rebuild_content)
	_rebuild_content()
	_first_action().grab_focus()


func _add_active_monitor(parent: Container) -> void:
	var glass := PanelContainer.new()
	glass.name = "ActiveContractMonitor"
	glass.custom_minimum_size.x = 375
	glass.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var frame := HUD.box(HUD.NAVY, 18, HUD.INK, 3)
	frame.set_content_margin_all(23)
	glass.add_theme_stylebox_override("panel", frame)
	parent.add_child(glass)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 13)
	glass.add_child(column)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 10)
	column.add_child(heading)
	var title := FC.label(tr("UI_DISPATCH_HELD"), 28, HUD.CREAM)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	_occupied = FC.label("", 27, HUD.MINT)
	_occupied.name = "HeldCount"
	heading.add_child(_occupied)
	column.add_child(FC.rule(Color("#617087")))
	var scroll := ScrollContainer.new()
	scroll.name = "ActiveContractScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	_held = VBoxContainer.new()
	_held.name = "ActiveContractList"
	_held.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_held.add_theme_constant_override("separation", 15)
	scroll.add_child(_held)
	column.add_child(FC.rule(Color("#617087")))
	var policy := FC.label(tr("UI_DISPATCH_AUTOPAY"), 20, HUD.MUTED)
	policy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(policy)


func _rebuild_content() -> void:
	var focused := get_viewport().gui_get_focus_owner()
	var moved_action := focused != null and _shelf.is_ancestor_of(focused)
	for list in [_shelf, _held]:
		for child in list.get_children():
			list.remove_child(child)
			child.queue_free()
	_take_buttons.clear()
	for id in MetaProgress.bounty_shelf:
		var data := MetaProgress.get_bounty_data(str(id))
		if not data.is_empty():
			_shelf.add_child(_build_poster_card(str(id), data))
	if _shelf.get_child_count() == 0:
		var empty := FC.label(tr("UI_OUTPOST_BOUNTY_EMPTY"), 28, FC.SOFT)
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_shelf.add_child(empty)
	else:
		# Each daily slot keeps its width as completed contracts leave the shelf.
		for unused in range(_shelf.get_child_count(), MetaProgress.BOUNTY_SHELF_SIZE):
			var space := Control.new()
			space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			space.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_shelf.add_child(space)
	for entry in MetaProgress.active_bounties:
		if entry is Dictionary:
			_add_held_contract(entry)
	_occupied.text = "%d / %d" % [MetaProgress.active_bounties.size(), MetaProgress.MAX_ACTIVE_BOUNTIES]
	if _held.get_child_count() == 0:
		var hint := FC.label(tr("UI_DISPATCH_HELD_EMPTY"), 23, HUD.MUTED)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_held.add_child(hint)
	var controls: Array[Control] = [_back]
	controls.append_array(_take_buttons)
	FC.focus_loop(controls)
	for button in _take_buttons:
		button.focus_neighbor_top = button.get_path_to(_back)
	if moved_action:
		_first_action().grab_focus()


func _first_action() -> Control:
	return _take_buttons[0] if not _take_buttons.is_empty() else _back


func _build_poster_card(id: String, data: Dictionary) -> PanelContainer:
	var token := MODEL_ID.key_entry(id)
	var card := PanelContainer.new()
	card.name = "JobBoardPoster_%s" % token
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", FC.shell(true, Color.WHITE, 14))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 11)
	card.add_child(col)
	var hard := str(data.get("tier", "")) == "hard"
	var art := Panel.new()
	art.name = "PosterArt_%s" % token
	art.custom_minimum_size.y = 212
	art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	art.clip_contents = true
	var art_ink := Color("#e4bd83") if hard else Color("#b3d3c9")
	art.add_theme_stylebox_override("panel", FC.plate(art_ink, 11, 2, 0))
	col.add_child(art)
	var art_path := "res://run_system/assets/images/ui/bounty_posters/poster_art_%s.png" % token
	if ResourceLoader.exists(art_path):
		var pic := HUD.icon(load(art_path), Vector2.ZERO)
		pic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		pic.offset_top = 32
		pic.offset_bottom = -5
		pic.offset_left = 7
		pic.offset_right = -7
		art.add_child(pic)
	var tier := PanelContainer.new()
	tier.position = Vector2(10, 10)
	var tier_style := HUD.box(HUD.INK, 6)
	tier_style.content_margin_left = 11
	tier_style.content_margin_right = 11
	tier.add_theme_stylebox_override("panel", tier_style)
	tier.add_child(FC.label(tr("UI_DISPATCH_HARD") if hard else tr("UI_DISPATCH_STANDARD"), 18, HUD.CREAM))
	art.add_child(tier)
	var title := FC.label(_bounty_title(id, data), 31)
	title.name = "PosterTitle"
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(title)
	var objective := FC.label(_objective(data.get("objective", {})), 23, FC.SOFT)
	objective.name = "PosterObjective"
	objective.custom_minimum_size.y = 74
	objective.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(objective)
	col.add_child(FC.rule(Color("#b5aaab")))
	col.add_child(FC.label(tr("UI_DISPATCH_PAYOUT"), 18, FC.SOFT))
	col.add_child(_reward_row(data.get("reward", {})))
	var take := FC.key(tr("UI_OUTPOST_BOUNTY_TAKE"), FC.GOLD, 24)
	take.name = "TakeBounty_%s" % token
	take.custom_minimum_size.y = 61
	take.disabled = MetaProgress.is_bounty_active(id) or MetaProgress.active_bounties.size() >= MetaProgress.MAX_ACTIVE_BOUNTIES
	if MetaProgress.is_bounty_active(id):
		take.text = "✓  " + tr("UI_OUTPOST_BOUNTY_TAKEN")
	elif take.disabled:
		take.text = tr("UI_DISPATCH_FULL")
		Tooltip.bind_hover(take, tr("UI_OUTPOST_BOUNTY_FULL"))
	else:
		take.pressed.connect(_take_bounty.bind(id))
		_take_buttons.append(take)
	col.add_child(take)
	return card


func _add_held_contract(entry: Dictionary) -> void:
	var id := str(entry.get("id", ""))
	var data := MetaProgress.get_bounty_data(id)
	if data.is_empty():
		return
	if _held.get_child_count() > 0:
		_held.add_child(FC.rule(Color("#4a576e")))
	var record := VBoxContainer.new()
	record.name = "HeldContract_%s" % MODEL_ID.key_entry(id)
	record.add_theme_constant_override("separation", 5)
	_held.add_child(record)
	var title := FC.label(_bounty_title(id, data), 26, HUD.CREAM)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	record.add_child(title)
	var objective: Dictionary = data.get("objective", {})
	var description := FC.label(_objective(objective), 19, HUD.MUTED)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	record.add_child(description)
	var progress := HBoxContainer.new()
	progress.add_theme_constant_override("separation", 12)
	record.add_child(progress)
	var target := maxi(1, int(objective.get("count", 1)))
	var amount := clampi(int(entry.get("progress", 0)), 0, target)
	var bar := ProgressBar.new()
	bar.name = "BountyProgress"
	bar.max_value = target
	bar.value = amount
	bar.show_percentage = false
	bar.custom_minimum_size.y = 12
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("background", HUD.box(Color("#4b5871"), 6))
	bar.add_theme_stylebox_override("fill", HUD.box(HUD.MINT, 6))
	progress.add_child(bar)
	progress.add_child(FC.label("%d / %d" % [amount, target], 20, HUD.MINT))
	record.add_child(_reward_row(data.get("reward", {}), true))


func _reward_row(reward: Dictionary, compact := false) -> Control:
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 12)
	row.add_theme_constant_override("v_separation", 3)
	var ink := HUD.CREAM if compact else FC.INK
	var icon_px := 26 if compact else 36
	var label_px := 18 if compact else 24
	for currency in ["caps", "scrap"]:
		var amount := int(reward.get(currency, 0))
		if currency == "scrap":
			amount += int(reward.get("core", 0))
		if amount == 0:
			continue
		var item := HBoxContainer.new()
		item.add_theme_constant_override("separation", 4)
		item.add_child(HUD.icon(HUD.symbol(currency), Vector2.ONE * icon_px))
		var words := tr("UI_SHIP_CURRENCY_%s" % currency.to_upper())
		item.add_child(FC.label("%d %s" % [amount, words], label_px, ink))
		row.add_child(item)
	var tier := str(reward.get("equipment", ""))
	if not tier.is_empty():
		var tier_name := Settings.t("UI_MARKET_RARITY_%s" % tier.to_upper(), tier)
		var equipment := tr("UI_BOUNTY_REWARD_EQUIP").format({"t": tier_name})
		row.add_child(FC.label(equipment, label_px, ink))
	return row


func _bounty_title(id: String, data: Dictionary) -> String:
	return Settings.t("BOUNTY_%s_TITLE" % MODEL_ID.key_entry(id), str(data.get("title", id)))


func _objective(data: Dictionary) -> String:
	var kind := str(data.get("type", ""))
	var count := int(data.get("count", 1))
	return Settings.t("UI_BOUNTY_OBJ_%s" % kind.to_upper(), "%s × %d" % [kind, count]).format({"n": count})


func _take_bounty(id: String) -> void:
	AudioManager.play_sfx("purchase" if MetaProgress.take_bounty(id) else "error")


func _close() -> void:
	if get_parent() is CanvasLayer and get_parent().get_parent() != null:
		var board := get_parent().get_parent().find_child("JobBoard", true, false) as Control
		if is_instance_valid(board) and board.is_visible_in_tree():
			board.grab_focus()
	super._close()

## Permanent attribute and vitality upgrades at the company reprinting station.
extends "res://ui/base/building_screen_base.gd"


func _build_content(container: VBoxContainer) -> void:
	MetaProgress.caps_changed.connect(func(_v: int) -> void: _rebuild(container))
	MetaProgress.buildings_changed.connect(func() -> void: _rebuild(container))
	MetaProgress.upgrades_changed.connect(func() -> void: _rebuild(container))
	_rebuild(container)


func _rebuild(container: VBoxContainer) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()

	var board := PanelContainer.new()
	board.name = "ClinicAugmentConsole"
	board.custom_minimum_size = Vector2(minf(1036.0, get_viewport_rect().size.x * 0.535) - 58, 0)
	board.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.add_theme_stylebox_override("panel", FC.shell(false, Color.WHITE, 23))
	container.add_child(board)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 15)
	board.add_child(stack)
	stack.add_child(FC.heading(tr("UI_CLINIC_ATTR_TITLE"), 42))

	var rack := PanelContainer.new()
	rack.add_theme_stylebox_override("panel", FC.shell(true, Color.WHITE, 12))
	rack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_child(rack)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 10)
	rack.add_child(rows)
	if MetaProgress.building_can("clinic", "attr_perks"):
		for perk_id in MetaProgress.CYBER_DOC_PERKS:
			rows.add_child(_build_attr_perk_row(str(perk_id)))
	else:
		rows.add_child(_note(tr("UI_CLINIC_LOCKED_ATTR")))

	var modules := HBoxContainer.new()
	modules.add_theme_constant_override("separation", 14)
	modules.custom_minimum_size.y = 200
	stack.add_child(modules)
	modules.add_child(_build_vitals_card())
	modules.add_child(_build_cap_card())


func _build_attr_perk_row(perk_id: String) -> Control:
	var attr := str(MetaProgress.CYBER_DOC_PERKS[perk_id])
	var lvl := MetaProgress.get_caps_perk_level(perk_id)
	var cap := MetaProgress.attr_perk_cap()
	var panel := PanelContainer.new()
	panel.name = "ClinicAttribute_%s" % attr
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", FC.shell(true, Color.WHITE, 9))
	Tooltip.bind_hover(panel, "%s — %s" % [
		tr("UI_CLINIC_PERK_%s" % perk_id.to_upper()),
		tr("UI_CLINIC_PERK_LEVEL").format({"cur": lvl, "max": cap}),
	])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 15)
	panel.add_child(row)
	row.add_child(FC.HUD.icon(T.attribute_icon(attr), Vector2(55, 55)))
	var title := FC.label(tr("UI_COMBAT_ATTR_%s" % attr.to_upper()), 34)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title)
	var level := HBoxContainer.new()
	level.add_theme_constant_override("separation", 7)
	level.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	level.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(level)
	for i in range(MetaProgress.HIGH_PERK_CAP):
		var pip := Panel.new()
		pip.custom_minimum_size = Vector2(29,29)
		var color := FC.MINT if i < lvl else FC.DISABLED
		if i >= cap:
			color = FC.WHITE
		pip.add_theme_stylebox_override("panel", FC.plate(color, 7, 2, 0))
		level.add_child(pip)
	row.add_child(_buy_button(perk_id, Vector2(146, 60)))
	return panel


func _buy_button(perk_id: String, plaque_size: Vector2) -> Control:
	var buy := Button.new()
	buy.custom_minimum_size = plaque_size
	buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var maxed := MetaProgress.get_caps_perk_level(perk_id) >= MetaProgress.attr_perk_cap()
	var cost := MetaProgress.caps_perk_cost(perk_id)
	FC.button(buy, FC.GOLD)
	buy.disabled = maxed or MetaProgress.caps < cost
	if maxed:
		buy.text = tr("UI_CLINIC_PERK_MAX")
	else:
		T.centered_currency_button_content(buy, cost, "caps", 23, 29, true, 8)
		FC.currency_art(buy, "caps", 30, 38)
		buy.pressed.connect(func(): MetaProgress.buy_caps_perk(perk_id))
	return buy


func _module(node_name: String, title: String, icon: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = node_name
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", FC.shell(true, Color.WHITE, 13))
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 8)
	panel.add_child(body)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	head.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(head)
	head.add_child(_icon(icon, 50))
	head.add_child(FC.label(title, 28))
	panel.set_meta("header", head)
	panel.set_meta("body", body)
	return panel


func _build_vitals_card() -> Control:
	var card := _module("ClinicVitalsCard", tr("UI_CLINIC_VITALS_TITLE"), "icon_heart")
	var body := card.get_meta("body") as VBoxContainer
	if not MetaProgress.building_can("clinic", "max_hp_perk"):
		body.add_child(_note(tr("UI_CLINIC_LOCKED_HP")))
		return card
	var head := card.get_meta("header") as HBoxContainer
	head.add_child(FC.label("+%d" % MetaProgress.CYBER_HP_PER_LEVEL, 33, Color("#146c60")))
	var buy := _buy_button(MetaProgress.CYBER_HP_PERK, Vector2(184, 65))
	body.add_child(buy)
	Tooltip.bind_hover(card, tr("UI_CLINIC_PERK_LEVEL").format({
		"cur": MetaProgress.get_caps_perk_level(MetaProgress.CYBER_HP_PERK), "max": MetaProgress.attr_perk_cap()
	}))
	return card


func _build_cap_card() -> Control:
	var card := _module("ClinicCapCard", tr("UI_CLINIC_CAP_TITLE"), "icon_uparrow")
	var head := card.get_meta("header") as HBoxContainer
	var body := card.get_meta("body") as VBoxContainer
	var unlocked := MetaProgress.building_can("clinic", "high_cap")
	head.add_child(FC.label(str(MetaProgress.HIGH_PERK_CAP), 33, Color("#146c60")))
	var stamp := PanelContainer.new()
	stamp.custom_minimum_size.y = 65
	stamp.add_theme_stylebox_override("panel", FC.plate(FC.MINT if unlocked else FC.DISABLED))
	var state := FC.label("T3  " + tr("UI_CLINIC_CAP_UNLOCKED") if unlocked else tr("UI_CLINIC_CAP_T3_UNLOCK"), 27)
	state.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stamp.add_child(state)
	body.add_child(stamp)
	return card


func _note(text: String) -> Label:
	var l := FC.label(text, 21, FC.SOFT)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _icon(key: String, px: int) -> TextureRect:
	var art := TextureRect.new()
	art.texture = T.lightline_tex(key)
	art.custom_minimum_size = Vector2(px, px)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return art

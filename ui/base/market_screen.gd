## The company shop sells rotating tools and equipment, converts resources,
## and fits permanent reroll tokens in the merchant's column.
extends "res://ui/base/building_screen_base.gd"

const MODEL_DB = preload("uid://8k42t37sefpw")  # res://core/content/model_db.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd
const EQUIPMENT_ICON := preload("uid://c6mjhfe52nqj5")  # res://ui/common/equipment_icon.gd
const EQUIP_TOOLTIP := preload("uid://c6r8gr4gvx8ts")  # res://ui/common/equip_tooltip.gd
## Pixel geometry measured from the accepted 1672×941 concept and mapped to
## 1920×1080. The normal project stretch policy scales this composition at
## other resolutions without changing the internal proportions.
const CONTENT_MIN_HEIGHT := 869.0
const MERCHANT_SCENE_WIDTH := 490.0
## The company sales robot (Codex, crew round 2), standing in the clerk's column.
const MARKET_CLERK_PATH := "res://run_system/assets/images/ui/market/npc_shop_clerk.png"
const SHIP_UPGRADE_ROW = preload("uid://b5mec93p6sl7t")  # res://ui/base/facility_upgrade_row.gd
## Reward reroll tokens, a permanent upgrade sold at the shop (was the Outpost's).
const REROLL_UPGRADE_ID := "base:reroll_tokens"
const TOOL_SECTION_HEIGHT := 329.0
const EQUIP_SECTION_HEIGHT := 367.0
const CONVERT_SECTION_HEIGHT := 169.0
const TOOL_CARD_HEIGHT := 254.0
const EQUIP_CARD_HEIGHT := 301.0
const SHELF_CARD_GAP := 10
const SHELF_ICON := Vector2(154, 154)
const EQUIP_SHELF_ICON := Vector2(178, 178)

## Stock, prices and conversion rates: core/meta/market.gd.
const MARKET = preload("uid://brturtmxacges")  # res://core/meta/market.gd

const RARITY_COLORS := {
	"common": Color("#fffaf4"),
	"uncommon": Color("#d7e9ff"),
	"rare": Color("#ecd9ff"),
}
const PRICE_COLOR := Color(1.0, 0.84, 0.18)

## Rolled equipment stock — set once for the session in _build_content. Each
## entry: {base, rarity, price}. Stable until refreshed.
var _equip_stock: Array = []
## Rolled tool stock — set once for the session in _build_content. Each
## entry: tool_id String. Stable until refreshed.
var _tool_stock: Array = []
## How many times the refresh has been used this visit (price escalates).
var _refresh_uses: int = 0
var _sold_tools: Dictionary = {}
var _sold_equipment: Dictionary = {}
var _balance_refresh_pending := false
## Transient feedback line for the last conversion. Kept as data (not a node)
## because the whole content box is rebuilt on every currency change — the
## conversion section re-renders it after each rebuild.
var _convert_status_text: String = ""

## The whole content host, so currency/building changes can rebuild the lists.
var _market_box: VBoxContainer = null


## Language changes redraw the counter within the same visit.
func current_visit() -> Dictionary:
	return {"tools": _tool_stock, "equipment": _equip_stock, "sold_tools": _sold_tools,
		"sold_equipment": _sold_equipment, "refreshes": _refresh_uses}


func restore_visit(visit: Dictionary) -> void:
	_tool_stock = visit.tools
	_equip_stock = visit.equipment
	_sold_tools = visit.sold_tools
	_sold_equipment = visit.sold_equipment
	_refresh_uses = visit.refreshes


func _build_content(container: VBoxContainer) -> void:
	# Roll stock once for the session (stable until refreshed).
	if _tool_stock.is_empty():
		_tool_stock = MARKET.roll_tool_stock()
	if _equip_stock.is_empty():
		_equip_stock = MARKET.roll_equip_stock()

	_market_box = container
	# Repaint on currency / building changes. The base already connects _refresh
	# (badge/action button); we add our own content rebuild on the same signals.
	if not MetaProgress.caps_changed.is_connected(_on_market_changed):
		MetaProgress.caps_changed.connect(_on_market_changed)
	if not MetaProgress.scrap_changed.is_connected(_on_market_changed):
		MetaProgress.scrap_changed.connect(_on_market_changed)
	if not MetaProgress.buildings_changed.is_connected(_rebuild_market):
		MetaProgress.buildings_changed.connect(_rebuild_market)
	if not MetaProgress.upgrades_changed.is_connected(_rebuild_market):
		MetaProgress.upgrades_changed.connect(_rebuild_market)

	_populate(container)


func _on_market_changed(_v: int) -> void:
	# Wait until the whole transaction has settled. This keeps a purchase
	# callback's button alive through a spend/refund or two-currency exchange.
	if not _balance_refresh_pending:
		_balance_refresh_pending = true
		_refresh_affordability.call_deferred()


func _refresh_affordability() -> void:
	_balance_refresh_pending = false
	if not is_instance_valid(_market_box):
		return
	for node in _market_box.find_children("*", "Button", true, false):
		var btn := node as Button
		if not btn.has_meta("offer_cost"):
			continue
		var funds := MetaProgress.caps if btn.get_meta("offer_currency") == "caps" else MetaProgress.scrap
		btn.disabled = bool(btn.get_meta("sold", false)) or funds < int(btn.get_meta("offer_cost"))
	for node in _market_box.find_children("ExchangeInput", "SpinBox", true, false):
		var input := node as SpinBox
		var funds := MetaProgress.caps if input.get_meta("currency") == "caps" else MetaProgress.scrap
		input.editable = funds >= input.step
		input.max_value = maxf(input.step, floorf(float(funds) / input.step) * input.step)


func _tag_price(btn: Button, cost: int, currency := "caps") -> void:
	btn.set_meta("offer_cost", cost)
	btn.set_meta("offer_currency", currency)


func _rebuild_market() -> void:
	if not is_instance_valid(_market_box):
		return
	for child in _market_box.get_children():
		_market_box.remove_child(child)
		child.queue_free()
	_populate(_market_box)


## Exact concept composition. The ship shop painting has no clerk in it, so the
## sales robot is its own layer in the measured 456px left column, above the
## reroll upgrade row.
func _populate(container: VBoxContainer) -> void:
	var columns := HBoxContainer.new()
	columns.name = "MarketNpcAndServices"
	columns.add_theme_constant_override("separation", 18)
	columns.custom_minimum_size = Vector2(0, CONTENT_MIN_HEIGHT)
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	container.add_child(columns)

	# Left column: the clerk's spot, with the reward-reroll upgrade at its foot
	# (2026-11-28: the company shop sells it now that the Outpost is gone).
	var merchant_column := VBoxContainer.new()
	merchant_column.name = "MarketMerchantColumn"
	merchant_column.custom_minimum_size = Vector2(MERCHANT_SCENE_WIDTH, CONTENT_MIN_HEIGHT)
	merchant_column.size_flags_horizontal = Control.SIZE_FILL
	merchant_column.add_theme_constant_override("separation", 12)
	merchant_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	columns.add_child(merchant_column)
	var merchant_space := Control.new()
	merchant_space.name = "MarketMerchantSceneSpacer"
	merchant_space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	merchant_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	merchant_column.add_child(merchant_space)
	var clerk := _build_npc_art_stage(MARKET_CLERK_PATH, "MarketShopClerk", Vector2.ZERO, "icon_caps")
	# A separate waist-up clerk rests his forearm on the painted counter.
	clerk.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clerk.anchor_top = 0.0
	clerk.anchor_bottom = 0.0
	clerk.offset_top = 158
	clerk.offset_bottom = 578
	clerk.offset_left = 8
	clerk.offset_right = -2
	var portrait := clerk.get_child(0) as TextureRect
	if portrait:
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	merchant_space.add_child(clerk)
	var reroll := SHIP_UPGRADE_ROW.new(REROLL_UPGRADE_ID, "icon_refresh")
	reroll.custom_minimum_size.y = 184
	merchant_column.add_child(reroll)

	var services := VBoxContainer.new()
	services.name = "MarketServiceColumn"
	services.add_theme_constant_override("separation", 8)
	services.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	services.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_child(services)

	# T1: tool shop (Caps). The header refresh button renders in BOTH states so
	# the ungated refresh stays reachable exactly as before the reskin.
	if MetaProgress.building_can("market", "tool_shop"):
		services.add_child(_build_tool_section())
	else:
		services.add_child(
			_locked_section(tr("UI_MARKET_TOOL_SHELF"), 1, true, TOOL_SECTION_HEIGHT)
		)

	# T2: equipment shop (Caps).
	if MetaProgress.building_can("market", "equip_shop"):
		services.add_child(_build_equip_section())
	else:
		services.add_child(
			_locked_section(tr("UI_MARKET_EQUIP_SHELF"), 2, false, EQUIP_SECTION_HEIGHT)
		)

	# T3: resource conversion (Caps↔Scrap) — from the old Warehouse.
	if MetaProgress.building_can("market", "resource_convert"):
		services.add_child(_build_convert_section())
	else:
		services.add_child(
			_locked_section(tr("UI_MARKET_CONVERT_TITLE"), 3, false, CONVERT_SECTION_HEIGHT)
		)


# --- Tool shop (T1, Caps) ---------------------------------------------------


func _build_tool_section() -> Control:
	var section := _make_section(tr("UI_MARKET_TOOL_SHELF"), true)
	section.name = "MarketToolShelf"
	section.custom_minimum_size = Vector2(0, TOOL_SECTION_HEIGHT)
	var body := section.get_meta("body") as VBoxContainer

	if _tool_stock.is_empty():
		var empty := Label.new()
		empty.text = tr("UI_MARKET_TOOL_EMPTY")
		_style_label(empty, 18, TOK_TEXT_DIM, 1)
		body.add_child(empty)
		return section

	# Concept: five tool cards stretch to fill one dominant shelf row.
	var shelf := HBoxContainer.new()
	shelf.add_theme_constant_override("separation", SHELF_CARD_GAP)
	shelf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(shelf)
	for tool_id in _tool_stock:
		shelf.add_child(_build_tool_tile(str(tool_id)))
	return section


## One exact-concept tool card. The generated full-height card is the only item
## frame; icon, name and price are laid over its quiet interior.
## Purchase path unchanged: _on_buy_tool (spend → add_tool_to_backpack → refund
## on full backpack).
func _build_tool_tile(tool_id: String) -> Control:
	var data := RunManager.get_tool_data(tool_id)
	var tool_name := Settings.t("TOOL_%s_TITLE" % MODEL_ID.key_entry(tool_id), str(data.get("title", tool_id)))

	var card := PanelContainer.new()
	card.name = "MarketToolTile_%s" % MODEL_ID.key_entry(tool_id)
	card.custom_minimum_size = Vector2(0, TOOL_CARD_HEIGHT)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var tool_desc := Settings.t("TOOL_%s_DESC" % MODEL_ID.key_entry(tool_id), "")
	var tool_tip := "[b]%s[/b]" % tool_name
	if not tool_desc.is_empty():
		tool_tip += "\n%s" % tool_desc
	Tooltip.bind_hover(card, tool_tip)
	card.add_theme_stylebox_override(
		"panel", FC.shell(true, Color.WHITE, 4)
	)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	card.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(col)

	var icon_holder := CenterContainer.new()
	icon_holder.custom_minimum_size = Vector2(0, 143)
	icon_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	icon_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(icon_holder)
	var icon_path := str(data.get("icon", ""))
	var tex: Texture2D = null
	if icon_path != "" and ResourceLoader.exists(icon_path):
		tex = load(icon_path) as Texture2D
	if tex:
		var icon := TextureRect.new()
		icon.custom_minimum_size = SHELF_ICON
		icon.texture = tex
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		icon_holder.add_child(icon)
	else:
		var glyph := Label.new()
		glyph.custom_minimum_size = SHELF_ICON
		glyph.text = tool_name.substr(0, 1) if tool_name != "" else "?"
		glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		glyph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		glyph.add_theme_font_size_override("font_size", 34)
		glyph.add_theme_color_override("font_color", Color("#fffaf4"))
		icon_holder.add_child(glyph)

	# Frameless name line (tools keep their names — they're hand-authored).
	var name_lbl := Label.new()
	name_lbl.text = tool_name
	name_lbl.custom_minimum_size = Vector2(0, 32)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_lbl.add_theme_font_override("font", FC.HUD.font())
	_style_label(name_lbl, 22, FC.INK, 0)
	col.add_child(name_lbl)

	var buy_btn := _price_footer(MARKET.tool_price(), 175.0, 47.0)
	buy_btn.disabled = MetaProgress.caps < MARKET.tool_price()
	if _sold_tools.has(tool_id):
		_mark_sold(buy_btn)
	buy_btn.pressed.connect(_on_buy_tool.bind(tool_id, buy_btn))
	col.add_child(buy_btn)

	return card


func _on_buy_tool(tool_id: String, btn: Button) -> void:
	if _sold_tools.has(tool_id) or not MetaProgress.spend_caps(MARKET.tool_price()):
		return
	if not RunManager.add_tool_to_backpack(tool_id):
		# Backpack full → refund the Caps so the player isn't charged for nothing.
		MetaProgress.add_caps(MARKET.tool_price())
		if is_instance_valid(btn):
			_set_price_button_status(btn, tr("UI_MARKET_BACKPACK_FULL"))
		return
	_sold_tools[tool_id] = true
	if is_instance_valid(btn):
		_mark_sold(btn)


# --- Equipment shop (T2, Caps) ----------------------------------------------


func _build_equip_section() -> Control:
	# No refresh button here: the tool-shelf one rerolls BOTH shelves for one
	# cost, so a second identical button just misled (owner 2026-07-08).
	var section := _make_section(tr("UI_MARKET_EQUIP_SHELF"))
	section.name = "MarketEquipmentShelf"
	section.custom_minimum_size = Vector2(0, EQUIP_SECTION_HEIGHT)
	var body := section.get_meta("body") as VBoxContainer

	if _equip_stock.is_empty():
		var empty := Label.new()
		empty.text = tr("UI_MARKET_EQUIP_EMPTY")
		_style_label(empty, 18, Color(0.8, 0.74, 0.6), 1)
		body.add_child(empty)
		return section

	var shelf := HBoxContainer.new()
	shelf.add_theme_constant_override("separation", SHELF_CARD_GAP)
	shelf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(shelf)
	for entry in _equip_stock:
		shelf.add_child(_build_equip_tile(entry))
	return section


## One exact-concept equipment card. The generated complete card shell owns the
## rarity frame; the inner EquipmentIcon contributes only the illustration.
## A rarity·slot line replaces generated names. Hover shows the shared tooltip.
## Purchase path unchanged: _on_buy_equipment (spend → instance → stash → refund
## on full stash).
func _build_equip_tile(entry: Dictionary) -> Control:
	var base_id: String = str(entry.get("base", ""))
	var rarity: String = str(entry.get("rarity", "common"))
	var price: int = int(entry.get("price", 0))
	var data := RunManager.get_equipment_data(base_id)
	var slot := str(data.get("slot", "head"))
	var equip_name := Settings.t("EQUIP_%s_NAME" % MODEL_ID.key_entry(base_id), str(data.get("name", base_id)))

	var card := PanelContainer.new()
	card.name = "MarketEquipmentTile_%s" % MODEL_ID.key_entry(base_id)
	card.custom_minimum_size = Vector2(0, EQUIP_CARD_HEIGHT)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Tooltip.bind_hover(card, EQUIP_TOOLTIP.text(data, slot, {"rarity": rarity}))
	card.add_theme_stylebox_override(
		"panel", FC.shell(true, RARITY_COLORS.get(rarity, Color.WHITE), 4)
	)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	card.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(col)

	var icon_holder := CenterContainer.new()
	icon_holder.custom_minimum_size = Vector2(0, 184)
	icon_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	icon_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	# The reusable inventory EquipmentIcon intentionally resets itself to 64px in
	# _ready(). A market product card needs the accepted 154px illustration, so
	# render the same resolved equipment texture directly without its slot frame.
	var resolved := EQUIPMENT_ICON.resolve_equipment_texture(
		str(data.get("sprite", "")), slot, rarity
	)
	if resolved != null:
		var art := TextureRect.new()
		art.texture = resolved
		art.custom_minimum_size = EQUIP_SHELF_ICON
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_holder.add_child(art)
	else:
		var fallback_icon := EQUIPMENT_ICON.new()
		fallback_icon.set_equipment(slot, equip_name, "", rarity)
		fallback_icon.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		icon_holder.add_child(fallback_icon)
	col.add_child(icon_holder)

	# Rarity · slot line, rarity-tinted — generated names are noise (owner).
	var kind_lbl := Label.new()
	kind_lbl.text = (
		"%s · %s"
		% [
			tr("UI_MARKET_RARITY_%s" % rarity.to_upper()),
			tr("UI_EQUIP_SLOT_%s" % slot.to_upper()),
		]
	)
	kind_lbl.custom_minimum_size = Vector2(0, 43)
	kind_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kind_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	kind_lbl.add_theme_font_override("font", FC.HUD.font())
	_style_label(kind_lbl, 22, FC.INK, 0)
	col.add_child(kind_lbl)
	col.move_child(kind_lbl, 0)

	var buy_btn := _price_footer(price, 184.0, 50.0)
	buy_btn.disabled = MetaProgress.caps < price
	if _sold_equipment.has(base_id):
		_mark_sold(buy_btn)
	buy_btn.pressed.connect(_on_buy_equipment.bind(base_id, rarity, price, buy_btn))
	col.add_child(buy_btn)

	return card


func _on_buy_equipment(base_id: String, rarity: String, price: int, btn: Button) -> void:
	if _sold_equipment.has(base_id) or not MetaProgress.spend_caps(price):
		return
	var inst := RunManager.make_equip_instance(base_id, rarity)
	if not MetaProgress.add_to_base_backpack(inst):
		# Base backpack full → refund the Caps so the player isn't charged for nothing.
		MetaProgress.add_caps(price)
		if is_instance_valid(btn):
			_set_price_button_status(btn, tr("UI_MARKET_BACKPACK_FULL"))
		return
	_sold_equipment[base_id] = true
	if is_instance_valid(btn):
		_mark_sold(btn)


func _mark_sold(btn: Button) -> void:
	btn.set_meta("sold", true)
	btn.disabled = true
	_set_price_button_status(btn, tr("UI_MARKET_BOUGHT"))


# --- Refresh (ungated, Caps) --------------------------------------------------


func _refresh_cost() -> int:
	return MARKET.refresh_cost(_refresh_uses)


func _on_refresh_stock() -> void:
	var cost := _refresh_cost()
	if not MetaProgress.spend_caps(cost):
		return
	_refresh_uses += 1
	_sold_tools.clear()
	_sold_equipment.clear()
	_tool_stock = MARKET.roll_tool_stock()
	_equip_stock = MARKET.roll_equip_stock()
	_rebuild_market()


## The concept's section-header refresh control: an olive lightline button with
## the refresh icon and 刷新 verb. The tool-shelf button rerolls both stocks
## with one spend, exactly the pre-reskin behavior.
func _refresh_button() -> Button:
	var cost := _refresh_cost()
	var btn := _olive_button(tr("UI_MARKET_REFRESH_VERB"))
	btn.custom_minimum_size = Vector2(224, 52)
	Tooltip.bind_hover(btn, "%s\n%s" % [
		tr("UI_MARKET_REFRESH_NOTE"),
		tr("UI_HOME_UPGRADE_COST").format({"n": cost}),
	])
	var icon_tex := T.lightline_tex("icon_refresh")
	if icon_tex != null:
		btn.icon = icon_tex
		btn.add_theme_constant_override("icon_max_width", 22)
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.expand_icon = true
	btn.text = _local_text("刷新库存", "Refresh stock")
	_tag_price(btn, cost)
	btn.disabled = MetaProgress.caps < cost
	btn.pressed.connect(_on_refresh_stock)
	return btn


# --- Resource conversion (T3, from the removed Warehouse) --------------------
# The rows, math, and handlers are ported verbatim from warehouse_screen.gd's
# T3 conversion block (economy unchanged); only the row VISUAL follows the
# concept's row_convert language now.


func _build_convert_section() -> Control:
	var section := _make_section(tr("UI_MARKET_CONVERT_TITLE"))
	section.name = "MarketConversionPanel"
	section.custom_minimum_size = Vector2(0, CONVERT_SECTION_HEIGHT)
	Tooltip.bind_hover(section, (
		_convert_status_text if _convert_status_text != "" else tr("UI_MARKET_CONVERT_TAX_NOTE")
	))
	var body := section.get_meta("body") as VBoxContainer

	# Compact bottom strip: both directions share one line so the actual goods
	# keep most of the market's vertical space.
	var group := HBoxContainer.new()
	group.name = "MarketConversionStrip"
	group.custom_minimum_size = Vector2(0, 80)
	group.add_theme_constant_override("separation", 9)
	group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Tooltip.bind_hover(group, tr("UI_MARKET_CONVERT_TAX_NOTE"))
	body.add_child(group)

	# Caps → Scrap (4:1, ~10% tax).
	var caps_conv: Dictionary = MARKET.conversion("caps_to_scrap")
	var caps_out := int(caps_conv["out"])
	group.add_child(
		_conversion_row(
			int(caps_conv["chunk"]),
			"caps",
			caps_out,
			"scrap",
			MetaProgress.caps >= int(caps_conv["chunk"]),
			_on_convert_caps_to_scrap
		)
	)

	# Scrap → Caps (reverse, ~10% tax).
	var scrap_conv: Dictionary = MARKET.conversion("scrap_to_caps")
	var scrap_out := int(scrap_conv["out"])
	group.add_child(
		_conversion_row(
			int(scrap_conv["chunk"]),
			"scrap",
			scrap_out,
			"caps",
			MetaProgress.scrap >= int(scrap_conv["chunk"]),
			_on_convert_scrap_to_caps
		)
	)

	return section


## One concept conversion row (row_convert language): [src icon][amount field] →
## [dst icon][amount field] ... [olive swap button]. Same math + handlers as the
## pre-reskin row; the tax note lives on the section (and the row tooltip).
func _conversion_row(
	src_amount: int,
	src_cur: String,
	dst_amount: int,
	dst_cur: String,
	affordable: bool,
	cb: Callable
) -> Control:
	var panel := PanelContainer.new()
	panel.name = "MarketConversion_%s_to_%s" % [src_cur, dst_cur]
	panel.custom_minimum_size = Vector2(0, 80)
	panel.add_theme_stylebox_override(
		"panel", FC.shell(true, Color.WHITE, 4)
	)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Tooltip.bind_hover(panel, tr("UI_MARKET_CONVERT_TAX_NOTE"))

	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 3)
	panel.add_child(stack)
	var src_name := tr("UI_MARKET_CONVERT_CUR_%s" % src_cur.to_upper())
	var dst_name := tr("UI_MARKET_CONVERT_CUR_%s" % dst_cur.to_upper())
	stack.add_child(FC.label("%s  →  %s" % [src_name, dst_name], 21))
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	stack.add_child(line)
	line.add_child(_ll_icon("icon_%s" % src_cur, 38))
	var input := SpinBox.new()
	input.name = "ExchangeInput"
	input.set_meta("currency", src_cur)
	input.custom_minimum_size = Vector2(122, 49)
	input.min_value = src_amount
	var funds := int(MetaProgress.caps if src_cur == "caps" else MetaProgress.scrap)
	input.max_value = maxf(src_amount, floorf(float(funds) / src_amount) * src_amount)
	input.step = src_amount
	input.value = src_amount
	input.get_line_edit().add_theme_stylebox_override("normal", FC.plate(FC.WHITE, 7))
	input.get_line_edit().add_theme_font_override("font", FC.HUD.font())
	input.get_line_edit().add_theme_font_size_override("font_size", 24)
	input.get_line_edit().add_theme_color_override("font_color", FC.INK)
	input.get_line_edit().alignment = HORIZONTAL_ALIGNMENT_CENTER
	input.editable = affordable
	line.add_child(input)
	line.add_child(FC.label("→", 28))
	line.add_child(_ll_icon("icon_%s" % dst_cur, 38))
	var output := FC.label(str(dst_amount), 28)
	output.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(output)
	input.value_changed.connect(func(amount: float):
		output.text = str(roundi(amount / src_amount) * dst_amount)
	)
	var btn := _olive_button(tr("UI_MARKET_CONVERT_DO"))
	btn.custom_minimum_size = Vector2(120, 50)
	_tag_price(btn, src_amount, src_cur)
	btn.disabled = not affordable
	btn.pressed.connect(func():
		input.apply()
		cb.call(roundi(input.value / src_amount))
	)
	line.add_child(btn)
	return panel


func _on_convert_scrap_to_caps(lots: int = 1) -> void:
	var conv: Dictionary = MARKET.conversion("scrap_to_caps")
	if lots <= 0 or not MetaProgress.spend_scrap(int(conv["chunk"]) * lots):
		return
	var out := int(conv["out"]) * lots
	MetaProgress.add_caps(out)
	_flash_status(
		tr("UI_MARKET_CONVERT_OK").format(
			{
				"src": int(conv["chunk"]) * lots,
				"src_name": tr("UI_MARKET_CONVERT_CUR_SCRAP"),
				"dst": out,
				"dst_name": tr("UI_MARKET_CONVERT_CUR_CAPS")
			}
		)
	)


func _on_convert_caps_to_scrap(lots: int = 1) -> void:
	var conv: Dictionary = MARKET.conversion("caps_to_scrap")
	if lots <= 0 or not MetaProgress.spend_caps(int(conv["chunk"]) * lots):
		return
	var out := int(conv["out"]) * lots
	MetaProgress.add_scrap(out)
	_flash_status(
		tr("UI_MARKET_CONVERT_OK").format(
			{
				"src": int(conv["chunk"]) * lots,
				"src_name": tr("UI_MARKET_CONVERT_CUR_CAPS"),
				"dst": out,
				"dst_name": tr("UI_MARKET_CONVERT_CUR_SCRAP")
			}
		)
	)


## Record the conversion feedback and repaint: the content rebuild refreshes the
## row buttons' affordability AND re-renders the status line from the stored text
## (currency signals only repaint the balance labels, not the buttons).
func _flash_status(text: String) -> void:
	_convert_status_text = text
	_rebuild_market()


# --- Section / helpers ------------------------------------------------------


## A concept-specific shelf section. The generated panel frame, header and card
## inset reproduce the accepted 1920×1080 geometry instead of inheriting the
## generic building-panel proportions.
func _make_section(title: String, with_refresh: bool = false) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override(
		"panel", FC.shell(false, Color.WHITE, 8)
	)

	var margin := MarginContainer.new()
	# 7px StyleBox content inset + 17px layout inset = the measured 24px
	# shelf-to-first-card offset in the accepted concept.
	margin.add_theme_constant_override("margin_left", 17)
	margin.add_theme_constant_override("margin_right", 17)
	margin.add_theme_constant_override("margin_top", 5)
	margin.add_theme_constant_override("margin_bottom", 5)
	panel.add_child(margin)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 7)
	margin.add_child(body)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	body.add_child(header)
	header.add_child(FC.heading(title, 32))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	if with_refresh:
		header.add_child(_refresh_button())

	panel.set_meta("header", header)
	panel.set_meta("body", body)
	return panel


## A locked-function placeholder section with the tier needed to unlock it.
## `with_refresh` keeps the ungated refresh reachable from a locked shelf header.
func _locked_section(
	title: String, tier: int, with_refresh: bool = false, min_height: float = 0.0
) -> Control:
	var section := _make_section(title, with_refresh)
	if min_height > 0.0:
		section.custom_minimum_size = Vector2(0, min_height)
	var body := section.get_meta("body") as VBoxContainer
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.add_child(_ll_icon("icon_lock", 26))
	var lbl := Label.new()
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_label(lbl, 17, TOK_TEXT_DIM, 1)
	lbl.text = tr("UI_MARKET_LOCKED_HINT").format({"t": tier})
	row.add_child(lbl)
	body.add_child(row)
	return section


## The concept-matched price footer on a shop card: compact olive plaque with
## centered amount -> Caps icon and no redundant 购买 verb. Caller still sets
## `.disabled` / `.pressed`.
func _price_footer(price: int, plaque_width: float, plaque_height: float) -> Button:
	var btn := Button.new()
	_tag_price(btn, price)
	btn.custom_minimum_size = Vector2(plaque_width, plaque_height)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FC.button(btn, FC.GOLD, 26)
	T.centered_currency_button_content(btn, price, "caps", 26, 33, true, 7)
	FC.currency_art(btn, "caps", 30, 38)
	return btn


func _set_price_button_status(btn: Button, status: String) -> void:
	var holder := btn.get_node_or_null("CenteredCurrencyContent") as Control
	if is_instance_valid(holder):
		holder.visible = false
	btn.text = status
	btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn.add_theme_font_size_override("font_size", 14)


## A cream secondary button (refresh / swap actions), ink text.
func _olive_button(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, 40)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 16)
	FC.button(btn, FC.GOLD, 26)
	return btn


## A lightline PNG as a fixed-size TextureRect, or an equal-size empty spacer
## when the art is undelivered (warn-free placeholder).
func _ll_icon(icon_name: String, px: float) -> Control:
	var tex := T.lightline_tex(icon_name)
	if icon_name in ["icon_caps", "icon_scrap"]:
		tex = FC.HUD.symbol(icon_name.trim_prefix("icon_"))
	if tex == null:
		var spacer := Control.new()
		spacer.custom_minimum_size = Vector2(px, px)
		return spacer
	var rect := TextureRect.new()
	rect.texture = tex
	rect.custom_minimum_size = Vector2(px, px)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect

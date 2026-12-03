extends VBoxContainer

## One merchant slot (STS2 NMerchantSlot / NMerchantCard / NMerchantRelic /
## NMerchantPotion) for a card, relic or tool entry: the goods, a SALE tag and
## the price button. The price turns red when the player cannot afford it; a
## sold slot shows SOLD. It follows its entry's signals and gold changes.

const FC = preload("uid://cdx4fac7r0om2")  # res://ui/base/facility_console.gd
const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd
const CARD_ENTRY = preload("uid://c4olkv36j1puq")  # res://core/run/merchant/merchant_card_entry.gd
const RELIC_ENTRY = preload("uid://w22svgh4s36c")  # res://core/run/merchant/merchant_relic_entry.gd

const PRICE := FC.INK
const PRICE_SHORT := Color("#992d32")
const SALE := Color("#155b43")
const CARD_SCALE := 0.95

var entry
var buy_button: Button
var sale_tag: Label
## The card view, relic or tool icon; hidden once sold.
var goods: Control
var _card_factory: Node
var _shown_card_id := ""
var _price_content: Control
var _price_label: Label


## A slot for `p_entry`; `card_factory` renders card entries.
static func create(p_entry, card_factory: Node = null) -> VBoxContainer:
	var slot = load("uid://b8xlpnq6b5osf").new()  # res://ui/shop/merchant_slot.gd
	slot.entry = p_entry
	slot._card_factory = card_factory
	slot._build()
	return slot


func _build() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER if entry is CARD_ENTRY else BoxContainer.ALIGNMENT_END
	add_theme_constant_override("separation", 5)
	sale_tag = Label.new()
	sale_tag.name = "SaleTag"
	sale_tag.text = tr("UI_SHOP_SALE")
	sale_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sale_tag.add_theme_font_override("font", T.display_font(700))
	sale_tag.add_theme_font_size_override("font_size", 22)
	sale_tag.add_theme_color_override("font_color", SALE)
	sale_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sale_tag.add_theme_constant_override("outline_size", 0)
	add_child(sale_tag)

	buy_button = Button.new()
	buy_button.name = "BuyButton"
	buy_button.focus_mode = Control.FOCUS_ALL
	buy_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	buy_button.add_theme_font_override("font", T.display_font(650))
	buy_button.add_theme_font_size_override("font_size", 22)
	if entry is CARD_ENTRY:
		_build_card()
	elif entry is RELIC_ENTRY:
		_build_relic()
	else:
		_build_tool()
	style_price(buy_button)
	_price_content = T.centered_currency_button_content(buy_button, 0, "caps", 32, 39, true, 6)
	_price_content.name = "PriceContent"
	FC.currency_art(_price_content, "caps", 32, 39)
	_price_label = _price_content.get_child(0).get_meta("amount_label") as Label
	buy_button.pressed.connect(func(): entry.try_purchase())
	add_child(buy_button)

	entry.entry_updated.connect(refresh)
	entry.purchase_completed.connect(_on_purchase_completed)
	RunManager.backpack_changed.connect(refresh)
	RunManager.resources_changed.connect(_on_resources_changed)
	refresh()


func _on_purchase_completed(_entry) -> void:
	refresh()


func _on_resources_changed(_gold: int, _scrap: int) -> void:
	refresh()


func _build_card() -> void:
	custom_minimum_size = Vector2(202, 350)
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(CARD_SCALE * 208.0 + 4.0, CARD_SCALE * 286.0 + 4.0)
	add_child(holder)
	goods = holder
	buy_button.custom_minimum_size = Vector2(154, 58)
	holder.mouse_entered.connect(func(): _hover(holder, Vector2(1.04, 1.04)))
	holder.mouse_exited.connect(func(): _hover(holder, Vector2.ONE))
	_show_card()


## Renders the entry's card (again after a refill restocks the slot).
func _show_card() -> void:
	for child in goods.get_children():
		child.queue_free()
	_shown_card_id = entry.card_id
	if _card_factory == null or not entry.is_stocked():
		return
	var card = _card_factory.create_card(entry.card_id, null)
	if card == null:
		return
	if card.get_parent():
		card.get_parent().remove_child(card)
	card.can_be_interacted_with = false
	card.suppress_playable_glow = true
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.position = Vector2(2, 2)
	card.pivot_offset = Vector2.ZERO
	card.scale = Vector2.ONE * CARD_SCALE
	card.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	goods.add_child(card)
	_bind_card_description.call_deferred(card)


func _bind_card_description(card) -> void:
	if is_instance_valid(card) and card.is_inside_tree() and entry.is_stocked():
		var copy := "%s\n%s" % [card.name_label.text, card.desc_label.get_parsed_text()]
		Tooltip.bind_hover(goods, copy)
		Tooltip.bind_hover(buy_button, copy)


func _build_relic() -> void:
	custom_minimum_size = Vector2(140, 180)
	var data: Dictionary = RunManager.get_relic_data(entry.relic_id)
	var icon := _icon_button(str(data.get("icon", "")), Vector2(96, 96))
	var title := Settings.t(
		"RELIC_%s_TITLE" % MODEL_ID.key_entry(entry.relic_id), str(data.get("title", entry.relic_id))
	)
	var description := Settings.t(
		"RELIC_%s_DESC" % MODEL_ID.key_entry(entry.relic_id), str(data.get("description", ""))
	)
	Tooltip.bind_hover(icon, title if description.is_empty() else "%s\n%s" % [title, description])
	style_bare(icon)
	icon.pressed.connect(func(): entry.try_purchase())
	add_child(icon)
	goods = icon
	buy_button.custom_minimum_size = Vector2(140, 58)


func _build_tool() -> void:
	custom_minimum_size = Vector2(120, 170)
	var data: Dictionary = RunManager.get_tool_data(entry.tool_id)
	var icon := _icon_button(str(data.get("icon", "")), Vector2(84, 84))
	Tooltip.bind_hover(icon, Settings.t("TOOL_%s_TITLE" % MODEL_ID.key_entry(entry.tool_id), str(data.get("title", entry.tool_id))))
	style_bare(icon)
	icon.pressed.connect(func(): entry.try_purchase())
	add_child(icon)
	goods = icon
	buy_button.custom_minimum_size = Vector2(120, 58)


func _icon_button(icon_path: String, min_size: Vector2) -> Button:
	var button := Button.new()
	button.custom_minimum_size = min_size
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if icon_path != "" and ResourceLoader.exists(icon_path):
		button.icon = load(icon_path)
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.mouse_entered.connect(func(): _hover(button, Vector2(1.12, 1.12)))
	button.mouse_exited.connect(func(): _hover(button, Vector2.ONE))
	return button


## Price, affordability, sale and sold state from the entry as it is now.
func refresh() -> void:
	if not is_instance_valid(buy_button):
		return
	var stocked: bool = entry.is_stocked()
	if entry is CARD_ENTRY and stocked and entry.card_id != _shown_card_id:
		_show_card()
	# Faded, not hidden: the tag keeps its line so every slot stays aligned.
	sale_tag.modulate.a = 1.0 if is_on_sale() else 0.0
	if goods:
		goods.modulate.a = 1.0 if stocked else 0.0
	buy_button.disabled = not stocked
	if not stocked:
		Tooltip.bind_hover(buy_button, "")
		if entry is CARD_ENTRY:
			Tooltip.bind_hover(goods, "")
		buy_button.text = tr("UI_SHOP_SOLD")
		buy_button.add_theme_color_override("font_color", FC.SOFT)
		buy_button.add_theme_color_override("font_disabled_color", FC.SOFT)
		buy_button.add_theme_constant_override("outline_size", 0)
		if _price_content != null:
			_price_content.visible = false
		return
	buy_button.text = str(entry.cost())
	buy_button.add_theme_color_override("font_color", Color(0, 0, 0, 0))
	if _price_content != null:
		_price_content.visible = true
	if _price_label != null:
		_price_label.text = str(entry.cost())
	var color := price_color(entry.enough_gold(), is_on_sale())
	if _price_label != null:
		_price_label.add_theme_color_override("font_color", color)
		_price_label.add_theme_color_override("font_hover_color", color.lightened(0.3))


func is_on_sale() -> bool:
	return entry is CARD_ENTRY and entry.is_stocked() and entry.on_sale


func _hover(node: Control, to: Vector2) -> void:
	if not is_instance_valid(node) or not node.is_inside_tree():
		return
	node.pivot_offset = node.size / 2.0
	var tw := node.create_tween()
	tw.tween_property(node, "scale", to, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## The price colour: gold, green on sale, red when the player cannot afford it.
static func price_color(affordable: bool, on_sale := false) -> Color:
	if not affordable:
		return PRICE_SHORT
	return SALE if on_sale else PRICE


## Localized accessible text stays on the native key beneath the icon and amount.
static func style_price(button: Button) -> void:
	FC.button(button, FC.WHITE, 23)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(state, Color.TRANSPARENT)
	button.add_theme_stylebox_override("hover", FC.plate(FC.MINT, 12, 3))


## Relics and tools lie on the counter with no plate (STS2 NMerchantRelic).
static func style_bare(button: Button) -> void:
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:  # bare-ok: theme state
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())


static func style_button(button: Button, accent: Color) -> void:
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style := T.ll_button_olive(state) as StyleBoxTexture
		style.modulate_color *= accent
		style.set_content_margin_all(2.0 if state == "hover" else 1.0)
		button.add_theme_stylebox_override(state, style)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.add_theme_color_override("font_color", T.PANEL_INK)  # tinted cream plate
	button.add_theme_color_override("font_hover_color", T.PANEL_HEADER)

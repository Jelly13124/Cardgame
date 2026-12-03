## The merchant room (STS2 NMerchantRoom), loaded for a `merchant` map node. It
## builds this node's MerchantInventory once (core/run/merchant) and restores it
## after a reload, lays out the relic shelf, tool shelf, card row and card
## removal, and keeps the saved stock current after every sale.
extends Control

const FC = preload("uid://cdx4fac7r0om2")  # res://ui/base/facility_console.gd
const T = preload("uid://dfcqloc58bvde")  # res://ui/common/theme/wasteland_theme.gd
const CARD_FACTORY_SCENE = preload("uid://diap3gdfbqvjv")  # res://ui/battle/card_framework_adapters/my_card_factory.tscn
const RUN_TOP_BAR = preload("uid://dd4fkkrkiwgrj")  # res://ui/common/run_top_bar.gd
const CHARACTER_WINDOW = preload("uid://ba0f3y5ua1p6o")  # res://ui/windows/character_window.gd
const RUN_DECK_VIEWER_MODAL = preload("uid://jvxfh15gtinx")  # res://ui/common/run_deck_viewer_modal.gd
const PAUSE_PANEL = preload("uid://dggg8eoy0notq")  # res://ui/menus/pause_panel.gd
const INVENTORY = preload("uid://dgj1md8jt0tg7")  # res://core/run/merchant/merchant_inventory.gd
const MERCHANT_SLOT = preload("uid://b8xlpnq6b5osf")  # res://ui/shop/merchant_slot.gd
const MERCHANT_CARD_REMOVAL = preload("uid://cb444odpyv0bh")  # res://ui/shop/merchant_card_removal.gd
# Lazy-loaded at call site to avoid map→shop→map cyclic preload.
const MAP_SCENE_PATH := "uid://d3x5b8wvg2q"  # res://ui/map/map_scene.tscn
const SHOP_BACKGROUND_PATH := "res://run_system/assets/images/ui_v2/shop/shop_background.png"
const INVENTORY_AREA := Rect2(0.022, 0.202, 0.735, 0.737)
const SHOPKEEPER_PATH := "res://run_system/assets/images/shop/shopkeeper.png"

var inventory
var removal_service: Button
var _card_factory: Node


func _ready() -> void:
	_card_factory = CARD_FACTORY_SCENE.instantiate()
	add_child(_card_factory)
	# play_card.tscn is intrinsically 208x286; slots scale the card down.
	_card_factory.card_size = Vector2(208, 286)

	inventory = _load_inventory()
	for entry in inventory.all_entries():
		entry.purchase_completed.connect(_on_purchase_completed)
		entry.purchase_failed.connect(_on_purchase_failed)
	_build_ui()
	AudioManager.play_music("shop")


## This node's inventory: restored from the run state, or rolled and saved.
func _load_inventory() -> RefCounted:
	var node_id := str(RunManager.current_node_id)
	var saved: Variant = RunManager.state.shop_stock.get(node_id, {})
	if typeof(saved) == TYPE_DICTIONARY and not saved.is_empty():
		return INVENTORY.from_dict(RunManager, saved)
	var fresh = INVENTORY.create(RunManager)
	RunManager.state.shop_stock[node_id] = fresh.to_dict()
	return fresh


func _on_purchase_completed(_entry) -> void:
	AudioManager.play_sfx("purchase")
	RunManager.state.shop_stock[str(RunManager.current_node_id)] = inventory.to_dict()


func _on_purchase_failed(_status: int) -> void:
	AudioManager.play_sfx("error")


func _build_ui() -> void:
	_add_scene_art()

	var topbar_layer := CanvasLayer.new()
	topbar_layer.name = "TopBarLayer"
	topbar_layer.layer = RUN_TOP_BAR.CANVAS_LAYER
	add_child(topbar_layer)

	var topbar := RUN_TOP_BAR.new()
	topbar.name = "RunTopBar"
	topbar.show_character_button = true
	topbar.show_settings_button = true
	topbar.show_tools = false
	topbar.deck_pressed.connect(_open_run_deck_viewer)
	topbar.character_pressed.connect(
		func(): CHARACTER_WINDOW.open_window(self, CHARACTER_WINDOW.MODE_MAP)
	)
	topbar.settings_pressed.connect(func(): PAUSE_PANEL.open(self, RunManager.is_run_active))
	topbar_layer.add_child(topbar)

	var title := FC.heading(tr("UI_SHOP_TITLE"), 36)
	title.position = Vector2(48, RUN_TOP_BAR.BAR_HEIGHT + 12)
	add_child(title)

	var counter := Panel.new()
	counter.name = "SupplyCounter"
	counter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	counter.anchor_left = INVENTORY_AREA.position.x
	counter.anchor_top = INVENTORY_AREA.position.y
	counter.anchor_right = INVENTORY_AREA.end.x
	counter.anchor_bottom = INVENTORY_AREA.end.y
	counter.add_theme_stylebox_override("panel", FC.plate(Color("#e1e8dd"), 20, 3, 0))
	add_child(counter)
	_shelf_label("UI_SHOP_SECTION_CARDS", 0.046, 0.209)
	_shelf_label("UI_SHOP_SECTION_RELIC", 0.046, 0.611)
	_shelf_label("UI_SHOP_SECTION_TOOL", 0.34, 0.611)
	_shelf_label("UI_SHOP_SECTION_SERVICES", 0.599, 0.611)

	var card_row := HBoxContainer.new()
	card_row.name = "CardShelf"
	card_row.anchor_left = 0.035
	card_row.anchor_top = 0.248
	card_row.anchor_right = 0.745
	card_row.anchor_bottom = 0.598
	card_row.alignment = BoxContainer.ALIGNMENT_CENTER
	card_row.add_theme_constant_override("separation", 18)
	add_child(card_row)
	for entry in inventory.card_entries:
		card_row.add_child(MERCHANT_SLOT.create(entry, _card_factory))

	# Relics, tools and card removal share the lower shelf.
	var relic_shelf := HBoxContainer.new()
	relic_shelf.name = "RelicShelf"
	relic_shelf.anchor_left = 0.05
	relic_shelf.anchor_top = 0.661
	relic_shelf.anchor_right = 0.31
	relic_shelf.anchor_bottom = 0.88
	relic_shelf.alignment = BoxContainer.ALIGNMENT_CENTER
	relic_shelf.add_theme_constant_override("separation", 22)
	add_child(relic_shelf)
	for entry in inventory.relic_entries:
		relic_shelf.add_child(MERCHANT_SLOT.create(entry))

	var tool_shelf := HBoxContainer.new()
	tool_shelf.name = "ToolShelf"
	tool_shelf.anchor_left = 0.33
	tool_shelf.anchor_top = 0.661
	tool_shelf.anchor_right = 0.56
	tool_shelf.anchor_bottom = 0.88
	tool_shelf.alignment = BoxContainer.ALIGNMENT_CENTER
	tool_shelf.add_theme_constant_override("separation", 18)
	add_child(tool_shelf)
	for entry in inventory.tool_entries:
		tool_shelf.add_child(MERCHANT_SLOT.create(entry))

	removal_service = MERCHANT_CARD_REMOVAL.create(inventory.card_removal_entry, _card_factory)
	removal_service.anchor_left = 0.59
	removal_service.anchor_top = 0.661
	removal_service.anchor_right = 0.725
	removal_service.anchor_bottom = 0.88
	add_child(removal_service)

	var leave_btn := FC.key(tr("UI_SHOP_LEAVE"), FC.MINT, 27)
	leave_btn.name = "LeaveButton"
	leave_btn.anchor_left = 1.0
	leave_btn.anchor_top = 1.0
	leave_btn.anchor_right = 1.0
	leave_btn.anchor_bottom = 1.0
	leave_btn.offset_left = -268.0
	leave_btn.offset_top = -102.0
	leave_btn.offset_right = -46.0
	leave_btn.offset_bottom = -40.0
	leave_btn.pressed.connect(_on_leave_pressed)
	add_child(leave_btn)



func _shelf_label(key: String, left: float, top: float) -> void:
	var label := FC.label(tr(key), 24, FC.INK)
	label.anchor_left = left
	label.anchor_top = top
	label.anchor_right = left
	label.anchor_bottom = top
	add_child(label)


func _add_scene_art() -> void:
	if ResourceLoader.exists(SHOP_BACKGROUND_PATH):
		var bg := TextureRect.new()
		bg.texture = load(SHOP_BACKGROUND_PATH)
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(bg)
	else:
		var bg := ColorRect.new()
		bg.color = Color(0.025, 0.020, 0.016, 1.0)
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(bg)

	if ResourceLoader.exists(SHOPKEEPER_PATH):
		var keeper := TextureRect.new()
		keeper.texture = load(SHOPKEEPER_PATH)
		keeper.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		keeper.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		keeper.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		keeper.mouse_filter = Control.MOUSE_FILTER_IGNORE
		keeper.anchor_left = 1.0
		keeper.anchor_top = 1.0
		keeper.anchor_right = 1.0
		keeper.anchor_bottom = 1.0
		keeper.offset_left = -465
		keeper.offset_top = -775
		keeper.offset_right = -38
		keeper.offset_bottom = -114
		add_child(keeper)


# --- Leave -----------------------------------------------------------------


func _open_run_deck_viewer() -> void:
	var existing := get_node_or_null("RunDeckViewerModal")
	if existing:
		existing.queue_free()
		return
	var modal := RUN_DECK_VIEWER_MODAL.new()
	modal.name = "RunDeckViewerModal"
	add_child(modal)


func _on_leave_pressed() -> void:
	AudioManager.play_sfx("ui_back")
	SceneTransition.change_to(MAP_SCENE_PATH)

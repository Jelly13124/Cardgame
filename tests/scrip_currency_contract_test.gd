extends Node

const TEST_SAVE_ROOT = preload("uid://c5pfll7nw68un")  # res://tests/support/test_save_root.gd
const SAVE_IO = preload("uid://seo0j510xyq1")  # res://core/save/save_io.gd
const INVENTORY = preload("uid://dgj1md8jt0tg7")  # res://core/run/merchant/merchant_inventory.gd
const MARKET_SCREEN = preload("uid://5n0ylol4ybmn")  # res://ui/base/market_screen.gd
const SHIP_BAR = preload("uid://cvwhruhnmfg4c")  # res://ui/base/ship_top_bar.gd
const RUN_BAR = preload("uid://dd4fkkrkiwgrj")  # res://ui/common/run_top_bar.gd
const HUD = preload("uid://bce7d8t1gx9nr")  # res://ui/common/theme/bureau_hud.gd
const OLD_RUN := "res://tests/fixtures/saves/run_v1.json"
const PROFILE_PATH := "slot_2/meta.json"
const RUN_PATH := "slot_2/run_save.json"

var failures: PackedStringArray = []


func _ready() -> void:
	TEST_SAVE_ROOT.use("scrip_currency_contract_test")
	call_deferred("_run")


func _exit_tree() -> void:
	TEST_SAVE_ROOT.release()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		print("[FAIL] ", message)


func _run() -> void:
	# Real pre-namespacing run cells and a pre-schema ship profile.
	SAVE_IO.write_json(PROFILE_PATH, {"caps": 142, "scrap": 43, "buildings": {"market": 3}})
	var old_run: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OLD_RUN))
	old_run["run_caps"] = 24
	SAVE_IO.write_json(RUN_PATH, old_run)
	MetaProgress.set_active_slot(2)
	_expect(MetaProgress.caps == 142 and MetaProgress.scrap == 43, "old camp keeps its two balances")
	_expect(RunManager.load_run(), "old run resumes")
	_expect(RunManager.gold == 64, "40 carried gold plus 24 old hidden caps become 64 Credits")
	_expect(RunManager.load_run() and RunManager.gold == 64, "a second resume credits nothing twice")

	var gain := int(RunManager.battle_rewards().get("gold", 0))
	_expect(gain == 8 and RunManager.add_gold(gain) == 8, "ordinary combat pays 8 into the backpack")
	var merchant = INVENTORY.from_dict(RunManager, {
		"cards": [{"card_id": "base:strike", "rarity": "basic", "base_cost": 30}],
	})
	var entry = merchant.card_entries[0]
	var price: int = entry.cost()
	var deck_size := RunManager.player_deck.size()
	_expect(entry.try_purchase() == entry.Status.SUCCESS, "a field merchant accepts Credits from the old run")
	var carried := 72 - price
	_expect(RunManager.gold == carried and RunManager.player_deck.size() == deck_size + 1,
		"the card is delivered and exactly its quoted price is debited")
	_expect(not RunManager.spend_gold(carried + 1) and RunManager.gold == carried, "unaffordable payments preserve the balance")
	RunManager.save_run()
	var run_data: Dictionary = SAVE_IO.read_json(RUN_PATH).data
	var saved_cells: Array = run_data["backpack"]  # bare-ok: historical run-save inventory field
	_expect(saved_cells.any(func(c): return c is Dictionary and c.get("kind") == "gold" and int(c.get("amount", 0)) == carried),
		"round-trip writes the original gold inventory-cell identifier")
	_expect(RunManager.load_run() and RunManager.gold == carried, "purchased balance survives a new load")
	_expect(MetaProgress.caps == 142, "ship and field balances remain separate before extraction")
	RunManager.end_run_victory(0, "extracted")
	_expect(MetaProgress.caps == 142 + carried and not RunManager.has_run_save(), "extraction transfers carried Credits to the ship at 1:1")

	var market := MARKET_SCREEN.new()
	market._on_convert_caps_to_scrap()
	_expect(MetaProgress.caps == 142 + carried - 40 and MetaProgress.scrap == 52, "company exchange converts 40 Credits to 9 Materials")
	market._on_convert_scrap_to_caps()
	_expect(MetaProgress.caps == 142 + carried - 4 and MetaProgress.scrap == 32, "reverse exchange converts 20 Materials to 36 Credits")
	market.free()
	MetaProgress.set_active_slot(2)
	var saved: Dictionary = SAVE_IO.read_json(PROFILE_PATH).data
	_expect(int(saved.get("caps", -1)) == 138 + carried and MetaProgress.caps == 138 + carried, "the original caps field persists the ship balance")

	await _check_localized_huds()
	if failures.is_empty():
		print("[OK] Credits currency, legacy balances, transactions and localized HUDs passed")
		get_tree().quit(0)
	else:
		push_error("Credits currency failed: " + "; ".join(failures))
		get_tree().quit(1)


func _check_localized_huds() -> void:
	for pair in [["en", "Credits", "Credit Chip", "Galactic Colonization Bureau", "Materials"], ["zh", "信用点", "信用点芯片", "银河殖民局", "材料"]]:
		Settings.set_language(pair[0])
		_expect(get_window().title == pair[3], "the OS title follows the %s locale" % pair[0])
		var ship := SHIP_BAR.new()
		var field := RUN_BAR.new()
		add_child(ship)
		add_child(field)
		await get_tree().process_frame
		for group in [ship.find_child("CapsPill", true, false), field.find_child("CapsGroup", true, false)]:
			var icon: TextureRect = group.get_child(0) as TextureRect
			_expect(icon.texture == HUD.symbol("caps"), "ship and field display the same Credit Chip")
			_expect(str(group.get_meta(Tooltip.TOOLTIP_TEXT_META, "")).begins_with(pair[2]), "both %s HUDs explain the full chip name" % pair[0])
			group.mouse_entered.emit()
			await get_tree().process_frame
			_expect(Tooltip._panel.global_position.y >= group.get_global_rect().end.y, "the chip and balance remain visible while reading their tooltip")
			group.mouse_exited.emit()
		for key in ["UI_EQUIP_CELL_GOLD", "UI_SHOP_GOLD", "UI_MARKET_CONVERT_CUR_CAPS", "UI_SHIP_CURRENCY_CAPS"]:
			_expect(tr(key) == pair[1], "%s displays the short %s unit" % [key, pair[0]])
		for key in ["UI_SHIP_CURRENCY_SCRAP", "UI_MARKET_CONVERT_CUR_SCRAP", "UI_EQUIP_CELL_SCRAP"]:
			_expect(tr(key).to_lower() == str(pair[4]).to_lower(), "%s localizes Materials in %s" % [key, pair[0]])
		for key in ["UI_LOOT_GOLD_TITLE", "UI_MAP_SCAVENGED_GOLD", "UI_SHOP_PRICE", "UI_BOUNTY_OBJ_EARN_GOLD", "UI_COMBAT_LOSE_GOLD"]:
			var text := tr(key).format({"n": 8})
			_expect(text.contains(pair[1]) and text.contains("8"), "%s localizes the currency amount in %s" % [key, pair[0]])
		ship.free()
		field.free()

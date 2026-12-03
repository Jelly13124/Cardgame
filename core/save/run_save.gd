extends RefCounted

## The run save's schema (STS2 SerializableRun): its version and the chain that
## brings an older run save to it. v1 bare content ids · v2 namespaced ids ·
## v3 seeded RNG streams · v4 current: equipment always instances, no hero data
## copy, retired cards and gem leftovers gone, elapsed time only · v5 current:
## scripted events — per-act event deck and the event in progress · v6 current:
## merchant inventories of entries and the run's card-removal count · v7
## current: route map nodes carry their printed rewards · v8 current: one run
## currency (hidden run caps become legacy_caps) and fight nodes carry their
## encounter and strength.

const MIGRATION_CHAIN = preload("uid://bmeya57dgtty2")  # res://core/save/migration_chain.gd
const CONTENT_ID_MIGRATION = preload("uid://27jpcb0ubw68")  # res://core/save/content_id_migration.gd
const RUN_RNG_SET = preload("uid://ealvw2c6utr7")  # res://core/rng/run_rng_set.gd
const LEGACY_EQUIPMENT = preload("uid://bpsstam8gekpw")  # res://core/save/legacy_equipment.gd
const EVENT_POOL = preload("uid://dr3dtuxwul371")  # res://core/run/events/event_pool.gd
const MAP_GENERATOR = preload("uid://gi3vuuinl2vb")  # res://core/run/map_generator.gd
const ACTS = preload("uid://c7qo73muxvmd4")  # res://core/run/acts.gd
const ROOM_HISTORY = preload("uid://dncq1rmh5svt4")  # res://core/run/room_history.gd

const CURRENT := 9
## Replacements for the enemies removed after the first wasteland playtest.
const RETIRED_ENEMIES := {
	"ear_hare": "base:scrap_rat",
	"dust_moth": "base:glowtail_scorpion",
	"fiddler_crab": "base:riot_hound",
	"rad_boar": "base:rust_brute",
	"fuel_sommelier": "base:acid_spitter",
	"pot_sleepwalker": "base:wasteland_killer",
	"cart_granny": "base:slag_walker",
	"doom_crier": "base:mortar_cart",
}
## Cards removed from the game; old saves may still hold their bare ids.
const RETIRED_CARD_IDS := [
	"crowbar_smash",
	"pipe_swing",
	"breach_charge",
	"bulkhead_bleed",
	"combat_stim",  # bare-ok: retired card id from v1 saves (a tool shares the name)
	"focusing_blow",
	"hemo_drive",
	"last_breath",
	"siphon_valve",
]
const CARD_ID_MIGRATIONS := {
	"vent_plating": "base:kinetic_baffle",
}


static func chain() -> RefCounted:
	return (
		MIGRATION_CHAIN.make("run", 1, CURRENT)
		.add(1, _v1_to_v2)
		.add(2, func(d): return d)  # v3 only added the `rng` key; the loader defaults it
		.add(3, _v3_to_v4)
		.add(4, _v4_to_v5)
		.add(5, _v5_to_v6)
		.add(6, _v6_to_v7)
		.add(7, _v7_to_v8)
		.add(8, _v8_to_v9)
	)


static func version_of(data: Dictionary) -> int:
	return int(data.get("schema_version", data.get("v", 1)))


## The save in the current shape (a copy; the input is never changed).
static func migrate(data: Dictionary) -> Dictionary:
	var out: Dictionary = chain().migrate(data, version_of(data))
	out.erase("v")
	out["schema_version"] = CURRENT
	return out


## The current-schema save of `state` (core/run/run_state.gd).
## `elapsed_msec`: run time so far (the tick stamp itself is process-local).
static func to_dict(state, elapsed_msec: int) -> Dictionary:
	return {
		"schema_version": CURRENT,
		"rng": state.rng.to_dict() if state.rng != null else {},
		"is_run_active": state.is_run_active,
		"current_hero_id": state.hero_id,
		"ascension": state.ascension,
		"max_health": state.max_health,
		"current_health": state.current_health,
		"run_scrap": state.run_scrap,
		"legacy_caps": state.legacy_caps,
		"current_floor": state.current_floor,
		"current_act": state.current_act,
		"player_deck": state.deck,
		"equipped_items": state.equipped,
		"backpack": state.backpack,  # bare-ok: save key
		"relics": state.relics,
		"tool_inventory": state.tools,
		"xp": state.xp,
		"level": state.level,
		"pending_attr_points": state.pending_attr_points,
		"reward_rerolls": state.reward_rerolls,
		"run_elapsed_msec": elapsed_msec,
		"base_attributes": state.base_attributes,
		"player_attributes": state.player_attributes,
		"current_encounter": state.current_encounter,
		"last_battle_node_type": state.last_battle_node_type,
		"seen_event_ids": state.seen_event_ids,
		"event_deck": state.event_deck,
		"current_event": state.current_event,
		"demo_featured_set_id": state.demo_featured_set_id,
		"demo_set_piece_ids_claimed": state.demo_set_piece_ids_claimed,
		"map_data": state.map_data,
		"current_node_id": state.current_node_id,
		"visited_node_ids": state.visited_node_ids,
		"room_history": state.room_history,
		"room_entry": state.room_entry,
		"shop_stock": state.shop_stock,
		"merchant_removals_used": state.merchant_removals_used,
	}


## Fill `state` from a current-schema save (JSON numbers come back as floats;
## typed fields are re-coerced). A save without valid RNG continues on a fresh
## seed.
static func apply(state, d: Dictionary) -> void:
	var saved_rng: Variant = d.get("rng", {})
	if typeof(saved_rng) == TYPE_DICTIONARY and RUN_RNG_SET.is_valid_seed(str(saved_rng.get("seed_string", ""))):
		state.rng = RUN_RNG_SET.from_dict(saved_rng)
	else:
		state.rng = RUN_RNG_SET.new(RUN_RNG_SET.random_seed_string())
	state.is_run_active = bool(d.get("is_run_active", false))
	state.hero_id = str(d.get("current_hero_id", ""))
	state.ascension = int(d.get("ascension", 0))
	state.max_health = int(d.get("max_health", 50))
	state.current_health = int(d.get("current_health", state.max_health))
	state.run_scrap = int(d.get("run_scrap", 0))
	state.legacy_caps = int(d.get("legacy_caps", 0))
	state.current_floor = int(d.get("current_floor", 0))
	state.current_act = int(d.get("current_act", 1))
	state.deck = d.get("player_deck", [])
	state.equipped = d.get("equipped_items", {})
	state.backpack = d.get("backpack", [])  # bare-ok: save key
	state.relics = strings(d.get("relics", []))
	state.tools = strings(d.get("tool_inventory", []))
	state.xp = int(d.get("xp", 0))
	state.level = int(d.get("level", 1))
	state.pending_attr_points = int(d.get("pending_attr_points", 0))
	state.reward_rerolls = int(d.get("reward_rerolls", 0))
	state.base_attributes = d.get("base_attributes", state.base_attributes)
	state.player_attributes = d.get("player_attributes", state.player_attributes)
	state.current_encounter = strings(d.get("current_encounter", []))
	for i in state.current_encounter.size():
		var id: String = state.current_encounter[i]
		state.current_encounter[i] = RETIRED_ENEMIES.get(id.trim_prefix("base:"), id)
	state.last_battle_node_type = str(d.get("last_battle_node_type", "enemy"))
	state.seen_event_ids = strings(d.get("seen_event_ids", []))
	state.event_deck = strings(d.get("event_deck", []))
	state.current_event = current_event(d.get("current_event", {}))
	state.demo_featured_set_id = str(d.get("demo_featured_set_id", ""))
	state.demo_set_piece_ids_claimed = strings(d.get("demo_set_piece_ids_claimed", []))
	state.map_data = map_nodes(d.get("map_data", []))
	state.current_node_id = str(d.get("current_node_id", ""))
	state.visited_node_ids = strings(d.get("visited_node_ids", []))
	# Previous saves have a walked route but no measured visit details.
	state.room_history = ROOM_HISTORY.from_save(d.get("room_history"))
	var entry = d.get("room_entry", {})
	state.room_entry = entry if entry is Dictionary and entry.get("owned") is Dictionary and entry.has("hp") else {}
	var stock = d.get("shop_stock", {})
	state.shop_stock = stock if typeof(stock) == TYPE_DICTIONARY else {}
	state.merchant_removals_used = int(d.get("merchant_removals_used", 0))


## {node_id, event_id, finished} with types re-coerced, or {} when absent or
## malformed.
static func current_event(v: Variant) -> Dictionary:
	if typeof(v) != TYPE_DICTIONARY or str(v.get("event_id", "")) == "":
		return {}
	return {"node_id": str(v.get("node_id", "")), "event_id": str(v["event_id"]), "finished": bool(v.get("finished", false))}


static func strings(v: Variant) -> Array[String]:
	var out: Array[String] = []
	if typeof(v) == TYPE_ARRAY:
		for e in v:
			out.append(str(e))
	return out


## Map nodes with their numeric fields re-coerced and children as Strings; extra
## generator fields kept as they are.
static func map_nodes(raw: Variant) -> Array:
	var out: Array = []
	if typeof(raw) != TYPE_ARRAY:
		return out
	for node in raw:
		if typeof(node) != TYPE_DICTIONARY:
			continue
		var n := {
			"id": str(node.get("id", "")),
			"floor": int(node.get("floor", 0)),
			"slot": int(node.get("slot", 0)),
			"type": str(node.get("type", "enemy")),
			"children": strings(node.get("children", [])),
		}
		for k in node.keys():
			if not n.has(k):
				n[k] = node[k]
		out.append(n)
	return out


static func _v1_to_v2(d: Dictionary) -> Dictionary:
	CONTENT_ID_MIGRATION.migrate_run_ids(d)
	return d


static func _v3_to_v4(d: Dictionary) -> Dictionary:
	var deck: Array = []
	for entry in d.get("player_deck", []):
		var card_id := str(entry.get("card_id", "")) if entry is Dictionary else str(entry)
		if card_id in RETIRED_CARD_IDS:
			continue
		if CARD_ID_MIGRATIONS.has(card_id):
			card_id = str(CARD_ID_MIGRATIONS[card_id])
		if entry is Dictionary:
			entry["card_id"] = card_id
			entry.erase("gems")
			deck.append(entry)
		else:
			deck.append(card_id)
	d["player_deck"] = deck
	var equipped := {}
	var raw_equipped = d.get("equipped_items", {})
	if typeof(raw_equipped) == TYPE_DICTIONARY:
		for slot in raw_equipped:
			equipped[str(slot)] = LEGACY_EQUIPMENT.instance(raw_equipped[slot])
	d["equipped_items"] = equipped
	var bag: Array = []
	for cell in d.get("backpack", []):  # bare-ok: save key
		bag.append(_cell(cell))
	d["backpack"] = bag  # bare-ok: save key
	if not d.has("demo_set_piece_ids_claimed") and d.has("demo_set_piece_ids_offered"):
		d["demo_set_piece_ids_claimed"] = d["demo_set_piece_ids_offered"]
	d.erase("demo_set_piece_ids_offered")
	# A process-local tick stamp cannot survive a restart: old saves resume
	# their timer from zero.
	if not d.has("run_elapsed_msec"):
		d["run_elapsed_msec"] = 0
	d.erase("run_started_msec")
	# Hero data is read from ModelDb by id.
	d.erase("current_hero_data")
	return d


## v5: scripted events. The seen list is renamed; this act's deck is dealt from
## the saved `up_front` stream (its advanced counter is written back, so the
## step is deterministic); no event is in progress.
static func _v4_to_v5(d: Dictionary) -> Dictionary:
	var seen: Array = d.get("seen_random_event_ids", [])
	d.erase("seen_random_event_ids")
	d["seen_event_ids"] = seen
	var saved_rng: Variant = d.get("rng", {})
	var rng_set = (
		RUN_RNG_SET.from_dict(saved_rng)
		if typeof(saved_rng) == TYPE_DICTIONARY and RUN_RNG_SET.is_valid_seed(str(saved_rng.get("seed_string", "")))
		else RUN_RNG_SET.new(RUN_RNG_SET.random_seed_string())
	)
	d["event_deck"] = EVENT_POOL.build_deck(int(d.get("current_act", 1)), seen, rng_set.stream("up_front"))
	d["rng"] = rng_set.to_dict()
	d["current_event"] = {}
	return d


## v6: merchant inventories. Each saved stock {cards, tools, relics,
## remove_price} (offers with `price` and `sold`) becomes entry dictionaries:
## the old price is the base cost, a sold offer is out of stock, cards keep no
## slot and no sale. No removals used yet.
static func _v5_to_v6(d: Dictionary) -> Dictionary:
	var stocks: Variant = d.get("shop_stock", {})
	var out := {}
	if typeof(stocks) == TYPE_DICTIONARY:
		for node_id in stocks:
			var old: Variant = stocks[node_id]
			if typeof(old) == TYPE_DICTIONARY:
				out[node_id] = _v6_stock(old)
	d["shop_stock"] = out
	d["merchant_removals_used"] = 0
	return d


## v7: the route map. Every saved node without rewards gets the ones its card
## would print, rolled from the node's own rewards stream, so an old act graph
## plays on under the route rules.
static func _v6_to_v7(d: Dictionary) -> Dictionary:
	# v7 gave route nodes printed rewards; the act map has none (v9 erases
	# whatever an older save still carries), so nothing is filled here.
	return d


## v8: one run currency. The hidden run caps move to legacy_caps (RunManager
## adds them to the backpack on load), and every fight node without an
## encounter gets one, with its strength and gold rewards, by the route rule.
static func _v7_to_v8(d: Dictionary) -> Dictionary:
	d["legacy_caps"] = int(d.get("run_caps", 0)) + int(d.get("legacy_caps", 0))
	d.erase("run_caps")
	return d


## v9: back to the act map. A save on the route-card map (any node id other
## than f<floor>_s<slot>) gets the act map for its seed and act; the player
## stands on the lowest-slot node of their floor, or stays at the start; an
## event in progress follows them to that node; route shop stock is dropped.
## Route fields (rewards, encounter, strength) are erased from every node.
static func _v8_to_v9(d: Dictionary) -> Dictionary:
	var nodes: Variant = d.get("map_data", [])
	if typeof(nodes) != TYPE_ARRAY:
		nodes = []
	var is_route := false
	for n in nodes:
		if typeof(n) != TYPE_DICTIONARY or not _is_graph_id(str(n.get("id", ""))):
			is_route = true
			break
	if is_route:
		var saved_rng: Variant = d.get("rng", {})
		var seed_string := str(saved_rng.get("seed_string", "")) if typeof(saved_rng) == TYPE_DICTIONARY else ""
		var rng_set = RUN_RNG_SET.new(seed_string if RUN_RNG_SET.is_valid_seed(seed_string) else RUN_RNG_SET.random_seed_string())
		var act_number := int(d.get("current_act", 1))
		nodes = MAP_GENERATOR.generate(ACTS.act(act_number), rng_set.derived("map_act_%d" % act_number))
		var old_current := str(d.get("current_node_id", ""))
		var current := ""
		if old_current != "":
			var on_floor: Array = nodes.filter(func(n): return int(n.floor) == int(d.get("current_floor", 0)))
			on_floor.sort_custom(func(a, b): return int(a.slot) < int(b.slot))
			if not on_floor.is_empty():
				current = str(on_floor[0].id)
		d["current_node_id"] = current
		d["current_floor"] = 0
		for n in nodes:
			if str(n.id) == current:
				d["current_floor"] = int(n.floor)
		d["visited_node_ids"] = [] if current == "" else [current]
		var event: Variant = d.get("current_event", {})
		if typeof(event) == TYPE_DICTIONARY and not event.is_empty():
			if current == "":
				d["current_event"] = {}
			else:
				event["node_id"] = current
		d["shop_stock"] = {}
	for n in nodes:
		if typeof(n) == TYPE_DICTIONARY:
			n.erase("rewards")
			n.erase("encounter")
			n.erase("strength")
	d["map_data"] = nodes
	return d


## True for an act-map node id, "f<floor>_s<slot>" (route ids hold dots).
static func _is_graph_id(id: String) -> bool:
	var parts := id.split("_")
	return (
		parts.size() == 2 and parts[0].begins_with("f") and parts[1].begins_with("s")
		and parts[0].substr(1).is_valid_int() and parts[1].substr(1).is_valid_int()
	)


static func _v6_stock(old: Dictionary) -> Dictionary:
	var entries := func(key: String, id_key: String) -> Array:
		var list: Array = []
		var raw: Variant = old.get(key, [])
		if typeof(raw) != TYPE_ARRAY:
			return list
		for offer in raw:
			if typeof(offer) != TYPE_DICTIONARY:
				continue
			var sold := bool(offer.get("sold", false))
			var e := {"base_cost": int(offer.get("price", 0)), id_key: "" if sold else str(offer.get(id_key, ""))}
			if key == "cards":
				e.merge({"slot": -1, "rarity": str(offer.get("rarity", "")), "on_sale": false})
			list.append(e)
		return list
	return {
		"cards": entries.call("cards", "card_id"),
		"relics": entries.call("relics", "relic_id"),
		"tools": entries.call("tools", "tool_id"),
		"removal": {"base_cost": int(old.get("remove_price", 0)), "used": false},
	}


## A backpack cell in the current shape: null, currency/tool cells as they are,
## an equipment cell {kind: equip, item: instance}; gem cells are gone.
static func _cell(cell: Variant) -> Variant:
	if typeof(cell) != TYPE_DICTIONARY:
		return null
	match str(cell.get("kind", "")):
		"gem":
			return null
		"equip":
			var inst := LEGACY_EQUIPMENT.instance(cell.get("item", cell.get("id", "")))
			return {"kind": "equip", "item": inst} if not inst.is_empty() else null
	return cell

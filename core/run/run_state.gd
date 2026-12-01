extends RefCounted

## Everything a run is that outlives a scene (STS2 RunState): hero, health,
## map position, deck, equipment, backpack, relics, tools, progression, the
## RNG streams and the merchants' rolled stock. Plain data: no rules, no
## signals. RunManager (autoload) forwards its fields here; core/save/run_save.gd
## serializes it.

var is_run_active: bool = false
var hero_id: String = ""
var ascension: int = 0
var max_health: int = 50
var current_health: int = 50
var run_scrap: int = 0
## Caps owed to the backpack that did not fit (boss gold, an old save's hidden
## caps); banked 1:1 with the backpack's gold when the run is settled.
var legacy_caps: int = 0
var current_floor: int = 0
var current_act: int = 1
var deck: Array = []  # Array of Dictionaries (uid, card_id, bonus_attack, bonus_health)
var equipped: Dictionary = {
	"head": {},
	"chest": {},
	"weapon": {},
	"hands": {},
	"accessory": {},
}
var backpack: Array = []
var relics: Array[String] = []
var tools: Array[String] = []
var xp: int = 0
var level: int = 1
var pending_attr_points: int = 0
var reward_rerolls: int = 0
var base_attributes: Dictionary = {
	"strength": 0,
	"constitution": 0,
	"intelligence": 0,
	"luck": 0,
	"charm": 0,
}
var player_attributes: Dictionary = {
	"strength": 0,
	"constitution": 0,
	"intelligence": 0,
	"luck": 0,
	"charm": 0,
}
var seen_event_ids: Array[String] = []
## This act's shuffled event deck (core/run/events/event_pool.gd).
var event_deck: Array[String] = []
## The event of the current `?` node: {node_id, event_id, finished}, or {}.
## `finished` turns true once the first option resolves, so a reload cannot
## pay the event out twice.
var current_event: Dictionary = {}
var demo_featured_set_id: String = ""
var demo_set_piece_ids_claimed: Array[String] = []
var current_encounter: Array[String] = ["base:trash_robot"]
var last_battle_node_type: String = "enemy"
var map_data: Array = []
var current_node_id: String = ""  ## "" means player hasn't chosen a floor-0 node yet
var visited_node_ids: Array[String] = []
## Completed visits by node ID and the current visit's arrival inventory.
var room_history: Dictionary = {}
var room_entry: Dictionary = {}
var rng = null
## Merchant inventories rolled this run, by map node id
## (core/run/merchant/merchant_inventory.gd to_dict); reopening a merchant after
## a reload shows the same stock.
var shop_stock: Dictionary = {}
## Card removals bought from merchants this run: each raises the next price.
var merchant_removals_used: int = 0

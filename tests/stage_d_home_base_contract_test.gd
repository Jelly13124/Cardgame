extends Node

## Stage D visual contract for the home base (the company ship since 2026-11-26).  The checks pin the shared
## structure and state language without asserting any borrowed artwork.

const HOME_PATH := "res://ui/base/home_base_scene.gd" # path-ok: reads source text
const HOME_SCENE_PATH := "res://ui/base/home_base_scene.tscn" # path-ok: reads scene text
const BRIDGE_PATH := "res://ui/base/bridge_room.gd" # path-ok: reads source text
const BAR_PATH := "res://ui/base/ship_top_bar.gd" # path-ok: reads source text
const PLANET_PATH := "res://ui/base/planet_select.gd" # path-ok: reads source text

var failures: PackedStringArray = []


func _ready() -> void:
	call_deferred("_run")


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	failures.append(message)
	print("[FAIL] ", message)


func _run() -> void:
	var source := FileAccess.get_file_as_string(HOME_PATH)
	var scene := FileAccess.get_file_as_string(HOME_SCENE_PATH)
	var bridge := FileAccess.get_file_as_string(BRIDGE_PATH)
	var bar := FileAccess.get_file_as_string(BAR_PATH)
	var planet := FileAccess.get_file_as_string(PLANET_PATH)
	# 2026-11-26: the base is the company ship (five rooms, bridge home room).
	_expect(source.contains("SHIP_TOP_BAR") and source.contains("func select_room("), "home switches ship rooms")
	_expect(source.contains("BRIDGE_ROOM") and source.contains("ROOM_REPAIR_PANEL"), "home hosts the bridge and the repair panel")
	_expect(bar.contains('ROOM_ORDER := ["medical", "shop", "bridge", "workshop", "storage"]'), "rooms follow the approved tab order")
	_expect(bridge.contains("DepartHotspot") and bridge.contains("JobBoard") and bridge.contains("BountyNote"), "the bridge carries depart, board and bounty notes")
	_expect(planet.contains("SeedField") and planet.contains("StartRunButton") and planet.contains("ContractButton_"), "planet select owns seed, contract level and launch")
	_expect(planet.contains('T.apply_action_button(launch, "primary"'), "launch uses the shared primary button skin")
	# 2026-11-27: Character and Gallery are the two small console keys.
	_expect(bridge.contains("CharacterKey") and bridge.contains("GalleryKey"), "the bridge console keeps Character and Gallery")
	_expect(scene.contains("HomeBase"), "home scene remains the base entry scene")
	if failures.is_empty():
		print("[OK] Stage D home base contract passed")
		get_tree().quit(0)
		return
	push_error("Stage D home base contract failed: %s" % "; ".join(failures))
	get_tree().quit(1)

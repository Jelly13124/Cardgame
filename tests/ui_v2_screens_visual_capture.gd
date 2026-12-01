extends Node

## Windowed visual check for the ui_v2 chrome (not run by the test runner).
## Saves res://tmp/ui-v2-<screen>.png for reward, shop, rest, event and result.
## Run with APPDATA pointed at a temp directory.

const MAP_SCENE = preload("uid://d3x5b8wvg2q")  # res://ui/map/map_scene.tscn
const LOOT_REWARD = preload("uid://csl8exl41do23")  # res://ui/rewards/loot_reward.tscn
const RESULT_SCREEN = preload("uid://bxh1x1hy6fylv")  # res://ui/rewards/result_screen.gd
const SHOP = preload("uid://dr8unxxfi0w51")  # res://ui/shop/merchant_room.tscn
const EVENT_ROOM = preload("uid://cyvheo458ghoj")  # res://ui/events/event_room.gd
const EVENT_POOL = preload("uid://dr3dtuxwul371")  # res://core/run/events/event_pool.gd
const TEST_SAVE_ROOT = preload("uid://c5pfll7nw68un")  # res://tests/support/test_save_root.gd


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	TEST_SAVE_ROOT.use("ui_v2_capture")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tmp"))
	RunManager.start_new_run("base:cowboy_bill", [], 0, "UIV2CAPTURE")
	RunManager.add_gold(140)

	var map = MAP_SCENE.instantiate()
	add_child(map)
	await _frames(10)
	await _save("map")
	map._open_rest_choice()
	await _frames(10)
	await _save("rest")
	map.queue_free()
	await _frames(3)

	var layer := CanvasLayer.new()
	add_child(layer)
	var loot = LOOT_REWARD.instantiate()
	layer.add_child(loot)
	await _frames(20)
	await _save("reward")
	loot.queue_free()
	await _frames(3)

	var shop = SHOP.instantiate()
	add_child(shop)
	await _frames(20)
	await _save("shop")
	shop.queue_free()
	await _frames(3)

	var model = EVENT_POOL.instantiate("base:cursed_safe")
	model.begin()
	var event = EVENT_ROOM.new()
	event.model = model
	add_child(event)
	await _frames(20)
	await _save("event")
	event.queue_free()
	await _frames(3)

	for mode in ["demo_complete", "defeat"]:
		var result = RESULT_SCREEN.new()
		result.mode = mode
		layer.add_child(result)
		await _frames(20)
		await _save("result-" + mode)
		result.queue_free()
		await _frames(3)

	TEST_SAVE_ROOT.release()
	get_tree().quit(0)


func _frames(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame


func _save(screen: String) -> void:
	await get_tree().create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.save_png(ProjectSettings.globalize_path("res://tmp/ui-v2-%s.png" % screen))

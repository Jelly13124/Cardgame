extends Node

## The base card gallery shows the same generated text as the card face
## (one description generator), not the hand-written CARD_<id>_DESC rows.

const HOME = preload("uid://c6bvuu6kbx0pq")  # res://ui/base/home_base_scene.tscn
const CARD_DESCRIPTION = preload("uid://b4fkwjpel7452")  # res://core/content/card_description.gd
const MODEL_DB = preload("uid://8k42t37sefpw")  # res://core/content/model_db.gd
const TEST_ROOT = preload("uid://c5pfll7nw68un")  # res://tests/support/test_save_root.gd
const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd

var failures: PackedStringArray = []


func _ready() -> void:
	TEST_ROOT.use("gallery_text")
	call_deferred("_run")


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	failures.append(message)
	print("[FAIL] ", message)


func _run() -> void:
	MetaProgress.reset_for_new_game(1)
	var examples := ["base:strike", "base:reload", "base:hot_streak"]
	for id in examples:
		MetaProgress.mark_card_seen(id)
	var home := HOME.instantiate()
	add_child(home)
	await get_tree().process_frame
	(home.find_child("GalleryKey", true, false) as Button).pressed.emit()
	var archive := home.get_node("CardGalleryLayer/CardArchive")
	var mount := archive.find_child("ArchiveCardMount", true, false)
	var filter := archive.find_child("ArchiveRecorded", true, false) as Button
	filter.pressed.emit()
	var index: GridContainer = archive.get("_grid")
	var visible := index.get_children().filter(func(entry): return entry.visible)
	_expect(visible.size() == examples.size(), "recorded filter hides every unplayed card")
	for card_id in examples:
		var entry := archive.find_child("Record_" + MODEL_ID.key_entry(card_id), true, false) as Button
		entry.pressed.emit()
		var face := mount.get_child(0)
		var label: RichTextLabel = face.get("desc_label")
		var data := MODEL_DB.data("card", card_id)
		var expected := RichTextLabel.new()
		expected.bbcode_enabled = true
		expected.text = CARD_DESCRIPTION.colorize(CARD_DESCRIPTION.build(data))
		_expect(label.get_parsed_text().strip_edges() == expected.get_parsed_text(), "%s contains its generated card text" % card_id)
		expected.free()
		_expect(face.get("cost_label").text == str(int(data["cost"])), "%s shows its integer cost" % card_id)
	var version := archive.find_child("ArchiveVersion", true, false) as Button
	version.button_pressed = true
	_expect(mount.get_child(0).get("name_label").text.ends_with("+"), "the preview uses the live upgraded card face")
	_expect(not MODEL_DB.data("card", "base:hot_streak").get("cost") == 0, "previewing preserves base card data")
	(home.find_child("RoomTab_storage", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	_expect(home.get_node_or_null("CardGalleryLayer") == null, "a ship tab dismisses the archive")
	home.queue_free()
	await get_tree().process_frame
	TEST_ROOT.release()
	if failures.is_empty():
		print("[OK] gallery text passed")
		get_tree().quit(0)
		return
	push_error("gallery text failed: %s" % "; ".join(failures))
	get_tree().quit(1)

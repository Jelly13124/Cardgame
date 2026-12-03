extends CardContainer
class_name CardPlayZone

const RUN_TOP_BAR = preload("uid://dd4fkkrkiwgrj")  # res://ui/common/run_top_bar.gd
const HAND_RESERVED_HEIGHT: float = 240.0
const HORIZONTAL_OVERFLOW: float = 80.0


func _ready():
	_sync_play_zone_bounds()
	super._ready()
	if get_viewport():
		get_viewport().size_changed.connect(_sync_play_zone_bounds)
	_sync_play_zone_bounds()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_sync_play_zone_bounds()


func _sync_play_zone_bounds() -> void:
	var viewport_size = get_viewport_rect().size
	if viewport_size == Vector2.ZERO and get_viewport():
		viewport_size = get_viewport().get_visible_rect().size

	var play_height = maxf(0.0, viewport_size.y - HAND_RESERVED_HEIGHT - RUN_TOP_BAR.BAR_HEIGHT)
	sensor_position = Vector2(-HORIZONTAL_OVERFLOW, RUN_TOP_BAR.BAR_HEIGHT)
	sensor_size = Vector2(viewport_size.x + HORIZONTAL_OVERFLOW * 2.0, play_height)

	if drop_zone:
		drop_zone.set_sensor(sensor_size, sensor_position, sensor_texture, sensor_visibility)


## Validate the entire drop before requesting the first play. Returning false
## asks the framework to restore every card, including untargeted cards.
func move_cards(cards: Array, _index: int = -1, _with_history: bool = true) -> bool:
	var main := get_tree().current_scene
	if main == null or not main.has_method("play_spell"):
		return false
	var enemy: Node = main.enemy_under_pointer()
	var targets: Array[Node] = []
	for card in cards:
		if not is_instance_valid(card):
			return false
		var targeted: bool = card.has_method("requires_enemy_target") and card.requires_enemy_target()
		if targeted and enemy == null:
			return false
		targets.append(enemy if targeted else null)
	for i in cards.size():
		main.play_spell(cards[i], targets[i])
	return true

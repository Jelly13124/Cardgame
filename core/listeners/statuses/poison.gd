extends "res://core/listeners/status_listener.gd"


func at_owner_turn_start(entity: Object) -> void:
	var stacks := amount()
	if stacks > 0:
		system.deal_status_damage(entity, stacks, id)
		system.set_stacks(id, stacks - 1, entity)

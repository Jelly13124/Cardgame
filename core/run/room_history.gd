extends RefCounted

## Only the current room needs an arrival inventory. Leaving freezes its net
## changes, so inspecting later rooms cannot change an earlier visit's record.
static func arrive(state) -> void:
	var now := _snapshot(state)
	var previous: String = state.current_node_id
	if previous != "" and not state.room_entry.is_empty():
		state.room_history[previous] = _changes(state.room_entry, now)
	state.room_entry = now


static func visit(state, node_id: String) -> Dictionary:
	if node_id == state.current_node_id and not state.room_entry.is_empty():
		return _changes(state.room_entry, _snapshot(state))
	return state.room_history.get(node_id, {})


## JSON numbers load as floats. Keep recorded quantities integer-valued on
## both sides of a save, including when the current room is still open.
static func from_save(raw: Variant) -> Dictionary:
	var visits := {}
	if not raw is Dictionary:
		return visits
	for node_id in raw:
		var entry = raw[node_id]
		if not entry is Dictionary or not entry.has("hp_in") or not entry.has("hp_out"):
			continue
		var items: Array = []
		for item in entry.get("items", []):
			if item is Dictionary and item.get("kind") in ["card", "upgrade", "relic", "tool", "equipment", "currency"]:
				items.append({"kind": str(item.kind), "id": str(item.get("id", "")), "delta": int(item.get("delta", 0))})
		visits[node_id] = {"hp_in": int(entry.hp_in), "hp_out": int(entry.hp_out), "items": items}
	return visits


static func _snapshot(state) -> Dictionary:
	var owned := {"card": {}, "upgrade": {}, "relic": {}, "tool": {}, "equipment": {}, "currency": {}}
	for entry in state.deck:
		if entry is Dictionary:
			var id := str(entry.get("card_id", ""))
			_add(owned.card, id)
			if entry.get("upgraded", false):
				_add(owned.upgrade, id)
	for id in state.relics:
		_add(owned.relic, id)
	for id in state.tools:
		_add(owned.tool, id)
	for item in state.equipped.values():
		_add(owned.equipment, str(item.get("base", "")) if item is Dictionary else str(item))
	for cell in state.backpack:
		if not cell is Dictionary:
			continue
		match cell.get("kind"):
			"equip":
				var item = cell.get("item", {})
				_add(owned.equipment, str(item.get("base", "")) if item is Dictionary else str(item))
			"tool":
				_add(owned.tool, str(cell.get("id", "")))
			"gold", "scrap":
				_add(owned.currency, str(cell.kind), int(cell.amount))
	return {"hp": int(state.current_health), "owned": owned}


static func _add(counts: Dictionary, id: String, amount: int = 1) -> void:
	if not id.is_empty():
		counts[id] = int(counts.get(id, 0)) + amount


static func _changes(before: Dictionary, after: Dictionary) -> Dictionary:
	var items: Array = []
	for kind in after.owned:
		var old: Dictionary = before.owned.get(kind, {})
		var current: Dictionary = after.owned[kind]
		var ids := old.duplicate()
		ids.merge(current)
		for id in ids:
			var delta := int(current.get(id, 0)) - int(old.get(id, 0))
			if delta != 0:
				items.append({"kind": kind, "id": id, "delta": delta})
	return {"hp_in": int(before.hp), "hp_out": int(after.hp), "items": items}

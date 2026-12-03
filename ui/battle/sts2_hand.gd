extends "res://ui/battle/card_framework_adapters/no_reorder_hand.gd"

## The battle hand laid out like STS2 (HandPosHelper, NPlayerHand.RefreshLayout).
## The anchor is the hand's bottom centre, 60 px above the screen's bottom
## edge (battle_screen.tscn; raised after playtest so more of each card shows). Each
## card's centre sits at STS2's per-hand-size offset from the anchor in STS2's
## pixels, turned by STS2's angle, at STS2's rest scale of its 300 px card,
## so the lower part of each card hides below the screen. The hovered card snaps to full
## size, upright, with its whole face showing; its neighbours make way. Held
## (dragged) cards are left where the mouse has them.

## Our 208 px card face is drawn at STS2's 300 px card width, so cards take the
## same room on screen as STS2's.
const FACE_SCALE := 300.0 / 208.0
const BASE_SCALE := 0.8
## STS2 HandPosHelper._cardPositionData: card centres from the anchor, by hand size.
const POSITIONS := [
	[Vector2(0, -50)],
	[Vector2(-100, -50), Vector2(100, -50)],
	[Vector2(-180, -50), Vector2(0, -59), Vector2(180, -50)],
	[Vector2(-240, -25), Vector2(-80, -50), Vector2(80, -50), Vector2(240, -25)],
	[Vector2(-340, 10), Vector2(-170, -30), Vector2(0, -50), Vector2(170, -30), Vector2(340, 10)],
	[Vector2(-460, 13), Vector2(-273, -25), Vector2(-90, -50), Vector2(90, -50), Vector2(273, -25), Vector2(460, 13)],
	[Vector2(-534, 18), Vector2(-365, -14), Vector2(-189, -39), Vector2(0, -50), Vector2(189, -39), Vector2(365, -14), Vector2(534, 18)],
	[Vector2(-565, 28), Vector2(-400, -14), Vector2(-231, -39), Vector2(-80, -50), Vector2(80, -50), Vector2(231, -39), Vector2(400, -14), Vector2(565, 28)],
	[Vector2(-600, 37), Vector2(-445, -2), Vector2(-300, -29), Vector2(-150, -45), Vector2(0, -50), Vector2(150, -45), Vector2(300, -29), Vector2(445, -2), Vector2(600, 37)],
	[Vector2(-610, 38), Vector2(-472, 5), Vector2(-340, -21), Vector2(-200, -41), Vector2(-64, -50), Vector2(64, -50), Vector2(200, -41), Vector2(340, -21), Vector2(472, 5), Vector2(610, 38)],
]
## STS2 HandPosHelper._cardAngleData, in degrees.
const ANGLES := [
	[0.0],
	[-2.0, 2.0],
	[-3.0, 0.0, 3.0],
	[-8.0, -4.0, 4.0, 8.0],
	[-8.0, -4.0, 0.0, 4.0, 8.0],
	[-9.0, -6.0, -3.0, 3.0, 6.0, 9.0],
	[-9.0, -6.0, -3.0, 0.0, 3.0, 6.0, 9.0],
	[-12.0, -9.0, -6.0, -3.0, 3.0, 6.0, 9.0, 12.0],
	[-12.0, -9.0, -6.0, -3.0, 0.0, 3.0, 6.0, 9.0, 12.0],
	[-15.0, -12.0, -9.0, -6.0, -3.0, 3.0, 6.0, 9.0, 12.0, 15.0],
]
## NPlayerHand: a hovered card pushes neighbours up to 100 px,
## falling off over 4 cards.
const HOVER_PUSH := 100.0
const HOVER_PUSH_FALLOFF := 4.0

var _deal_order: Array = []  # includes incoming cards until their batch lands
var _aim_card: Card
var _hovered: Card = null
var _targets: Dictionary = {}


## STS2's slot for card `index` of a `hand_size` hand: {position (centre offset
## from the anchor), angle_deg, scale (of our card face)}.
static func slot(hand_size: int, index: int) -> Dictionary:
	var n := clampi(hand_size, 1, POSITIONS.size())
	var i := clampi(index, 0, n - 1)
	var factor := 1.0
	match hand_size:
		8:
			factor = 0.95
		9:
			factor = 0.9
		10:
			factor = 0.85
	return {
		"position": POSITIONS[n - 1][i],
		"angle_deg": float(ANGLES[n - 1][i]),
		"scale": BASE_SCALE * factor * FACE_SCALE,
	}


## The hand's bottom centre in global coordinates.
func anchor_point() -> Vector2:
	return global_position + Vector2(size.x * 0.5, size.y)


## The last layout target of `card`: {center, angle_deg, scale}, or {}.
func target_of(card: Node) -> Dictionary:
	return _targets.get(card, {})


## Reserve the final fan positions without registering flying cards for input.
func reserve_deal(order: Array) -> void:
	_deal_order.assign(order)
	_update_target_positions()


func receive_dealt_card(card: Card) -> void:
	var index := 0
	for other in _deal_order:
		if other == card:
			break
		if has_card(other):
			index += 1
	add_card(card, index)


func finish_deal() -> void:
	_deal_order.clear()
	_update_target_positions()


## Keep the selected card in its logical slot while its pose belongs to the aim gesture.
func begin_aim(card: Card) -> void:
	_aim_card = card
	_hovered = null
	if card.move_tween and card.move_tween.is_valid():
		card.move_tween.kill()
	card.move_tween = null
	card.is_moving_to_destination = false
	card.change_state(card.DraggableState.IDLE)
	card.can_be_interacted_with = false
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.z_index = 1001
	Tooltip.hide_if_owner(card.get_instance_id())
	_update_target_positions()


func update_aim_pose(pointer: Vector2, centered: bool, delta: float) -> void:
	if not is_instance_valid(_aim_card):
		return
	var desired_scale := FACE_SCALE * (0.75 if centered else 1.0)
	var center := pointer
	if centered:
		var viewport_size := get_viewport_rect().size
		center = Vector2(viewport_size.x * 0.5, viewport_size.y - _aim_card.size.y * desired_scale * 0.5)
	var pivot := _aim_card.pivot_offset
	var previous: Vector2 = _aim_card.get_global_transform() * pivot
	_aim_card.rotation = lerp_angle(_aim_card.rotation, 0.0, 1.0 - exp(-10.0 * delta))
	_aim_card.scale = _aim_card.scale.lerp(Vector2.ONE * desired_scale, 1.0 - exp(-8.0 * delta))
	var next := previous.lerp(center, 1.0 - exp(-7.0 * delta))
	_aim_card.global_position += next - _aim_card.get_global_transform() * pivot


func end_aim(restore_slot := true) -> void:
	var card := _aim_card
	_aim_card = null
	if not is_instance_valid(card):
		return
	card.can_be_interacted_with = true
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.z_index = card.stored_z_index
	if restore_slot:
		_update_target_positions()


func set_hovered(card: Node) -> void:
	if is_instance_valid(_aim_card):
		return
	_hovered = card
	_update_target_positions()


func clear_hovered(card: Node) -> void:
	if _hovered == card:
		_hovered = null
		_update_target_positions()


## A card leaving the hand stops its pending move back to its slot (so the play
## or discard animation that takes over is not overwritten) and drops the hand's
## rest scale and angle.
func remove_card(card: Card) -> bool:
	if card == _aim_card:
		end_aim(false)
	_deal_order.erase(card)
	var removed := super.remove_card(card)
	if removed and is_instance_valid(card):
		if card.move_tween and card.move_tween.is_valid():
			card.move_tween.kill()
		card.move_tween = null
		card.is_moving_to_destination = false
		if card.current_state == card.DraggableState.MOVING:
			card.change_state(card.DraggableState.IDLE)
		card.original_scale = Vector2.ONE
		card.original_hover_rotation = 0.0
		if _hovered == card:
			_hovered = null
	return removed


func _update_target_positions() -> void:
	if _hovered != null and not _held_cards.has(_hovered):
		_hovered = null
	_targets.clear()
	var order: Array = _held_cards
	if not _deal_order.is_empty():
		# Cards created directly in hand may arrive partway through a deal.
		for card in _held_cards:
			if not _deal_order.has(card):
				_deal_order.append(card)
		order = _deal_order
	var count := order.size()
	var anchor := anchor_point()
	var focus := order.find(_hovered) if _hovered != null else -1
	var partitions: Array = []
	var rect := Rect2()
	for i in count:
		var card: Card = order[i]
		var s := slot(count, i)
		var rest_center: Vector2 = anchor + s.position
		var center := rest_center
		var angle: float = s.angle_deg
		var card_scale: float = s.scale
		if focus > -1:
			center.x -= signf(float(focus - i)) * lerpf(HOVER_PUSH, 0.0, minf(1.0, absf(focus - i) / HOVER_PUSH_FALLOFF))
		if i == focus:
			angle = 0.0
			card_scale = FACE_SCALE
			center.y = anchor.y - card.size.y * FACE_SCALE * 0.5 + 2.0
		_targets[card] = {"center": center, "angle_deg": angle, "scale": card_scale}
		if not _held_cards.has(card) or card == _aim_card:
			continue
		partitions.append(center.x)
		var half: Vector2 = card.size * card_scale * 0.5
		var card_rect := Rect2(center - half, half * 2.0)
		rect = card_rect if partitions.size() == 1 else rect.merge(card_rect)
		card.visible = true
		card.show_front = card_face_up
		card.can_be_interacted_with = true
		if card.current_state == card.DraggableState.HOLDING:
			continue
		# The framework moves the unrotated global top-left, then rotates about
		# the pivot. Its offset from the visible centre depends on the scale.
		var top_left: Vector2 = center - card.pivot_offset * card_scale
		if i == focus:
			# STS2 snaps the hovered card's scale, angle and height at once.
			card.scale = Vector2.ONE * card_scale
			card.rotation = 0.0
			card.global_position = top_left
			card.current_hover_position = card.position
			# Dropped on nothing, the card goes back to its rest slot.
			card.original_destination = rest_center - card.size * 0.5
			card.original_rotation = deg_to_rad(s.angle_deg)
			continue
		card.original_scale = Vector2.ONE * card_scale
		card.original_hover_rotation = deg_to_rad(angle)
		# An incoming card is already at its reserved pose. Restarting a move
		# here would straighten it and disable input every time another lands.
		var actual_center: Vector2 = card.get_global_transform() * card.pivot_offset
		if (
			not card.is_moving_to_destination and actual_center.distance_squared_to(center) < 0.01
			and is_equal_approx(card.rotation, deg_to_rad(angle))
			and card.scale.is_equal_approx(card.original_scale)
		):
			card.original_destination = top_left
			card.original_rotation = deg_to_rad(angle)
			continue
		card.move(top_left, deg_to_rad(angle))
	vertical_partitions_from_outside = partitions
	vertical_partitions_from_inside.clear()
	for j in range(partitions.size() - 1):
		vertical_partitions_from_inside.append((partitions[j] + partitions[j + 1]) / 2.0)
	if align_drop_zone_size_with_current_hand_size:
		if partitions.is_empty():
			drop_zone.return_sensor_size()
		else:
			drop_zone.set_sensor_size_flexibly(rect.size, rect.position - global_position)
		drop_zone.set_vertical_partitions(vertical_partitions_from_outside)

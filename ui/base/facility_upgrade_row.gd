## The same permanent-upgrade operation used on the bridge, in a facility console.
extends "res://ui/common/ship_upgrade_row.gd"

const FC = preload("uid://cdx4fac7r0om2")  # res://ui/base/facility_console.gd


func _rebuild() -> void:
	super._rebuild()
	add_theme_stylebox_override("panel", FC.shell(false, Color.WHITE, 12))
	var title := find_child("UpgradeName", true, false) as Label
	if title:
		title.add_theme_font_override("font", FC.HUD.font())
		title.add_theme_font_size_override("font_size", 28)
		title.add_theme_color_override("font_color", FC.INK)
	var effect := find_child("UpgradeEffect", true, false) as Label
	if effect:
		effect.add_theme_font_override("font", FC.HUD.font())
		effect.add_theme_font_size_override("font_size", 19)
		effect.add_theme_color_override("font_color", FC.SOFT)
	if upgrade_id == "base:tool_slots" and effect:
		Tooltip.bind_hover(self, effect.text)
		effect.hide()
	var icon := find_child("UpgradeIcon", true, false) as TextureRect
	if icon:
		icon.custom_minimum_size = Vector2(54,54)


func _buy(def: Dictionary, next_tier: Dictionary) -> Button:
	var b := Button.new()
	b.name = "UpgradeBuyButton"
	b.custom_minimum_size = Vector2(130, 62)
	FC.button(b, FC.GOLD)
	T.centered_currency_button_content(b, int(next_tier.get("cost", 0)), "caps", 28, 34)
	FC.currency_art(b, "caps", 28, 34)
	b.disabled = not MetaProgress.can_purchase(upgrade_id, def)
	b.pressed.connect(func(): MetaProgress.purchase_upgrade(upgrade_id, def))
	return b

## The bridge job board (悬赏任务), opened by clicking the board on the bridge.
## It was the Outpost building's screen until 2026-11-28; the Outpost is gone, so
## the board is always open and shows only today's bounty shelf: one charcoal
## wanted-poster card per contract (poster art + title + objective + reward icons
## + the 免费承接 button). Taking is FREE (MetaProgress.take_bounty). Held
## contracts and their progress show on the bridge board itself, not here. The
## Outpost's upgrades now live in the ship rooms (ui/common/ship_upgrade_row.gd).
##
## Every lightline PNG lookup falls back to a programmatic StyleBox / spacer so
## a missing Codex asset never crashes (warn-free placeholder rule).
## NO class_name (project convention) — instantiate via the base preload below.
extends "res://ui/base/building_screen_base.gd"


const MODEL_ID = preload("uid://ddtqasxna3kbq")  # res://core/content/model_id.gd

## Poster-card fixed width; the shelf centres the cards in the room.
const POSTER_CARD_WIDTH := 300.0
## Poster art height inside the card.
const POSTER_ART_HEIGHT := 200.0
const SHELF_GAP := 28


## Fill the content area. Called once by the base `_build()`; rebuilt wholesale
## by `_rebuild_content()` when bounties change so taken-states stay live.
func _build_content(container: VBoxContainer) -> void:
	# Roll today's shelf BEFORE connecting bounties_changed so a stale-date
	# reroll can't re-enter the rebuild mid-populate (booting straight into the
	# board after midnight).
	MetaProgress.refresh_bounty_shelf_if_stale()
	# Taking a contract flips its poster button to 已承接 (and may grey the rest
	# at 3/3 held); settling one frees a board slot — both arrive here.
	MetaProgress.bounties_changed.connect(_rebuild_content)
	_populate(container)


## Tear down and repaint the content VBox from scratch.
func _rebuild_content() -> void:
	if not is_instance_valid(_content_box):
		return
	for child in _content_box.get_children():
		child.queue_free()
	_populate(_content_box)


func _populate(container: VBoxContainer) -> void:
	var bounties := _lightline_section(tr("UI_OUTPOST_SECT_BOUNTIES"), "icon_poster")
	bounties.name = "JobBoardBountyPanel"
	bounties.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	container.add_child(bounties)
	_fill_bounty_section(bounties.get_meta("body") as VBoxContainer)


# --- Bounty shelf (free take) ------------------------------------------------


## The poster shelf: one parchment wanted-poster card per shelf contract.
## Taken contracts stay on the shelf greyed (已承接); at 3/3 held every open
## button disables with the 悬赏已满 tooltip. Held contracts + progress live on
## the bridge board, not here.
func _fill_bounty_section(body: VBoxContainer) -> void:
	if MetaProgress.bounty_shelf.is_empty():
		body.add_child(_body_label(tr("UI_OUTPOST_BOUNTY_EMPTY"), true))
		return

	var shelf := HBoxContainer.new()
	shelf.name = "JobBoardBountyShelf"
	shelf.add_theme_constant_override("separation", SHELF_GAP)
	shelf.alignment = BoxContainer.ALIGNMENT_CENTER
	shelf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(shelf)
	for id in MetaProgress.bounty_shelf:
		shelf.add_child(_build_poster_card(str(id)))


## One wanted-poster card: card_poster frame, poster-art placeholder (named node
## per contract so Codex per-bounty art drops in later), translated title,
## objective line, REAL reward icon row, and the orange 免费承接 button.
func _build_poster_card(bounty_id: String) -> Control:
	var data: Dictionary = MetaProgress.get_bounty_data(bounty_id)
	var title := Settings.t("BOUNTY_%s_TITLE" % MODEL_ID.key_entry(bounty_id), str(data.get("title", bounty_id)))
	var objective_v = data.get("objective", {})
	var objective: Dictionary = objective_v if typeof(objective_v) == TYPE_DICTIONARY else {}
	var reward_v = data.get("reward", {})
	var reward: Dictionary = reward_v if typeof(reward_v) == TYPE_DICTIONARY else {}

	var card := PanelContainer.new()
	card.name = "JobBoardPoster_%s" % MODEL_ID.key_entry(bounty_id)
	card.custom_minimum_size = Vector2(POSTER_CARD_WIDTH, 0)
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	# poster_frame_blank = the CLEAN 9-slice parchment frame (2026-07-08 Codex
	# delivery). Its predecessor card_poster was a pre-composed poster whose
	# baked art frame + button plate ghosted behind the real children — never
	# use that one as a stylebox.
	card.add_theme_stylebox_override(
		"panel", T.lightline_box("poster_frame_blank", _poster_fallback_style(), 30)
	)
	var m := MarginContainer.new()
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		m.add_theme_constant_override(side, 12)
	card.add_child(m)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	m.add_child(col)

	# Poster art — the per-contract Codex illustration (2026-07-08 delivery);
	# a named node with the inset+icon placeholder while an id's art is absent.
	var art := PanelContainer.new()
	art.name = "PosterArt_%s" % MODEL_ID.key_entry(bounty_id)
	art.custom_minimum_size = Vector2(0, POSTER_ART_HEIGHT)
	var art_path := "res://run_system/assets/images/ui/bounty_posters/poster_art_%s.png" % MODEL_ID.key_entry(bounty_id)
	var art_tex: Texture2D = null
	if ResourceLoader.exists(art_path):
		art_tex = load(art_path) as Texture2D
	if art_tex != null:
		var pic := TextureRect.new()
		pic.texture = art_tex
		pic.custom_minimum_size = Vector2(0, POSTER_ART_HEIGHT)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.add_child(pic)
	else:
		art.add_theme_stylebox_override("panel", T.ll_inset())
		var art_center := CenterContainer.new()
		art_center.set_anchors_preset(Control.PRESET_FULL_RECT)
		art.add_child(art_center)
		art_center.add_child(_ll_icon("icon_poster", 84))
	col.add_child(art)

	# The poster frame is charcoal (2026-11 redraw), so its copy is cream.
	var name_lbl := Label.new()
	name_lbl.text = title
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_lbl.add_theme_font_size_override("font_size", 17)
	name_lbl.add_theme_color_override("font_color", T.UI_V2_CREAM)
	col.add_child(name_lbl)

	var obj_lbl := Label.new()
	obj_lbl.text = _bounty_objective_text(objective)
	obj_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	obj_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	obj_lbl.add_theme_font_size_override("font_size", 14)
	obj_lbl.add_theme_color_override("font_color", Color("#c9b894"))
	col.add_child(obj_lbl)

	col.add_child(_build_reward_row(reward))
	col.add_child(_build_take_button(bounty_id))
	return card


## The concept's reward strip: real currency icons (icon_caps / icon_scrap) with
## amounts, plus icon_armor + tier letter for an equipment reward.
func _build_reward_row(reward: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	for cur in ["caps", "scrap"]:
		var amt := int(reward.get(cur, 0))
		if amt <= 0:
			continue
		var chip := HBoxContainer.new()
		chip.add_theme_constant_override("separation", 3)
		chip.add_child(_ll_icon("icon_%s" % cur, 26))
		var amt_lbl := Label.new()
		amt_lbl.text = str(amt)
		amt_lbl.add_theme_font_size_override("font_size", 16)
		amt_lbl.add_theme_color_override("font_color", T.UI_V2_CREAM)
		chip.add_child(amt_lbl)
		row.add_child(chip)
	var equip_tier := str(reward.get("equipment", ""))
	if equip_tier != "":
		var echip := HBoxContainer.new()
		echip.add_theme_constant_override("separation", 3)
		echip.add_child(_ll_icon("icon_armor", 26))
		var tier_lbl := Label.new()
		tier_lbl.text = equip_tier.substr(0, 1).to_upper()
		Tooltip.bind_hover(tier_lbl, Settings.t("UI_BOUNTY_REWARD_EQUIP", "Equipment ({t})").format(
			{"t": equip_tier}
		))
		tier_lbl.add_theme_font_size_override("font_size", 16)
		tier_lbl.add_theme_color_override("font_color", Color("#9ec8e8"))
		echip.add_child(tier_lbl)
		row.add_child(echip)
	return row


## The poster's action button. State matrix (in order):
##   held already          → disabled 已承接
##   board full (3/3 held) → disabled + 悬赏已满 tooltip
##   otherwise             → live orange 免费承接 → MetaProgress.take_bounty.
func _build_take_button(bounty_id: String) -> Button:
	var btn := _orange_button(tr("UI_OUTPOST_BOUNTY_TAKE"))
	T.apply_concept_price_button(btn, "orange")
	btn.custom_minimum_size = Vector2(199, 65)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.add_theme_font_size_override("font_size", 20)
	btn.add_theme_color_override("font_color", Color(0.98, 0.91, 0.72))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.97, 0.84))
	btn.add_theme_color_override("font_pressed_color", Color(0.90, 0.82, 0.64))
	btn.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.02, 0.9))
	btn.add_theme_constant_override("outline_size", 1)
	if MetaProgress.is_bounty_active(bounty_id):
		btn.text = tr("UI_OUTPOST_BOUNTY_TAKEN")
		btn.disabled = true
	elif MetaProgress.active_bounties.size() >= MetaProgress.MAX_ACTIVE_BOUNTIES:
		btn.disabled = true
		Tooltip.bind_hover(btn, tr("UI_OUTPOST_BOUNTY_FULL"))
	else:
		btn.pressed.connect(_on_take_bounty.bind(bounty_id))
	return btn


func _on_take_bounty(bounty_id: String) -> void:
	if not MetaProgress.take_bounty(bounty_id):
		# Guards raced (e.g. board filled from another path) — no state change
		# means no rebuild fires, so just signal the miss.
		AudioManager.play_sfx("error")
		return
	AudioManager.play_sfx("purchase")
	# bounties_changed → _rebuild_content flips this poster to 已承接; the bridge
	# board gains its progress row through the same signal.


## Human-readable objective line ("Play {n} attack cards"). Keys are the shared
## UI_BOUNTY_OBJ_* set (they live in ui_build_market.csv; tr()/Settings.t works
## globally), with a raw "type × n" fallback for an unmapped future type.
func _bounty_objective_text(objective: Dictionary) -> String:
	var type := str(objective.get("type", ""))
	var count := int(objective.get("count", 1))
	var text := Settings.t("UI_BOUNTY_OBJ_%s" % type.to_upper(), "%s × %d" % [type, count])
	return text.format({"n": count})


# --- Small UI helpers --------------------------------------------------------


## A lightline-framed titled section: ll_section panel + a header row (small
## lightline icon + gold title) over a content VBox stored on the "body" meta.
func _lightline_section(title: String, icon_name: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", T.ll_section())

	var margin := MarginContainer.new()
	for side in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side, TOK_MARGIN_OUTER)
	panel.add_child(margin)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", TOK_ROW_SEP)
	margin.add_child(body)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	body.add_child(header)
	header.add_child(_ll_icon(icon_name, 28))
	var lbl := Label.new()
	lbl.text = title
	_style_label(lbl, TOK_FONT_SECTION, T.panel_header(), 2)
	header.add_child(lbl)

	panel.set_meta("body", body)
	return panel


## An orange lightline primary button (concept's main action button).
func _orange_button(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, 40)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 16)
	btn.add_theme_color_override("font_color", Color(0.16, 0.10, 0.04))
	btn.add_theme_color_override("font_hover_color", Color(0.20, 0.13, 0.05))
	btn.add_theme_color_override("font_pressed_color", Color(0.12, 0.08, 0.03))
	# Disabled = clearly darker plate + light text (dark-on-dim was unreadable).
	btn.add_theme_color_override("font_disabled_color", Color(0.88, 0.82, 0.68, 0.95))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.92, 0.72, 0.35))
	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_stylebox_override("normal", T.ll_button("normal"))
	btn.add_theme_stylebox_override("hover", T.ll_button("hover"))
	btn.add_theme_stylebox_override("pressed", T.ll_button("pressed"))
	var disabled_box := T.ll_button("normal")
	if disabled_box is StyleBoxTexture:
		(disabled_box as StyleBoxTexture).modulate_color = Color(0.42, 0.42, 0.42)
	btn.add_theme_stylebox_override("disabled", disabled_box)
	return btn


## A lightline PNG as a fixed-size TextureRect, or an equal-size empty spacer
## when the art is undelivered (warn-free placeholder).
func _ll_icon(icon_name: String, px: float) -> Control:
	var tex := T.lightline_tex(icon_name)
	if tex == null:
		var spacer := Control.new()
		spacer.custom_minimum_size = Vector2(px, px)
		return spacer
	var rect := TextureRect.new()
	rect.texture = tex
	rect.custom_minimum_size = Vector2(px, px)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


## Shared soft panel used by the poster card fallback.
func _poster_fallback_style() -> StyleBox:
	return T.kit_box("panel_soft_9slice")

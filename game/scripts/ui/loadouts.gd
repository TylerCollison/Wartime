extends Screen
## Loadout, mockup #screen-loadout: single card, header + ← Back to
## Squad Editor, sections Weapon / Armour / Skill / Attachments — {Type}
## with option-card grids (photo 3:2 fill, name, effect + cost, gate note,
## selected brass + ✓, locked dashed + disabled), Resulting Unit panel
## with stat bars, equip tiles, cost chips. Writes straight to the
## squad-unit instance; no Save button.

var _scroll: ScrollContainer

func _ready() -> void:
	bg()
	var f := faction()
	var squad := Store.squad_by_id(f["id"], str(params.get("squad_id", "")))
	var index := int(params.get("unit_index", 0))
	var entry: Dictionary = squad["units"][index] if index < squad.get("units", []).size() else {}
	var unit := Data.unit(str(entry.get("unit_id", "")))
	var root := UI.screen_root()
	add_child(root)
	var card := UI.panel()
	_scroll = UI.scroll(card)
	root.add_child(_scroll)
	var v := UI.vbox(10)
	card.add_child(v)
	var head := UI.hbox(12)
	var t := UI.title("Loadout — %s · in squad \"%s\"" % [unit.get("name", ""), squad.get("name", "")], 27)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	var back := UI.button("← Back to Squad Editor")
	back.name = "BackButton"
	back.pressed.connect(func(): router.go_back("squads", {"faction_id": f["id"]}))
	head.add_child(back)
	v.add_child(head)
	# Weapon
	v.add_child(_section_head("Weapon", _selected_image(unit, entry, "weapon")))
	var weapon_grid := _grid(164)
	v.add_child(weapon_grid)
	for weapon_id in unit.get("weapon_options", []):
		var weapon := Data.weapon(str(weapon_id))
		weapon_grid.add_child(_option_card(f, weapon,
			str(weapon.get("effect_text", "")) + _cost_text(
				int(weapon.get("materials_modifier", 0)), int(weapon.get("upkeep_modifier", 0))),
			str(entry.get("weapon_id", "")) == weapon_id, "weapon",
			func():
				entry["weapon_id"] = weapon_id
				Store.save_state()
				_rebuild()))
	# Armour
	v.add_child(_section_head("Armour", _selected_image(unit, entry, "armour")))
	var armour_grid := _grid(164)
	v.add_child(armour_grid)
	for armour_id in unit.get("armour_options", []):
		var armour := Data.armour_def(str(armour_id))
		armour_grid.add_child(_option_card(f, armour,
			str(armour.get("effect_text", "")),
			str(entry.get("armour_id", "")) == armour_id, "armour",
			func():
				entry["armour_id"] = armour_id
				Store.save_state()
				_rebuild()))
	# Skill
	v.add_child(_section_head("Skill", _selected_image(unit, entry, "skill")))
	var skill_grid := _grid(238)
	v.add_child(skill_grid)
	# None option for skills, like attachments (Tyler M1.2):
	# clears the skill and its cost/effects.
	skill_grid.add_child(_none_card(
		str(entry.get("skill_id", "")) == "" or str(entry.get("skill_id", "")) == "none",
		func():
			entry["skill_id"] = ""
			Store.save_state()
			_rebuild(), Vector2(238, 340)))
	for skill_id in unit.get("skill_options", []):
		var skill := Data.skill(str(skill_id))
		skill_grid.add_child(_option_card(f, skill,
			"%s (+%d Materials%s)" % [skill.get("effect_text", ""),
				int(skill.get("materials_cost", 0)),
				" · +%d upkeep" % int(skill["upkeep_cost"]) if int(skill.get("upkeep_cost", 0)) > 0 else ""],
			str(entry.get("skill_id", "")) == skill_id, "skill",
			func():
				entry["skill_id"] = skill_id
				Store.save_state()
				_rebuild(), 340))
	# Attachments per type
	for slot in unit.get("attachment_types", []):
		var label := str(slot).replace("_", " ").capitalize()
		v.add_child(_section_head("Attachments — " + label, ""))
		var grid := _grid(164)
		v.add_child(grid)
		var current := str(entry.get("attachments", {}).get(slot, ""))
		grid.add_child(_none_card(current == "" or current == "none", func():
			entry["attachments"][slot] = ""
			Store.save_state()
			_rebuild()))
		for att in Data.attachments:
			if str(att.get("slot", "")) != str(slot):
				continue
			if unit["id"] not in att.get("units", []):
				continue
			var att_id: String = att["id"]
			grid.add_child(_option_card(f, att,
				str(att.get("conditional_effect_text", "")) + _cost_text(
					int(att.get("materials_cost", 0)), int(att.get("upkeep_cost", 0))),
				current == att_id, "attachment",
				func():
					entry["attachments"][slot] = att_id
					Store.save_state()
					_rebuild()))
	v.add_child(_result_panel(unit, entry))
	# Selection rebuilds this screen; restore the scroll position
	# captured before the rebuild so it doesn't snap to the top
	# (Tyler M1.2). Deferred a few frames: card heights settle as
	# fluid photos resize.
	var restore := int(params.get("_scroll", 0))
	if restore > 0:
		_restore_scroll(restore)

func _restore_scroll(target: int) -> void:
	for i in 6:
		await get_tree().process_frame
		if not is_instance_valid(_scroll):
			return
		_scroll.scroll_vertical = target

## Rebuild after a selection, carrying the current scroll offset.
func _rebuild() -> void:
	var p := params.duplicate()
	p["_scroll"] = _scroll.scroll_vertical if _scroll != null else 0
	goto("loadouts", p)

func _selected_image(unit: Dictionary, entry: Dictionary, kind: String) -> String:
	match kind:
		"weapon":
			return str(Data.weapon(str(entry.get("weapon_id", ""))).get("image", ""))
		"armour":
			return str(Data.armour_def(str(entry.get("armour_id", ""))).get("image", ""))
		"skill":
			return str(Data.skill(str(entry.get("skill_id", ""))).get("image", ""))
	return ""

func _section_head(text: String, image: String) -> Control:
	var v := UI.vbox(6)
	var row := UI.hbox(10)
	if image != "":
		row.add_child(UI.subject_photo("res://assets/photos/" + image, Vector2(51, 34)))
	row.add_child(UI.title(text, 20))
	v.add_child(row)
	v.add_child(UI.hairline())
	return v

func _grid(min_width: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 5 if min_width < 200 else 4
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	return grid

func _cost_text(materials: int, upkeep: int) -> String:
	var text := ""
	if materials != 0:
		text += " · %+d Materials" % materials
	if upkeep != 0:
		text += " · %+d upkeep" % upkeep
	return text

func _option_card(f: Dictionary, row: Dictionary, sub: String,
		selected: bool, kind: String, on_pick: Callable,
		card_height: int = 282) -> Control:
	var gate := str(row.get("tech_gate", ""))
	var locked: bool = gate != "" and gate not in f.get("owned_techs", [])
	var b := UI.button("")
	b.custom_minimum_size = Vector2(164, card_height)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.disabled = locked
	if locked:
		b.set("node_state", "locked")
	if selected:
		b.set("card_selected", true)
	b.pressed.connect(on_pick)
	var v := UI.vbox(6)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 11
	v.offset_right = -11
	v.offset_top = 11
	v.offset_bottom = -11
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var photo := UI.subject_photo("res://assets/photos/" + str(row.get("image", "")),
		Vector2(0, 118))
	v.add_child(photo)
	# Card height follows content (Tyler M0.5 text cut off): fluid
	# photo grows with card width; anchored vbox doesn't drive the
	# button minimum, so sync it (photo + name/sub/gate lines).
	photo.resized.connect(func():
		if photo.size.x >= 120.0:
			b.custom_minimum_size.y = maxf(float(card_height),
				photo.custom_minimum_size.y + 154.0))
	v.add_child(UI.wrap_label(str(row.get("name", "")), 15, UI.BONE))
	v.add_child(UI.wrap_label(sub, 11, UI.MUTED))
	if kind in ["weapon", "attachment", "armour"]:
		if locked:
			v.add_child(UI.wrap_label("Locked — buy %s (%d Gold) on the Technology screen" % [
				Data.tech(gate).get("name", gate), int(Data.tech(gate).get("gold_cost", 0))],
				11, Color(1.0, 0.604, 0.62)))
		elif gate == "":
			v.add_child(UI.wrap_label(
				"Starting weapon — no tech required" if kind == "weapon" else "No tech required",
				11, Color(0.561, 0.89, 0.718)))
		else:
			v.add_child(UI.wrap_label("Unlocked — %s owned" % Data.tech(gate).get("name", gate),
				11, Color(0.561, 0.89, 0.718)))
	if selected:
		var badge := UI.label("✓", 13, UI.SIGNAL_INK, UI.text_medium_font())
		badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		badge.position = Vector2(-28, 7)
		b.add_child(badge)
	return b

func _none_card(selected: bool, on_pick: Callable,
		card_size: Vector2 = Vector2(164, 282)) -> Control:
	var b := UI.button("")
	b.name = "NoneCard"
	b.custom_minimum_size = card_size
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if selected:
		b.set("card_selected", true)
	b.pressed.connect(on_pick)
	var v := UI.vbox(6)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 11
	v.offset_right = -11
	v.offset_top = 11
	v.offset_bottom = -11
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	# Mockup .lo-none-sym: slashed-socket symbol centred in the same
	# fluid 3:2 dark image box as the photo options, sized
	# comparably (Tyler M0.3: symbol was really small, off-centre).
	var img_box := UI.subject_photo("", Vector2(0, 118))
	img_box.name = "NoneImageBox"
	var socket := UI.emblem("res://assets/pictograms/none-socket.svg",
		Vector2(96, 96))
	socket.name = "NoneSymbol"
	socket.set_anchors_preset(Control.PRESET_CENTER)
	socket.offset_left = -48
	socket.offset_right = 48
	socket.offset_top = -48
	socket.offset_bottom = 48
	img_box.add_child(socket)
	v.add_child(img_box)
	img_box.resized.connect(func():
		if img_box.size.x >= 120.0:
			b.custom_minimum_size.y = maxf(card_size.y,
				img_box.custom_minimum_size.y + 154.0))
	var none_label := UI.label("None", 15, UI.BONE, UI.text_medium_font())
	none_label.name = "NoneLabel"
	none_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(none_label)
	return b

func _result_panel(unit: Dictionary, entry: Dictionary) -> Control:
	var weapon := Data.weapon(str(entry.get("weapon_id", "")))
	var armour := Data.armour_def(str(entry.get("armour_id", "")))
	var skill := Data.skill(str(entry.get("skill_id", "")))
	var damage: Dictionary = weapon.get("damage", {})
	var accuracy: Dictionary = weapon.get("accuracy", {})
	var dmg := int(damage.get("infantry", 0) if damage.get("infantry") != null else 0)
	var acc := int(accuracy.get("infantry", 0) if accuracy.get("infantry") != null else 0)
	var rng := int(weapon.get("range", 0))
	# Attachment + skill modifiers (flat, per design).
	for slot in entry.get("attachments", {}):
		var att := Data.attachment(str(entry["attachments"][slot]))
		var mods: Dictionary = att.get("modifiers", {})
		dmg += int(mods.get("damage", 0))
		acc += int(mods.get("accuracy", 0))
		rng += int(mods.get("range", 0))
	var effects: Dictionary = skill.get("effects", {})
	acc += int(effects.get("accuracy_modifier", 0))
	rng += int(effects.get("range_modifier", 0))
	acc += int(unit.get("inherent_accuracy_modifier", 0))
	var hp := int(unit.get("hp", 0)) + int(armour.get("hp_modifier", 0))
	var battle_move := int(unit.get("battle_move", 0)) + int(armour.get("battle_move_modifier", 0))
	var panel := UI.panel()
	var pv: StyleBoxFlat = panel.get_theme_stylebox("panel").duplicate()
	pv.set_content_margin_all(0)
	panel.add_theme_stylebox_override("panel", pv)
	var v := UI.vbox(0)
	panel.add_child(v)
	var head := UI.hbox(12)
	var head_margin := MarginContainer.new()
	for side in ["left", "right"]:
		head_margin.add_theme_constant_override("margin_" + side, 16)
	head_margin.add_theme_constant_override("margin_top", 12)
	head_margin.add_theme_constant_override("margin_bottom", 12)
	head_margin.add_child(head)
	var t := UI.title("Resulting Unit — " + str(unit.get("name", "")), 23)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	head.add_child(UI.telemetry("SQUAD COST %d" % int(unit.get("squad_cost", 0)), 12, UI.BRASS))
	v.add_child(head_margin)
	v.add_child(UI.hairline())
	var mid := UI.hbox(0)
	v.add_child(mid)
	var scene := UI.photo_frame("res://assets/photos/" + str(unit.get("image", "")),
		Vector2(0, 262), str(unit.get("name", "")), str(weapon.get("name", "")).to_upper())
	scene.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scene.size_flags_stretch_ratio = 0.62
	mid.add_child(scene)
	var bars := UI.vbox(9)
	bars.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bars.size_flags_stretch_ratio = 1.0
	var bars_margin := MarginContainer.new()
	bars_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bars_margin.size_flags_stretch_ratio = 1.0
	for side in ["left", "right"]:
		bars_margin.add_theme_constant_override("margin_" + side, 16)
	bars_margin.add_theme_constant_override("margin_top", 15)
	bars_margin.add_theme_constant_override("margin_bottom", 15)
	bars_margin.add_child(bars)
	mid.add_child(bars_margin)
	bars.add_child(_stat_bar("DAMAGE", dmg, 12, UI.RED, str(dmg)))
	bars.add_child(_stat_bar("RANGE", rng, 10, UI.BRASS, str(rng)))
	bars.add_child(_stat_bar("ACCURACY", acc, 100, UI.GREEN, "%d%%" % acc))
	bars.add_child(_stat_bar("HP", hp, 22, UI.BLUE, str(hp)))
	bars.add_child(_stat_bar("BATTLE MOVE", battle_move, 10, UI.GREEN, str(battle_move)))
	bars.add_child(_stat_bar("HEX MOVE", int(unit.get("hex_move", 0)), 10, UI.BRASS,
		str(int(unit.get("hex_move", 0)))))
	v.add_child(UI.hairline())
	var tiles := GridContainer.new()
	tiles.columns = 6
	tiles.add_theme_constant_override("h_separation", 10)
	tiles.add_theme_constant_override("v_separation", 10)
	var tiles_margin := MarginContainer.new()
	for side in ["left", "right"]:
		tiles_margin.add_theme_constant_override("margin_" + side, 16)
	tiles_margin.add_theme_constant_override("margin_top", 15)
	tiles_margin.add_theme_constant_override("margin_bottom", 15)
	tiles_margin.add_child(tiles)
	v.add_child(tiles_margin)
	tiles.add_child(_equip_tile("WEAPON", weapon))
	tiles.add_child(_equip_tile("ARMOUR", armour))
	tiles.add_child(_equip_tile("SKILL", skill))
	for slot in entry.get("attachments", {}):
		var att := Data.attachment(str(entry["attachments"][slot]))
		if not att.is_empty():
			tiles.add_child(_equip_tile(str(slot).replace("_", " ").to_upper(), att))
	var materials := int(unit.get("materials_cost", 0)) \
		+ int(weapon.get("materials_modifier", 0)) \
		+ int(armour.get("materials_modifier", 0)) \
		+ int(skill.get("materials_cost", 0))
	var upkeep := int(unit.get("upkeep", 0)) \
		+ int(weapon.get("upkeep_modifier", 0)) \
		+ int(armour.get("upkeep_modifier", 0)) \
		+ int(skill.get("upkeep_cost", 0))
	for slot in entry.get("attachments", {}):
		var att := Data.attachment(str(entry["attachments"][slot]))
		materials += int(att.get("materials_cost", 0))
		upkeep += int(att.get("upkeep_cost", 0))
	var chips := UI.hbox(8)
	var chips_margin := MarginContainer.new()
	chips_margin.add_theme_constant_override("margin_left", 16)
	chips_margin.add_theme_constant_override("margin_bottom", 15)
	chips_margin.add_child(chips)
	chips.add_child(UI.chip_on("Cost %d Materials" % materials))
	chips.add_child(UI.chip("Upkeep %d Materials/turn" % upkeep))
	v.add_child(chips_margin)
	return panel

func _stat_bar(label_text: String, value: int, max_value: int, color: Color, display: String) -> Control:
	var row := UI.hbox(10)
	var l := UI.telemetry(label_text, 10, UI.MUTED)
	l.custom_minimum_size = Vector2(96, 0)
	row.add_child(l)
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = max_value
	bar.value = clampi(value, 0, max_value)
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 10)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color(UI.DEEP, 0.78)
	bs.border_color = UI.HAIRLINE
	bs.set_border_width_all(1)
	bar.add_theme_stylebox_override("background", bs)
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	bar.add_theme_stylebox_override("fill", fill)
	row.add_child(bar)
	var val := UI.label(display, 14, UI.BONE, UI.mono_font())
	val.custom_minimum_size = Vector2(64, 0)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(val)
	return row

func _equip_tile(category: String, row: Dictionary) -> Control:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var s := StyleBoxFlat.new()
	s.bg_color = Color(UI.DEEP, 0.46)
	s.border_color = Color(UI.HAIRLINE, 0.86)
	s.set_border_width_all(1)
	s.set_content_margin_all(9)
	p.add_theme_stylebox_override("panel", s)
	var v := UI.vbox(4)
	p.add_child(v)
	v.add_child(UI.subject_photo("res://assets/photos/" + str(row.get("image", "")),
		Vector2(0, 108)))
	v.add_child(UI.telemetry(category, 9, UI.MUTED))
	v.add_child(UI.wrap_label(str(row.get("name", "None")) if not row.is_empty() else "None", 12, UI.BONE))
	return p

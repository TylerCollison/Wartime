extends Screen
## Squad editor, mockup #screen-squads: header card with
## ← Back to Faction Editor, squad cards (emblem box, chips, cost bar,
## Hex Move / Requires, 24-emblem picker, unit rows with Edit Loadout /
## Remove, + Add Unit primary, Delete Squad secondary), create card.

const EMBLEMS := ["wolf", "falcon", "rat", "scorpion", "anvil", "fist",
	"shield", "bastion", "spearhead", "anchor", "gear", "bridge", "eye",
	"radar", "drone", "satellite", "chevrons", "compass", "mountain",
	"pine", "river", "storm", "flame", "wings"]

var _scroll: ScrollContainer

func _ready() -> void:
	bg()
	var f := faction()
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox(12)
	_scroll = UI.scroll(v)
	root.add_child(_scroll)
	var header := UI.panel()
	v.add_child(header)
	var head := UI.hbox(12)
	header.add_child(head)
	var t := UI.title("Squad Editor — " + str(f.get("name", "")), 27)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	var back := UI.button("← Back to Faction Editor")
	back.name = "BackButton"
	back.pressed.connect(func(): router.go_back("faction_editor", {"faction_id": f["id"]}))
	head.add_child(back)
	if f.get("squads", []).is_empty():
		var empty := UI.panel()
		empty.add_child(UI.title("No squads yet", 19))
		v.add_child(empty)
	for squad in f.get("squads", []):
		v.add_child(_squad_card(f, squad))
	v.add_child(_create_card(f))
	# Changes rebuild this screen; restore scroll so it never
	# snaps to the top (Tyler M2.3, same fix as Loadout M1.2).
	var restore := int(params.get("_scroll", 0))
	if restore > 0:
		_restore_scroll(restore)

func _restore_scroll(target: int) -> void:
	for i in 6:
		await get_tree().process_frame
		if not is_instance_valid(_scroll):
			return
		_scroll.scroll_vertical = target

func _rebuild() -> void:
	var p := params.duplicate()
	p["_scroll"] = _scroll.scroll_vertical if _scroll != null else 0
	goto("squads", p)

func _squad_totals(squad: Dictionary) -> Dictionary:
	var cost := 0
	var materials := 0
	var upkeep := 0
	var hex_move := 99
	var buildings := []
	for entry in squad.get("units", []):
		var unit := Data.unit(str(entry["unit_id"]))
		cost += int(unit.get("squad_cost", 0))
		# Full loadout cost incl. skill/attachments/armour/weapon
		# (Tyler M2.3: skill costs were missing here — base unit
		# cost only — while recruitment already charged them).
		materials += GameModel.unit_value(entry)
		upkeep += GameModel.unit_upkeep(entry)
		hex_move = mini(hex_move, int(unit.get("hex_move", 0)))
		var building := str(Data.building(str(unit.get("required_building", ""))).get("name", ""))
		if building != "" and building not in buildings:
			buildings.append(building)
	return {"cost": cost, "materials": materials, "upkeep": upkeep,
		"hex_move": hex_move if hex_move != 99 else 0, "buildings": buildings}

func _squad_card(f: Dictionary, squad: Dictionary) -> Control:
	var card := UI.panel()
	var s: StyleBoxFlat = card.get_theme_stylebox("panel").duplicate()
	s.border_width_left = 3
	s.border_color = UI.HAIRLINE
	card.add_theme_stylebox_override("panel", s)
	var v := UI.vbox(8)
	card.add_child(v)
	var totals := _squad_totals(squad)
	var head := UI.hbox(11)
	head.add_child(_emblem_box(str(squad.get("emblem", "wolf")), Vector2(58, 44)))
	# Squad name editable after creation (Tyler M2.3).
	var name_edit := UI.line_edit(str(squad["name"]))
	name_edit.name = "SquadNameEdit"
	name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sid := str(squad["id"])
	var apply_name := func():
		Store.rename_squad(f["id"], sid, name_edit.text)
		name_edit.text = str(Store.squad_by_id(f["id"], sid).get("name", ""))
	name_edit.text_submitted.connect(func(_t): apply_name.call())
	name_edit.focus_exited.connect(apply_name)
	head.add_child(name_edit)
	head.add_child(UI.chip_on("%d / 6 units" % squad.get("units", []).size()))
	head.add_child(UI.chip("Squad cost %d / 20" % totals["cost"]))
	head.add_child(UI.chip("Recruit in game: %d Materials · Upkeep %d/turn" % [
		totals["materials"], totals["upkeep"]]))
	v.add_child(head)
	v.add_child(_cost_bar(int(totals["cost"])))
	if not squad.get("units", []).is_empty():
		v.add_child(UI.muted_label("Squad Hex Move: %d" % totals["hex_move"], 13))
		v.add_child(UI.muted_label("Requires: " + " · ".join(totals["buildings"]), 13))
	v.add_child(_emblem_picker(f, squad))
	for i in squad.get("units", []).size():
		v.add_child(_unit_row(f, squad, i))
	var add := UI.button("+ Add Unit — Browse Unit Catalog →", true)
	add.pressed.connect(func(): goto("unit_catalog",
		{"faction_id": f["id"], "squad_id": squad["id"]}))
	v.add_child(add)
	var del := UI.warn_button("Delete Squad")
	del.name = "DeleteSquadButton"
	del.pressed.connect(func():
		confirm_dialog("Delete squad \"%s\"?" % str(squad["name"]), "",
			"Delete Squad", func():
				Store.delete_squad(f["id"], squad["id"])
				_rebuild(), true))
	v.add_child(del)
	return card

func _cost_bar(cost: int) -> Control:
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 20
	bar.value = cost
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(bar.custom_minimum_size.x, 9)
	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(UI.DEEP, 0.78)
	bg_style.border_color = UI.HAIRLINE
	bg_style.set_border_width_all(1)
	bar.add_theme_stylebox_override("background", bg_style)
	var fill := StyleBoxFlat.new()
	fill.bg_color = UI.AMBER if cost >= 18 else UI.BRASS
	bar.add_theme_stylebox_override("fill", fill)
	return bar

func _emblem_box(emblem: String, size: Vector2) -> Control:
	var p := PanelContainer.new()
	p.custom_minimum_size = size
	var s := StyleBoxFlat.new()
	s.bg_color = Color(UI.DEEP, 0.66)
	s.border_color = Color(UI.BRASS, 0.55)
	s.set_border_width_all(1)
	s.set_content_margin_all(4)
	p.add_theme_stylebox_override("panel", s)
	p.add_child(UI.emblem("res://assets/emblems/%s.svg" % emblem))
	return p

func _emblem_picker(f: Dictionary, squad: Dictionary) -> Control:
	var v := UI.vbox(6)
	var head := UI.hbox(8)
	head.add_child(UI.muted_label("Squad symbol:", 13))
	head.add_child(UI.telemetry(str(squad.get("emblem", "")).to_upper(), 11, UI.BRASS))
	v.add_child(head)
	var grid := GridContainer.new()
	grid.columns = 12
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	v.add_child(grid)
	for emblem in EMBLEMS:
		var b := UI.button("")
		b.custom_minimum_size = Vector2(52, 44)
		if emblem == str(squad.get("emblem", "")):
			b.set("selected", true)
		var tex := UI.emblem("res://assets/emblems/%s.svg" % emblem)
		tex.set_anchors_preset(Control.PRESET_FULL_RECT)
		tex.offset_left = 6
		tex.offset_right = -6
		tex.offset_top = 5
		tex.offset_bottom = -5
		b.add_child(tex)
		var chosen: String = emblem
		b.pressed.connect(func():
			squad["emblem"] = chosen
			Store.save_state()
			_rebuild())
		grid.add_child(b)
	return v

func _unit_row(f: Dictionary, squad: Dictionary, index: int) -> Control:
	var entry: Dictionary = squad["units"][index]
	var unit := Data.unit(str(entry["unit_id"]))
	var panel := UI.panel()
	var s: StyleBoxFlat = panel.get_theme_stylebox("panel").duplicate()
	s.bg_color = Color(UI.DEEP, 0.46)
	s.content_margin_left = 11
	s.content_margin_right = 11
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", s)
	var row := UI.hbox(12)
	panel.add_child(row)
	row.add_child(UI.subject_photo("res://assets/photos/" + str(unit.get("image", "")),
		Vector2(84, 56)))
	var info := UI.vbox(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(UI.label(str(unit["name"]).to_upper(), 19, UI.BONE, UI.display_font()))
	var building := str(Data.building(str(unit.get("required_building", ""))).get("name", ""))
	info.add_child(UI.wrap_label("Squad cost %d · %d Materials · Hex Move %d · Battle Move %d · Needs: %s · Loadout: %s" % [
		int(unit.get("squad_cost", 0)), GameModel.unit_value(entry),
		int(unit.get("hex_move", 0)), int(unit.get("battle_move", 0)), building,
		_loadout_text(entry)], 12, UI.MUTED))
	row.add_child(info)
	var edit := UI.button("Edit Loadout →", true)
	edit.custom_minimum_size = Vector2(edit.custom_minimum_size.x, 42)
	edit.pressed.connect(func(): goto("loadouts", {
		"faction_id": f["id"], "squad_id": squad["id"], "unit_index": index}))
	row.add_child(edit)
	var remove := UI.button("Remove")
	remove.custom_minimum_size = Vector2(remove.custom_minimum_size.x, 42)
	remove.pressed.connect(func():
		Store.remove_unit_from_squad(f["id"], squad["id"], index)
		_rebuild())
	row.add_child(remove)
	return panel

func _loadout_text(entry: Dictionary) -> String:
	var parts := []
	parts.append(str(Data.weapon(GameModel.default_weapon_id(entry)).get("name", "")))
	parts.append(str(Data.armour_def(GameModel.default_armour_id(entry)).get("name", "")))
	for slot in entry.get("attachments", {}):
		var att_id := str(entry["attachments"][slot])
		if att_id != "" and att_id != "none":
			parts.append(str(Data.attachment(att_id).get("name", att_id)))
	if str(entry.get("skill_id", "")) != "":
		parts.append(str(Data.skill(str(entry["skill_id"])).get("name", entry["skill_id"])))
	return " · ".join(parts)

func _create_card(f: Dictionary) -> Control:
	var card := UI.panel()
	var s: StyleBoxFlat = card.get_theme_stylebox("panel").duplicate()
	s.border_color = Color(UI.BRASS, 0.72)
	s.border_width_left = 3
	card.add_theme_stylebox_override("panel", s)
	var v := UI.vbox(8)
	card.add_child(v)
	v.add_child(UI.title("Create New Squad", 27))
	var row := UI.hbox(8)
	var field := UI.vbox(6)
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field.add_child(UI.telemetry("SQUAD NAME", 10, UI.MUTED))
	var name_edit := UI.line_edit("New Squad")
	field.add_child(name_edit)
	row.add_child(field)
	var create := UI.button("+ Create Squad", true)
	create.pressed.connect(func():
		var name_text := name_edit.text.strip_edges()
		var emblem: String = EMBLEMS[f.get("squads", []).size() % EMBLEMS.size()]
		Store.create_squad(f["id"],
			name_text if name_text != "" else "Untitled Squad", emblem)
		_rebuild())
	row.add_child(create)
	v.add_child(row)
	return card

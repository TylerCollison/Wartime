extends Screen
## Unit details, mockup #screen-unitdetail: single card, eyebrow + name +
## status sub, ← Back to Unit Catalog / Squad Editor, photo + caption +
## Description left, stat grid + weapons/attachments/skills rows right,
## Add to Squad brass box with mockup error messages.

func _ready() -> void:
	bg()
	var f := faction()
	var squad := Store.squad_by_id(f["id"], str(params.get("squad_id", "")))
	var unit := Data.unit(str(params.get("unit_id", "")))
	var root := UI.screen_root()
	add_child(root)
	var card := UI.panel()
	root.add_child(UI.scroll(card))
	var v := UI.vbox(10)
	card.add_child(v)
	var head := UI.hbox(12)
	var title_box := UI.vbox(2)
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_child(UI.telemetry("UNIT DETAILS", 11, UI.MUTED))
	title_box.add_child(UI.title(str(unit.get("name", "")), 27))
	title_box.add_child(UI.muted_label(_status_line(f, unit), 13))
	head.add_child(title_box)
	var back := UI.button("← Back to Unit Catalog")
	back.name = "BackButton"
	back.pressed.connect(func(): router.go_back("unit_catalog",
		{"faction_id": f["id"], "squad_id": squad["id"]}))
	head.add_child(back)
	var squads_btn := UI.button("Squad Editor")
	squads_btn.pressed.connect(func(): goto("squads", {"faction_id": f["id"]}))
	head.add_child(squads_btn)
	v.add_child(head)
	# Add to Squad at the top (Tyler M2.3).
	v.add_child(_add_box(f, squad, unit))
	var mid := UI.hbox(14)
	v.add_child(mid)
	var left := UI.vbox(8)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.15
	mid.add_child(left)
	left.add_child(UI.photo_frame("res://assets/photos/" + str(unit.get("image", "")),
		Vector2(0, 252), str(unit.get("name", "")),
		str(unit.get("category", "")).to_upper()))
	left.add_child(UI.title("Description", 19))
	left.add_child(UI.wrap_label(str(unit.get("description", "")), 14, UI.BONE))
	var right := UI.vbox(8)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 0.95
	mid.add_child(right)
	right.add_child(UI.title("All unit stats", 19))
	right.add_child(_stat_grid(unit))
	right.add_child(UI.title("Weapons this unit can carry", 19))
	for weapon_id in unit.get("weapon_options", []):
		var weapon := Data.weapon(str(weapon_id))
		right.add_child(_option_row(weapon, "%s%s · %s" % [
			str(weapon.get("effect_text", "")),
			_cost_text(int(weapon.get("materials_modifier", 0)),
				int(weapon.get("upkeep_modifier", 0))),
			_gate_text(f, weapon, "weapon")]))
	right.add_child(UI.title("Attachment types available to this unit", 19))
	for slot in unit.get("attachment_types", []):
		right.add_child(UI.label(_slot_label(str(slot)), 14, UI.BONE, UI.text_medium_font()))
		for att in Data.attachments:
			if str(slot) in att.get("slots", []) \
					and str(unit.get("id", "")) in att.get("units", []):
				right.add_child(_option_row(att, "%s%s · %s" % [
					str(att.get("conditional_effect_text", "")),
					_cost_text(int(att.get("materials_cost", 0)),
						int(att.get("upkeep_cost", 0))),
					_gate_text(f, att, "attachment")]))
	right.add_child(UI.title("Armour options", 19))
	for armour_id in unit.get("armour_options", []):
		var armour := Data.armour_def(str(armour_id))
		right.add_child(_option_row(armour, "%s · %s" % [
			str(armour.get("effect_text", "")),
			_gate_text(f, armour, "armour")]))
	right.add_child(UI.title("Skills this unit can take", 19))
	for skill_id in unit.get("skill_options", []):
		var skill := Data.skill(str(skill_id))
		var row := UI.hbox(11)
		row.add_child(UI.subject_photo("res://assets/photos/" + str(skill.get("image", "")),
			Vector2(63, 42)))
		var info := UI.vbox(2)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(UI.label(str(skill.get("name", "")), 14, UI.BONE, UI.text_medium_font()))
		info.add_child(UI.wrap_label("%s%s" % [str(skill.get("effect_text", "")),
			_cost_text(int(skill.get("materials_cost", 0)),
				int(skill.get("upkeep_cost", 0)))], 13, UI.MUTED))
		row.add_child(info)
		right.add_child(row)

func _status_line(f: Dictionary, unit: Dictionary) -> String:
	var category := str(unit.get("category", "")).capitalize()
	var gate := str(unit.get("tech_gate", ""))
	if gate == "":
		return "%s · Researched — this faction can add it to a squad · Starting unit — no tech required" % category
	var tech := Data.tech(gate)
	if gate in f.get("owned_techs", []):
		return "%s · Researched — this faction can add it to a squad · Requires tech: %s (%d Gold) — owned" % [
			category, tech.get("name", gate), int(tech.get("gold_cost", 0))]
	return "%s · Not researched yet — view only · Requires tech: %s (%d Gold) — not owned yet" % [
		category, tech.get("name", gate), int(tech.get("gold_cost", 0))]

func _gate_text(f: Dictionary, row: Dictionary, kind: String) -> String:
	var gate := str(row.get("tech_gate", ""))
	if gate == "":
		return "Starting %s — no tech required" % kind if kind == "weapon" else "No tech required"
	var tech := Data.tech(gate)
	if gate in f.get("owned_techs", []):
		return "Unlocked — %s owned" % tech.get("name", gate)
	return "Locked — buy %s (%d Gold) on the Technology screen" % [
		tech.get("name", gate), int(tech.get("gold_cost", 0))]

func _slot_label(slot: String) -> String:
	return {"atsight": "Sight", "warhead": "Warhead",
		"mfire": "Fire Control", "ammo": "Ammunition",
		"voptic": "Vehicle Optics", "firecontrol": "Fire Control",
		"defensive": "Defensive System"}.get(slot,
		slot.replace("_", " ").capitalize())

func _option_row(row: Dictionary, gate_text: String) -> Control:
	var h := UI.hbox(11)
	h.add_child(UI.subject_photo("res://assets/photos/" + str(row.get("image", "")),
		Vector2(63, 42)))
	var label := UI.wrap_label("%s · %s" % [row.get("name", ""), gate_text], 13, UI.BONE)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(label)
	return h

func _cost_text(materials: int, upkeep: int) -> String:
	var text := ""
	if materials != 0:
		text += " · %+d Materials" % materials
	if upkeep != 0:
		text += " · %+d upkeep" % upkeep
	return text

func _stat_grid(unit: Dictionary) -> Control:
	var default_entry := GameModel.default_entry(str(unit.get("id", "")))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	var building := str(Data.building(str(unit.get("required_building", ""))).get("name", ""))
	var cells := [
		["HEX MOVE", str(int(unit.get("hex_move", 0))), "Strategic — hex grid only · squad uses the lowest"],
		["BATTLE MOVE", str(int(unit.get("battle_move", 0))), "Tactical — squad battles only · separate stat"],
		["REQUIRED BUILDING", building, "Must control it in a game to recruit"],
		["HIT POINTS", str(GameModel.unit_max_hp(default_entry)), "Default loadout"],
		["SQUAD COST", str(int(unit.get("squad_cost", 0))), "Of 20 per squad"],
		["MATERIALS COST", str(GameModel.unit_value(default_entry)), "Default loadout, toward squad recruit total"],
		["UPKEEP", "%d / turn" % GameModel.unit_upkeep(default_entry), "Default loadout, Materials in a game"],
		["CATEGORY", str(unit.get("category", "")).capitalize(), "Armour options; attachments are set per unit"],
	]
	var transport: Dictionary = unit.get("transport", {})
	if transport.get("is_transport", false):
		cells.append(["TRANSPORT", "Carries %d" % int(transport.get("transport_capacity", 0)), "Infantry units"])
	if int(unit.get("inherent_accuracy_modifier", 0)) != 0:
		cells.append(["INHERENT ACCURACY", "+%d%%" % int(unit["inherent_accuracy_modifier"]), "All weapons"])
	if str(unit.get("category", "")) == "aircraft":
		cells.append(["CAPTURE", "No", "Cannot capture or hold hexes"])
	for cell in cells:
		var p := PanelContainer.new()
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var s := StyleBoxFlat.new()
		s.bg_color = Color(UI.DEEP, 0.52)
		s.border_color = Color(UI.HAIRLINE, 0.82)
		s.set_border_width_all(1)
		s.border_width_top = 2
		s.content_margin_left = 11
		s.content_margin_right = 11
		s.content_margin_top = 10
		s.content_margin_bottom = 10
		p.add_theme_stylebox_override("panel", s)
		var cv := UI.vbox(2)
		p.add_child(cv)
		cv.add_child(UI.telemetry(cell[0], 9, UI.MUTED))
		cv.add_child(UI.label(cell[1], 17, UI.BONE, UI.mono_font()))
		cv.add_child(UI.muted_label(cell[2], 12))
		grid.add_child(p)
	return grid

func _add_box(f: Dictionary, squad: Dictionary, unit: Dictionary) -> Control:
	var box := UI.panel()
	var s: StyleBoxFlat = box.get_theme_stylebox("panel").duplicate()
	s.border_color = Color(UI.BRASS, 0.58)
	s.border_width_left = 3
	box.add_theme_stylebox_override("panel", s)
	var v := UI.vbox(8)
	box.add_child(v)
	var row := UI.hbox(9)
	var add := UI.button("Add to Squad \"%s\"" % str(squad.get("name", "")), true)
	add.name = "AddToSquadButton"
	var msg := UI.muted_label("", 13)
	msg.name = "AddToSquadMessage"
	var added := [false]  # one successful add per visit; no duplicates
	add.pressed.connect(func():
		if added[0]:
			return
		var gate := str(unit.get("tech_gate", ""))
		if gate != "" and gate not in f.get("owned_techs", []):
			msg.text = "✗ Not researched yet — buy %s (%d Gold) on the Technology screen (via the Faction Editor) before this unit can be added. You can still view its details here." % [
				Data.tech(gate).get("name", gate), int(Data.tech(gate).get("gold_cost", 0))]
			return
		if squad.get("units", []).size() >= 6:
			msg.text = "✗ \"%s\" already has 6 units — the maximum per squad." % squad["name"]
			return
		var cost := int(unit.get("squad_cost", 0))
		for entry in squad.get("units", []):
			cost += int(Data.unit(str(entry["unit_id"])).get("squad_cost", 0))
		if cost > 20:
			msg.text = "✗ Adding %s would take \"%s\" to %d / 20 — over the cap." % [
				unit["name"], squad["name"], cost]
			return
		added[0] = true
		add.disabled = true
		Store.add_unit_to_squad(f["id"], squad["id"], unit["id"])
		# Close the selection flow (Catalog + Details) and land back
		# on the Squad Editor showing the new unit. Plain goto() here
		# was silently blocked by the "Squads only from Faction
		# Editor" forward rule — Tyler's silent-duplicate report.
		router.return_to("squads", {"faction_id": f["id"]}))
	row.add_child(add)
	v.add_child(row)
	v.add_child(msg)
	return box

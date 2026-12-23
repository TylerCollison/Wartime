extends Screen
## Loadouts: per-squad-unit weapon/armour/skill/attachments with
## Resulting Unit totals. Only from a Squad Editor unit (router-enforced).
## M0: selection persists to the unit instance; combat math is M2.

func _ready() -> void:
	bg()
	var f := faction()
	var squad: Dictionary = {}
	var inst: Dictionary = {}
	var si := int(params.get("squad_index", -1))
	var ui := int(params.get("unit_index", -1))
	if si >= 0 and si < f.get("squads", []).size():
		squad = f["squads"][si]
		if ui >= 0 and ui < squad.get("units", []).size():
			inst = squad["units"][ui]
	var unit := Data.unit(str(inst.get("unit_id", "")))
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox()
	root.add_child(v)
	v.add_child(header("Loadout — " + str(unit.get("name", "")), "squads",
		{"faction_id": f.get("id", "")}))

	var mid := UI.hbox(24)
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(mid)

	var left := UI.vbox()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(left)
	var scroll_v := UI.vbox()
	left.add_child(UI.scroll(scroll_v))

	scroll_v.add_child(UI.telemetry("WEAPON", 15, UI.BRASS))
	for wid in unit.get("weapons", []):
		scroll_v.add_child(_option(f, inst, "weapon_id", str(wid)))
	if not unit.get("armour_options", []).is_empty():
		scroll_v.add_child(UI.telemetry("ARMOUR", 15, UI.BRASS))
		for aid in unit.get("armour_options", []):
			scroll_v.add_child(_option(f, inst, "armour_id", str(aid)))
	scroll_v.add_child(UI.telemetry("SKILL", 15, UI.BRASS))
	for sid in unit.get("skills", []):
		scroll_v.add_child(_option(f, inst, "skill_id", str(sid)))
	var slots := {}
	for a in Data.attachments:
		if str(unit.get("id", "")) in a.get("units", []):
			var slot := str(a.get("slot", a.get("type", "")))
			if not slots.has(slot):
				slots[slot] = []
			slots[slot].append(a)
	for slot in slots:
		scroll_v.add_child(UI.telemetry(slot.to_upper(), 15, UI.BRASS))
		for a in slots[slot]:
			scroll_v.add_child(_attachment_option(f, inst, slot, a))

	var right := UI.panel()
	right.custom_minimum_size = Vector2(400, 0)
	mid.add_child(right)
	var rv := UI.vbox()
	right.add_child(rv)
	rv.add_child(UI.telemetry("RESULTING UNIT", 15, UI.BRASS))
	var img := str(unit.get("image", ""))
	rv.add_child(UI.photo("res://assets/photos/" + img.get_file() if img != "" else "",
		Vector2(0, 220)))
	rv.add_child(UI.title(str(unit.get("name", "")), 32))
	rv.add_child(UI.label("HP %s · Hex Move %s · Battle Move %s" % [
		int(unit.get("hp", 0)), int(unit.get("hex_move", 0)), int(unit.get("battle_move", 0))], 20))
	rv.add_child(UI.label("Weapon: " + Data.weapon(str(inst.get("weapon_id", ""))).get("name", ""), 20))
	if str(inst.get("armour_id", "")) != "":
		rv.add_child(UI.label("Armour: " + Data.armour_def(str(inst["armour_id"])).get("name", ""), 20))
	if str(inst.get("skill_id", "")) != "":
		rv.add_child(UI.label("Skill: " + Data.skill(str(inst["skill_id"])).get("name", ""), 20))
	for slot in inst.get("attachments", {}):
		rv.add_child(UI.label("%s: %s" % [slot, Data.attachment(str(inst["attachments"][slot])).get("name", "")], 20))
	rv.add_child(UI.telemetry("%s MATERIALS  ·  UPKEEP %s" % [
		int(unit.get("materials_cost", 0)), int(unit.get("upkeep", 0))], 15))

func _option(f: Dictionary, inst: Dictionary, key: String, id: String) -> Control:
	var def := Data.weapon(id)
	if def.is_empty():
		def = Data.armour_def(id)
	if def.is_empty():
		def = Data.skill(id)
	var gate := str(def.get("tech_gate", ""))
	var locked: bool = gate != "" and gate not in f.get("owned_techs", [])
	var selected: bool = str(inst.get(key, "")) == id
	var text := str(def.get("name", id))
	var effect := str(def.get("effect", def.get("effect_text", "")))
	if effect != "":
		text += " — " + effect
	if locked:
		text += "  ·  Requires %s — %d Gold" % [
			str(Data.tech(gate).get("name", gate)),
			int(Data.tech(gate).get("gold_cost", 0))]
	var b := UI.button(text, selected)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.clip_text = false
	b.disabled = locked
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.pressed.connect(func():
		inst[key] = id
		Store.save_state()
		goto("loadouts", params))
	return b

func _attachment_option(f: Dictionary, inst: Dictionary, slot: String, a: Dictionary) -> Control:
	var gate := str(a.get("tech_gate", ""))
	var locked: bool = gate != "" and gate not in f.get("owned_techs", [])
	var selected: bool = str(inst.get("attachments", {}).get(slot, "")) == str(a["id"])
	var text := "%s — %s" % [a.get("name", a["id"]), a.get("effect", a.get("effect_text", ""))]
	if locked:
		text += "  ·  Requires %s — %d Gold" % [
			str(Data.tech(gate).get("name", gate)),
			int(Data.tech(gate).get("gold_cost", 0))]
	var b := UI.button(text, selected)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.clip_text = false
	b.disabled = locked
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.pressed.connect(func():
		if not inst.has("attachments"):
			inst["attachments"] = {}
		inst["attachments"][slot] = a["id"]
		Store.save_state()
		goto("loadouts", params))
	return b

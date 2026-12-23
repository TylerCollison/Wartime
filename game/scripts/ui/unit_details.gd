extends Screen
## Unit Details: photo, real-world description, all stats, weapons,
## attachment options with actual effects, skills with numeric effects,
## Add to Squad (researched-only, 6-unit limit, cost cap 20 draft).

func _ready() -> void:
	bg()
	var unit := Data.unit(str(params.get("unit_id", "")))
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox()
	root.add_child(v)
	var back_params := params.duplicate()
	back_params.erase("unit_id")
	v.add_child(header(str(unit.get("name", "Unit")), "unit_catalog", back_params))

	var mid := UI.hbox(24)
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(mid)

	var left := UI.vbox()
	left.custom_minimum_size = Vector2(460, 0)
	mid.add_child(left)
	var img := str(unit.get("image", ""))
	left.add_child(UI.photo("res://assets/photos/" + img.get_file() if img != "" else "",
		Vector2(0, 300)))
	left.add_child(UI.wrap_label(str(unit.get("description", "")), 19, UI.MUTED))
	var add := UI.button("Add to Squad", true)
	var reason := _add_block_reason(unit)
	add.disabled = reason != ""
	if reason != "":
		left.add_child(UI.chip(reason, UI.RED))
	add.pressed.connect(func(): _add_to_squad(unit))
	left.add_child(add)

	var right := UI.vbox()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(right)
	var scroll_v := UI.vbox()
	right.add_child(UI.scroll(scroll_v))
	scroll_v.add_child(UI.telemetry("STATS", 15, UI.BRASS))
	scroll_v.add_child(UI.label("HP %s · Hex Move %s · Battle Move %s · Squad Cost %s · %s Materials · Upkeep %s" % [
		int(unit.get("hp", 0)), int(unit.get("hex_move", 0)), int(unit.get("battle_move", 0)),
		int(unit.get("squad_cost", 0)), int(unit.get("materials_cost", 0)), int(unit.get("upkeep", 0))], 20))
	if str(unit.get("required_building", "")) != "":
		scroll_v.add_child(UI.label("Requires: " + Data.building(str(unit["required_building"])).get("name", unit["required_building"]), 20))

	scroll_v.add_child(UI.telemetry("WEAPONS", 15, UI.BRASS))
	for wid in unit.get("weapons", []):
		var w := Data.weapon(str(wid))
		if w.is_empty():
			continue
		scroll_v.add_child(UI.label("%s — DMG %s/%s/%s · RNG %s · ACC %s" % [
			w.get("name", wid), _dmg(w, "infantry"), _dmg(w, "armour"), _dmg(w, "air"),
			int(w.get("range", 0)), _acc(w)], 19))

	scroll_v.add_child(UI.telemetry("ATTACHMENTS", 15, UI.BRASS))
	for aid in _attachment_ids(unit):
		var a := Data.attachment(aid)
		if a.is_empty():
			continue
		scroll_v.add_child(UI.wrap_label("%s (%s) — %s" % [
			a.get("name", aid), a.get("slot", a.get("type", "")),
			a.get("effect", a.get("effect_text", ""))], 18, UI.MUTED))

	scroll_v.add_child(UI.telemetry("SKILLS", 15, UI.BRASS))
	for sid in unit.get("skills", []):
		var s := Data.skill(str(sid))
		if s.is_empty():
			continue
		scroll_v.add_child(UI.wrap_label("%s — %s" % [
			s.get("name", sid), s.get("effect", s.get("effect_text", ""))], 18, UI.MUTED))

func _dmg(w: Dictionary, kind: String) -> String:
	var d = w.get("damage", {})
	if d is Dictionary:
		var val = d.get(kind)
		return "—" if val == null else str(int(val))
	return "—"

func _acc(w: Dictionary) -> String:
	var a = w.get("accuracy", {})
	if a is Dictionary:
		var parts := []
		for k in a:
			if a[k] != null:
				parts.append("%s %d%%" % [k, int(a[k])])
		return ", ".join(parts)
	return str(a) + "%"

func _attachment_ids(unit: Dictionary) -> Array:
	var out := []
	for a in Data.attachments:
		if str(unit.get("id", "")) in a.get("units", []):
			out.append(a["id"])
	for aid in unit.get("attachments", []):
		if str(aid) not in out:
			out.append(str(aid))
	return out

func _add_block_reason(unit: Dictionary) -> String:
	var f := faction()
	var gate := str(unit.get("tech_gate", ""))
	if gate != "" and gate not in f.get("owned_techs", []):
		return "Requires " + str(Data.tech(gate).get("name", gate))
	var idx := int(params.get("squad_index", -1))
	if idx < 0 or idx >= f.get("squads", []).size():
		return "No squad selected"
	var squad: Dictionary = f["squads"][idx]
	if squad.get("units", []).size() >= 6:
		return "Squad full (6 units)"
	var cost := int(unit.get("squad_cost", 0))
	for u in squad.get("units", []):
		cost += int(Data.by_id(str(u.get("unit_id", ""))).get("squad_cost", 0))
	if cost > 20:
		return "Squad cost cap exceeded"
	return ""

func _add_to_squad(unit: Dictionary) -> void:
	var f := faction()
	var squad: Dictionary = f["squads"][int(params["squad_index"])]
	var weapons: Array = unit.get("weapons", [])
	squad["units"].append({
		"unit_id": unit["id"],
		"weapon_id": str(weapons[0]) if not weapons.is_empty() else "",
		"armour_id": "", "skill_id": "", "attachments": {},
	})
	Store.save_state()
	goto("squads", {"faction_id": f["id"]})

extends Screen
## Squads / Squad Editor: unlimited squads, up to 6 units, squad-cost cap
## 20 (draft). Unit Catalog opens from Add; Loadouts from a squad unit.

const MAX_UNITS := 6
const COST_CAP := 20

func _ready() -> void:
	bg()
	var f := faction()
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox()
	root.add_child(v)
	v.add_child(header("Squads — " + str(f.get("name", "")), "faction_editor",
		{"faction_id": f.get("id", "")}))
	var list := UI.vbox()
	v.add_child(UI.scroll(list))
	if f.get("squads", []).is_empty():
		list.add_child(UI.label("No squads yet.", 22, UI.MUTED))
	for i in f.get("squads", []).size():
		list.add_child(_squad_card(f, i))
	var create := UI.button("Create Squad", true)
	create.pressed.connect(func():
		text_dialog("Create Squad", [{"key": "name", "label": "Squad name"}], "Create Squad",
			func(values):
				if str(values["name"]) != "":
					f["squads"].append({"id": Store.new_uuid(), "name": str(values["name"]),
						"emblem": "wolf", "units": []})
					Store.save_state()
					goto("squads", params)))
	v.add_child(create)

func _squad_card(f: Dictionary, index: int) -> Control:
	var squad: Dictionary = f["squads"][index]
	var panel := UI.panel()
	var v := UI.vbox(10)
	panel.add_child(v)
	var head := UI.hbox(14)
	var emblem_path := "res://assets/emblems/%s.svg" % str(squad.get("emblem", "wolf"))
	head.add_child(UI.photo(emblem_path, Vector2(48, 48)))
	var title_l := UI.title(str(squad["name"]), 32)
	title_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title_l)
	var cost := 0
	var materials := 0
	for u in squad.get("units", []):
		var def := Data.by_id(str(u.get("unit_id", "")))
		cost += int(def.get("squad_cost", 0))
		materials += int(def.get("materials_cost", 0))
	head.add_child(UI.chip("COST %d/%d" % [cost, COST_CAP],
		UI.RED if cost > COST_CAP else UI.BRASS))
	head.add_child(UI.chip("%d MATERIALS" % materials, UI.MUTED))
	var del := UI.button("Delete")
	del.custom_minimum_size = Vector2(120, 48)
	del.pressed.connect(func():
		f["squads"].remove_at(index)
		Store.save_state()
		goto("squads", params))
	head.add_child(del)
	v.add_child(head)

	for ui in squad.get("units", []).size():
		var inst: Dictionary = squad["units"][ui]
		var def := Data.by_id(str(inst.get("unit_id", "")))
		var row := UI.hbox(12)
		row.add_child(UI.photo(_image_path(def), Vector2(72, 48)))
		var name_l := UI.label(str(def.get("name", inst.get("unit_id", ""))), 21)
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_l)
		row.add_child(UI.telemetry("COST %d" % int(def.get("squad_cost", 0))))
		var loadout := UI.button("Loadout")
		loadout.custom_minimum_size = Vector2(150, 48)
		loadout.pressed.connect(func(): goto("loadouts",
			{"faction_id": f["id"], "squad_index": index, "unit_index": ui}))
		row.add_child(loadout)
		var remove := UI.button("Remove")
		remove.custom_minimum_size = Vector2(130, 48)
		remove.pressed.connect(func():
			squad["units"].remove_at(ui)
			Store.save_state()
			goto("squads", params))
		row.add_child(remove)
		v.add_child(row)

	var add := UI.button("+ Add Unit — Browse Unit Catalog",
		squad.get("units", []).size() < MAX_UNITS)
	add.disabled = squad.get("units", []).size() >= MAX_UNITS
	add.pressed.connect(func(): goto("unit_catalog",
		{"faction_id": f["id"], "squad_index": index}))
	v.add_child(add)
	return panel

static func _image_path(def: Dictionary) -> String:
	var img := str(def.get("image", ""))
	if img == "":
		return ""
	if img.begins_with("res://"):
		return img
	return "res://assets/photos/" + img.get_file()

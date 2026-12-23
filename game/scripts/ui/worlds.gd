extends Screen
## World list + Create New World + Receive World (list-screen button).

func _ready() -> void:
	bg()
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox()
	root.add_child(v)
	v.add_child(header("Worlds", "main_menu"))

	var list := UI.vbox()
	v.add_child(UI.scroll(list))
	if Store.worlds.is_empty():
		list.add_child(UI.label("No worlds on this device.", 22, UI.MUTED))
	for w in Store.worlds:
		list.add_child(_world_card(w))

	var row := UI.hbox()
	var create := UI.button("Create New World", true)
	create.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	create.pressed.connect(func():
		text_dialog("Create New World", [{"key": "name", "label": "World name"}], "Create World",
			func(values):
				if str(values["name"]) != "":
					var w := Store.create_world(str(values["name"]))
					goto("world", {"world_id": w["id"]})))
	row.add_child(create)
	var receive := UI.button("Receive World From Local Network")
	receive.disabled = true  # LAN transfer is M4
	receive.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(receive)
	v.add_child(row)

func _world_card(w: Dictionary) -> Control:
	var panel := UI.panel()
	var h := UI.hbox(20)
	panel.add_child(h)
	var info := UI.vbox(6)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(UI.title(str(w["name"]), 34))
	var held: int = w.get("region_owners", {}).size()
	info.add_child(UI.telemetry("%d FACTIONS  ·  %d REGIONS HELD" % [w["faction_ids"].size(), held]))
	h.add_child(info)
	var open_btn := UI.button("Open", true)
	open_btn.custom_minimum_size = Vector2(160, 52)
	open_btn.pressed.connect(func(): goto("world", {"world_id": w["id"]}))
	h.add_child(open_btn)
	var del := UI.button("Delete")
	del.custom_minimum_size = Vector2(140, 52)
	del.pressed.connect(func():
		confirm_dialog("Delete World", "Delete %s?" % w["name"], "Delete",
			func():
				Store.delete_world(w["id"])
				goto("worlds")))
	h.add_child(del)
	return panel

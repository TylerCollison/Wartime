extends Screen
## Faction list: flag/name/motto cards, Create + Receive on this screen.

func _ready() -> void:
	bg()
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox()
	root.add_child(v)
	v.add_child(header("Factions", "main_menu"))

	var list := UI.vbox()
	v.add_child(UI.scroll(list))
	if Store.factions.is_empty():
		list.add_child(UI.label("No factions on this device.", 22, UI.MUTED))
	for f in Store.factions:
		list.add_child(_faction_card(f))

	var row := UI.hbox()
	var create := UI.button("Create New Faction", true)
	create.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	create.pressed.connect(func():
		text_dialog("Create New Faction",
			[{"key": "name", "label": "Faction name"}, {"key": "motto", "label": "Motto"}],
			"Create Faction",
			func(values):
				if str(values["name"]) != "":
					var f := Store.create_faction(str(values["name"]), str(values["motto"]))
					# Editor is reachable only via this list; creation lands
					# back on the list with the new faction present.
					goto("factions")))
	row.add_child(create)
	var receive := UI.button("Receive Faction From Local Network")
	receive.disabled = true  # LAN transfer is M4
	receive.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(receive)
	v.add_child(row)

func _faction_card(f: Dictionary) -> Control:
	var panel := UI.panel()
	var h := UI.hbox(20)
	panel.add_child(h)
	h.add_child(UI.flag(f.get("flag_colors", []), Vector2(84, 56)))
	var info := UI.vbox(4)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(UI.title(str(f["name"]), 34))
	info.add_child(UI.label(str(f.get("motto", "")), 19, UI.MUTED))
	h.add_child(info)
	var edit := UI.button("Edit", true)
	edit.custom_minimum_size = Vector2(140, 52)
	edit.pressed.connect(func(): goto("faction_editor", {"faction_id": f["id"]}))
	h.add_child(edit)
	return panel

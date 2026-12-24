extends Screen
## Worlds list, mockup #screen-worlds: theatre-map backdrop, header
## "Your Persistent Worlds" + Receive (secondary) / + Create (primary),
## inline create panel, world cards (map banner, chips, name, meta,
## footer), ← Main Menu bottom-left. Fresh install: empty state.

var _create_panel: PanelContainer
var _name_edit: LineEdit

func _ready() -> void:
	bg("res://assets/theatre-map.png")
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox(14)
	root.add_child(v)
	var head := UI.hbox(12)
	var title_l := UI.title("Your Persistent Worlds", 34)
	title_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title_l)
	var receive := UI.button("Receive World From Local Network")
	receive.disabled = true  # LAN transfer is M4
	head.add_child(receive)
	var create := UI.button("+ Create New World", true)
	create.pressed.connect(func():
		_create_panel.visible = true
		_name_edit.grab_focus())
	head.add_child(create)
	v.add_child(head)
	v.add_child(UI.hairline())
	_create_panel = _make_create_panel()
	_create_panel.visible = false
	v.add_child(_create_panel)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	v.add_child(UI.scroll(grid))
	if Store.worlds.is_empty():
		grid.add_child(_empty_card())
	for w in Store.worlds:
		grid.add_child(_world_card(w))
	var bottom := UI.hbox()
	var back := UI.button("← Main Menu")
	back.name = "BackButton"
	back.pressed.connect(func(): router.go_back("main_menu"))
	bottom.add_child(back)
	v.add_child(bottom)

func _empty_card() -> Control:
	var panel := UI.panel()
	panel.custom_minimum_size = Vector2(300, 180)
	var v := UI.vbox(8)
	panel.add_child(v)
	v.add_child(UI.title("No worlds yet", 27))
	v.add_child(UI.muted_label("Create a world, or receive one from another device.", 13))
	return panel

func _make_create_panel() -> PanelContainer:
	var panel := UI.panel()
	var s: StyleBoxFlat = panel.get_theme_stylebox("panel").duplicate()
	s.border_color = Color(UI.BRASS, 0.72)
	s.border_width_left = 3
	panel.add_theme_stylebox_override("panel", s)
	var v := UI.vbox(8)
	panel.add_child(v)
	v.add_child(UI.title("Create New World", 27))
	v.add_child(UI.telemetry("WORLD NAME", 10, UI.MUTED))
	_name_edit = UI.line_edit("New Campaign")
	v.add_child(_name_edit)
	var row := UI.hbox(9)
	var create := UI.button("Create World & Open It →", true)
	create.pressed.connect(func():
		var name_text := _name_edit.text.strip_edges()
		var w := Store.create_world(name_text if name_text != "" else "Untitled World")
		goto("world", {"world_id": w["id"]}))
	row.add_child(create)
	var cancel := UI.button("Cancel")
	cancel.pressed.connect(func(): panel.visible = false)
	row.add_child(cancel)
	v.add_child(row)
	return panel

func _world_card(w: Dictionary) -> Control:
	var card := UI.button("")
	card.custom_minimum_size = Vector2(300, 248)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.alignment = HORIZONTAL_ALIGNMENT_LEFT
	card.pressed.connect(func(): goto("world", {"world_id": w["id"]}))
	var v := UI.vbox(9)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 16
	v.offset_right = -16
	v.offset_top = 16
	v.offset_bottom = -16
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(v)
	var banner := UI.photo("res://assets/theatre-map.png", Vector2(0, 78))
	v.add_child(banner)
	var chips := UI.hbox(6)
	var held: int = w.get("region_owners", {}).size()
	if held > 0:
		chips.add_child(UI.chip_on("Regions held"))
		chips.add_child(UI.chip("%d of 10" % held))
	else:
		chips.add_child(UI.chip("No game yet"))
		chips.add_child(UI.chip("Fresh world"))
	v.add_child(chips)
	v.add_child(UI.title(str(w["name"]), 30))
	var names := []
	for fid in w.get("faction_ids", []):
		var f := Store.faction_by_id(fid)
		if not f.is_empty():
			names.append(str(f["name"]))
	v.add_child(UI.wrap_label("Factions in this world: " +
		(", ".join(names) if not names.is_empty() else "none yet"), 13, UI.MUTED))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(spacer)
	v.add_child(UI.hairline())
	var foot := UI.hbox(8)
	var meta := UI.muted_label(
		"%d regions held" % held if held > 0 else "Pick any region to start", 13)
	meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(meta)
	foot.add_child(UI.telemetry("OPEN WORLD →", 11, UI.BRASS))
	v.add_child(foot)
	card.add_child(_delete_button(w))
	return card

## Destructive delete control overlaid on the card banner (warn red).
## Nested inside the card button: mouse_filter STOP so the press
## lands on Delete, not on the card's open-world action.
func _delete_button(w: Dictionary) -> Button:
	var del := UI.warn_button("Delete")
	del.name = "DeleteWorldButton"
	del.set_meta("world_id", str(w["id"]))
	del.custom_minimum_size = Vector2(96, 46)
	del.mouse_filter = Control.MOUSE_FILTER_STOP
	del.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	del.offset_left = -112
	del.offset_right = -16
	del.offset_top = 16
	del.offset_bottom = 62
	del.pressed.connect(func():
		confirm_delete_world(w, func(): goto("worlds", params)))
	return del

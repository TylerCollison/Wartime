extends Screen
## Factions list, mockup #screen-factions: theatre-map backdrop, header
## "Factions" + Receive (secondary) / + Create (primary), inline create
## panel, faction cards (photo, flag strip, name, motto), ← Main Menu.
## Fresh install: empty state, zero factions.

var _create_panel: PanelContainer
var _name_edit: LineEdit
var _motto_edit: LineEdit

const CARD_PHOTOS := ["unit-infantry.webp", "unit-tank.webp", "unit-drone.webp"]

func _ready() -> void:
	bg("res://assets/theatre-map.png")
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox(14)
	root.add_child(v)
	var head := UI.hbox(12)
	var title_l := UI.title("Factions", 34)
	title_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title_l)
	var receive := UI.button("Receive Faction From Local Network")
	receive.disabled = true  # LAN transfer is M4
	head.add_child(receive)
	var create := UI.button("+ Create New Faction", true)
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
	if Store.factions.is_empty():
		grid.add_child(_empty_card())
	for i in Store.factions.size():
		grid.add_child(_faction_card(Store.factions[i], i))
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
	v.add_child(UI.title("No factions yet", 27))
	v.add_child(UI.muted_label("Create a faction, or receive one from another device.", 13))
	return panel

func _make_create_panel() -> PanelContainer:
	var panel := UI.panel()
	var s: StyleBoxFlat = panel.get_theme_stylebox("panel").duplicate()
	s.border_color = Color(UI.BRASS, 0.72)
	s.border_width_left = 3
	panel.add_theme_stylebox_override("panel", s)
	var v := UI.vbox(8)
	panel.add_child(v)
	v.add_child(UI.title("Create New Faction", 27))
	var fields := UI.hbox(12)
	var name_box := UI.vbox(6)
	name_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_box.add_child(UI.telemetry("FACTION NAME", 10, UI.MUTED))
	_name_edit = UI.line_edit("New Faction")
	name_box.add_child(_name_edit)
	fields.add_child(name_box)
	var motto_box := UI.vbox(6)
	motto_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	motto_box.add_child(UI.telemetry("MOTTO", 10, UI.MUTED))
	_motto_edit = UI.line_edit("A new banner rises.")
	motto_box.add_child(_motto_edit)
	fields.add_child(motto_box)
	v.add_child(fields)
	var row := UI.hbox(9)
	var create := UI.button("Create Faction & Open Its Editor →", true)
	create.pressed.connect(func():
		var name_text := _name_edit.text.strip_edges()
		var motto := _motto_edit.text.strip_edges()
		var f := Store.create_faction(
			name_text if name_text != "" else "Untitled Faction",
			motto if motto != "" else "A new banner rises.")
		# Creation lands in the editor (mockup flow); router rule allows
		# Faction Editor from Factions, which is where we are.
		goto("faction_editor", {"faction_id": f["id"]}))
	row.add_child(create)
	var cancel := UI.button("Cancel")
	cancel.pressed.connect(func(): panel.visible = false)
	row.add_child(cancel)
	v.add_child(row)
	return panel

func _faction_card(f: Dictionary, index: int) -> Control:
	var card := UI.button("")
	card.custom_minimum_size = Vector2(300, 252)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.alignment = HORIZONTAL_ALIGNMENT_LEFT
	card.pressed.connect(func(): goto("faction_editor", {"faction_id": f["id"]}))
	var v := UI.vbox(9)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 16
	v.offset_right = -16
	v.offset_top = 16
	v.offset_bottom = -16
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(v)
	v.add_child(UI.photo("res://assets/photos/" + CARD_PHOTOS[index % CARD_PHOTOS.size()],
		Vector2(0, 104)))
	v.add_child(UI.flag(f.get("flag_colors", []), Vector2(0, 34)))
	v.add_child(UI.title(str(f["name"]), 30))
	v.add_child(UI.muted_label("“%s”" % str(f.get("motto", "")), 13))
	card.add_child(_delete_button(f))
	return card

## Destructive delete control overlaid on the card photo (warn red).
## Nested inside the card button: it keeps mouse_filter STOP so the
## press lands on Delete, not on the card's open-editor action.
func _delete_button(f: Dictionary) -> Button:
	var del := UI.warn_button("Delete")
	del.name = "DeleteFactionButton"
	del.set_meta("faction_id", str(f["id"]))
	del.custom_minimum_size = Vector2(96, 46)
	del.mouse_filter = Control.MOUSE_FILTER_STOP
	del.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	del.offset_left = -112
	del.offset_right = -16
	del.offset_top = 16
	del.offset_bottom = 62
	del.pressed.connect(func():
		confirm_delete_faction(f, func(): goto("factions", params)))
	return del

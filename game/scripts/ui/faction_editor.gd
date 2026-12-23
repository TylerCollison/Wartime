extends Screen
## Faction Editor: name/motto, two free flag colours, gateway to
## Technology and Squads. No player #. Send Faction is an M4 stub.

var _name_edit: LineEdit
var _motto_edit: LineEdit
var _color1: ColorPickerButton
var _color2: ColorPickerButton
var _flag_box: HBoxContainer

func _ready() -> void:
	bg()
	var f := faction()
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox()
	root.add_child(v)
	v.add_child(header("Faction Editor", "factions"))

	var mid := UI.hbox(24)
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(mid)

	var left := UI.panel()
	left.custom_minimum_size = Vector2(520, 0)
	mid.add_child(left)
	var lv := UI.vbox()
	left.add_child(lv)
	var rec: Dictionary = f.get("record", {})
	lv.add_child(UI.telemetry("GOLD %d  ·  %dW–%dL" % [int(f.get("gold", 0)),
		int(rec.get("wins", 0)), int(rec.get("losses", 0))], 16, UI.BRASS))
	lv.add_child(UI.telemetry("FACTION NAME", 15, UI.BRASS))
	_name_edit = _edit(str(f.get("name", "")))
	lv.add_child(_name_edit)
	lv.add_child(UI.telemetry("MOTTO", 15, UI.BRASS))
	_motto_edit = _edit(str(f.get("motto", "")))
	lv.add_child(_motto_edit)
	lv.add_child(UI.telemetry("FLAG COLOURS", 15, UI.BRASS))
	var colors: Array = f.get("flag_colors", ["#7a8b4f", "#c8a24a"])
	var crow := UI.hbox()
	_color1 = _picker(str(colors[0]))
	_color2 = _picker(str(colors[1]) if colors.size() > 1 else "#c8a24a")
	crow.add_child(_color1)
	crow.add_child(_color2)
	lv.add_child(crow)
	_flag_box = UI.hbox(0)
	lv.add_child(_flag_box)
	_refresh_flag()
	var apply_btn := UI.button("Apply Changes", true)
	apply_btn.pressed.connect(_apply)
	lv.add_child(apply_btn)
	var del := UI.button("Delete Faction")
	del.pressed.connect(func():
		confirm_dialog("Delete Faction", "Delete %s?" % f["name"], "Delete",
			func():
				Store.delete_faction(f["id"])
				goto("factions")))
	lv.add_child(del)

	var right := UI.vbox()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(right)
	var tech := UI.button("Technology", true)
	tech.custom_minimum_size = Vector2(0, 84)
	tech.pressed.connect(func(): goto("technology", {"faction_id": f["id"]}))
	right.add_child(tech)
	var squads := UI.button("Squads")
	squads.custom_minimum_size = Vector2(0, 84)
	squads.pressed.connect(func(): goto("squads", {"faction_id": f["id"]}))
	right.add_child(squads)
	var send := UI.button("Send Faction Over Local Network")
	send.disabled = true  # LAN transfer is M4
	right.add_child(send)

func _edit(text: String) -> LineEdit:
	var e := LineEdit.new()
	e.text = text
	e.custom_minimum_size = Vector2(0, 50)
	e.add_theme_font_override("font", UI.text_font())
	e.add_theme_font_size_override("font_size", 22)
	return e

func _picker(html: String) -> ColorPickerButton:
	var p := ColorPickerButton.new()
	p.color = Color.html(html)
	p.custom_minimum_size = Vector2(150, 52)
	p.color_changed.connect(func(_c): _refresh_flag())
	return p

func _refresh_flag() -> void:
	for c in _flag_box.get_children():
		c.queue_free()
	_flag_box.add_child(UI.flag(
		["#" + _color1.color.to_html(false), "#" + _color2.color.to_html(false)],
		Vector2(320, 120)))

func _apply() -> void:
	var f := faction()
	if f.is_empty():
		return
	f["name"] = _name_edit.text.strip_edges()
	f["motto"] = _motto_edit.text.strip_edges()
	f["flag_colors"] = ["#" + _color1.color.to_html(false), "#" + _color2.color.to_html(false)]
	Store.save_state()
	goto("factions")

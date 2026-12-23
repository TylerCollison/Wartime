class_name Screen
extends Control
## Base for all screens: router ref, params, shared chrome.

var router: Control
var params: Dictionary = {}

func setup(r: Control, p: Dictionary) -> void:
	router = r
	params = p

func goto(screen: String, p: Dictionary = {}) -> void:
	router.goto(screen, p)

func bg(image_path: String = "res://assets/theatre-map.png") -> void:
	add_child(UI.backdrop(image_path))
	add_child(UI.dim())

func header(title_text: String, back_to: String = "", back_params: Dictionary = {}) -> HBoxContainer:
	var h := UI.hbox()
	if back_to != "":
		var b := UI.button("‹ Back")
		b.custom_minimum_size = Vector2(120, 52)
		b.pressed.connect(func(): goto(back_to, back_params))
		h.add_child(b)
	var t := UI.title(title_text)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	return h

func faction() -> Dictionary:
	return Store.faction_by_id(str(params.get("faction_id", "")))

func world() -> Dictionary:
	return Store.world_by_id(str(params.get("world_id", "")))

func confirm_dialog(title_text: String, body: String, yes_text: String, on_yes: Callable) -> void:
	var overlay := ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0, 0, 0, 0.6)
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := UI.panel()
	panel.custom_minimum_size = Vector2(520, 0)
	center.add_child(panel)
	var v := UI.vbox()
	panel.add_child(v)
	v.add_child(UI.title(title_text, 32))
	if body != "":
		v.add_child(UI.label(body, 20, UI.MUTED))
	var row := UI.hbox()
	var yes := UI.button(yes_text, true)
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yes.pressed.connect(func():
		overlay.queue_free()
		on_yes.call())
	var no := UI.button("Cancel")
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	no.pressed.connect(func(): overlay.queue_free())
	row.add_child(yes)
	row.add_child(no)
	v.add_child(row)

func text_dialog(title_text: String, fields: Array, submit_text: String, on_submit: Callable) -> void:
	# fields: [{key, label, value}]
	var overlay := ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0, 0, 0, 0.6)
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := UI.panel()
	panel.custom_minimum_size = Vector2(520, 0)
	center.add_child(panel)
	var v := UI.vbox()
	panel.add_child(v)
	v.add_child(UI.title(title_text, 32))
	var edits := {}
	for f in fields:
		v.add_child(UI.telemetry(str(f["label"]).to_upper()))
		var e := LineEdit.new()
		e.text = str(f.get("value", ""))
		e.custom_minimum_size = Vector2(0, 48)
		e.add_theme_font_override("font", UI.text_font())
		e.add_theme_font_size_override("font_size", 22)
		v.add_child(e)
		edits[f["key"]] = e
	var row := UI.hbox()
	var yes := UI.button(submit_text, true)
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yes.pressed.connect(func():
		var values := {}
		for k in edits:
			values[k] = edits[k].text.strip_edges()
		overlay.queue_free()
		on_submit.call(values))
	var no := UI.button("Cancel")
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	no.pressed.connect(func(): overlay.queue_free())
	row.add_child(yes)
	row.add_child(no)
	v.add_child(row)

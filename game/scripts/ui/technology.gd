extends Screen
## Technology, mockup #screen-tech, M0.2 readability redesign:
## compact header (title, Gold, owned count, legend, Back, zoom),
## then a pan/zoom tree (tech_tree.gd) with full-size nodes and
## prerequisite connector elbows. Node states owned brass / available
## green / locked dashed as in the mockup. Tapping a node opens the
## detail as a bottom sheet over the tree (it never squeezes it);
## Buy states/persistence unchanged from M0.1.

const TechTreeScript := preload("res://scripts/ui/tech_tree.gd")
const TechCanvasScript := preload("res://scripts/ui/tech_canvas.gd")

const NODE_W := 262.0
const NODE_H := 106.0
const COL_GAP := 64.0
const ROW_GAP := 18.0
const PAD := 24.0
const TOP := 38.0

var _selected := ""
var _detail_sheet: PanelContainer
var _detail_box: VBoxContainer
var _tree: Control
var _saved_offset := Vector2.ZERO
var _saved_zoom := 0.0
var _node_buttons := {}

func _ready() -> void:
	bg()
	if _selected == "":
		_selected = str(params.get("tech_id", "special_forces"))
		if Data.tech(_selected).is_empty():
			_selected = "doctrine"
	_build()
	if params.get("show_detail", false):
		_detail_sheet.visible = true

func _build() -> void:
	for child in get_children():
		if child is MarginContainer:
			child.queue_free()
	if _detail_sheet != null and is_instance_valid(_detail_sheet):
		_detail_sheet.queue_free()
	var f := faction()
	var owned: Array = f.get("owned_techs", [])
	var root := UI.screen_root()
	root.add_theme_constant_override("margin_top", 22)
	root.add_theme_constant_override("margin_bottom", 22)
	add_child(root)
	var v := UI.vbox(10)
	root.add_child(v)
	# Compact header.
	var header := UI.panel()
	var hs: StyleBoxFlat = header.get_theme_stylebox("panel").duplicate()
	hs.set_content_margin_all(14)
	header.add_theme_stylebox_override("panel", hs)
	v.add_child(header)
	var hv := UI.vbox(7)
	header.add_child(hv)
	var head := UI.hbox(12)
	var back := UI.button("← Back")
	back.name = "BackButton"
	back.pressed.connect(func(): router.go_back("faction_editor", {"faction_id": f["id"]}))
	head.add_child(back)
	var t := UI.title("Technology", 32)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	head.add_child(_legend_item("LOCKED", Color(UI.DEEP, 0.82)))
	head.add_child(_legend_item("AVAILABLE", Color(UI.GREEN, 0.35)))
	head.add_child(_legend_item("OWNED", UI.BRASS))
	var gold_box := UI.vbox(0)
	var eyebrow := UI.telemetry("GOLD — " + str(f.get("name", "")).to_upper(), 10, UI.MUTED)
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	gold_box.add_child(eyebrow)
	var gold := UI.label("%d Gold" % int(f.get("gold", 0)), 26, UI.BONE, UI.mono_font())
	gold.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	gold_box.add_child(gold)
	head.add_child(gold_box)
	hv.add_child(head)
	var sub := UI.hbox(12)
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = Data.techs.size()
	bar.value = owned.size()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 9)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color(UI.DEEP, 0.78)
	bs.border_color = UI.HAIRLINE
	bs.set_border_width_all(1)
	bar.add_theme_stylebox_override("background", bs)
	var fill := StyleBoxFlat.new()
	fill.bg_color = UI.BRASS
	bar.add_theme_stylebox_override("fill", fill)
	sub.add_child(bar)
	sub.add_child(UI.label("%d of %d techs owned" % [owned.size(), Data.techs.size()],
		14, UI.BONE, UI.text_medium_font()))
	var zoom_out := UI.button("−")
	zoom_out.custom_minimum_size = Vector2(46, 40)
	zoom_out.pressed.connect(func(): _tree.zoom_by(1.0 / 1.25))
	sub.add_child(zoom_out)
	var zoom_in := UI.button("+")
	zoom_in.custom_minimum_size = Vector2(46, 40)
	zoom_in.pressed.connect(func(): _tree.zoom_by(1.25))
	sub.add_child(zoom_in)
	hv.add_child(sub)
	# Mockup era bar; no tier/column labels (tiers removed 2026-12-21).
	v.add_child(UI.telemetry("MODERN ERA — COMBINED ARMS TREE", 11, UI.MUTED))
	# Pan/zoom tree fills the rest of the screen.
	_tree = TechTreeScript.new()
	_tree.name = "TechTree"
	v.add_child(_tree)
	var canvas = TechCanvasScript.new()
	var layout := _layout()
	canvas.size = layout["size"]
	canvas.rects = layout["rects"]
	canvas.col_x = layout["col_x"]
	canvas.col_labels = layout["col_labels"]
	for tech in Data.techs:
		for pre in tech.get("prerequisites", []):
			canvas.links.append({"from": str(pre), "to": str(tech["id"]),
				"state": _state(f, tech)})
	_node_buttons.clear()
	for tech in Data.techs:
		var node := _node(f, tech)
		node.position = (layout["rects"][tech["id"]] as Rect2).position
		node.size = Vector2(NODE_W, NODE_H)
		canvas.add_child(node)
		_node_buttons[tech["id"]] = node
	_tree.set_canvas(canvas)
	if _saved_zoom > 0.0:
		_tree.restore(_saved_offset, _saved_zoom)
	_build_detail_sheet()

func _layout() -> Dictionary:
	# Mockup staged columns (data `column`; not strict depth). Within a column,
	# order by prerequisite position (barycenter passes) and place
	# each node near its prerequisites' height so connector elbows
	# stay short and traceable instead of crossing the whole tree.
	var cols := {}
	var max_col := 0
	for tech in Data.techs:
		var col := int(tech.get("column", 0))
		max_col = maxi(max_col, col)
		if not cols.has(col):
			cols[col] = []
		cols[col].append(tech)
	var row_of := {}
	for col in max_col + 1:
		for i in cols[col].size():
			row_of[cols[col][i]["id"]] = float(i)
	for pass_i in 3:
		for col in range(1, max_col + 1):
			var scored := []
			for tech in cols[col]:
				var pres: Array = tech.get("prerequisites", [])
				var avg := float(row_of[tech["id"]])
				if not pres.is_empty():
					var sum := 0.0
					for pre in pres:
						# Scale prereq row into this column's density.
						var pre_col := int(Data.tech(str(pre)).get("column", col - 1))
						var scale := float(cols[col].size()) / maxf(float(cols[pre_col].size()), 1.0)
						sum += float(row_of.get(pre, 0.0)) * scale
					avg = sum / pres.size()
				scored.append([avg, tech])
			scored.sort_custom(func(a, b): return a[0] < b[0])
			cols[col] = []
			for i in scored.size():
				cols[col].append(scored[i][1])
				row_of[scored[i][1]["id"]] = float(i)
	# Greedy placement near desired height, allowing gaps.
	var rects := {}
	var max_bottom := 0.0
	for col in max_col + 1:
		var next_row := 0.0
		for tech in cols[col]:
			var desired := float(row_of[tech["id"]])
			var pres: Array = tech.get("prerequisites", [])
			if not pres.is_empty():
				var sum := 0.0
				for pre in pres:
					var pre_rect: Rect2 = rects.get(pre, Rect2())
					sum += (pre_rect.position.y - TOP) / (NODE_H + ROW_GAP)
				desired = sum / pres.size()
			var row := maxf(desired, next_row)
			# Don't let alignment gaps run away.
			row = minf(row, next_row + 2.0)
			next_row = row + 1.0
			var pos := Vector2(PAD + col * (NODE_W + COL_GAP),
				TOP + row * (NODE_H + ROW_GAP))
			rects[tech["id"]] = Rect2(pos, Vector2(NODE_W, NODE_H))
			max_bottom = maxf(max_bottom, pos.y + NODE_H)
	var col_x := []
	var col_labels := []
	for col in max_col + 1:
		col_x.append(PAD + col * (NODE_W + COL_GAP) + NODE_W / 2.0)
		col_labels.append("")
	return {"rects": rects,
		"size": Vector2(PAD * 2 + (max_col + 1) * NODE_W + max_col * COL_GAP,
			max_bottom + PAD),
		"col_x": col_x, "col_labels": col_labels}

func _legend_item(text: String, color: Color) -> Control:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(UI.DEEP, 0.62)
	s.border_color = UI.HAIRLINE
	s.set_border_width_all(1)
	s.content_margin_left = 9
	s.content_margin_right = 9
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	p.add_theme_stylebox_override("panel", s)
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var row := UI.hbox(6)
	var sw := ColorRect.new()
	sw.color = color
	sw.custom_minimum_size = Vector2(12, 12)
	row.add_child(sw)
	row.add_child(UI.telemetry(text, 10, UI.MUTED))
	p.add_child(row)
	return p

func _state(f: Dictionary, tech: Dictionary) -> String:
	if tech["id"] in f.get("owned_techs", []):
		return "owned"
	for pre in tech.get("prerequisites", []):
		if pre not in f.get("owned_techs", []):
			return "locked"
	return "available"

func _ignore_recursive(c: Control) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in c.get_children():
		if child is Control:
			_ignore_recursive(child)

func _node(f: Dictionary, tech: Dictionary) -> Control:
	var state := _state(f, tech)
	var b := UI.button("")
	b.custom_minimum_size = Vector2(NODE_W, NODE_H)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.set("node_state", state)
	if tech["id"] == _selected:
		b.set("selected", true)
	var tech_id := str(tech["id"])
	b.pressed.connect(func(): _select(tech_id))
	var row := UI.hbox(10)
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 12
	row.offset_right = -10
	row.offset_top = 10
	row.offset_bottom = -10
	b.add_child(row)
	row.add_child(UI.subject_photo("res://assets/photos/" + str(tech.get("image", "")),
		Vector2(72, 48)))
	var info := UI.vbox(3)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name_color := UI.SIGNAL_INK if state == "owned" else UI.BONE
	var name_l := UI.wrap_label(str(tech["name"]).to_upper(), 20, name_color)
	name_l.add_theme_font_override("font", UI.display_bold_font())
	info.add_child(name_l)
	var status := "OWNED ✓" if state == "owned" else (
		"AVAILABLE · %d GOLD" % int(tech.get("gold_cost", 0)) if state == "available"
		else "LOCKED · %d GOLD" % int(tech.get("gold_cost", 0)))
	var status_color := UI.SIGNAL_INK if state == "owned" else (
		UI.GREEN if state == "available" else UI.FAINT)
	info.add_child(UI.label(status, 14, status_color, UI.mono_medium_font()))
	info.add_child(UI.telemetry(str(tech.get("category", "")).to_upper(), 10,
		Color(0.29, 0.22, 0.059) if state == "owned" else UI.MUTED))
	row.add_child(info)
	_ignore_recursive(row)
	return b

func _select(tech_id: String) -> void:
	_selected = tech_id
	for id in _node_buttons:
		_node_buttons[id].set("selected", id == tech_id)
		_node_buttons[id].queue_redraw()
	_refresh_detail()
	_detail_sheet.visible = true

func _build_detail_sheet() -> void:
	# Bottom sheet over the tree: full detail + Buy, close button,
	# scrollable content. Hidden until a node is tapped.
	_detail_sheet = UI.panel()
	var s: StyleBoxFlat = _detail_sheet.get_theme_stylebox("panel").duplicate()
	s.bg_color = Color(UI.PANEL, 0.98)
	s.border_color = UI.BRASS
	s.border_width_top = 3
	s.set_content_margin_all(14)
	_detail_sheet.add_theme_stylebox_override("panel", s)
	_detail_sheet.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_detail_sheet.offset_left = 34
	_detail_sheet.offset_right = -34
	_detail_sheet.offset_top = -344
	_detail_sheet.offset_bottom = -22
	_detail_sheet.visible = false
	add_child(_detail_sheet)
	var outer := UI.vbox(6)
	_detail_sheet.add_child(outer)
	var close_row := UI.hbox(8)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	close_row.add_child(spacer)
	var close := UI.button("✕ Close")
	close.custom_minimum_size = Vector2(close.custom_minimum_size.x, 38)
	close.pressed.connect(func(): _detail_sheet.visible = false)
	close_row.add_child(close)
	outer.add_child(close_row)
	_detail_box = UI.vbox(8)
	outer.add_child(UI.scroll(_detail_box))
	_refresh_detail()

func _refresh_detail() -> void:
	for c in _detail_box.get_children():
		c.queue_free()
	var f := faction()
	var tech := Data.tech(_selected)
	if tech.is_empty():
		return
	var state := _state(f, tech)
	var suffix := "Owned" if state == "owned" else (
		"Available · %d Gold" % int(tech.get("gold_cost", 0)) if state == "available"
		else "Not yet available · %d Gold" % int(tech.get("gold_cost", 0)))
	var top := UI.hbox(14)
	top.add_child(UI.photo_frame(
		"res://assets/photos/" + str(tech.get("image", "")), Vector2(192, 128),
		str(tech["name"])))
	var info := UI.vbox(6)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(UI.title("%s — %s" % [tech["name"], suffix], 27))
	info.add_child(UI.wrap_label(str(tech.get("description", "")), 14, UI.BONE))
	var unlocks_text := str(tech.get("unlocks_text", ""))
	if unlocks_text == "":
		var names := []
		for unlock in tech.get("unlocks", []):
			names.append(Data.unlock_name(str(unlock.get("kind", "")),
				str(unlock.get("id", ""))))
		unlocks_text = ", ".join(names)
	info.add_child(UI.wrap_label("Unlocks: " + unlocks_text, 13, UI.MUTED))
	top.add_child(info)
	_detail_box.add_child(top)
	var chips := UI.hbox(8)
	chips.add_child(UI.label("Prerequisites:", 14, UI.BONE, UI.text_medium_font()))
	if tech.get("prerequisites", []).is_empty():
		chips.add_child(UI.chip_on("✓ None — starting tech"))
	for pre in tech.get("prerequisites", []):
		var pre_name := str(Data.tech(str(pre)).get("name", pre))
		if pre in f.get("owned_techs", []):
			chips.add_child(UI.chip_on("✓ " + pre_name))
		else:
			chips.add_child(UI.chip_miss("✗ Missing: " + pre_name))
	_detail_box.add_child(chips)
	var row := UI.hbox(9)
	var cost := int(tech.get("gold_cost", 0))
	var buy := UI.button("", true)
	buy.name = "BuyButton"
	var msg := UI.muted_label("", 13)
	if state == "owned":
		buy.text = "Owned ✓"
		buy.disabled = true
		msg.text = "Already owned."
	elif state == "locked":
		buy.text = "Locked — %d Gold" % cost
		buy.disabled = true
		msg.text = "Missing prerequisite."
	elif int(f.get("gold", 0)) < cost:
		buy.text = "Buy — %d Gold" % cost
		buy.disabled = true
		msg.text = "Not enough Gold (%d)." % int(f.get("gold", 0))
	else:
		buy.text = "Buy for %d Gold" % cost
		buy.pressed.connect(func():
			f["gold"] = int(f["gold"]) - cost
			f["owned_techs"].append(tech["id"])
			Store.save_state()
			_saved_offset = _tree.view_offset
			_saved_zoom = _tree.view_zoom
			_build()
			_detail_sheet.visible = true)
	buy.custom_minimum_size = Vector2(240, 48)
	row.add_child(buy)
	row.add_child(msg)
	_detail_box.add_child(row)

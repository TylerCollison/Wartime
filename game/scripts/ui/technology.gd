extends Screen
## Technology, mockup #screen-tech: header card (title, Gold balance,
## progress, "n of 68 techs owned", legend Not Yet Available / Available
## / Owned, ← Back to Faction Editor), era bar, 5-column tree by
## prerequisite depth, node states owned brass / available green /
## locked dashed, detail card with 4-state Buy button.

var _selected := ""
var _detail_box: VBoxContainer

func _ready() -> void:
	bg()
	var f := faction()
	var owned: Array = f.get("owned_techs", [])
	if _selected == "":
		_selected = "special_forces" if not Data.tech("special_forces").is_empty() else "doctrine"
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox(12)
	root.add_child(UI.scroll(v))
	var header := UI.panel()
	v.add_child(header)
	var hv := UI.vbox(8)
	header.add_child(hv)
	var head := UI.hbox(12)
	var t := UI.title("Technology", 27)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	var gold_box := UI.vbox(0)
	var eyebrow := UI.telemetry("GOLD BALANCE — " + str(f.get("name", "")).to_upper(), 11, UI.MUTED)
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	gold_box.add_child(eyebrow)
	var gold := UI.label("%d Gold" % int(f.get("gold", 0)), 28, UI.BONE, UI.mono_font())
	gold.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	gold_box.add_child(gold)
	head.add_child(gold_box)
	hv.add_child(head)
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = Data.techs.size()
	bar.value = owned.size()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(bar.custom_minimum_size.x, 9)
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color(UI.DEEP, 0.78)
	bs.border_color = UI.HAIRLINE
	bs.set_border_width_all(1)
	bar.add_theme_stylebox_override("background", bs)
	var fill := StyleBoxFlat.new()
	fill.bg_color = UI.BRASS
	bar.add_theme_stylebox_override("fill", fill)
	hv.add_child(bar)
	hv.add_child(UI.label("%d of %d techs owned" % [owned.size(), Data.techs.size()],
		14, UI.BONE, UI.text_medium_font()))
	var legend := UI.hbox(8)
	legend.add_child(_legend_item("NOT YET AVAILABLE", Color(UI.DEEP, 0.82)))
	legend.add_child(_legend_item("AVAILABLE", Color(UI.GREEN, 0.35)))
	legend.add_child(_legend_item("OWNED", UI.BRASS))
	hv.add_child(legend)
	var back := UI.button("← Back to Faction Editor")
	back.name = "BackButton"
	back.pressed.connect(func(): router.go_back("faction_editor", {"faction_id": f["id"]}))
	hv.add_child(back)
	# Tree
	var tree_card := UI.panel()
	var ts: StyleBoxFlat = tree_card.get_theme_stylebox("panel").duplicate()
	ts.set_content_margin_all(0)
	tree_card.add_theme_stylebox_override("panel", ts)
	v.add_child(tree_card)
	var tv := UI.vbox(0)
	tree_card.add_child(tv)
	var era := PanelContainer.new()
	var es := StyleBoxFlat.new()
	es.bg_color = Color(UI.DEEP, 0.82)
	es.border_color = UI.BRASS
	es.border_width_bottom = 3
	es.content_margin_top = 10
	es.content_margin_bottom = 10
	era.add_theme_stylebox_override("panel", es)
	var era_label := UI.label("MODERN ERA — COMBINED ARMS TREE", 16, UI.BONE, UI.display_bold_font())
	era_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	era.add_child(era_label)
	tv.add_child(era)
	var cols := UI.hbox(30)
	var cols_margin := MarginContainer.new()
	cols_margin.add_theme_constant_override("margin_left", 16)
	cols_margin.add_theme_constant_override("margin_right", 16)
	cols_margin.add_theme_constant_override("margin_top", 20)
	cols_margin.add_theme_constant_override("margin_bottom", 22)
	cols_margin.add_child(cols)
	tv.add_child(cols_margin)
	var max_col := 0
	for tech in Data.techs:
		max_col = maxi(max_col, int(tech.get("column", 0)))
	for col in max_col + 1:
		var column := UI.vbox(12)
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cols.add_child(column)
		for tech in Data.techs:
			if int(tech.get("column", 0)) == col:
				column.add_child(_node(f, tech))
	var detail := UI.panel()
	v.add_child(detail)
	_detail_box = UI.vbox(8)
	detail.add_child(_detail_box)
	_refresh_detail()

func _legend_item(text: String, color: Color) -> Control:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(UI.DEEP, 0.62)
	s.border_color = UI.HAIRLINE
	s.set_border_width_all(1)
	s.content_margin_left = 11
	s.content_margin_right = 11
	s.content_margin_top = 7
	s.content_margin_bottom = 7
	p.add_theme_stylebox_override("panel", s)
	var row := UI.hbox(7)
	var sw := ColorRect.new()
	sw.color = color
	sw.custom_minimum_size = Vector2(13, 13)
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

func _node(f: Dictionary, tech: Dictionary) -> Control:
	var state := _state(f, tech)
	var b := UI.button("")
	b.custom_minimum_size = Vector2(b.custom_minimum_size.x, 104)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.set("node_state", state)
	if tech["id"] == _selected:
		b.set("selected", true)
	b.pressed.connect(func():
		_selected = tech["id"]
		_refresh_detail())
	var v := UI.vbox(6)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 11
	v.offset_right = -11
	v.offset_top = 11
	v.offset_bottom = -11
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var top := UI.hbox(10)
	top.add_child(UI.photo("res://assets/photos/" + str(tech.get("icon", "")),
		Vector2(58, 44)))
	var info := UI.vbox(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name_color := UI.SIGNAL_INK if state == "owned" else UI.BONE
	info.add_child(UI.wrap_label(str(tech["name"]).to_upper(), 16, name_color))
	var desc := str(tech.get("description", ""))
	if desc.length() > 78:
		desc = desc.left(78) + "…"
	info.add_child(UI.wrap_label(desc, 12,
		Color(0.29, 0.22, 0.059) if state == "owned" else UI.MUTED))
	top.add_child(info)
	v.add_child(top)
	var chips := UI.hbox(5)
	var status := "Owned" if state == "owned" else (
		"Available · %d Gold" % int(tech.get("gold_cost", 0)) if state == "available"
		else "Not yet available")
	chips.add_child(UI.chip(status))
	chips.add_child(UI.chip(str(tech.get("category", ""))))
	v.add_child(chips)
	var needs := []
	for pre in tech.get("prerequisites", []):
		needs.append(str(Data.tech(str(pre)).get("name", pre)))
	v.add_child(UI.muted_label("Needs: " + (" + ".join(needs) if not needs.is_empty()
		else "Starting tech"), 12))
	return b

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
	_detail_box.add_child(UI.title("%s — %s" % [tech["name"], suffix], 27))
	_detail_box.add_child(UI.photo_frame(
		"res://assets/photos/" + str(tech.get("icon", "")), Vector2(0, 180),
		str(tech["name"]), str(tech.get("category", "")).to_upper()))
	_detail_box.add_child(UI.wrap_label(str(tech.get("description", "")), 14, UI.BONE))
	_detail_box.add_child(UI.label("Prerequisites:", 14, UI.BONE, UI.text_medium_font()))
	var chips := UI.hbox(8)
	if tech.get("prerequisites", []).is_empty():
		chips.add_child(UI.chip_on("✓ None — starting tech"))
	for pre in tech.get("prerequisites", []):
		var pre_name := str(Data.tech(str(pre)).get("name", pre))
		if pre in f.get("owned_techs", []):
			chips.add_child(UI.chip_on("✓ " + pre_name))
		else:
			chips.add_child(UI.chip_miss("✗ Missing: " + pre_name))
	_detail_box.add_child(chips)
	_detail_box.add_child(UI.label("Unlocks:", 14, UI.BONE, UI.text_medium_font()))
	var unlocks_text := str(tech.get("unlocks_text", ""))
	if unlocks_text == "":
		var names := []
		for unlock in tech.get("unlocks", []):
			names.append(Data.unlock_name(str(unlock.get("kind", "")), str(unlock.get("id", ""))))
		unlocks_text = ", ".join(names)
	_detail_box.add_child(UI.muted_label(unlocks_text, 13))
	var row := UI.hbox(9)
	var cost := int(tech.get("gold_cost", 0))
	var buy := UI.button("", true)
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
			goto("technology", params))
	row.add_child(buy)
	row.add_child(msg)
	_detail_box.add_child(row)

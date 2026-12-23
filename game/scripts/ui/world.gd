extends Screen
## One persistent world: all-players summary (regions held + record, no
## Gold), region selection, Add Faction with confirmation, New Game popup,
## Last Game Results, Send World (M4 stub, disabled).

var _selected_region := "midwest"

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--region="):  # screenshot/debug hook
			_selected_region = arg.trim_prefix("--region=")
	bg()
	var w := world()
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox()
	root.add_child(v)
	v.add_child(header(str(w.get("name", "World")), "worlds"))

	var mid := UI.hbox(20)
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(mid)

	# Left: players summary + add faction
	var left := UI.panel()
	left.custom_minimum_size = Vector2(430, 0)
	mid.add_child(left)
	var lv := UI.vbox()
	left.add_child(lv)
	lv.add_child(UI.telemetry("ALL PLAYERS IN THIS WORLD", 15, UI.BRASS))
	if w.get("faction_ids", []).is_empty():
		lv.add_child(UI.label("No factions in this world.", 20, UI.MUTED))
	var idx := 0
	for fid in w.get("faction_ids", []):
		idx += 1
		var f := Store.faction_by_id(fid)
		if f.is_empty():
			continue
		var row := UI.hbox(12)
		row.add_child(UI.flag(f.get("flag_colors", []), Vector2(54, 36)))
		var info := UI.vbox(2)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(UI.label("P%d  %s" % [idx, f["name"]], 21))
		var rec: Dictionary = f.get("record", {})
		info.add_child(UI.telemetry("%d REGIONS HELD  ·  %dW–%dL" % [
			Store.regions_held(w, fid), int(rec.get("wins", 0)), int(rec.get("losses", 0))], 14))
		row.add_child(info)
		lv.add_child(row)
	var add_btn := UI.button("+ Add Faction", true)
	add_btn.pressed.connect(_add_faction_picker)
	lv.add_child(add_btn)
	var send_btn := UI.button("Send World Over Local Network")
	send_btn.disabled = true  # LAN transfer is M4
	lv.add_child(send_btn)
	var results_btn := UI.button("Last Game Results")
	results_btn.pressed.connect(func(): goto("game_results", {"world_id": w["id"]}))
	lv.add_child(results_btn)

	# Right: regions
	var right := UI.vbox()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(right)
	right.add_child(UI.photo("res://assets/theatre-map.png", Vector2(0, 185)))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	var grid_scroll := UI.scroll(grid)
	grid_scroll.custom_minimum_size = Vector2(0, 150)
	right.add_child(grid_scroll)
	for region in Data.regions:
		grid.add_child(_region_button(w, region))
	right.add_child(_region_detail())
	var start := UI.button("Start New Game", true)
	start.pressed.connect(_new_game_popup)
	right.add_child(start)

func _region_button(w: Dictionary, region: Dictionary) -> Control:
	var owner_id := str(w.get("region_owners", {}).get(region["id"], ""))
	var owner := Store.faction_by_id(owner_id)
	var text := str(region["name"])
	if not owner.is_empty():
		text += "  ·  " + str(owner["name"])
	var b := UI.button(text, region["id"] == _selected_region)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(func():
		_selected_region = region["id"]
		goto("world", params))
	return b

func _region_detail() -> Control:
	var region := Data.by_id(_selected_region)
	var panel := UI.panel()
	var v := UI.vbox(4)
	panel.add_child(v)
	var bonus: Dictionary = region.get("bonus", {})
	v.add_child(UI.telemetry("%s — %s: %s" % [str(region.get("name", "")).to_upper(),
		str(bonus.get("name", "")), str(bonus.get("effect_text", ""))], 14, UI.BRASS))
	var lines := UI.vbox(2)
	for sb_id in region.get("special_buildings", []):
		var sb := Data.by_id(sb_id)
		var effect := str(sb.get("effect_text", ""))
		effect = effect.get_slice("Effect: ", 1).get_slice(" Pre-placed:", 0)
		var line := UI.label("%s (%s) — %s" % [sb.get("name", sb_id),
			sb.get("location", ""), effect], 16, UI.MUTED)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lines.add_child(line)
	var scroll := UI.scroll(lines)
	scroll.custom_minimum_size = Vector2(0, 125)
	v.add_child(scroll)
	return panel

func _add_faction_picker() -> void:
	var w := world()
	var overlay := ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0, 0, 0, 0.6)
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := UI.panel()
	panel.custom_minimum_size = Vector2(560, 0)
	center.add_child(panel)
	var v := UI.vbox()
	panel.add_child(v)
	v.add_child(UI.title("Add Faction", 32))
	for f in Store.factions:
		var already: bool = f["id"] in w.get("faction_ids", [])
		var b := UI.button(str(f["name"]) + ("  ·  Already in this world" if already else ""))
		b.disabled = already
		var fid: String = f["id"]
		b.pressed.connect(func():
			overlay.queue_free()
			confirm_dialog("Add Faction", "Add %s to %s?" % [f["name"], w["name"]],
				"Yes — Add This Faction",
				func():
					Store.add_faction_to_world(w["id"], fid)
					goto("world", params)))
		v.add_child(b)
	var cancel := UI.button("Cancel")
	cancel.pressed.connect(func(): overlay.queue_free())
	v.add_child(cancel)

func _new_game_popup() -> void:
	var w := world()
	var region := Data.by_id(_selected_region)
	var owner_id := str(w.get("region_owners", {}).get(_selected_region, ""))
	var overlay := ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0, 0, 0, 0.55)
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := UI.panel()
	panel.custom_minimum_size = Vector2(640, 0)
	center.add_child(panel)
	var v := UI.vbox()
	panel.add_child(v)
	v.add_child(UI.title("New Game — " + str(region.get("name", _selected_region)), 32))

	var selected := {}
	v.add_child(UI.telemetry("PLAYERS", 15, UI.BRASS))
	for fid in w.get("faction_ids", []):
		var f := Store.faction_by_id(fid)
		if f.is_empty():
			continue
		var row := UI.hbox(12)
		var check := CheckBox.new()
		check.button_pressed = true
		check.disabled = fid == owner_id  # region owner locked in
		selected[fid] = check
		row.add_child(check)
		row.add_child(UI.flag(f.get("flag_colors", []), Vector2(48, 32)))
		var name_l := UI.label(str(f["name"]), 21)
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_l)
		if fid == owner_id:
			row.add_child(UI.chip("Region owner"))
		v.add_child(row)

	var options := {}
	for spec in [["map_size", "MAP SIZE", ["Small", "Medium", "Large"]],
			["fog", "FOG OF WAR", ["On", "Off"]],
			["battle", "BATTLE MODE", ["Fight", "Auto-Resolve"]]]:
		v.add_child(UI.telemetry(spec[1], 15, UI.BRASS))
		var row := UI.hbox(10)
		var group := ButtonGroup.new()
		for i in spec[2].size():
			var b := UI.button(spec[2][i])
			b.toggle_mode = true
			b.button_group = group
			b.button_pressed = i == (1 if spec[0] == "map_size" else 0)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(b)
		options[spec[0]] = group
		v.add_child(row)

	var row := UI.hbox()
	var start := UI.button("Start Game", true)
	start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start.pressed.connect(func():
		# M0: entering the strategic shell; game creation mechanics are M1.
		goto("strategic", {"world_id": w["id"], "region_id": _selected_region}))
	row.add_child(start)
	var back := UI.button("Back to World")
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back.pressed.connect(func(): overlay.queue_free())
	row.add_child(back)
	v.add_child(row)

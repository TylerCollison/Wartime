extends Screen
## One persistent world, mockup #screen-world: header (name, Last Game
## Results / + Add Faction primary / ← All Worlds), inline Add Faction
## panel with confirmation step, All Players summary card, map card with
## regions selectable ONLY by clicking the map, region detail card,
## transfer card. New Game is a pop-up over this screen.

const RegionMapScript := preload("res://scripts/ui/region_map.gd")

var _selected_region := "midwest"
var _detail_box: VBoxContainer
var _add_panel: PanelContainer
var _map: Control

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--region="):
			_selected_region = arg.trim_prefix("--region=")
	bg()
	var w := world()
	var root := UI.screen_root()
	add_child(root)
	var scroll_v := UI.vbox(14)
	root.add_child(UI.scroll(scroll_v))
	# Header
	var head := UI.hbox(12)
	var title_box := UI.vbox(2)
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_child(UI.title(str(w.get("name", "World")), 32))
	title_box.add_child(UI.muted_label(_world_sub(w), 13))
	head.add_child(title_box)
	var results_btn := UI.button("Last Game Results")
	results_btn.pressed.connect(func(): goto("game_results", {"world_id": w["id"]}))
	head.add_child(results_btn)
	var add_btn := UI.button("+ Add Faction", true)
	add_btn.pressed.connect(func():
		_add_panel.visible = true
		_refresh_add_panel())
	head.add_child(add_btn)
	var back := UI.button("← All Worlds")
	back.name = "BackButton"
	back.pressed.connect(func(): router.go_back("worlds"))
	head.add_child(back)
	scroll_v.add_child(head)
	scroll_v.add_child(UI.hairline())
	_add_panel = UI.panel()
	var aps: StyleBoxFlat = _add_panel.get_theme_stylebox("panel").duplicate()
	aps.border_color = Color(UI.BRASS, 0.72)
	aps.border_width_left = 3
	_add_panel.add_theme_stylebox_override("panel", aps)
	_add_panel.visible = false
	scroll_v.add_child(_add_panel)
	scroll_v.add_child(_players_card(w))
	# Map + detail grid (1.65fr | .95fr)
	var mid := UI.hbox(16)
	scroll_v.add_child(mid)
	var map_card := UI.panel()
	map_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_card.size_flags_stretch_ratio = 1.65
	mid.add_child(map_card)
	var mv := UI.vbox(10)
	map_card.add_child(mv)
	mv.add_child(UI.title("Full World — " + str(w.get("name", "")), 27))
	_map = RegionMapScript.new()
	_map.selected_id = _selected_region
	_map.owners = _owner_colors(w)
	_map.region_selected.connect(func(region_id: String):
		_selected_region = region_id
		_refresh_detail())
	# Map at full card width and tall enough that the basemap's
	# 720:520 aspect fills it (M0.1 letterboxed it small).
	_map.custom_minimum_size = Vector2(0, 540)
	_map.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	mv.add_child(_map)
	mv.add_child(_legend(w))
	mv.add_child(UI.telemetry("© OPENSTREETMAP CONTRIBUTORS", 10, UI.FAINT))
	var right := UI.vbox(12)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 0.95
	mid.add_child(right)
	var detail_card := UI.panel()
	right.add_child(detail_card)
	_detail_box = UI.vbox(8)
	detail_card.add_child(_detail_box)
	_refresh_detail()
	var transfer := UI.panel()
	var ts: StyleBoxFlat = transfer.get_theme_stylebox("panel").duplicate()
	ts.border_width_left = 3
	ts.border_color = UI.HAIRLINE
	transfer.add_theme_stylebox_override("panel", ts)
	right.add_child(transfer)
	var tv := UI.vbox(8)
	transfer.add_child(tv)
	tv.add_child(UI.title("Persistent World Transfer — " + str(w.get("name", "")), 19))
	var send := UI.button("Send World Over Local Network")
	send.disabled = true  # LAN transfer is M4
	tv.add_child(send)
	var del := UI.warn_button("Delete World")
	del.name = "DeleteWorldButton"
	del.set_meta("world_id", str(w["id"]))
	del.pressed.connect(func():
		confirm_delete_world(w, func(): router.go_back("worlds")))
	tv.add_child(del)

func _world_sub(w: Dictionary) -> String:
	var held: int = w.get("region_owners", {}).size()
	if held == 0:
		return "No games yet — all regions open"
	return "%d regions held" % held

func _owner_colors(w: Dictionary) -> Dictionary:
	var out := {}
	for region_id in w.get("region_owners", {}):
		var f := Store.faction_by_id(str(w["region_owners"][region_id]))
		if not f.is_empty():
			var colors: Array = f.get("flag_colors", [])
			if not colors.is_empty():
				out[region_id] = Color.html(str(colors[0]))
	return out

func _legend(w: Dictionary) -> Control:
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 6)
	row.add_theme_constant_override("v_separation", 6)
	var idx := 0
	for fid in w.get("faction_ids", []):
		idx += 1
		var f := Store.faction_by_id(fid)
		if f.is_empty():
			continue
		var colors: Array = f.get("flag_colors", [])
		row.add_child(_legend_item("%s · Player %d" % [f["name"], idx],
			Color.html(str(colors[0])) if not colors.is_empty() else UI.MUTED))
	row.add_child(_legend_item("Unclaimed / other", Color(0.361, 0.42, 0.471)))
	row.add_child(_legend_item("Selected region", UI.BRASS))
	return row

func _legend_item(text: String, color: Color) -> Control:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(UI.DEEP, 0.62)
	s.border_color = UI.HAIRLINE
	s.set_border_width_all(1)
	s.content_margin_left = 8
	s.content_margin_right = 8
	s.content_margin_top = 5
	s.content_margin_bottom = 5
	p.add_theme_stylebox_override("panel", s)
	var row := UI.hbox(7)
	var sw := ColorRect.new()
	sw.color = color
	sw.custom_minimum_size = Vector2(12, 12)
	row.add_child(sw)
	row.add_child(UI.telemetry(text.to_upper(), 10, UI.MUTED))
	p.add_child(row)
	return p

func _players_card(w: Dictionary) -> Control:
	var card := UI.panel()
	var v := UI.vbox(10)
	card.add_child(v)
	var head := UI.hbox(12)
	var t := UI.title("All Players in This World", 27)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	var n: int = w.get("faction_ids", []).size()
	head.add_child(UI.chip_on("%d player%s" % [n, "" if n == 1 else "s"]))
	v.add_child(head)
	if n == 0:
		v.add_child(UI.muted_label("No players in this world yet.", 13))
	var idx := 0
	for fid in w.get("faction_ids", []):
		idx += 1
		var f := Store.faction_by_id(fid)
		if f.is_empty():
			continue
		v.add_child(_player_row(w, f, idx))
	var held: int = w.get("region_owners", {}).size()
	v.add_child(UI.muted_label("Totals in this world: %d regions held by players · %d unclaimed / other" % [held, 10 - held], 13))
	return card

func _player_row(w: Dictionary, f: Dictionary, idx: int) -> Control:
	var panel := UI.panel()
	var s: StyleBoxFlat = panel.get_theme_stylebox("panel").duplicate()
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 13
	s.content_margin_bottom = 13
	s.border_width_left = 3
	var colors: Array = f.get("flag_colors", [])
	s.border_color = UI.HAIRLINE
	panel.add_theme_stylebox_override("panel", s)
	var v := UI.vbox(8)
	panel.add_child(v)
	var head := UI.hbox(10)
	var dot := ColorRect.new()
	dot.color = Color.html(str(colors[0])) if not colors.is_empty() else UI.MUTED
	dot.custom_minimum_size = Vector2(13, 13)
	head.add_child(dot)
	var name_l := UI.label(str(f["name"]).to_upper(), 21, UI.BONE, UI.display_font())
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(name_l)
	head.add_child(UI.chip_on("Player %d" % idx))
	v.add_child(head)
	var stats := UI.hbox(8)
	var region_names := []
	for region_id in w.get("region_owners", {}):
		if w["region_owners"][region_id] == f["id"]:
			region_names.append(str(Data.region(region_id).get("name", region_id)))
	stats.add_child(_stat_cell("REGIONS HELD — THIS WORLD",
		str(region_names.size()),
		", ".join(region_names) if not region_names.is_empty() else "No regions held yet"))
	var rec: Dictionary = f.get("record", {})
	var wrec: Dictionary = w.get("records", {}).get(str(f["id"]), {"wins": 0, "losses": 0})
	stats.add_child(_stat_cell("RECORD — THIS WORLD",
		"%d W — %d L" % [int(wrec.get("wins", 0)), int(wrec.get("losses", 0))],
		"%d W — %d L overall" % [int(rec.get("wins", 0)), int(rec.get("losses", 0))]))
	v.add_child(stats)
	return panel

func _stat_cell(label_text: String, value: String, sub: String) -> Control:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var s := StyleBoxFlat.new()
	s.bg_color = Color(UI.DEEP, 0.52)
	s.border_color = Color(UI.HAIRLINE, 0.78)
	s.set_border_width_all(1)
	s.content_margin_left = 11
	s.content_margin_right = 11
	s.content_margin_top = 9
	s.content_margin_bottom = 9
	p.add_theme_stylebox_override("panel", s)
	var v := UI.vbox(2)
	p.add_child(v)
	v.add_child(UI.telemetry(label_text, 10, UI.MUTED))
	v.add_child(UI.label(value, 17, UI.BONE, UI.mono_font()))
	v.add_child(UI.muted_label(sub, 12))
	return p

func _refresh_detail() -> void:
	for c in _detail_box.get_children():
		c.queue_free()
	var w := world()
	var region := Data.region(_selected_region)
	var owner_id := str(w.get("region_owners", {}).get(_selected_region, ""))
	var owner := Store.faction_by_id(owner_id)
	var subtitle := " — Great Lakes & Mississippi" if _selected_region == "midwest" else ""
	_detail_box.add_child(UI.title(str(region.get("name", "")) + subtitle, 27))
	var in_progress := Store.game_in_progress(str(w["id"]), _selected_region)
	var owner_text := "Unclaimed"
	var status_text := "No owner"
	if not owner.is_empty():
		var idx: int = w.get("faction_ids", []).find(owner_id) + 1
		owner_text = "%s — Player %d" % [owner["name"], idx]
		status_text = "Held"
	if not in_progress.is_empty():
		status_text = "Game in progress — Turn %d" % int(in_progress.get("turn", 1))
	_detail_box.add_child(UI.wrap_label("Owner: %s · Status: %s" % [owner_text, status_text], 14, UI.BONE))
	var chips := UI.hbox(6)
	chips.add_child(UI.chip("Game in progress" if not in_progress.is_empty()
		else "No game in progress"))
	if owner.is_empty():
		chips.add_child(UI.chip("Unclaimed"))
	_detail_box.add_child(chips)
	_detail_box.add_child(UI.hairline())
	var bonus: Dictionary = region.get("bonus", {})
	_detail_box.add_child(UI.wrap_label("Region bonus: %s — %s" % [
		str(bonus.get("name", "")), str(bonus.get("effect_text", ""))], 14, UI.BONE))
	_detail_box.add_child(UI.wrap_label("Supply lines: " + _supply_text(w, region), 14, UI.BONE))
	# Special buildings in this region (approved list, data-driven).
	var specials: Array = region.get("special_buildings", [])
	if not specials.is_empty():
		_detail_box.add_child(UI.title("Special Buildings", 19))
		for sb_id in specials:
			var sb := Data.by_id(str(sb_id))
			var effect := str(sb.get("effect_text", ""))
			effect = effect.get_slice("Effect: ", 1).get_slice(" Pre-placed:", 0)
			_detail_box.add_child(UI.wrap_label("%s (%s) — %s" % [
				sb.get("name", sb_id), sb.get("location", ""), effect], 13, UI.MUTED))
	if not in_progress.is_empty():
		var cont := UI.button("Continue Game →", true)
		cont.pressed.connect(func():
			goto("strategic", {"world_id": w["id"], "region_id": _selected_region}))
		_detail_box.add_child(cont)
	else:
		var start := UI.button("Start New Game →", true)
		start.pressed.connect(_new_game_popup)
		_detail_box.add_child(start)

func _supply_text(w: Dictionary, region: Dictionary) -> String:
	var adj_names := []
	var same_owner := 0
	var owner_id := str(w.get("region_owners", {}).get(_selected_region, ""))
	for adj in region.get("adjacency", []):
		adj_names.append(str(Data.region(str(adj)).get("name", adj)))
		if owner_id != "" and str(w.get("region_owners", {}).get(adj, "")) == owner_id:
			same_owner += 1
	var text := "%s borders %s. " % [region.get("name", ""), ", ".join(adj_names)]
	if same_owner == 0:
		return text + "No supply line."
	return text + "Supply line open: +%d Materials/turn (%d adjacent held region(s); +20 each, max +40, and region bonus + supply line together max +50/turn)." % [mini(40, 20 * same_owner), same_owner]

func _refresh_add_panel() -> void:
	for c in _add_panel.get_children():
		c.queue_free()
	var w := world()
	var v := UI.vbox(8)
	_add_panel.add_child(v)
	v.add_child(UI.title("Add Faction to " + str(w.get("name", "")), 27))
	var joinable := 0
	for f in Store.factions:
		var already: bool = f["id"] in w.get("faction_ids", [])
		if not already:
			joinable += 1
		var row := UI.button("")
		row.custom_minimum_size = Vector2(row.custom_minimum_size.x, 66)
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.disabled = already
		var h := UI.hbox(12)
		h.set_anchors_preset(Control.PRESET_FULL_RECT)
		h.offset_left = 14
		h.offset_right = -14
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(UI.flag(f.get("flag_colors", []), Vector2(48, 33), str(f.get("flag_symbol", "star"))))
		var info := UI.vbox(0)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.alignment = BoxContainer.ALIGNMENT_CENTER
		info.add_child(UI.label(str(f["name"]).to_upper(), 22, UI.BONE, UI.display_font()))
		var rec: Dictionary = f.get("record", {})
		info.add_child(UI.muted_label("“%s” · Record %d W — %d L overall" % [
			f.get("motto", ""), int(rec.get("wins", 0)), int(rec.get("losses", 0))], 13))
		h.add_child(info)
		h.add_child(UI.telemetry("✓ ALREADY IN THIS WORLD" if already else "ADD THIS FACTION →",
			11, UI.MUTED if already else UI.BRASS))
		row.add_child(h)
		var fid: String = f["id"]
		var fname: String = f["name"]
		row.pressed.connect(func(): _confirm_add(fid, fname))
		v.add_child(row)
	if Store.factions.is_empty():
		v.add_child(UI.muted_label("No factions on this device.", 13))
	elif joinable == 0:
		v.add_child(UI.muted_label("Every faction on this device is already in this world.", 13))
	var close := UI.button("Close")
	close.pressed.connect(func(): _add_panel.visible = false)
	v.add_child(close)

func _confirm_add(fid: String, fname: String) -> void:
	var w := world()
	var n: int = w.get("faction_ids", []).size()
	confirm_dialog("Add %s to %s?" % [fname, w["name"]],
		"%s will become Player %d in %s." % [fname, n + 1, w["name"]],
		"Yes — Add This Faction",
		func():
			Store.add_faction_to_world(w["id"], fid)
			goto("world", params))

func _new_game_popup() -> void:
	var w := world()
	var region := Data.region(_selected_region)
	var owner_id := str(w.get("region_owners", {}).get(_selected_region, ""))
	var overlay := ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(UI.DEEP, 0.68)
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := UI.panel()
	panel.custom_minimum_size = Vector2(620, 0)
	center.add_child(panel)
	var v := UI.vbox(8)
	var scroll := UI.scroll(v)
	panel.add_child(scroll)
	_cap_overlay_height(scroll, v)
	v.add_child(UI.title("New Regional Game", 33))
	var region_box := UI.panel()
	var rbs: StyleBoxFlat = region_box.get_theme_stylebox("panel").duplicate()
	rbs.border_color = Color(UI.BRASS, 0.58)
	rbs.border_width_left = 3
	region_box.add_theme_stylebox_override("panel", rbs)
	region_box.add_child(UI.label(str(region.get("name", "")), 22, UI.BONE, UI.display_font()))
	v.add_child(region_box)
	v.add_child(UI.telemetry("MAP SIZE", 10, UI.MUTED))
	var size_seg := _seg(["Small", "Medium", "Large"], 1)
	v.add_child(size_seg)
	v.add_child(UI.telemetry("PLAYERS", 10, UI.MUTED))
	var selected := {}
	var msg := UI.muted_label("", 13)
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
		var colors: Array = f.get("flag_colors", [])
		var dot := ColorRect.new()
		dot.color = Color.html(str(colors[0])) if not colors.is_empty() else UI.MUTED
		dot.custom_minimum_size = Vector2(13, 13)
		row.add_child(dot)
		var name_l := UI.label(str(f["name"]).to_upper(), 20, UI.BONE, UI.display_font())
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_l)
		row.add_child(UI.chip_on("Player %d" % (w["faction_ids"].find(fid) + 1)))
		if fid == owner_id:
			row.add_child(UI.chip("Region owner"))
		v.add_child(row)
	if w.get("faction_ids", []).is_empty():
		msg.text = "No players have joined this world yet."
	elif w.get("faction_ids", []).size() == 1:
		msg.text = "Only one player has joined this world."
	v.add_child(msg)
	v.add_child(UI.telemetry("FOG OF WAR", 10, UI.MUTED))
	var fog_seg := _seg(["On", "Off"], 0)
	v.add_child(fog_seg)
	v.add_child(UI.telemetry("BATTLE MODE", 10, UI.MUTED))
	var mode_seg := _seg(["Fight", "Auto-Resolve"], 0)
	v.add_child(mode_seg)
	var row := UI.hbox(9)
	var start := UI.button("Start Game →", true)
	var refresh_start := func():
		var n := 0
		for fid in selected:
			if selected[fid].button_pressed:
				n += 1
		start.disabled = n < 2 or n > 4
		msg.text = "" if n >= 2 and n <= 4 else "Select 2–4 players."
	for fid in selected:
		selected[fid].toggled.connect(func(_on): refresh_start.call())
	refresh_start.call()
	start.pressed.connect(func():
		var chosen: Array = []
		for fid in w.get("faction_ids", []):
			if selected.has(fid) and selected[fid].button_pressed:
				chosen.append(fid)
		var sizes := ["small", "medium", "large"]
		Store.start_game(str(w["id"]), _selected_region, chosen, {
			"map_size": sizes[_seg_index(size_seg)],
			"fog": _seg_index(fog_seg) == 0,
			"battle_mode": "fight" if _seg_index(mode_seg) == 0 else "auto",
		})
		overlay.queue_free()
		goto("strategic", {"world_id": w["id"], "region_id": _selected_region}))
	row.add_child(start)
	var back := UI.button("← Back to World")
	back.pressed.connect(func(): overlay.queue_free())
	row.add_child(back)
	v.add_child(row)
	overlay.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed:
			overlay.queue_free())

func _seg(options: Array, pressed_index: int) -> Control:
	var row := UI.hbox(0)
	var group := ButtonGroup.new()
	for i in options.size():
		var b := UI.seg_button(str(options[i]))
		b.button_group = group
		b.button_pressed = i == pressed_index
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(96, 46)
		row.add_child(b)
	return row

func _seg_index(seg: Control) -> int:
	var i := 0
	for child in seg.get_children():
		if child is Button and child.button_pressed:
			return i
		i += 1
	return 0

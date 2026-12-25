extends Screen
## Main menu briefing wall, replicating mockup #screen-mainmenu:
## status strip (Command Net | Situation Display | Zulu clock + Link),
## theatre map with tag/legend/ISR inset, briefing panel, nav
## Factions (secondary) / Worlds (brass primary) / Settings (disabled),
## ticker with real campaign state. No WARTIME wordmark (mockup has none).

var _clock: Label
var _date: Label
var _feed_time: Label

func _ready() -> void:
	bg_unframed()
	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		root.add_theme_constant_override("margin_" + side, 14)
	add_child(root)
	var wall := PanelContainer.new()
	var ws := StyleBoxFlat.new()
	ws.bg_color = Color(0.078, 0.098, 0.118, 0.98)
	ws.border_color = UI.HAIRLINE
	ws.set_border_width_all(1)
	ws.set_content_margin_all(0)
	wall.add_theme_stylebox_override("panel", ws)
	root.add_child(wall)
	var v := UI.vbox(0)
	wall.add_child(v)
	v.add_child(_status_strip())
	var mid := UI.hbox(14)
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var mid_margin := MarginContainer.new()
	mid_margin.add_theme_constant_override("margin_left", 14)
	mid_margin.add_theme_constant_override("margin_right", 14)
	mid_margin.add_theme_constant_override("margin_top", 14)
	mid_margin.add_theme_constant_override("margin_bottom", 14)
	mid_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_margin.add_child(mid)
	v.add_child(mid_margin)
	mid.add_child(_map_column())
	mid.add_child(_side_column())
	v.add_child(_ticker())
	_tick_clock()
	var timer := Timer.new()
	timer.wait_time = 1.0
	timer.timeout.connect(_tick_clock)
	add_child(timer)
	timer.start()

func _status_strip() -> Control:
	var strip := UI.hbox(14)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	margin.add_child(strip)
	var brand := UI.vbox(0)
	var name_l := UI.label("Command Net", 21, UI.BONE, UI.display_bold_font())
	brand.add_child(name_l)
	brand.add_child(UI.telemetry("NORTH AMERICA THEATRE", 10, UI.MUTED))
	strip.add_child(brand)
	var centre := UI.telemetry("SITUATION DISPLAY", 11, UI.MUTED)
	centre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	centre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	strip.add_child(centre)
	var clock_box := UI.vbox(0)
	_clock = UI.label("--:--:--Z", 19, UI.BONE, UI.mono_medium_font())
	_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	clock_box.add_child(_clock)
	var date_row := UI.hbox(7)
	date_row.alignment = BoxContainer.ALIGNMENT_END
	_date = UI.telemetry("", 10, UI.MUTED)
	date_row.add_child(_date)
	var led := ColorRect.new()
	led.color = UI.GREEN
	led.custom_minimum_size = Vector2(7, 7)
	date_row.add_child(led)
	date_row.add_child(UI.telemetry("LINK", 10, UI.MUTED))
	clock_box.add_child(date_row)
	strip.add_child(clock_box)
	var wrap := UI.vbox(0)
	wrap.add_child(margin)
	wrap.add_child(UI.hairline())
	return wrap

func _tick_clock() -> void:
	var now := Time.get_datetime_dict_from_system(true)
	_clock.text = "%02d:%02d:%02dZ" % [now.hour, now.minute, now.second]
	var months := ["JAN","FEB","MAR","APR","MAY","JUN","JUL","AUG","SEP","OCT","NOV","DEC"]
	_date.text = "%02d %s %d" % [now.day, months[now.month - 1], now.year]
	if _feed_time:
		_feed_time.text = "%02d:%02dZ" % [now.hour, now.minute]

func _map_column() -> Control:
	var col := UI.vbox(6)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_stretch_ratio = 1.95
	var map_panel := PanelContainer.new()
	map_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var ms := StyleBoxFlat.new()
	ms.bg_color = UI.MAP_BG
	ms.border_color = UI.HAIRLINE
	ms.set_border_width_all(1)
	ms.set_content_margin_all(0)
	map_panel.add_theme_stylebox_override("panel", ms)
	col.add_child(map_panel)
	var stack := Control.new()
	stack.clip_contents = true
	map_panel.add_child(stack)
	var map_tex := UI.photo("res://assets/theatre-map.png", Vector2.ZERO)
	map_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	stack.add_child(map_tex)
	# Map tag top-left: real state (first world / empty state).
	var tag := PanelContainer.new()
	var ts := StyleBoxFlat.new()
	ts.bg_color = Color(0.043, 0.059, 0.078, 0.82)
	ts.border_color = UI.HAIRLINE
	ts.set_border_width_all(1)
	ts.border_width_left = 3
	ts.border_color = UI.HAIRLINE
	ts.set_content_margin_all(8)
	tag.add_theme_stylebox_override("panel", ts)
	tag.position = Vector2(12, 12)
	tag.add_child(UI.telemetry(_map_tag(), 11, UI.BONE))
	stack.add_child(tag)
	# Legend top-right.
	var legend := PanelContainer.new()
	legend.add_theme_stylebox_override("panel", ts.duplicate())
	legend.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	legend.position = Vector2(-132, 12)
	legend.custom_minimum_size = Vector2(120, 0)
	var lv := UI.vbox(7)
	legend.add_child(lv)
	for spec in [["FRIENDLY", UI.BLUE], ["HOSTILE", UI.RED],
			["LAST KNOWN", UI.AMBER], ["FRONTLINE", UI.AMBER]]:
		var row := UI.hbox(8)
		var sw := ColorRect.new()
		sw.color = Color(spec[1], 0.25)
		sw.custom_minimum_size = Vector2(20, 13)
		row.add_child(sw)
		row.add_child(UI.telemetry(spec[0], 10, UI.MUTED))
		lv.add_child(row)
	stack.add_child(legend)
	# ISR inset bottom-left.
	var isr := PanelContainer.new()
	var isr_style := StyleBoxFlat.new()
	isr_style.bg_color = UI.DEEP
	isr_style.border_color = Color(UI.BONE, 0.35)
	isr_style.set_border_width_all(1)
	isr_style.set_content_margin_all(0)
	isr.add_theme_stylebox_override("panel", isr_style)
	isr.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	isr.position = Vector2(12, -162)
	isr.custom_minimum_size = Vector2(196, 147)
	var isr_stack := Control.new()
	isr_stack.clip_contents = true
	isr.add_child(isr_stack)
	var isr_tex := UI.photo("res://assets/isr-midwest.webp", Vector2.ZERO)
	isr_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	isr_stack.add_child(isr_tex)
	var cap := UI.hbox(8)
	cap.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	cap.offset_left = 10
	cap.offset_right = -10
	cap.offset_top = -26
	cap.offset_bottom = -6
	cap.add_child(UI.telemetry("ISR · MIDWEST", 10, UI.BRASS))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cap.add_child(sp)
	_feed_time = UI.telemetry("", 10, UI.BONE)
	cap.add_child(_feed_time)
	isr_stack.add_child(cap)
	stack.add_child(isr)
	var credit := UI.telemetry("© OPENSTREETMAP CONTRIBUTORS", 10, UI.FAINT)
	credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	col.add_child(credit)
	return col

func _map_tag() -> String:
	if Store.worlds.is_empty():
		return "NO WORLDS ON THIS DEVICE"
	var w: Dictionary = Store.worlds[0]
	return str(w["name"]).to_upper()

func _side_column() -> Control:
	var col := UI.vbox(14)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_stretch_ratio = 1.0
	col.custom_minimum_size = Vector2(300, 0)
	var brief := UI.panel()
	col.add_child(brief)
	var bv := UI.vbox(8)
	brief.add_child(bv)
	var head := UI.hbox(8)
	var sq := ColorRect.new()
	sq.color = UI.BRASS
	sq.custom_minimum_size = Vector2(8, 8)
	head.add_child(sq)
	head.add_child(UI.telemetry("BRIEFING", 11, UI.MUTED))
	bv.add_child(head)
	bv.add_child(UI.hairline())
	bv.add_child(UI.title(_briefing_address(), 27))
	bv.add_child(UI.label(_briefing_line(), 15, Color(0.788, 0.831, 0.867)))
	for f in Store.factions.slice(0, 3):
		var row := UI.hbox(11)
		var colors: Array = f.get("flag_colors", [])
		var dot := ColorRect.new()
		dot.color = Color.html(str(colors[0])) if not colors.is_empty() else UI.MUTED
		dot.custom_minimum_size = Vector2(9, 9)
		row.add_child(dot)
		var info := UI.vbox(0)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(UI.label(str(f["name"]).to_upper(), 17, UI.BONE, UI.display_font()))
		info.add_child(UI.muted_label(_faction_regions(f), 13))
		row.add_child(info)
		row.add_child(UI.telemetry("%d GOLD" % int(f.get("gold", 0)), 12, UI.BONE))
		bv.add_child(row)
	if Store.factions.is_empty():
		bv.add_child(UI.muted_label("No factions on this device.", 13))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spacer)
	# Nav order per mockup: Factions, Worlds (primary), Settings.
	var factions_btn := _nav_button("Factions",
		"%d on this device" % Store.factions.size(), false)
	factions_btn.pressed.connect(func(): goto("factions"))
	col.add_child(factions_btn)
	var worlds_btn := _nav_button("Worlds",
		"%d worlds" % Store.worlds.size(), true)
	worlds_btn.pressed.connect(func(): goto("worlds"))
	col.add_child(worlds_btn)
	var settings_btn := _nav_button("Settings", "Text size", false)
	settings_btn.pressed.connect(func(): goto("settings"))
	col.add_child(settings_btn)
	return col

func _nav_button(title_text: String, sub: String, primary: bool) -> Button:
	var b := UI.button("", primary)
	b.custom_minimum_size = Vector2(0, 72)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var row := UI.hbox(15)
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 18
	row.offset_right = -18
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var info := UI.vbox(0)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	var t := UI.label(title_text.to_upper(), 25,
		UI.SIGNAL_INK if primary else UI.BONE, UI.display_bold_font())
	info.add_child(t)
	if sub != "":
		info.add_child(UI.label(sub, 13,
			Color(0.29, 0.22, 0.059) if primary else UI.MUTED))
	row.add_child(info)
	if title_text == "Factions":
		for f in Store.factions.slice(0, 3):
			row.add_child(UI.flag(f.get("flag_colors", []), Vector2(22, 15), str(f.get("flag_symbol", "star"))))
	row.add_child(UI.label("→", 21,
		UI.SIGNAL_INK if primary else UI.MUTED, UI.mono_font()))
	b.add_child(row)
	return b

func _briefing_address() -> String:
	if Store.worlds.is_empty():
		return "Commander"
	return "Commander — %s" % str(Store.worlds[0]["name"])

func _briefing_line() -> String:
	if Store.worlds.is_empty():
		return "No worlds on this device."
	var w: Dictionary = Store.worlds[0]
	return "%s. %d factions, %d regions held." % [w["name"],
		w.get("faction_ids", []).size(), w.get("region_owners", {}).size()]

func _faction_regions(f: Dictionary) -> String:
	var names := []
	for w in Store.worlds:
		for region_id in w.get("region_owners", {}):
			if w["region_owners"][region_id] == f["id"]:
				names.append(str(Data.region(region_id).get("name", region_id)))
	return " · ".join(names) if not names.is_empty() else "No regions held"

func _ticker() -> Control:
	var wrap := UI.vbox(0)
	wrap.add_child(UI.hairline())
	var items := []
	for w in Store.worlds:
		items.append("▸ %s — %d FACTIONS · %d REGIONS HELD" % [
			str(w["name"]).to_upper(), w.get("faction_ids", []).size(),
			w.get("region_owners", {}).size()])
	if items.is_empty():
		items.append("▸ NO WORLDS ON THIS DEVICE")
	items.append("▸ %d FACTIONS ON DEVICE" % Store.factions.size())
	var label := UI.telemetry("   ".join(items), 11, UI.MUTED)
	label.clip_text = true
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 9)
	margin.add_theme_constant_override("margin_bottom", 9)
	margin.add_child(label)
	wrap.add_child(margin)
	return wrap

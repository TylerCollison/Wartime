extends Screen
## Strategic shell, mockup #screen-strategic: full-bleed hex stage,
## 4 HUD chips top (region/fog, player/turn, Materials, ✕ Exit to
## World), bottom bar Inspect / Construction / Recruit Squad /
## Destroy Building / End Turn (brass). Overlays: Construction, Recruit,
## Hex Details, Turn Economy, Fog of War, Destroy, Contact,
## Auto-Resolve, Pass Device. Game logic lands in M1; shell data is
## labelled by real region/world state where available.

const HexBoardScript := preload("res://scripts/ui/hex_board.gd")

var _materials := 500
var _fog_on := true

func _ready() -> void:
	bg_unframed()
	var w := world()
	var region := Data.region(str(params.get("region_id", "midwest")))
	var stage := PanelContainer.new()
	stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage.offset_left = 10
	stage.offset_right = -10
	stage.offset_top = 10
	stage.offset_bottom = -10
	var ss := StyleBoxFlat.new()
	ss.bg_color = Color(0.031, 0.067, 0.102)
	ss.border_color = UI.HAIRLINE
	ss.set_border_width_all(1)
	ss.set_content_margin_all(0)
	stage.add_theme_stylebox_override("panel", ss)
	add_child(stage)
	var stack := Control.new()
	stack.clip_contents = true
	stage.add_child(stack)
	var board = HexBoardScript.new()
	board.set_anchors_preset(Control.PRESET_FULL_RECT)
	board.map_path = "res://assets/maps/%s.webp" % str(region.get("id", "midwest")).replace("_", "-")
	board.fog_on = _fog_on
	stack.add_child(board)
	# HUD chips
	var hud := UI.hbox(7)
	hud.set_anchors_preset(Control.PRESET_TOP_WIDE)
	hud.offset_left = 10
	hud.offset_right = -10
	hud.offset_top = 10
	stack.add_child(hud)
	var fog_chip := _hud_chip("%s · Medium density · Fog %s ⓘ" % [
		region.get("name", ""), "ON" if _fog_on else "OFF"])
	fog_chip.pressed.connect(_fog_overlay)
	hud.add_child(fog_chip)
	var player_name := "Player 1"
	if not w.get("faction_ids", []).is_empty():
		player_name = "P1 " + str(Store.faction_by_id(str(w["faction_ids"][0])).get("name", ""))
	hud.add_child(_hud_label("%s — Turn 1" % player_name))
	var materials_chip := _hud_chip("Materials %d ⓘ" % _materials)
	materials_chip.pressed.connect(_economy_overlay)
	hud.add_child(materials_chip)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(spacer)
	var exit_btn := _hud_chip("✕ Exit to World")
	exit_btn.name = "BackButton"
	exit_btn.pressed.connect(func(): router.go_back("world", {"world_id": w["id"]}))
	hud.add_child(exit_btn)
	# Bottom bar
	var bar := PanelContainer.new()
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_left = 10
	bar.offset_right = -10
	bar.offset_top = -76
	bar.offset_bottom = -10
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color(0.043, 0.059, 0.078, 0.92)
	bs.border_color = UI.HAIRLINE
	bs.set_border_width_all(1)
	bs.set_content_margin_all(10)
	bar.add_theme_stylebox_override("panel", bs)
	stack.add_child(bar)
	var actions := UI.hbox(9)
	bar.add_child(actions)
	var inspect := UI.button("Inspect")
	inspect.pressed.connect(_inspect_overlay)
	actions.add_child(inspect)
	var construction := UI.button("Construction", true)
	construction.pressed.connect(_construction_overlay)
	actions.add_child(construction)
	var recruit := UI.button("Recruit Squad", true)
	recruit.pressed.connect(_recruit_overlay)
	actions.add_child(recruit)
	var destroy := UI.warn_button("Destroy Building")
	destroy.pressed.connect(_destroy_overlay)
	actions.add_child(destroy)
	var bar_spacer := Control.new()
	bar_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(bar_spacer)
	var end_turn := UI.button("End Turn → Pass Device" if _fog_on else "End Turn → P2", true)
	end_turn.pressed.connect(_pass_overlay)
	actions.add_child(end_turn)

func _hud_chip(text: String) -> Button:
	var b := UI.button(text)
	b.custom_minimum_size = Vector2(b.custom_minimum_size.x, 38)
	return b

func _hud_label(text: String) -> Control:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.043, 0.059, 0.078, 0.88)
	s.border_color = UI.HAIRLINE
	s.set_border_width_all(1)
	s.border_width_left = 3
	s.content_margin_left = 11
	s.content_margin_right = 11
	s.content_margin_top = 7
	s.content_margin_bottom = 7
	p.add_theme_stylebox_override("panel", s)
	p.add_child(UI.telemetry(text.to_upper(), 11, UI.BONE))
	return p

func _close_row(overlay: Control, label_text: String = "Close") -> Control:
	var row := UI.hbox(9)
	var close := UI.button(label_text)
	close.name = "OverlayClose"
	close.pressed.connect(func(): overlay.queue_free())
	row.add_child(close)
	return row

func _fog_overlay() -> void:
	var parts := overlay_sheet(480)
	var v: VBoxContainer = parts[1]
	v.add_child(UI.title("Fog of War", 33))
	for row in [["Squad", "2"], ["Recon / Drone squad", "3"], ["Building", "1"],
			["HQ", "2"], ["Radar", "4"], ["On hills", "+1"]]:
		var h := UI.hbox(12)
		var l := UI.label(row[0], 14)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(UI.label(row[1], 14, UI.BONE, UI.mono_font()))
		v.add_child(h)
	v.add_child(UI.hairline())
	for row in [["Visible", "Live — terrain, owner, building, detected squads"],
			["Explored", "Last seen — terrain, owner, building, ? squad"],
			["Unexplored", "Nothing"],
			["Forest / Urban", "Squad concealed — detected adjacent to a squad, by Drone within 2, or by Radar"]]:
		v.add_child(UI.wrap_label("%s — %s" % [row[0], row[1]], 13, UI.MUTED))
	v.add_child(_close_row(parts[0]))

func _economy_overlay() -> void:
	var parts := overlay_sheet(560)
	var v: VBoxContainer = parts[1]
	v.add_child(UI.title("Turn Economy", 33))
	v.add_child(UI.label("BALANCE: %d Materials · Started this game at 500 · Resets next game" % _materials,
		13, UI.BONE, UI.mono_font()))
	for row in [["HQ income", "+100"], ["Unit upkeep", "0"], ["Net", "+100"]]:
		var h := UI.hbox(12)
		var l := UI.label(row[0], 14)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(UI.label(row[1], 14, UI.BONE, UI.mono_font()))
		v.add_child(h)
	v.add_child(_close_row(parts[0]))

func _inspect_overlay() -> void:
	var parts := overlay_sheet(640)
	var v: VBoxContainer = parts[1]
	v.add_child(UI.title("Hex Details", 33))
	v.add_child(UI.chip_on("Visible"))
	v.add_child(UI.label("Hex type: Open", 14))
	v.add_child(UI.label("Ownership: Unclaimed — no owner", 14))
	v.add_child(UI.title("Building", 19))
	v.add_child(UI.muted_label("No building on this hex.", 13))
	v.add_child(UI.title("Squad", 19))
	v.add_child(UI.muted_label("No squad on this hex.", 13))
	v.add_child(_close_row(parts[0]))

func _construction_overlay() -> void:
	var parts := overlay_sheet(560)
	var v: VBoxContainer = parts[1]
	v.add_child(UI.title("Construction", 33))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 9)
	grid.add_theme_constant_override("v_separation", 9)
	v.add_child(grid)
	for building in Data.buildings:
		if str(building["id"]) == "hq":
			continue
		var b := UI.button("%s — %d Mat" % [building["name"],
			int(building.get("materials_cost", 0))])
		b.custom_minimum_size = Vector2(b.custom_minimum_size.x, 58)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(func(): parts[0].queue_free())
		grid.add_child(b)
	v.add_child(_close_row(parts[0]))

func _recruit_overlay() -> void:
	var parts := overlay_sheet(640)
	var v: VBoxContainer = parts[1]
	v.add_child(UI.title("Recruit Squad", 33))
	var w := world()
	var faction := {}
	if not w.get("faction_ids", []).is_empty():
		faction = Store.faction_by_id(str(w["faction_ids"][0]))
	if faction.is_empty() or faction.get("squads", []).is_empty():
		v.add_child(UI.wrap_label("This faction has no squads yet — build squads in the Squad Editor (via the Faction Editor) before it can recruit anything in a game.", 13, UI.MUTED))
	else:
		for squad in faction["squads"]:
			var row := UI.hbox(12)
			var name_l := UI.label("Squad \"%s\" — %d units" % [squad["name"],
				squad.get("units", []).size()], 19, UI.BONE, UI.display_font())
			name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(name_l)
			row.add_child(UI.button("Recruit Squad", true))
			v.add_child(row)
	v.add_child(_close_row(parts[0]))

func _destroy_overlay() -> void:
	var parts := overlay_sheet(560, true)
	var overlay: Control = parts[0]
	var v: VBoxContainer = parts[1]
	v.add_child(UI.title("Destroy Building?", 33))
	v.add_child(UI.label("Destroy the building?", 14))
	var row := UI.hbox(9)
	var yes := UI.warn_button("Yes — Destroy It")
	yes.pressed.connect(func(): overlay.queue_free())
	row.add_child(yes)
	var no := UI.button("Cancel — Keep It")
	no.name = "OverlayClose"
	no.pressed.connect(func(): overlay.queue_free())
	row.add_child(no)
	v.add_child(row)

func _pass_overlay() -> void:
	var overlay := ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(UI.DEEP, 0.9)
	add_child(overlay)
	var map_tex := UI.photo("res://assets/theatre-map.png", Vector2.ZERO)
	map_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_tex.modulate = Color(1, 1, 1, 0.25)
	overlay.add_child(map_tex)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := UI.panel()
	panel.custom_minimum_size = Vector2(560, 0)
	center.add_child(panel)
	var v := UI.vbox(12)
	panel.add_child(v)
	var eyebrow := UI.telemetry("PASS DEVICE · FOG OF WAR", 12, UI.MUTED)
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(eyebrow)
	var title_l := UI.title("Hand to Player 2", 48)
	title_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title_l)
	var show := UI.button("I'm Player 2 — Show My Turn", true)
	show.name = "OverlayClose"
	show.pressed.connect(func(): overlay.queue_free())
	v.add_child(show)

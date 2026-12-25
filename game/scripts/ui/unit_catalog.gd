extends Screen
## Unit catalog, mockup #screen-catalog: header card (title, adding-to
## sub, ← Back to Squad Editor, chips), unit cards (photo 152, status +
## squad-cost chips, name, meta, View Details →). Locked units viewable.

func _ready() -> void:
	bg()
	var f := faction()
	var squad := Store.squad_by_id(f["id"], str(params.get("squad_id", "")))
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox(12)
	root.add_child(UI.scroll(v))
	var header := UI.panel()
	v.add_child(header)
	var hv := UI.vbox(8)
	header.add_child(hv)
	var head := UI.hbox(12)
	var title_box := UI.vbox(2)
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_child(UI.title("Unit Catalog", 27))
	var cost := 0
	for entry in squad.get("units", []):
		cost += int(Data.unit(str(entry["unit_id"])).get("squad_cost", 0))
	title_box.add_child(UI.muted_label(
		"Adding to squad \"%s\" (%s) — currently %d / 6 units · squad cost %d / 20. Select any unit to see its full details before adding it." % [
			squad.get("name", ""), f.get("name", ""),
			squad.get("units", []).size(), cost], 13))
	head.add_child(title_box)
	var back := UI.button("← Back to Squad Editor")
	back.name = "BackButton"
	back.pressed.connect(func(): router.go_back("squads", {"faction_id": f["id"]}))
	head.add_child(back)
	hv.add_child(head)
	var chips := UI.hbox(6)
	chips.add_child(UI.chip_on("Select any unit for full details"))
	chips.add_child(UI.chip("Researched units can be added"))
	chips.add_child(UI.chip("Locked units are view-only — buy their tech to add them"))
	hv.add_child(chips)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	v.add_child(grid)
	for unit in Data.units:
		grid.add_child(_unit_card(f, squad, unit))

func _unit_card(f: Dictionary, squad: Dictionary, unit: Dictionary) -> Control:
	var card := UI.button("")
	card.custom_minimum_size = Vector2(280, 444)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.alignment = HORIZONTAL_ALIGNMENT_LEFT
	card.pressed.connect(func(): goto("unit_details", {
		"faction_id": f["id"], "squad_id": squad["id"], "unit_id": unit["id"]}))
	var v := UI.vbox(8)
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 12
	v.offset_right = -12
	v.offset_top = 12
	v.offset_bottom = -12
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(v)
	var photo := UI.subject_photo("res://assets/photos/" + str(unit.get("image", "")),
		Vector2(0, 208))
	v.add_child(photo)
	var chips := HFlowContainer.new()
	chips.add_theme_constant_override("h_separation", 6)
	chips.add_theme_constant_override("v_separation", 6)
	var gate := str(unit.get("tech_gate", ""))
	if gate == "":
		chips.add_child(UI.chip_on("Starting unit — no tech required"))
	elif gate in f.get("owned_techs", []):
		chips.add_child(UI.chip_on("Researched — %s owned" % Data.tech(gate).get("name", gate)))
	else:
		chips.add_child(UI.chip_miss("Locked — buy %s (%d Gold)" % [
			Data.tech(gate).get("name", gate), int(Data.tech(gate).get("gold_cost", 0))]))
	chips.add_child(UI.chip("Squad cost %d" % int(unit.get("squad_cost", 0))))
	v.add_child(chips)
	v.add_child(UI.title(str(unit["name"]), 25))
	var building := str(Data.building(str(unit.get("required_building", ""))).get("name", ""))
	# Price the default loadout (first weapon + light/standard
	# armour) the unit is actually added with, not the bare base
	# cost (Tyler M2.4: catalog said 180, squad editor charged 160).
	var default_entry := GameModel.default_entry(str(unit.get("id", "")))
	var meta := "Hex Move %d · Battle Move %d · HP %d · %d Materials · Upkeep %d/turn · Needs: %s" % [
		int(unit.get("hex_move", 0)), int(unit.get("battle_move", 0)),
		GameModel.unit_max_hp(default_entry),
		GameModel.unit_value(default_entry),
		GameModel.unit_upkeep(default_entry), building]
	var transport: Dictionary = unit.get("transport", {})
	if transport.get("is_transport", false):
		meta += " · Transport (carries up to %d infantry)" % int(transport.get("transport_capacity", 0))
	if str(unit.get("category", "")) == "aircraft":
		meta += " · Cannot capture or hold hexes"
	v.add_child(UI.wrap_label(meta, 13, UI.MUTED))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(spacer)
	v.add_child(UI.telemetry("VIEW DETAILS →", 11, UI.BRASS))
	# Card height follows content (Tyler M0.5: text cut off). The
	# fluid photo grows taller as cards widen (wide phone aspect),
	# but the vbox is anchored inside the button and does not drive
	# the button's minimum size — so sync the card minimum to the
	# content minimum whenever the photo resizes.
	var sync_height := func():
		if photo.size.x < 200.0:
			return
		# Photo (fluid 3:2) + chips (<=2 rows) + title + meta
		# (<=2 lines) + view-details + separations/padding.
		var need := photo.custom_minimum_size.y + 236.0
		if absf(card.custom_minimum_size.y - need) > 1.0:
			card.custom_minimum_size.y = maxf(need, 444.0)
	photo.resized.connect(sync_height)
	sync_height.call_deferred()
	# Whole card is the tap target (Tyler M2.3): no child may eat
	# a tap anywhere on the unit box.
	UI.make_mouse_transparent(card)
	return card

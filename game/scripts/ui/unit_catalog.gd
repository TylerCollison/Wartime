extends Screen
## Unit Catalog: stats-only cards, no per-unit description. Opens only
## from the Squad Editor Add button.

func _ready() -> void:
	bg()
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox()
	root.add_child(v)
	v.add_child(header("Unit Catalog", "squads", {"faction_id": params.get("faction_id", "")}))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	v.add_child(UI.scroll(grid))
	var f := faction()
	var owned: Array = f.get("owned_techs", [])
	for unit in Data.units:
		grid.add_child(_card(unit, owned))

func _card(unit: Dictionary, owned: Array) -> Control:
	var panel := UI.panel()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := UI.vbox(8)
	panel.add_child(v)
	var img := str(unit.get("image", ""))
	v.add_child(UI.photo("res://assets/photos/" + img.get_file() if img != "" else "",
		Vector2(0, 150)))
	v.add_child(UI.title(str(unit.get("name", "")), 28))
	v.add_child(UI.telemetry("HP %s  ·  HEX %s  ·  BATTLE %s" % [
		int(unit.get("hp", 0)), int(unit.get("hex_move", 0)), int(unit.get("battle_move", 0))], 15))
	v.add_child(UI.telemetry("COST %s  ·  %s MATERIALS  ·  UPKEEP %s" % [
		int(unit.get("squad_cost", 0)), int(unit.get("materials_cost", 0)), int(unit.get("upkeep", 0))], 15))
	var gate := str(unit.get("tech_gate", ""))
	if gate != "" and gate not in owned:
		v.add_child(UI.chip("Requires " + str(Data.tech(gate).get("name", gate)), UI.RED))
	var details := UI.button("Details")
	details.pressed.connect(func():
		var p := params.duplicate()
		p["unit_id"] = unit["id"]
		goto("unit_details", p))
	v.add_child(details)
	return panel

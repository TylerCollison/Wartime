extends Screen
## Deployment shell (M0): attacker unit-selection manifest. Battle
## mechanics are M3. No explanatory text.

func _ready() -> void:
	bg("res://assets/isr-midwest.webp")
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox()
	root.add_child(v)
	v.add_child(header("Deployment", "strategic", params))
	var list := UI.vbox()
	v.add_child(UI.scroll(list))
	var shown := 0
	for f in Store.factions:
		for squad in f.get("squads", []):
			for inst in squad.get("units", []):
				shown += 1
				var unit := Data.by_id(str(inst.get("unit_id", "")))
				var row := UI.hbox(14)
				var check := CheckBox.new()
				check.button_pressed = true
				row.add_child(check)
				var img := str(unit.get("image", ""))
				row.add_child(UI.photo("res://assets/photos/" + img.get_file() if img != "" else "",
					Vector2(96, 64)))
				var name_l := UI.label(str(unit.get("name", "")), 22)
				name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				row.add_child(name_l)
				row.add_child(UI.telemetry("HP %s  ·  BATTLE MOVE %s" % [
					int(unit.get("hp", 0)), int(unit.get("battle_move", 0))], 15))
				list.add_child(row)
	if shown == 0:
		# Seed manifest from starting units so the shell is inspectable.
		for unit in Data.units:
			if unit.get("starting", false):
				var row := UI.hbox(14)
				var check := CheckBox.new()
				check.button_pressed = true
				row.add_child(check)
				var img := str(unit.get("image", ""))
				row.add_child(UI.photo("res://assets/photos/" + img.get_file() if img != "" else "",
					Vector2(96, 64)))
				var name_l := UI.label(str(unit.get("name", "")), 22)
				name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				row.add_child(name_l)
				row.add_child(UI.telemetry("HP %s  ·  BATTLE MOVE %s" % [
					int(unit.get("hp", 0)), int(unit.get("battle_move", 0))], 15))
				list.add_child(row)
	var row := UI.hbox()
	var start := UI.button("Start Battle", true)
	start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start.pressed.connect(func(): goto("tactical_battle", params))
	row.add_child(start)
	var retreat := UI.button("Retreat")
	retreat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	retreat.pressed.connect(func(): goto("strategic", params))
	row.add_child(retreat)
	v.add_child(row)

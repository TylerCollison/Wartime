extends Screen
## Tactical Battle shell (M0): square grid frame + unit panel.
## Battle mechanics (2 AP, cover, overwatch) are M3.

func _ready() -> void:
	bg("res://assets/isr-midwest.webp")
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox()
	root.add_child(v)
	v.add_child(header("Tactical Battle", "strategic", params))

	var mid := UI.hbox(20)
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(mid)

	var grid := GridContainer.new()
	grid.columns = 8
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(grid)
	for i in 64:
		var cell := PanelContainer.new()
		cell.custom_minimum_size = Vector2(72, 72)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var s := StyleBoxFlat.new()
		s.bg_color = Color(0.14, 0.16, 0.13, 0.75) if (i % 8 + i / 8) % 2 == 0 else Color(0.11, 0.13, 0.11, 0.75)
		s.border_color = UI.HAIRLINE
		s.set_border_width_all(1)
		cell.add_theme_stylebox_override("panel", s)
		grid.add_child(cell)

	var side := UI.panel()
	side.custom_minimum_size = Vector2(340, 0)
	mid.add_child(side)
	var sv := UI.vbox()
	side.add_child(sv)
	sv.add_child(UI.telemetry("SELECTED UNIT", 15, UI.BRASS))
	var unit: Dictionary = Data.units[0] if not Data.units.is_empty() else {}
	var img := str(unit.get("image", ""))
	sv.add_child(UI.photo("res://assets/photos/" + img.get_file() if img != "" else "",
		Vector2(0, 200)))
	sv.add_child(UI.title(str(unit.get("name", "")), 32))
	sv.add_child(UI.telemetry("AP 2  ·  HP %s  ·  BATTLE MOVE %s" % [
		int(unit.get("hp", 0)), int(unit.get("battle_move", 0))], 15))
	for action in ["Move", "Fire", "Overwatch"]:
		var b := UI.button(action)
		b.disabled = true  # battle mechanics are M3
		sv.add_child(b)
	var retreat := UI.button("Retreat", true)
	retreat.pressed.connect(func(): goto("strategic", params))
	sv.add_child(retreat)

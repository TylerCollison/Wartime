extends Screen
## Tactical battle shell, mockup #screen-battle: ISR backdrop, board
## card (Urban · 12 × 9 grid, legend) + selected card (photo, weapon /
## skill / armour, AP bars, target table, Move + Shoot primary,
## Overwatch / Hunker secondary, Retreat warn). Logic is M3.

func _ready() -> void:
	bg("res://assets/isr-midwest.webp")
	var root := UI.screen_root()
	add_child(root)
	var mid := UI.hbox(16)
	root.add_child(mid)
	var board_card := UI.panel()
	board_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_card.size_flags_stretch_ratio = 1.65
	mid.add_child(board_card)
	var bv := UI.vbox(8)
	board_card.add_child(bv)
	bv.add_child(UI.title("Tactical Battle", 27))
	bv.add_child(UI.title("Urban · 12 × 9", 19))
	bv.add_child(_grid())
	var legend := UI.hbox(12)
	legend.add_child(UI.muted_label("Building = full cover", 12))
	legend.add_child(UI.muted_label("Trees = half cover", 12))
	legend.add_child(UI.muted_label("Brass outline = move range (2 AP)", 12))
	bv.add_child(legend)
	var selected := UI.panel()
	selected.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	selected.size_flags_stretch_ratio = 0.95
	mid.add_child(selected)
	var sv := UI.vbox(8)
	selected.add_child(sv)
	sv.add_child(UI.title("Selected: Rifleman", 27))
	sv.add_child(UI.photo_frame("res://assets/photos/unit-infantry.webp",
		Vector2(330, 220), "Rifleman", "FRIENDLY"))
	sv.add_child(UI.label("Weapon: M4 Carbine · Skill: Marksman · Armour: Medium plates", 14))
	var ap_row := UI.hbox(10)
	ap_row.add_child(UI.label("Action Points", 14))
	for i in 2:
		var bar := ColorRect.new()
		bar.color = UI.BRASS
		bar.custom_minimum_size = Vector2(28, 10)
		ap_row.add_child(bar)
	sv.add_child(ap_row)
	sv.add_child(UI.label("Battle Move 4 tiles / AP · HP 10/10", 13, UI.BONE, UI.mono_font()))
	for row in [["Enemy Rifleman (in building)", "51%", "Urban cover −15%, range 5"],
			["Enemy Recon Scout (open, flanked)", "66%", "No cover — flanking negates cover"],
			["Enemy IFV (front)", "—", "Rifle dmg 1 vs armour, cannot target air"]]:
		var h := UI.hbox(10)
		var target := UI.wrap_label(row[0], 13, UI.BONE)
		target.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(target)
		h.add_child(UI.label(row[1], 13, UI.BONE, UI.mono_font()))
		h.add_child(UI.wrap_label(row[2], 12, UI.MUTED))
		sv.add_child(h)
	var actions := UI.hbox(9)
	actions.add_child(UI.button("Move", true))
	actions.add_child(UI.button("Shoot", true))
	actions.add_child(UI.button("Overwatch"))
	actions.add_child(UI.button("Hunker"))
	var retreat := UI.warn_button("Retreat")
	retreat.name = "BackButton"
	retreat.pressed.connect(func(): router.go_back("strategic", params))
	actions.add_child(retreat)
	sv.add_child(actions)

func _grid() -> Control:
	var grid := GridContainer.new()
	grid.columns = 12
	grid.add_theme_constant_override("h_separation", 2)
	grid.add_theme_constant_override("v_separation", 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var units := {13: UI.BLUE, 25: UI.BLUE, 37: UI.BLUE, 70: UI.RED, 82: UI.RED}
	for i in 108:
		var cell := PanelContainer.new()
		cell.custom_minimum_size = Vector2(44, 44)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var s := StyleBoxFlat.new()
		var roll := rng.randf()
		s.bg_color = Color(0.13, 0.18, 0.16) if roll < 0.12 else (
			Color(0.22, 0.25, 0.29) if roll < 0.22 else Color(0.16, 0.19, 0.15))
		s.border_color = Color(UI.MUTED, 0.13)
		s.set_border_width_all(1)
		if units.has(i):
			s.border_color = units[i]
			s.set_border_width_all(3)
		if i == 13:
			s.border_color = UI.BRASS
		cell.add_theme_stylebox_override("panel", s)
		grid.add_child(cell)
	return grid

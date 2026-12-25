extends Screen
## Game results, mockup #screen-results: header (title, sub,
## Spend Gold — Technology → primary, ← Back to World secondary),
## player cards with Gold breakdown rows, total, balance line.
## No "How Gold is earned" section (removed at Tyler's direction).

func _ready() -> void:
	bg()
	var w := world()
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox(14)
	root.add_child(UI.scroll(v))
	var head := UI.hbox(12)
	var title_box := UI.vbox(2)
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_child(UI.title("Game Results", 34))
	title_box.add_child(UI.muted_label(str(w.get("name", "")), 13))
	head.add_child(title_box)
	var spend := UI.button("Spend Gold — Technology →", true)
	spend.pressed.connect(func():
		# Technology is reached via the Faction Editor (router rule);
		# land on Factions so the player picks whose Gold to spend.
		goto("factions"))
	head.add_child(spend)
	var back := UI.button("← Back to World")
	back.name = "BackButton"
	back.pressed.connect(func(): router.go_back("world", {"world_id": w["id"]}))
	head.add_child(back)
	v.add_child(head)
	v.add_child(UI.hairline())
	var results: Dictionary = w.get("last_results", {})
	if results.is_empty():
		var empty := UI.panel()
		var ev := UI.vbox(8)
		empty.add_child(ev)
		ev.add_child(UI.title("No game results yet", 27))
		ev.add_child(UI.muted_label("Finish a game in this world to see Gold earned here.", 13))
		v.add_child(empty)
		return
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	v.add_child(grid)
	var places := ["1st", "2nd", "3rd", "4th"]
	var entries: Array = results.get("entries", [])
	for i in entries.size():
		grid.add_child(_result_card(entries[i], places[i], i == 0))

func _result_card(entry: Dictionary, place: String, winner: bool) -> Control:
	var f := Store.faction_by_id(str(entry.get("faction_id", "")))
	var card := UI.panel()
	if winner:
		var s: StyleBoxFlat = card.get_theme_stylebox("panel").duplicate()
		s.border_color = Color(UI.BRASS, 0.75)
		card.add_theme_stylebox_override("panel", s)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := UI.vbox(8)
	card.add_child(v)
	var head := UI.hbox(11)
	head.add_child(UI.label(place, 34, UI.BRASS if winner else UI.MUTED,
		UI.display_bold_font()))
	head.add_child(UI.flag(f.get("flag_colors", []), Vector2(44, 28), str(f.get("flag_symbol", "star"))))
	var name_l := UI.title(str(f.get("name", entry.get("name", ""))), 22)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(name_l)
	head.add_child(UI.chip_on("Winner") if winner else UI.chip("Runner-up"))
	v.add_child(head)
	v.add_child(UI.hairline())
	var total := int(entry.get("total", 0))
	var summed := 0
	for row in [["Placement", int(entry.get("placement_gold", 0))],
			["Territory", int(entry.get("territory_gold", 0))],
			["Destruction", int(entry.get("destruction_gold", 0))],
			["Special buildings", int(entry.get("special_gold", 0))]]:
		summed += row[1]
		var h := UI.hbox(12)
		var l := UI.label(row[0], 13, UI.BONE, UI.text_medium_font())
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(UI.label(str(row[1]), 14, UI.BONE, UI.mono_font()))
		v.add_child(h)
		v.add_child(UI.hairline())
	if total == 0:
		total = summed  # pre-M1.1 results entries have no total
	var total_row := UI.hbox(12)
	var tl := UI.title("Gold earned", 19)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	total_row.add_child(tl)
	total_row.add_child(UI.label("+%d" % total, 30, UI.BRASS, UI.mono_font()))
	v.add_child(total_row)
	v.add_child(UI.muted_label("Balance %d → %d Gold" % [
		int(entry.get("balance_before", 0)), int(entry.get("balance_after", 0))], 13))
	return card

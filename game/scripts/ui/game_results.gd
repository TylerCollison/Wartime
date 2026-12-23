extends Screen
## Game Results: per-player Gold breakdown. No "How Gold is earned"
## section. M0 shows the world's stored last results, or the mockup
## example shape when none exist yet.

func _ready() -> void:
	bg()
	var w := world()
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox()
	root.add_child(v)
	v.add_child(header("Game Results", "world", {"world_id": w.get("id", "")}))

	var results: Array = w.get("last_results", {}).get("players", []) \
		if w.get("last_results", {}) is Dictionary else []
	var list := UI.vbox()
	v.add_child(UI.scroll(list))
	if results.is_empty():
		list.add_child(UI.label("No completed games in this world.", 22, UI.MUTED))
	for r in results:
		var f := Store.faction_by_id(str(r.get("faction_id", "")))
		var panel := UI.panel()
		var pv := UI.vbox(6)
		panel.add_child(pv)
		pv.add_child(UI.title("%s — %s" % [r.get("placement", ""), f.get("name", "")], 30))
		pv.add_child(UI.telemetry(
			"PLACEMENT %d  ·  TERRITORY %d  ·  DESTRUCTION %d  ·  SPECIAL BUILDINGS %d" % [
				int(r.get("placement_gold", 0)), int(r.get("territory_gold", 0)),
				int(r.get("destruction_gold", 0)), int(r.get("special_gold", 0))], 15))
		pv.add_child(UI.label("+%d Gold  ·  Balance %d" % [
			int(r.get("total_gold", 0)), int(f.get("gold", 0))], 22, UI.BRASS))
		list.add_child(panel)

	if not Store.factions.is_empty():
		var spend := UI.button("Spend Gold — Technology", true)
		# Technology is router-locked to the Faction Editor; route via it.
		spend.pressed.connect(func(): goto("factions"))
		v.add_child(spend)

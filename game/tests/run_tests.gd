extends RefCounted
## Headless logic tests: run with
##   godot --headless --path game -- --test
## Covers save/load round-trip, navigation rules, data presence.
## (Static data audits live in tools/audit_data.py.)

static func run(main: Control) -> bool:
	var ok := true
	ok = _check("data units == 11", Data.units.size() == 11) and ok
	ok = _check("data skills == 17", Data.skills.size() == 17) and ok
	ok = _check("data techs == 68", Data.techs.size() == 68) and ok
	ok = _check("data regions == 10", Data.regions.size() == 10) and ok
	ok = _check("data special buildings == 45", Data.special_buildings.size() == 45) and ok
	ok = _check("midwest specials == 6 (incl. Fort Knox + Oak Ridge)",
		Data.by_id("midwest").get("special_buildings", []).size() == 6) and ok
	ok = _check("starting doctrine present", not Data.starting_tech_ids().is_empty()) and ok
	ok = _check("light armour starting", str(Data.armour_def("inf_light").get("tech_gate", "")) == "") and ok
	ok = _check("medium armour gated", str(Data.armour_def("inf_med").get("tech_gate", "")) == "bodyarmour") and ok
	ok = _check("heavy vehicle armour gated", str(Data.armour_def("veh_heavy").get("tech_gate", "")) == "heavyveharmour") and ok
	ok = _check("HQ income 100", int(Data.building("hq").get("materials_income_per_turn", 0)) == 100) and ok

	# Save/load round-trip via a scratch faction/world.
	var f := Store.create_faction("Test Faction", "Round trip")
	var w := Store.create_world("Test World")
	Store.add_faction_to_world(w["id"], f["id"])
	var saved_factions := Store.factions.duplicate(true)
	Store.factions = []
	Store.worlds = []
	Store.load_state()
	ok = _check("save/load factions", Store.factions.size() == saved_factions.size()) and ok
	ok = _check("save/load world membership",
		f["id"] in Store.world_by_id(w["id"]).get("faction_ids", [])) and ok
	ok = _check("uuid format", f["id"].length() == 36 and f["id"].count("-") == 4) and ok
	Store.delete_faction(f["id"])
	Store.delete_world(w["id"])
	ok = _check("delete cleans membership", Store.faction_by_id(f["id"]).is_empty()) and ok

	# Navigation rules.
	main.current = "main_menu"
	ok = _check("technology blocked from main menu", not main.goto("technology")) and ok
	ok = _check("loadouts blocked from main menu", not main.goto("loadouts")) and ok
	ok = _check("factions allowed", main.goto("factions")) and ok
	ok = _check("technology blocked from factions", not main.goto("technology")) and ok
	var fid: String = Store.factions[0]["id"] if not Store.factions.is_empty() else ""
	ok = _check("faction editor from factions", main.goto("faction_editor", {"faction_id": fid})) and ok
	ok = _check("technology from faction editor", main.goto("technology", {"faction_id": fid})) and ok
	ok = _check("loadouts blocked from technology", not main.goto("loadouts")) and ok
	return ok

static func _check(name: String, cond: bool) -> bool:
	print(("PASS " if cond else "FAIL ") + name)
	return cond

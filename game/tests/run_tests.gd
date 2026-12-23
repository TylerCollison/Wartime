extends RefCounted
## Headless tests: godot --headless --path game -- --test
## Data presence, fresh-install empty state, existing-save preservation,
## navigation rules, scripted back-button presses on every screen, and
## region-map click selection. Uses a scratch save file only.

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

	# Fresh install: no save file -> zero factions, zero worlds.
	Store.save_path = "user://wartime_test_save.json"
	if FileAccess.file_exists(Store.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Store.save_path))
	Store.load_state(false)
	ok = _check("fresh install 0 factions", Store.factions.is_empty()) and ok
	ok = _check("fresh install 0 worlds", Store.worlds.is_empty()) and ok

	# Existing save preserved; seed flag never overwrites it.
	var f := Store.create_faction("Test Faction", "Round trip")
	var w := Store.create_world("Test World")
	Store.add_faction_to_world(w["id"], f["id"])
	Store.factions = []
	Store.worlds = []
	Store.load_state(true)
	ok = _check("existing save preserved over seed", Store.factions.size() == 1
		and Store.worlds.size() == 1) and ok
	ok = _check("save/load world membership",
		f["id"] in Store.world_by_id(w["id"]).get("faction_ids", [])) and ok
	ok = _check("uuid format", f["id"].length() == 36 and f["id"].count("-") == 4) and ok
	Store.delete_faction(f["id"])
	Store.delete_world(w["id"])
	ok = _check("delete cleans membership", Store.faction_by_id(f["id"]).is_empty()) and ok

	# Dev seed for navigation/interaction tests (in memory + scratch save).
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Store.save_path))
	Store.load_state(true)
	ok = _check("seed-demo provides factions/worlds",
		Store.factions.size() == 3 and Store.worlds.size() == 3) and ok
	var fid: String = Store.factions[0]["id"]
	var wid: String = Store.worlds[0]["id"]
	var squad_id: String = Store.factions[0]["squads"][0]["id"]

	# Forward navigation rules still gate entry.
	main.current = "main_menu"
	main.history.clear()
	ok = _check("technology blocked from main menu", not main.goto("technology")) and ok
	ok = _check("loadouts blocked from main menu", not main.goto("loadouts")) and ok
	ok = _check("technology blocked from factions after goto factions",
		main.goto("factions") and not main.goto("technology")) and ok

	# Scripted back-button presses: walk forward, press BackButton,
	# assert we land on the previous screen. Covers Tyler's Technology
	# and Squads reports plus every other screen with a back control.
	var chain := [
		# [screen, params, expected after back]
		["factions", {}, "main_menu"],
		["faction_editor", {"faction_id": fid}, "factions"],
		["technology", {"faction_id": fid}, "faction_editor"],
		["squads", {"faction_id": fid}, "faction_editor"],
		["unit_catalog", {"faction_id": fid, "squad_id": squad_id}, "squads"],
		["unit_details", {"faction_id": fid, "squad_id": squad_id, "unit_id": "infantry"}, "unit_catalog"],
		["loadouts", {"faction_id": fid, "squad_id": squad_id, "unit_index": 0}, "squads"],
	]
	# Build history by walking the faction branch in order, then unwind
	# one back press at a time from the deepest screen.
	main.current = "main_menu"
	main.history.clear()
	main._show("main_menu", {}, true)
	var walk := ["factions", "faction_editor", "technology"]
	var walk_params := [{}, {"faction_id": fid}, {"faction_id": fid}]
	for i in walk.size():
		main.goto(walk[i], walk_params[i])
		await main.get_tree().process_frame
	ok = _check("walk reached technology", main.current == "technology") and ok
	ok = await _press_back(main, "technology back -> faction_editor", "faction_editor") and ok
	ok = await _press_back(main, "faction_editor back -> factions", "factions") and ok
	ok = await _press_back(main, "factions back -> main_menu", "main_menu") and ok

	main.goto("factions")
	main.goto("faction_editor", {"faction_id": fid})
	main.goto("squads", {"faction_id": fid})
	await main.get_tree().process_frame
	ok = await _press_back(main, "squads back -> faction_editor", "faction_editor") and ok
	main.goto("squads", {"faction_id": fid})
	main.goto("unit_catalog", {"faction_id": fid, "squad_id": squad_id})
	await main.get_tree().process_frame
	ok = await _press_back(main, "catalog back -> squads", "squads") and ok
	main.goto("unit_catalog", {"faction_id": fid, "squad_id": squad_id})
	main.goto("unit_details", {"faction_id": fid, "squad_id": squad_id, "unit_id": "infantry"})
	await main.get_tree().process_frame
	ok = await _press_back(main, "unit_details back -> catalog", "unit_catalog") and ok
	main.goto("squads", {"faction_id": fid})
	main.goto("loadouts", {"faction_id": fid, "squad_id": squad_id, "unit_index": 0})
	await main.get_tree().process_frame
	ok = await _press_back(main, "loadouts back -> squads", "squads") and ok

	# World branch.
	main._show("main_menu", {}, true)
	main.history.clear()
	main.goto("worlds")
	await main.get_tree().process_frame
	ok = await _press_back(main, "worlds back -> main_menu", "main_menu") and ok
	main.goto("worlds")
	main.goto("world", {"world_id": wid})
	await main.get_tree().process_frame
	# Region selection by map click: click label anchors of 3 regions.
	var map_node := _find_region_map(main)
	ok = _check("region map present on world screen", map_node != null) and ok
	if map_node != null:
		map_node.size = Vector2(720, 520)
		for spec in [["alaska", Vector2(82, 136)], ["midwest", Vector2(446, 322)],
				["southeast", Vector2(470, 416)], ["western_canada", Vector2(252, 168)]]:
			var fit: Dictionary = map_node._fit()
			var pos: Vector2 = fit["offset"] + spec[1] * fit["scale"]
			map_node._pick(pos)
			ok = _check("region click selects " + spec[0],
				map_node.selected_id == spec[0]) and ok
	ok = await _press_back(main, "world back -> worlds", "worlds") and ok
	main.goto("world", {"world_id": wid})
	main.goto("game_results", {"world_id": wid})
	await main.get_tree().process_frame
	ok = await _press_back(main, "results back -> world", "world") and ok
	main.goto("strategic", {"world_id": wid, "region_id": "midwest"})
	await main.get_tree().process_frame
	ok = await _press_back(main, "strategic exit -> world", "world") and ok
	main.goto("strategic", {"world_id": wid, "region_id": "midwest"})
	main.goto("deployment", {"world_id": wid, "region_id": "midwest", "faction_id": fid})
	await main.get_tree().process_frame
	ok = await _press_back(main, "deployment cancel -> strategic", "strategic") and ok
	main.goto("tactical_battle", {"world_id": wid, "region_id": "midwest", "faction_id": fid})
	await main.get_tree().process_frame
	ok = await _press_back(main, "battle retreat -> strategic", "strategic") and ok

	# Clean scratch save; restore default path.
	if FileAccess.file_exists(Store.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Store.save_path))
	Store.save_path = Store.SAVE_PATH
	return ok

static func _press_back(main: Control, name: String, expected: String) -> bool:
	await main.get_tree().process_frame
	var button := main.find_child("BackButton", true, false) as Button
	if button == null:
		return _check(name + " (BackButton exists)", false)
	button.pressed.emit()
	await main.get_tree().process_frame
	await main.get_tree().process_frame
	return _check(name, main.current == expected)

static func _find_region_map(main: Control) -> Control:
	for node in main.find_children("*", "Control", true, false):
		if node.has_method("region_at") and node.has_signal("region_selected"):
			return node
	return null

static func _check(name: String, cond: bool) -> bool:
	print(("PASS " if cond else "FAIL ") + name)
	return cond

extends RefCounted
## Headless tests: godot --headless --path game -- --test
## Data presence, fresh-install empty state, existing-save preservation,
## navigation rules, scripted back-button presses on every screen, and
## region-map click selection. Uses a scratch save file only.

static func run(main: Control) -> bool:
	var ok := true
	ok = _check("data units == 12", Data.units.size() == 12) and ok
	ok = _check("data weapons == 25", Data.weapons.size() == 25) and ok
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

	# Tech progression invariants (mockup tree + approved armour techs,
	# audited 2026-12-23; tools/audit_data.py compares against the mockup).
	ok = _check("only starting tech is doctrine",
		Data.starting_tech_ids() == ["doctrine"]) and ok
	var reachable := {"doctrine": true}
	var grew := true
	while grew:
		grew = false
		for t in Data.techs:
			if reachable.has(t["id"]):
				continue
			var ready := true
			for p in t.get("prerequisites", []):
				if not reachable.has(p):
					ready = false
			if ready:
				reachable[t["id"]] = true
				grew = true
	ok = _check("every tech reachable from doctrine",
		reachable.size() == Data.techs.size()) and ok
	var one_unlock := true
	var prereq_earlier := true
	for t in Data.techs:
		if t["id"] != "doctrine" and t.get("unlocks", []).size() != 1:
			one_unlock = false
		for p in t.get("prerequisites", []):
			if int(Data.tech(str(p)).get("column", 99)) > int(t.get("column", 0)):
				prereq_earlier = false
	ok = _check("one unlock per tech (doctrine excepted)", one_unlock) and ok
	ok = _check("prerequisites not in later columns", prereq_earlier) and ok
	# Ungated weapons are only the starting M4/AT4/Stinger or the default weapon
	# of a tech-gated unit; ungated buildings only the pre-placed HQ.
	var weapon_coverage := true
	for wpn in Data.weapons:
		if str(wpn.get("tech_gate", "")) == "" and not wpn.get("starting", false):
			var defaults_gated := false
			for uid in wpn.get("default_for_units", []):
				if str(Data.unit(str(uid)).get("tech_gate", "")) != "":
					defaults_gated = true
			if not defaults_gated:
				weapon_coverage = false
	ok = _check("weapon gating coverage", weapon_coverage) and ok
	var building_coverage := true
	for b in Data.buildings:
		if str(b.get("tech_gate", "")) == "" and b["id"] != "hq":
			building_coverage = false
	ok = _check("building gating coverage (HQ excepted)", building_coverage) and ok
	ok = _check("armour tech chain costs/prereqs",
		int(Data.tech("bodyarmour").get("gold_cost", 0)) == 40
		and int(Data.tech("heavybodyarmour").get("gold_cost", 0)) == 70
		and Data.tech("heavybodyarmour").get("prerequisites", []) == ["bodyarmour"]
		and int(Data.tech("uparmour").get("gold_cost", 0)) == 50
		and Data.tech("uparmour").get("prerequisites", []) == ["vehfactory"]
		and int(Data.tech("heavyveharmour").get("gold_cost", 0)) == 90
		and int(Data.tech("counterfit").get("gold_cost", 0)) == 50
		and Data.tech("counterfit").get("prerequisites", []) == ["airfield"]
		and int(Data.tech("armouredfit").get("gold_cost", 0)) == 90) and ok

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
	main.get_window().size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	for i in 4:
		await main.get_tree().process_frame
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

	# Colour picker: compact themed dialog, any colour selectable.
	main.goto("factions")
	main.goto("faction_editor", {"faction_id": fid})
	await main.get_tree().process_frame
	var cpb: ColorPickerButton = null
	for n in main.find_children("*", "ColorPickerButton", true, false):
		cpb = n
		break
	ok = _check("faction editor has colour picker", cpb != null) and ok
	if cpb != null:
		var cp := cpb.get_picker()
		ok = _check("picker no alpha/intensity", not cp.edit_alpha and not cp.edit_intensity) and ok
		ok = _check("picker compact no swatches/sliders/sampler",
			not cp.presets_visible and not cp.sliders_visible and not cp.sampler_visible) and ok
		ok = _check("picker hex kept", cp.hex_visible) and ok
		ok = _check("picker popup themed", cpb.get_popup().theme != null) and ok
	# Text editing by touch (Tyler M0.4: pre-filled text could not
	# be deleted on Android): tap focuses, backspace deletes,
	# select-all + backspace clears, typing inserts, clear x works.
	var name_edit: LineEdit = null
	for n in main.find_children("*", "LineEdit", true, false):
		name_edit = n
		break
	ok = _check("faction editor has name edit", name_edit != null) and ok
	if name_edit != null:
		await _touch_tap(main, name_edit.get_global_rect().get_center())
		ok = _check("touch tap focuses line edit", name_edit.has_focus()) and ok
		var before := name_edit.text.length()
		var bs := InputEventKey.new()
		bs.pressed = true
		bs.keycode = KEY_BACKSPACE
		Input.parse_input_event(bs)
		await main.get_tree().process_frame
		ok = _check("backspace deletes pre-filled text", name_edit.text.length() == before - 1) and ok
		name_edit.select_all()
		Input.parse_input_event(bs)
		await main.get_tree().process_frame
		ok = _check("select-all + backspace clears", name_edit.text == "") and ok
		var kx := InputEventKey.new()
		kx.pressed = true
		kx.keycode = KEY_X
		kx.unicode = 88
		Input.parse_input_event(kx)
		await main.get_tree().process_frame
		ok = _check("typing inserts", name_edit.text == "X") and ok
		name_edit.text = "Clear Me"
		var r := name_edit.get_global_rect()
		await _touch_tap(main, Vector2(r.end.x - 14, r.get_center().y))
		ok = _check("clear button tap clears text", name_edit.text == "") and ok
		name_edit.release_focus()

	# Picker dismissal routes (Tyler M0.4: picker trapped
	# navigation): Done button, tap outside, Android back; then
	# navigation works again.
	if cpb != null:
		var popup := cpb.get_popup()
		popup.popup_centered()
		await main.get_tree().process_frame
		await main.get_tree().process_frame
		ok = _check("picker opens", popup.visible) and ok
		# Colour actually changes by touch (Tyler M0.5: picker
		# would not change colour on Android). Full-path touch
		# drags on the SV square and hue bar via native
		# touch->mouse emulation (M0.6); flag colour + hex update,
		# Apply persists to the save.
		var cp_rect: Rect2 = cpb.get_picker().get_global_rect()
		var origin := Vector2(popup.position) + cp_rect.position
		var colour_before: Color = cpb.color
		await _touch_drag(main, origin + Vector2(40, 40),
			origin + Vector2(cp_rect.size.x - 90, 200))
		ok = _check("SV touch drag changes colour",
			cpb.color != colour_before) and ok
		var colour_sv: Color = cpb.color
		await _touch_drag(main,
			origin + Vector2(cp_rect.size.x - 24, 30),
			origin + Vector2(cp_rect.size.x - 24, 220))
		ok = _check("hue touch drag changes colour",
			cpb.color != colour_sv) and ok
		var chosen_hex := "#" + cpb.color.to_html(false).to_upper()
		var done_btn: Button = null
		for n in main.find_children("ColorPickerDone", "Button", true, false):
			done_btn = n
			break
		ok = _check("picker has Done button", done_btn != null) and ok
		if done_btn != null:
			await _touch_tap(main, Vector2(popup.position) + done_btn.get_global_rect().get_center())
			ok = _check("Done closes picker", not popup.visible) and ok
		# Apply persists chosen colour; one tap = one activation
		# (emulation must not double-deliver presses).
		for n in main.find_children("*", "ScrollContainer", true, false):
			(n as ScrollContainer).scroll_vertical = 100000
		await main.get_tree().process_frame
		await main.get_tree().process_frame
		var apply_btn := _button_with_text(main, "APPLY CHANGES")
		if apply_btn != null:
			var activations := [0]
			apply_btn.pressed.connect(func(): activations[0] += 1)
			await _touch_tap(main, apply_btn.get_global_rect().get_center())
			ok = _check("one tap one activation", activations[0] == 1) and ok
			var saved_factions: Array = Store.factions.duplicate(true)
			Store.factions = []
			Store.load_state(false)
			ok = _check("chosen colour persists to save",
				str(Store.faction_by_id(fid).get("flag_colors", [""])[0]) == chosen_hex) and ok
			Store.factions = saved_factions
		for n in main.find_children("*", "ScrollContainer", true, false):
			(n as ScrollContainer).scroll_vertical = 0
		await main.get_tree().process_frame
		popup.popup_centered()
		await main.get_tree().process_frame
		await _touch_tap(main, Vector2(8, 8))
		ok = _check("tap outside closes picker", not popup.visible) and ok
		ok = _check("still on faction editor after outside tap", main.current == "faction_editor") and ok
		popup.popup_centered()
		await main.get_tree().process_frame
		main._notification(Control.NOTIFICATION_WM_GO_BACK_REQUEST)
		await main.get_tree().process_frame
		ok = _check("Android back closes picker", not popup.visible) and ok
		ok = _check("Android back stays on faction editor", main.current == "faction_editor") and ok
		var tech_btn := _button_with_text(main, "TECHNOLOGY")
		if tech_btn != null:
			await _touch_tap(main, tech_btn.get_global_rect().get_center())
			ok = _check("navigation works after picker", main.current == "technology") and ok
			ok = await _press_back(main, "technology back after picker", "faction_editor") and ok
	var created := Store.create_faction("Defaults Check", "")
	ok = _check("new faction mockup default colours",
		String(created["flag_colors"][0]).to_lower() == "#55622f" and String(created["flag_colors"][1]).to_lower() == "#9a7b2d") and ok
	Store.delete_faction(created["id"])
	main._show("main_menu", {}, true)
	main.history.clear()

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


	# Phone-landscape window so layout/input coordinates match the
	# device case (headless default viewport is 1280x1280).
	main.get_window().size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	for i in 4:
		await main.get_tree().process_frame

	# --- M0.2: real input-path scrolling on every scrollable screen.
	# Simulate touch drags through Input.parse_input_event (the real
	# input path) and assert the scroll offset actually changes.
	# Extra worlds/factions so the card grids actually overflow.
	var extra_ids := []
	for i in 9:
		extra_ids.append(Store.create_world("Overflow World %d" % i)["id"])
		extra_ids.append(Store.create_faction("Overflow Faction %d" % i, "x")["id"])
	var scroll_screens := [
		["worlds", {}], ["factions", {}],
		["faction_editor", {"faction_id": fid}],
		["squads", {"faction_id": fid}],
		["unit_catalog", {"faction_id": fid, "squad_id": squad_id}],
		["unit_details", {"faction_id": fid, "squad_id": squad_id, "unit_id": "infantry"}],
		["loadouts", {"faction_id": fid, "squad_id": squad_id, "unit_index": 0}],
		["world", {"world_id": wid}],
	]
	for spec in scroll_screens:
		main._show(spec[0], spec[1], true)
		for i in 4:
			await main.get_tree().process_frame
		var sc := _find_scrollable(main)
		if sc == null:
			ok = _check("scroll container scrollable on " + spec[0], false) and ok
			continue
		sc.scroll_vertical = 0
		await main.get_tree().process_frame
		var point := _drag_point(sc)
		await _touch_drag(main, point, point + Vector2(0, -320))
		ok = _check("touch drag scrolls " + spec[0],
			is_instance_valid(sc) and sc.scroll_vertical > 80) and ok

	for extra_id in extra_ids:
		Store.delete_world(extra_id)
		Store.delete_faction(extra_id)

	# Mouse wheel + mouse drag on squads.
	main._show("squads", {"faction_id": fid}, true)
	for i in 4:
		await main.get_tree().process_frame
	var sc2 := _find_scrollable(main)
	sc2.scroll_vertical = 0
	await main.get_tree().process_frame
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	wheel.position = _drag_point(sc2)
	Input.parse_input_event(wheel)
	await main.get_tree().process_frame
	ok = _check("mouse wheel scrolls squads", sc2.scroll_vertical > 0) and ok
	sc2.scroll_vertical = 0
	await main.get_tree().process_frame
	var mp := _drag_point(sc2)
	await _mouse_drag(main, mp, mp + Vector2(0, -320))
	ok = _check("mouse drag scrolls squads", sc2.scroll_vertical > 80) and ok

	# Emblem picker: emblem centred inside its button; tap activates;
	# drag starting on a button scrolls without activating it.
	main._show("squads", {"faction_id": fid}, true)
	for i in 4:
		await main.get_tree().process_frame
	var picker := _picker_buttons(main)
	ok = _check("emblem picker has 24 buttons", picker.size() >= 24) and ok
	if picker.size() >= 24:
		var btn: Button = picker[0]
		var tex := btn.get_child(0) as TextureRect
		var centre_delta: Vector2 = tex.get_global_rect().get_center() \
			- btn.get_global_rect().get_center()
		ok = _check("emblem centred in button", centre_delta.length() < 2.0) and ok
		ok = _check("emblem inside button bounds",
			btn.get_global_rect().encloses(tex.get_global_rect())) and ok
		var squad: Dictionary = Store.factions[0]["squads"][0]
		var before_emblem := str(squad.get("emblem", ""))
		var sc3 := _find_scrollable(main)
		sc3.scroll_vertical = 0
		await main.get_tree().process_frame
		var bp: Vector2 = btn.get_global_rect().get_center()
		await _touch_drag(main, bp, bp + Vector2(0, -260))
		ok = _check("drag on emblem button scrolls, does not select",
			sc3.scroll_vertical > 50
			and str(Store.factions[0]["squads"][0].get("emblem", "")) == before_emblem) and ok
		# Tap a different emblem (scroll back to top first).
		main._show("squads", {"faction_id": fid}, true)
		for i in 4:
			await main.get_tree().process_frame
		picker = _picker_buttons(main)
		var target: Button = picker[1]  # falcon
		await _touch_tap(main, target.get_global_rect().get_center())
		for i in 3:
			await main.get_tree().process_frame
		ok = _check("tap on emblem button selects it",
			str(Store.factions[0]["squads"][0].get("emblem", "")) == "falcon") and ok

	# --- M0.2: Technology pan/zoom, node tap, buy persists.
	main._show("technology", {"faction_id": fid}, true)
	for i in 5:
		await main.get_tree().process_frame
	var tree := main.find_child("TechTree", true, false)
	ok = _check("tech tree present", tree != null) and ok
	if tree != null:
		var offset_before: Vector2 = tree.view_offset
		var centre: Vector2 = tree.get_global_rect().get_center()
		await _touch_drag(main, centre, centre + Vector2(-160, -260))
		ok = _check("tech touch drag pans", tree.view_offset != offset_before) and ok
		var zoom_before: float = tree.view_zoom
		var wheel2 := InputEventMouseButton.new()
		wheel2.button_index = MOUSE_BUTTON_WHEEL_UP
		wheel2.pressed = true
		wheel2.position = centre
		Input.parse_input_event(wheel2)
		await main.get_tree().process_frame
		ok = _check("tech wheel zooms", tree.view_zoom > zoom_before) and ok
		# Tap the doctrine node (top-left, visible at default fit).
		main._show("technology", {"faction_id": fid}, true)
		for i in 5:
			await main.get_tree().process_frame
		var screen_node: Control = main._container.get_child(main._container.get_child_count() - 1)
		var doctrine_btn: Button = screen_node._node_buttons["doctrine"]
		await _touch_tap(main, doctrine_btn.get_global_rect().get_center())
		for i in 3:
			await main.get_tree().process_frame
		ok = _check("tech node tap opens detail",
			screen_node._detail_sheet.visible
			and screen_node._selected == "doctrine") and ok
		# Buy an available tech and verify persistence.
		var faction0: Dictionary = Store.faction_by_id(fid)
		faction0["gold"] = 500
		if "rds" in faction0["owned_techs"]:
			faction0["owned_techs"].erase("rds")
		screen_node._select("rds")
		await main.get_tree().process_frame
		var buy := main.find_child("BuyButton", true, false) as Button
		ok = _check("buy button enabled for available tech",
			buy != null and not buy.disabled) and ok
		if buy != null:
			buy.pressed.emit()
			for i in 3:
				await main.get_tree().process_frame
			ok = _check("buying tech deducts gold and owns it",
				"rds" in Store.faction_by_id(fid)["owned_techs"]
				and int(Store.faction_by_id(fid)["gold"]) == 465) and ok
			Store.load_state(false)
			ok = _check("bought tech persists after reload",
				"rds" in Store.faction_by_id(fid)["owned_techs"]) and ok


	# --- M0.3: press-reliability matrix (native press, cancel-on-drag).
	# Clean tap on a card inside a scroll area navigates.
	main._show("factions", {}, true)
	for i in 4:
		await main.get_tree().process_frame
	var card := _biggest_button(main)
	ok = _check("faction card found", card != null) and ok
	if card != null:
		await _touch_tap(main, card.get_global_rect().get_center())
		for i in 3:
			await main.get_tree().process_frame
		ok = _check("clean tap on faction card opens editor",
			main.current == "faction_editor") and ok
	# Flag star centred in the bone stripe (Tyler M0.2).
	var star := main.find_child("FlagStar", true, false) as Control
	var centre_stripe := main.find_child("FlagCentre", true, false) as Control
	ok = _check("flag star + centre stripe present",
		star != null and centre_stripe != null) and ok
	if star != null and centre_stripe != null:
		var delta: Vector2 = star.get_global_rect().get_center() \
			- centre_stripe.get_global_rect().get_center()
		ok = _check("flag star centred in stripe", delta.length() < 2.0) and ok
	# Tap with small finger jitter (under deadzone) still activates.
	main._show("worlds", {}, true)
	for i in 4:
		await main.get_tree().process_frame
	card = _biggest_button(main)
	if card != null:
		var at: Vector2 = card.get_global_rect().get_center()
		await _touch_tap_jitter(main, at, Vector2(7, 5))
		for i in 3:
			await main.get_tree().process_frame
		ok = _check("jitter tap on world card opens world",
			main.current == "world") and ok
	# Region map: real tap selects; drag on map scrolls, no select.
	main._show("world", {"world_id": wid}, true)
	for i in 5:
		await main.get_tree().process_frame
	var rmap := _find_region_map(main)
	if rmap != null:
		# Map sits below the fold at phone height: scroll to it first,
		# as a player would, then tap.
		var pre_scroll := _find_scrollable(main)
		if pre_scroll != null:
			pre_scroll.scroll_vertical = 640
			for i in 4:
				await main.get_tree().process_frame
		var fit: Dictionary = rmap._fit()
		var alaska_global: Vector2 = rmap.global_position + fit["offset"] \
			+ Vector2(82, 136) * fit["scale"]
		await _touch_tap(main, alaska_global)
		for i in 3:
			await main.get_tree().process_frame
		ok = _check("region map tap selects alaska",
			rmap.selected_id == "alaska") and ok
		var wscroll := _find_scrollable(main)
		if wscroll != null:
			wscroll.scroll_vertical = 0
			await main.get_tree().process_frame
			await _touch_drag(main, alaska_global, alaska_global + Vector2(0, -280))
			for i in 3:
				await main.get_tree().process_frame
			ok = _check("drag on region map scrolls, keeps selection",
				wscroll.scroll_vertical > 40 and rmap.selected_id == "alaska") and ok
	# Overlay/panel buttons: Add Faction panel opens and closes by tap.
	main._show("world", {"world_id": wid}, true)
	for i in 5:
		await main.get_tree().process_frame
	var add_btn := _button_with_text(main, "ADD FACTION")
	ok = _check("add faction button found", add_btn != null) and ok
	if add_btn != null:
		await _touch_tap(main, add_btn.get_global_rect().get_center())
		for i in 4:
			await main.get_tree().process_frame
		var close_btn := _button_with_text(main, "CLOSE")
		ok = _check("add faction panel opened by tap", close_btn != null) and ok
		if close_btn != null:
			await _touch_tap(main, close_btn.get_global_rect().get_center())
			for i in 4:
				await main.get_tree().process_frame
			ok = _check("panel close button tap closes panel",
				_button_with_text(main, "CLOSE") == null
				and main.current == "world") and ok
	# Add Faction confirm pop-up: cancel keeps membership, confirm adds.
	var empty_wid: String = Store.worlds[2]["id"]
	main._show("world", {"world_id": empty_wid}, true)
	for i in 5:
		await main.get_tree().process_frame
	add_btn = _button_with_text(main, "ADD FACTION")
	if add_btn != null:
		await _touch_tap(main, add_btn.get_global_rect().get_center())
		for i in 4:
			await main.get_tree().process_frame
		var row_btn: Button = null
		for node in main.find_children("*", "Button", true, false):
			var b := node as Button
			if b.is_visible_in_tree() and not b.disabled and b.custom_minimum_size.y == 66.0:
				row_btn = b
				break
		ok = _check("add faction row found", row_btn != null) and ok
		if row_btn != null:
			await _touch_tap(main, row_btn.get_global_rect().get_center())
			for i in 4:
				await main.get_tree().process_frame
			var cancel_btn := _button_with_text(main, "CANCEL")
			ok = _check("confirm pop-up opened", cancel_btn != null
				and _button_with_text(main, "YES") != null) and ok
			if cancel_btn != null:
				await _touch_tap(main, cancel_btn.get_global_rect().get_center())
				for i in 4:
					await main.get_tree().process_frame
				ok = _check("confirm cancel adds nobody",
					Store.world_by_id(empty_wid)["faction_ids"].is_empty()) and ok
			# Reopen and confirm for real.
			await _touch_tap(main, row_btn.get_global_rect().get_center())
			for i in 4:
				await main.get_tree().process_frame
			var yes_btn := _button_with_text(main, "YES")
			if yes_btn != null:
				await _touch_tap(main, yes_btn.get_global_rect().get_center())
				for i in 5:
					await main.get_tree().process_frame
				ok = _check("confirm yes adds faction",
					Store.world_by_id(empty_wid)["faction_ids"].size() == 1
					and main.current == "world") and ok
	# Drag starting on a card scrolls without navigating (overflow).
	var extra2 := []
	for i in 9:
		extra2.append(Store.create_faction("Press Overflow %d" % i, "x")["id"])
	main._show("factions", {}, true)
	for i in 4:
		await main.get_tree().process_frame
	card = _biggest_button(main)
	var fscroll := _find_scrollable(main)
	if card != null and fscroll != null:
		fscroll.scroll_vertical = 0
		await main.get_tree().process_frame
		var cp: Vector2 = card.get_global_rect().get_center()
		await _touch_drag(main, cp, cp + Vector2(0, -300))
		for i in 3:
			await main.get_tree().process_frame
		ok = _check("drag on faction card scrolls, does not open editor",
			fscroll.scroll_vertical > 50 and main.current == "factions") and ok
		# Tap immediately after the fling (inertia): press stops the
		# scroll, tap lands on stationary content and activates.
		await main.get_tree().process_frame
		card = _biggest_button(main)
		if card != null:
			# Lower part of the card: still fully on-screen while the
			# fling settles; press zeroes inertia before dispatch.
			var tap_at: Vector2 = card.get_global_rect().get_center() + Vector2(0, 90)
			await _touch_tap(main, tap_at)
			for i in 3:
				await main.get_tree().process_frame
			ok = _check("tap right after scroll fling activates card",
				main.current == "faction_editor") and ok
	for extra_id in extra2:
		Store.delete_faction(extra_id)
	# Fast repeated taps: two emblem picks in quick succession.
	main._show("squads", {"faction_id": fid}, true)
	for i in 4:
		await main.get_tree().process_frame
	picker = _picker_buttons(main)
	if picker.size() >= 24:
		var seen := []
		for idx in [2, 3]:
			picker = _picker_buttons(main)  # screen rebuilds on pick
			await _touch_tap(main, picker[idx].get_global_rect().get_center())
			await main.get_tree().process_frame
			seen.append(str(Store.factions[0]["squads"][0].get("emblem", "")))
		ok = _check("fast repeated emblem taps both register",
			seen[0] != "" and seen[1] != "" and seen[0] != seen[1]) and ok
	# Mouse click (desktop path) on a card navigates.
	main._show("factions", {}, true)
	for i in 4:
		await main.get_tree().process_frame
	card = _biggest_button(main)
	if card != null:
		await _mouse_tap(main, card.get_global_rect().get_center())
		for i in 3:
			await main.get_tree().process_frame
		ok = _check("mouse click on faction card opens editor",
			main.current == "faction_editor") and ok
	# Tech node drag pans without opening detail (cancel-on-drag).
	main._show("technology", {"faction_id": fid}, true)
	for i in 5:
		await main.get_tree().process_frame
	var tech_screen: Control = main._container.get_child(main._container.get_child_count() - 1)
	var node_btn: Button = tech_screen._node_buttons["doctrine"]
	var np: Vector2 = node_btn.get_global_rect().get_center()
	await _touch_drag(main, np, np + Vector2(-220, -200))
	for i in 3:
		await main.get_tree().process_frame
	ok = _check("drag on tech node pans, does not open detail",
		not tech_screen._detail_sheet.visible) and ok
	# Catalog card tap -> unit details.
	main._show("unit_catalog", {"faction_id": fid, "squad_id": squad_id}, true)
	for i in 4:
		await main.get_tree().process_frame
	card = _biggest_button(main)
	if card != null:
		await _touch_tap(main, card.get_global_rect().get_center())
		for i in 3:
			await main.get_tree().process_frame
		ok = _check("tap on catalog card opens unit details",
			main.current == "unit_details") and ok

	# --- M0.4/M0.5: None card centred/enlarged; subject photos fill
	# 3:2-shaped boxes (cover, minimal crop — Tyler M0.4 feedback).
	main._show("loadouts", {"faction_id": fid, "squad_id": squad_id, "unit_index": 0}, true)
	for i in 5:
		await main.get_tree().process_frame
	# Locked armour shows its tech + Gold note like weapons/attachments
	# (M0.9 tech-tree audit fix).
	var armour_note := false
	for n in main.find_children("*", "Label", true, false):
		if "Locked — buy Medium Body Armour (40 Gold)" in (n as Label).text:
			armour_note = true
	ok = _check("locked armour card shows tech/Gold note", armour_note) and ok
	var none_symbol := main.find_child("NoneSymbol", true, false) as Control
	var none_box := main.find_child("NoneImageBox", true, false) as Control
	var none_label := main.find_child("NoneLabel", true, false) as Control
	ok = _check("none card parts present",
		none_symbol != null and none_box != null and none_label != null) and ok
	if none_symbol != null and none_box != null and none_label != null:
		var sym_delta: Vector2 = none_symbol.get_global_rect().get_center() \
			- none_box.get_global_rect().get_center()
		ok = _check("none symbol centred in image box", sym_delta.length() < 2.0) and ok
		ok = _check("none symbol comparably sized (>=70px tall)",
			none_symbol.get_global_rect().size.y >= 70.0) and ok
		ok = _check("none label centred under image box",
			absf(none_label.get_global_rect().get_center().x
				- none_box.get_global_rect().get_center().x) < 2.0) and ok
	var subject := main.find_child("SubjectPhoto", true, false) as TextureRect
	ok = _check("subject photos fill their box (cover)",
		subject != null
		and subject.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_COVERED) and ok
	if subject != null:
		var box_size: Vector2 = subject.get_global_rect().size
		ok = _check("subject photo box shaped ~3:2 (minimal crop)",
			box_size.y > 0.0 and absf(box_size.x / box_size.y - 1.5) < 0.06) and ok
	if none_box != null:
		var nb: Vector2 = none_box.get_global_rect().size
		ok = _check("none image box shaped ~3:2 like sibling options",
			nb.y > 0.0 and absf(nb.x / nb.y - 1.5) < 0.06) and ok

	# --- M0.4: Add to Squad closes selection flow; no silent duplicates.
	var add_faction := Store.create_faction("Add Flow Faction", "x")
	var add_squad := Store.create_squad(add_faction["id"], "Add Flow Squad", "wolf")
	main._show("main_menu", {}, true)
	main.history.clear()
	main.goto("factions")
	main.goto("faction_editor", {"faction_id": add_faction["id"]})
	main.goto("squads", {"faction_id": add_faction["id"]})
	main.goto("unit_catalog", {"faction_id": add_faction["id"], "squad_id": add_squad["id"]})
	main.goto("unit_details", {"faction_id": add_faction["id"],
		"squad_id": add_squad["id"], "unit_id": "infantry"})
	for i in 5:
		await main.get_tree().process_frame
	var add_unit_btn := main.find_child("AddToSquadButton", true, false) as Button
	ok = _check("add to squad button present", add_unit_btn != null) and ok
	if add_unit_btn != null:
		ok = _check("M2.3 add to squad button at top",
			add_unit_btn.get_global_rect().position.y < 260.0) and ok
		await _touch_tap(main, add_unit_btn.get_global_rect().get_center())
		# Stale-button double press during transition must not re-add.
		if is_instance_valid(add_unit_btn):
			add_unit_btn.pressed.emit()
		for i in 4:
			await main.get_tree().process_frame
		ok = _check("add to squad lands on squad editor",
			main.current == "squads") and ok
		ok = _check("unit added exactly once",
			Store.squad_by_id(add_faction["id"], add_squad["id"])["units"].size() == 1) and ok
	# Blocked add (locked unit): stays on details with error, no add.
	main.goto("unit_catalog", {"faction_id": add_faction["id"], "squad_id": add_squad["id"]})
	main.goto("unit_details", {"faction_id": add_faction["id"],
		"squad_id": add_squad["id"], "unit_id": "tank"})
	for i in 5:
		await main.get_tree().process_frame
	add_unit_btn = main.find_child("AddToSquadButton", true, false) as Button
	if add_unit_btn != null:
		await _touch_tap(main, add_unit_btn.get_global_rect().get_center())
		for i in 4:
			await main.get_tree().process_frame
		var add_msg := main.find_child("AddToSquadMessage", true, false) as Label
		ok = _check("blocked add stays on unit details with error",
			main.current == "unit_details" and add_msg != null
			and add_msg.text.begins_with("✗")) and ok
		ok = _check("blocked add adds nothing",
			Store.squad_by_id(add_faction["id"], add_squad["id"])["units"].size() == 1) and ok
	Store.delete_faction(add_faction["id"])

	# ---------------- M1 strategic loop (model) ----------------
	var m1_world: Dictionary = Store.worlds[0]
	var m1_fids: Array = [Store.factions[0]["id"], Store.factions[1]["id"]]
	var game := Store.start_game(str(m1_world["id"]), "midwest", m1_fids,
		{"map_size": "medium", "fog": true, "battle_mode": "auto", "seed": 42})
	ok = _check("M1.2 game created 20x11", game["hexes"].size() == 220) and ok
	var hq_hexes: Array = []
	var special_count := 0
	for idx in game["hexes"].size():
		if str(game["hexes"][idx]["building"]) == "hq":
			hq_hexes.append(idx)
		if str(game["hexes"][idx]["special"]) != "":
			special_count += 1
	ok = _check("M1 two HQs placed", hq_hexes.size() == 2) and ok
	ok = _check("M1 HQs far apart", GameModel.hex_distance(game, hq_hexes[0], hq_hexes[1]) >= 5) and ok
	ok = _check("M1 midwest specials placed", special_count == 6) and ok
	ok = _check("M1 starting materials 500", int(game["players"][0]["materials"]) == 500) and ok
	ok = _check("M1 only HQ owned at start", GameModel.player_hex_count(game, 0) == 1) and ok
	# Map sizes are density over same region.
	var small_game := GameModel.new_game(m1_world, "midwest", m1_fids,
		{m1_fids[0]: Store.factions[0], m1_fids[1]: Store.factions[1]},
		{"map_size": "small", "fog": false, "battle_mode": "fight"})
	var large_game := GameModel.new_game(m1_world, "midwest", m1_fids,
		{m1_fids[0]: Store.factions[0], m1_fids[1]: Store.factions[1]},
		{"map_size": "large", "fog": false, "battle_mode": "fight"})
	ok = _check("M1.2 map sizes 14x9/28x17", small_game["hexes"].size() == 126
		and large_game["hexes"].size() == 476) and ok
	# Economy: HQ income in breakdown; settle at end of turn.
	var econ := GameModel.income_breakdown(game, 0)
	ok = _check("M1 income includes HQ +100", int(econ["income"]) >= 100) and ok
	var before_mat := int(game["players"][0]["materials"])
	GameModel.end_turn(game)
	ok = _check("M1 end turn settles economy + passes to P2",
		int(game["current"]) == 1
		and int(game["players"][0]["materials"]) == before_mat + int(econ["net"])) and ok
	GameModel.end_turn(game)
	ok = _check("M1 turn advances after round", int(game["current"]) == 0
		and int(game["turn"]) == 2) and ok
	# Recruitment gates: infantry at HQ ok; vehicle template blocked.
	game["players"][0]["materials"] = 2000
	var p1_hq := -1
	for idx in game["hexes"].size():
		if str(game["hexes"][idx]["building"]) == "hq" and int(game["hexes"][idx]["owner"]) == 0:
			p1_hq = idx
	var template_id := str(game["players"][0]["templates"][1]["id"])  # Anvil, 1 rifleman
	var rec := GameModel.recruit(game, 0, p1_hq, template_id)
	ok = _check("M1 recruit infantry at HQ", bool(rec.get("ok", false))) and ok
	var rec2 := GameModel.recruit(game, 0, p1_hq, template_id)
	ok = _check("M1 one recruitment per HQ per turn + occupied hex blocked",
		not bool(rec2.get("ok", true))) and ok
	# Construction gates: barracks needs controlled empty hex; vehicle
	# factory tech-gated for a starting faction.
	var squad := GameModel.squad_by_id(game, str(rec["squad_id"]))
	var reach := GameModel.reachable(game, squad)
	ok = _check("M1 reachable hexes highlighted", not reach["dist"].is_empty()) and ok
	var dest := -1
	for idx in reach["dist"]:
		if str(game["hexes"][idx]["special"]) == "":
			dest = int(idx)
			break
	var mv := GameModel.move_squad(game, str(squad["id"]), dest)
	ok = _check("M1 move captures hex", bool(mv.get("ok", false))
		and int(game["hexes"][dest]["owner"]) == 0) and ok
	var build_res := GameModel.build(game, 0, dest, "vehicle_factory")
	ok = _check("M1 vehicle factory tech gate", not bool(build_res.get("ok", true))) and ok
	build_res = GameModel.build(game, 0, dest, "barracks")
	ok = _check("M1 build barracks on controlled hex", bool(build_res.get("ok", false))) and ok
	var build2 := GameModel.build(game, 0, dest, "radar")
	ok = _check("M1 one building per turn / occupied", not bool(build2.get("ok", true))) and ok
	var destroy_res := GameModel.destroy_building(game, 0, p1_hq)
	ok = _check("M1 HQ cannot be destroyed", not bool(destroy_res.get("ok", true))) and ok
	# Negative balance blocks purchases; disband stops upkeep.
	game["players"][0]["materials"] = -50
	ok = _check("M1 negative balance blocks spending",
		not GameModel.can_spend(game, 0, 10)) and ok
	var upkeep_before := GameModel.upkeep_total(game, 0)
	GameModel.disband(game, 0, str(squad["id"]))
	ok = _check("M1 disband stops upkeep", upkeep_before > 0
		and GameModel.upkeep_total(game, 0) == 0) and ok
	# Transport exception: IFV + 3 infantry moves at IFV speed.
	var transport_squad := {"owner": 0, "units": [
		{"unit_id": "ifv"}, {"unit_id": "infantry"},
		{"unit_id": "infantry"}, {"unit_id": "infantry"}]}
	ok = _check("M1 transport exception hex move",
		GameModel.squad_hex_move(game, transport_squad) == 5) and ok
	var slow_squad := {"owner": 0, "units": [
		{"unit_id": "ifv"}, {"unit_id": "infantry"}, {"unit_id": "infantry"},
		{"unit_id": "infantry"}, {"unit_id": "infantry"}]}
	ok = _check("M1 4th infantry slows squad (IFV cap 3)",
		GameModel.squad_hex_move(game, slow_squad) == 3) and ok
	# Fog: enemy HQ hex unexplored/explored, not visible at start.
	var p2_hq: int = hq_hexes[1] if int(game["hexes"][hq_hexes[1]]["owner"]) == 1 else hq_hexes[0]
	ok = _check("M1 fog hides enemy HQ", GameModel.fog_state(game, 0, p2_hq) != "visible") and ok
	ok = _check("M1 own HQ visible", GameModel.fog_state(game, 0, p1_hq) == "visible") and ok
	# Save/resume round-trip through Store JSON.
	Store.save_game(game)
	var saved_text := FileAccess.get_file_as_string(Store.save_path)
	var parsed = JSON.parse_string(saved_text)
	ok = _check("M1 game survives JSON round-trip",
		parsed["worlds"][0]["games"]["midwest"]["hexes"].size() == 220) and ok
	var resumed := Store.game_in_progress(str(m1_world["id"]), "midwest")
	ok = _check("M1 resume from world", not resumed.is_empty()
		and int(resumed["turn"]) == int(game["turn"])) and ok

	# Scripted full game: P1 recruits, marches on P2 HQ, attacks the
	# guard, captures HQ -> elimination, Gold, region flip, results.
	var gold_before := int(Store.faction_by_id(str(m1_fids[0]))["gold"])
	var full := Store.start_game(str(m1_world["id"]), "southeast", m1_fids,
		{"map_size": "small", "fog": false, "battle_mode": "auto", "seed": 7})
	var f_hq := [-1, -1]
	for idx in full["hexes"].size():
		if str(full["hexes"][idx]["building"]) == "hq":
			f_hq[int(full["hexes"][idx]["owner"])] = idx
	full["players"][0]["materials"] = 5000
	full["players"][1]["materials"] = 5000
	# Strong P1 squad template injected for the scripted march.
	full["players"][0]["templates"].append({"id": "test-army", "name": "Test Army",
		"emblem": "anvil", "units": [
			{"unit_id": "infantry", "weapon_id": "m4", "armour_id": "", "skill_id": "", "attachments": {}},
			{"unit_id": "infantry", "weapon_id": "m4", "armour_id": "", "skill_id": "", "attachments": {}},
			{"unit_id": "antitank", "weapon_id": "at4", "armour_id": "", "skill_id": "", "attachments": {}},
			{"unit_id": "recon", "weapon_id": "m4", "armour_id": "", "skill_id": "", "attachments": {}}]})
	var army_rec := GameModel.recruit(full, 0, f_hq[0], "test-army")
	ok = _check("M1 full game recruit", bool(army_rec.get("ok", false))) and ok
	var army_id := str(army_rec["squad_id"])
	full["players"][1]["templates"].append({"id": "test-guard", "name": "HQ Guard",
		"emblem": "shield", "units": [
			{"unit_id": "infantry", "weapon_id": "m4", "armour_id": "", "skill_id": "", "attachments": {}}]})
	var guard_rec := GameModel.recruit(full, 1, f_hq[1], "test-guard")
	var guard_id := str(guard_rec.get("squad_id", ""))
	var guard_rounds := 0
	while str(full["phase"]) == "playing" and guard_rounds < 40:
		guard_rounds += 1
		var army := GameModel.squad_by_id(full, army_id)
		if army.is_empty():
			break
		if int(full["current"]) == 0:
			# Attack guard if attackable, else move toward P2 HQ.
			var targets := GameModel.attackable(full, army)
			if f_hq[1] in targets or (not guard_id.is_empty()
					and not GameModel.squad_by_id(full, guard_id).is_empty()
					and int(GameModel.squad_by_id(full, guard_id)["hex"]) in targets):
				var target_hex := int(GameModel.squad_by_id(full, guard_id)["hex"])
				GameModel.resolve_attack(full, army_id, target_hex)
			else:
				var r := GameModel.reachable(full, army)
				var best_hex := -1
				var best_dist := 999
				for idx in r["dist"]:
					var d := GameModel.hex_distance(full, int(idx), f_hq[1])
					if d < best_dist:
						best_dist = d
						best_hex = int(idx)
				if best_hex >= 0:
					GameModel.move_squad(full, army_id, best_hex)
					army = GameModel.squad_by_id(full, army_id)
					if not army.is_empty() and int(army["hex"]) == f_hq[1]:
						pass
			Store.save_game(full)
		if str(full["phase"]) == "playing":
			GameModel.end_turn(full)
	ok = _check("M1 scripted game finishes", str(full["phase"]) == "finished") and ok
	ok = _check("M1 winner is P1", int(full["winner"]) == 0) and ok
	ok = _check("M1 loser eliminated + gold paid",
		bool(full["players"][1]["eliminated"])
		and bool(full["players"][1]["gold_paid"])
		and bool(full["players"][0]["gold_paid"])) and ok
	Store.save_game(full)
	var results := Store.finish_game(full)
	ok = _check("M1 region flips to winner",
		str(Store.world_by_id(str(m1_world["id"]))["region_owners"].get("southeast", ""))
		== str(m1_fids[0])) and ok
	ok = _check("M1 results entries + gold credited",
		results["entries"].size() == 2
		and int(Store.faction_by_id(str(m1_fids[0]))["gold"]) > gold_before) and ok
	ok = _check("M1 in-progress cleared after finish",
		Store.game_in_progress(str(m1_world["id"]), "southeast").is_empty()) and ok
	# Concede path (draft).
	var concede_game := Store.start_game(str(m1_world["id"]), "northeast", m1_fids,
		{"map_size": "small", "fog": true, "battle_mode": "fight", "seed": 3})
	GameModel.concede(concede_game, 1)
	ok = _check("M1 concede eliminates + finishes 2P game",
		str(concede_game["phase"]) == "finished" and int(concede_game["winner"]) == 0) and ok
	Store.finish_game(concede_game)

	# ---------------- M1.1 Tyler feedback ----------------
	# Backdrop transform: map rect is derived from board geometry, so
	# pan shifts it by exactly the pan and zoom scales it with hexes.
	var board = load("res://scripts/ui/hex_board.gd").new()
	board.game = large_game
	board.size = Vector2(1280, 720)
	board.set_view(Vector2.ZERO, 2.0)
	var rect0: Rect2 = board.map_rect()
	board.set_view(Vector2(120, -40), 2.0)
	var rect_pan: Rect2 = board.map_rect()
	board.set_view(Vector2.ZERO, 4.0)
	var rect_zoom: Rect2 = board.map_rect()
	ok = _check("M1.1 backdrop pans locked to hex grid",
		(rect_pan.position - rect0.position).is_equal_approx(Vector2(120, -40))
		and rect_pan.size == rect0.size) and ok
	ok = _check("M1.1 backdrop zooms locked to hex grid",
		is_equal_approx(rect_zoom.size.x, rect0.size.x * 2.0)
		and is_equal_approx(rect_zoom.size.y, rect0.size.y * 2.0)) and ok
	board.free()
	# Large 4P: HQs on far edges, specials placed, no overlap.
	var fids4: Array = [Store.factions[0]["id"], Store.factions[1]["id"],
		Store.factions[2]["id"], Store.factions[0]["id"]]
	var by_id4 := {}
	for fid4 in fids4:
		by_id4[str(fid4)] = Store.faction_by_id(str(fid4))
	var large4 := GameModel.new_game(m1_world, "midwest", fids4, by_id4,
		{"map_size": "large", "fog": true, "battle_mode": "auto"})
	var hq4: Array = []
	var spec4 := 0
	var overlap4 := false
	for idx in large4["hexes"].size():
		if str(large4["hexes"][idx]["building"]) == "hq":
			hq4.append(idx)
			overlap4 = overlap4 or str(large4["hexes"][idx]["special"]) != ""
		if str(large4["hexes"][idx]["special"]) != "":
			spec4 += 1
	ok = _check("M1.1 large 4P HQs + specials, no overlap",
		hq4.size() == 4 and spec4 == 6 and not overlap4) and ok
	var min_hq_dist := 999
	for a in hq4:
		for b in hq4:
			if a != b:
				min_hq_dist = mini(min_hq_dist, GameModel.hex_distance(large4, a, b))
	ok = _check("M1.2 large HQs far apart", min_hq_dist >= 8) and ok
	# Gold: components sum to total; reference rescaled with map sizes.
	var gb := GameModel.gold_breakdown(large4, 0, 1)
	ok = _check("M1.1 gold breakdown sums to total",
		int(gb["placement_gold"]) + int(gb["territory_gold"])
		+ int(gb["destruction_gold"]) + int(gb["special_gold"]) == int(gb["total"])
		and int(Data.rules["gold"]["scale_reference_hexes"]) == 220) and ok
	# Old-save compatibility: a pre-M1.1 5x3 game (no elimination
	# queue) still loads, plays a turn, and eliminates cleanly.
	var old_game := Store.start_game(str(m1_world["id"]), "great_plains", m1_fids,
		{"map_size": "small", "fog": false, "battle_mode": "auto", "seed": 5})
	old_game["cols"] = 5
	old_game["rows"] = 3
	old_game["hexes"] = old_game["hexes"].slice(0, 15)
	for hex in old_game["hexes"]:
		hex["building"] = ""
		hex["owner"] = -1
	old_game["hexes"][0]["building"] = "hq"
	old_game["hexes"][0]["owner"] = 0
	old_game["hexes"][14]["building"] = "hq"
	old_game["hexes"][14]["owner"] = 1
	old_game.erase("elimination_events")
	Store.save_game(old_game)
	var old_resumed := Store.game_in_progress(str(m1_world["id"]), "great_plains")
	GameModel.end_turn(old_resumed)
	ok = _check("M1.1 old 5x3 save resumes + plays",
		old_resumed["hexes"].size() == 15 and int(old_resumed["current"]) == 1) and ok
	GameModel.concede(old_resumed, 1)
	ok = _check("M1.1 old save concede queues elimination + finishes",
		str(old_resumed["phase"]) == "finished"
		and old_resumed.get("elimination_events", []).size() == 1) and ok
	Store.finish_game(old_resumed)
	# 2P HQ capture: elimination event queued with Gold breakdown.
	var cap_game := Store.start_game(str(m1_world["id"]), "southeast", m1_fids,
		{"map_size": "small", "fog": false, "battle_mode": "auto", "seed": 11})
	var cap_hq := [-1, -1]
	for idx in cap_game["hexes"].size():
		if str(cap_game["hexes"][idx]["building"]) == "hq":
			cap_hq[int(cap_game["hexes"][idx]["owner"])] = idx
	cap_game["players"][0]["materials"] = 5000
	var cap_rec := GameModel.recruit(cap_game, 0, cap_hq[0],
		str(cap_game["players"][0]["templates"][1]["id"]))
	var cap_squad := GameModel.squad_by_id(cap_game, str(cap_rec["squad_id"]))
	# Teleport beside the enemy HQ (scripted), then move in for real.
	var beside := -1
	for nb in GameModel.neighbors(cap_game, cap_hq[1]):
		if str(cap_game["hexes"][nb]["terrain"]) != "water":
			beside = nb
			break
	cap_squad["hex"] = beside
	cap_squad["move_left"] = 3
	var cap_move := GameModel.move_squad(cap_game, str(cap_squad["id"]), cap_hq[1])
	ok = _check("M1.1 2P HQ capture eliminates + finishes",
		bool(cap_move.get("ok", false)) and str(cap_game["phase"]) == "finished"
		and int(cap_game["winner"]) == 0
		and bool(cap_game["players"][1]["eliminated"])) and ok
	var cap_events: Array = cap_game.get("elimination_events", [])
	ok = _check("M1.1 elimination event carries performance",
		cap_events.size() == 1 and int(cap_events[0]["player_index"]) == 1
		and int(cap_events[0]["placement"]) == 2
		and int(cap_events[0]["breakdown"]["total"]) > 0) and ok
	# Router: Strategic must be able to reach Game Results (the M1
	# bug: rule allowed only World, so the game ended silently).
	Store.save_game(cap_game)
	main.current = "strategic"
	main.history.clear()
	ok = _check("M1.1 strategic can reach game results",
		main.goto("game_results", {"world_id": str(m1_world["id"])})
		and main.current == "game_results") and ok
	Store.finish_game(cap_game)
	# Elimination pop-up flow (Tyler's scenario): finished game ->
	# pop-up on Strategic entry -> Continue -> Game Results.
	var pop_game := Store.start_game(str(m1_world["id"]), "northeast", m1_fids,
		{"map_size": "small", "fog": false, "battle_mode": "auto", "seed": 13})
	GameModel.concede(pop_game, 1)
	Store.save_game(pop_game)
	main.current = "world"
	main.goto("strategic", {"world_id": str(m1_world["id"]), "region_id": "northeast"})
	for i in 6:
		await main.get_tree().process_frame
	var elim_title := false
	for node in main.find_children("*", "Label", true, false):
		if "ELIMINATED" in (node as Label).text.to_upper():
			elim_title = true
	ok = _check("M1.1 elimination pop-up appears", elim_title) and ok
	var continue_btn := _button_with_text(main, "CONTINUE")
	ok = _check("M1.1 elimination pop-up has Continue", continue_btn != null) and ok
	if continue_btn != null:
		continue_btn.pressed.emit()
		for i in 6:
			await main.get_tree().process_frame
	ok = _check("M1.1 Continue lands on game results",
		main.current == "game_results") and ok
	ok = _check("M1.1 results clear in-progress + flip region",
		Store.game_in_progress(str(m1_world["id"]), "northeast").is_empty()
		and str(Store.world_by_id(str(m1_world["id"]))["region_owners"].get("northeast", ""))
			== str(m1_fids[0])) and ok
	# 3P: first elimination pop-up -> game continues; final -> results.
	var fids3: Array = [Store.factions[0]["id"], Store.factions[1]["id"],
		Store.factions[2]["id"]]
	var game3 := Store.start_game(str(m1_world["id"]), "midwest", fids3,
		{"map_size": "small", "fog": false, "battle_mode": "auto", "seed": 17})
	GameModel.concede(game3, 2)
	Store.save_game(game3)
	ok = _check("M1.1 3P first elimination game continues",
		str(game3["phase"]) == "playing"
		and GameModel.alive_players(game3).size() == 2
		and int(game3["players"][2]["placement"]) == 3) and ok
	main.current = "world"
	main.goto("strategic", {"world_id": str(m1_world["id"]), "region_id": "midwest"})
	for i in 6:
		await main.get_tree().process_frame
	continue_btn = _button_with_text(main, "CONTINUE")
	if continue_btn != null:
		continue_btn.pressed.emit()
		for i in 6:
			await main.get_tree().process_frame
	ok = _check("M1.1 3P pop-up Continue stays in game",
		main.current == "strategic" and str(game3["phase"]) == "playing") and ok
	GameModel.concede(game3, 1)
	Store.save_game(game3)
	main.goto("strategic", {"world_id": str(m1_world["id"]), "region_id": "midwest"})
	for i in 6:
		await main.get_tree().process_frame
	continue_btn = _button_with_text(main, "CONTINUE")
	if continue_btn != null:
		continue_btn.pressed.emit()
		for i in 6:
			await main.get_tree().process_frame
	ok = _check("M1.1 3P final elimination reaches results",
		main.current == "game_results" and str(game3["phase"]) == "finished") and ok
	# Fog-off: no fog info button; economy overlay has no removed text.
	var fogoff := Store.start_game(str(m1_world["id"]), "southeast", m1_fids,
		{"map_size": "small", "fog": false, "battle_mode": "auto", "seed": 19})
	main.current = "world"
	main.goto("strategic", {"world_id": str(m1_world["id"]), "region_id": "southeast"})
	for i in 6:
		await main.get_tree().process_frame
	ok = _check("M1.1 fog-off has no fog info button",
		_button_with_text(main, "FOG OFF") == null
		and _button_with_text(main, "FOG ON") == null) and ok
	var mat_btn := _button_with_text(main, "MATERIALS")
	if mat_btn != null:
		mat_btn.pressed.emit()
		for i in 6:
			await main.get_tree().process_frame
	var removed_text := false
	var balance_seen := false
	for node in main.find_children("*", "Label", true, false):
		var t := (node as Label).text
		if "Started this game" in t or "Resets next game" in t:
			removed_text = true
		if t.begins_with("BALANCE:"):
			balance_seen = true
	ok = _check("M1.1 economy overlay text removed",
		balance_seen and not removed_text) and ok


	# ---------------- M1.2 Tyler feedback ----------------
	# Min zoom: board always fills map area; pan cannot lose board.
	for res in [Vector2(1280, 720), Vector2(1920, 1080), Vector2(2400, 1080)]:
		for g in [small_game, game, large_game]:
			var b2 = load("res://scripts/ui/hex_board.gd").new()
			b2.game = g
			b2.size = res
			b2.set_view(Vector2(99999, 99999), 0.1)
			var mr: Rect2 = b2.board_rect()
			var fit := Rect2(8, 62, res.x - 16, res.y - 62 - 88)
			ok = _check("M1.2 min zoom fills screen %s %dx%d" % [str(res), int(g["cols"]), int(g["rows"])],
				mr.position.x <= fit.position.x + 1.0
				and mr.position.y <= fit.position.y + 1.0
				and mr.end.x >= fit.end.x - 1.0
				and mr.end.y >= fit.end.y - 1.0) and ok
			b2.free()
	# Removed texts: New Game map-size label, tech era bar.
	main._show("world", {"world_id": str(m1_world["id"])}, true)
	for i in 5:
		await main.get_tree().process_frame
	var new_game_btn := _button_with_text(main, "START NEW GAME")
	if new_game_btn == null:
		new_game_btn = _button_with_text(main, "NEW GAME")
	if new_game_btn != null:
		new_game_btn.pressed.emit()
		for i in 5:
			await main.get_tree().process_frame
	var density_text := false
	for node in main.find_children("*", "Label", true, false):
		if "SAME REGION" in (node as Label).text.to_upper() \
				or "HEX DENSITY" in (node as Label).text.to_upper():
			density_text = true
	ok = _check("M1.2 same-region/hex-density text removed", not density_text) and ok
	main._show("technology", {"faction_id": fid}, true)
	for i in 5:
		await main.get_tree().process_frame
	var era_text := false
	for node in main.find_children("*", "Label", true, false):
		if "MODERN ERA" in (node as Label).text.to_upper():
			era_text = true
	ok = _check("M1.2 era bar text removed", not era_text) and ok
	# Loadout: skill None clears skill; selection preserves scroll.
	var lo_entry: Dictionary = Store.squad_by_id(fid, squad_id)["units"][0]
	lo_entry["skill_id"] = "marksman"
	Store.save_state()
	var cost_with_skill := GameModel.unit_value(lo_entry)
	main._show("loadouts", {"faction_id": fid, "squad_id": squad_id, "unit_index": 0}, true)
	for i in 6:
		await main.get_tree().process_frame
	var lo_scroll := _find_scrollable(main)
	ok = _check("M1.2 loadout scrollable", lo_scroll != null) and ok
	if lo_scroll != null:
		lo_scroll.scroll_vertical = 900
		for i in 4:
			await main.get_tree().process_frame
		var before_scroll := lo_scroll.scroll_vertical
		# Pick a weapon card visible after scrolling is hard to aim;
		# press the skill None card directly (first NoneCard in the
		# skill section is after attachment none cards in tree order,
		# so use the one whose card height is 340).
		var skill_none: Button = null
		for node in main.find_children("NoneCard", "Button", true, false):
			if (node as Button).custom_minimum_size.y >= 340.0:
				skill_none = node
				break
		ok = _check("M1.2 skill None card present", skill_none != null) and ok
		if skill_none != null:
			skill_none.pressed.emit()
			for i in 10:
				await main.get_tree().process_frame
			ok = _check("M1.2 skill None clears skill + cost",
				str(Store.squad_by_id(fid, squad_id)["units"][0].get("skill_id", "?")) == ""
				and GameModel.unit_value(
					Store.squad_by_id(fid, squad_id)["units"][0]) < cost_with_skill) and ok
			var after_scroll := _find_scrollable(main)
			ok = _check("M1.2 loadout selection preserves scroll",
				after_scroll != null
				and abs(after_scroll.scroll_vertical - before_scroll) <= 2) and ok
	# Save/load round-trip with no skill.
	Store.save_state()
	var parsed2 = JSON.parse_string(FileAccess.get_file_as_string(Store.save_path))
	ok = _check("M1.2 no-skill save round-trip",
		str(parsed2["factions"][0]["squads"][0]["units"][0].get("skill_id", "?")) == "") and ok


	# ---------------- M1.3 Tyler feedback ----------------
	# Splash: launch screen, tap/keypress advances, no back to splash.
	main.history.clear()
	main._show("splash", {}, true)
	for i in 5:
		await main.get_tree().process_frame
	ok = _check("M1.3 splash is launch screen", main.current == "splash"
		and main.find_child("SplashImage", true, false) != null) and ok
	await _touch_tap(main, Vector2(640, 360))
	for i in 5:
		await main.get_tree().process_frame
	ok = _check("M1.3 splash tap -> main menu", main.current == "main_menu") and ok
	var splash_in_history := false
	for entry in main.history:
		if str(entry.get("screen", "")) == "splash":
			splash_in_history = true
	ok = _check("M1.3 back from menu cannot reach splash",
		not splash_in_history and not main.go_back()) and ok
	main._show("splash", {}, true)
	for i in 4:
		await main.get_tree().process_frame
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_SPACE
	Input.parse_input_event(key)
	for i in 5:
		await main.get_tree().process_frame
	ok = _check("M1.3 splash keypress -> main menu", main.current == "main_menu") and ok

	# Removed Gold chips on the create-faction panel.
	main._show("factions", {}, true)
	for i in 5:
		await main.get_tree().process_frame
	var gold_chips := false
	for node in main.find_children("*", "Label", true, false):
		var t := (node as Label).text.to_upper()
		if "STARTING GOLD" in t or "GOLD IS EARNED" in t:
			gold_chips = true
	ok = _check("M1.3 starting-gold text removed", not gold_chips) and ok

	# Empty states still correct with zero factions/worlds.
	var saved_factions2: Array = Store.factions
	var saved_worlds2: Array = Store.worlds
	Store.factions = []
	Store.worlds = []
	main._show("factions", {}, true)
	for i in 4:
		await main.get_tree().process_frame
	ok = _check("M1.3 zero-faction empty state",
		_button_with_text(main, "DELETE") == null) and ok
	main._show("worlds", {}, true)
	for i in 4:
		await main.get_tree().process_frame
	ok = _check("M1.3 zero-world empty state",
		_button_with_text(main, "DELETE") == null) and ok
	Store.factions = saved_factions2
	Store.worlds = saved_worlds2

	# Delete faction: cancel keeps it, confirm deletes + cleans
	# references (membership, region owner, records) and persists.
	var del_f := Store.create_faction("Delete Me", "gone soon")
	var del_w := Store.create_world("Delete Ref World")
	Store.add_faction_to_world(del_w["id"], del_f["id"])
	var dw := Store.world_by_id(del_w["id"])
	dw["region_owners"]["midwest"] = del_f["id"]
	dw["records"] = {del_f["id"]: {"wins": 1, "losses": 0}}
	dw["last_results"] = {"region_id": "midwest", "entries": [
		{"faction_id": del_f["id"], "placement": 1, "total": 10}]}
	Store.save_state()
	main._show("factions", {}, true)
	for i in 5:
		await main.get_tree().process_frame
	ok = _check("M2 factions list has no delete control",
		_delete_button_for(main, "DeleteFactionButton", "faction_id", del_f["id"]) == null
		and _button_with_text(main, "DELETE") == null) and ok
	main._show("faction_editor", {"faction_id": del_f["id"]}, true)
	for i in 5:
		await main.get_tree().process_frame
	for node in main.find_children("*", "ScrollContainer", true, false):
		(node as ScrollContainer).scroll_vertical = 100000
	for i in 4:
		await main.get_tree().process_frame
	var del_btn := _delete_button_for(main, "DeleteFactionButton", "faction_id", del_f["id"])
	ok = _check("M2 faction editor has delete control", del_btn != null) and ok
	if del_btn != null:
		await _touch_tap(main, del_btn.get_global_rect().get_center())
		for i in 5:
			await main.get_tree().process_frame
		ok = _check("M1.3 delete faction asks first",
			_button_with_text(main, "CANCEL") != null
			and not Store.faction_by_id(del_f["id"]).is_empty()) and ok
		var cancel_btn := _button_with_text(main, "CANCEL")
		await _touch_tap(main, cancel_btn.get_global_rect().get_center())
		for i in 5:
			await main.get_tree().process_frame
		ok = _check("M1.3 delete faction cancel keeps faction",
			not Store.faction_by_id(del_f["id"]).is_empty()
			and main.current == "faction_editor") and ok
		del_btn = _delete_button_for(main, "DeleteFactionButton", "faction_id", del_f["id"])
		await _touch_tap(main, del_btn.get_global_rect().get_center())
		for i in 5:
			await main.get_tree().process_frame
		var yes_btn := _last_button_with_text(main, "DELETE FACTION")
		ok = _check("M1.3 delete faction confirm present", yes_btn != null) and ok
		await _touch_tap(main, yes_btn.get_global_rect().get_center())
		for i in 5:
			await main.get_tree().process_frame
		var dw2 := Store.world_by_id(del_w["id"])
		ok = _check("M1.3 delete faction confirm deletes + cleans refs",
			Store.faction_by_id(del_f["id"]).is_empty()
			and del_f["id"] not in dw2.get("faction_ids", [])
			and not dw2.get("region_owners", {}).has("midwest")
			and not dw2.get("records", {}).has(del_f["id"])
			and str(dw2["last_results"]["entries"][0].get("name", "")) == "Delete Me") and ok
		Store.factions = []
		Store.worlds = []
		Store.load_state(false)
		ok = _check("M1.3 faction deletion persists after reload",
			Store.faction_by_id(del_f["id"]).is_empty()
			and not Store.world_by_id(del_w["id"]).is_empty()) and ok

	# In-progress game blocks faction deletion; deleting the world
	# removes the game and unblocks it. Factions survive world delete.
	var blk_a := Store.create_faction("Blocked A", "")
	var blk_b := Store.create_faction("Blocked B", "")
	var blk_w := Store.create_world("Blocked World")
	Store.add_faction_to_world(blk_w["id"], blk_a["id"])
	Store.add_faction_to_world(blk_w["id"], blk_b["id"])
	Store.start_game(blk_w["id"], "midwest", [blk_a["id"], blk_b["id"]],
		{"map_size": "small", "fog": false, "battle_mode": "fight"})
	ok = _check("M1.3 faction in game in progress cannot be deleted",
		not Store.faction_delete_blocker(blk_a["id"]).is_empty()
		and not Store.delete_faction(blk_a["id"])
		and not Store.faction_by_id(blk_a["id"]).is_empty()) and ok
	main._show("faction_editor", {"faction_id": blk_a["id"]}, true)
	for i in 5:
		await main.get_tree().process_frame
	var editor_del := _delete_button_for(main, "DeleteFactionButton", "faction_id", blk_a["id"])
	ok = _check("M1.3 faction editor has delete control", editor_del != null) and ok
	if editor_del != null:
		editor_del.pressed.emit()
		for i in 5:
			await main.get_tree().process_frame
		var blocked_text := false
		for node in main.find_children("*", "Label", true, false):
			if "GAME IN PROGRESS" in (node as Label).text.to_upper():
				blocked_text = true
		ok = _check("M1.3 blocked delete shows functional message",
			blocked_text and _button_with_text(main, "CLOSE") != null) and ok
		var close_btn := _button_with_text(main, "CLOSE")
		if close_btn != null:
			close_btn.pressed.emit()
			await main.get_tree().process_frame
	ok = _check("M1.3 delete world removes game, factions unaffected",
		Store.delete_world(blk_w["id"])
		and Store.world_by_id(blk_w["id"]).is_empty()
		and not Store.faction_by_id(blk_a["id"]).is_empty()
		and not Store.faction_by_id(blk_b["id"]).is_empty()) and ok
	ok = _check("M1.3 faction deletable after world deleted",
		Store.delete_faction(blk_a["id"]) and Store.delete_faction(blk_b["id"])) and ok

	# Delete world via World screen (list has no delete): cancel keeps, confirm deletes,
	# persists after reload.
	var del_w2 := Store.create_world("Delete Me World")
	main._show("worlds", {}, true)
	for i in 5:
		await main.get_tree().process_frame
	ok = _check("M2 worlds list has no delete control",
		_delete_button_for(main, "DeleteWorldButton", "world_id", del_w2["id"]) == null
		and _button_with_text(main, "DELETE") == null) and ok
	main._show("world", {"world_id": del_w2["id"]}, true)
	for i in 5:
		await main.get_tree().process_frame
	for node in main.find_children("*", "ScrollContainer", true, false):
		(node as ScrollContainer).scroll_vertical = 100000
	for i in 4:
		await main.get_tree().process_frame
	var wdel_btn := _delete_button_for(main, "DeleteWorldButton", "world_id", del_w2["id"])
	ok = _check("M2 world screen has delete control", wdel_btn != null) and ok
	if wdel_btn != null:
		await _touch_tap(main, wdel_btn.get_global_rect().get_center())
		for i in 5:
			await main.get_tree().process_frame
		var wcancel := _button_with_text(main, "CANCEL")
		ok = _check("M1.3 delete world asks first", wcancel != null
			and not Store.world_by_id(del_w2["id"]).is_empty()) and ok
		await _touch_tap(main, wcancel.get_global_rect().get_center())
		for i in 5:
			await main.get_tree().process_frame
		ok = _check("M1.3 delete world cancel keeps world",
			not Store.world_by_id(del_w2["id"]).is_empty()) and ok
		wdel_btn = _delete_button_for(main, "DeleteWorldButton", "world_id", del_w2["id"])
		await _touch_tap(main, wdel_btn.get_global_rect().get_center())
		for i in 5:
			await main.get_tree().process_frame
		var wyes := _last_button_with_text(main, "DELETE WORLD")
		await _touch_tap(main, wyes.get_global_rect().get_center())
		for i in 5:
			await main.get_tree().process_frame
		ok = _check("M1.3 delete world confirm deletes",
			Store.world_by_id(del_w2["id"]).is_empty()
			and main.current == "worlds") and ok
		Store.worlds = []
		Store.load_state(false)
		ok = _check("M1.3 world deletion persists after reload",
			Store.world_by_id(del_w2["id"]).is_empty()) and ok
	# World screen delete control present.
	var keep_w := Store.create_world("Keep World")
	main._show("world", {"world_id": keep_w["id"]}, true)
	for i in 5:
		await main.get_tree().process_frame
	ok = _check("M1.3 world screen has delete control",
		_delete_button_for(main, "DeleteWorldButton", "world_id", keep_w["id"]) != null) and ok
	Store.delete_world(keep_w["id"])
	Store.delete_world(del_w["id"])

	# ---- M2 effective stats + auto-resolve simulation ----
	var eff_entry := {"unit_id": "infantry", "weapon_id": "m4",
		"armour_id": "inf_light", "skill_id": "marksman",
		"attachments": {"optic": "acog"}}
	var eff := GameModel.effective_stats(eff_entry)
	ok = _check("M2 effective stats fold weapon/attachment/skill/armour",
		int(eff["damage"]["infantry"]) == 4 and int(eff["accuracy"]["infantry"]) == 66
		and int(eff["range"]) == 7 and int(eff["battle_move"]) == 5
		and int(eff["value"]) == 200) and ok
	var rifleman := {"unit_id": "infantry", "weapon_id": "m4",
		"armour_id": "inf_med", "skill_id": "", "attachments": {}}
	var squad3: Array = [rifleman.duplicate(true), rifleman.duplicate(true),
		rifleman.duplicate(true)]
	var sim_a := GameModel.simulate_battle(squad3, squad3, {}, 4242)
	var sim_b := GameModel.simulate_battle(squad3, squad3, {}, 4242)
	ok = _check("M2 sim deterministic for a seed",
		sim_a["attacker_hp"] == sim_b["attacker_hp"]
		and sim_a["defender_hp"] == sim_b["defender_hp"]
		and int(sim_a["rounds"]) == int(sim_b["rounds"])) and ok
	var wins := 0
	var runs := 200
	for i in runs:
		if bool(GameModel.simulate_battle(squad3, squad3, {}, 1000 + i * 37)["attacker_wins"]):
			wins += 1
	var equal_rate := float(wins) / float(runs)
	print("M2 equal-force win rate ", equal_rate)
	ok = _check("M2 equal forces roughly even", equal_rate > 0.3 and equal_rate < 0.7) and ok
	var fort_wins := 0
	for i in runs:
		if bool(GameModel.simulate_battle(squad3, squad3,
				{"defender_cover": 10.0, "fortified": true}, 1000 + i * 37)["attacker_wins"]):
			fort_wins += 1
	print("M2 fortified-defender attacker win rate ", float(fort_wins) / float(runs))
	ok = _check("M2 fortified defender advantaged", fort_wins < wins) and ok
	var fighter := [{"unit_id": "fighter", "weapon_id": "aam",
		"armour_id": "air_med", "skill_id": "", "attachments": {}}]
	# M2.2 ground-vs-air: derived shot at -50% accuracy, damage cap 2;
	# authored air damage unchanged; indirect cannot target air.
	var rifle_eff := GameModel.effective_stats(rifleman)
	ok = _check("M2.2 ground direct-fire vs air -50 acc cap 2",
		bool(rifle_eff["air_derived"])
		and int(rifle_eff["damage"]["air"]) == 2
		and int(rifle_eff["accuracy"]["air"]) == 64 - 50) and ok
	var ifv_eff := GameModel.effective_stats({"unit_id": "ifv",
		"weapon_id": "bush", "armour_id": "veh_med", "skill_id": "",
		"attachments": {}})
	ok = _check("M2.1 authored air damage unchanged (IFV 25mm)",
		not bool(ifv_eff["air_derived"])
		and int(ifv_eff["damage"]["air"]) == 5
		and int(ifv_eff["accuracy"]["air"]) == 66) and ok
	var mortar_eff := GameModel.effective_stats({"unit_id": "mortar",
		"weapon_id": "m81", "armour_id": "inf_med", "skill_id": "",
		"attachments": {}})
	ok = _check("M2.1 indirect cannot target air",
		mortar_eff["damage"]["air"] == null
		and int(mortar_eff["accuracy"]["infantry"]) == 64) and ok
	var hell_eff := GameModel.effective_stats({"unit_id": "apache",
		"weapon_id": "hell", "armour_id": "air_med", "skill_id": "",
		"attachments": {}})
	ok = _check("M2.1 air-unit weapon without air damage cannot target air",
		hell_eff["damage"]["air"] == null) and ok
	# Anti-Air Gunner: starting unit, Stinger air-only, doctrine unlock.
	var aa_unit := Data.unit("antiair")
	var doctrine_unlocks: Array = Data.tech("doctrine").get("unlocks", [])
	ok = _check("M2.1 anti-air gunner starting + doctrine unlocks it",
		bool(aa_unit.get("starting", false))
		and str(aa_unit.get("tech_gate", "x")) == ""
		and str(aa_unit.get("required_building", "")) == "barracks"
		and {"kind": "unit", "id": "antiair"} in doctrine_unlocks
		and {"kind": "weapon", "id": "stinger"} in doctrine_unlocks
		and bool(Data.weapon("stinger").get("starting", false))) and ok
	var aa_entry := {"unit_id": "antiair", "weapon_id": "stinger",
		"armour_id": "inf_med", "skill_id": "", "attachments": {}}
	var aa_eff := GameModel.effective_stats(aa_entry)
	ok = _check("M2.1 stinger air-only stats",
		int(aa_eff["damage"]["air"]) == 4
		and int(aa_eff["accuracy"]["air"]) == 62
		and int(aa_eff["range"]) == 5
		and aa_eff["damage"]["infantry"] == null
		and aa_eff["damage"]["armour"] == null
		and GameModel.best_target(aa_eff) == "air") and ok
	# AA targeting: in a mixed enemy squad the Stinger can only engage
	# the aircraft (ground units take no damage from it).
	var mixed := [rifleman.duplicate(true),
		{"unit_id": "apache", "weapon_id": "rocket",
			"armour_id": "air_med", "skill_id": "", "attachments": {}}]
	var aa_sim := GameModel.simulate_battle(
		[aa_entry.duplicate(true), aa_entry.duplicate(true),
			aa_entry.duplicate(true)], mixed, {}, 1234)
	ok = _check("M2.1 AA targets air, cannot hurt ground",
		int(aa_sim["defender_hp"].get(0, 0)) == 10) and ok
	# Break-off thresholds from rules (second pass values).
	var combat_rules: Dictionary = Data.rules.get("combat", {})
	ok = _check("M2.1 break-off attacker 50 defender 40 fortified 50",
		is_equal_approx(float(combat_rules.get(
			"attacker_break_off_fraction", 0)), 0.5)
		and is_equal_approx(float(combat_rules.get(
			"defender_break_off_fraction", 0)), 0.4)
		and is_equal_approx(float(combat_rules.get(
			"fortified_break_off_fraction", 0)), 0.5)
		and int(combat_rules.get("cover_cap_percent", 0)) == 25
		and int(combat_rules["fortification_bonus_percent"]["fortification"]) == 10
		and int(combat_rules["fortification_bonus_percent"]["fortification_mk_ii"]) == 18) and ok
	# Indirect opening shot: in round 1 indirect fire shoots before
	# direct fire at equal range. Crafted effective stats: both sides
	# one-shot-kill at range 5, so whoever fires first wins untouched.
	var opening_eff := func(indirect: bool) -> Dictionary:
		return {"unit_id": "infantry", "weapon_id": "m4",
			"armour_id": "", "skill_id": "", "target_type": "infantry",
			"category": "infantry",
			"damage": {"infantry": 10, "armour": 10, "air": null},
			"accuracy": {"infantry": 100, "armour": 100, "air": null},
			"range": 5, "min_range": 0, "indirect": indirect,
			"air_derived": false, "anti_air": false, "unarmed": false,
			"hp": 10, "battle_move": 4, "hex_move": 3, "value": 100,
			"upkeep": 5, "attachments": [], "skill_effects": {}}
	var opening_entry := func(indirect: bool) -> Dictionary:
		var e := {"unit_id": "infantry", "weapon_id": "m4",
			"armour_id": "", "skill_id": "", "attachments": {}}
		e["_eff"] = opening_eff.call(indirect)
		return e
	for seed_i in 20:
		var opening_sim := GameModel.simulate_battle(
			[opening_entry.call(true)], [opening_entry.call(false)],
			{}, 9000 + seed_i)
		ok = _check("M2.1 indirect opening shot fires first (seed %d)" % seed_i,
			bool(opening_sim["attacker_wins"])
			and int(opening_sim["attacker_hp"].get(0, 0)) == 10) and ok
	var mortar := [{"unit_id": "mortar", "weapon_id": "m81",
		"armour_id": "inf_med", "skill_id": "", "attachments": {}},
		{"unit_id": "mortar", "weapon_id": "m81",
		"armour_id": "inf_med", "skill_id": "", "attachments": {}}]
	var open_losses := 0.0
	var urban_losses := 0.0
	for i in 100:
		open_losses += float(GameModel.simulate_battle(mortar, squad3, {}, 500 + i * 13)["defender_killed"])
		urban_losses += float(GameModel.simulate_battle(mortar, squad3,
			{"defender_cover": 15.0}, 500 + i * 13)["defender_killed"])
	ok = _check("M2 indirect fire still reduced by cover",
		urban_losses <= open_losses) and ok
	var tank := [{"unit_id": "tank", "weapon_id": "ap",
		"armour_id": "veh_med", "skill_id": "", "attachments": {}}]
	var break_sim := GameModel.simulate_battle(tank, squad3, {}, 99)
	ok = _check("M2 break-off or destruction vs overmatch",
		bool(break_sim["attacker_wins"])
		and (bool(break_sim["defender_broke"]) or bool(break_sim["defender_destroyed"]))) and ok
	# Starting AA recruitable on turn 1 at the HQ (infantry category,
	# Barracks doctrine; HQ enables infantry recruitment).
	var aa_fa := Store.create_faction("AA A", "")
	var aa_fb := Store.create_faction("AA B", "")
	var aa_w := Store.create_world("AA World")
	Store.add_faction_to_world(aa_w["id"], aa_fa["id"])
	Store.add_faction_to_world(aa_w["id"], aa_fb["id"])
	var aa_game := Store.start_game(aa_w["id"], "midwest",
		[aa_fa["id"], aa_fb["id"]],
		{"map_size": "small", "fog": false, "battle_mode": "auto"})
	aa_game["players"][0]["templates"].append({"id": "aa-template",
		"name": "AA", "emblem": "compass", "units": [aa_entry.duplicate(true)]})
	var aa_hq := -1
	for idx in aa_game["hexes"].size():
		if str(aa_game["hexes"][idx]["building"]) == "hq" \
				and int(aa_game["hexes"][idx]["owner"]) == 0:
			aa_hq = idx
	var aa_rec := GameModel.recruit(aa_game, 0, aa_hq, "aa-template")
	ok = _check("M2.1 starting AA recruitable turn 1 at HQ",
		bool(aa_rec.get("ok", false))) and ok
	Store.delete_world(aa_w["id"])
	Store.delete_faction(aa_fa["id"])
	Store.delete_faction(aa_fb["id"])
	# Projection performance + shape via a real game attack setup.
	var proj_fa := Store.create_faction("Proj A", "")
	var proj_fb := Store.create_faction("Proj B", "")
	var proj_w := Store.create_world("Proj World")
	Store.add_faction_to_world(proj_w["id"], proj_fa["id"])
	Store.add_faction_to_world(proj_w["id"], proj_fb["id"])
	var proj_game := Store.start_game(proj_w["id"], "midwest",
		[proj_fa["id"], proj_fb["id"]],
		{"map_size": "small", "fog": false, "battle_mode": "auto"})
	var proj_units: Array = []
	for i in 3:
		var u := rifleman.duplicate(true)
		u["hp"] = GameModel.unit_max_hp(u)
		u["max_hp"] = u["hp"]
		proj_units.append(u)
	proj_game["squads"].append({"id": "proj-att", "owner": 0, "name": "A",
		"emblem": "compass", "hex": 10, "units": proj_units.duplicate(true),
		"move_left": 3, "attacked": false})
	proj_game["squads"].append({"id": "proj-def", "owner": 1, "name": "B",
		"emblem": "compass", "hex": 11, "units": proj_units.duplicate(true),
		"move_left": 3, "attacked": false})
	var proj := GameModel.project_attack(proj_game, "proj-att", 11, [], 500)
	print("M2 projection 500 runs ms ", int(proj.get("elapsed_ms", -1)),
		" win ", float(proj.get("win_chance", -1)))
	ok = _check("M2 projection 500 runs shape + performance",
		int(proj.get("runs", 0)) == 500
		and float(proj.get("win_chance", -1)) >= 0.0
		and float(proj.get("win_chance", 2)) <= 1.0
		and int(proj.get("elapsed_ms", 99999)) < 5000) and ok
	var resolved := GameModel.resolve_attack(proj_game, "proj-att", 11)
	ok = _check("M2 resolve_attack runs simulation",
		bool(resolved.get("ok", false)) and int(resolved.get("rounds", 0)) >= 1) and ok
	Store.delete_world(proj_w["id"])
	Store.delete_faction(proj_fa["id"])
	Store.delete_faction(proj_fb["id"])


	# ---------------- M2.3 playtesting batch ----------------
	ok = _check("M2.3 keyboard shift clears field",
		UI.keyboard_shift(650.0, 720.0, 300.0) == 242.0
		and UI.keyboard_shift(300.0, 720.0, 300.0) == 0.0
		and UI.keyboard_shift(650.0, 720.0, 0.0) == 0.0) and ok
	var m23_f := Store.create_faction("M23 Faction", "")
	ok = _check("M2.3 new faction starting squads",
		m23_f["squads"].size() == 5) and ok
	var m23_starting_ok := true
	for start_squad in m23_f["squads"]:
		var m23_scost := 0
		for entry in start_squad["units"]:
			m23_scost += int(Data.unit(str(entry["unit_id"])).get("squad_cost", 0))
			if str(entry["unit_id"]) not in ["infantry", "recon", "antitank", "antiair"] \
					or str(entry.get("skill_id", "")) != "" \
					or not entry.get("attachments", {}).is_empty():
				m23_starting_ok = false
		if m23_scost > 20 or start_squad["units"].size() > 6:
			m23_starting_ok = false
	ok = _check("M2.3 starting squads starting-units only within cap", m23_starting_ok) and ok
	ok = _check("M2.3 flag symbol defaults star",
		str(m23_f.get("flag_symbol", "")) == "star") and ok
	# Skill cost in unit value / upkeep / template cost.
	var m23_skill_entry := {"unit_id": "infantry", "weapon_id": "m4",
		"armour_id": "inf_light", "skill_id": "", "attachments": {}}
	var m23_no_skill_cost := GameModel.unit_value(m23_skill_entry)
	m23_skill_entry["skill_id"] = "marksman"
	ok = _check("M2.3 skill cost applied to unit + template cost",
		GameModel.unit_value(m23_skill_entry) == m23_no_skill_cost + 20
		and GameModel.template_cost([m23_skill_entry]) == m23_no_skill_cost + 20) and ok
	m23_skill_entry["skill_id"] = ""
	ok = _check("M2.3 skill None removes cost",
		GameModel.unit_value(m23_skill_entry) == m23_no_skill_cost) and ok
	# Catalog: tap photo and chip areas of a card opens details.
	main._show("main_menu", {}, true)
	main.history.clear()
	main.goto("factions")
	main.goto("faction_editor", {"faction_id": m23_f["id"]})
	main.goto("squads", {"faction_id": m23_f["id"]})
	var m23_squad_id: String = m23_f["squads"][0]["id"]
	main.goto("unit_catalog", {"faction_id": m23_f["id"], "squad_id": m23_squad_id})
	for i in 5:
		await main.get_tree().process_frame
	var m23_card_btn := _biggest_button(main)
	ok = _check("M2.3 catalog card present", m23_card_btn != null) and ok
	if m23_card_btn != null:
		var cr := m23_card_btn.get_global_rect()
		await _touch_tap(main, cr.position + Vector2(24, 24))
		ok = _check("M2.3 catalog card corner tap opens details",
			main.current == "unit_details") and ok
		main.go_back("unit_catalog", {"faction_id": m23_f["id"], "squad_id": m23_squad_id})
		for i in 5:
			await main.get_tree().process_frame
		m23_card_btn = _biggest_button(main)
		cr = m23_card_btn.get_global_rect()
		await _touch_tap(main, Vector2(cr.get_center().x, cr.end.y - 18))
		ok = _check("M2.3 catalog card bottom tap opens details",
			main.current == "unit_details") and ok
	# Squad rename + delete confirmation + scroll preservation.
	main.return_to("squads", {"faction_id": m23_f["id"]})
	for i in 5:
		await main.get_tree().process_frame
	var m23_name_edit := main.find_child("SquadNameEdit", true, false) as LineEdit
	ok = _check("M2.3 squad name editable", m23_name_edit != null) and ok
	if m23_name_edit != null:
		m23_name_edit.text = "Renamed Squad"
		m23_name_edit.text_submitted.emit("Renamed Squad")
		ok = _check("M2.3 squad rename persists",
			str(Store.squad_by_id(m23_f["id"], m23_squad_id)["name"]) == "Renamed Squad") and ok
	var m23_squads_scroll := _find_scrollable(main)
	if m23_squads_scroll != null:
		m23_squads_scroll.scroll_vertical = 400
		for i in 4:
			await main.get_tree().process_frame
	var m23_del_squad_btn := main.find_child("DeleteSquadButton", true, false) as Button
	ok = _check("M2.3 delete squad button present", m23_del_squad_btn != null) and ok
	if m23_del_squad_btn != null:
		m23_del_squad_btn.pressed.emit()
		for i in 4:
			await main.get_tree().process_frame
		var m23_cancel_btn := _button_with_text(main, "CANCEL")
		ok = _check("M2.3 delete squad asks + cancel red border",
			m23_cancel_btn != null and bool(m23_cancel_btn.get("cancel"))) and ok
		if m23_cancel_btn != null:
			m23_cancel_btn.pressed.emit()
			for i in 4:
				await main.get_tree().process_frame
		ok = _check("M2.3 delete squad cancel keeps squad",
			not Store.squad_by_id(m23_f["id"], m23_squad_id).is_empty()) and ok
		m23_del_squad_btn = main.find_child("DeleteSquadButton", true, false) as Button
		m23_del_squad_btn.pressed.emit()
		for i in 4:
			await main.get_tree().process_frame
		var m23_yes_del := _last_button_with_text(main, "DELETE SQUAD")
		if m23_yes_del != null:
			m23_yes_del.pressed.emit()
		for i in 6:
			await main.get_tree().process_frame
		ok = _check("M2.3 delete squad confirm deletes",
			Store.squad_by_id(m23_f["id"], m23_squad_id).is_empty()) and ok
		var m23_after_scroll := _find_scrollable(main)
		ok = _check("M2.3 squad editor scroll preserved after change",
			m23_after_scroll == null or m23_after_scroll.scroll_vertical > 100) and ok
	# Flag symbol picker + apply persists.
	main._show("faction_editor", {"faction_id": m23_f["id"]}, true)
	for i in 5:
		await main.get_tree().process_frame
	var m23_shield_btn := main.find_child("FlagSymbol_shield", true, false) as Button
	ok = _check("M2.3 flag symbol picker present", m23_shield_btn != null) and ok
	if m23_shield_btn != null:
		m23_shield_btn.pressed.emit()
		var m23_apply_btn := _button_with_text(main, "APPLY CHANGES")
		if m23_apply_btn != null:
			m23_apply_btn.pressed.emit()
		ok = _check("M2.3 flag symbol change persists",
			str(Store.faction_by_id(m23_f["id"]).get("flag_symbol", "")) == "shield") and ok
	# Text size setting applies + persists.
	main._show("settings", {}, true)
	for i in 4:
		await main.get_tree().process_frame
	var m23_large_btn := main.find_child("TextSize_Large", true, false) as Button
	ok = _check("M2.3 settings text size options", m23_large_btn != null) and ok
	if m23_large_btn != null:
		m23_large_btn.pressed.emit()
		for i in 4:
			await main.get_tree().process_frame
		ok = _check("M2.3 text size large applies", absf(UI.text_scale - 1.15) < 0.01
			and UI.scaled(20) == 23) and ok
		Store.load_state(false)
		ok = _check("M2.3 text size persists after reload",
			absf(UI.text_scale - 1.15) < 0.01) and ok
		Store.set_text_scale(1.0)
	# Recruitment limit removed + attack m23_path capture (model).
	var m23_fb := Store.create_faction("M23 B", "")
	var m23_w := Store.create_world("M23 World")
	Store.add_faction_to_world(m23_w["id"], m23_f["id"])
	Store.add_faction_to_world(m23_w["id"], m23_fb["id"])
	var m23_game := Store.start_game(m23_w["id"], "midwest",
		[m23_f["id"], m23_fb["id"]],
		{"map_size": "small", "fog": false, "battle_mode": "auto", "seed": 7})
	var m23_hq := -1
	for idx in m23_game["hexes"].size():
		if str(m23_game["hexes"][idx]["building"]) == "hq" \
				and int(m23_game["hexes"][idx]["owner"]) == 0:
			m23_hq = idx
	m23_game["players"][0]["materials"] = 5000
	var m23_tmpl_id: String = m23_game["players"][0]["templates"][0]["id"]
	var m23_rec1 := GameModel.recruit(m23_game, 0, m23_hq, m23_tmpl_id)
	GameModel.disband(m23_game, 0, str(m23_rec1.get("squad_id", "")))
	var m23_rec2 := GameModel.recruit(m23_game, 0, m23_hq, m23_tmpl_id)
	ok = _check("M2.3 no one-squad-per-turn recruitment limit",
		bool(m23_rec1.get("ok", false)) and bool(m23_rec2.get("ok", false))) and ok
	# Attack across intermediate hexes captures the m23_path.
	for hex in m23_game["hexes"]:
		hex["owner"] = -1
		hex["building"] = ""
		hex["special"] = ""
		hex["terrain"] = "open"
	m23_game["squads"] = []
	var m23_tank_entry := {"unit_id": "tank", "weapon_id": "ap",
		"armour_id": "veh_std", "skill_id": "", "attachments": {}}
	var m23_att_units: Array = []
	for i in 3:
		var tu := m23_tank_entry.duplicate(true)
		tu["hp"] = GameModel.unit_max_hp(tu)
		tu["max_hp"] = tu["hp"]
		m23_att_units.append(tu)
	var m23_def_entry := {"unit_id": "infantry", "weapon_id": "m4",
		"armour_id": "inf_light", "skill_id": "", "attachments": {},
		"hp": 1, "max_hp": 8}
	# Same row, three apart: origin 15, m23_path 16/17, target 18 (14 cols).
	m23_game["squads"].append({"id": "m23-att", "owner": 0, "name": "Att",
		"emblem": "anvil", "hex": 15, "units": m23_att_units,
		"move_left": 6, "attacked": false})
	m23_game["squads"].append({"id": "m23-def", "owner": 1, "name": "Def",
		"emblem": "rat", "hex": 18, "units": [m23_def_entry],
		"move_left": 3, "attacked": false})
	var m23_path := GameModel.attack_path(m23_game, m23_game["squads"][0], 18)
	var m23_atk := GameModel.resolve_attack(m23_game, "m23-att", 18)
	ok = _check("M2.3 attack m23_path captures intermediate hexes",
		m23_path.size() >= 3 and bool(m23_atk.get("advanced", false))
		and int(m23_game["hexes"][16]["owner"]) == 0
		and int(m23_game["hexes"][17]["owner"]) == 0
		and int(m23_game["hexes"][18]["owner"]) == 0) and ok
	m23_game["hexes"][m23_hq]["owner"] = 0
	m23_game["hexes"][m23_hq]["building"] = "hq"
	m23_game["players"][0]["materials"] = 5000
	Store.save_game(m23_game)
	# Strategic UI: recruit details/confirm, end-turn confirm,
	# next-player pop-up with fog off.
	main._show("strategic", {"world_id": m23_w["id"], "region_id": "midwest"}, true)
	for i in 6:
		await main.get_tree().process_frame
	var m23_strat: Control = main._container.get_child(0)
	m23_strat.set("_selected", m23_hq)
	m23_strat.call("_refresh")
	for i in 4:
		await main.get_tree().process_frame
	var m23_recruit_open := _button_with_text(main, "RECRUIT SQUAD")
	if m23_recruit_open != null:
		m23_recruit_open.pressed.emit()
	for i in 4:
		await main.get_tree().process_frame
	var m23_details_btn := main.find_child("RecruitDetailsButton", true, false) as Button
	ok = _check("M2.3 recruitment squad details button", m23_details_btn != null) and ok
	if m23_details_btn != null:
		m23_details_btn.pressed.emit()
		for i in 4:
			await main.get_tree().process_frame
		ok = _check("M2.3 recruitment details show units",
			_button_with_text(main, "BACK") != null) and ok
		_button_with_text(main, "BACK").pressed.emit()
		for i in 4:
			await main.get_tree().process_frame
	var m23_squads_before: int = m23_strat.get("game")["squads"].size()
	var m23_recruit_btn := main.find_child("RecruitSquadButton", true, false) as Button
	if m23_recruit_btn != null and not m23_recruit_btn.disabled:
		m23_recruit_btn.pressed.emit()
		for i in 4:
			await main.get_tree().process_frame
		var m23_rcancel := _button_with_text(main, "CANCEL")
		ok = _check("M2.3 recruit confirmation appears", m23_rcancel != null) and ok
		if m23_rcancel != null:
			m23_rcancel.pressed.emit()
			for i in 4:
				await main.get_tree().process_frame
		ok = _check("M2.3 recruit cancel recruits nothing",
			m23_strat.get("game")["squads"].size() == m23_squads_before) and ok
		# Close recruitment overlay.
		var m23_close_btn := main.find_child("OverlayClose", true, false) as Button
		if m23_close_btn != null:
			m23_close_btn.pressed.emit()
			for i in 4:
				await main.get_tree().process_frame
	var m23_end_btn := main.find_child("EndTurnButton", true, false) as Button
	ok = _check("M2.3 end turn button present", m23_end_btn != null) and ok
	if m23_end_btn != null:
		var m23_current_before: int = m23_strat.get("game")["current"]
		m23_end_btn.pressed.emit()
		for i in 4:
			await main.get_tree().process_frame
		var m23_ecancel := _button_with_text(main, "CANCEL")
		ok = _check("M2.3 end turn confirmation appears", m23_ecancel != null
			and int(m23_strat.get("game")["current"]) == m23_current_before) and ok
		if m23_ecancel != null:
			m23_ecancel.pressed.emit()
			for i in 4:
				await main.get_tree().process_frame
		m23_end_btn = main.find_child("EndTurnButton", true, false) as Button
		m23_end_btn.pressed.emit()
		for i in 4:
			await main.get_tree().process_frame
		var m23_e_yes := _last_button_with_text(main, "END TURN")
		if m23_e_yes != null:
			m23_e_yes.pressed.emit()
		for i in 6:
			await main.get_tree().process_frame
		ok = _check("M2.3 next-player pop-up with fog off",
			_button_with_text(main, "SHOW MY TURN") != null
			and int(m23_strat.get("game")["current"]) != m23_current_before) and ok
	Store.delete_world(m23_w["id"])
	Store.delete_faction(m23_f["id"])
	Store.delete_faction(m23_fb["id"])



	# ---------------- M2.4 loadout cost matrix ----------------
	# Blank weapon/armour entries price the defaults they fight in
	# (root cause: effective stats defaulted, cost did not).
	var m24_blank_ok := true
	for m24_unit in Data.units:
		var m24_blank := {"unit_id": m24_unit["id"], "weapon_id": "",
			"armour_id": "", "skill_id": "", "attachments": {}}
		var m24_dflt := GameModel.default_entry(str(m24_unit["id"]))
		if GameModel.unit_value(m24_blank) != GameModel.unit_value(m24_dflt) \
				or GameModel.unit_upkeep(m24_blank) != GameModel.unit_upkeep(m24_dflt) \
				or GameModel.unit_max_hp(m24_blank) != GameModel.unit_max_hp(m24_dflt):
			m24_blank_ok = false
	ok = _check("M2.4 m24_blank entry prices default loadout (all units)",
		m24_blank_ok) and ok
	ok = _check("M2.4 default Rifleman 160 Materials / 8 upkeep",
		GameModel.unit_value(GameModel.default_entry("infantry")) == 160
		and GameModel.unit_upkeep(GameModel.default_entry("infantry")) == 8) and ok
	# Every component delta equals its data value, one at m24_a time.
	var m24_delta_ok := true
	for m24_unit in Data.units:
		var m24_base := GameModel.default_entry(str(m24_unit["id"]))
		var m24_base_v := GameModel.unit_value(m24_base)
		var m24_base_u := GameModel.unit_upkeep(m24_base)
		for m24_wid in m24_unit.get("weapon_options", []):
			var m24_e := m24_base.duplicate(true)
			m24_e["weapon_id"] = m24_wid
			var m24_w := Data.weapon(str(m24_wid))
			var m24_dw := Data.weapon(str(m24_base["weapon_id"]))
			if GameModel.unit_value(m24_e) - m24_base_v != int(m24_w.get("materials_modifier", 0)) - int(m24_dw.get("materials_modifier", 0)) \
					or GameModel.unit_upkeep(m24_e) - m24_base_u != int(m24_w.get("upkeep_modifier", 0)) - int(m24_dw.get("upkeep_modifier", 0)):
				m24_delta_ok = false
		for m24_aid in m24_unit.get("armour_options", []):
			var m24_e2 := m24_base.duplicate(true)
			m24_e2["armour_id"] = m24_aid
			var m24_a := Data.armour_def(str(m24_aid))
			var m24_da := Data.armour_def(str(m24_base["armour_id"]))
			if GameModel.unit_value(m24_e2) - m24_base_v != int(m24_a.get("materials_modifier", 0)) - int(m24_da.get("materials_modifier", 0)) \
					or GameModel.unit_upkeep(m24_e2) - m24_base_u != int(m24_a.get("upkeep_modifier", 0)) - int(m24_da.get("upkeep_modifier", 0)):
				m24_delta_ok = false
		for m24_sid in m24_unit.get("skill_options", []):
			var m24_e3 := m24_base.duplicate(true)
			m24_e3["skill_id"] = m24_sid
			var m24_sk := Data.skill(str(m24_sid))
			if GameModel.unit_value(m24_e3) - m24_base_v != int(m24_sk.get("materials_cost", 0)) \
					or GameModel.unit_upkeep(m24_e3) - m24_base_u != int(m24_sk.get("upkeep_cost", 0)):
				m24_delta_ok = false
		for m24_att in Data.attachments:
			if str(m24_unit["id"]) not in m24_att.get("units", []):
				continue
			var m24_slot := ""
			for m24_cand in m24_unit.get("attachment_types", []):
				if str(m24_cand) in m24_att.get("slots", []):
					m24_slot = str(m24_cand)
			if m24_slot == "":
				continue
			var m24_e4 := m24_base.duplicate(true)
			m24_e4["attachments"] = {m24_slot: m24_att["id"]}
			if GameModel.unit_value(m24_e4) - m24_base_v != int(m24_att.get("materials_cost", 0)) \
					or GameModel.unit_upkeep(m24_e4) - m24_base_u != int(m24_att.get("upkeep_cost", 0)):
				m24_delta_ok = false
	ok = _check("M2.4 every loadout component delta matches data",
		m24_delta_ok) and ok
	# Fully customised m24_unit vs baseline, every surface agrees:
	# AK-47 -20/-1, heavy plates +30/+1, Anti-Armour Specialist
	# +20/+1, Thermal 40/+1, Suppressor 25, Foregrip 10.
	var m24_custom := {"unit_id": "infantry", "weapon_id": "ak47",
		"armour_id": "inf_heavy", "skill_id": "anti_armour_specialist",
		"attachments": {"optic": "thermal", "muzzle": "supp",
			"grip": "fore"}, "hp": 12, "max_hp": 12}
	var m24_eff := GameModel.effective_stats(m24_custom)
	ok = _check("M2.4 customised m24_unit 285 Materials / 11 upkeep everywhere",
		GameModel.unit_value(m24_custom) == 285
		and GameModel.unit_upkeep(m24_custom) == 11
		and int(m24_eff["value"]) == 285 and int(m24_eff["upkeep"]) == 11
		and GameModel.template_cost([m24_custom]) == 285
		and is_equal_approx(GameModel.squad_value(
			{"units": [m24_custom]}), 285.0)) and ok
	var m24_none := m24_custom.duplicate(true)
	m24_none["skill_id"] = ""
	m24_none["attachments"] = {"optic": "", "muzzle": "none", "grip": ""}
	ok = _check("M2.4 None skill/attachments cost 0",
		GameModel.unit_value(m24_none) == 190
		and GameModel.unit_upkeep(m24_none) == 9) and ok
	# Recruit deduction equals displayed (preview) cost exactly.
	var m24_f := Store.create_faction("M24 Faction", "")
	var m24_fb := Store.create_faction("M24 B", "")
	var m24_w := Store.create_world("M24 World")
	Store.add_faction_to_world(m24_w["id"], m24_f["id"])
	Store.add_faction_to_world(m24_w["id"], m24_fb["id"])
	var m24_game := Store.start_game(m24_w["id"], "midwest",
		[m24_f["id"], m24_fb["id"]],
		{"map_size": "small", "fog": false, "battle_mode": "auto",
			"seed": 11})
	var m24_hq := -1
	for m24_idx in m24_game["hexes"].size():
		if str(m24_game["hexes"][m24_idx]["building"]) == "hq" \
				and int(m24_game["hexes"][m24_idx]["owner"]) == 0:
			m24_hq = m24_idx
	m24_game["players"][0]["templates"] = [{"id": "m24-tmpl",
		"name": "Custom", "emblem": "shield",
		"units": [m24_custom.duplicate(true)]}]
	m24_game["players"][0]["materials"] = 5000
	var m24_preview := GameModel.recruit_cost(m24_game, 0,
		m24_game["players"][0]["templates"][0]["units"], false)
	var m24_rec := GameModel.recruit(m24_game, 0, m24_hq, "m24-tmpl")
	ok = _check("M2.4 recruit deduction equals displayed cost",
		m24_preview == 285 and bool(m24_rec.get("ok", false))
		and int(m24_rec.get("cost", -1)) == m24_preview
		and int(m24_game["players"][0]["materials"]) == 5000 - m24_preview
		and GameModel.upkeep_total(m24_game, 0) == 11) and ok
	Store.delete_world(m24_w["id"])
	Store.delete_faction(m24_f["id"])
	Store.delete_faction(m24_fb["id"])

	# Clean scratch save; restore default path.
	if FileAccess.file_exists(Store.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Store.save_path))
	Store.save_path = Store.SAVE_PATH
	return ok


static func _find_scrollable(main: Control) -> ScrollContainer:
	for node in main.find_children("*", "ScrollContainer", true, false):
		var sc := node as ScrollContainer
		if sc.is_visible_in_tree() and sc.get_v_scroll_bar().max_value > sc.size.y + 40.0:
			return sc
	return null

static func _drag_point(sc: ScrollContainer) -> Vector2:
	var rect := sc.get_global_rect()
	for frac in [0.5, 0.35, 0.65, 0.2, 0.8]:
		var point := Vector2(rect.get_center().x, rect.position.y + rect.size.y * frac)
		if sc.has_method("_press_belongs_here") and sc._press_belongs_here(point):
			return point
	return rect.get_center()

static func _touch_drag(main: Control, from: Vector2, to: Vector2) -> void:
	var press := InputEventScreenTouch.new()
	press.index = 0
	press.pressed = true
	press.position = from
	Input.parse_input_event(press)
	await main.get_tree().process_frame
	var steps := 8
	for i in range(1, steps + 1):
		var drag := InputEventScreenDrag.new()
		drag.index = 0
		drag.position = from.lerp(to, float(i) / steps)
		drag.relative = (to - from) / steps
		Input.parse_input_event(drag)
		await main.get_tree().process_frame
	var release := InputEventScreenTouch.new()
	release.index = 0
	release.pressed = false
	release.position = to
	Input.parse_input_event(release)
	await main.get_tree().process_frame

static func _touch_tap(main: Control, at: Vector2) -> void:
	var press := InputEventScreenTouch.new()
	press.index = 0
	press.pressed = true
	press.position = at
	Input.parse_input_event(press)
	await main.get_tree().process_frame
	var release := InputEventScreenTouch.new()
	release.index = 0
	release.pressed = false
	release.position = at
	Input.parse_input_event(release)
	await main.get_tree().process_frame

static func _mouse_drag(main: Control, from: Vector2, to: Vector2) -> void:
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = from
	Input.parse_input_event(press)
	await main.get_tree().process_frame
	var steps := 8
	for i in range(1, steps + 1):
		var motion := InputEventMouseMotion.new()
		motion.position = from.lerp(to, float(i) / steps)
		motion.relative = (to - from) / steps
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(motion)
		await main.get_tree().process_frame
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = to
	Input.parse_input_event(release)
	await main.get_tree().process_frame

static func _picker_buttons(main: Control) -> Array:
	var out := []
	for node in main.find_children("*", "Button", true, false):
		var b := node as Button
		if b.custom_minimum_size == Vector2(52, 44):
			out.append(b)
	return out

static func _press_back(main: Control, name: String, expected: String) -> bool:
	# Real touch tap through the input path (M0.3: no pressed.emit,
	# so back navigation is proven the way a finger does it).
	await main.get_tree().process_frame
	var button := main.find_child("BackButton", true, false) as Button
	if button == null:
		return _check(name + " (BackButton exists)", false)
	await _touch_tap(main, button.get_global_rect().get_center())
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

static func _biggest_button(main: Control) -> Button:
	var best: Button = null
	var best_area := 0.0
	for node in main.find_children("*", "Button", true, false):
		var b := node as Button
		if not b.is_visible_in_tree() or b.disabled:
			continue
		var r := b.get_global_rect()
		if r.position.y < 0.0 or r.end.y > 720.0:
			continue
		var area := r.size.x * r.size.y
		if area > best_area:
			best_area = area
			best = b
	return best

static func _button_with_text(main: Control, needle: String) -> Button:
	for node in main.find_children("*", "Button", true, false):
		var b := node as Button
		if b.is_visible_in_tree() and needle in b.text.to_upper():
			return b
	return null

static func _last_button_with_text(main: Control, needle: String) -> Button:
	var found: Button = null
	for node in main.find_children("*", "Button", true, false):
		var b := node as Button
		if b.is_visible_in_tree() and needle in b.text.to_upper():
			found = b
	return found

static func _touch_tap_jitter(main: Control, at: Vector2, jitter: Vector2) -> void:
	var press := InputEventScreenTouch.new()
	press.index = 0
	press.pressed = true
	press.position = at
	Input.parse_input_event(press)
	await main.get_tree().process_frame
	var drag := InputEventScreenDrag.new()
	drag.index = 0
	drag.position = at + jitter
	drag.relative = jitter
	Input.parse_input_event(drag)
	await main.get_tree().process_frame
	var release := InputEventScreenTouch.new()
	release.index = 0
	release.pressed = false
	release.position = at + jitter
	Input.parse_input_event(release)
	await main.get_tree().process_frame

static func _mouse_tap(main: Control, at: Vector2) -> void:
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = at
	Input.parse_input_event(press)
	await main.get_tree().process_frame
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = at
	Input.parse_input_event(release)
	await main.get_tree().process_frame



static func _delete_button_for(main: Control, node_name: String, meta_key: String, meta_value: String) -> Button:
	for node in main.find_children(node_name, "Button", true, false):
		var b := node as Button
		if str(b.get_meta(meta_key, "")) == meta_value:
			return b
	return null

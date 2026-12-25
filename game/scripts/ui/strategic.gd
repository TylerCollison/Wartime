extends Screen
## Strategic screen (M1): full-bleed hex board over the region map,
## HUD chips (region/fog, player/turn, Materials, Exit), bottom bar
## (Inspect / Construction / Recruit Squad / Destroy Building /
## Disband / End Turn, conditional on the selected hex), overlays for
## Construction, Recruit, Hex Details, Turn Economy, Fog, Destroy,
## Contact, Auto-Resolve, Pass Device. All state from GameModel;
## autosaves after every action via Store.save_game.

const HexBoardScript := preload("res://scripts/ui/hex_board.gd")

var game: Dictionary = {}
var _board: Control
var _hud: HBoxContainer
var _actions: HBoxContainer
var _selected := -1
var _selected_squad_id := ""

func _ready() -> void:
	bg_unframed()
	var w := world()
	var region_id := str(params.get("region_id", "midwest"))
	game = Store.game_in_progress(str(w.get("id", "")), region_id)
	var demo := "--seed-demo" in OS.get_cmdline_user_args()
	if demo and w.get("faction_ids", []).size() >= 2 \
			and (game.is_empty() or _demo_arg("demo-size") != ""
				or _demo_arg("demo-overlay") != ""):
		# Screenshot harness only: a real game from the seed factions.
		# --demo-size=small|medium|large --demo-fog=on|off
		# --demo-players=2..4 --demo-overlay=economy|fog|elimination|autoresolve
		# --demo-pan=x,y --demo-zoom=f
		var n_players := clampi(int(_demo_arg("demo-players", "2")), 2,
			w["faction_ids"].size())
		game = Store.start_game(str(w["id"]), region_id,
			w["faction_ids"].slice(0, n_players),
			{"map_size": _demo_arg("demo-size", "medium"),
				"fog": _demo_arg("demo-fog", "on") != "off",
				"battle_mode": "fight"})
		_demo_position()
	if game.is_empty():
		var root := UI.screen_root()
		add_child(root)
		var v := UI.vbox(12)
		root.add_child(v)
		v.add_child(UI.title("No game in progress", 33))
		var back := UI.button("← Back to World", true)
		back.name = "BackButton"
		back.pressed.connect(func(): router.go_back("world", {"world_id": w["id"]}))
		v.add_child(back)
		return
	var stage := PanelContainer.new()
	stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage.offset_left = 10
	stage.offset_right = -10
	stage.offset_top = 10
	stage.offset_bottom = -10
	var ss := StyleBoxFlat.new()
	ss.bg_color = Color(0.031, 0.067, 0.102)
	ss.border_color = UI.HAIRLINE
	ss.set_border_width_all(1)
	ss.set_content_margin_all(0)
	stage.add_theme_stylebox_override("panel", ss)
	add_child(stage)
	var stack := Control.new()
	stack.clip_contents = true
	stage.add_child(stack)
	_board = HexBoardScript.new()
	_board.set_anchors_preset(Control.PRESET_FULL_RECT)
	_board.map_path = "res://assets/maps/%s.webp" % region_id.replace("_", "-")
	_board.game = game
	_board.hex_tapped.connect(_on_hex_tapped)
	stack.add_child(_board)
	_hud = UI.hbox(7)
	_hud.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_hud.offset_left = 10
	_hud.offset_right = -10
	_hud.offset_top = 10
	stack.add_child(_hud)
	var bar := PanelContainer.new()
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_left = 10
	bar.offset_right = -10
	bar.offset_top = -76
	bar.offset_bottom = -10
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color(0.043, 0.059, 0.078, 0.92)
	bs.border_color = UI.HAIRLINE
	bs.set_border_width_all(1)
	bs.set_content_margin_all(10)
	bar.add_theme_stylebox_override("panel", bs)
	stack.add_child(bar)
	_actions = UI.hbox(9)
	bar.add_child(_actions)
	_refresh()
	if demo and _demo_arg("demo-pan") != "":
		var parts := _demo_arg("demo-pan").split(",")
		_board.set_view(Vector2(float(parts[0]), float(parts[1])),
			float(_demo_arg("demo-zoom", "1")))
	elif demo and _demo_arg("demo-zoom") != "":
		_board.set_view(Vector2.ZERO, float(_demo_arg("demo-zoom")))
	# Queued elimination pop-ups / a finished game present on entry
	# (also the screenshot harness's demo overlays).
	call_deferred("_entry_flow", demo)
	# Deployment returns with a pending attack to resolve (Fight mode).
	if params.has("pending_attack"):
		var pending: Dictionary = params["pending_attack"]
		params.erase("pending_attack")
		call_deferred("_resolve_pending", pending)

func _demo_arg(name: String, fallback: String = "") -> String:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--" + name + "="):
			return arg.trim_prefix("--" + name + "=")
	return fallback

func _entry_flow(demo: bool) -> void:
	if demo:
		match _demo_arg("demo-overlay"):
			"economy":
				_economy_overlay()
				return
			"fog":
				if bool(game["fog"]):
					_fog_overlay()
				return
			"autoresolve":
				if not game["squads"].is_empty():
					var att: Dictionary = game["squads"][0]
					var def_squad: Dictionary = att.duplicate(true)
					def_squad["id"] = "demo-defender"
					def_squad["owner"] = 1
					def_squad["hex"] = int(GameModel.neighbors(game, int(att["hex"]))[0])
					game["squads"].append(def_squad)
					_refresh()
					_auto_resolve_overlay(att, int(def_squad["hex"]))
				return
			"recruit", "recruitdetails", "endturn", "pass":
				for idx in game["hexes"].size():
					if str(game["hexes"][idx]["building"]) == "hq" \
							and int(game["hexes"][idx]["owner"]) == int(game["current"]):
						_selected = idx
				_refresh()
				match _demo_arg("demo-overlay"):
					"recruit":
						_recruit_overlay()
					"recruitdetails":
						_recruit_overlay()
						var tmpl: Dictionary = _player()["templates"][0]
						_recruit_details_overlay(tmpl,
							GameModel.recruit_cost(game, int(game["current"]),
								tmpl.get("units", []), false),
							tmpl.get("units", []).reduce(
								func(acc, e): return acc + GameModel.unit_upkeep(e), 0))
					"endturn":
						_end_turn()
					"pass":
						_pass_overlay()
				return
			"elimination":
				GameModel.concede(game, game["players"].size() - 1)
				Store.save_game(game)
				_refresh()
	_present_eliminations(_continue_after_elimination)

func _demo_position() -> void:
	# Seed-demo only: recruit a squad for P1 so screenshots show units.
	var pi := 0
	for idx in game["hexes"].size():
		if str(game["hexes"][idx]["building"]) == "hq" \
				and int(game["hexes"][idx]["owner"]) == pi:
			var templates: Array = game["players"][pi]["templates"]
			if not templates.is_empty():
				game["players"][pi]["materials"] = 900
				GameModel.recruit(game, pi, idx, str(templates[1]["id"])
					if templates.size() > 1 else str(templates[0]["id"]))
			break
	Store.save_game(game)

func _player() -> Dictionary:
	return game["players"][int(game["current"])]

func _refresh() -> void:
	for c in _hud.get_children():
		c.queue_free()
	for c in _actions.get_children():
		c.queue_free()
	var region := Data.region(str(game["region_id"]))
	var size_label := str(Data.rules.get("map_sizes", {}).get(str(game["map_size"]), {})
		.get("label", "Medium"))
	if bool(game["fog"]):
		var fog_chip := _hud_chip("%s · %s · Fog ON ⓘ" % [
			region.get("name", ""), size_label])
		fog_chip.pressed.connect(_fog_overlay)
		_hud.add_child(fog_chip)
	else:
		# Fog off: plain label, no info screen to open (Tyler M1 #3).
		_hud.add_child(_hud_label("%s · %s · Fog OFF" % [
			region.get("name", ""), size_label]))
	_hud.add_child(_hud_label("P%d %s — Turn %d" % [int(game["current"]) + 1,
		_player()["name"], int(game["turn"])]))
	var materials_chip := _hud_chip("Materials %d ⓘ" % int(_player()["materials"]))
	materials_chip.pressed.connect(_economy_overlay)
	_hud.add_child(materials_chip)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(spacer)
	var exit_btn := _hud_chip("✕ Exit to World")
	exit_btn.name = "BackButton"
	exit_btn.pressed.connect(func():
		Store.save_game(game)
		router.go_back("world", {"world_id": str(game["world_id"])}))
	_hud.add_child(exit_btn)
	# Bottom bar: buttons only, conditional on selection.
	var pi := int(game["current"])
	if _selected >= 0:
		var inspect := UI.button("Inspect")
		inspect.pressed.connect(_inspect_overlay)
		_actions.add_child(inspect)
		var hex: Dictionary = game["hexes"][_selected]
		var own := int(hex["owner"]) == pi
		if own and str(hex["building"]) == "" and str(hex["special"]) == "":
			var construction := UI.button("Construction", true)
			construction.pressed.connect(_construction_overlay)
			_actions.add_child(construction)
		if own and str(hex["building"]) in ["hq", "barracks"]:
			var recruit := UI.button("Recruit Squad", true)
			recruit.pressed.connect(_recruit_overlay)
			_actions.add_child(recruit)
		if own and str(hex["building"]) != "" \
				and bool(Data.building(str(hex["building"])).get("destructible", false)):
			var destroy := UI.warn_button("Destroy Building")
			destroy.pressed.connect(_destroy_overlay)
			_actions.add_child(destroy)
		var occupant := GameModel.squad_at(game, _selected)
		if not occupant.is_empty() and int(occupant["owner"]) == pi:
			var disband := UI.warn_button("Disband Squad")
			disband.pressed.connect(func():
				confirm_dialog("Disband %s?" % occupant["name"],
					"Upkeep stops. No refund.", "Yes — Disband",
					func():
						GameModel.disband(game, pi, str(occupant["id"]))
						_selected_squad_id = ""
						_board.move_hexes = {}
						_board.attack_hexes = []
						Store.save_game(game)
						_refresh()))
			_actions.add_child(disband)
	var bar_spacer := Control.new()
	bar_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_actions.add_child(bar_spacer)
	var end_turn := UI.button("End Turn → Pass Device", true)
	end_turn.name = "EndTurnButton"
	end_turn.pressed.connect(_end_turn)
	_actions.add_child(end_turn)
	_board.game = game
	_board.selected = _selected
	_board.refresh()

func _hud_chip(text: String) -> Button:
	var b := UI.button(text)
	b.custom_minimum_size = Vector2(b.custom_minimum_size.x, 38)
	return b

func _hud_label(text: String) -> Control:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.043, 0.059, 0.078, 0.88)
	s.border_color = UI.HAIRLINE
	s.set_border_width_all(1)
	s.border_width_left = 3
	s.content_margin_left = 11
	s.content_margin_right = 11
	s.content_margin_top = 7
	s.content_margin_bottom = 7
	p.add_theme_stylebox_override("panel", s)
	p.add_child(UI.telemetry(text.to_upper(), 11, UI.BONE))
	return p

func _close_row(overlay: Control, label_text: String = "Close") -> Control:
	var row := UI.hbox(9)
	var close := UI.button(label_text)
	close.name = "OverlayClose"
	close.pressed.connect(func(): overlay.queue_free())
	row.add_child(close)
	return row

func _on_hex_tapped(idx: int) -> void:
	var pi := int(game["current"])
	var squad := GameModel.squad_by_id(game, _selected_squad_id)
	# Move / attack with the selected squad.
	if not squad.is_empty() and int(squad["owner"]) == pi and idx != int(squad["hex"]):
		if idx in _board.attack_hexes:
			_start_attack(squad, idx)
			return
		if _board.move_hexes.has(idx):
			var result := GameModel.move_squad(game, _selected_squad_id, idx)
			_selected = int(result.get("hex", idx))
			Store.save_game(game)
			_update_highlights()
			_refresh()
			_present_eliminations(func():
				if bool(result.get("contact", false)):
					_contact_overlay())
			return
	_selected = idx
	var occupant := GameModel.squad_at(game, idx)
	var fog := GameModel.visibility(game, pi)
	if not occupant.is_empty() and int(occupant["owner"]) == pi:
		_selected_squad_id = str(occupant["id"])
	elif not occupant.is_empty() and fog["detected"].has(idx):
		_selected_squad_id = ""
	else:
		_selected_squad_id = ""
	_update_highlights()
	_refresh()

func _update_highlights() -> void:
	_board.move_hexes = {}
	_board.attack_hexes = []
	var squad := GameModel.squad_by_id(game, _selected_squad_id)
	if not squad.is_empty() and int(squad["owner"]) == int(game["current"]):
		_board.move_hexes = GameModel.reachable(game, squad)["dist"]
		_board.attack_hexes = GameModel.attackable(game, squad)

func _start_attack(squad: Dictionary, target_idx: int) -> void:
	squad["origin_hex"] = int(squad["hex"])
	if str(game["battle_mode"]) == "auto":
		_auto_resolve_overlay(squad, target_idx)
	else:
		# Deployment: attacker-only unit selection, then back here to
		# resolve with the M2 simulation (M3 = tactical battle).
		goto("deployment", {"world_id": str(game["world_id"]),
			"region_id": str(game["region_id"]),
			"attack": {"squad_id": str(squad["id"]), "target": target_idx}})

func _resolve_pending(pending: Dictionary) -> void:
	var squad := GameModel.squad_by_id(game, str(pending.get("squad_id", "")))
	if squad.is_empty():
		return
	var result := GameModel.resolve_attack(game, str(squad["id"]),
		int(pending.get("target", -1)), pending.get("selected", []))
	Store.save_game(game)
	_selected_squad_id = ""
	_board.move_hexes = {}
	_board.attack_hexes = []
	_refresh()
	_result_overlay(result, func():
		_present_eliminations(func(): _refresh()))

func _auto_resolve_overlay(squad: Dictionary, target_idx: int) -> void:
	# M2 projection: ~500 Monte Carlo runs of the approved sim.
	var proj := GameModel.project_attack(game, str(squad["id"]), target_idx, [],
		int(Data.rules.get("combat", {}).get("projection_runs", 500)))
	var parts := overlay_sheet(480)
	var overlay: Control = parts[0]
	var v: VBoxContainer = parts[1]
	v.add_child(UI.title("Auto-Resolve", 33))
	var median := "Win · lose %d, enemy loses %d" % [
		int(proj.get("median_attacker_losses", 0)),
		int(proj.get("median_defender_losses", 0))] \
		if float(proj.get("win_chance", 0)) >= 0.5 else \
		"Repelled · lose %d, enemy loses %d" % [
		int(proj.get("median_attacker_losses", 0)),
		int(proj.get("median_defender_losses", 0))]
	for row in [["Your force value", "%d" % int(round(float(proj.get("att_force", 0))))],
			["Enemy force value", "%d" % int(round(float(proj.get("def_force", 0))))],
			["Win chance", "%d%%" % int(round(float(proj.get("win_chance", 0)) * 100.0))],
			["Median outcome", median],
			["Expected losses", "%.1f yours · %.1f enemy" % [
				float(proj.get("expected_attacker_losses", 0)),
				float(proj.get("expected_defender_losses", 0))]]]:
		var h := UI.hbox(12)
		var l := UI.label(row[0], 14)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(UI.label(row[1], 16, UI.BONE, UI.mono_font()))
		v.add_child(h)
	v.add_child(UI.label("Proceed with the attack?", 14))
	var row := UI.hbox(9)
	var attack := UI.warn_button("Attack")
	attack.name = "AutoResolveAttack"
	attack.pressed.connect(func():
		overlay.queue_free()
		var result := GameModel.resolve_attack(game, str(squad["id"]), target_idx)
		Store.save_game(game)
		_selected_squad_id = ""
		_board.move_hexes = {}
		_board.attack_hexes = []
		_refresh()
		_result_overlay(result, func():
			_present_eliminations(func(): _refresh())))
	row.add_child(attack)
	var cancel := UI.cancel_button("Cancel")
	cancel.name = "OverlayClose"
	cancel.pressed.connect(func(): overlay.queue_free())
	row.add_child(cancel)
	v.add_child(row)

func _result_overlay(result: Dictionary, on_close: Callable = Callable()) -> void:
	var parts := overlay_sheet(480)
	var v: VBoxContainer = parts[1]
	v.add_child(UI.title("Attack" if bool(result.get("attacker_wins", false))
		else "Attack Repelled", 33))
	v.add_child(UI.label("Your units lost: %d" % int(result.get("attacker_killed", 0)), 14))
	v.add_child(UI.label("Enemy units lost: %d" % int(result.get("defender_killed", 0)), 14))
	if bool(result.get("advanced", false)):
		v.add_child(UI.label("Hex captured.", 14))
	elif bool(result.get("defender_retreated", false)):
		v.add_child(UI.label("Enemy squad retreated.", 14))
	var row := UI.hbox(9)
	var close := UI.button("Close")
	close.name = "OverlayClose"
	close.pressed.connect(func():
		parts[0].queue_free()
		if on_close.is_valid():
			on_close.call())
	row.add_child(close)
	v.add_child(row)

func _contact_overlay() -> void:
	var parts := overlay_sheet(480, true)
	var v: VBoxContainer = parts[1]
	v.add_child(UI.title("Contact", 33))
	v.add_child(UI.wrap_label("Hidden enemy squad ahead — movement stopped.", 14, UI.BONE))
	v.add_child(_close_row(parts[0]))

## Elimination pop-ups (Tyler M1 #5): every queued elimination is
## shown with its performance/Gold before play continues or the
## Game Results screen opens. The queue lives in the save, so a
## pop-up not yet dismissed survives relaunch and presents on entry.
func _present_eliminations(on_done: Callable) -> void:
	var events: Array = game.get("elimination_events", [])
	if events.is_empty():
		if str(game["phase"]) == "finished":
			Store.finish_game(game)
			goto("game_results", {"world_id": str(game["world_id"])})
		elif on_done.is_valid():
			on_done.call()
		return
	_elimination_overlay(events[0], on_done)

func _elimination_overlay(event: Dictionary, on_done: Callable) -> void:
	var breakdown: Dictionary = event.get("breakdown", {})
	var parts := overlay_sheet(480, true)
	var v: VBoxContainer = parts[1]
	v.add_child(UI.telemetry("FACTION ELIMINATED", 12, UI.RED))
	v.add_child(UI.title("%s Eliminated" % str(event.get("name", "")), 33))
	var places := ["1st", "2nd", "3rd", "4th"]
	var placement := int(event.get("placement", 0))
	v.add_child(UI.label("Placement: %s" % (places[placement - 1]
		if placement >= 1 and placement <= places.size() else str(placement)), 14))
	for row in [["Placement", int(breakdown.get("placement_gold", 0))],
			["Territory", int(breakdown.get("territory_gold", 0))],
			["Destruction", int(breakdown.get("destruction_gold", 0))],
			["Special buildings", int(breakdown.get("special_gold", 0))]]:
		var h := UI.hbox(12)
		var l := UI.label(row[0], 14)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(UI.label(str(row[1]), 14, UI.BONE, UI.mono_font()))
		v.add_child(h)
	v.add_child(UI.hairline())
	var total_row := UI.hbox(12)
	var tl := UI.title("Gold earned", 19)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	total_row.add_child(tl)
	total_row.add_child(UI.label("+%d" % int(breakdown.get("total", 0)),
		30, UI.BRASS, UI.mono_font()))
	v.add_child(total_row)
	var row := UI.hbox(9)
	var cont := UI.button("Continue", true)
	cont.name = "EliminationContinue"
	cont.pressed.connect(func():
		parts[0].queue_free()
		game["elimination_events"].remove_at(0)
		Store.save_game(game)
		_present_eliminations(on_done))
	row.add_child(cont)
	v.add_child(row)

## After elimination pop-ups: if the current player is the one who
## was eliminated (concede, or a resumed save), advance the turn;
## otherwise just refresh. Pass-device when fog is on.
func _continue_after_elimination() -> void:
	# Next-player pop-up always shows, fog on or off (Tyler M2.3).
	_selected = -1
	_selected_squad_id = ""
	_board.move_hexes = {}
	_board.attack_hexes = []
	if bool(game["players"][int(game["current"])]["eliminated"]):
		GameModel.end_turn(game)
		Store.save_game(game)
		_pass_overlay()
		return
	_refresh()

func _end_turn() -> void:
	if str(game["phase"]) == "finished" \
			or not game.get("elimination_events", []).is_empty() \
			or bool(game["players"][int(game["current"])]["eliminated"]):
		_present_eliminations(_continue_after_elimination)
		return
	# Confirmation before ending the turn (Tyler M2.3).
	confirm_dialog("End turn?", "", "End Turn", func():
		GameModel.end_turn(game)
		_selected = -1
		_selected_squad_id = ""
		_board.move_hexes = {}
		_board.attack_hexes = []
		Store.save_game(game)
		# Next-player pop-up whether fog is on or off (Tyler M2.3).
		_pass_overlay())

func _pass_overlay() -> void:
	_refresh()
	var overlay := ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(UI.DEEP, 0.97)
	add_child(overlay)
	var map_tex := UI.photo("res://assets/theatre-map.png", Vector2.ZERO)
	map_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_tex.modulate = Color(1, 1, 1, 0.25)
	overlay.add_child(map_tex)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := UI.panel()
	panel.custom_minimum_size = Vector2(560, 0)
	center.add_child(panel)
	var v := UI.vbox(12)
	panel.add_child(v)
	var eyebrow := UI.telemetry("PASS DEVICE", 12, UI.MUTED)
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(eyebrow)
	var title_l := UI.title("Hand to Player %d" % (int(game["current"]) + 1), 48)
	title_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title_l)
	var name_l := UI.label(str(_player()["name"]), 18, UI.BONE, UI.display_font())
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(name_l)
	var show := UI.button("I'm Player %d — Show My Turn" % (int(game["current"]) + 1), true)
	show.name = "OverlayClose"
	show.pressed.connect(func():
		overlay.queue_free()
		_refresh())
	v.add_child(show)

func _fog_overlay() -> void:
	# Compact two-column sheet (Tyler M1 #3: was too tall). Only
	# reachable when fog is on — the HUD chip is a plain label
	# otherwise, and this guard keeps it that way.
	if not bool(game["fog"]):
		return
	var parts := overlay_sheet(660)
	var v: VBoxContainer = parts[1]
	v.add_child(UI.title("Fog of War", 27))
	var cols := UI.hbox(24)
	v.add_child(cols)
	var sight_col := UI.vbox(6)
	sight_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(sight_col)
	for row in [["Squad", "2"], ["Recon / Drone squad", "3"], ["Building", "1"],
			["HQ", "2"], ["Radar", "4"], ["On hills", "+1"]]:
		var h := UI.hbox(12)
		var l := UI.label(row[0], 14)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(UI.label(row[1], 14, UI.BONE, UI.mono_font()))
		sight_col.add_child(h)
	var state_col := UI.vbox(6)
	state_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(state_col)
	for row in [["Visible", "Live — terrain, owner, building, detected squads"],
			["Explored", "Last seen — terrain, owner, building, ? squad"],
			["Unexplored", "Nothing"],
			["Forest / Urban", "Squad concealed — detected adjacent to a squad, by Drone within 2, or by Radar"]]:
		var wl := UI.wrap_label("%s — %s" % [row[0], row[1]], 13, UI.MUTED)
		wl.custom_minimum_size.x = 290
		state_col.add_child(wl)
	v.add_child(_close_row(parts[0]))

func _economy_overlay() -> void:
	var pi := int(game["current"])
	var econ := GameModel.income_breakdown(game, pi)
	var parts := overlay_sheet(560)
	var v: VBoxContainer = parts[1]
	v.add_child(UI.title("Turn Economy", 33))
	v.add_child(UI.label("BALANCE: %d Materials" % int(_player()["materials"]),
		13, UI.BONE, UI.mono_font()))
	for line in econ["lines"]:
		var h := UI.hbox(12)
		var l := UI.label(str(line[0]), 14)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		h.add_child(UI.label("+%d" % int(line[1]), 14, UI.BONE, UI.mono_font()))
		v.add_child(h)
	var upkeep_row := UI.hbox(12)
	var ul := UI.label("Unit upkeep", 14)
	ul.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	upkeep_row.add_child(ul)
	upkeep_row.add_child(UI.label("−%d" % int(econ["upkeep"]), 14, UI.BONE, UI.mono_font()))
	v.add_child(upkeep_row)
	var net_row := UI.hbox(12)
	var nl := UI.label("Net", 14, UI.BONE, UI.text_medium_font())
	nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	net_row.add_child(nl)
	net_row.add_child(UI.label("%+d" % int(econ["net"]), 14, UI.BRASS, UI.mono_font()))
	v.add_child(net_row)
	var row := UI.hbox(9)
	var close := UI.button("Close")
	close.name = "OverlayClose"
	close.pressed.connect(func(): parts[0].queue_free())
	row.add_child(close)
	# Draft concession (open design item): elimination on concede.
	var concede := UI.warn_button("Concede")
	concede.pressed.connect(func():
		parts[0].queue_free()
		confirm_dialog("Concede this game?",
			"Your HQ is lost and you are eliminated. Gold is paid now.",
			"Yes — Concede",
			func():
				GameModel.concede(game, pi)
				Store.save_game(game)
				_refresh()
				_present_eliminations(_continue_after_elimination)))
	row.add_child(concede)
	v.add_child(row)

func _inspect_overlay() -> void:
	if _selected < 0:
		return
	var pi := int(game["current"])
	var hex: Dictionary = game["hexes"][_selected]
	var state := GameModel.fog_state(game, pi, _selected)
	var parts := overlay_sheet(640)
	var v: VBoxContainer = parts[1]
	v.add_child(UI.title("Hex Details", 33))
	v.add_child(UI.chip_on(state.capitalize()))
	if state == "unexplored":
		v.add_child(UI.muted_label("Unexplored.", 13))
		v.add_child(_close_row(parts[0]))
		return
	var snap: Dictionary = game["fog_state"][pi]["snap"].get(str(_selected), {})
	var shown_owner := int(hex["owner"]) if state == "visible" else int(snap.get("owner", -1))
	var shown_building := str(hex["building"]) if state == "visible" \
		else str(snap.get("building", ""))
	var shown_special := str(hex["special"]) if state == "visible" \
		else str(snap.get("special", ""))
	v.add_child(UI.label("Hex type: %s" % str(hex["terrain"]).capitalize(), 14))
	var owner_text := "Unclaimed"
	if shown_owner >= 0:
		owner_text = "P%d %s" % [shown_owner + 1, game["players"][shown_owner]["name"]]
	v.add_child(UI.label("Ownership: %s" % owner_text, 14))
	v.add_child(UI.title("Building", 19))
	if shown_building != "":
		var def := Data.building(shown_building)
		v.add_child(UI.label(str(def.get("name", shown_building)), 14))
		v.add_child(UI.wrap_label(str(def.get("effect_text", "")), 13, UI.MUTED))
	elif shown_special != "":
		var sb := Data.special_building(shown_special)
		v.add_child(UI.label("%s (%s)" % [sb.get("name", ""), sb.get("location", "")], 14))
		v.add_child(UI.wrap_label(str(sb.get("effect_text", "")), 13, UI.MUTED))
	else:
		v.add_child(UI.muted_label("No building on this hex.", 13))
	v.add_child(UI.title("Squad", 19))
	var occupant := GameModel.squad_at(game, _selected)
	var fog := GameModel.visibility(game, pi)
	if not occupant.is_empty() and fog["detected"].has(_selected):
		v.add_child(UI.label("%s — P%d %s" % [occupant["name"],
			int(occupant["owner"]) + 1,
			game["players"][int(occupant["owner"])]["name"]], 14))
		for entry in occupant["units"]:
			var unit := Data.unit(str(entry.get("unit_id", "")))
			v.add_child(UI.label("%s · HP %d/%d" % [unit.get("name", ""),
				int(entry.get("hp", 0)), int(entry.get("max_hp", 0))],
				13, UI.BONE, UI.mono_font()))
	elif state == "explored" and bool(snap.get("ghost", false)):
		v.add_child(UI.muted_label("? — enemy squad last seen here.", 13))
	else:
		v.add_child(UI.muted_label("No squad on this hex.", 13))
	v.add_child(_close_row(parts[0]))

func _construction_overlay() -> void:
	var pi := int(game["current"])
	var parts := overlay_sheet(560)
	var v: VBoxContainer = parts[1]
	v.add_child(UI.title("Construction", 33))
	var msg := UI.muted_label("", 13)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 9)
	grid.add_theme_constant_override("v_separation", 9)
	v.add_child(grid)
	for building in Data.buildings:
		var bid := str(building["id"])
		if bid == "hq":
			continue
		var gate := str(building.get("tech_gate", ""))
		var locked: bool = gate != "" and gate not in _player()["owned_techs"]
		var cost := GameModel.build_cost(game, pi, bid, false)
		var b := UI.button("%s — %d Mat%s" % [building["name"], cost,
			" · Locked" if locked else ""])
		b.custom_minimum_size = Vector2(b.custom_minimum_size.x, 58)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.disabled = locked or not GameModel.can_spend(game, pi, cost) \
			or bool(_player()["built_this_turn"])
		b.pressed.connect(func():
			var result := GameModel.build(game, pi, _selected, bid)
			if bool(result.get("ok", false)):
				parts[0].queue_free()
				Store.save_game(game)
				_refresh()
			else:
				msg.text = str(result.get("error", "")))
		grid.add_child(b)
	if bool(_player()["built_this_turn"]):
		msg.text = "One building per turn."
	v.add_child(msg)
	v.add_child(_close_row(parts[0]))

func _recruit_overlay() -> void:
	var pi := int(game["current"])
	var parts := overlay_sheet(640)
	var v: VBoxContainer = parts[1]
	v.add_child(UI.title("Recruit Squad", 33))
	var msg := UI.muted_label("", 13)
	var templates: Array = _player()["templates"]
	if templates.is_empty():
		v.add_child(UI.wrap_label("This faction has no squads yet — build squads in the Squad Editor (via the Faction Editor) before it can recruit anything in a game.", 13, UI.MUTED))
	for template in templates:
		var blockers := GameModel.recruit_blockers(game, pi, _selected, template)
		var cost := GameModel.recruit_cost(game, pi, template.get("units", []), false)
		var upkeep := 0
		for entry in template.get("units", []):
			upkeep += GameModel.unit_upkeep(entry)
		var row := UI.hbox(12)
		row.add_child(UI.emblem("res://assets/emblems/%s.svg" % str(template.get("emblem", "compass")),
			Vector2(36, 36)))
		var info := UI.vbox(0)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(UI.label("Squad \"%s\" — %d units" % [template["name"],
			template.get("units", []).size()], 19, UI.BONE, UI.display_font()))
		info.add_child(UI.muted_label("%d Materials · Upkeep %d/turn%s" % [cost, upkeep,
			" · " + blockers[0] if not blockers.is_empty() else ""], 13))
		row.add_child(info)
		var tmpl: Dictionary = template
		var details_btn := UI.button("Details")
		details_btn.name = "RecruitDetailsButton"
		details_btn.pressed.connect(func(): _recruit_details_overlay(tmpl, cost, upkeep))
		row.add_child(details_btn)
		var recruit_btn := UI.button("Recruit Squad", true)
		recruit_btn.name = "RecruitSquadButton"
		recruit_btn.disabled = not blockers.is_empty()
		var tid := str(template["id"])
		var tname := str(template["name"])
		recruit_btn.pressed.connect(func():
			# Confirmation before recruiting (Tyler M2.3).
			confirm_dialog("Recruit \"%s\"?" % tname,
				"%d Materials · Upkeep %d/turn" % [cost, upkeep],
				"Recruit Squad", func():
					var result := GameModel.recruit(game, pi, _selected, tid)
					if bool(result.get("ok", false)):
						parts[0].queue_free()
						_selected_squad_id = str(result["squad_id"])
						Store.save_game(game)
						_update_highlights()
						_refresh()
					else:
						msg.text = str(result.get("error", ""))))
		row.add_child(recruit_btn)
		v.add_child(row)
	v.add_child(msg)
	v.add_child(_close_row(parts[0]))

## Squad details from the recruitment screen (Tyler M2.3): units,
## loadouts, cost and upkeep; Close returns to recruitment.
func _recruit_details_overlay(template: Dictionary, cost: int, upkeep: int) -> void:
	var parts := overlay_sheet(560)
	var v: VBoxContainer = parts[1]
	v.add_child(UI.title("Squad \"%s\"" % str(template.get("name", "")), 27))
	v.add_child(UI.muted_label("%d Materials · Upkeep %d/turn" % [cost, upkeep], 13))
	for entry in template.get("units", []):
		var unit := Data.unit(str(entry["unit_id"]))
		var row := UI.hbox(12)
		row.add_child(UI.subject_photo("res://assets/photos/" + str(unit.get("image", "")),
			Vector2(84, 56)))
		var info := UI.vbox(2)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(UI.label(str(unit["name"]).to_upper(), 17, UI.BONE, UI.display_font()))
		var bits := []
		bits.append(str(Data.weapon(GameModel.default_weapon_id(entry)).get("name", "")))
		bits.append(str(Data.armour_def(GameModel.default_armour_id(entry)).get("name", "")))
		for slot in entry.get("attachments", {}):
			var att_id := str(entry["attachments"][slot])
			if att_id != "" and att_id != "none":
				bits.append(str(Data.attachment(att_id).get("name", att_id)))
		if str(entry.get("skill_id", "")) != "":
			bits.append(str(Data.skill(str(entry["skill_id"])).get("name", "")))
		bits.append("%d Materials" % GameModel.unit_value(entry))
		bits.append("Upkeep %d/turn" % GameModel.unit_upkeep(entry))
		info.add_child(UI.wrap_label(" · ".join(bits), 12, UI.MUTED))
		row.add_child(info)
		v.add_child(row)
	v.add_child(_close_row(parts[0], "Back"))

func _destroy_overlay() -> void:
	var pi := int(game["current"])
	var hex: Dictionary = game["hexes"][_selected]
	var building_name := str(Data.building(str(hex["building"])).get("name", "building"))
	var parts := overlay_sheet(560, true)
	var overlay: Control = parts[0]
	var v: VBoxContainer = parts[1]
	v.add_child(UI.title("Destroy Building?", 33))
	v.add_child(UI.label("Destroy the %s?" % building_name, 14))
	var row := UI.hbox(9)
	var yes := UI.warn_button("Yes — Destroy It")
	yes.pressed.connect(func():
		GameModel.destroy_building(game, pi, _selected)
		overlay.queue_free()
		Store.save_game(game)
		_refresh())
	row.add_child(yes)
	var no := UI.cancel_button("Cancel — Keep It")
	no.name = "OverlayClose"
	no.pressed.connect(func(): overlay.queue_free())
	row.add_child(no)
	v.add_child(row)

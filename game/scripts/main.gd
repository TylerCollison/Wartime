extends Control
## Router + screenshot/test hooks. Navigation rules are enforced here so
## they cannot drift (docs/design/12-screens-flow.md):
## - Technology only from Faction Editor
## - Loadouts only from a Squad Editor unit
## - Unit Catalog only from Squad Editor; Unit Details only from Catalog
## - Faction Editor only from Factions; Squads only from Faction Editor
## - New Game popup only from World; Game Results from World or
##   Strategic (game end — M1 bug: Strategic was blocked, so a
##   finished game never showed results)

const SCREENS := {
	"splash": "res://scenes/splash.tscn",
	"main_menu": "res://scenes/main_menu.tscn",
	"worlds": "res://scenes/worlds.tscn",
	"world": "res://scenes/world.tscn",
	"strategic": "res://scenes/strategic.tscn",
	"deployment": "res://scenes/deployment.tscn",
	"tactical_battle": "res://scenes/tactical_battle.tscn",
	"factions": "res://scenes/factions.tscn",
	"faction_editor": "res://scenes/faction_editor.tscn",
	"squads": "res://scenes/squads.tscn",
	"unit_catalog": "res://scenes/unit_catalog.tscn",
	"unit_details": "res://scenes/unit_details.tscn",
	"technology": "res://scenes/technology.tscn",
	"loadouts": "res://scenes/loadouts.tscn",
	"game_results": "res://scenes/game_results.tscn",
	"settings": "res://scenes/settings.tscn",
}

# screen -> allowed source screens (empty = anywhere)
const RULES := {
	"technology": ["faction_editor"],
	"loadouts": ["squads"],
	"unit_catalog": ["squads"],
	"unit_details": ["unit_catalog"],
	"faction_editor": ["factions"],
	"squads": ["faction_editor"],
	"game_results": ["world", "strategic"],
	"world": ["worlds", "strategic", "game_results"],
	"strategic": ["world", "deployment", "tactical_battle"],
	"deployment": ["strategic"],
	"tactical_battle": ["deployment", "strategic"],
}

var current := ""
var params: Dictionary = {}
var history: Array = []  # [{screen, params}] for back navigation
var _container: Control

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_container = Control.new()
	_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_container)
	# Launch lands on the splash (Tyler-supplied art); any tap /
	# click / keypress advances. --screen= overrides for the
	# screenshot harness / tests.
	var start := "splash"
	var shot := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--screen="):
			start = arg.trim_prefix("--screen=")
		elif arg.begins_with("--shot="):
			shot = arg.trim_prefix("--shot=")
		elif arg.begins_with("--text-scale="):
			UI.text_scale = clampf(float(arg.trim_prefix("--text-scale=")), 0.8, 1.4)
		elif arg == "--test":
			_run_tests()
			return
		elif arg == "--balance":
			var harness = load("res://tests/balance_harness.gd")
			get_tree().quit(0 if harness.run() else 1)
			return
	# Screenshot/test entry may open any screen directly.
	current = start
	_show(start, _seed_params(start), true)
	if shot != "":
		_capture(shot)

func _seed_params(screen: String) -> Dictionary:
	# Params for direct (screenshot) entry into screens that need context.
	var p := {}
	if not Store.factions.is_empty():
		p["faction_id"] = Store.factions[0]["id"]
	if not Store.worlds.is_empty():
		var wi := 0
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--world-index="):
				wi = clampi(int(arg.trim_prefix("--world-index=")), 0, Store.worlds.size() - 1)
		p["world_id"] = Store.worlds[wi]["id"]
	if not Data.units.is_empty():
		p["unit_id"] = Data.units[0]["id"]
	p["region_id"] = "midwest"
	p["squad_index"] = 0
	if not Store.factions.is_empty() and not Store.factions[0].get("squads", []).is_empty():
		p["squad_id"] = Store.factions[0]["squads"][0]["id"]
	p["unit_index"] = 0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--unit="):
			p["unit_id"] = arg.trim_prefix("--unit=")
		elif arg.begins_with("--unit-index="):
			p["unit_index"] = int(arg.trim_prefix("--unit-index="))
		elif arg.begins_with("--tech="):
			p["tech_id"] = arg.trim_prefix("--tech=")
			p["show_detail"] = true
	return p

## Replace the current screen without growing history (splash ->
## Main Menu: back from the menu must never return to the splash).
func replace(screen: String, p: Dictionary = {}) -> bool:
	history.clear()
	return _show(screen, p, true)

func goto(screen: String, p: Dictionary = {}) -> bool:
	# Forward navigation: rules apply. Same-screen refresh replaces params
	# without growing history.
	if screen != current and current != "":
		if not _show(screen, p, false):
			return false
		history.append({"screen": _prev_screen, "params": _prev_params})
		return true
	# Same-screen refresh (e.g. after deleting a squad) bypasses rules.
	return _show(screen, p, true)

var _prev_screen := ""
var _prev_params: Dictionary = {}

## Back navigation always works: rules gate forward entry only, never the
## return trip (the M0 bug: Technology/Squads -> Faction Editor was blocked
## by the "Faction Editor only from Factions" rule).
func go_back(fallback: String = "", fallback_params: Dictionary = {}) -> bool:
	if not history.is_empty():
		var entry: Dictionary = history.pop_back()
		# If the caller named a target and history disagrees (direct entry),
		# honour the named target.
		if fallback != "" and str(entry.get("screen", "")) != fallback:
			history.clear()
			return _show(fallback, fallback_params, true)
		return _show(str(entry["screen"]), entry.get("params", {}), true)
	if fallback != "":
		return _show(fallback, fallback_params, true)
	return false

## Unwind history to an earlier screen (e.g. Unit Details -> Squad
## Editor after adding a unit, closing Catalog + Details). Forward
## rules don't apply: this is a return trip, like go_back, but
## skipping intermediate screens. Falls back to a direct show.
func return_to(screen: String, p: Dictionary = {}) -> bool:
	for i in range(history.size() - 1, -1, -1):
		if str(history[i].get("screen", "")) == screen:
			history.resize(i)
			return _show(screen, p, true)
	history.clear()
	return _show(screen, p, true)

## Android on-screen keyboard must not cover the focused text
## field (Tyler M2.3): shift the whole screen up by the overlap
## while the keyboard is open, restore when it closes.
func _process(_delta: float) -> void:
	if _container == null:
		return
	var kb := float(DisplayServer.virtual_keyboard_get_height()) \
		if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD) else 0.0
	var shift := 0.0
	if kb > 0.0:
		var focus := get_viewport().gui_get_focus_owner()
		if focus is LineEdit:
			var win_h := float(DisplayServer.window_get_size().y)
			var vp_h := get_viewport_rect().size.y
			var kb_vp := kb * vp_h / maxf(win_h, 1.0)
			shift = UI.keyboard_shift(
				(focus as LineEdit).get_global_rect().end.y
				- _container.position.y, vp_h, kb_vp)
	_container.position.y = -shift

func _notification(what: int) -> void:
	# Android system back button / Esc: close an open colour picker
	# first (Tyler M0.4: picker trapped navigation), else navigate
	# back; quit only at root.
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _close_open_picker():
			return
		if current in ["main_menu", "splash"] or not go_back():
			get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _close_open_picker():
			get_viewport().set_input_as_handled()
		elif current not in ["main_menu", "splash"]:
			go_back()
			get_viewport().set_input_as_handled()

## Colour picker popups currently open (faction editor).
func _open_pickers() -> Array:
	var out: Array = []
	for node in find_children("*", "ColorPickerButton", true, false):
		var popup: PopupPanel = (node as ColorPickerButton).get_popup()
		if popup.visible:
			out.append(popup)
	return out

func _close_open_picker() -> bool:
	var open := _open_pickers()
	for popup in open:
		popup.hide()
	return not open.is_empty()

func _show(screen: String, p: Dictionary, direct: bool) -> bool:
	if not SCREENS.has(screen):
		push_warning("Unknown screen: " + screen)
		return false
	if not direct and RULES.has(screen) and current not in RULES[screen]:
		push_warning("Navigation blocked: %s -> %s" % [current, screen])
		return false
	_prev_screen = current
	_prev_params = params
	for child in _container.get_children():
		child.queue_free()
	var scene: PackedScene = load(SCREENS[screen])
	var node: Control = scene.instantiate()
	node.set_anchors_preset(Control.PRESET_FULL_RECT)
	if node.has_method("setup"):
		node.setup(self, p)
	_container.add_child(node)
	current = screen
	params = p
	return true

func _capture(path: String) -> void:
	for i in 8:
		await get_tree().process_frame
	# --scroll=<px>: pre-scroll the first scroll container (screenshots
	# of below-the-fold content, e.g. the world map).
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--scroll="):
			for node in find_children("*", "ScrollContainer", true, false):
				(node as ScrollContainer).scroll_vertical = int(arg.trim_prefix("--scroll="))
				break
			for i in 4:
				await get_tree().process_frame
	# --press=<text>: press the first button whose text contains it
	# (screenshots of pop-ups/panels, e.g. Add Faction).
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--press="):
			var want := arg.trim_prefix("--press=").replace("_", " ").to_upper()
			for node in find_children("*", "Button", true, false):
				var b := node as Button
				var hit := want in b.text.to_upper()
				if not hit and b.is_visible_in_tree() and not b.disabled:
					for sub in b.find_children("*", "Label", true, false):
						if want in (sub as Label).text.to_upper():
							hit = true
							break
				if hit:
					b.pressed.emit()
					break
			for i in 6:
				await get_tree().process_frame
	# --open-color-picker: open the first colour picker popup
	# (screenshots of the picker presentation).
	if "--open-color-picker" in OS.get_cmdline_user_args():
		for node in find_children("*", "ColorPickerButton", true, false):
			(node as ColorPickerButton).get_popup().popup_centered()
			break
		for i in 6:
			await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var err := get_viewport().get_texture().get_image().save_png(path)
	print("SHOT ", path, " err=", err)
	get_tree().quit(0 if err == OK else 1)

func _run_tests() -> void:
	var test_script = load("res://tests/run_tests.gd")
	var ok: bool = await test_script.run(self)
	print("TESTS: ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)

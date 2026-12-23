extends Control
## Router + screenshot/test hooks. Navigation rules are enforced here so
## they cannot drift (docs/design/12-screens-flow.md):
## - Technology only from Faction Editor
## - Loadouts only from a Squad Editor unit
## - Unit Catalog only from Squad Editor; Unit Details only from Catalog
## - Faction Editor only from Factions; Squads only from Faction Editor
## - New Game popup only from World; Game Results only from World

const SCREENS := {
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
}

# screen -> allowed source screens (empty = anywhere)
const RULES := {
	"technology": ["faction_editor"],
	"loadouts": ["squads"],
	"unit_catalog": ["squads"],
	"unit_details": ["unit_catalog"],
	"faction_editor": ["factions"],
	"squads": ["faction_editor"],
	"game_results": ["world"],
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
	var start := "main_menu"
	var shot := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--screen="):
			start = arg.trim_prefix("--screen=")
		elif arg.begins_with("--shot="):
			shot = arg.trim_prefix("--shot=")
		elif arg == "--test":
			_run_tests()
			return
	# Screenshot/test entry may open any screen directly.
	current = "main_menu"
	_show(start, _seed_params(start), true)
	if shot != "":
		_capture(shot)

func _seed_params(screen: String) -> Dictionary:
	# Params for direct (screenshot) entry into screens that need context.
	var p := {}
	if not Store.factions.is_empty():
		p["faction_id"] = Store.factions[0]["id"]
	if not Store.worlds.is_empty():
		p["world_id"] = Store.worlds[0]["id"]
	if not Data.units.is_empty():
		p["unit_id"] = Data.units[0]["id"]
	p["region_id"] = "midwest"
	p["squad_index"] = 0
	if not Store.factions.is_empty() and not Store.factions[0].get("squads", []).is_empty():
		p["squad_id"] = Store.factions[0]["squads"][0]["id"]
	p["unit_index"] = 0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--tech="):
			p["tech_id"] = arg.trim_prefix("--tech=")
			p["show_detail"] = true
	return p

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

func _notification(what: int) -> void:
	# Android system back button / Esc: close an open colour picker
	# first (Tyler M0.4: picker trapped navigation), else navigate
	# back; quit only at root.
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _close_open_picker():
			return
		if current == "main_menu" or not go_back():
			get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _close_open_picker():
			get_viewport().set_input_as_handled()
		elif current != "main_menu":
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

# Touch -> mouse translation, targeted at the controls that only
# understand mouse input: LineEdit (caret/selection/clear button/
# virtual keyboard focus) and ColorPicker (SV square, hue bar).
# Project-wide emulate_mouse_from_touch is OFF because drag_scroll /
# tech tree / region map handle touch explicitly and emulation would
# double-deliver gestures — but that left text fields uneditable and
# the picker undismissable on Android (Tyler M0.4). Synthetic mouse
# events carry device = TOUCH_MOUSE_DEVICE so gesture watchers can
# ignore them.
const TOUCH_MOUSE_DEVICE := -3
var _touch_mouse_active := false

func _needs_mouse(pos: Vector2) -> bool:
	var node: Node = UI.topmost_control_at(get_tree().root, pos)
	while node != null:
		if node is LineEdit or node is ColorPicker:
			return true
		node = node.get_parent()
	return false

func _push_mouse_button(pos: Vector2, pressed: bool) -> void:
	var mb := InputEventMouseButton.new()
	mb.device = TOUCH_MOUSE_DEVICE
	mb.button_index = MOUSE_BUTTON_LEFT
	mb.position = pos
	mb.global_position = pos
	mb.pressed = pressed
	get_viewport().push_input(mb)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			# Tap outside an open colour picker dismisses it and is
			# consumed, so it cannot also press what is behind.
			for popup in _open_pickers():
				var rect := Rect2(Vector2(popup.position), Vector2(popup.size))
				if not rect.has_point(st.position):
					popup.hide()
					get_viewport().set_input_as_handled()
					return
			if _needs_mouse(st.position):
				_touch_mouse_active = true
				_push_mouse_button(st.position, true)
		elif _touch_mouse_active:
			_touch_mouse_active = false
			_push_mouse_button(st.position, false)
	elif event is InputEventScreenDrag and _touch_mouse_active:
		var sd := event as InputEventScreenDrag
		var mm := InputEventMouseMotion.new()
		mm.device = TOUCH_MOUSE_DEVICE
		mm.position = sd.position
		mm.global_position = sd.position
		mm.relative = sd.relative
		mm.button_mask = MOUSE_BUTTON_MASK_LEFT
		get_viewport().push_input(mm)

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

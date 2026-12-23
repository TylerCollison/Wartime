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
	p["unit_index"] = 0
	return p

func goto(screen: String, p: Dictionary = {}) -> bool:
	return _show(screen, p, false)

func _show(screen: String, p: Dictionary, direct: bool) -> bool:
	if not SCREENS.has(screen):
		push_warning("Unknown screen: " + screen)
		return false
	if not direct and RULES.has(screen) and current not in RULES[screen]:
		push_warning("Navigation blocked: %s -> %s" % [current, screen])
		return false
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
	await RenderingServer.frame_post_draw
	var err := get_viewport().get_texture().get_image().save_png(path)
	print("SHOT ", path, " err=", err)
	get_tree().quit(0 if err == OK else 1)

func _run_tests() -> void:
	var test_script = load("res://tests/run_tests.gd")
	var ok: bool = test_script.run(self)
	print("TESTS: ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)

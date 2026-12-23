extends Node
## Persistent player state: factions + worlds, versioned JSON under user://.
## UUIDs identify factions/worlds; LAN transfer (M4) replaces same-UUID
## copies. Autosaves on every mutation.

const SAVE_PATH := "user://wartime_save.json"
const SCHEMA_VERSION := 1

var factions: Array = []
var worlds: Array = []

func _ready() -> void:
	load_state()

static func new_uuid() -> String:
	var b := Crypto.new().generate_random_bytes(16)
	b[6] = (b[6] & 0x0f) | 0x40
	b[8] = (b[8] & 0x3f) | 0x80
	var h := b.hex_encode()
	return "%s-%s-%s-%s-%s" % [h.substr(0, 8), h.substr(8, 4), h.substr(12, 4), h.substr(16, 4), h.substr(20, 12)]

func load_state() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if parsed is Dictionary and int(parsed.get("schema_version", 0)) == SCHEMA_VERSION:
			factions = parsed.get("factions", [])
			worlds = parsed.get("worlds", [])
			return
	_seed()
	save_state()

func save_state() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({
			"schema_version": SCHEMA_VERSION,
			"factions": factions,
			"worlds": worlds,
		}, "\t"))

func _seed() -> void:
	# First-run seed matching the mockup examples, so every screen has real
	# content to navigate; fully editable/deletable like user data.
	factions = [
		_make_faction("Free State Legion", "Hold the river line", "#7a8b4f", "#c8a24a", 145, 18, 11),
		_make_faction("Crimson Directorate", "Order through strength", "#8e2f2f", "#2b2b30", 70, 9, 14),
		_make_faction("Azure Compact", "Trade winds, steel hulls", "#33526e", "#b8c4cc", 115, 12, 10),
	]
	worlds = [
		_make_world("Prime Campaign", [factions[0]["id"], factions[1]["id"], factions[2]["id"]],
			{"midwest": factions[0]["id"], "great_plains": factions[0]["id"],
			 "northeast": factions[1]["id"], "southeast": factions[2]["id"]}),
		_make_world("Cold River", [factions[0]["id"], factions[1]["id"]],
			{"northeast": factions[1]["id"]}),
		_make_world("Weekend War", [], {}),
	]
	factions[0]["squads"] = [
		{"id": new_uuid(), "name": "River Rats", "emblem": "rat", "units": [
			{"unit_id": "infantry", "weapon_id": "m4", "armour_id": "", "skill_id": "", "attachments": {}},
			{"unit_id": "recon", "weapon_id": "m4", "armour_id": "", "skill_id": "", "attachments": {}},
			{"unit_id": "antitank", "weapon_id": "at4", "armour_id": "", "skill_id": "", "attachments": {}},
		]},
		{"id": new_uuid(), "name": "Anvil", "emblem": "anvil", "units": [
			{"unit_id": "infantry", "weapon_id": "m4", "armour_id": "", "skill_id": "", "attachments": {}},
		]},
	]

func _make_faction(name: String, motto: String, c1: String, c2: String, gold: int, wins: int, losses: int) -> Dictionary:
	return {
		"id": new_uuid(), "name": name, "motto": motto,
		"flag_colors": [c1, c2], "gold": gold,
		"record": {"wins": wins, "losses": losses},
		"owned_techs": Data.starting_tech_ids(),
		"squads": [],
	}

func _make_world(name: String, faction_ids: Array, owners: Dictionary) -> Dictionary:
	return {
		"id": new_uuid(), "name": name, "faction_ids": faction_ids,
		"region_owners": owners, "games": {}, "last_results": {},
	}

# --- factions ---
func faction_by_id(id: String) -> Dictionary:
	for f in factions:
		if f["id"] == id:
			return f
	return {}

func create_faction(name: String, motto: String) -> Dictionary:
	var f := _make_faction(name, motto, "#7a8b4f", "#c8a24a", 0, 0, 0)
	factions.append(f)
	save_state()
	return f

func delete_faction(id: String) -> void:
	factions = factions.filter(func(f): return f["id"] != id)
	for w in worlds:
		w["faction_ids"] = w["faction_ids"].filter(func(x): return x != id)
		for region in w["region_owners"].keys():
			if w["region_owners"][region] == id:
				w["region_owners"].erase(region)
	save_state()

# --- worlds ---
func world_by_id(id: String) -> Dictionary:
	for w in worlds:
		if w["id"] == id:
			return w
	return {}

func create_world(name: String) -> Dictionary:
	var w := _make_world(name, [], {})
	worlds.append(w)
	save_state()
	return w

func delete_world(id: String) -> void:
	worlds = worlds.filter(func(w): return w["id"] != id)
	save_state()

func add_faction_to_world(world_id: String, faction_id: String) -> void:
	var w := world_by_id(world_id)
	if not w.is_empty() and faction_id not in w["faction_ids"]:
		w["faction_ids"].append(faction_id)
		save_state()

func regions_held(world: Dictionary, faction_id: String) -> int:
	var n := 0
	for region in world.get("region_owners", {}):
		if world["region_owners"][region] == faction_id:
			n += 1
	return n

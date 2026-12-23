extends Node
## Persistent player state: factions + worlds, versioned JSON under user://.
## UUIDs identify factions/worlds; LAN transfer (M4) replaces same-UUID
## copies. Autosaves on every mutation.

const SAVE_PATH := "user://wartime_save.json"
const SCHEMA_VERSION := 1

var factions: Array = []
var worlds: Array = []
var save_path := SAVE_PATH  # overridable in tests

func _ready() -> void:
	# Demo seed data is opt-in only (--seed-demo, screenshot harness/tests).
	# A fresh install starts with zero factions and zero worlds.
	load_state("--seed-demo" in OS.get_cmdline_user_args())

static func new_uuid() -> String:
	var b := Crypto.new().generate_random_bytes(16)
	b[6] = (b[6] & 0x0f) | 0x40
	b[8] = (b[8] & 0x3f) | 0x80
	var h := b.hex_encode()
	return "%s-%s-%s-%s-%s" % [h.substr(0, 8), h.substr(8, 4), h.substr(12, 4), h.substr(16, 4), h.substr(20, 12)]

func load_state(seed_demo: bool = false) -> void:
	if FileAccess.file_exists(save_path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(save_path))
		if parsed is Dictionary and int(parsed.get("schema_version", 0)) == SCHEMA_VERSION:
			factions = parsed.get("factions", [])
			worlds = parsed.get("worlds", [])
			return
	# Fresh install: empty. Only the explicit dev flag seeds examples,
	# in memory only (never written over a real save by seeding itself).
	factions = []
	worlds = []
	if seed_demo:
		_seed()
	else:
		save_state()

func save_state() -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({
			"schema_version": SCHEMA_VERSION,
			"factions": factions,
			"worlds": worlds,
		}, "\t"))

func _seed() -> void:
	# Dev-only demo seed (--seed-demo) matching the mockup examples, for the
	# screenshot harness and tests. Never seeded on a fresh install.
	factions = [
		_make_faction("Free State Legion", "Hold the river line.", "#55622F", "#9A7B2D", 145, 18, 11),
		_make_faction("Crimson Directorate", "Order through strength.", "#9F2D20", "#5A3A32", 70, 9, 14),
		_make_faction("Azure Compact", "Trade winds, steel hulls.", "#2F5A7A", "#B8B0A0", 115, 12, 10),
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
	var f := _make_faction(name, motto, "#55622F", "#9A7B2D", 0, 0, 0)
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

func update_faction(id: String, fields: Dictionary) -> void:
	var f := faction_by_id(id)
	if f.is_empty():
		return
	for key in fields:
		f[key] = fields[key]
	save_state()

func squad_by_id(faction_id: String, squad_id: String) -> Dictionary:
	var f := faction_by_id(faction_id)
	for squad in f.get("squads", []):
		if squad["id"] == squad_id:
			return squad
	return {}

func create_squad(faction_id: String, name_text: String, emblem: String) -> Dictionary:
	var f := faction_by_id(faction_id)
	var squad := {"id": new_uuid(), "name": name_text, "emblem": emblem, "units": []}
	f["squads"].append(squad)
	save_state()
	return squad

func delete_squad(faction_id: String, squad_id: String) -> void:
	var f := faction_by_id(faction_id)
	f["squads"] = f["squads"].filter(func(s): return s["id"] != squad_id)
	save_state()

func add_unit_to_squad(faction_id: String, squad_id: String, unit_id: String) -> void:
	var squad := squad_by_id(faction_id, squad_id)
	var unit := Data.unit(unit_id)
	squad["units"].append({
		"unit_id": unit_id,
		"weapon_id": unit.get("weapon_options", [""])[0],
		"armour_id": unit.get("armour_options", [""])[0],
		"skill_id": "",
		"attachments": {},
	})
	save_state()

func remove_unit_from_squad(faction_id: String, squad_id: String, index: int) -> void:
	var squad := squad_by_id(faction_id, squad_id)
	squad["units"].remove_at(index)
	save_state()

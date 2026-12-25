extends Node
## Persistent player state: factions + worlds, versioned JSON under user://.
## UUIDs identify factions/worlds; LAN transfer (M4) replaces same-UUID
## copies. Autosaves on every mutation.

const SAVE_PATH := "user://wartime_save.json"
const SCHEMA_VERSION := 1

var factions: Array = []
var worlds: Array = []
var settings: Dictionary = {"text_scale": 1.0}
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
			_normalize_entries()
			settings = parsed.get("settings", {"text_scale": 1.0})
			UI.text_scale = clampf(float(settings.get("text_scale", 1.0)), 0.8, 1.4)
			return
	# Fresh install: empty. Only the explicit dev flag seeds examples,
	# in memory only (never written over a real save by seeding itself).
	factions = []
	worlds = []
	settings = {"text_scale": 1.0}
	UI.text_scale = 1.0
	if seed_demo:
		_seed()
	else:
		save_state()

## Fill blank weapon/armour ids with the unit's defaults so the
## Loadout screen shows the selected card and every cost surface
## prices the loadout the unit actually fights in (Tyler M2.4:
## blank entries fought in default light armour but were priced
## without its -20 Materials / -1 upkeep). Covers faction squads,
## in-progress game templates and fielded squads.
func _normalize_entries() -> void:
	var squads: Array = []
	for f in factions:
		squads.append_array(f.get("squads", []))
	for w in worlds:
		for region_id in w.get("games", {}):
			var game: Dictionary = w["games"][region_id]
			squads.append_array(game.get("squads", []))
			for player in game.get("players", []):
				squads.append_array(player.get("templates", []))
	for squad in squads:
		for entry in squad.get("units", []):
			if str(entry.get("weapon_id", "")) == "":
				entry["weapon_id"] = GameModel.default_weapon_id(entry)
			if str(entry.get("armour_id", "")) == "":
				entry["armour_id"] = GameModel.default_armour_id(entry)
			if not entry.has("attachments"):
				entry["attachments"] = {}

func save_state() -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({
			"schema_version": SCHEMA_VERSION,
			"factions": factions,
			"worlds": worlds,
			"settings": settings,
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
			{"unit_id": "infantry", "weapon_id": "m4", "armour_id": "inf_light", "skill_id": "", "attachments": {}},
			{"unit_id": "recon", "weapon_id": "m4", "armour_id": "inf_light", "skill_id": "", "attachments": {}},
			{"unit_id": "antitank", "weapon_id": "at4", "armour_id": "inf_light", "skill_id": "", "attachments": {}},
			{"unit_id": "antiair", "weapon_id": "stinger", "armour_id": "inf_light", "skill_id": "", "attachments": {}},
		]},
		{"id": new_uuid(), "name": "Anvil", "emblem": "anvil", "units": [
			{"unit_id": "infantry", "weapon_id": "m4", "armour_id": "inf_light", "skill_id": "", "attachments": {}},
		]},
	]

func _make_faction(name: String, motto: String, c1: String, c2: String, gold: int, wins: int, losses: int) -> Dictionary:
	return {
		"id": new_uuid(), "name": name, "motto": motto,
		"flag_colors": [c1, c2], "flag_symbol": "star", "gold": gold,
		"record": {"wins": wins, "losses": losses},
		"owned_techs": Data.starting_tech_ids(),
		"squads": [],
	}

## Starting squads for a brand-new faction (Tyler M2.3): only the
## four starting units with starting weapons, no attachments/skills,
## each within the 20 squad-cost cap.
static func starting_squads() -> Array:
	var defs := [
		["Rifle Squad", "shield", ["infantry", "infantry", "infantry", "infantry"]],
		["Recon Squad", "eye", ["recon", "recon", "infantry", "infantry"]],
		["Anti-Armour Squad", "spearhead", ["antitank", "antitank", "infantry", "infantry"]],
		["Air Defence Squad", "radar", ["antiair", "antiair", "infantry", "infantry"]],
		["Combined Arms Squad", "chevrons",
			["infantry", "infantry", "recon", "antitank", "antiair"]],
	]
	var out: Array = []
	for def in defs:
		var units: Array = []
		for uid in def[2]:
			var unit := Data.unit(str(uid))
			units.append({"unit_id": uid,
				"weapon_id": unit.get("weapon_options", [""])[0],
				"armour_id": unit.get("armour_options", [""])[0],
				"skill_id": "", "attachments": {}})
		out.append({"id": new_uuid(), "name": def[0],
			"emblem": def[1], "units": units})
	return out

func set_text_scale(scale: float) -> void:
	settings["text_scale"] = clampf(scale, 0.8, 1.4)
	UI.text_scale = float(settings["text_scale"])
	save_state()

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
	f["squads"] = starting_squads()
	factions.append(f)
	save_state()
	return f

## Why a faction cannot be deleted yet ({} = deletable): it is alive
## in an in-progress game, or in a finished game whose results have
## not been presented yet. Deleting it then would strand the game /
## winner payout / region flip. An already-eliminated player in a
## still-playing game does not block: its payout was applied at
## elimination and the game keeps its own name/flag snapshot.
## Escape hatch for an abandoned game: delete its world.
func faction_delete_blocker(id: String) -> Dictionary:
	for w in worlds:
		for region_id in w.get("games", {}):
			var game: Dictionary = w["games"][region_id]
			for player in game.get("players", []):
				if str(player.get("faction_id", "")) == id and \
						(not bool(player.get("eliminated", false)) \
						or str(game.get("phase", "")) == "finished"):
					return {"world_name": str(w.get("name", "")),
						"region_id": str(region_id)}
	return {}

## Delete a faction everywhere it is referenced: world membership,
## region ownership (regions become unclaimed), per-world records,
## and game owner snapshots. Last-results entries keep the faction
## name so the results screen stays readable. Returns false (and
## changes nothing) when faction_delete_blocker blocks.
func delete_faction(id: String) -> bool:
	if not faction_delete_blocker(id).is_empty():
		return false
	var gone := faction_by_id(id)
	factions = factions.filter(func(f): return f["id"] != id)
	for w in worlds:
		w["faction_ids"] = w.get("faction_ids", []).filter(func(x): return str(x) != id)
		for region in w.get("region_owners", {}).keys():
			if str(w["region_owners"][region]) == id:
				w["region_owners"].erase(region)
		if w.has("records"):
			w["records"].erase(id)
		for entry in w.get("last_results", {}).get("entries", []):
			if str(entry.get("faction_id", "")) == id and str(entry.get("name", "")) == "":
				entry["name"] = str(gone.get("name", ""))
		for region_id in w.get("games", {}):
			var game: Dictionary = w["games"][region_id]
			if str(game.get("region_owner_faction", "")) == id:
				game["region_owner_faction"] = ""
			for adj in game.get("adjacent_owners", {}):
				if str(game["adjacent_owners"][adj]) == id:
					game["adjacent_owners"][adj] = ""
	save_state()
	return true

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

## Delete a world with its in-progress games, records and results
## (all stored inside the world). Factions are unaffected.
func delete_world(id: String) -> bool:
	var before := worlds.size()
	worlds = worlds.filter(func(w): return w["id"] != id)
	if worlds.size() == before:
		return false
	save_state()
	return true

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

func rename_squad(faction_id: String, squad_id: String, name_text: String) -> void:
	var squad := squad_by_id(faction_id, squad_id)
	if squad.is_empty():
		return
	var cleaned := name_text.strip_edges()
	squad["name"] = cleaned if cleaned != "" else "Untitled Squad"
	save_state()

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

# --- M1 games ---
## In-progress games live inside their world: world["games"][region_id].
## Autosave after every state-changing action (save_game). Gold payouts
## queued by GameModel are applied exactly once here.

func game_in_progress(world_id: String, region_id: String) -> Dictionary:
	var w := world_by_id(world_id)
	if w.is_empty():
		return {}
	return w.get("games", {}).get(region_id, {})

func start_game(world_id: String, region_id: String, faction_ids: Array,
		config: Dictionary) -> Dictionary:
	var w := world_by_id(world_id)
	var by_id := {}
	for fid in faction_ids:
		by_id[str(fid)] = faction_by_id(str(fid))
	var game := GameModel.new_game(w, region_id, faction_ids, by_id, config)
	GameModel.begin_game(game)
	if not w.has("games"):
		w["games"] = {}
	w["games"][region_id] = game
	save_state()
	return game

func save_game(game: Dictionary) -> void:
	var w := world_by_id(str(game.get("world_id", "")))
	if w.is_empty():
		return
	if not w.has("games"):
		w["games"] = {}
	w["games"][str(game["region_id"])] = game
	apply_payouts(game)
	save_state()

func apply_payouts(game: Dictionary) -> void:
	# Credit Gold + records for queued payouts (elimination / game end).
	# Entries carry balance_before/after for the results screen.
	var w := world_by_id(str(game.get("world_id", "")))
	for payout in game.get("pending_payouts", []):
		if bool(payout.get("applied", false)):
			continue
		payout["applied"] = true
		var f := faction_by_id(str(payout["faction_id"]))
		if f.is_empty():
			continue
		var total := int(payout["breakdown"].get("total", 0))
		payout["balance_before"] = int(f.get("gold", 0))
		f["gold"] = int(f.get("gold", 0)) + total
		payout["balance_after"] = int(f["gold"])
		if not w.is_empty():
			if not w.has("records"):
				w["records"] = {}
			if not w["records"].has(str(f["id"])):
				w["records"][str(f["id"])] = {"wins": 0, "losses": 0}
			var won := int(payout["breakdown"].get("placement", 0)) == 1
			w["records"][str(f["id"])]["wins" if won else "losses"] = \
				int(w["records"][str(f["id"])]["wins" if won else "losses"]) + 1
			if not f.has("record"):
				f["record"] = {"wins": 0, "losses": 0}
			f["record"]["wins" if won else "losses"] = \
				int(f["record"]["wins" if won else "losses"]) + 1

func finish_game(game: Dictionary) -> Dictionary:
	# Region flips to the winner, results stored, in-progress cleared.
	var w := world_by_id(str(game.get("world_id", "")))
	apply_payouts(game)
	var entries: Array = []
	var ordered: Array = range(game["players"].size())
	ordered.sort_custom(func(a, b):
		return int(game["players"][a].get("placement", 99)) \
			< int(game["players"][b].get("placement", 99)))
	for pi in ordered:
		var player: Dictionary = game["players"][pi]
		var breakdown: Dictionary = player.get("gold_breakdown", {})
		var payout := {}
		for p in game.get("pending_payouts", []):
			if int(p.get("player_index", -1)) == int(pi):
				payout = p
		entries.append({
			"faction_id": str(player["faction_id"]),
			"name": str(player.get("name", "")),
			"placement": int(player.get("placement", 0)),
			"placement_gold": int(breakdown.get("placement_gold", 0)),
			"territory_gold": int(breakdown.get("territory_gold", 0)),
			"destruction_gold": int(breakdown.get("destruction_gold", 0)),
			"special_gold": int(breakdown.get("special_gold", 0)),
			"total": int(breakdown.get("total",
				int(breakdown.get("placement_gold", 0))
				+ int(breakdown.get("territory_gold", 0))
				+ int(breakdown.get("destruction_gold", 0))
				+ int(breakdown.get("special_gold", 0)))),
			"balance_before": int(payout.get("balance_before", 0)),
			"balance_after": int(payout.get("balance_after", 0)),
		})
	var results := {"region_id": str(game["region_id"]), "entries": entries}
	if not w.is_empty():
		var winner: int = int(game.get("winner", -1))
		if winner >= 0:
			w["region_owners"][str(game["region_id"])] = \
				str(game["players"][winner]["faction_id"])
		w["last_results"] = results
		if w.has("games"):
			w["games"].erase(str(game["region_id"]))
	save_state()
	return results

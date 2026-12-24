extends Node
## Authored game data (single source of truth), loaded from res://data/*.json.
## Extracted from the mockup by tools/extract_mockup_data.py; see
## docs/implementation-plan.md. Draft numbers stay draft.

var units: Array = []
var weapons: Array = []
var attachments: Array = []
var armour: Array = []
var skills: Array = []
var techs: Array = []
var buildings: Array = []
var regions: Array = []
var special_buildings: Array = []
var rules: Dictionary = {}
var hex_terrain: Dictionary = {}

var _by_id := {}

func _ready() -> void:
	units = _load("units")
	weapons = _load("weapons")
	attachments = _load("attachments")
	armour = _load("armour")
	skills = _load("skills")
	techs = _load("techs")
	buildings = _load("buildings")
	regions = _load("regions")
	special_buildings = _load("special_buildings")
	rules = _load_dict("game_rules")
	hex_terrain = _load_dict("hex_terrain")
	for table in [techs, units, weapons, attachments, armour, skills, buildings, regions, special_buildings]:
		for row in table:
			if row is Dictionary and row.has("id"):
				_by_id[row["id"]] = row
	_normalize()

func _normalize() -> void:
	# Flatten nested unit stats and derive per-unit option lists from the
	# weapon/skill/attachment tables (which key options by unit id).
	for u in units:
		var stats: Dictionary = u.get("stats", {})
		for k in stats:
			u[k] = stats[k]
		u["weapons"] = []
		u["skills"] = []
		for w in weapons:
			if u["id"] in w.get("units", []):
				u["weapons"].append(w["id"])
		for s in skills:
			if u["id"] in s.get("units", []):
				u["skills"].append(s["id"])
	for a in attachments:
		a["slot"] = a.get("slots", [""])[0] if not a.get("slots", []).is_empty() else ""
		a["effect"] = a.get("conditional_effect_text", "")
	for s in skills:
		s["effect"] = s.get("effect_text", "")
	for row in weapons + attachments + armour + skills + units + buildings:
		if row.get("tech_gate") == null:
			row["tech_gate"] = ""

func _load(name: String) -> Array:
	var path := "res://data/%s.json" % name
	if not FileAccess.file_exists(path):
		push_warning("Data file missing: " + path)
		return []
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		for key in parsed:
			if parsed[key] is Array:
				return parsed[key]
	if parsed is Array:
		return parsed
	push_warning("Data file unreadable: " + path)
	return []

func by_id(id: String) -> Dictionary:
	return _by_id.get(id, {})

# IDs collide across tables (tech "ak47" unlocks weapon "ak47"), so
# typed lookups search only their own table.
func _find(table: Array, id: String) -> Dictionary:
	for row in table:
		if str(row.get("id", "")) == id:
			return row
	return {}

func unit(id: String) -> Dictionary: return _find(units, id)
func weapon(id: String) -> Dictionary: return _find(weapons, id)
func attachment(id: String) -> Dictionary: return _find(attachments, id)
func armour_def(id: String) -> Dictionary: return _find(armour, id)
func skill(id: String) -> Dictionary: return _find(skills, id)
func tech(id: String) -> Dictionary: return _find(techs, id)
func building(id: String) -> Dictionary: return _find(buildings, id)
func region(id: String) -> Dictionary: return _find(regions, id)

func unlock_name(kind: String, id: String) -> String:
	var row := {}
	match kind:
		"unit": row = unit(id)
		"weapon": row = weapon(id)
		"attachment": row = attachment(id)
		"armour": row = armour_def(id)
		"skill": row = skill(id)
		"building": row = building(id)
		_: row = by_id(id)
	return str(row.get("name", id))

func display_name(id: String) -> String:
	var row := by_id(id)
	return str(row.get("name", id))

func starting_tech_ids() -> Array:
	var out := []
	for t in techs:
		if t.get("starting", false):
			out.append(t["id"])
	return out

func _load_dict(name: String) -> Dictionary:
	var path := "res://data/%s.json" % name
	if not FileAccess.file_exists(path):
		push_warning("Data file missing: " + path)
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}

func special_building(id: String) -> Dictionary: return _find(special_buildings, id)

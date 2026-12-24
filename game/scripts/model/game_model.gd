class_name GameModel
extends RefCounted
## M1 strategic-loop rules. Engine-light: operates on a plain Dictionary
## game state (JSON-safe, saved inside the world) plus authored Data.
## All draft numbers come from data/game_rules.json.
##
## Combat boundary: M1 uses a draft force-value resolution (see
## resolve_attack) so a full strategic game is playable. M2 owns the
## approved auto-resolve simulation + projection; M3 owns tactical
## battle. Deployment (attacker unit selection) is real in M1.

const TERRAIN_NAMES := {"o": "open", "f": "forest", "u": "urban", "h": "hills", "w": "water"}

# ---------------------------------------------------------------- setup

static func new_game(world: Dictionary, region_id: String, faction_ids: Array,
		factions_by_id: Dictionary, config: Dictionary) -> Dictionary:
	var size_key := str(config.get("map_size", "medium"))
	var size_def: Dictionary = Data.rules.get("map_sizes", {}).get(size_key, {"cols": 7, "rows": 4})
	var cols := int(size_def["cols"])
	var rows := int(size_def["rows"])
	var terrain_rows: Array = Data.hex_terrain.get(region_id, {}).get(size_key, [])
	var hexes: Array = []
	for r in rows:
		for c in cols:
			var ch := "o"
			if r < terrain_rows.size() and c < str(terrain_rows[r]).length():
				ch = str(terrain_rows[r])[c]
			hexes.append({"terrain": TERRAIN_NAMES.get(ch, "open"), "owner": -1,
				"building": "", "special": ""})
	var game := {
		"id": Store.new_uuid(), "world_id": str(world.get("id", "")),
		"region_id": region_id, "map_size": size_key,
		"fog": bool(config.get("fog", true)),
		"battle_mode": str(config.get("battle_mode", "fight")),
		"cols": cols, "rows": rows, "turn": 1, "current": 0,
		"phase": "playing", "winner": -1,
		"seed": int(config.get("seed", 20261223)), "roll_counter": 0,
		"region_owner_faction": str(world.get("region_owners", {}).get(region_id, "")),
		"adjacent_owners": {},
		"players": [], "hexes": hexes, "squads": [], "fog_state": [],
		"pending_payouts": [], "elimination_events": [],
	}
	var region := Data.region(region_id)
	for adj in region.get("adjacency", []):
		game["adjacent_owners"][str(adj)] = str(world.get("region_owners", {}).get(adj, ""))
	for fid in faction_ids:
		var f: Dictionary = factions_by_id.get(str(fid), {})
		game["players"].append({
			"faction_id": str(fid), "name": str(f.get("name", "")),
			"flag_colors": f.get("flag_colors", []).duplicate(),
			"owned_techs": f.get("owned_techs", []).duplicate(),
			"templates": f.get("squads", []).duplicate(true),
			"materials": int(Data.rules.get("starting_materials", 500)),
			"eliminated": false, "placement": 0, "gold_paid": false,
			"built_this_turn": false, "recruited_hexes": [],
			"discount_saved": {},
			"stats": {"peak_hexes": 1, "destruction": 0, "specials_captured": []},
		})
		game["fog_state"].append({"explored": {}, "snap": {}})
	_place_hqs(game)
	_place_specials(game)
	for pi in game["players"].size():
		update_fog(game, pi)
	return game

static func _place_hqs(game: Dictionary) -> void:
	# Far edges, maximising distance: greedy max-min over edge land hexes.
	var cols: int = game["cols"]
	var rows: int = game["rows"]
	var candidates: Array = []
	for idx in game["hexes"].size():
		var c: int = int(idx) % cols
		var r: int = int(idx) / cols
		if game["hexes"][idx]["terrain"] == "water":
			continue
		if c == 0 or r == 0 or c == cols - 1 or r == rows - 1:
			candidates.append(idx)
	if candidates.is_empty():
		candidates = range(game["hexes"].size())
	var chosen: Array = []
	for pi in game["players"].size():
		var best := -1
		var best_score := -1.0
		for idx in candidates:
			if idx in chosen:
				continue
			var score := 0.0
			if chosen.is_empty():
				# First HQ: prefer a corner-ish edge hex.
				var c: int = int(idx) % cols
				var r: int = int(idx) / cols
				score = -float(mini(mini(c, cols - 1 - c), mini(r, rows - 1 - r))) * 10.0 \
					+ float(c + r) * 0.01
			else:
				var min_dist := 999
				for other in chosen:
					min_dist = mini(min_dist, hex_distance(game, idx, other))
				score = float(min_dist)
			if score > best_score:
				best_score = score
				best = idx
		chosen.append(best)
		game["hexes"][best]["owner"] = pi
		game["hexes"][best]["building"] = "hq"

static func _place_specials(game: Dictionary) -> void:
	# Geographic draft placement: each facility has an approximate
	# map_pos fraction in its region; it goes on the nearest free land
	# hex (not an HQ hex, no two specials sharing a hex).
	var cols: int = game["cols"]
	var rows: int = game["rows"]
	for sb in Data.special_buildings:
		if str(sb.get("region", "")) != str(game["region_id"]):
			continue
		var pos: Array = sb.get("map_pos", [0.5, 0.5])
		var tx := float(pos[0]) * float(cols - 1)
		var ty := float(pos[1]) * float(rows - 1)
		var best := -1
		var best_dist := 1e9
		for idx in game["hexes"].size():
			var hex: Dictionary = game["hexes"][idx]
			if hex["terrain"] == "water" or str(hex["building"]) != "" \
					or str(hex["special"]) != "":
				continue
			var d := Vector2(float(idx % cols) - tx, float(idx / cols) - ty).length()
			if d < best_dist:
				best_dist = d
				best = idx
		if best >= 0:
			game["hexes"][best]["special"] = str(sb["id"])

# ---------------------------------------------------------------- hexes

static func neighbors(game: Dictionary, idx: int) -> Array:
	# Odd-r offset coordinates (odd rows shifted right, as drawn).
	var cols: int = game["cols"]
	var rows: int = game["rows"]
	var c: int = int(idx) % cols
	var r: int = int(idx) / cols
	var deltas := [[1, 0], [-1, 0]]
	if r % 2 == 0:
		deltas += [[0, -1], [-1, -1], [0, 1], [-1, 1]]
	else:
		deltas += [[1, -1], [0, -1], [1, 1], [0, 1]]
	var out: Array = []
	for d in deltas:
		var nc: int = c + d[0]
		var nr: int = r + d[1]
		if nc >= 0 and nc < cols and nr >= 0 and nr < rows:
			out.append(nr * cols + nc)
	return out

static func _cube(game: Dictionary, idx: int) -> Vector3i:
	var cols: int = game["cols"]
	var c: int = int(idx) % cols
	var r: int = int(idx) / cols
	var x := c - (r - (r & 1)) / 2
	return Vector3i(x, r, -x - r)

static func hex_distance(game: Dictionary, a: int, b: int) -> int:
	var ca := _cube(game, a)
	var cb := _cube(game, b)
	return (absi(ca.x - cb.x) + absi(ca.y - cb.y) + absi(ca.z - cb.z)) / 2

static func squad_at(game: Dictionary, idx: int) -> Dictionary:
	for squad in game["squads"]:
		if int(squad["hex"]) == idx:
			return squad
	return {}

static func squad_by_id(game: Dictionary, squad_id: String) -> Dictionary:
	for squad in game["squads"]:
		if str(squad["id"]) == squad_id:
			return squad
	return {}

static func player_hex_count(game: Dictionary, pi: int) -> int:
	var n := 0
	for hex in game["hexes"]:
		if int(hex["owner"]) == pi:
			n += 1
	return n

static func _touch_peak(game: Dictionary, pi: int) -> void:
	var stats: Dictionary = game["players"][pi]["stats"]
	stats["peak_hexes"] = maxi(int(stats["peak_hexes"]), player_hex_count(game, pi))

# ---------------------------------------------------------------- costs

static func unit_value(entry: Dictionary) -> int:
	var unit := Data.unit(str(entry.get("unit_id", "")))
	var total := int(unit.get("materials_cost", 0))
	total += int(Data.weapon(str(entry.get("weapon_id", ""))).get("materials_modifier", 0))
	total += int(Data.armour_def(str(entry.get("armour_id", ""))).get("materials_modifier", 0))
	total += int(Data.skill(str(entry.get("skill_id", ""))).get("materials_cost", 0))
	for slot in entry.get("attachments", {}):
		total += int(Data.attachment(str(entry["attachments"][slot])).get("materials_cost", 0))
	return maxi(total, 0)

static func unit_upkeep(entry: Dictionary) -> int:
	var unit := Data.unit(str(entry.get("unit_id", "")))
	var total := int(unit.get("upkeep", 0))
	total += int(Data.weapon(str(entry.get("weapon_id", ""))).get("upkeep_modifier", 0))
	total += int(Data.armour_def(str(entry.get("armour_id", ""))).get("upkeep_modifier", 0))
	total += int(Data.skill(str(entry.get("skill_id", ""))).get("upkeep_cost", 0))
	for slot in entry.get("attachments", {}):
		total += int(Data.attachment(str(entry["attachments"][slot])).get("upkeep_cost", 0))
	return maxi(total, 0)

static func unit_max_hp(entry: Dictionary) -> int:
	var unit := Data.unit(str(entry.get("unit_id", "")))
	return maxi(1, int(unit.get("hp", 1))
		+ int(Data.armour_def(str(entry.get("armour_id", ""))).get("hp_modifier", 0)))

static func squad_value(squad: Dictionary) -> float:
	# Force value: loadout-adjusted Materials value x HP fraction.
	var total := 0.0
	for entry in squad.get("units", []):
		var frac := float(entry.get("hp", unit_max_hp(entry))) / float(unit_max_hp(entry))
		total += float(unit_value(entry)) * clampf(frac, 0.0, 1.0)
	return total

static func template_cost(units: Array) -> int:
	var total := 0
	for entry in units:
		total += unit_value(entry)
	return total

# ------------------------------------------------------- special effects

static func held_specials(game: Dictionary, pi: int) -> Array:
	var out: Array = []
	for hex in game["hexes"]:
		if int(hex["owner"]) == pi and str(hex["special"]) != "":
			out.append(Data.special_building(str(hex["special"])))
	return out

static func _effect_sources(game: Dictionary, pi: int) -> Array:
	# Special-building effects held + region bonus if this player owns
	# the region in the world.
	var out: Array = []
	for sb in held_specials(game, pi):
		for e in sb.get("effects", []):
			out.append(e)
	if str(game["players"][pi]["faction_id"]) == str(game["region_owner_faction"]):
		for e in Data.rules.get("region_bonus_effects", {}).get(str(game["region_id"]), []):
			out.append(e)
	return out

static func _scope_matches(scope: String, entry: Dictionary) -> bool:
	var unit := Data.unit(str(entry.get("unit_id", "")))
	var cat := str(unit.get("category", ""))
	match scope:
		"all_units", "all_squads":
			return true
		"infantry":
			return cat == "infantry"
		"vehicle":
			return cat == "vehicle"
		"aircraft":
			return cat == "aircraft"
		"ground":
			return cat != "aircraft"
		"special_forces_operator":
			return str(entry.get("unit_id", "")) == "sf"
		"infantry_armour":
			return cat == "infantry" or cat == "vehicle"
		"artillery_missile":
			return str(entry.get("unit_id", "")) in ["artillery", "antitank", "mortar"]
		"air_delivered_weapons":
			return cat == "aircraft"
		"fighter":
			return str(entry.get("unit_id", "")) == "fighter"
	return false

static func _apply_discount(game: Dictionary, pi: int, kind: String,
		units: Array, base_cost: int) -> int:
	# kind: recruit_discount / building_discount. Saving caps are
	# per-turn, tracked on the player. Returns discounted cost.
	var player: Dictionary = game["players"][pi]
	var saved: Dictionary = player["discount_saved"]
	var total_saving := 0
	for e in _effect_sources(game, pi):
		if str(e.get("type", "")) != kind:
			continue
		var eligible := base_cost
		if kind == "recruit_discount" and not units.is_empty():
			eligible = 0
			for entry in units:
				if _scope_matches(str(e.get("scope", "all_units")), entry):
					eligible += unit_value(entry)
		if eligible <= 0:
			continue
		var cap := int(e.get("max_saving_per_turn", 99999))
		var used := int(saved.get(kind, 0))
		var saving := mini(int(floor(float(eligible) * float(e.get("percent", 0)) / 100.0)),
			maxi(cap - used, 0))
		saving = mini(saving, base_cost - total_saving)
		if saving > 0:
			total_saving += saving
			saved[kind] = used + saving
	return maxi(base_cost - total_saving, 0)

static func recruit_cost(game: Dictionary, pi: int, units: Array, commit: bool) -> int:
	var base := template_cost(units)
	if not commit:
		# Preview without consuming the per-turn saving cap.
		var saved_before: Dictionary = game["players"][pi]["discount_saved"].duplicate()
		var cost := _apply_discount(game, pi, "recruit_discount", units, base)
		# Picatinny-style loadout discount previews the same way.
		cost = _loadout_discount(game, pi, units, cost)
		game["players"][pi]["discount_saved"] = saved_before
		return cost
	var cost := _apply_discount(game, pi, "recruit_discount", units, base)
	return _loadout_discount(game, pi, units, cost)

static func _loadout_discount(game: Dictionary, pi: int, units: Array, cost: int) -> int:
	var player: Dictionary = game["players"][pi]
	var saved: Dictionary = player["discount_saved"]
	for e in _effect_sources(game, pi):
		if str(e.get("type", "")) != "loadout_discount":
			continue
		var eligible := 0
		for entry in units:
			if str(Data.unit(str(entry.get("unit_id", ""))).get("category", "")) != "infantry":
				continue
			eligible += int(Data.weapon(str(entry.get("weapon_id", ""))).get("materials_modifier", 0))
			for slot in entry.get("attachments", {}):
				eligible += int(Data.attachment(str(entry["attachments"][slot])).get("materials_cost", 0))
		if eligible <= 0:
			continue
		var cap := int(e.get("max_saving_per_turn", 99999))
		var used := int(saved.get("loadout_discount", 0))
		var saving := mini(int(floor(float(eligible) * float(e.get("percent", 0)) / 100.0)),
			maxi(cap - used, 0))
		saving = mini(saving, cost)
		if saving > 0:
			cost -= saving
			saved["loadout_discount"] = used + saving
	return maxi(cost, 0)

# ---------------------------------------------------------------- economy

static func upkeep_total(game: Dictionary, pi: int) -> int:
	var total := 0
	for squad in game["squads"]:
		if int(squad["owner"]) != pi:
			continue
		for entry in squad["units"]:
			total += unit_upkeep(entry)
	# Upkeep discounts (specials + region bonus), capped per turn.
	var saving := 0
	for e in _effect_sources(game, pi):
		if str(e.get("type", "")) != "upkeep_discount":
			continue
		var eligible := 0
		for squad in game["squads"]:
			if int(squad["owner"]) != pi:
				continue
			for entry in squad["units"]:
				if _scope_matches(str(e.get("scope", "all_units")), entry):
					eligible += unit_upkeep(entry)
		saving += mini(int(floor(float(eligible) * float(e.get("percent", 0)) / 100.0)),
			int(e.get("max_saving_per_turn", 99999)))
	return maxi(total - saving, 0)

static func income_breakdown(game: Dictionary, pi: int) -> Dictionary:
	var lines: Array = []
	var player: Dictionary = game["players"][pi]
	var hq_income := 0
	var depot_count := 0
	var hex_income := 0
	var urban_count := 0
	var controlled := 0
	for hex in game["hexes"]:
		if int(hex["owner"]) != pi:
			continue
		controlled += 1
		if str(hex["terrain"]) == "urban":
			urban_count += 1
			hex_income += int(Data.rules.get("urban_hex_income", 25))
		else:
			hex_income += int(Data.rules.get("hex_income", 10))
		if str(hex["building"]) == "hq":
			hq_income += int(Data.building("hq").get("materials_income_per_turn", 100))
		elif str(hex["building"]) == "supply_depot":
			depot_count += 1
	if hq_income > 0:
		lines.append(["HQ income", hq_income])
	if controlled > 0:
		lines.append(["Controlled hexes (%d, %d urban)" % [controlled, urban_count], hex_income])
	var depot_income := mini(depot_count, int(Data.rules.get("supply_depot_payout_cap", 2))) \
		* int(Data.building("supply_depot").get("materials_income_per_turn", 25))
	if depot_count > 0:
		lines.append(["Supply Depot (%d)" % depot_count, depot_income])
	var special_income := 0
	var special_names: Array = []
	for sb in held_specials(game, pi):
		for e in sb.get("effects", []):
			if str(e.get("type", "")) == "materials_income":
				special_income += int(e.get("materials_per_turn", 0))
				special_names.append(str(sb.get("name", "")))
	if special_income > 0:
		lines.append(["Special buildings (%s)" % ", ".join(special_names), special_income])
	# Region bonus + supply lines, combined cap.
	var region_income := 0
	var is_region_owner := str(player["faction_id"]) == str(game["region_owner_faction"]) \
		and str(game["region_owner_faction"]) != ""
	if is_region_owner:
		for e in Data.rules.get("region_bonus_effects", {}).get(str(game["region_id"]), []):
			if str(e.get("type", "")) == "materials_income":
				region_income += int(e.get("materials_per_turn", 0))
	var adjacent_held := 0
	for adj in game["adjacent_owners"]:
		if str(game["adjacent_owners"][adj]) == str(player["faction_id"]) \
				and str(player["faction_id"]) != "":
			adjacent_held += 1
	var supply := mini(adjacent_held * int(Data.rules.get("supply_per_adjacent_region", 20)),
		int(Data.rules.get("supply_cap", 40)))
	var region_supply := mini(region_income + supply,
		int(Data.rules.get("region_supply_cap", 50)))
	if is_region_owner and region_income > 0:
		lines.append(["Region bonus — %s" % Data.region(str(game["region_id"])).get("name", ""),
			mini(region_income, region_supply)])
	if supply > 0:
		lines.append(["Supply lines (%d adjacent held)" % adjacent_held,
			maxi(region_supply - region_income, 0)])
	var income := 0
	for line in lines:
		income += int(line[1])
	var upkeep := upkeep_total(game, pi)
	return {"lines": lines, "income": income, "upkeep": upkeep, "net": income - upkeep}

static func settle_turn(game: Dictionary, pi: int) -> Dictionary:
	var econ := income_breakdown(game, pi)
	game["players"][pi]["materials"] = int(game["players"][pi]["materials"]) + int(econ["net"])
	return econ

static func can_spend(game: Dictionary, pi: int, cost: int) -> bool:
	var materials := int(game["players"][pi]["materials"])
	return materials >= 0 and materials >= cost

# ------------------------------------------------------------ construction

static func build_cost(game: Dictionary, pi: int, building_id: String, commit: bool) -> int:
	var base := int(Data.building(building_id).get("materials_cost", 0))
	if not commit:
		var saved_before: Dictionary = game["players"][pi]["discount_saved"].duplicate()
		var cost := _apply_discount(game, pi, "building_discount", [], base)
		game["players"][pi]["discount_saved"] = saved_before
		return cost
	return _apply_discount(game, pi, "building_discount", [], base)

static func build(game: Dictionary, pi: int, idx: int, building_id: String) -> Dictionary:
	var player: Dictionary = game["players"][pi]
	var hex: Dictionary = game["hexes"][idx]
	var def := Data.building(building_id)
	if def.is_empty() or building_id == "hq":
		return {"ok": false, "error": "Cannot build that."}
	if int(hex["owner"]) != pi:
		return {"ok": false, "error": "Hex not controlled."}
	if str(hex["building"]) != "" or str(hex["special"]) != "":
		return {"ok": false, "error": "Hex already has a building."}
	if bool(player["built_this_turn"]):
		return {"ok": false, "error": "One building per turn."}
	var gate := str(def.get("tech_gate", ""))
	if gate != "" and gate not in player["owned_techs"]:
		return {"ok": false, "error": "Requires %s." % Data.tech(gate).get("name", gate)}
	var cost := build_cost(game, pi, building_id, false)
	if not can_spend(game, pi, cost):
		return {"ok": false, "error": "Not enough Materials."}
	build_cost(game, pi, building_id, true)
	player["materials"] = int(player["materials"]) - cost
	player["built_this_turn"] = true
	hex["building"] = building_id
	update_fog(game, pi)
	return {"ok": true, "cost": cost}

static func destroy_building(game: Dictionary, pi: int, idx: int) -> Dictionary:
	var hex: Dictionary = game["hexes"][idx]
	if int(hex["owner"]) != pi or str(hex["building"]) == "":
		return {"ok": false, "error": "No building to destroy."}
	var def := Data.building(str(hex["building"]))
	if not bool(def.get("destructible", false)):
		return {"ok": false, "error": "Cannot be destroyed."}
	hex["building"] = ""
	return {"ok": true}

# ------------------------------------------------------------- recruitment

static func _building_categories(game: Dictionary, pi: int) -> Dictionary:
	# Unit categories the player can field. HQ enables infantry (draft
	# interpretation, flagged: with only an HQ hex controlled at start
	# there is no empty controlled hex to build a Barracks on, so HQ
	# recruitment must field starting infantry or turn 1 deadlocks).
	var cats := {}
	for hex in game["hexes"]:
		if int(hex["owner"]) != pi:
			continue
		var def := Data.building(str(hex["building"]))
		for cat in def.get("enables_unit_categories", []):
			cats[str(cat)] = true
		if str(hex["building"]) == "hq":
			cats["inf"] = true
	return cats

static func recruit_blockers(game: Dictionary, pi: int, idx: int, template: Dictionary) -> Array:
	var blockers: Array = []
	var hex: Dictionary = game["hexes"][idx]
	var player: Dictionary = game["players"][pi]
	if int(hex["owner"]) != pi or str(hex["building"]) not in ["hq", "barracks"]:
		blockers.append("Recruit at HQ or Barracks.")
	if idx in player["recruited_hexes"]:
		blockers.append("Already recruited here this turn.")
	if not squad_at(game, idx).is_empty():
		blockers.append("Hex already has a squad.")
	var cats := _building_categories(game, pi)
	for entry in template.get("units", []):
		var unit := Data.unit(str(entry.get("unit_id", "")))
		var code := str(unit.get("category_code", ""))
		if not cats.has(code):
			var need: String = str({"inf": "Barracks", "veh": "Vehicle Factory", "air": "Airfield"}.get(code, code))
			if need not in blockers:
				blockers.append("Needs %s." % need)
	var cost := recruit_cost(game, pi, template.get("units", []), false)
	if not can_spend(game, pi, cost):
		blockers.append("Not enough Materials (%d)." % cost)
	if template.get("units", []).is_empty():
		blockers.append("Squad is empty.")
	return blockers

static func recruit(game: Dictionary, pi: int, idx: int, template_id: String) -> Dictionary:
	var player: Dictionary = game["players"][pi]
	var template: Dictionary = {}
	for t in player["templates"]:
		if str(t.get("id", "")) == template_id:
			template = t
	if template.is_empty():
		return {"ok": false, "error": "No such squad."}
	var blockers := recruit_blockers(game, pi, idx, template)
	if not blockers.is_empty():
		return {"ok": false, "error": blockers[0]}
	var cost := recruit_cost(game, pi, template["units"], true)
	player["materials"] = int(player["materials"]) - cost
	player["recruited_hexes"].append(idx)
	var units: Array = []
	for entry in template["units"]:
		var copy: Dictionary = entry.duplicate(true)
		copy["max_hp"] = unit_max_hp(copy)
		copy["hp"] = copy["max_hp"]
		units.append(copy)
	var squad := {"id": Store.new_uuid(), "owner": pi, "name": str(template.get("name", "Squad")),
		"emblem": str(template.get("emblem", "compass")), "hex": idx,
		"units": units, "move_left": 0, "attacked": false}
	squad["move_left"] = squad_hex_move(game, squad)
	game["squads"].append(squad)
	update_fog(game, pi)
	return {"ok": true, "cost": cost, "squad_id": squad["id"]}

static func disband(game: Dictionary, pi: int, squad_id: String) -> Dictionary:
	var squad := squad_by_id(game, squad_id)
	if squad.is_empty() or int(squad["owner"]) != pi:
		return {"ok": false, "error": "No such squad."}
	game["squads"].erase(squad)
	update_fog(game, pi)
	return {"ok": true}

# ---------------------------------------------------------------- movement

static func squad_hex_move(game: Dictionary, squad: Dictionary) -> int:
	var units: Array = squad.get("units", [])
	var transports := 0
	for entry in units:
		if str(entry.get("unit_id", "")) == "ifv":
			transports += 1
	var capacity := transports * 3
	var carried := 0
	var slowest := 99
	for entry in units:
		var unit := Data.unit(str(entry.get("unit_id", "")))
		var is_infantry := str(unit.get("category", "")) == "infantry"
		if is_infantry and carried < capacity:
			carried += 1
			continue  # transported: excluded from slowest-unit rule
		slowest = mini(slowest, int(unit.get("hex_move", 1)))
	if slowest == 99:
		slowest = 1
	for e in _effect_sources(game, int(squad["owner"])):
		if str(e.get("type", "")) == "hex_move":
			var scope := str(e.get("scope", "all_squads"))
			if scope == "all_squads":
				slowest += int(e.get("hex_move", 0))
			elif scope == "squads_containing_air_units":
				for entry in units:
					if str(Data.unit(str(entry.get("unit_id", ""))).get("category", "")) == "aircraft":
						slowest += int(e.get("hex_move", 0))
						break
	return maxi(slowest, 0)

static func _squad_has_ground(squad: Dictionary) -> bool:
	for entry in squad.get("units", []):
		if str(Data.unit(str(entry.get("unit_id", ""))).get("category", "")) != "aircraft":
			return true
	return false

static func _enter_cost(game: Dictionary, squad: Dictionary, idx: int) -> int:
	var terrain := str(game["hexes"][idx]["terrain"])
	if not _squad_has_ground(squad):
		return 1
	if terrain == "water":
		return 99
	var cost := int(Data.rules.get("terrain_move_cost", {}).get(terrain, 1))
	if terrain == "forest":
		for entry in squad["units"]:
			var effects: Dictionary = Data.skill(str(entry.get("skill_id", ""))).get("effects", {})
			if effects.has("forest_move_cost"):
				cost = mini(cost, int(effects["forest_move_cost"]))
	return cost

static func reachable(game: Dictionary, squad: Dictionary) -> Dictionary:
	# Dijkstra over known occupancy: detected enemy squads and friendly
	# squads block; a hidden enemy squad does not (contact on entry).
	var pi := int(squad["owner"])
	var fog := visibility(game, pi)
	var start := int(squad["hex"])
	var dist := {start: 0}
	var prev := {}
	var frontier: Array = [start]
	while not frontier.is_empty():
		var current: int = frontier.pop_front()
		for nb in neighbors(game, current):
			var occupant := squad_at(game, nb)
			if not occupant.is_empty() and int(occupant["owner"]) == pi:
				continue
			if not occupant.is_empty() and fog["detected"].has(nb):
				continue  # attackable, not enterable
			var step := _enter_cost(game, squad, nb)
			if step >= 99:
				continue
			var nd: int = int(dist[current]) + step
			if nd > int(squad["move_left"]):
				continue
			if not dist.has(nb) or nd < int(dist[nb]):
				dist[nb] = nd
				prev[nb] = current
				frontier.append(nb)
	dist.erase(start)
	return {"dist": dist, "prev": prev}

static func attackable(game: Dictionary, squad: Dictionary) -> Array:
	var pi := int(squad["owner"])
	if bool(squad.get("attacked", false)) or int(squad["move_left"]) <= 0:
		return []
	var fog := visibility(game, pi)
	var reach := reachable(game, squad)
	var out: Array = []
	for other in game["squads"]:
		if int(other["owner"]) == pi:
			continue
		var idx := int(other["hex"])
		if not fog["detected"].has(idx):
			continue
		# Attackable if the squad could move into that hex: adjacent to
		# a reachable hex (or its own) within remaining movement.
		var best := 999
		for from in [int(squad["hex"])] + reach["dist"].keys():
			if idx in neighbors(game, int(from)):
				var base := 0 if int(from) == int(squad["hex"]) else int(reach["dist"][from])
				best = mini(best, base + _enter_cost(game, squad, idx))
		if best <= int(squad["move_left"]):
			out.append(idx)
	return out

static func move_squad(game: Dictionary, squad_id: String, dest: int) -> Dictionary:
	var squad := squad_by_id(game, squad_id)
	if squad.is_empty():
		return {"ok": false, "error": "No such squad."}
	var pi := int(squad["owner"])
	var reach := reachable(game, squad)
	if not reach["dist"].has(dest):
		return {"ok": false, "error": "Cannot reach that hex."}
	# Rebuild path.
	var path: Array = [dest]
	var cursor := dest
	while reach["prev"].has(cursor):
		cursor = int(reach["prev"][cursor])
		path.push_front(cursor)
	var contact := false
	var spent := 0
	for step_idx in range(1, path.size()):
		var idx: int = path[step_idx]
		var occupant := squad_at(game, idx)
		if not occupant.is_empty() and int(occupant["owner"]) != pi:
			contact = true  # hidden enemy: stop before it
			break
		spent += _enter_cost(game, squad, idx)
		squad["hex"] = idx
		_capture_hex(game, pi, idx, squad)
	squad["move_left"] = maxi(int(squad["move_left"]) - spent, 0)
	update_fog(game, pi)
	_touch_peak(game, pi)
	return {"ok": true, "contact": contact, "hex": int(squad["hex"])}

static func _capture_hex(game: Dictionary, pi: int, idx: int, squad: Dictionary) -> void:
	if not _squad_has_ground(squad):
		return  # air cannot capture or hold
	var hex: Dictionary = game["hexes"][idx]
	if int(hex["owner"]) == pi:
		return
	hex["owner"] = pi
	var special: String = str(hex["special"])
	if special != "":
		var captured: Array = game["players"][pi]["stats"]["specials_captured"]
		if special not in captured:
			captured.append(special)
	if str(hex["building"]) == "hq":
		# Capturing an HQ eliminates its owner. The HQ hex/building
		# itself passes to the capturer first, then elimination
		# removes the loser's remaining assets.
		for other in game["players"].size():
			if other != pi and not bool(game["players"][other]["eliminated"]):
				# The HQ belonged to whoever has no HQ left standing.
				pass
		_check_hq_eliminations(game, pi)

static func _hq_owner(game: Dictionary, idx: int) -> int:
	return int(game["hexes"][idx]["owner"])

static func _check_hq_eliminations(game: Dictionary, capturer: int) -> void:
	# A player with no HQ hex owned is eliminated. Track HQ hexes by
	# building; ownership just flipped to the capturer.
	for pi in game["players"].size():
		if bool(game["players"][pi]["eliminated"]):
			continue
		var has_hq := false
		for hex in game["hexes"]:
			if str(hex["building"]) == "hq" and int(hex["owner"]) == pi:
				has_hq = true
		if not has_hq:
			eliminate(game, pi)

# --------------------------------------------------------------------- fog

static func visibility(game: Dictionary, pi: int) -> Dictionary:
	var visible := {}
	var detected := {}
	if not bool(game["fog"]):
		for idx in game["hexes"].size():
			visible[idx] = true
		for squad in game["squads"]:
			detected[int(squad["hex"])] = true
		return {"visible": visible, "detected": detected}
	var sight_def: Dictionary = Data.rules.get("sight", {})
	var sources: Array = []  # {idx, sight, kind, detect_range}
	for squad in game["squads"]:
		if int(squad["owner"]) != pi:
			continue
		var sight := int(sight_def.get("squad", 2))
		var detect := 1  # adjacent squad detects concealed
		for entry in squad["units"]:
			sight = maxi(sight, int(Data.unit(str(entry.get("unit_id", ""))).get("squad_sight", 2)))
			var effects: Dictionary = Data.skill(str(entry.get("skill_id", ""))).get("effects", {})
			sight += int(effects.get("squad_sight_modifier", 0))
			detect = maxi(detect, int(effects.get("concealed_detection_hexes", 0)))
			if str(entry.get("unit_id", "")) == "sf":
				detect = maxi(detect, 2)
			if str(entry.get("unit_id", "")) == "drone":
				detect = maxi(detect, 2)
		for e in _effect_sources(game, pi):
			if str(e.get("type", "")) == "squad_sight":
				sight += int(e.get("sight", 0))
		if str(game["hexes"][int(squad["hex"])]["terrain"]) == "hills":
			sight += int(sight_def.get("hills_bonus", 1))
		sources.append({"idx": int(squad["hex"]), "sight": sight,
			"kind": "squad", "detect": detect})
	for idx in game["hexes"].size():
		var hex: Dictionary = game["hexes"][idx]
		if int(hex["owner"]) != pi or str(hex["building"]) == "":
			continue
		var sight := int(Data.building(str(hex["building"])).get("sight", 1))
		if str(hex["building"]) == "radar":
			for e in _effect_sources(game, pi):
				if str(e.get("type", "")) == "radar_sight":
					sight += int(e.get("sight", 0))
		elif str(hex["terrain"]) == "hills":
			sight += int(sight_def.get("hills_bonus", 1))
		sources.append({"idx": idx, "sight": sight,
			"kind": "radar" if str(hex["building"]) == "radar" else "building",
			"detect": sight if str(hex["building"]) == "radar" else 0})
	for idx in game["hexes"].size():
		for source in sources:
			if hex_distance(game, int(source["idx"]), idx) <= int(source["sight"]):
				visible[idx] = true
				break
	for squad in game["squads"]:
		var idx := int(squad["hex"])
		if int(squad["owner"]) == pi:
			detected[idx] = true
			visible[idx] = true
			continue
		if not visible.has(idx):
			continue
		var terrain := str(game["hexes"][idx]["terrain"])
		if terrain != "forest" and terrain != "urban":
			detected[idx] = true
			continue
		for source in sources:
			var d := hex_distance(game, int(source["idx"]), idx)
			var detect_range := int(source["detect"])
			if str(source["kind"]) == "radar":
				# Whiteman-style effect: enemy Radar sight -1 vs air squads.
				for e in _effect_sources(game, int(squad["owner"])):
					if str(e.get("type", "")) == "enemy_radar_sight" \
							and not _squad_has_ground(squad):
						detect_range += int(e.get("sight", 0))
			if d <= detect_range:
				detected[idx] = true
				break
	return {"visible": visible, "detected": detected}

static func update_fog(game: Dictionary, pi: int) -> void:
	if not bool(game["fog"]):
		return
	var fog := visibility(game, pi)
	var state: Dictionary = game["fog_state"][pi]
	for idx in fog["visible"]:
		state["explored"][str(idx)] = true
		var hex: Dictionary = game["hexes"][idx]
		var occupant := squad_at(game, idx)
		var ghost := false
		if not occupant.is_empty() and int(occupant["owner"]) != pi \
				and fog["detected"].has(idx):
			ghost = true
		state["snap"][str(idx)] = {"owner": int(hex["owner"]),
			"building": str(hex["building"]), "special": str(hex["special"]),
			"ghost": ghost}

static func fog_state(game: Dictionary, pi: int, idx: int) -> String:
	if not bool(game["fog"]):
		return "visible"
	var fog := visibility(game, pi)
	if fog["visible"].has(idx):
		return "visible"
	if game["fog_state"][pi]["explored"].has(str(idx)):
		return "explored"
	return "unexplored"

# ------------------------------------------------------------------ combat

static func defender_force(game: Dictionary, squad: Dictionary) -> float:
	var idx := int(squad["hex"])
	var hex: Dictionary = game["hexes"][idx]
	var bonus := float(Data.rules.get("terrain_cover_percent", {}).get(str(hex["terrain"]), 0))
	bonus += float(Data.rules.get("combat", {}).get("fortification_bonus_percent", {})
		.get(str(hex["building"]), 0))
	return squad_value(squad) * (1.0 + bonus / 100.0)

static func _roll(game: Dictionary) -> float:
	# Deterministic seeded RNG: same (seed, counter) -> same roll.
	game["roll_counter"] = int(game["roll_counter"]) + 1
	var rng := RandomNumberGenerator.new()
	rng.seed = int(game["seed"]) * 1000003 + int(game["roll_counter"]) * 9176
	return rng.randf()

static func _apply_damage(game: Dictionary, squad: Dictionary, fraction: float,
		killer: int) -> Dictionary:
	# Distribute HP damage across units (seeded order); dead units are
	# removed and their Materials value credited as destruction.
	var total_hp := 0
	for entry in squad["units"]:
		total_hp += int(entry["hp"])
	var damage := int(round(float(total_hp) * clampf(fraction, 0.0, 1.0)))
	var order: Array = range(squad["units"].size())
	for i in range(order.size() - 1, 0, -1):
		var j := int(_roll(game) * float(i + 1))
		var tmp = order[i]
		order[i] = order[j]
		order[j] = tmp
	var killed_value := 0
	var killed := 0
	for oi in order:
		if damage <= 0:
			break
		var entry: Dictionary = squad["units"][oi]
		var dealt := mini(damage, int(entry["hp"]))
		entry["hp"] = int(entry["hp"]) - dealt
		damage -= dealt
		if int(entry["hp"]) <= 0:
			killed += 1
			killed_value += unit_value(entry)
	squad["units"] = squad["units"].filter(func(e): return int(e["hp"]) > 0)
	if killer >= 0:
		var stats: Dictionary = game["players"][killer]["stats"]
		stats["destruction"] = int(stats["destruction"]) + killed_value
	return {"killed": killed, "killed_value": killed_value}

static func resolve_attack(game: Dictionary, attacker_id: String, target_idx: int,
		selected_indices: Array = []) -> Dictionary:
	## M1 draft resolution (flagged): force-value win probability,
	## HP-fraction casualties both sides, defender retreats/dies on an
	## attacker win, attacker advances if it has ground units.
	## selected_indices: Deployment choice (Fight mode); empty = all.
	var attacker := squad_by_id(game, attacker_id)
	var defender := squad_at(game, target_idx)
	if attacker.is_empty() or defender.is_empty() \
			or int(attacker["owner"]) == int(defender["owner"]):
		return {"ok": false, "error": "No enemy squad there."}
	var api := int(attacker["owner"])
	var dpi := int(defender["owner"])
	# Split held-back units (Deployment) into a stationary squad.
	var held_back: Array = []
	if not selected_indices.is_empty() and selected_indices.size() < attacker["units"].size():
		var chosen: Array = []
		for i in attacker["units"].size():
			if i in selected_indices:
				chosen.append(attacker["units"][i])
			else:
				held_back.append(attacker["units"][i])
		attacker["units"] = chosen
	var att_force := squad_value(attacker)
	var def_force := defender_force(game, defender)
	var p_win := att_force / maxf(att_force + def_force, 1.0)
	var attacker_wins := _roll(game) < p_win
	var combat: Dictionary = Data.rules.get("combat", {})
	var base := float(combat.get("damage_fraction_base", 0.22))
	var ratio := float(combat.get("damage_fraction_ratio", 0.55))
	var spread := float(combat.get("damage_random_spread", 0.3))
	var def_damage := (base + ratio * att_force / maxf(att_force + def_force, 1.0)) \
		* (1.0 + (_roll(game) * 2.0 - 1.0) * spread)
	var att_damage := (base + ratio * def_force / maxf(att_force + def_force, 1.0)) \
		* (1.0 + (_roll(game) * 2.0 - 1.0) * spread)
	if attacker_wins:
		def_damage = maxf(def_damage, 0.45)
		att_damage *= 0.6
	else:
		att_damage = maxf(att_damage, 0.4)
		def_damage *= 0.6
	var def_result := _apply_damage(game, defender, def_damage, api)
	var att_result := _apply_damage(game, attacker, att_damage, dpi)
	attacker["attacked"] = true
	attacker["move_left"] = 0
	var advanced := false
	var defender_gone: bool = defender["units"].is_empty()
	var defender_retreated := false
	if attacker_wins and not attacker["units"].is_empty():
		if not defender_gone:
			# Defender breaks off to an adjacent enterable empty hex.
			var retreat_hex := -1
			for nb in neighbors(game, target_idx):
				if squad_at(game, nb).is_empty() \
						and _enter_cost(game, defender, nb) < 99:
					retreat_hex = nb
					break
			if retreat_hex >= 0:
				defender["hex"] = retreat_hex
				defender_retreated = true
				_capture_hex(game, dpi, retreat_hex, defender)
			else:
				defender_gone = true
				_apply_damage(game, defender, 1.0, api)
		if defender_gone or defender_retreated:
			if _squad_has_ground(attacker):
				attacker["hex"] = target_idx
				advanced = true
				_capture_hex(game, api, target_idx, attacker)
	if defender["units"].is_empty():
		game["squads"].erase(defender)
	if attacker["units"].is_empty():
		game["squads"].erase(attacker)
	elif not held_back.is_empty():
		if advanced or int(attacker["hex"]) != int(defender.get("hex", -1)):
			# Held-back units stay on the origin hex as their own squad
			# if the attackers moved; otherwise they rejoin.
			if advanced:
				var origin := -1
				# Origin is where held-back units were: recompute from
				# attacker start stored before advance is unavailable,
				# so held-back squad takes the hex the attacker left,
				# passed via squad field set by caller if present.
				origin = int(attacker.get("origin_hex", -1))
				if origin >= 0 and squad_at(game, origin).is_empty():
					game["squads"].append({"id": Store.new_uuid(), "owner": api,
						"name": str(attacker["name"]), "emblem": str(attacker["emblem"]),
						"hex": origin, "units": held_back, "move_left": 0,
						"attacked": true})
				else:
					attacker["units"] += held_back
			else:
				attacker["units"] += held_back
	attacker.erase("origin_hex")
	update_fog(game, api)
	update_fog(game, dpi)
	_touch_peak(game, api)
	return {"ok": true, "attacker_wins": attacker_wins, "p_win": p_win,
		"att_force": att_force, "def_force": def_force,
		"attacker_killed": att_result["killed"],
		"defender_killed": def_result["killed"],
		"advanced": advanced, "defender_retreated": defender_retreated,
		"defender_destroyed": defender_gone}

# ------------------------------------------------------- elimination / end

static func alive_players(game: Dictionary) -> Array:
	var out: Array = []
	for pi in game["players"].size():
		if not bool(game["players"][pi]["eliminated"]):
			out.append(pi)
	return out

static func gold_breakdown(game: Dictionary, pi: int, placement: int) -> Dictionary:
	var gold_def: Dictionary = Data.rules.get("gold", {})
	var stats: Dictionary = game["players"][pi]["stats"]
	var placement_gold := 0
	var table: Array = gold_def.get("placement", [50, 30, 15, 5])
	if placement >= 1 and placement <= table.size():
		placement_gold = int(table[placement - 1])
	var peak := int(stats["peak_hexes"])
	var final := player_hex_count(game, pi)
	var territory := mini(int(floor(float(peak + final) / 2.0
		* float(gold_def.get("territory_per_hex", 0.5)))),
		int(gold_def.get("territory_cap", 25)))
	var destruction := mini(int(floor(float(stats["destruction"])
		* float(gold_def.get("destruction_per_materials", 0.01)))),
		int(gold_def.get("destruction_cap", 30)))
	var special: int = stats["specials_captured"].size() * int(gold_def.get("special_capture", 5))
	# Los Alamos / Oak Ridge style: +Gold if held at game end.
	for sb in held_specials(game, pi):
		for e in sb.get("effects", []):
			if str(e.get("type", "")) == "gold_at_results":
				special += int(e.get("gold", 0))
	var scale := 1.0
	if bool(gold_def.get("scale_by_players", true)):
		scale *= float(game["players"].size()) / 2.0
	if bool(gold_def.get("scale_by_map_hexes", true)):
		scale *= float(game["hexes"].size()) \
			/ float(gold_def.get("scale_reference_hexes", 28))
	# Scale each component so the displayed rows sum to the total.
	placement_gold = int(round(float(placement_gold) * scale))
	territory = int(round(float(territory) * scale))
	destruction = int(round(float(destruction) * scale))
	special = int(round(float(special) * scale))
	var total := placement_gold + territory + destruction + special
	return {"placement": placement, "placement_gold": placement_gold,
		"territory_gold": territory, "destruction_gold": destruction,
		"special_gold": special, "total": total}

static func _pay_gold(game: Dictionary, pi: int, placement: int) -> void:
	var player: Dictionary = game["players"][pi]
	if bool(player["gold_paid"]):
		return
	player["gold_paid"] = true
	player["placement"] = placement
	var breakdown := gold_breakdown(game, pi, placement)
	player["gold_breakdown"] = breakdown
	game["pending_payouts"].append({"faction_id": str(player["faction_id"]),
		"player_index": pi, "breakdown": breakdown})

static func eliminate(game: Dictionary, pi: int, cause: String = "hq_capture") -> void:
	var player: Dictionary = game["players"][pi]
	if bool(player["eliminated"]):
		return
	var placement := alive_players(game).size()  # first out = last place
	player["eliminated"] = true
	# Gold paid at elimination (before assets are removed, so held
	# special-building Gold and final territory count as they stand,
	# except the HQ hex already flipped to the capturer).
	_pay_gold(game, pi, placement)
	# Queue the elimination for the UI pop-up (performance + Gold).
	# Persisted in the save, so it survives the app being killed
	# before Continue; older saves have no queue yet.
	if not game.has("elimination_events"):
		game["elimination_events"] = []
	game["elimination_events"].append({
		"player_index": pi, "faction_id": str(player["faction_id"]),
		"name": str(player["name"]), "placement": placement,
		"cause": cause, "breakdown": player.get("gold_breakdown", {}).duplicate()})
	game["squads"] = game["squads"].filter(func(s): return int(s["owner"]) != pi)
	for hex in game["hexes"]:
		if int(hex["owner"]) == pi:
			hex["owner"] = -1
			hex["building"] = ""
	_finish_if_one_left(game)

static func concede(game: Dictionary, pi: int) -> void:
	# Draft concession (open design item): same as elimination.
	eliminate(game, pi, "concede")

static func _finish_if_one_left(game: Dictionary) -> void:
	var alive := alive_players(game)
	if alive.size() == 1 and str(game["phase"]) == "playing":
		game["phase"] = "finished"
		game["winner"] = int(alive[0])
		_pay_gold(game, int(alive[0]), 1)

# ---------------------------------------------------------------- turn flow

static func end_turn(game: Dictionary) -> Dictionary:
	var pi := int(game["current"])
	settle_turn(game, pi)
	_touch_peak(game, pi)
	# Advance to next alive player.
	var next := pi
	for step in range(1, game["players"].size() + 1):
		var candidate: int = (pi + step) % game["players"].size()
		if not bool(game["players"][candidate]["eliminated"]):
			next = candidate
			break
	if next <= pi:
		game["turn"] = int(game["turn"]) + 1
	game["current"] = next
	_begin_turn(game, next)
	return {"next": next, "turn": int(game["turn"])}

static func _begin_turn(game: Dictionary, pi: int) -> void:
	var player: Dictionary = game["players"][pi]
	player["built_this_turn"] = false
	player["recruited_hexes"] = []
	player["discount_saved"] = {}
	for squad in game["squads"]:
		if int(squad["owner"]) == pi:
			squad["move_left"] = squad_hex_move(game, squad)
			squad["attacked"] = false
	update_fog(game, pi)
	_touch_peak(game, pi)

static func begin_game(game: Dictionary) -> void:
	_begin_turn(game, int(game["current"]))

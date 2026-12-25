class_name GameModel
extends RefCounted
## M1 strategic-loop rules. Engine-light: operates on a plain Dictionary
## game state (JSON-safe, saved inside the world) plus authored Data.
## All draft numbers come from data/game_rules.json.
##
## Combat: M2 effective-stats engine + approved auto-resolve
## simulation/projection. Fight mode resolves through the same
## simulation after Deployment until M3 tactical battle.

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
			"flag_symbol": str(f.get("flag_symbol", "star")),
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

## Default weapon/armour for an entry that does not name one.
## Effective stats always fell back to the first option, but the
## cost functions did not (Tyler M2.4): a blank-armour entry fought
## in light armour (-20 Materials / -1 upkeep, +1 Battle Move) yet
## was priced as if it wore none, and identical units cost
## different amounts depending on which creation path made them
## (starting/demo squads blank vs catalog adds explicit). Every
## cost/stat surface now resolves defaults through these helpers.
static func default_weapon_id(entry: Dictionary) -> String:
	var unit := Data.unit(str(entry.get("unit_id", "")))
	var wid := str(entry.get("weapon_id", ""))
	if wid != "" and not Data.weapon(wid).is_empty():
		return wid
	var options: Array = unit.get("weapon_options", [])
	return str(options[0]) if not options.is_empty() else ""

static func default_armour_id(entry: Dictionary) -> String:
	var unit := Data.unit(str(entry.get("unit_id", "")))
	var aid := str(entry.get("armour_id", ""))
	if aid != "" and not Data.armour_def(aid).is_empty():
		return aid
	var options: Array = unit.get("armour_options", [])
	return str(options[0]) if not options.is_empty() else ""

## A fresh entry in the unit's default loadout (first weapon and
## armour options, no skill, no attachments) — the baseline the
## catalog / Unit Details prices describe.
static func default_entry(unit_id: String) -> Dictionary:
	var unit := Data.unit(unit_id)
	return {"unit_id": unit_id,
		"weapon_id": str(unit.get("weapon_options", [""])[0]),
		"armour_id": str(unit.get("armour_options", [""])[0]),
		"skill_id": "", "attachments": {}}

## The single loadout cost computation: base + weapon modifier +
## armour modifier + skill + every attachment, for Materials and
## upkeep alike. Option cards state these same component values;
## Resulting Unit, Squad Editor, recruitment, deduction, force
## value and destruction value all read unit_value/unit_upkeep.
static func cost_breakdown(entry: Dictionary) -> Dictionary:
	var unit := Data.unit(str(entry.get("unit_id", "")))
	var weapon := Data.weapon(default_weapon_id(entry))
	var armour := Data.armour_def(default_armour_id(entry))
	var skill := Data.skill(str(entry.get("skill_id", "")))
	var att_materials := 0
	var att_upkeep := 0
	for slot in entry.get("attachments", {}):
		var att := Data.attachment(str(entry["attachments"][slot]))
		att_materials += int(att.get("materials_cost", 0))
		att_upkeep += int(att.get("upkeep_cost", 0))
	return {
		"base_materials": int(unit.get("materials_cost", 0)),
		"weapon_materials": int(weapon.get("materials_modifier", 0)),
		"armour_materials": int(armour.get("materials_modifier", 0)),
		"skill_materials": int(skill.get("materials_cost", 0)),
		"attachment_materials": att_materials,
		"base_upkeep": int(unit.get("upkeep", 0)),
		"weapon_upkeep": int(weapon.get("upkeep_modifier", 0)),
		"armour_upkeep": int(armour.get("upkeep_modifier", 0)),
		"skill_upkeep": int(skill.get("upkeep_cost", 0)),
		"attachment_upkeep": att_upkeep,
	}

static func unit_value(entry: Dictionary) -> int:
	var b := cost_breakdown(entry)
	return maxi(int(b["base_materials"]) + int(b["weapon_materials"])
		+ int(b["armour_materials"]) + int(b["skill_materials"])
		+ int(b["attachment_materials"]), 0)

static func unit_upkeep(entry: Dictionary) -> int:
	var b := cost_breakdown(entry)
	return maxi(int(b["base_upkeep"]) + int(b["weapon_upkeep"])
		+ int(b["armour_upkeep"]) + int(b["skill_upkeep"])
		+ int(b["attachment_upkeep"]), 0)

static func unit_max_hp(entry: Dictionary) -> int:
	var unit := Data.unit(str(entry.get("unit_id", "")))
	return maxi(1, int(unit.get("hp", 1))
		+ int(Data.armour_def(default_armour_id(entry)).get("hp_modifier", 0)))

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
			eligible += int(Data.weapon(default_weapon_id(entry)).get("materials_modifier", 0))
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
	# No per-turn recruitment limit (Tyler M2.3 removed it);
	# cost, occupancy and building gates still apply.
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
## M2: one effective-stats computation + approved auto-resolve
## simulation (docs/design/09-auto-resolve.md). Fight mode uses the
## same simulation after Deployment until M3 tactical battle.

const GUIDED_WEAPONS := ["javelin", "tow", "hell", "helllite", "stinger"]
const SHAPED_CHARGE_WEAPONS := ["at4", "gustaf", "javelin", "tow", "hell", "helllite", "heat"]
const ANTI_ARMOUR_WEAPONS := ["javelin", "at4", "gustaf", "tow", "hell", "helllite", "heat"]

static func target_type(entry: Dictionary) -> String:
	var cat := str(Data.unit(str(entry.get("unit_id", ""))).get("category", ""))
	if cat == "vehicle":
		return "armour"
	if cat == "aircraft":
		return "air"
	return "infantry"

static func _default_weapon_id(_unit: Dictionary, entry: Dictionary) -> String:
	return default_weapon_id(entry)

static func _default_armour_id(_unit: Dictionary, entry: Dictionary) -> String:
	return default_armour_id(entry)

## The single effective-stats computation. Flat modifiers fold in;
## conditional effects are returned as flags/ids for the simulation
## (and are stated on the Loadout/Unit Details cards from data text).
## aura_accuracy / damage_bonus carry special-building effects when
## the caller has game context; accuracy auras never stack (the
## caller passes the single highest applicable aura).
static func effective_stats(entry: Dictionary, aura_accuracy: int = 0,
		damage_bonus: int = 0) -> Dictionary:
	var unit := Data.unit(str(entry.get("unit_id", "")))
	var weapon := Data.weapon(_default_weapon_id(unit, entry))
	var armour := Data.armour_def(_default_armour_id(unit, entry))
	var skill := Data.skill(str(entry.get("skill_id", "")))
	var effects: Dictionary = skill.get("effects", {})
	var damage := {}
	var accuracy := {}
	# M2.2: ground direct-fire weapons without authored air damage can
	# target air at -50% accuracy, damage vs air capped at 2 (rules in
	# game_rules.json). Authored air damage keeps its values; indirect
	# fire and air-unit weapons without authored air damage cannot
	# target air. Derived values fold skill/attachment modifiers like
	# authored ones, then the cap is re-applied below.
	var combat_rules: Dictionary = Data.rules.get("combat", {})
	var air_cap := int(combat_rules.get("ground_air_damage_cap", 2))
	var air_penalty := int(combat_rules.get(
		"ground_air_accuracy_penalty_percent", 50))
	var ground_dmg = weapon.get("damage", {}).get("infantry")
	if ground_dmg == null:
		ground_dmg = weapon.get("damage", {}).get("armour")
	var ground_acc = weapon.get("accuracy", {}).get("infantry")
	if ground_acc == null:
		ground_acc = weapon.get("accuracy", {}).get("armour")
	var air_derived := str(unit.get("category", "")) in ["infantry", "vehicle"] \
		and not bool(weapon.get("indirect", false)) \
		and not bool(weapon.get("unarmed", false)) \
		and weapon.get("damage", {}).get("air") == null \
		and ground_dmg != null and ground_acc != null
	for target in ["infantry", "armour", "air"]:
		var base_dmg = weapon.get("damage", {}).get(target)
		var base_acc = weapon.get("accuracy", {}).get(target)
		if target == "air" and air_derived:
			base_dmg = mini(int(ground_dmg), air_cap)
			base_acc = int(ground_acc) - air_penalty
		if base_dmg == null or base_acc == null:
			damage[target] = null
			accuracy[target] = null
			continue
		var dmg := int(base_dmg) + damage_bonus
		dmg += int(effects.get("damage_modifier", 0))
		dmg += int(effects.get("damage_vs_" + target, 0))
		if target != "air":
			dmg += int(effects.get("damage_vs_ground", 0))
		var acc := int(base_acc) + int(unit.get("inherent_accuracy_modifier", 0))
		acc += int(effects.get("accuracy_modifier", 0))
		acc += int(effects.get("accuracy_vs_" + target, 0))
		if target != "air":
			acc += int(effects.get("accuracy_vs_ground", 0))
		damage[target] = dmg
		accuracy[target] = acc
	var range_tiles := int(weapon.get("range", 0)) + int(effects.get("range_modifier", 0))
	var battle_move := int(unit.get("battle_move", 0)) \
		+ int(armour.get("battle_move_modifier", 0))
	var attachment_ids: Array = []
	for slot in entry.get("attachments", {}):
		var att_id := str(entry["attachments"][slot])
		if att_id == "" or att_id == "none":
			continue
		var att := Data.attachment(att_id)
		if att.is_empty():
			continue
		attachment_ids.append(att_id)
		var mods: Dictionary = att.get("modifiers", {})
		for target in ["infantry", "armour", "air"]:
			if damage[target] != null:
				damage[target] = int(damage[target]) + int(mods.get("damage", 0))
				accuracy[target] = int(accuracy[target]) + int(mods.get("accuracy", 0))
		range_tiles += int(mods.get("range", 0))
		battle_move += int(mods.get("battle_move", 0))
	for target in ["infantry", "armour", "air"]:
		if accuracy[target] != null:
			accuracy[target] = int(accuracy[target]) + aura_accuracy
			damage[target] = maxi(int(damage[target]), 0)
	if air_derived and damage["air"] != null:
		damage["air"] = mini(int(damage["air"]), air_cap)
	return {
		"unit_id": str(entry.get("unit_id", "")),
		"weapon_id": str(weapon.get("id", "")),
		"armour_id": str(armour.get("id", "")),
		"skill_id": str(entry.get("skill_id", "")),
		"target_type": target_type(entry),
		"category": str(unit.get("category", "")),
		"damage": damage, "accuracy": accuracy,
		"range": maxi(range_tiles, 0),
		"min_range": int(weapon.get("min_range", 0) if weapon.get("min_range") != null else 0),
		"indirect": bool(weapon.get("indirect", false)),
		"air_derived": air_derived,
		"anti_air": bool(weapon.get("anti_air", false)),
		"unarmed": bool(weapon.get("unarmed", false)),
		"hp": unit_max_hp(entry),
		"battle_move": maxi(battle_move, 0),
		"hex_move": int(unit.get("hex_move", 0)),
		"value": unit_value(entry), "upkeep": unit_upkeep(entry),
		"attachments": attachment_ids,
		"skill_effects": effects,
	}

## Target type with the highest expected damage (for stat displays;
## air-only weapons like the Stinger report vs air, not 0 vs infantry).
static func best_target(eff: Dictionary) -> String:
	var best := ""
	var best_expected := -1.0
	for target in ["infantry", "armour", "air"]:
		if eff["damage"].get(target) == null:
			continue
		var expected := float(eff["damage"][target]) \
			* float(eff["accuracy"][target]) / 100.0
		if expected > best_expected:
			best_expected = expected
			best = target
	return best

static func special_aura_for(game: Dictionary, pi: int, entry: Dictionary) -> int:
	var best := 0
	for e in _effect_sources(game, pi):
		if str(e.get("type", "")) == "accuracy_aura" \
				and _scope_matches(str(e.get("scope", "all_units")), entry):
			best = maxi(best, int(e.get("accuracy", 0)))
	return best

static func special_damage_for(game: Dictionary, pi: int, entry: Dictionary) -> int:
	var total := 0
	for e in _effect_sources(game, pi):
		if str(e.get("type", "")) == "damage_bonus" \
				and _scope_matches(str(e.get("scope", "all_units")), entry):
			total += int(e.get("damage", 0))
	return total

static func defender_force(game: Dictionary, squad: Dictionary) -> float:
	var idx := int(squad["hex"])
	var hex: Dictionary = game["hexes"][idx]
	var bonus := float(Data.rules.get("terrain_cover_percent", {}).get(str(hex["terrain"]), 0))
	bonus += float(Data.rules.get("combat", {}).get("fortification_bonus_percent", {})
		.get(str(hex["building"]), 0))
	return squad_value(squad) * (1.0 + bonus / 100.0)

static func _combatant(entry: Dictionary, side: int, index: int) -> Dictionary:
	var eff: Dictionary = entry.get("_eff", {}) if entry.has("_eff") \
		else effective_stats(entry, 0, int(entry.get("_damage_bonus", 0)))
	var max_hp := int(eff["hp"])
	return {"entry": entry.duplicate(true), "side": side, "index": index,
		"eff": eff, "hp": clampi(int(entry.get("hp", max_hp)), 0, max_hp),
		"max_hp": max_hp, "value": int(eff["value"]),
		"special_aura": int(entry.get("_special_aura", 0)),
		"advance": 0, "moved_last": false, "moved_now": false,
		"fired_last": false, "fired_now": false, "marked": false,
		"smoke_used": false, "flare_used": false, "repair_uses": 0,
		"healed_by": {}}

static func _side_alive(combatants: Array, side: int) -> Array:
	var out: Array = []
	for c in combatants:
		if int(c["side"]) == side and int(c["hp"]) > 0:
			out.append(c)
	return out

static func _side_value(combatants: Array, side: int) -> float:
	var total := 0.0
	for c in combatants:
		if int(c["side"]) == side and int(c["hp"]) > 0:
			total += float(c["value"]) * float(c["hp"]) / float(maxi(int(c["max_hp"]), 1))
	return total

static func _distance(a: Dictionary, b: Dictionary, start_range: int) -> int:
	return maxi(start_range - int(a["advance"]) - int(b["advance"]), 0)

static func _aura_for(shooter: Dictionary, combatants: Array) -> int:
	# Highest accuracy aura only: skill auras from other friendly
	# units, the special-building aura, and designator marking for
	# indirect fire never stack.
	var best := int(shooter["special_aura"])
	var indirect := bool(shooter["eff"]["indirect"])
	for other in combatants:
		if int(other["side"]) != int(shooter["side"]) or int(other["hp"]) <= 0 \
				or int(other["index"]) == int(shooter["index"]):
			continue
		var effects: Dictionary = other["eff"]["skill_effects"]
		var aura := int(effects.get("aura_accuracy", 0))
		if aura <= 0:
			continue
		var skill_id := str(other["eff"]["skill_id"])
		if skill_id == "forward_observer" and not indirect:
			continue
		best = maxi(best, aura)
	return best

static func _cover_for(context: Dictionary, side: int) -> float:
	return float(context.get("defender_cover", 0) if side == 1
		else context.get("attacker_cover", 0))

static func _hit_chance(shooter: Dictionary, target: Dictionary,
		combatants: Array, context: Dictionary, start_range: int) -> float:
	var eff: Dictionary = shooter["eff"]
	var ttype := str(target["eff"]["target_type"])
	if eff["accuracy"].get(ttype) == null:
		return 0.0
	var acc := float(eff["accuracy"][ttype]) + float(_aura_for(shooter, combatants))
	if bool(eff["indirect"]) and bool(target["marked"]):
		acc = maxf(acc, float(eff["accuracy"][ttype]) + 8.0)
	var dist := _distance(shooter, target, start_range)
	var atts: Array = eff["attachments"]
	if "lrf" in atts:
		acc += 6.0 if dist >= 5 else -3.0
	if "tracker" in atts:
		acc += 6.0 if bool(target["moved_last"]) else -3.0
	# Target-side conditional modifiers.
	var tatts: Array = target["eff"]["attachments"]
	var weapon_id := str(eff["weapon_id"])
	if weapon_id in GUIDED_WEAPONS and ("aps" in tatts or "dircm" in tatts):
		acc -= 20.0
	if weapon_id == "aam" and "ewsuite" in tatts:
		acc -= 15.0
	if "terrain" in tatts and _cover_for(context, int(target["side"])) > 0.0:
		acc -= 10.0
	if "laser" in tatts:
		acc += 5.0
	if bool(target["fired_last"]):
		var tweapon := str(target["eff"]["weapon_id"])
		if dist > 3 and (tweapon == "honeybadger" or "supp" in tatts):
			acc -= 15.0
		elif dist > 3 and "flash" in tatts:
			acc -= 10.0
		if "comp" in tatts:
			acc += 10.0
	# Jamming: ECM attachment / EW Operator skill on the target side.
	for other in combatants:
		if int(other["side"]) == int(shooter["side"]) or int(other["hp"]) <= 0:
			continue
		if _distance(shooter, other, start_range) <= 5 and (
				"ecm" in other["eff"]["attachments"]
				or str(other["eff"]["skill_id"]) == "ew_operator"):
			acc -= 8.0
			break
	# Cover (terrain + fortification, stacking capped in rules).
	var cover := minf(_cover_for(context, int(target["side"])),
		float(Data.rules.get("combat", {}).get("cover_cap_percent", 30)))
	var effects: Dictionary = eff["skill_effects"]
	if effects.has("cover_penalty_multiplier"):
		cover *= float(effects["cover_penalty_multiplier"])
	if bool(eff["indirect"]):
		cover *= 0.5
	acc -= cover
	return clampf(acc, 0.0, 100.0)

static func _damage_dealt(shooter: Dictionary, target: Dictionary,
		context: Dictionary) -> int:
	var eff: Dictionary = shooter["eff"]
	var ttype := str(target["eff"]["target_type"])
	if eff["damage"].get(ttype) == null:
		return 0
	var dmg := int(eff["damage"][ttype])
	var atts: Array = eff["attachments"]
	var cover := _cover_for(context, int(target["side"]))
	if "thermobaric" in atts:
		if ttype == "infantry" and cover > 0.0:
			dmg += 3
		if ttype == "armour":
			dmg -= 3
	var effects: Dictionary = eff["skill_effects"]
	if effects.has("damage_vs_covered_targets") and cover > 0.0:
		dmg += int(effects["damage_vs_covered_targets"])
	if str(eff["weapon_id"]) == "heat" and int(target["side"]) == 1 \
			and bool(context.get("fortified", false)):
		dmg += 3
	# Damage reduction: cage armour / Reactive Armour Crew, ignored
	# by tandem warheads; minimum 1.
	var reduction := 0
	if "tandem" not in atts:
		if "cage" in target["eff"]["attachments"] \
				and str(eff["weapon_id"]) in SHAPED_CHARGE_WEAPONS:
			reduction = maxi(reduction, 2)
		var teffects: Dictionary = target["eff"]["skill_effects"]
		if teffects.has("anti_armour_damage_reduction") \
				and str(eff["weapon_id"]) in ANTI_ARMOUR_WEAPONS:
			reduction = maxi(reduction,
				int(teffects["anti_armour_damage_reduction"]))
	if dmg > 0:
		dmg = maxi(dmg - reduction, 1)
	if ttype == "air" and bool(eff.get("air_derived", false)):
		dmg = mini(dmg, int(Data.rules.get("combat", {}).get(
			"ground_air_damage_cap", 2)))
	return maxi(dmg, 0)

static func _can_target(shooter: Dictionary, target: Dictionary,
		context: Dictionary, start_range: int, smoke_rounds: Dictionary,
		round_no: int) -> bool:
	if int(target["hp"]) <= 0:
		return false
	var eff: Dictionary = shooter["eff"]
	if bool(eff["unarmed"]):
		return false
	var ttype := str(target["eff"]["target_type"])
	if eff["damage"].get(ttype) == null:
		return false
	var dist := _distance(shooter, target, start_range)
	if dist > int(eff["range"]) or dist < int(eff["min_range"]):
		return false
	if not bool(eff["indirect"]) \
			and int(smoke_rounds.get(int(target["side"]), -1)) == round_no:
		return false
	return true

## Pure simulation: entries are copied, never mutated. Context:
## attacker_cover / defender_cover (percent), fortified (defender
## on a Fortification), seed. Returns outcome + survivor HP by
## original index per side.
static func simulate_battle(attacker_entries: Array, defender_entries: Array,
		context: Dictionary, seed_value: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var combatants: Array = []
	for i in attacker_entries.size():
		combatants.append(_combatant(attacker_entries[i], 0, i))
	for i in defender_entries.size():
		combatants.append(_combatant(defender_entries[i], 1, i))
	var start_values := [_side_value(combatants, 0), _side_value(combatants, 1)]
	var start_range := 0
	for c in combatants:
		if not bool(c["eff"]["unarmed"]):
			start_range = maxi(start_range, int(c["eff"]["range"]))
	var result := {"attacker_wins": false, "defender_destroyed": false,
		"defender_broke": false, "attacker_broke": false, "rounds": 0,
		"attacker_killed": 0, "defender_killed": 0,
		"attacker_killed_value": 0, "defender_killed_value": 0,
		"attacker_hp": {}, "defender_hp": {}}
	# Neither side can hurt the other: defender holds, no casualties.
	var any_damage := false
	for c in combatants:
		for other in combatants:
			if int(other["side"]) != int(c["side"]) \
					and c["eff"]["damage"].get(str(other["eff"]["target_type"])) != null \
					and int(c["eff"]["damage"][str(other["eff"]["target_type"])]) > 0:
				any_damage = true
	if not any_damage or start_range == 0:
		_finish_sim(result, combatants)
		return result
	var combat_rules: Dictionary = Data.rules.get("combat", {})
	# M2.1 break-off: attacker 50% of starting value lost, defender
	# 40%, fortified defender 50% (game_rules.json; second pass).
	var break_attacker := float(combat_rules.get(
		"attacker_break_off_fraction", 0.5))
	var break_defender := float(combat_rules.get(
		"fortified_break_off_fraction", 0.50)) \
		if bool(context.get("fortified", false)) else float(
			combat_rules.get("defender_break_off_fraction", 0.40))
	var max_rounds := int(combat_rules.get("max_rounds", 30))
	var smoke_rounds := {}
	for round_no in range(1, max_rounds + 1):
		result["rounds"] = round_no
		# Driver-Mechanic self-repair at the start of the round.
		for c in combatants:
			var effects: Dictionary = c["eff"]["skill_effects"]
			if int(c["hp"]) > 0 and int(c["hp"]) < int(c["max_hp"]) \
					and effects.has("self_repair_hp") \
					and int(c["repair_uses"]) < int(effects.get("self_repair_max_uses", 0)):
				c["repair_uses"] = int(c["repair_uses"]) + 1
				c["hp"] = mini(int(c["max_hp"]),
					int(c["hp"]) + int(effects["self_repair_hp"]))
		var order := _side_alive(combatants, 0) + _side_alive(combatants, 1)
		# Range order; equal range shuffled with the seeded RNG so
		# neither side systematically fires first. M2.1: in round 1
		# indirect-fire units take their opening shot before any
		# direct-fire unit fires or shorter-ranged attackers close
		# (they still need the target inside range and outside their
		# minimum range; later rounds use plain range order).
		for c in order:
			c["_tie"] = rng.randf()
		var opening := round_no == 1
		order.sort_custom(func(a, b):
			if opening and bool(a["eff"]["indirect"]) \
					!= bool(b["eff"]["indirect"]):
				return bool(a["eff"]["indirect"])
			if int(a["eff"]["range"]) != int(b["eff"]["range"]):
				return int(a["eff"]["range"]) > int(b["eff"]["range"])
			return float(a["_tie"]) < float(b["_tie"]))
		for c in order:
			if int(c["hp"]) <= 0:
				continue
			var side := int(c["side"])
			var enemies := _side_alive(combatants, 1 - side)
			if enemies.is_empty():
				break
			# Smoke launcher: once per battle, protects the squad
			# from direct fire this round instead of firing.
			if "smoke" in c["eff"]["attachments"] and not bool(c["smoke_used"]):
				c["smoke_used"] = true
				smoke_rounds[side] = round_no
				continue
			# Medic heals instead of firing.
			var effects: Dictionary = c["eff"]["skill_effects"]
			if effects.has("heal_hp"):
				var patient: Dictionary = {}
				var worst := 1.0
				for friend in _side_alive(combatants, side):
					if int(friend["index"]) == int(c["index"]) \
							or str(friend["eff"]["category"]) != "infantry" \
							or int(friend["hp"]) >= int(friend["max_hp"]) \
							or friend["healed_by"].has(int(c["index"])):
						continue
					var frac := float(friend["hp"]) / float(friend["max_hp"])
					if frac < worst:
						worst = frac
						patient = friend
				if not patient.is_empty():
					patient["healed_by"][int(c["index"])] = true
					patient["hp"] = mini(int(patient["max_hp"]),
						int(patient["hp"]) + int(effects["heal_hp"]))
					continue
			# Pick the target dealing most expected damage.
			var best_target: Dictionary = {}
			var best_expected := -1.0
			for enemy in enemies:
				if not _can_target(c, enemy, context, start_range,
						smoke_rounds, round_no):
					continue
				var expected := _hit_chance(c, enemy, combatants, context,
					start_range) / 100.0 * float(_damage_dealt(c, enemy, context))
				if expected > best_expected:
					best_expected = expected
					best_target = enemy
			if best_target.is_empty():
				# Outranged (or inside minimum range): close (or
				# fall back) using Battle Move; no firing this
				# round. Indirect fire never fires after moving.
				var can_hurt := false
				var too_close := false
				for enemy in enemies:
					if c["eff"]["damage"].get(str(enemy["eff"]["target_type"])) != null:
						can_hurt = true
						if _distance(c, enemy, start_range) < int(c["eff"]["min_range"]):
							too_close = true
				if can_hurt and not bool(c["eff"]["unarmed"]):
					c["advance"] = int(c["advance"]) + (-int(c["eff"]["battle_move"])
						if too_close else int(c["eff"]["battle_move"]))
					c["moved_now"] = true
				continue
			c["fired_now"] = true
			# Flares: first guided weapon fired at this unit misses.
			if str(c["eff"]["weapon_id"]) in GUIDED_WEAPONS \
					and "flare" in best_target["eff"]["attachments"] \
					and not bool(best_target["flare_used"]):
				best_target["flare_used"] = true
				continue
			var chance := _hit_chance(c, best_target, combatants, context, start_range)
			if rng.randf() * 100.0 < chance:
				var dmg := _damage_dealt(c, best_target, context)
				best_target["hp"] = maxi(int(best_target["hp"]) - dmg, 0)
				if "designator" in c["eff"]["attachments"]:
					best_target["marked"] = true
		for c in combatants:
			c["moved_last"] = bool(c["moved_now"])
			c["fired_last"] = bool(c["fired_now"])
			c["moved_now"] = false
			c["fired_now"] = false
		var att_alive := not _side_alive(combatants, 0).is_empty()
		var def_alive := not _side_alive(combatants, 1).is_empty()
		if not att_alive or not def_alive:
			# Both wiped in the same round: defender holds.
			result["attacker_wins"] = att_alive and not def_alive
			result["defender_destroyed"] = not def_alive
			break
		var att_loss := 1.0 - _side_value(combatants, 0) / maxf(float(start_values[0]), 1.0)
		var def_loss := 1.0 - _side_value(combatants, 1) / maxf(float(start_values[1]), 1.0)
		if def_loss >= break_defender and att_loss < break_attacker:
			result["attacker_wins"] = true
			result["defender_broke"] = true
			break
		if att_loss >= break_attacker:
			result["attacker_broke"] = true
			break
		if round_no == max_rounds:
			result["attacker_broke"] = true
	_finish_sim(result, combatants)
	return result

static func _finish_sim(result: Dictionary, combatants: Array) -> void:
	for c in combatants:
		var key := "attacker_hp" if int(c["side"]) == 0 else "defender_hp"
		result[key][int(c["index"])] = int(c["hp"])
		if int(c["hp"]) <= 0:
			if int(c["side"]) == 0:
				result["attacker_killed"] = int(result["attacker_killed"]) + 1
				result["defender_killed_value"] = int(result["defender_killed_value"]) + int(c["value"])
			else:
				result["defender_killed"] = int(result["defender_killed"]) + 1
				result["attacker_killed_value"] = int(result["attacker_killed_value"]) + int(c["value"])

static func _battle_context(game: Dictionary, attacker: Dictionary,
		defender: Dictionary) -> Dictionary:
	var att_hex: Dictionary = game["hexes"][int(attacker["hex"])]
	var def_hex: Dictionary = game["hexes"][int(defender["hex"])]
	var cover: Dictionary = Data.rules.get("terrain_cover_percent", {})
	var fort: Dictionary = Data.rules.get("combat", {}).get("fortification_bonus_percent", {})
	return {
		"attacker_cover": float(cover.get(str(att_hex["terrain"]), 0))
			+ float(fort.get(str(att_hex["building"]), 0)),
		"defender_cover": float(cover.get(str(def_hex["terrain"]), 0))
			+ float(fort.get(str(def_hex["building"]), 0)),
		"fortified": str(def_hex["building"]) in ["fortification", "fortification_mk_ii"],
	}

static func _entries_with_specials(game: Dictionary, pi: int, units: Array) -> Array:
	var out: Array = []
	for entry in units:
		var copy: Dictionary = entry.duplicate(true)
		copy["_special_aura"] = special_aura_for(game, pi, entry)
		copy["_damage_bonus"] = special_damage_for(game, pi, entry)
		copy["_eff"] = effective_stats(copy, 0, int(copy["_damage_bonus"]))
		out.append(copy)
	return out

## Monte Carlo projection (~500 runs) for the confirmation pop-up.
## Does not mutate the game.
static func project_attack(game: Dictionary, attacker_id: String,
		target_idx: int, selected_indices: Array = [], runs: int = 500) -> Dictionary:
	var attacker := squad_by_id(game, attacker_id)
	var defender := squad_at(game, target_idx)
	if attacker.is_empty() or defender.is_empty():
		return {}
	var att_units: Array = attacker["units"]
	if not selected_indices.is_empty():
		att_units = []
		for i in selected_indices:
			if int(i) >= 0 and int(i) < attacker["units"].size():
				att_units.append(attacker["units"][int(i)])
	var att_entries := _entries_with_specials(game, int(attacker["owner"]), att_units)
	var def_entries := _entries_with_specials(game, int(defender["owner"]), defender["units"])
	var context := _battle_context(game, attacker, defender)
	var base_seed := int(game["seed"]) * 1000003 + int(game["roll_counter"]) * 9176
	var wins := 0
	var att_losses: Array = []
	var def_losses: Array = []
	var started := Time.get_ticks_msec()
	for i in runs:
		var sim := simulate_battle(att_entries, def_entries, context, base_seed + i * 7919)
		if bool(sim["attacker_wins"]):
			wins += 1
		att_losses.append(int(sim["attacker_killed"]))
		def_losses.append(int(sim["defender_killed"]))
	att_losses.sort()
	def_losses.sort()
	var median_att := int(att_losses[runs / 2]) if runs > 0 else 0
	var median_def := int(def_losses[runs / 2]) if runs > 0 else 0
	var expected_att := 0.0
	var expected_def := 0.0
	for v in att_losses:
		expected_att += float(v)
	for v in def_losses:
		expected_def += float(v)
	if runs > 0:
		expected_att /= float(runs)
		expected_def /= float(runs)
	var att_force := 0.0
	for entry in att_units:
		att_force += float(unit_value(entry)) * clampf(
			float(entry.get("hp", unit_max_hp(entry))) / float(unit_max_hp(entry)), 0.0, 1.0)
	return {"runs": runs, "win_chance": float(wins) / float(maxi(runs, 1)),
		"median_attacker_losses": median_att, "median_defender_losses": median_def,
		"expected_attacker_losses": expected_att,
		"expected_defender_losses": expected_def,
		"att_force": att_force, "def_force": defender_force(game, defender),
		"elapsed_ms": int(Time.get_ticks_msec() - started)}

## Path the attacker travels to reach the attacked hex: origin,
## intermediate hexes, staging hex adjacent to the target.
## Tyler M2.3: intermediate hexes are captured on advance, like
## a normal move path.
static func attack_path(game: Dictionary, squad: Dictionary, target_idx: int) -> Array:
	var origin := int(squad["hex"])
	if target_idx in neighbors(game, origin):
		return [origin]
	var reach := reachable(game, squad)
	var best_from := -1
	var best := 999
	for from in reach["dist"].keys():
		if target_idx in neighbors(game, int(from)):
			var total := int(reach["dist"][from]) + _enter_cost(game, squad, target_idx)
			if total < best:
				best = total
				best_from = int(from)
	if best_from < 0:
		return [origin]
	var path: Array = [best_from]
	var cursor := best_from
	while reach["prev"].has(cursor):
		cursor = int(reach["prev"][cursor])
		path.push_front(cursor)
	return path

static func resolve_attack(game: Dictionary, attacker_id: String, target_idx: int,
		selected_indices: Array = []) -> Dictionary:
	## M2: one real run of the approved simulation. selected_indices:
	## Deployment choice (Fight mode); empty = all units.
	var attacker := squad_by_id(game, attacker_id)
	var defender := squad_at(game, target_idx)
	if attacker.is_empty() or defender.is_empty() \
			or int(attacker["owner"]) == int(defender["owner"]):
		return {"ok": false, "error": "No enemy squad there."}
	var api := int(attacker["owner"])
	var dpi := int(defender["owner"])
	var origin := int(attacker["hex"])
	var path := attack_path(game, attacker, target_idx)
	var held_back: Array = []
	var chosen: Array = []
	if selected_indices.is_empty():
		chosen = attacker["units"].duplicate()
	else:
		for i in attacker["units"].size():
			if i in selected_indices:
				chosen.append(attacker["units"][i])
			else:
				held_back.append(attacker["units"][i])
	var att_entries := _entries_with_specials(game, api, chosen)
	var def_entries := _entries_with_specials(game, dpi, defender["units"])
	var context := _battle_context(game, attacker, defender)
	var att_force := 0.0
	for entry in chosen:
		att_force += float(unit_value(entry)) * clampf(
			float(entry.get("hp", unit_max_hp(entry))) / float(unit_max_hp(entry)), 0.0, 1.0)
	var def_force := defender_force(game, defender)
	game["roll_counter"] = int(game["roll_counter"]) + 1
	var seed_value := int(game["seed"]) * 1000003 + int(game["roll_counter"]) * 9176
	var sim := simulate_battle(att_entries, def_entries, context, seed_value)
	# Apply survivor HP / deaths.
	var new_att: Array = []
	for i in chosen.size():
		var hp := int(sim["attacker_hp"].get(i, 0))
		if hp > 0:
			chosen[i]["hp"] = hp
			chosen[i]["max_hp"] = unit_max_hp(chosen[i])
			new_att.append(chosen[i])
	var new_def: Array = []
	for i in defender["units"].size():
		var hp := int(sim["defender_hp"].get(i, 0))
		if hp > 0:
			defender["units"][i]["hp"] = hp
			defender["units"][i]["max_hp"] = unit_max_hp(defender["units"][i])
			new_def.append(defender["units"][i])
	defender["units"] = new_def
	attacker["units"] = new_att
	var att_stats: Dictionary = game["players"][api]["stats"]
	att_stats["destruction"] = int(att_stats["destruction"]) \
		+ int(sim["attacker_killed_value"])
	var def_stats: Dictionary = game["players"][dpi]["stats"]
	def_stats["destruction"] = int(def_stats["destruction"]) \
		+ int(sim["defender_killed_value"])
	attacker["attacked"] = true
	attacker["move_left"] = 0
	var advanced := false
	var defender_retreated := false
	var defender_gone: bool = defender["units"].is_empty()
	if bool(sim["attacker_wins"]) and not attacker["units"].is_empty():
		if not defender_gone:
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
				# Nowhere to withdraw: destroyed.
				for entry in defender["units"]:
					att_stats["destruction"] = int(att_stats["destruction"]) + unit_value(entry)
				sim["defender_killed"] = int(sim["defender_killed"]) + defender["units"].size()
				defender["units"] = []
				defender_gone = true
		if (defender_gone or defender_retreated) and _squad_has_ground(attacker):
			# Capture every hex travelled through (Tyler M2.3),
			# skipping any still occupied by another squad.
			for step in path:
				var occ := squad_at(game, int(step))
				if int(step) != origin and (occ.is_empty() or occ == attacker):
					_capture_hex(game, api, int(step), attacker)
			attacker["hex"] = target_idx
			advanced = true
			_capture_hex(game, api, target_idx, attacker)
	if defender["units"].is_empty():
		game["squads"].erase(defender)
	if attacker["units"].is_empty():
		game["squads"].erase(attacker)
		if not held_back.is_empty():
			game["squads"].append({"id": Store.new_uuid(), "owner": api,
				"name": str(attacker["name"]), "emblem": str(attacker["emblem"]),
				"hex": origin, "units": held_back, "move_left": 0, "attacked": true})
	elif not held_back.is_empty():
		if advanced:
			game["squads"].append({"id": Store.new_uuid(), "owner": api,
				"name": str(attacker["name"]), "emblem": str(attacker["emblem"]),
				"hex": origin, "units": held_back, "move_left": 0, "attacked": true})
		else:
			attacker["units"] += held_back
	attacker.erase("origin_hex")
	update_fog(game, api)
	update_fog(game, dpi)
	_touch_peak(game, api)
	return {"ok": true, "attacker_wins": bool(sim["attacker_wins"]),
		"att_force": att_force, "def_force": def_force,
		"rounds": int(sim["rounds"]),
		"attacker_killed": int(sim["attacker_killed"]),
		"defender_killed": int(sim["defender_killed"]),
		"advanced": advanced, "defender_retreated": defender_retreated,
		"defender_destroyed": defender_gone,
		"attacker_broke": bool(sim["attacker_broke"]),
		"defender_broke": bool(sim["defender_broke"])}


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

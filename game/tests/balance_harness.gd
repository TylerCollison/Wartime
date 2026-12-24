extends RefCounted
## Balance harness: godot --headless --path game -- --balance
## Reuses the M2 auto-resolve simulation headlessly. Numbers are
## draft; this reports outliers, it does not rebalance.

static func _entry(unit_id: String, weapon_id: String, armour_id: String,
		skill_id: String = "") -> Dictionary:
	return {"unit_id": unit_id, "weapon_id": weapon_id,
		"armour_id": armour_id, "skill_id": skill_id, "attachments": {}}

static func _squads() -> Dictionary:
	var rifle := _entry("infantry", "m4", "inf_med")
	return {
		"rifles x4": [rifle.duplicate(true), rifle.duplicate(true),
			rifle.duplicate(true), rifle.duplicate(true)],
		"rifles+at": [rifle.duplicate(true), rifle.duplicate(true),
			_entry("antitank", "javelin", "inf_med")],
		"aa x3": [_entry("antiair", "stinger", "inf_med"),
			_entry("antiair", "stinger", "inf_med"),
			_entry("antiair", "stinger", "inf_med")],
		"rifles+aa": [rifle.duplicate(true), rifle.duplicate(true),
			_entry("antiair", "stinger", "inf_med")],
		"mortars x2": [_entry("mortar", "m81", "inf_med"),
			_entry("mortar", "m81", "inf_med")],
		"ifv+rifles": [_entry("ifv", "bush", "veh_med"),
			rifle.duplicate(true), rifle.duplicate(true)],
		"tank": [_entry("tank", "ap", "veh_med")],
		"artillery": [_entry("artillery", "how", "veh_med")],
		"apache": [_entry("apache", "hell", "air_med")],
		"fighter": [_entry("fighter", "aam", "air_med")],
		"sf x3": [_entry("sf", "honeybadger", "inf_med"),
			_entry("sf", "honeybadger", "inf_med"),
			_entry("sf", "honeybadger", "inf_med")],
	}

static func run() -> bool:
	var squads := _squads()
	var names := squads.keys()
	names.sort()
	print("BALANCE cost-effectiveness (expected dmg/round per 100 Materials, best target type)")
	var outliers: Array = []
	for unit in Data.units:
		var entry := _entry(str(unit["id"]), "", "")
		var eff := GameModel.effective_stats(entry)
		var best := 0.0
		for target in ["infantry", "armour", "air"]:
			if eff["damage"].get(target) != null:
				best = maxf(best, float(eff["damage"][target])
					* float(eff["accuracy"][target]) / 100.0)
		var per100 := best / maxf(float(eff["value"]), 1.0) * 100.0
		print("  %-12s value %4d  exp-dmg %5.2f  per100 %5.2f" % [
			str(unit["id"]), int(eff["value"]), best, per100])
		if per100 > 2.2:
			outliers.append("%s high exp-dmg/100 (%.2f)" % [unit["id"], per100])
	print("BALANCE squad matchups (attacker win %, 200 seeded runs each, open ground)")
	for a in names:
		var row: Array = []
		for b in names:
			var wins := 0
			for i in 200:
				if bool(GameModel.simulate_battle(squads[a], squads[b], {},
						31000 + i * 101)["attacker_wins"]):
					wins += 1
			row.append("%s %d%%" % [b, int(round(float(wins) / 2.0))])
		var cost := 0
		for e in squads[a]:
			cost += GameModel.unit_value(e)
		print("  %-12s (%4d) vs %s" % [a, cost, " · ".join(row)])
	# Fortified-defender scenario (M2.1: fortification cover 10,
	# fortified break-off 50%): equal rifles attacking a fortification.
	var fort_wins := 0
	for i in 200:
		if bool(GameModel.simulate_battle(squads["rifles x4"],
				squads["rifles x4"],
				{"defender_cover": 10.0, "fortified": true},
				31000 + i * 101)["attacker_wins"]):
			fort_wins += 1
	print("BALANCE fortified equal rifles: attacker %d%% (200 seeded runs, defender cover 10, fortified)"
		% int(round(float(fort_wins) / 2.0)))
	if outliers.is_empty():
		print("BALANCE outliers: none over threshold")
	else:
		print("BALANCE outliers (draft, Tyler to tune): ", "; ".join(outliers))
	return true

extends Screen
## Technology: prerequisite tree of 62 techs, buy with Gold (M0: renders
## from authored data with owned/available/locked states; purchasing is
## wired to Gold + owned_techs since it is simple state, mechanics M2).
## Only reachable from the Faction Editor (router-enforced).

func _ready() -> void:
	bg()
	var f := faction()
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox()
	root.add_child(v)
	v.add_child(header("Technology", "faction_editor", {"faction_id": f.get("id", "")}))
	var owned: Array = f.get("owned_techs", [])
	v.add_child(UI.telemetry("GOLD %d  ·  %d / %d OWNED" % [
		int(f.get("gold", 0)), owned.size(), Data.techs.size()], 16, UI.BRASS))
	var legend := UI.hbox(10)
	legend.add_child(UI.chip("Owned", UI.BRASS))
	legend.add_child(UI.chip("Available", UI.GREEN))
	legend.add_child(UI.chip("Not Yet Available", UI.MUTED))
	v.add_child(legend)

	# Columns by prerequisite depth (no tier labels).
	var depth := {}
	for t in Data.techs:
		_depth(t["id"], depth)
	var max_depth := 0
	for d in depth.values():
		max_depth = max(max_depth, int(d))
	var columns := UI.hbox(16)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(columns)
	v.add_child(scroll)
	for d in max_depth + 1:
		var col := UI.vbox(10)
		col.custom_minimum_size = Vector2(280, 0)
		for t in Data.techs:
			if int(depth.get(t["id"], 0)) == d:
				col.add_child(_tech_card(f, t, owned))
		columns.add_child(col)

func _depth(id: String, memo: Dictionary) -> int:
	if memo.has(id):
		return int(memo[id])
	memo[id] = 0  # cycle guard; audit asserts acyclic
	var t := Data.tech(id)
	var d := 0
	for p in t.get("prerequisites", []):
		d = max(d, _depth(str(p), memo) + 1)
	memo[id] = d
	return d

func _tech_card(f: Dictionary, t: Dictionary, owned: Array) -> Control:
	var is_owned: bool = t["id"] in owned
	var prereqs_met := true
	for p in t.get("prerequisites", []):
		if str(p) not in owned:
			prereqs_met = false
	var panel := UI.panel()
	var v := UI.vbox(6)
	panel.add_child(v)
	var color := UI.BRASS if is_owned else (UI.GREEN if prereqs_met else UI.MUTED)
	v.add_child(UI.label(str(t.get("name", t["id"])), 22, color, UI.display_font()))
	var unlock = t.get("unlock", {})
	if unlock is Dictionary and unlock.has("id"):
		v.add_child(UI.telemetry("UNLOCKS: " + Data.unlock_name(str(unlock.get("kind", "")), str(unlock["id"])).to_upper(), 13, UI.MUTED))
	elif t.get("unlocks", []) is Array:
		var names := []
		for u in t["unlocks"]:
			names.append(Data.unlock_name(str(u.get("kind", "")) if u is Dictionary else "", str(u.get("id", u)) if u is Dictionary else str(u)))
		v.add_child(UI.telemetry("UNLOCKS: " + ", ".join(names).to_upper(), 13, UI.MUTED))
	if not t.get("prerequisites", []).is_empty():
		var chips := UI.hbox(6)
		for p in t["prerequisites"]:
			var met: bool = str(p) in owned
			chips.add_child(UI.chip(("✓ " if met else "✗ ") + str(Data.tech(str(p)).get("name", p)),
				UI.GREEN if met else UI.RED))
		v.add_child(chips)
	if is_owned:
		v.add_child(UI.chip("Owned", UI.BRASS))
	else:
		var cost := int(t.get("gold_cost", 0))
		var buy := UI.button("Buy — %d Gold" % cost, prereqs_met)
		buy.disabled = not prereqs_met or int(f.get("gold", 0)) < cost
		buy.pressed.connect(func():
			f["gold"] = int(f.get("gold", 0)) - cost
			f["owned_techs"].append(t["id"])
			Store.save_state()
			goto("technology", params))
		v.add_child(buy)
	return panel

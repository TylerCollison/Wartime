extends Screen
## Deployment, mockup #screen-deployment: ISR backdrop, single card,
## manifest rows (thumb, checkbox + name + weapon/skill, IN BATTLE #n /
## HELD BACK), count line, Stats table, Start Battle → primary /
## Cancel secondary. Attacker-only (flow rule).

var _checks: Array = []
var _status_labels: Array = []
var _count_label: Label
var _start_btn: Button
var _stats_box: VBoxContainer
var _units: Array = []

func _ready() -> void:
	bg("res://assets/isr-midwest.webp")
	var root := UI.screen_root()
	add_child(root)
	var card := UI.panel()
	root.add_child(UI.scroll(card))
	var v := UI.vbox(10)
	card.add_child(v)
	v.add_child(UI.title("Deployment", 27))
	var units := _attacker_units()
	_units = units
	for i in units.size():
		v.add_child(_deploy_row(units[i], i))
	_count_label = UI.label("", 13, UI.BONE, UI.mono_font())
	v.add_child(_count_label)
	v.add_child(UI.title("Stats", 19))
	_stats_box = UI.vbox(4)
	v.add_child(_stats_box)
	var row := UI.hbox(9)
	_start_btn = UI.button("Start Battle →", true)
	_start_btn.pressed.connect(func():
		var attack: Dictionary = params.get("attack", {})
		if attack.is_empty():
			goto("tactical_battle", params)
			return
		# M2 boundary: selection is real; resolution is the approved
		# simulation on the strategic screen (M3 = tactical).
		var selected: Array = []
		for i in _checks.size():
			if _checks[i].button_pressed:
				selected.append(i)
		router.return_to("strategic", {"world_id": str(params.get("world_id", "")),
			"region_id": str(params.get("region_id", "")),
			"pending_attack": {"squad_id": str(attack.get("squad_id", "")),
				"target": int(attack.get("target", -1)), "selected": selected}}))
	row.add_child(_start_btn)
	var cancel := UI.cancel_button("Cancel")
	cancel.name = "BackButton"
	cancel.pressed.connect(func(): router.go_back("strategic", params))
	row.add_child(cancel)
	v.add_child(row)
	_refresh()

func _attacker_units() -> Array:
	# M1: the actual attacking squad from the in-progress game.
	var attack: Dictionary = params.get("attack", {})
	if not attack.is_empty():
		var game := Store.game_in_progress(str(params.get("world_id", "")),
			str(params.get("region_id", "")))
		var squad := GameModel.squad_by_id(game, str(attack.get("squad_id", "")))
		if not squad.is_empty():
			return squad.get("units", [])
	var f := faction()
	if not f.is_empty() and not f.get("squads", []).is_empty():
		var squad: Dictionary = f["squads"][0]
		var out := []
		for entry in squad.get("units", []):
			out.append(entry)
		if not out.is_empty():
			return out
	# Shell default pool (River Rats composition from the mockup).
	return [
		{"unit_id": "infantry", "weapon_id": "m4", "armour_id": "inf_light", "skill_id": "marksman", "attachments": {}},
		{"unit_id": "recon", "weapon_id": "m4", "armour_id": "inf_light", "skill_id": "scout", "attachments": {}},
		{"unit_id": "antitank", "weapon_id": "at4", "armour_id": "inf_light", "skill_id": "", "attachments": {}},
		{"unit_id": "mortar", "weapon_id": "m81", "armour_id": "inf_light", "skill_id": "", "attachments": {}},
		{"unit_id": "ifv", "weapon_id": "bush", "armour_id": "veh_light", "skill_id": "", "attachments": {}},
	].filter(func(e): return not Data.unit(str(e["unit_id"])).is_empty())

func _deploy_row(entry: Dictionary, index: int) -> Control:
	var unit := Data.unit(str(entry["unit_id"]))
	var panel := UI.panel()
	var s: StyleBoxFlat = panel.get_theme_stylebox("panel").duplicate()
	s.border_width_left = 3
	s.border_color = UI.HAIRLINE
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", s)
	var row := UI.hbox(12)
	panel.add_child(row)
	row.add_child(UI.subject_photo("res://assets/photos/" + str(unit.get("image", "")),
		Vector2(84, 56)))
	var check := CheckBox.new()
	check.button_pressed = true
	check.toggled.connect(func(_on): _refresh())
	_checks.append(check)
	row.add_child(check)
	var info := UI.vbox(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(UI.label(str(unit["name"]).to_upper(), 19, UI.BONE, UI.display_font()))
	var sub_parts := []
	if str(entry.get("weapon_id", "")) != "":
		sub_parts.append(str(Data.weapon(str(entry["weapon_id"])).get("name", "")))
	if str(entry.get("skill_id", "")) != "":
		sub_parts.append(str(Data.skill(str(entry["skill_id"])).get("name", "")))
	info.add_child(UI.muted_label(" · ".join(sub_parts), 13))
	row.add_child(info)
	var status := UI.telemetry("", 11, UI.BRASS)
	_status_labels.append(status)
	row.add_child(status)
	return panel

func _refresh() -> void:
	var n := 0
	for i in _checks.size():
		if _checks[i].button_pressed:
			n += 1
			_status_labels[i].text = "IN BATTLE #%d" % n
			_status_labels[i].add_theme_color_override("font_color", UI.BRASS)
		else:
			_status_labels[i].text = "HELD BACK"
			_status_labels[i].add_theme_color_override("font_color", UI.MUTED)
	_count_label.text = "%d of %d units" % [n, _checks.size()]
	_start_btn.disabled = n == 0
	if _stats_box != null:
		for child in _stats_box.get_children():
			child.queue_free()
		_stats_box.add_child(_stats_table(_units))

func _stats_table(units: Array) -> Control:
	var v := UI.vbox(4)
	var head := UI.hbox(12)
	for col in ["UNIT", "DMG", "RNG", "ACC", "HP", "BATTLE MOVE"]:
		var l := UI.telemetry(col, 10, UI.MUTED)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(l)
	v.add_child(head)
	v.add_child(UI.hairline())
	# Effective stats (M2 engine), including the highest accuracy
	# aura from the other selected units.
	for i in units.size():
		var entry: Dictionary = units[i]
		var unit := Data.unit(str(entry["unit_id"]))
		var aura := 0
		for j in units.size():
			if j == i or (_checks.size() > j and not _checks[j].button_pressed):
				continue
			var other_eff := GameModel.effective_stats(units[j])
			var aura_value := int(other_eff["skill_effects"].get("aura_accuracy", 0))
			if str(other_eff["skill_id"]) == "forward_observer" \
					and not bool(GameModel.effective_stats(entry)["indirect"]):
				continue
			aura = maxi(aura, aura_value)
		var eff := GameModel.effective_stats(entry, aura)
		var best := GameModel.best_target(eff)
		var dmg = eff["damage"].get(best) if best != "" else null
		var acc = eff["accuracy"].get(best) if best != "" else null
		var row := UI.hbox(12)
		var cells := [str(unit["name"]),
			str(dmg) if dmg != null else "—",
			str(int(eff["range"])),
			"%s%%" % str(acc) if acc != null else "—",
			str(int(entry.get("hp", eff["hp"]))), "%d tiles" % int(eff["battle_move"])]
		for cell in cells:
			var l := UI.label(cell, 13, UI.BONE, UI.mono_font())
			l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(l)
		v.add_child(row)
	return v

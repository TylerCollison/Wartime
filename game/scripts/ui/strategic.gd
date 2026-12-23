extends Screen
## Strategic shell (M0): region map backdrop, HUD chips, bottom action
## bar, overlays (Construction, Destroy, Recruit, Hex Details, Turn
## Economy, Pass Device, Contact, Auto-Resolve confirm). Hex gameplay,
## movement, economy and fog are M1; battle mechanics M2/M3.

var _materials := 500

func _ready() -> void:
	var region := Data.by_id(str(params.get("region_id", "midwest")))
	var map_img := str(region.get("map_image", region.get("image", "")))
	bg("res://assets/maps/" + map_img.get_file() if map_img != "" else "res://assets/theatre-map.png")
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox()
	root.add_child(v)

	var hud := UI.hbox(10)
	hud.add_child(UI.chip(str(region.get("name", "Region")).to_upper() + "  ·  MEDIUM  ·  FOG ON", UI.BONE))
	hud.add_child(UI.chip("PLAYER 1  ·  TURN 1", UI.BRASS))
	var mat := UI.button("Materials %d" % _materials)
	mat.custom_minimum_size = Vector2(220, 44)
	mat.pressed.connect(_turn_economy)
	hud.add_child(mat)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud.add_child(spacer)
	var exit_btn := UI.button("✕ Exit to World")
	exit_btn.custom_minimum_size = Vector2(220, 44)
	exit_btn.pressed.connect(func(): goto("world", {"world_id": params.get("world_id", "")}))
	hud.add_child(exit_btn)
	v.add_child(hud)

	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(fill)

	# Overlay launchers (M0 shell: each overlay is navigable and framed).
	var overlays := UI.hbox(10)
	for spec in [["Inspect", "_hex_details"], ["Construction", "_construction"],
			["Destroy Building", "_destroy"], ["Recruit Squad", "_recruit"],
			["Contact", "_contact"], ["Auto-Resolve", "_auto_resolve"]]:
		var b := UI.button(spec[0])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(Callable(self, spec[1]))
		overlays.add_child(b)
	v.add_child(overlays)

	var bottom := UI.hbox(10)
	var deploy := UI.button("Deployment")
	deploy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	deploy.pressed.connect(func(): goto("deployment", params))
	bottom.add_child(deploy)
	var end_turn := UI.button("End Turn", true)
	end_turn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	end_turn.pressed.connect(_pass_device)
	bottom.add_child(end_turn)
	v.add_child(bottom)

func _overlay(title_text: String) -> VBoxContainer:
	var overlay := ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0, 0, 0, 0.55)
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := UI.panel()
	panel.custom_minimum_size = Vector2(640, 0)
	center.add_child(panel)
	var v := UI.vbox()
	panel.add_child(v)
	v.add_child(UI.title(title_text, 32))
	var close := UI.button("Close")
	close.pressed.connect(func(): overlay.queue_free())
	# Caller fills content, then Close is appended last via meta.
	v.set_meta("close_btn", close)
	v.set_meta("overlay", overlay)
	return v

func _finish(v: VBoxContainer) -> void:
	v.add_child(v.get_meta("close_btn"))

func _hex_details() -> void:
	var v := _overlay("Hex Details")
	v.add_child(UI.label("Urban", 22))
	v.add_child(UI.telemetry("OWNER —  ·  BUILDING —  ·  SQUAD —", 15))
	_finish(v)

func _construction() -> void:
	var v := _overlay("Construction")
	for b in Data.buildings:
		if str(b.get("id", "")) == "hq":
			continue  # a player can never place an HQ
		var row := UI.hbox(12)
		var img := str(b.get("image", ""))
		row.add_child(UI.photo("res://assets/photos/" + img.get_file() if img != "" else "",
			Vector2(72, 48)))
		var name_l := UI.label(str(b.get("name", b["id"])), 21)
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_l)
		row.add_child(UI.chip("%s MATERIALS" % b.get("materials_cost", b.get("cost", "—")), UI.MUTED))
		var build := UI.button("Build")
		build.disabled = true  # construction mechanics are M1
		row.add_child(build)
		v.add_child(row)
	_finish(v)

func _destroy() -> void:
	var v := _overlay("Destroy Building")
	v.add_child(UI.label("Destroy the Barracks?", 22))
	var row := UI.hbox()
	var yes := UI.button("Destroy", true)
	yes.disabled = true  # mechanics are M1
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(yes)
	v.add_child(row)
	_finish(v)

func _recruit() -> void:
	var v := _overlay("Recruit Squad")
	var w := world()
	var shown := false
	for fid in w.get("faction_ids", []):
		var f := Store.faction_by_id(fid)
		for squad in f.get("squads", []):
			shown = true
			var row := UI.hbox(12)
			var name_l := UI.label("%s — %s" % [f["name"], squad["name"]], 21)
			name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(name_l)
			var recruit := UI.button("Recruit")
			recruit.disabled = true  # recruitment mechanics are M1
			row.add_child(recruit)
			v.add_child(row)
	if not shown:
		v.add_child(UI.label("No squads available.", 20, UI.MUTED))
	_finish(v)

func _turn_economy() -> void:
	var v := _overlay("Turn Economy")
	v.add_child(UI.label("Materials %d" % _materials, 22))
	v.add_child(UI.telemetry("INCOME —  ·  UPKEEP —  ·  NET —", 15))
	_finish(v)

func _pass_device() -> void:
	var overlay := ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = UI.GRAPHITE
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var v := UI.vbox(20)
	center.add_child(v)
	v.add_child(UI.telemetry("PASS DEVICE", 16, UI.BRASS))
	v.add_child(UI.title("Player 2", 64))
	var ready := UI.button("Ready", true)
	ready.custom_minimum_size = Vector2(320, 64)
	ready.pressed.connect(func(): overlay.queue_free())
	v.add_child(ready)

func _contact() -> void:
	var v := _overlay("Contact")
	v.add_child(UI.label("Enemy squad detected.", 22))
	_finish(v)

func _auto_resolve() -> void:
	var v := _overlay("Auto-Resolve")
	v.add_child(UI.label("Your force value 1,240", 22))
	v.add_child(UI.label("Enemy force value 1,225", 22))
	v.add_child(UI.label("Projected: Narrow win, 2 units lost", 20, UI.MUTED))
	v.add_child(UI.label("Proceed with the attack?", 22))
	var row := UI.hbox()
	var attack := UI.button("Attack", true)
	attack.disabled = true  # simulation is M2
	attack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(attack)
	v.add_child(row)
	_finish(v)

extends Screen
## HQ briefing wall: theatre map, status strip, briefing panel, ticker
## carrying real campaign state. Buttons only Worlds / Factions / Settings.

func _ready() -> void:
	bg()
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox(18)
	root.add_child(v)

	var strip := UI.hbox()
	var zulu := UI.telemetry("ZULU " + Time.get_time_string_from_system(true).substr(0, 5) + "Z", 16, UI.BRASS)
	strip.add_child(zulu)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip.add_child(spacer)
	strip.add_child(UI.telemetry("SITUATION ROOM", 16, UI.MUTED))
	v.add_child(strip)

	var mid := UI.hbox(24)
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(mid)

	var left := UI.vbox(10)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_child(UI.telemetry("COMMANDER", 16, UI.BRASS))
	left.add_child(UI.title("Wartime", 96))
	left.add_child(UI.label("Persistent worlds. Persistent factions. Hotseat command.", 22, UI.MUTED))
	mid.add_child(left)

	var panel := UI.panel()
	panel.custom_minimum_size = Vector2(380, 0)
	mid.add_child(panel)
	var pv := UI.vbox(14)
	panel.add_child(pv)
	pv.add_child(UI.telemetry("BRIEFING", 15, UI.BRASS))
	pv.add_child(UI.label(_briefing(), 20))
	var worlds_btn := UI.button("Worlds", true)
	worlds_btn.pressed.connect(func(): goto("worlds"))
	pv.add_child(worlds_btn)
	var factions_btn := UI.button("Factions")
	factions_btn.pressed.connect(func(): goto("factions"))
	pv.add_child(factions_btn)
	var settings_btn := UI.button("Settings")
	settings_btn.disabled = true
	pv.add_child(settings_btn)

	v.add_child(UI.telemetry(_ticker(), 15, UI.MUTED))

func _briefing() -> String:
	if Store.worlds.is_empty():
		return "No worlds on this device."
	var w: Dictionary = Store.worlds[0]
	var held: int = 0
	for r in w.get("region_owners", {}):
		held += 1
	return "%s — %d factions, %d regions held." % [w["name"], w["faction_ids"].size(), held]

func _ticker() -> String:
	var parts := []
	for w in Store.worlds:
		parts.append("%s: %d FACTIONS" % [str(w["name"]).to_upper(), w["faction_ids"].size()])
	parts.append("%d FACTIONS ON DEVICE" % Store.factions.size())
	return "  ///  ".join(parts)

extends Screen
## Faction editor, mockup #screen-faction: header (name, Gold · Record,
## ← All Factions), Technology / Squads menu buttons (both secondary,
## photo + title + arrow), Faction Identity card (name, motto, two free
## colour pickers, flag preview, Apply Changes primary), transfer card.

var _name_edit: LineEdit
var _motto_edit: LineEdit
var _color1: ColorPickerButton
var _color2: ColorPickerButton
var _hex1: Label
var _hex2: Label
var _preview: HBoxContainer
var _header_name: Label
var _flag_symbol := "star"

func _ready() -> void:
	bg()
	var f := faction()
	var root := UI.screen_root()
	add_child(root)
	var v := UI.vbox(14)
	root.add_child(UI.scroll(v))
	var head := UI.hbox(12)
	var title_box := UI.vbox(2)
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_header_name = UI.title(str(f.get("name", "Faction")), 32)
	title_box.add_child(_header_name)
	var rec: Dictionary = f.get("record", {})
	title_box.add_child(UI.muted_label("%d Gold · Record %d W — %d L" % [
		int(f.get("gold", 0)), int(rec.get("wins", 0)), int(rec.get("losses", 0))], 13))
	head.add_child(title_box)
	var back := UI.button("← All Factions")
	back.name = "BackButton"
	back.pressed.connect(func(): router.go_back("factions"))
	head.add_child(back)
	v.add_child(head)
	v.add_child(UI.hairline())
	var links := UI.panel()
	v.add_child(links)
	var link_row := UI.hbox(12)
	links.add_child(link_row)
	var tech_btn := _menu_button("res://assets/photos/tech-networked.webp", "Technology")
	tech_btn.pressed.connect(func(): goto("technology", {"faction_id": f["id"]}))
	link_row.add_child(tech_btn)
	var squads_btn := _menu_button("res://assets/photos/tech-doctrine.webp", "Squads →")
	squads_btn.pressed.connect(func(): goto("squads", {"faction_id": f["id"]}))
	link_row.add_child(squads_btn)
	var mid := UI.hbox(16)
	v.add_child(mid)
	mid.add_child(_identity_card(f))
	var transfer := UI.panel()
	transfer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	transfer.size_flags_stretch_ratio = 0.95
	mid.add_child(transfer)
	var tv := UI.vbox(8)
	transfer.add_child(tv)
	tv.add_child(UI.title("Faction Transfer — " + str(f.get("name", "")), 27))
	var send := UI.button("Send Faction Over Local Network")
	send.disabled = true  # LAN transfer is M4
	tv.add_child(send)
	var del := UI.warn_button("Delete Faction")
	del.name = "DeleteFactionButton"
	del.set_meta("faction_id", str(f["id"]))
	del.pressed.connect(func():
		confirm_delete_faction(f, func(): router.go_back("factions")))
	tv.add_child(del)

func _menu_button(photo_path: String, label_text: String) -> Button:
	var b := UI.button("")
	b.custom_minimum_size = Vector2(0, 72)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var row := UI.hbox(14)
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 17
	row.offset_right = -17
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(UI.subject_photo(photo_path, Vector2(84, 56)))
	var t := UI.label(label_text.to_upper(), 24, UI.BONE, UI.display_bold_font())
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(t)
	row.add_child(UI.label("→", 21, UI.MUTED, UI.mono_font()))
	b.add_child(row)
	return b

func _identity_card(f: Dictionary) -> Control:
	var card := UI.panel()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_stretch_ratio = 1.65
	var v := UI.vbox(8)
	card.add_child(v)
	v.add_child(UI.title("Faction Identity", 27))
	v.add_child(UI.telemetry("FACTION NAME", 10, UI.MUTED))
	_name_edit = UI.line_edit(str(f.get("name", "")))
	_name_edit.text_changed.connect(func(t): _header_name.text = t)
	v.add_child(_name_edit)
	v.add_child(UI.telemetry("MOTTO", 10, UI.MUTED))
	_motto_edit = UI.line_edit(str(f.get("motto", "")))
	v.add_child(_motto_edit)
	v.add_child(UI.telemetry("FLAG COLOURS", 10, UI.MUTED))
	var colors: Array = f.get("flag_colors", ["#55622F", "#9A7B2D"])
	var color_row := UI.hbox(10)
	_color1 = _color_picker(str(colors[0]))
	_hex1 = UI.label(str(colors[0]).to_upper(), 13, UI.BONE, UI.mono_font())
	_color2 = _color_picker(str(colors[1]) if colors.size() > 1 else "#9A7B2D")
	_hex2 = UI.label(str(colors[1]).to_upper() if colors.size() > 1 else "#9A7B2D",
		13, UI.BONE, UI.mono_font())
	color_row.add_child(_color_field("COLOUR 1 — LEFT STRIPE", _color1, _hex1))
	color_row.add_child(_color_field("COLOUR 2 — RIGHT STRIPE", _color2, _hex2))
	v.add_child(color_row)
	_flag_symbol = str(f.get("flag_symbol", "star"))
	v.add_child(UI.telemetry("FLAG SYMBOL", 10, UI.MUTED))
	v.add_child(_symbol_picker())
	v.add_child(UI.telemetry("FLAG PREVIEW", 10, UI.MUTED))
	_preview = UI.hbox(0)
	_preview.custom_minimum_size = Vector2(0, 104)
	v.add_child(_preview)
	_refresh_preview()
	_color1.color_changed.connect(func(_c): _refresh_preview())
	_color2.color_changed.connect(func(_c): _refresh_preview())
	var row := UI.hbox(9)
	var apply_btn := UI.button("Apply Changes", true)
	apply_btn.pressed.connect(func():
		Store.update_faction(f["id"], {
			"name": _name_edit.text.strip_edges() if _name_edit.text.strip_edges() != "" else "Untitled Faction",
			"motto": _motto_edit.text,
			"flag_colors": ["#" + _color1.color.to_html(false).to_upper(),
				"#" + _color2.color.to_html(false).to_upper()],
			"flag_symbol": _flag_symbol,
		})
		apply_btn.text = "✓ Applied")
	row.add_child(apply_btn)
	var back := UI.button("← All Factions")
	back.name = "BackButton2"
	back.pressed.connect(func(): router.go_back("factions"))
	row.add_child(back)
	v.add_child(row)
	return card

func _symbol_picker() -> Control:
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	for symbol in UI.FLAG_SYMBOLS:
		var b := UI.button("")
		b.name = "FlagSymbol_" + symbol
		b.custom_minimum_size = Vector2(52, 44)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if symbol == _flag_symbol:
			b.set("selected", true)
		var sym := UI.flag_symbol(symbol, 36)
		sym.set_anchors_preset(Control.PRESET_FULL_RECT)
		sym.offset_left = 8
		sym.offset_right = -8
		sym.offset_top = 4
		sym.offset_bottom = -4
		if sym is Label:
			(sym as Label).add_theme_color_override("font_color", UI.BONE)
		else:
			(sym as TextureRect).modulate = Color(1, 1, 1)
		b.add_child(sym)
		var chosen: String = symbol
		b.pressed.connect(func():
			_flag_symbol = chosen
			_refresh_preview()
			for other in grid.get_children():
				(other as Button).set("selected",
					other.name == "FlagSymbol_" + chosen)
				(other as Button).queue_redraw())
		grid.add_child(b)
	return grid

func _color_picker(hex: String) -> ColorPickerButton:
	var picker := ColorPickerButton.new()
	picker.color = Color.html(hex)
	picker.custom_minimum_size = Vector2(0, 50)
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Mockup input[type=color]: dark field, hairline border, swatch
	# inset — not a flat full-bleed colour block.
	for state in ["normal", "hover", "pressed", "focus"]:
		var bs := StyleBoxFlat.new()
		bs.bg_color = Color(UI.DEEP, 0.72)
		bs.border_color = UI.BRASS if state in ["hover", "focus"] else UI.HAIRLINE
		bs.set_border_width_all(1)
		bs.set_corner_radius_all(0)
		bs.set_content_margin_all(4)
		picker.add_theme_stylebox_override(state, bs)
	# Compact themed dialog (Tyler M0.4: default picker jarring and
	# near-fullscreen): SV square + hue bar + hex only. Any colour
	# remains selectable — no presets restriction.
	var cp := picker.get_picker()
	cp.edit_alpha = false
	cp.edit_intensity = false
	cp.can_add_swatches = false
	cp.presets_visible = false
	cp.sliders_visible = false
	cp.sampler_visible = false
	cp.hex_visible = true
	cp.color_modes_visible = false
	var popup := picker.get_popup()
	popup.set_script(preload("res://scripts/ui/picker_popup.gd"))
	popup.theme = UI.color_picker_theme()
	# Explicit Done control (Tyler M0.4: picker trapped navigation
	# on Android — no visible way out). Wrap picker + Done row;
	# outside tap and Android back also dismiss (main.gd).
	var wrap := UI.vbox(10)
	popup.remove_child(cp)
	wrap.add_child(cp)
	var done := Button.new()
	done.name = "ColorPickerDone"
	done.text = "DONE"
	done.custom_minimum_size = Vector2(0, 48)
	done.pressed.connect(func(): popup.hide())
	wrap.add_child(done)
	popup.add_child(wrap)
	return picker

func _color_field(label_text: String, picker: ColorPickerButton, hex_label: Label) -> Control:
	var box := UI.vbox(6)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(UI.telemetry(label_text, 10, UI.MUTED))
	box.add_child(picker)
	box.add_child(hex_label)
	return box

func _refresh_preview() -> void:
	_hex1.text = "#" + _color1.color.to_html(false).to_upper()
	_hex2.text = "#" + _color2.color.to_html(false).to_upper()
	for c in _preview.get_children():
		c.queue_free()
	var left := ColorRect.new()
	left.color = _color1.color
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.2
	_preview.add_child(left)
	var centre := ColorRect.new()
	centre.name = "FlagCentre"
	centre.color = Color(0.914, 0.902, 0.867)
	centre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	centre.size_flags_stretch_ratio = 0.5
	_preview.add_child(centre)
	# Star centred in the bone stripe. PRESET_CENTER anchors with
	# zero offsets put the label's top-left at the stripe centre
	# (Tyler M0.2: star not centred) — use full-rect + centred
	# alignment, like the mockup flex centring.
	var sym := UI.flag_symbol(_flag_symbol, 104)
	sym.name = "FlagStar"
	centre.add_child(sym)
	var right := ColorRect.new()
	right.color = _color2.color
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 1.2
	_preview.add_child(right)

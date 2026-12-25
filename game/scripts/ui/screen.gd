class_name Screen
extends Control
## Base for all screens: router ref, params, shared chrome.

var router: Control
var params: Dictionary = {}

func setup(r: Control, p: Dictionary) -> void:
	router = r
	params = p

func goto(screen: String, p: Dictionary = {}) -> void:
	router.goto(screen, p)

## Mockup rooms: plain room gradient/grid by default; map backdrop only
## where the mockup has one (worlds/factions theatre map, deployment/
## battle ISR, main menu briefing wall).
func bg(image_path: String = "") -> void:
	add_child(preload("res://scripts/ui/room_background.gd").new(image_path, true))

func bg_unframed(image_path: String = "") -> void:
	add_child(preload("res://scripts/ui/room_background.gd").new(image_path, false))

func header(title_text: String, back_to: String = "", back_params: Dictionary = {},
		back_label: String = "‹ Back") -> VBoxContainer:
	# Mockup screen head: back button + title, hairline rule beneath.
	var wrap := UI.vbox(10)
	var h := UI.hbox()
	if back_to != "":
		var b := UI.button(back_label)
		b.name = "BackButton"
		b.pressed.connect(func(): router.go_back(back_to, back_params))
		h.add_child(b)
	var t := UI.title(title_text, 34)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	wrap.add_child(h)
	wrap.add_child(UI.hairline())
	return wrap

func faction() -> Dictionary:
	return Store.faction_by_id(str(params.get("faction_id", "")))

func world() -> Dictionary:
	return Store.world_by_id(str(params.get("world_id", "")))

## Mockup overlay sheet: dark backdrop, sheet with 3px brass top border
## (red for destroy/contact), h2 33px. Returns [overlay, content vbox].
func overlay_sheet(width: int = 560, red_top: bool = false) -> Array:
	var overlay := ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.016, 0.031, 0.047, 0.84)
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := UI.panel()
	panel.custom_minimum_size = Vector2(width, 0)
	var ps: StyleBoxFlat = panel.get_theme_stylebox("panel").duplicate()
	ps.set_content_margin_all(0)
	panel.add_theme_stylebox_override("panel", ps)
	center.add_child(panel)
	# Top accent bar as a real 3px row above the content. It must
	# not be a direct PanelContainer child alongside the scroll:
	# PanelContainer stretches every child to the content rect, so
	# the bar painted over the title/body (hidden while the
	# confirmation variant was muted hairline, glaring in brass).
	var stack := UI.vbox(0)
	panel.add_child(stack)
	var accent := ColorRect.new()
	accent.color = UI.RED if red_top else UI.BRASS
	accent.custom_minimum_size = Vector2(0, 3)
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(accent)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	stack.add_child(margin)
	var v := UI.vbox(10)
	# Long overlay content scrolls (drag/wheel) instead of running
	# off the top/bottom of the screen.
	var scroll := UI.scroll(v)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margin.add_child(scroll)
	_cap_overlay_height(scroll, v)
	return [overlay, v]

func _cap_overlay_height(scroll: ScrollContainer, content: Control) -> void:
	# After layout, cap the sheet at viewport height minus margins;
	# taller content scrolls inside it.
	var apply := func():
		if not is_instance_valid(scroll):
			return
		var cap := get_viewport_rect().size.y - 72.0
		var want: float = content.get_combined_minimum_size().y
		scroll.custom_minimum_size.y = minf(want, cap)
		scroll.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	apply.call_deferred()

## Confirmation pop-up (Tyler M0.8 size, M0.10 colours): compact
## content-sized sheet, but the standard overlay colour scheme —
## same backdrop, brass accent bar, panel and full-brass primary
## as every other dialog (the M0.8 muted variant diverged).
func confirm_dialog(title_text: String, body: String, yes_text: String, on_yes: Callable, danger: bool = false) -> void:
	var parts := overlay_sheet(360)
	var overlay: ColorRect = parts[0]
	var v: VBoxContainer = parts[1]
	var title := UI.title(title_text, 21)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.custom_minimum_size.x = 324
	v.add_child(title)
	if body != "":
		var body_l := UI.wrap_label(body, 13, UI.MUTED)
		body_l.custom_minimum_size.x = 324
		v.add_child(body_l)
	var row := UI.vbox(8)
	row.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var yes: Button = UI.warn_button(yes_text) if danger else UI.button(yes_text, true)
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yes.pressed.connect(func():
		overlay.queue_free()
		on_yes.call())
	var no := UI.cancel_button("Cancel — Go Back")
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	no.pressed.connect(func(): overlay.queue_free())
	row.add_child(yes)
	row.add_child(no)
	v.add_child(row)

func text_dialog(title_text: String, fields: Array, submit_text: String, on_submit: Callable) -> void:
	# fields: [{key, label, value}]
	var overlay := ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(UI.DEEP, 0.72)
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := UI.panel()
	panel.custom_minimum_size = Vector2(520, 0)
	center.add_child(panel)
	var v := UI.vbox()
	var scroll := UI.scroll(v)
	panel.add_child(scroll)
	_cap_overlay_height(scroll, v)
	v.add_child(UI.title(title_text, 27))
	var edits := {}
	for f in fields:
		v.add_child(UI.telemetry(str(f["label"]).to_upper()))
		var e := UI.line_edit(str(f.get("value", "")))
		v.add_child(e)
		edits[f["key"]] = e
	var row := UI.hbox()
	var yes := UI.button(submit_text, true)
	yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yes.pressed.connect(func():
		var values := {}
		for k in edits:
			values[k] = edits[k].text.strip_edges()
		overlay.queue_free()
		on_submit.call(values))
	var no := UI.cancel_button("Cancel — Go Back")
	no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	no.pressed.connect(func(): overlay.queue_free())
	row.add_child(yes)
	row.add_child(no)
	v.add_child(row)

## Single-button variant of the confirmation pop-up (same compact
## sheet / standard overlay scheme), for functional messages.
func message_dialog(title_text: String, body: String) -> void:
	var parts := overlay_sheet(360)
	var overlay: ColorRect = parts[0]
	var v: VBoxContainer = parts[1]
	var title := UI.title(title_text, 21)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.custom_minimum_size.x = 324
	v.add_child(title)
	if body != "":
		var body_l := UI.wrap_label(body, 13, UI.MUTED)
		body_l.custom_minimum_size.x = 324
		v.add_child(body_l)
	var close := UI.button("Close", true)
	close.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close.pressed.connect(func(): overlay.queue_free())
	v.add_child(close)

## Delete-faction flow shared by Factions list + Faction Editor:
## blocked message when in a game in progress, else destructive
## confirmation. on_deleted runs after a successful delete.
func confirm_delete_faction(f: Dictionary, on_deleted: Callable) -> void:
	var fid := str(f.get("id", ""))
	var fname := str(f.get("name", "Faction"))
	var blocker := Store.faction_delete_blocker(fid)
	if not blocker.is_empty():
		var region_name := str(Data.region(str(blocker.get("region_id", ""))).get("name", blocker.get("region_id", "")))
		message_dialog("Cannot delete %s" % fname,
			"%s is in a game in progress in %s — %s. Finish that game first." % [fname, str(blocker.get("world_name", "")), region_name])
		return
	confirm_dialog("Delete %s?" % fname,
		"Removed from all worlds. Regions it holds become unclaimed. This cannot be undone.",
		"Delete Faction", func():
			if Store.delete_faction(fid):
				on_deleted.call(), true)

## Delete-world flow shared by Worlds list + World screen.
func confirm_delete_world(w: Dictionary, on_deleted: Callable) -> void:
	var wid := str(w.get("id", ""))
	var wname := str(w.get("name", "World"))
	confirm_dialog("Delete %s?" % wname,
		"Its games and records are deleted. Factions are not deleted. This cannot be undone.",
		"Delete World", func():
			if Store.delete_world(wid):
				on_deleted.call(), true)

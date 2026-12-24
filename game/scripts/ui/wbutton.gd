extends Button
## Mockup .btn / .btn.secondary (mockup/index.html CSS):
## primary = brass gradient, chamfered top-right corner (13px clip),
## signal-ink text; secondary = raised gradient, hairline border with
## 3px left bar that turns brass on hover. Barlow Condensed 17px/700,
## letter-spacing .07em, uppercase, min-height 46px.

var primary := false
var muted_primary := false  # dialog primary: muted brass, less intense (Tyler M0.7)
var warn := false
var selected := false  # segmented / toggle-on state (brass fill)
var node_state := ""
var card_selected := false  # tech node: owned / available / locked

func _init(text_value: String = "", is_primary: bool = false) -> void:
	text = text_value.to_upper()
	primary = is_primary
	var text_w := UI.display_bold_font().get_string_size(text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x if text != "" else 0.0
	custom_minimum_size = Vector2(text_w + 34.0, 46)
	clip_text = true
	focus_mode = Control.FOCUS_ALL
	add_theme_font_override("font", UI.display_bold_font())
	add_theme_font_size_override("font_size", 17)
	# Transparent styleboxes: _draw paints the mockup treatment.
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var sb := StyleBoxEmpty.new()
		sb.set_content_margin_all(10)
		sb.content_margin_left = 17
		sb.content_margin_right = 17
		add_theme_stylebox_override(state, sb)
	# Children (labels, photos, chips inside card buttons) must never
	# eat the press: with mouse_filter STOP a tap landing on a child
	# could fail to reach the button, depending on finger position
	# (M0.3 press-reliability fix). The button owns its whole rect.
	child_entered_tree.connect(func(n: Node):
		if n is Control and not n is BaseButton:
			(n as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE)
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	button_down.connect(queue_redraw)
	button_up.connect(queue_redraw)
	toggled.connect(func(_on): queue_redraw())

func _get_minimum_size() -> Vector2:
	var f := get_theme_font("font")
	var text_w := f.get_string_size(text.to_upper(), HORIZONTAL_ALIGNMENT_LEFT,
		-1, 17).x if text != "" else 0.0
	return Vector2(text_w + 34.0, 46.0)

func _is_on() -> bool:
	return primary or selected or (toggle_mode and button_pressed)

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var hover := is_hovered() and not disabled
	var alpha := 0.42 if disabled else 1.0
	if card_selected:
		draw_rect(r, Color(0.11, 0.125, 0.09, alpha))
		draw_rect(r, Color(UI.BRASS, 0.78 * alpha), false, 1.0)
		draw_rect(Rect2(Vector2.ZERO, Vector2(3, r.size.y)), Color(UI.BRASS, alpha))
	elif node_state == "owned":
		draw_rect(r, Color(UI.BRASS, alpha))
		draw_rect(r, Color(UI.BRASS, alpha), false, 1.0)
		draw_rect(Rect2(Vector2.ZERO, Vector2(3, r.size.y)), Color(UI.SIGNAL_INK, alpha))
	elif node_state == "available":
		draw_rect(r, Color(UI.PANEL2, alpha))
		draw_rect(r, Color(UI.HAIRLINE, alpha), false, 1.0)
		draw_rect(Rect2(Vector2.ZERO, Vector2(3, r.size.y)), Color(UI.GREEN, alpha))
	elif node_state == "locked":
		draw_rect(r, Color(0.043, 0.059, 0.078, 0.82 * alpha))
		# dashed border approximation
		var dash := 6.0
		var x := 0.0
		while x < r.size.x:
			draw_line(Vector2(x, 0.5), Vector2(minf(x + dash, r.size.x), 0.5), Color(UI.HAIRLINE, alpha), 1.0)
			draw_line(Vector2(x, r.size.y - 0.5), Vector2(minf(x + dash, r.size.x), r.size.y - 0.5), Color(UI.HAIRLINE, alpha), 1.0)
			x += dash * 2.0
		var y := 0.0
		while y < r.size.y:
			draw_line(Vector2(r.size.x - 0.5, y), Vector2(r.size.x - 0.5, minf(y + dash, r.size.y)), Color(UI.HAIRLINE, alpha), 1.0)
			y += dash * 2.0
		draw_rect(Rect2(Vector2.ZERO, Vector2(3, r.size.y)), Color(UI.HAIRLINE, alpha))
	elif warn:
		_draw_chamfer(r, Color(0.9333, 0.3529, 0.3725), Color(0.8980, 0.2824, 0.3020), alpha)
	elif muted_primary:
		var mtop := Color(0.4510, 0.3686, 0.1647) if hover else Color(0.3961, 0.3176, 0.1373)
		var mbot := Color(0.3843, 0.3059, 0.1294) if hover else Color(0.3373, 0.2667, 0.1098)
		_draw_chamfer(r, mtop, mbot, alpha)
	elif _is_on():
		var top := Color(0.9373, 0.7529, 0.4157) if hover else Color(0.8902, 0.7020, 0.3333)
		var bot := Color(0.8784, 0.6745, 0.2784) if hover else UI.BRASS
		_draw_chamfer(r, top, bot, alpha)
	else:
		var top := Color(0.1333, 0.1882, 0.2471) if hover else UI.RAISED
		var bot := Color(0.1059, 0.1569, 0.2118) if hover else Color(0.0941, 0.1333, 0.1765)
		# vertical gradient approximation: two stacked rects
		draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.55)), Color(top, alpha))
		draw_rect(Rect2(Vector2(0, r.size.y * 0.55), Vector2(r.size.x, r.size.y * 0.45)), Color(bot, alpha))
		var border := Color(0.2627, 0.3412, 0.4235) if hover else UI.HAIRLINE
		draw_rect(r, Color(border, alpha), false, 1.0)
		draw_rect(Rect2(Vector2.ZERO, Vector2(3, r.size.y)),
			Color(UI.BRASS if hover else UI.HAIRLINE, alpha))
	if selected and node_state != "":
		draw_rect(r, UI.BRASS, false, 2.0)
	# Script _draw paints over the base Button text, so draw it here.
	# Text colour follows fill, like the mockup.
	var col := UI.BONE if muted_primary else (UI.SIGNAL_INK if (node_state == "owned" or (_is_on() and not warn)) else (Color.WHITE if warn else UI.BONE))
	if disabled:
		col = Color(col, 0.55)
	if text != "":
		var f := UI.display_bold_font()
		var text_w := f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		var x := 17.0
		if alignment == HORIZONTAL_ALIGNMENT_CENTER:
			x = maxf(17.0, (size.x - text_w) * 0.5)
		elif alignment == HORIZONTAL_ALIGNMENT_RIGHT:
			x = size.x - text_w - 17.0
		var baseline := size.y * 0.5 + f.get_ascent(17) * 0.5 - f.get_descent(17) * 0.5
		draw_string(f, Vector2(x, baseline), text, HORIZONTAL_ALIGNMENT_LEFT,
			size.x - x - 8.0, 17, col)

func _draw_chamfer(r: Rect2, top: Color, bot: Color, alpha: float) -> void:
	var c := 13.0
	var pts := PackedVector2Array([
		r.position, Vector2(r.end.x - c, r.position.y), Vector2(r.end.x, r.position.y + c),
		r.end, Vector2(r.position.x, r.end.y)])
	var cols := PackedColorArray()
	for p in pts:
		cols.append(Color(top.lerp(bot, clampf(p.y / maxf(r.size.y, 1.0), 0.0, 1.0)), alpha))
	draw_polygon(pts, cols)

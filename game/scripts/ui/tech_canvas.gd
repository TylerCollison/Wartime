extends Control
## Technology tree canvas: prerequisite connector elbows drawn behind
## the node buttons (forced deviation in M0.1, added in M0.2 now that
## the tree has room to breathe). Node rects/prereqs are supplied by
## technology.gd; colours follow node state: brass into owned, green
## into available, faint dashed into locked.

var rects := {}  # tech id -> Rect2
var links := []  # [{from: id, to: id, state: String}]
var col_x := []  # column centre x positions
var col_labels := []

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	# Column separators + labels.
	var font := UI.mono_medium_font()
	for i in col_x.size():
		var x: float = col_x[i]
		if i > 0:
			var sep_x := x - 156.0
			draw_line(Vector2(sep_x, 30), Vector2(sep_x, size.y - 16),
				Color(UI.HAIRLINE, 0.35), 1.0)
		var text := str(col_labels[i])
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		draw_string(font, Vector2(x - w / 2.0, 20), text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UI.MUTED)
	for link in links:
		var a: Rect2 = rects.get(link["from"], Rect2())
		var b: Rect2 = rects.get(link["to"], Rect2())
		if a.size == Vector2.ZERO or b.size == Vector2.ZERO:
			continue
		var start := Vector2(a.end.x, a.get_center().y)
		var end := Vector2(b.position.x, b.get_center().y)
		var mid_x := (start.x + end.x) / 2.0
		var col := UI.BRASS if link["state"] == "owned" else (
			UI.GREEN if link["state"] == "available" else Color(UI.HAIRLINE, 0.75))
		var width := 2.2 if link["state"] != "locked" else 1.4
		var pts := PackedVector2Array([start, Vector2(mid_x, start.y),
			Vector2(mid_x, end.y), end])
		if link["state"] == "locked":
			_draw_dashed(pts, col, width)
		else:
			draw_polyline(pts, col, width, true)
		draw_circle(start, 3.5, col)
		draw_circle(end, 3.5, col)

func _draw_dashed(pts: PackedVector2Array, col: Color, width: float) -> void:
	for i in pts.size() - 1:
		var a := pts[i]
		var b := pts[i + 1]
		var length := a.distance_to(b)
		var dir := (b - a) / maxf(length, 0.001)
		var d := 0.0
		while d < length:
			draw_line(a + dir * d, a + dir * minf(d + 7.0, length), col, width, true)
			d += 13.0

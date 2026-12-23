extends Control
## Clickable North America region map, replicating the mockup World
## screen SVG (viewBox 720x520 over theatre-map.png 1440x1040):
## region polygons fill-opacity .38 (selected .58), stroke bone .5 alpha
## 1.4 (selected brass 3.5), uppercase labels. Regions are chosen by
## clicking the map only — there is no region list.

signal region_selected(region_id: String)

# Polygon points + label anchors copied from mockup/index.html worldSvg.
const REGIONS := [
	{"id": "alaska", "label": "ALASKA", "at": Vector2(82, 136), "pts": [Vector2(28,104),Vector2(78,58),Vector2(148,68),Vector2(190,104),Vector2(178,166),Vector2(132,208),Vector2(76,192),Vector2(36,152)]},
	{"id": "western_canada", "label": "WESTERN CANADA", "at": Vector2(252, 168), "pts": [Vector2(190,104),Vector2(286,58),Vector2(392,76),Vector2(410,188),Vector2(362,258),Vector2(286,272),Vector2(206,236),Vector2(178,166)]},
	{"id": "eastern_canada", "label": "EASTERN CANADA", "at": Vector2(492, 166), "pts": [Vector2(392,76),Vector2(526,54),Vector2(652,94),Vector2(678,190),Vector2(612,272),Vector2(520,286),Vector2(456,244),Vector2(410,188)]},
	{"id": "pacific_northwest", "label": "PACIFIC NW", "at": Vector2(226, 316), "pts": [Vector2(206,236),Vector2(286,272),Vector2(332,302),Vector2(322,362),Vector2(256,378),Vector2(206,336),Vector2(190,276)]},
	{"id": "great_plains", "label": "GREAT PLAINS", "at": Vector2(318, 322), "pts": [Vector2(286,272),Vector2(362,258),Vector2(422,276),Vector2(432,352),Vector2(376,388),Vector2(322,362),Vector2(332,302)]},
	{"id": "midwest", "label": "MIDWEST", "at": Vector2(446, 322), "pts": [Vector2(422,276),Vector2(502,270),Vector2(528,322),Vector2(508,382),Vector2(432,382),Vector2(432,352)]},
	{"id": "northeast", "label": "NORTHEAST", "at": Vector2(548, 322), "pts": [Vector2(502,270),Vector2(612,272),Vector2(642,316),Vector2(602,368),Vector2(528,362),Vector2(528,322)]},
	{"id": "california_southwest", "label": "CALIF. / SW", "at": Vector2(238, 410), "pts": [Vector2(206,336),Vector2(256,378),Vector2(322,362),Vector2(376,388),Vector2(366,448),Vector2(276,458),Vector2(220,412)]},
	{"id": "southeast", "label": "SOUTHEAST", "at": Vector2(470, 416), "pts": [Vector2(432,382),Vector2(508,382),Vector2(528,362),Vector2(602,368),Vector2(588,442),Vector2(502,468),Vector2(446,432)]},
	{"id": "mexico_central_america", "label": "MEXICO / C. AMERICA", "at": Vector2(322, 482), "pts": [Vector2(276,458),Vector2(366,448),Vector2(446,432),Vector2(502,468),Vector2(456,508),Vector2(330,512),Vector2(286,486)]},
]
const VIEW := Vector2(720, 520)
const UNCLAIMED := Color(0.3608, 0.4196, 0.4706)

var selected_id := "midwest"
var owners: Dictionary = {}  # region_id -> Color (faction primary)
var _hover_id := ""

func _init() -> void:
	custom_minimum_size = Vector2(0, 300)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP

func _fit() -> Dictionary:
	# preserveAspectRatio="xMidYMid meet"
	var scale := minf(size.x / VIEW.x, size.y / VIEW.y)
	var drawn := VIEW * scale
	return {"scale": scale, "offset": (size - drawn) / 2.0, "drawn": drawn}

func _to_view(pos: Vector2) -> Vector2:
	var f := _fit()
	return (pos - f["offset"]) / f["scale"]

func region_at(pos: Vector2) -> String:
	var v := _to_view(pos)
	for region in REGIONS:
		if Geometry2D.is_point_in_polygon(v, PackedVector2Array(region["pts"])):
			return str(region["id"])
	# Generous tap target: nearest label anchor within 70 view units.
	var best := ""
	var best_d := 70.0
	for region in REGIONS:
		var d: float = v.distance_to(region["at"])
		if d < best_d:
			best_d = d
			best = str(region["id"])
	return best

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		_pick(event.position)
	elif event is InputEventScreenTouch and event.pressed:
		_pick(event.position)
	elif event is InputEventMouseMotion:
		var id := region_at(event.position)
		if id != _hover_id:
			_hover_id = id
			queue_redraw()

func _pick(pos: Vector2) -> void:
	var id := region_at(pos)
	if id != "" and id != selected_id:
		selected_id = id
		queue_redraw()
		region_selected.emit(id)
	elif id != "":
		region_selected.emit(id)

func _draw() -> void:
	var f := _fit()
	var scale: float = f["scale"]
	var offset: Vector2 = f["offset"]
	draw_rect(Rect2(Vector2.ZERO, size), UI.MAP_BG)
	draw_rect(Rect2(Vector2.ZERO, size), UI.HAIRLINE, false, 1.0)
	var tex: Texture2D = load("res://assets/theatre-map.png")
	draw_texture_rect(tex, Rect2(offset, f["drawn"]), false)
	for region in REGIONS:
		var id := str(region["id"])
		var pts := PackedVector2Array()
		for p in region["pts"]:
			pts.append(offset + p * scale)
		var fill: Color = owners.get(id, UNCLAIMED)
		var is_sel := id == selected_id
		var alpha := 0.58 if is_sel else (0.54 if id == _hover_id else 0.38)
		draw_colored_polygon(pts, Color(fill, alpha))
		var stroke := UI.BRASS if is_sel else Color(UI.BONE, 0.5)
		var width := 3.5 if is_sel else 1.4
		var closed := pts.duplicate()
		closed.append(pts[0])
		draw_polyline(closed, stroke, width, true)
	# Labels (mockup .region-label: condensed, bone, centred, shadowed)
	var font := UI.display_bold_font()
	for region in REGIONS:
		var at: Vector2 = offset + region["at"] * scale
		var text := str(region["label"])
		var font_size := maxi(11, int(15.0 * scale))
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var pos := at - Vector2(w / 2.0, 0)
		draw_string(font, pos + Vector2(1, 1), text, HORIZONTAL_ALIGNMENT_LEFT, -1,
			font_size, Color(0, 0, 0, 0.75))
		draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, UI.BONE)

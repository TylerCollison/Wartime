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
const BASEMAP: Texture2D = preload("res://assets/theatre-map.png")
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

var _press_global := Vector2.ZERO
var _pressing := false

func _gui_input(event: InputEvent) -> void:
	# Pick on release (tap), not press. Distance is measured in
	# GLOBAL coordinates: if the page drag-scrolls, this map moves
	# with the finger, so local press/release positions stay nearly
	# identical even after a long drag — global distance is what
	# separates a tap from a scroll (M0.3 native-press input).
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press_global = event.position + global_position
			_pressing = true
		elif _pressing:
			_pressing = false
			if (event.position + global_position).distance_to(_press_global) < 14.0:
				_pick(event.position)
	elif event is InputEventScreenTouch:
		if event.pressed:
			_press_global = event.position + global_position
			_pressing = true
		elif _pressing:
			_pressing = false
			if (event.position + global_position).distance_to(_press_global) < 14.0:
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
	var drawn: Vector2 = f["drawn"]
	draw_rect(Rect2(Vector2.ZERO, size), UI.MAP_BG)
	# Real North America basemap (mockup theatre-map.png 1440x1040,
	# same 720x520 view aspect, so no distortion). M0.1 looked bad
	# because load() inside _draw() rendered the basemap white
	# (reference dropped after each draw), leaving pale polygons on
	# white; plus lossy 0.8 import with no mipmaps, a flat 38% slate
	# wash hiding the geography, and letterboxing in a tall card.
	# Now: preloaded basemap, mipmapped import, light ownership
	# tint only, tactical grid over the geography.
	draw_texture_rect(BASEMAP, Rect2(offset, drawn), false)
	# Lat/long-style grid every 60 view units, clipped to the map.
	var grid_col := Color(UI.BONE, 0.07)
	var gx := 60.0
	while gx < VIEW.x:
		draw_line(offset + Vector2(gx, 0) * scale, offset + Vector2(gx, VIEW.y) * scale, grid_col, 1.0)
		gx += 60.0
	var gy := 60.0
	while gy < VIEW.y:
		draw_line(offset + Vector2(0, gy) * scale, offset + Vector2(VIEW.x, gy) * scale, grid_col, 1.0)
		gy += 60.0
	for region in REGIONS:
		var id := str(region["id"])
		var pts := PackedVector2Array()
		for p in region["pts"]:
			pts.append(offset + p * scale)
		var is_sel := id == selected_id
		var owned: bool = owners.has(id)
		var fill: Color = owners.get(id, UNCLAIMED)
		# Ownership tint stays light so coastlines, the Great Lakes,
		# Hudson Bay and city labels read through it.
		var alpha := 0.34 if is_sel else (0.30 if id == _hover_id else (0.22 if owned else 0.08))
		draw_colored_polygon(pts, Color(fill, alpha))
		var stroke := UI.BRASS if is_sel else Color(UI.BONE, 0.55 if owned else 0.38)
		var width := 3.5 if is_sel else 1.4
		var closed := pts.duplicate()
		closed.append(pts[0])
		draw_polyline(closed, stroke, width, true)
	# Labels (mockup .region-label: condensed, bone, centred) on a
	# dark backing plate so they stay legible over the geography.
	var font := UI.display_bold_font()
	for region in REGIONS:
		var at: Vector2 = offset + region["at"] * scale
		var text := str(region["label"])
		if str(region["id"]) == selected_id:
			text = "★ " + text
		var font_size := maxi(12, int(16.0 * scale))
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var plate := Rect2(at - Vector2(w / 2.0 + 7, font_size * 0.78),
			Vector2(w + 14, font_size * 1.28))
		draw_rect(plate, Color(UI.DEEP, 0.62))
		if str(region["id"]) == selected_id:
			draw_rect(plate, Color(UI.BRASS, 0.8), false, 1.0)
		var pos := at - Vector2(w / 2.0, -font_size * 0.36)
		draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1,
			font_size, UI.BRASS if str(region["id"]) == selected_id else UI.BONE)
	draw_rect(Rect2(offset, drawn), Color(UI.HAIRLINE, 0.9), false, 1.0)

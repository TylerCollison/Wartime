extends Control
## Strategic hex board shell (M0): pointy-top gapless hexes over the
## region map, terrain tints, fog dim/hatch, selected brass outline,
## building plates and squad frames. Full game logic is M1.

signal hex_tapped(index)

const COLS := 7
const ROWS := 4
const TERRAIN := {
	"o": Color(0.573, 0.62, 0.329, 0.40),
	"f": Color(0.078, 0.369, 0.208, 0.52),
	"u": Color(0.494, 0.541, 0.604, 0.48),
	"h": Color(0.698, 0.51, 0.243, 0.48),
	"w": Color(0.094, 0.392, 0.667, 0.54),
}
var terrain_rows: Array = ["ofoouwf", "ooouwfo", "oooouoo", "fouoooo"]
var selected := 9
var map_path := "":
	set(value):
		map_path = value
		# Cache the texture: load() inside _draw() renders white.
		_map_tex = load(value) if value != "" and ResourceLoader.exists(value) else null
var _map_tex: Texture2D
var fog_on := true

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true

func _hex_centre(col: int, row: int, dx: float, dy: float, origin: Vector2) -> Vector2:
	return origin + Vector2(55.0 + col * dx + (dx * 0.5 if row % 2 == 1 else 0.0),
		52.0 + row * dy)

func _geometry() -> Array:
	var dx := minf(size.x / 7.6, size.y / 4.6 * 84.0 / 74.0)
	var dy := dx * 74.0 / 84.0
	var origin := Vector2((size.x - dx * 7.5) * 0.5, (size.y - dy * 4.4) * 0.5)
	return [dx, dy, origin]

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.031, 0.067, 0.102))
	if _map_tex != null:
		draw_texture_rect(_map_tex, Rect2(Vector2.ZERO, size), false,
			Color(0.45, 0.5, 0.55, 0.9))
	var geo := _geometry()
	var dx: float = geo[0]
	var dy: float = geo[1]
	var origin: Vector2 = geo[2]
	var hw := dx * 0.5
	var vy := dy * 2.0 / 3.0
	var sy := dy / 3.0
	for row in ROWS:
		for col in COLS:
			var idx := row * COLS + col
			var centre := _hex_centre(col, row, dx, dy, origin)
			var pts := PackedVector2Array()
			for off in [Vector2(0, -vy), Vector2(hw, -sy), Vector2(hw, sy),
					Vector2(0, vy), Vector2(-hw, sy), Vector2(-hw, -sy)]:
				pts.append(centre + off)
			var terrain := "o"
			if row < terrain_rows.size() and col < str(terrain_rows[row]).length():
				terrain = str(terrain_rows[row])[col]
			var fill: Color = TERRAIN.get(terrain, TERRAIN["o"])
			# Fog shell: far hexes unexplored, mid explored (M1 makes this real).
			var dist := absi(col - 2) + absi(row - 1)
			if fog_on and dist >= 5:
				fill = Color(0.02, 0.035, 0.051, 0.96)
			elif fog_on and dist >= 4:
				fill = fill.lerp(Color(0.02, 0.035, 0.051), 0.5)
			draw_polygon(pts, PackedColorArray([fill]))
			var stroke := Color(UI.BONE, 0.38)
			var width := 1.3
			if idx == selected:
				stroke = UI.BRASS
				width = 4.5
			for i in pts.size():
				draw_line(pts[i], pts[(i + 1) % pts.size()], stroke, width)
			if idx == 9:
				# HQ plate + friendly squad frame (shell markers).
				draw_rect(Rect2(centre + Vector2(-29, -38), Vector2(58, 36)),
					Color(0.027, 0.043, 0.059, 0.66))
				draw_rect(Rect2(centre + Vector2(-29, -38), Vector2(58, 36)),
					Color(UI.BRASS, 0.9), false, 1.8)
				draw_rect(Rect2(centre + Vector2(-19, 7), Vector2(38, 24)),
					Color(0.086, 0.133, 0.18, 0.92))
				draw_rect(Rect2(centre + Vector2(-19, 7), Vector2(38, 24)),
					UI.BLUE, false, 2.2)

func _gui_input(event: InputEvent) -> void:
	var pos := Vector2.ZERO
	var pressed := false
	if event is InputEventMouseButton and event.pressed:
		pos = event.position
		pressed = true
	elif event is InputEventScreenTouch and event.pressed:
		pos = event.position
		pressed = true
	if not pressed:
		return
	var geo := _geometry()
	var best := -1
	var best_dist := 1e9
	for row in ROWS:
		for col in COLS:
			var centre := _hex_centre(col, row, geo[0], geo[1], geo[2])
			var d := centre.distance_to(pos)
			if d < best_dist:
				best_dist = d
				best = row * COLS + col
	selected = best
	queue_redraw()
	hex_tapped.emit(best)

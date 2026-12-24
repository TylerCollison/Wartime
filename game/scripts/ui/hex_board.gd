extends Control
## Strategic hex board (M1): region map backdrop, gapless terrain-tinted
## hexes, inset territory boundary in faction colours, building
## pictograms + squad emblems, fog states, move/attack highlights,
## drag pan + wheel/pinch zoom, tap to select. Renders only the
## current player's fog view.

signal hex_tapped(index)

const TERRAIN := {
	"open": Color(0.573, 0.62, 0.329, 0.40),
	"forest": Color(0.078, 0.369, 0.208, 0.52),
	"urban": Color(0.494, 0.541, 0.604, 0.48),
	"hills": Color(0.698, 0.51, 0.243, 0.48),
	"water": Color(0.094, 0.392, 0.667, 0.54),
}

var game: Dictionary = {}
var selected := -1
var move_hexes: Dictionary = {}
var attack_hexes: Array = []
var map_path := "":
	set(value):
		map_path = value
		_map_tex = load(value) if value != "" and ResourceLoader.exists(value) else null
var _map_tex: Texture2D
var _pan := Vector2.ZERO
var _zoom := 1.0
var _press_pos := Vector2.ZERO
var _pressing := false
var _dragged := false
var _pinch: Dictionary = {}
var _tex_cache: Dictionary = {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true

func refresh() -> void:
	queue_redraw()

## Screenshot harness / tests: set pan+zoom directly.
func set_view(pan: Vector2, zoom: float) -> void:
	_pan = pan
	_zoom = zoom
	_clamp_view()
	queue_redraw()

## Board extent in board space (hex grid incl. margins).
func board_rect() -> Rect2:
	var geo := _geometry()
	if game.is_empty():
		return Rect2(Vector2.ZERO, size)
	return Rect2(geo[2], Vector2(geo[0] * (float(game["cols"]) + 0.5),
		geo[1] * (float(game["rows"]) + 0.35)))

func _fit_rect() -> Rect2:
	return Rect2(8, 62, size.x - 16, size.y - 62 - 88)

## Minimum zoom: the board must always fill the map area between
## HUD and action bar (Tyler M1.2: cannot zoom out until the board
## no longer fills the screen). _geometry fits the whole board at
## zoom 1 (contain); cover needs the larger of the two axis fits.
func min_zoom() -> float:
	if game.is_empty() or size.x <= 0.0 or size.y <= 0.0:
		return 1.0
	var cols := float(game["cols"])
	var rows := float(game["rows"])
	var fit := _fit_rect()
	var fit_dx := minf(fit.size.x / (cols + 0.5),
		fit.size.y / (rows + 0.35) * 84.0 / 74.0)
	var cover_dx := maxf(fit.size.x / (cols + 0.5),
		fit.size.y / (rows + 0.35) * 84.0 / 74.0)
	return cover_dx / fit_dx if fit_dx > 0.0 else 1.0

## Clamp zoom to [min_zoom, 4] and pan so the board always covers
## the map area (cannot be lost offscreen).
func _clamp_view() -> void:
	if game.is_empty() or size.x <= 0.0 or size.y <= 0.0:
		_zoom = clampf(_zoom, 0.5, 4.0)
		return
	_zoom = clampf(_zoom, min_zoom(), 4.0)
	var cols := float(game["cols"])
	var rows := float(game["rows"])
	var fit := _fit_rect()
	var dx := minf(fit.size.x / (cols + 0.5),
		fit.size.y / (rows + 0.35) * 84.0 / 74.0) * _zoom
	var dy := dx * 74.0 / 84.0
	var board_w := dx * (cols + 0.5)
	var board_h := dy * (rows + 0.35)
	# Origin (before pan) centres the board in fit; pan range keeps
	# board edges covering fit on both axes.
	var base_x := fit.position.x + (fit.size.x - board_w) * 0.5
	var base_y := fit.position.y + (fit.size.y - board_h) * 0.5
	_pan.x = clampf(_pan.x, fit.position.x + fit.size.x - board_w - base_x,
		fit.position.x - base_x)
	_pan.y = clampf(_pan.y, fit.position.y + fit.size.y - board_h - base_y,
		fit.position.y - base_y)

## Backdrop rect in board space. Derived from the same geometry as
## the hex centres (origin/dx/dy incl. pan+zoom), aligned to the
## terrain sampling normalisation, so the region map pans and zooms
## locked to the hex grid with no drift (Tyler M1 feedback #1).
func map_rect() -> Rect2:
	var geo := _geometry()
	if game.is_empty():
		return Rect2(Vector2.ZERO, size)
	var cols := float(game["cols"])
	var rows := float(game["rows"])
	return Rect2(geo[2] + Vector2(geo[0] * 0.05, geo[1] * 0.2),
		Vector2(geo[0] * (cols + 0.5), geo[1] * rows))

func _geometry() -> Array:
	if game.is_empty():
		return [84.0, 74.0, Vector2.ZERO]
	var cols := float(game["cols"])
	var rows := float(game["rows"])
	# Fit the whole board between HUD (top) and action bar (bottom).
	var fit := _fit_rect()
	var dx := minf(fit.size.x / (cols + 0.5),
		fit.size.y / (rows + 0.35) * 84.0 / 74.0)
	dx *= _zoom
	var dy := dx * 74.0 / 84.0
	var origin := Vector2(fit.position.x + (fit.size.x - dx * (cols + 0.5)) * 0.5,
		fit.position.y + (fit.size.y - dy * (rows + 0.35)) * 0.5) + _pan
	return [dx, dy, origin]

func _centre(idx: int, geo: Array) -> Vector2:
	var cols: int = game["cols"]
	var c: int = int(idx) % cols
	var r: int = int(idx) / cols
	return geo[2] + Vector2(geo[0] * 0.55 + c * geo[0] + (geo[0] * 0.5 if r % 2 == 1 else 0.0),
		geo[1] * 0.7 + r * geo[1])

func _points(centre: Vector2, geo: Array, scale: float = 1.0) -> PackedVector2Array:
	var hw: float = geo[0] * 0.5 * scale
	var vy: float = geo[1] * 2.0 / 3.0 * scale
	var sy: float = geo[1] / 3.0 * scale
	var pts := PackedVector2Array()
	for off in [Vector2(0, -vy), Vector2(hw, -sy), Vector2(hw, sy),
			Vector2(0, vy), Vector2(-hw, sy), Vector2(-hw, -sy)]:
		pts.append(centre + off)
	return pts

func _texture(path: String) -> Texture2D:
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _tex_cache[path]

func _draw() -> void:
	_clamp_view()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.031, 0.067, 0.102))
	if game.is_empty():
		return
	var geo := _geometry()
	if _map_tex != null:
		draw_texture_rect(_map_tex, map_rect(), false,
			Color(0.45, 0.5, 0.55, 0.9))
	var pi := int(game["current"])
	var fog := GameModel.visibility(game, pi)
	var font := UI.mono_font()
	for idx in game["hexes"].size():
		var hex: Dictionary = game["hexes"][idx]
		var centre := _centre(idx, geo)
		if centre.x < -geo[0] or centre.y < -geo[1] \
				or centre.x > size.x + geo[0] or centre.y > size.y + geo[1]:
			continue
		var pts := _points(centre, geo)
		var state := "visible"
		if bool(game["fog"]) and not fog["visible"].has(idx):
			state = "explored" if game["fog_state"][pi]["explored"].has(str(idx)) \
				else "unexplored"
		var snap: Dictionary = game["fog_state"][pi]["snap"].get(str(idx), {})
		var shown_owner := int(hex["owner"]) if state == "visible" \
			else int(snap.get("owner", -1))
		var shown_building := str(hex["building"]) if state == "visible" \
			else str(snap.get("building", ""))
		var shown_special := str(hex["special"]) if state == "visible" \
			else str(snap.get("special", ""))
		var fill: Color = TERRAIN.get(str(hex["terrain"]), TERRAIN["open"])
		if state == "unexplored":
			fill = Color(0.02, 0.035, 0.051, 0.96)
		elif state == "explored":
			fill = fill.lerp(Color(0.02, 0.035, 0.051), 0.55)
		draw_polygon(pts, PackedColorArray([fill]))
		if move_hexes.has(idx):
			draw_polygon(pts, PackedColorArray([Color(0.25, 0.85, 0.45, 0.35)]))
		if idx in attack_hexes:
			draw_polygon(pts, PackedColorArray([Color(0.9, 0.25, 0.25, 0.40)]))
		var stroke := Color(UI.BONE, 0.38)
		var width := 1.3
		if idx == selected:
			stroke = UI.BRASS
			width = 4.5
		for i in pts.size():
			draw_line(pts[i], pts[(i + 1) % pts.size()], stroke, width)
		if shown_owner >= 0 and state != "unexplored":
			var colors: Array = game["players"][shown_owner].get("flag_colors", [])
			var line_color := Color.html(str(colors[0])) if not colors.is_empty() else UI.BRASS
			var inset := _points(centre, geo, 0.88)
			var neighbours := GameModel.neighbors(game, idx)
			for i in inset.size():
				var edge_mid := (inset[i] + inset[(i + 1) % inset.size()]) * 0.5
				var dir := (edge_mid - centre).normalized()
				var same := false
				for nb in neighbours:
					var nb_dir := (_centre(nb, geo) - centre).normalized()
					if dir.dot(nb_dir) > 0.85:
						var nb_owner := int(game["hexes"][nb]["owner"]) \
							if state == "visible" else int(game["fog_state"][pi]["snap"]
								.get(str(nb), {}).get("owner", -1))
						same = nb_owner == shown_owner
						break
				if not same:
					draw_line(inset[i], inset[(i + 1) % inset.size()], line_color, 3.0)
		if state == "unexplored":
			continue
		var pictogram := ""
		if shown_building != "":
			pictogram = str(Data.building(shown_building).get("pictogram", ""))
		elif shown_special != "":
			pictogram = str(Data.special_building(shown_special).get("pictogram", ""))
		if pictogram != "":
			var tex := _texture("res://assets/pictograms/%s.svg" % pictogram)
			if tex != null:
				var s: float = geo[0] * 0.46
				var plate := Rect2(centre + Vector2(-s * 0.5, -geo[1] * 0.52), Vector2(s, s * 0.72))
				draw_rect(plate, Color(0.027, 0.043, 0.059, 0.66))
				draw_texture_rect(tex, plate.grow(-3.0), false,
					Color(UI.BRASS, 0.55 if state == "explored" else 0.95))
		var occupant := GameModel.squad_at(game, idx)
		var show_squad: bool = not occupant.is_empty() and fog["detected"].has(idx)
		if show_squad:
			var tex := _texture("res://assets/emblems/%s.svg" % str(occupant.get("emblem", "compass")))
			var s: float = geo[0] * 0.42
			var frame := Rect2(centre + Vector2(-s * 0.5, geo[1] * 0.08), Vector2(s, s * 0.72))
			var owner_colors: Array = game["players"][int(occupant["owner"])].get("flag_colors", [])
			var frame_color := Color.html(str(owner_colors[0])) \
				if not owner_colors.is_empty() else UI.BLUE
			draw_rect(frame, Color(0.086, 0.133, 0.18, 0.92))
			draw_rect(frame, frame_color, false, 2.2)
			if tex != null:
				draw_texture_rect(tex, frame.grow(-3.0), false)
		elif state == "explored" and bool(snap.get("ghost", false)):
			draw_string(font, centre + Vector2(-6, geo[1] * 0.32), "?",
				HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(UI.BONE, 0.75))

func _hex_at(pos: Vector2) -> int:
	if game.is_empty():
		return -1
	var geo := _geometry()
	var best := -1
	var best_dist := 1e9
	for idx in game["hexes"].size():
		var d := _centre(idx, geo).distance_to(pos)
		if d < best_dist:
			best_dist = d
			best = idx
	if best_dist > geo[0] * 0.75:
		return -1
	return best

func _gui_input(event: InputEvent) -> void:
	# Mouse family only (native touch emulation on, M0.6); raw touch
	# tracked only for pinch.
	if event is InputEventScreenTouch:
		if event.pressed:
			_pinch[event.index] = event.position
		else:
			_pinch.erase(event.index)
		return
	if event is InputEventScreenDrag and _pinch.size() >= 2:
		var old: Vector2 = _pinch.get(event.index, event.position)
		_pinch[event.index] = event.position
		var points := _pinch.values()
		if points.size() >= 2:
			var other: Vector2 = points[0] if points[1] == event.position else points[1]
			var old_dist: float = old.distance_to(other)
			var new_dist: float = points[0].distance_to(points[1])
			if old_dist > 0.0:
				_zoom *= new_dist / old_dist
				_clamp_view()
				queue_redraw()
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_zoom *= 1.1
			_clamp_view()
			queue_redraw()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_zoom /= 1.1
			_clamp_view()
			queue_redraw()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_pressing = true
				_dragged = false
				_press_pos = event.position
			else:
				if _pressing and not _dragged:
					var idx := _hex_at(event.position)
					if idx >= 0:
						selected = idx
						queue_redraw()
						hex_tapped.emit(idx)
				_pressing = false
	elif event is InputEventMouseMotion and _pressing:
		if event.position.distance_to(_press_pos) > 16.0:
			_dragged = true
		if _dragged:
			_pan += event.relative
			_clamp_view()
			queue_redraw()

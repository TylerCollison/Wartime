extends Control
## Pan/zoom viewport for the Technology tree (M0.2 readability fix).
## The M0.1 tree squeezed 68 nodes into five fixed columns on one
## screen: node content overflowed its 104px box and overlapped the
## next node, names/costs were clipped and unreadable on a phone.
## Now nodes are full-size on a large canvas: drag to pan (touch or
## mouse), pinch or mouse-wheel to zoom, tap a node to select it.
## Default zoom fits the full tree width so names/costs are legible
## at phone width; zooming in makes them large.

const DEADZONE := 10.0
const MIN_ZOOM := 0.35
const MAX_ZOOM := 2.2

var canvas: Control
var view_offset := Vector2.ZERO
var view_zoom := 1.0
var _fitted := false

var _tracking := false
var _dragging := false
var _press_pos := Vector2.ZERO
var _last_pos := Vector2.ZERO
var _touch_index := -1
var _touches := {}  # index -> position, for pinch
var _pinch_dist := 0.0

func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL

func set_canvas(c: Control) -> void:
	canvas = c
	add_child(canvas)
	_fitted = false
	call_deferred("_fit")

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and canvas != null and not _fitted:
		_fit()

func _fit() -> void:
	if canvas == null or size.x < 10.0:
		return
	# Fit full tree width; vertical pan reveals the rest.
	view_zoom = clampf(size.x / canvas.size.x, MIN_ZOOM, 1.0)
	view_offset = Vector2((size.x - canvas.size.x * view_zoom) / 2.0, 10.0)
	_fitted = true
	_apply()

func restore(offset: Vector2, zoom: float) -> void:
	if zoom > 0.0:
		view_offset = offset
		view_zoom = zoom
		_fitted = true
		_apply()

func zoom_by(factor: float, around: Vector2 = Vector2(-1, -1)) -> void:
	var centre := around if around.x >= 0.0 else size / 2.0
	var new_zoom := clampf(view_zoom * factor, MIN_ZOOM, MAX_ZOOM)
	# Keep the canvas point under `centre` stationary.
	var canvas_point := (centre - view_offset) / view_zoom
	view_zoom = new_zoom
	view_offset = centre - canvas_point * view_zoom
	_apply()

func _apply() -> void:
	if canvas == null:
		return
	# Clamp pan so the canvas cannot be lost off-screen.
	var scaled := canvas.size * view_zoom
	var margin := 90.0
	view_offset.x = clampf(view_offset.x, size.x - scaled.x - margin, margin) \
		if scaled.x > size.x else (size.x - scaled.x) / 2.0
	view_offset.y = clampf(view_offset.y, size.y - scaled.y - margin, margin) \
		if scaled.y > size.y else 10.0
	canvas.position = view_offset
	canvas.scale = Vector2(view_zoom, view_zoom)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(UI.DEEP, 0.55))
	var grid_col := Color(UI.HAIRLINE, 0.10)
	var x := 0.0
	while x < size.x:
		draw_line(Vector2(x, 0), Vector2(x, size.y), grid_col, 1.0)
		x += 72.0
	var y := 0.0
	while y < size.y:
		draw_line(Vector2(0, y), Vector2(size.x, y), grid_col, 1.0)
		y += 72.0

func _press_belongs_here(pos: Vector2) -> bool:
	if not is_visible_in_tree() or not get_global_rect().has_point(pos):
		return false
	# Ignore presses on overlays above the tree (detail sheet).
	var best: Control = null
	var stack: Array = [get_tree().root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		var kids := node.get_children()
		for i in range(kids.size() - 1, -1, -1):
			stack.push_back(kids[i])
		if node is Control:
			var c := node as Control
			if c.is_visible_in_tree() and c.mouse_filter != Control.MOUSE_FILTER_IGNORE \
					and c.get_global_rect().has_point(pos):
				best = c
	return best == null or best == self or is_ancestor_of(best)

func _begin(pos: Vector2, touch_index: int) -> void:
	_tracking = true
	_dragging = false
	_press_pos = pos
	_last_pos = pos
	_touch_index = touch_index

func _move(pos: Vector2) -> void:
	if not _tracking:
		return
	var delta := pos - _last_pos
	_last_pos = pos
	if not _dragging:
		if pos.distance_to(_press_pos) < DEADZONE:
			return
		_dragging = true
		view_offset += pos - _press_pos
	else:
		view_offset += delta
	_apply()
	get_viewport().set_input_as_handled()

func _end(pos: Vector2) -> void:
	# Press consumed in _input; tap replayed so node buttons fire,
	# pan drags never select the node under the finger.
	get_viewport().set_input_as_handled()
	if not _dragging:
		_synthesize_tap(pos)
	_tracking = false
	_dragging = false
	_touch_index = -1

func _synthesize_tap(pos: Vector2) -> void:
	# Press was consumed to allow drag disambiguation; replay it as a
	# tap so the button/control under the finger activates normally.
	# device=-99 marks our synthetic events so we ignore them.
	if _touch_index >= 0:
		for pressed in [true, false]:
			var t := InputEventScreenTouch.new()
			t.index = _touch_index
			t.pressed = pressed
			t.position = pos
			t.device = -99
			Input.parse_input_event(t)
	else:
		for pressed in [true, false]:
			var m := InputEventMouseButton.new()
			m.button_index = MOUSE_BUTTON_LEFT
			m.pressed = pressed
			m.position = pos
			m.device = -99
			Input.parse_input_event(m)

func _input(event: InputEvent) -> void:
	if event is InputEventMagnifyGesture:
		var g := event as InputEventMagnifyGesture
		if _press_belongs_here(g.position):
			zoom_by(g.factor, g.position - global_position)
			get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.device == -99:
			return
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if mb.pressed and _press_belongs_here(mb.position):
				zoom_by(1.12 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.12,
					mb.position - global_position)
				get_viewport().set_input_as_handled()
			return
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			if _press_belongs_here(mb.position):
				_begin(mb.position, -1)
				get_viewport().set_input_as_handled()
		elif _tracking and _touch_index == -1:
			_end(mb.position)
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _tracking and _touch_index == -1 and (mm.button_mask & MOUSE_BUTTON_MASK_LEFT):
			_move(mm.position)
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.device == -99:
			return
		if st.pressed:
			if _press_belongs_here(st.position):
				_touches[st.index] = st.position
				if _touches.size() == 2:
					var pts := _touches.values()
					_pinch_dist = pts[0].distance_to(pts[1])
					if _tracking and not _dragging:
									_tracking = false
					_dragging = false
				elif not _tracking:
					_begin(st.position, st.index)
					get_viewport().set_input_as_handled()
		else:
			_touches.erase(st.index)
			if _tracking and st.index == _touch_index:
				_end(st.position)
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if _touches.has(sd.index):
			_touches[sd.index] = sd.position
		if _touches.size() == 2:
			var pts := _touches.values()
			var dist: float = pts[0].distance_to(pts[1])
			if _pinch_dist > 1.0 and dist > 1.0:
				var mid: Vector2 = (pts[0] + pts[1]) / 2.0
				zoom_by(dist / _pinch_dist, mid - global_position)
			_pinch_dist = dist
			get_viewport().set_input_as_handled()
		elif _tracking and sd.index == _touch_index:
			_move(sd.position)

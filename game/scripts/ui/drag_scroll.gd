extends ScrollContainer
## ScrollContainer with working touch/mouse drag scrolling.
##
## Root cause of the M0.1 "can't scroll anywhere" report: Godot's
## ScrollContainer only drag-scrolls when the press lands on the
## container itself. Every screen here is wall-to-wall buttons, panels
## and labels (mouse_filter STOP), so the child under the finger
## consumed the press/drag and the container never saw it; only the
## scrollbar and (on desktop) the wheel worked.
##
## Fix: watch input at _input level (before GUI dispatch). A press
## inside this container starts tracking; once movement passes the
## deadzone we take over and move the scroll offset with the
## finger/mouse. The press itself is consumed before GUI dispatch
## (a synthetic release outside does not cancel a touch-pressed
## button), and a tap that never passes the deadzone is replayed
## as a synthetic press+release, so buttons inside scroll areas
## still activate normally and drags never fire them. Wheel events over the
## container scroll it directly. Presses that land on an overlay
## above the container (dialogs) or on a LineEdit are ignored.

const DEADZONE := 12.0
const WHEEL_STEP := 72.0

var _tracking := false
var _dragging := false
var _press_pos := Vector2.ZERO
var _last_pos := Vector2.ZERO
var _touch_index := -1  # -1 = mouse, >=0 = touch index
var _velocity := Vector2.ZERO
var _last_msec := 0

func _ready() -> void:
	# Visible, grabbable scrollbar as a fallback affordance.
	vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	get_v_scroll_bar().custom_minimum_size.x = 10

func _process(delta: float) -> void:
	if _dragging or _velocity.length() < 8.0:
		return
	_apply_scroll(-_velocity * delta)
	_velocity = _velocity.move_toward(Vector2.ZERO, 2600.0 * delta)

func _apply_scroll(amount: Vector2) -> void:
	if vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		scroll_vertical = int(scroll_vertical + amount.y)
	if horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		scroll_horizontal = int(scroll_horizontal + amount.x)

func _topmost_at(pos: Vector2) -> Control:
	# Topmost visible STOP/PASS control at pos, searching the whole
	# tree in draw order (later siblings on top). Used to tell whether
	# a press belongs to this container or to an overlay above it.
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
	return best

func _press_belongs_here(pos: Vector2) -> bool:
	if not is_visible_in_tree() or not get_global_rect().has_point(pos):
		return false
	var top := _topmost_at(pos)
	if top == null:
		return true
	if top is LineEdit or top is TextEdit or top is ScrollBar or top is Range:
		return false
	return top == self or is_ancestor_of(top)

func _begin(pos: Vector2, touch_index: int) -> void:
	_tracking = true
	_dragging = false
	_press_pos = pos
	_last_pos = pos
	_touch_index = touch_index
	_velocity = Vector2.ZERO
	_last_msec = Time.get_ticks_msec()

func _move(pos: Vector2) -> void:
	if not _tracking:
		return
	var delta := pos - _last_pos
	_last_pos = pos
	if not _dragging:
		if pos.distance_to(_press_pos) < DEADZONE:
			return
		_dragging = true
		# Apply the full travel from the press point so content
		# follows the finger from where it started.
		_apply_scroll(-(pos - _press_pos))
	else:
		_apply_scroll(-delta)
	var now := Time.get_ticks_msec()
	var dt := maxf(float(now - _last_msec) / 1000.0, 0.001)
	_last_msec = now
	_velocity = _velocity.lerp(delta / dt, 0.5)
	get_viewport().set_input_as_handled()

func _end(pos: Vector2) -> void:
	# The press was consumed in _input (before GUI dispatch) so a
	# drag can never activate the button under the finger. A tap
	# (never passed the deadzone) is replayed as a synthetic tap.
	get_viewport().set_input_as_handled()
	if not _dragging:
		_velocity = Vector2.ZERO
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
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.device == -99:
			return  # our synthetic tap
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN \
				or mb.button_index == MOUSE_BUTTON_WHEEL_LEFT or mb.button_index == MOUSE_BUTTON_WHEEL_RIGHT:
			if mb.pressed and _press_belongs_here(mb.position):
				var step := WHEEL_STEP * maxf(mb.factor, 1.0)
				match mb.button_index:
					MOUSE_BUTTON_WHEEL_DOWN: _apply_scroll(Vector2(0, step))
					MOUSE_BUTTON_WHEEL_UP: _apply_scroll(Vector2(0, -step))
					MOUSE_BUTTON_WHEEL_RIGHT: _apply_scroll(Vector2(step, 0))
					MOUSE_BUTTON_WHEEL_LEFT: _apply_scroll(Vector2(-step, 0))
				_velocity = Vector2.ZERO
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
			if not _tracking and _press_belongs_here(st.position):
				_begin(st.position, st.index)
				get_viewport().set_input_as_handled()
		elif _tracking and st.index == _touch_index:
			_end(st.position)
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if _tracking and sd.index == _touch_index:
			_move(sd.position)

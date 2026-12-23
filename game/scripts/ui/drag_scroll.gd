extends ScrollContainer
## ScrollContainer with working touch/mouse drag scrolling AND
## reliable button presses.
##
## History: Godot's ScrollContainer only drag-scrolls when the press
## lands on the container itself; wall-to-wall buttons/panels consumed
## the gesture, so M0.1 could not scroll on touch. M0.2 consumed the
## press in _input and replayed taps as synthetic press+release —
## scrolling worked, but on a real device button presses became
## inconsistent (Tyler, M0.2): a tap whose natural finger jitter
## crossed the small deadzone was classified as a drag and eaten, and
## the synthetic replay could land off the intended control after
## layout/scroll shifts.
##
## M0.3 mechanism — a tap is a real tap, delivered exactly once:
## the press and release are NEVER consumed or synthesized. They go
## through normal GUI dispatch to the control under the finger. This
## container only watches the gesture in _input. If movement crosses
## the deadzone, the gesture becomes a scroll: content follows the
## finger and the BaseButton under the original press (if any) is
## disabled until after the release has been dispatched, which
## cancels its activation (verified by probe: a synthetic release
## outside does NOT cancel a touch/mouse-pressed button in Godot 4.8,
## disabling mid-press does). On release the button is re-enabled
## deferred, so the next tap works immediately. A new press also
## zeroes scroll inertia, so a tap right after a fling lands on
## stationary content. Wheel events over the container scroll it.
## Presses on overlays above the container, LineEdits/TextEdits,
## scrollbars and other Range controls are left entirely alone.

const DEADZONE := 16.0
const WHEEL_STEP := 72.0

var _tracking := false
var _dragging := false
var _press_pos := Vector2.ZERO
var _last_pos := Vector2.ZERO
var _touch_index := -1  # -1 = mouse, >=0 = touch index
var _velocity := Vector2.ZERO
var _last_msec := 0
var _cancelled: BaseButton = null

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

func _press_belongs_here(pos: Vector2) -> bool:
	if not is_visible_in_tree() or not get_global_rect().has_point(pos):
		return false
	var top := UI.topmost_control_at(get_tree().root, pos)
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
	_velocity = Vector2.ZERO  # tap after a fling: content holds still
	_last_msec = Time.get_ticks_msec()

func _move(pos: Vector2) -> void:
	if not _tracking:
		return
	var delta := pos - _last_pos
	_last_pos = pos
	if not _dragging:
		if pos.distance_to(_press_pos) < DEADZONE:
			return  # still a tap; GUI dispatch owns it
		_dragging = true
		_cancel_pressed_button()
		# Apply the full travel from the press point so content
		# follows the finger from where it started.
		_apply_scroll(-(pos - _press_pos))
	else:
		_apply_scroll(-delta)
	var now := Time.get_ticks_msec()
	var dt := maxf(float(now - _last_msec) / 1000.0, 0.001)
	_last_msec = now
	_velocity = _velocity.lerp(delta / dt, 0.5).limit_length(2400.0)
	get_viewport().set_input_as_handled()

func _end() -> void:
	# Release is not consumed: it dispatches to the control under the
	# finger normally. If this was a drag, that button is disabled
	# (cancelled) at dispatch time and restored deferred afterwards.
	_restore_cancelled()
	_tracking = false
	_dragging = false
	_touch_index = -1

func _cancel_pressed_button() -> void:
	var b := UI.base_button_at(self, _press_pos)
	if b != null and not b.disabled:
		_cancelled = b
		b.disabled = true

func _restore_cancelled() -> void:
	if _cancelled != null and is_instance_valid(_cancelled):
		# Deferred: runs at idle, after this release has been
		# dispatched to the (disabled) button.
		_cancelled.set_deferred("disabled", false)
	_cancelled = null

func _input(event: InputEvent) -> void:
	if event.device == -3:
		return  # synthetic touch->mouse for LineEdit/ColorPicker (main.gd)
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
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
			if not _tracking and _press_belongs_here(mb.position):
				_begin(mb.position, -1)  # watch only; do not consume
		elif _tracking and _touch_index == -1:
			_end()
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _tracking and _touch_index == -1 and (mm.button_mask & MOUSE_BUTTON_MASK_LEFT):
			_move(mm.position)
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			if not _tracking and _press_belongs_here(st.position):
				_begin(st.position, st.index)  # watch only
		elif _tracking and st.index == _touch_index:
			_end()
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if _tracking and sd.index == _touch_index:
			_move(sd.position)


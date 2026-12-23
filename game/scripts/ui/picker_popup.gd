extends PopupPanel
## Colour picker popup that dismisses on an outside press.
## While a popup is open it grabs input (embedded subwindow), so
## outside taps never reach the screen behind — on Android that
## trapped navigation entirely (Tyler M0.4). Presses landing
## outside the popup content hide it; Done button and Android
## back (main.gd) are the other exits.

func _input(event: InputEvent) -> void:
	var pos := Vector2.INF
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		pos = (event as InputEventScreenTouch).position
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		pos = (event as InputEventMouseButton).position
	if pos != Vector2.INF and not Rect2(Vector2.ZERO, Vector2(size)).has_point(pos):
		hide()
		get_viewport().set_input_as_handled()

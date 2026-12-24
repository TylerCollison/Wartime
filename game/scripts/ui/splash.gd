extends Screen
## Opening splash (Tyler-supplied art, 2026-12-23): WARTIME title
## over the North America tactical map, "CLICK ANYWHERE TO START"
## baked into the image (including its clock — as supplied).
## Full-screen cover-crop: fills phone/desktop/wide frames without
## distortion; the title and prompt sit centre-frame, so the
## vertical crop at wide aspects (e.g. 2400x1080) never cuts them.
## Any tap / click / keypress advances to the Main Menu. Shown on
## launch only — replace() keeps it out of back history.

var _advanced := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg_rect := ColorRect.new()
	bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_rect.color = Color(0.016, 0.031, 0.047)
	bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg_rect)
	var tex := TextureRect.new()
	tex.name = "SplashImage"
	tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tex.texture = load("res://assets/splash.png")
	add_child(tex)

func _input(event: InputEvent) -> void:
	if _advanced:
		return
	var advance := false
	if event is InputEventMouseButton and event.pressed:
		advance = true
	elif event is InputEventScreenTouch and event.pressed:
		advance = true
	elif event is InputEventKey and event.pressed and not event.echo:
		advance = true
	elif event is InputEventJoypadButton and event.pressed:
		advance = true
	if advance:
		_advanced = true
		get_viewport().set_input_as_handled()
		router.replace("main_menu", {})

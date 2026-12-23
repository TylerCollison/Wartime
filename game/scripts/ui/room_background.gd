extends Control
## Mockup screen room: deep graphite, 72px hairline grid, brass wash at
## top, hairline frame inset 14px with 76px brass tick top-left and 18px
## slate tick top-right (.screen:not(#screen-mainmenu) in mockup CSS).
## Optional map backdrop (worlds/factions theatre map, deployment/battle
## ISR) under the mockup's darkening gradients.

var map_path := ""
var framed := true
var _tex: Texture2D

func _init(path: String = "", with_frame: bool = true) -> void:
	map_path = path
	framed = with_frame
	if map_path != "" and ResourceLoader.exists(map_path):
		_tex = load(map_path)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, UI.DEEP)
	if _tex != null:
		var tex: Texture2D = _tex
		# cover-fit, centre 34% like the mockup background-position
		var scale := maxf(size.x / tex.get_width(), size.y / tex.get_height())
		var drawn := Vector2(tex.get_width(), tex.get_height()) * scale
		var pos := Vector2((size.x - drawn.x) / 2.0, (size.y - drawn.y) * 0.34)
		draw_texture_rect(tex, Rect2(pos, drawn), false, Color(1, 1, 1, 0.9))
		draw_rect(r, Color(UI.DEEP, 0.72))
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x, 340)), Color(UI.ROOM, 0.35))
	else:
		# vertical room gradient (banded) + brass wash
		var bands := 24
		for i in bands:
			var t := float(i) / bands
			var col := Color(0.0627, 0.0863, 0.1176).lerp(UI.DEEP, clampf(t / 0.46, 0.0, 1.0)) \
				if t < 0.46 else UI.DEEP.lerp(Color(0.0235, 0.0353, 0.0510), (t - 0.46) / 0.54)
			draw_rect(Rect2(0, size.y * t, size.x, size.y / bands + 1), col)
		draw_rect(Rect2(0, 0, size.x, 190), Color(UI.PANEL2, 0.35))
	# 72px grid
	var grid_col := Color(UI.HAIRLINE, 0.13)
	var x := 0.0
	while x < size.x:
		draw_line(Vector2(x, 0), Vector2(x, size.y), grid_col, 1.0)
		x += 72.0
	var y := 0.0
	while y < size.y:
		draw_line(Vector2(0, y), Vector2(size.x, y), grid_col, 1.0)
		y += 72.0
	if framed:
		var frame := Rect2(Vector2(14, 14), size - Vector2(28, 28))
		draw_rect(frame, UI.HAIRLINE, false, 1.0)
		draw_rect(Rect2(frame.position, Vector2(76, 3)), UI.BRASS)
		draw_rect(Rect2(Vector2(frame.end.x - 18, frame.position.y), Vector2(18, 3)),
			Color(0.2627, 0.3412, 0.4235))

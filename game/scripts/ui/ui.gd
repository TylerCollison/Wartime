class_name UI
extends RefCounted
## Situation Room shared components: graphite / bone / brass, hairline
## panels, condensed display type, mono telemetry. Functional-only text.

const GRAPHITE := Color(0.075, 0.082, 0.09)
const PANEL := Color(0.11, 0.118, 0.13, 0.92)
const PANEL_SOLID := Color(0.11, 0.118, 0.13)
const HAIRLINE := Color(0.32, 0.33, 0.34)
const BONE := Color(0.91, 0.89, 0.84)
const MUTED := Color(0.62, 0.63, 0.62)
const BRASS := Color(0.78, 0.63, 0.29)
const BRASS_DARK := Color(0.45, 0.36, 0.17)
const GREEN := Color(0.45, 0.62, 0.35)
const RED := Color(0.72, 0.32, 0.28)
const BLUE := Color(0.4, 0.55, 0.7)

static func font(path: String) -> Font:
	if ResourceLoader.exists(path):
		return load(path)
	return ThemeDB.fallback_font

static func display_font() -> Font:
	return font("res://assets/fonts/BarlowCondensed-SemiBold.ttf")

static func text_font() -> Font:
	return font("res://assets/fonts/Barlow-Regular.ttf")

static func mono_font() -> Font:
	return font("res://assets/fonts/IBMPlexMono-Regular.ttf")

static func label(text: String, size: int = 20, color: Color = BONE, f: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_font_override("font", f if f else text_font())
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	return l

static func title(text: String, size: int = 44) -> Label:
	var l := label(text.to_upper(), size, BONE, display_font())
	return l

static func telemetry(text: String, size: int = 15, color: Color = MUTED) -> Label:
	return label(text, size, color, mono_font())

static func panel() -> PanelContainer:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = PANEL
	s.border_color = HAIRLINE
	s.set_border_width_all(1)
	s.set_corner_radius_all(0)
	s.set_content_margin_all(16)
	p.add_theme_stylebox_override("panel", s)
	return p

static func button(text: String, primary: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.clip_text = true
	b.custom_minimum_size = Vector2(0, 52)
	b.add_theme_font_override("font", display_font())
	b.add_theme_font_size_override("font_size", 24)
	var normal := StyleBoxFlat.new()
	normal.bg_color = BRASS if primary else PANEL_SOLID
	normal.border_color = BRASS if primary else HAIRLINE
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(0)
	normal.set_content_margin_all(12)
	var hover := normal.duplicate()
	hover.bg_color = BRASS.lightened(0.12) if primary else Color(0.16, 0.17, 0.19)
	hover.border_color = BRASS
	var disabled := normal.duplicate()
	disabled.bg_color = Color(0.09, 0.095, 0.105)
	disabled.border_color = Color(0.22, 0.23, 0.24)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", GRAPHITE if primary else BONE)
	b.add_theme_color_override("font_hover_color", GRAPHITE if primary else BONE)
	b.add_theme_color_override("font_disabled_color", MUTED)
	return b

static func chip(text: String, color: Color = BRASS) -> PanelContainer:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(color, 0.14)
	s.border_color = color
	s.set_border_width_all(1)
	s.set_content_margin_all(6)
	p.add_theme_stylebox_override("panel", s)
	p.add_child(telemetry(text, 14, color))
	return p

static func backdrop(image_path: String = "") -> TextureRect:
	var t := TextureRect.new()
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.modulate = Color(0.55, 0.58, 0.6)
	if image_path != "" and ResourceLoader.exists(image_path):
		t.texture = load(image_path)
	return t

static func dim() -> ColorRect:
	var c := ColorRect.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.color = Color(GRAPHITE, 0.55)
	return c

static func screen_root() -> MarginContainer:
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 32)
	m.add_theme_constant_override("margin_right", 32)
	m.add_theme_constant_override("margin_top", 24)
	m.add_theme_constant_override("margin_bottom", 24)
	return m

static func vbox(sep: int = 14) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v

static func hbox(sep: int = 14) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h

static func scroll(child: Control) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(child)
	return s

static func photo(path: String, min_size: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.custom_minimum_size = min_size
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if path != "" and ResourceLoader.exists(path):
		t.texture = load(path)
	return t

static func flag(colors: Array, size: Vector2 = Vector2(64, 42)) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 0)
	h.custom_minimum_size = size
	for c in colors:
		var r := ColorRect.new()
		r.color = Color.html(str(c)) if str(c).begins_with("#") else MUTED
		r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.custom_minimum_size = Vector2(size.x / max(colors.size(), 1), size.y)
		h.add_child(r)
	return h

static func wrap_label(text: String, size: int = 19, color: Color = MUTED) -> Label:
	var l := label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

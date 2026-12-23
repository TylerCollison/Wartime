class_name UI
extends RefCounted
## Situation Room shared components, aligned to mockup/index.html CSS
## (source of truth): exact palette vars, Barlow Condensed display /
## Barlow body / IBM Plex Mono telemetry, square hairline panels,
## chamfered brass primary buttons, functional-only text.

const DEEP := Color(0.0314, 0.0471, 0.0627)
const ROOM := Color(0.0549, 0.0784, 0.1059)
const PANEL := Color(0.0784, 0.1059, 0.1373)
const PANEL2 := Color(0.1098, 0.1490, 0.1922)
const RAISED := Color(0.1098, 0.1490, 0.1922)
const BONE := Color(0.9098, 0.9333, 0.9490)
const INK := Color(0.9098, 0.9333, 0.9490)
const MUTED := Color(0.6235, 0.6902, 0.7451)
const FAINT := Color(0.5098, 0.5882, 0.6510)
const HAIRLINE := Color(0.1804, 0.2392, 0.3020)
const BRASS := Color(0.8510, 0.6431, 0.2549)
const SIGNAL := Color(0.8510, 0.6431, 0.2549)
const SIGNAL_INK := Color(0.0902, 0.0667, 0.0235)
const BLUE := Color(0.3020, 0.6392, 1.0000)
const FRIENDLY := Color(0.3020, 0.6392, 1.0000)
const RED := Color(0.8980, 0.2824, 0.3020)
const HOSTILE := Color(0.8980, 0.2824, 0.3020)
const AMBER := Color(0.9098, 0.7020, 0.2353)
const GREEN := Color(0.2471, 0.7255, 0.4980)
const OLIVE := Color(0.4784, 0.5451, 0.3098)
const MAP_BG := Color(0.0510, 0.1059, 0.1490)
const GRAPHITE := DEEP
const PANEL_SOLID := PANEL
const BRASS_DARK := Color(0.6039, 0.4824, 0.1765)

static func font(path: String) -> Font:
	if ResourceLoader.exists(path):
		return load(path)
	return ThemeDB.fallback_font

static func display_font() -> Font:
	return font("res://assets/fonts/BarlowCondensed-SemiBold.ttf")

static func display_bold_font() -> Font:
	return font("res://assets/fonts/BarlowCondensed-Bold.ttf")

static func text_font() -> Font:
	return font("res://assets/fonts/Barlow-Regular.ttf")

static func text_medium_font() -> Font:
	return font("res://assets/fonts/Barlow-Medium.ttf")

static func mono_font() -> Font:
	return font("res://assets/fonts/IBMPlexMono-Regular.ttf")

static func mono_medium_font() -> Font:
	return font("res://assets/fonts/IBMPlexMono-Medium.ttf")

static func label(text: String, size: int = 16, color: Color = BONE, f: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_font_override("font", f if f else text_font())
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	return l

## Mockup .card h2: 27px/800 condensed uppercase.
static func title(text: String, size: int = 27) -> Label:
	return label(text.to_upper(), size, BONE, display_bold_font())

## Mockup mono telemetry/chips: 11px uppercase.
static func telemetry(text: String, size: int = 11, color: Color = MUTED) -> Label:
	return label(text, size, color, mono_medium_font())

static func muted_label(text: String, size: int = 14) -> Label:
	return label(text, size, MUTED)

static func panel() -> PanelContainer:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(PANEL, 0.94)
	s.border_color = HAIRLINE
	s.set_border_width_all(1)
	s.set_corner_radius_all(0)
	s.set_content_margin_all(18)
	p.add_theme_stylebox_override("panel", s)
	return p

const _WButton := preload("res://scripts/ui/wbutton.gd")

static func button(text: String, primary: bool = false) -> Button:
	return _WButton.new(text, primary)

static func warn_button(text: String) -> Button:
	var b: Button = _WButton.new(text, false)
	b.set("warn", true)
	return b

static func seg_button(text: String) -> Button:
	var b: Button = _WButton.new(text, false)
	b.toggle_mode = true
	return b

static func chip(text: String, color: Color = MUTED) -> PanelContainer:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	if color == BRASS:
		s.bg_color = Color(BRASS, 0.14)
		s.border_color = Color(BRASS, 0.72)
	elif color == RED:
		s.bg_color = Color(RED, 0.08)
		s.border_color = Color(RED, 0.72)
	elif color == GREEN:
		s.bg_color = Color(GREEN, 0.10)
		s.border_color = Color(GREEN, 0.72)
	else:
		s.bg_color = Color(PANEL2, 0.78)
		s.border_color = HAIRLINE
	s.set_border_width_all(1)
	s.content_margin_left = 8
	s.content_margin_right = 8
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", s)
	var text_col := Color(1.0000, 0.6039, 0.6196) if color == RED else color
	p.add_child(telemetry(text.to_upper(), 11, text_col))
	return p

static func chip_on(text: String) -> PanelContainer:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = BRASS
	s.border_color = BRASS
	s.set_border_width_all(1)
	s.content_margin_left = 8
	s.content_margin_right = 8
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", s)
	p.add_child(telemetry(text.to_upper(), 11, SIGNAL_INK))
	return p

static func chip_miss(text: String) -> PanelContainer:
	return chip(text, RED)

static func backdrop(image_path: String = "") -> TextureRect:
	var t := TextureRect.new()
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if image_path != "" and ResourceLoader.exists(image_path):
		t.texture = load(image_path)
	return t

static func dim(alpha: float = 0.55) -> ColorRect:
	var c := ColorRect.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.color = Color(DEEP, alpha)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

static func screen_root() -> MarginContainer:
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 34)
	m.add_theme_constant_override("margin_right", 34)
	m.add_theme_constant_override("margin_top", 34)
	m.add_theme_constant_override("margin_bottom", 34)
	return m

static func vbox(sep: int = 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v

static func hbox(sep: int = 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h

const _DragScroll := preload("res://scripts/ui/drag_scroll.gd")

static func scroll(child: Control) -> ScrollContainer:
	var s: ScrollContainer = _DragScroll.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	s.add_theme_stylebox_override("panel", sb)
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(child)
	return s

## Topmost visible STOP/PASS control at a global position, searching
## the whole tree in draw order (later siblings on top). Used by
## drag_scroll / tech_tree to tell whether a press belongs to them
## or to an overlay above them.
static func topmost_control_at(root: Node, pos: Vector2) -> Control:
	var best: Control = null
	var stack: Array = [root]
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

## The BaseButton a press at pos would activate inside ancestor:
## the topmost control there, or its nearest BaseButton ancestor
## (labels/photos inside card buttons). Null if none.
static func base_button_at(ancestor: Control, pos: Vector2) -> BaseButton:
	var node: Node = topmost_control_at(ancestor.get_tree().root, pos)
	while node != null and node != ancestor.get_parent():
		if node is BaseButton and (node == ancestor or ancestor.is_ancestor_of(node)):
			return node as BaseButton
		if node == ancestor:
			break
		node = node.get_parent()
	return null

static func photo(path: String, min_size: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.custom_minimum_size = min_size
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if path != "" and ResourceLoader.exists(path):
		t.texture = load(path)
	return t

## Subject photo (unit/weapon/attachment/armour/skill): the whole
## subject stays visible — aspect-preserving fit letterboxed on the
## mockup's dark image panel, never cover-cropped (Tyler M0.3: option
## card images lost their top and bottom). Decorative/map imagery
## keeps using photo()/backdrop() cover framing.
static func subject_photo(path: String, min_size: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = min_size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.0510, 0.0784, 0.1059)  # mockup .lo-opt-img #0D141B
	s.border_color = Color(HAIRLINE, 0.86)
	s.set_border_width_all(1)
	s.set_content_margin_all(0)
	p.add_theme_stylebox_override("panel", s)
	var t := TextureRect.new()
	t.name = "SubjectPhoto"
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if path != "" and ResourceLoader.exists(path):
		t.texture = load(path)
	p.add_child(t)
	return p

## Emblem SVG centred in its rect (KEEP_ASPECT_CENTERED, never cropped
## or offset). The M0.1 picker used PRESET_CENTER anchors with zero
## offsets, which put the emblem's top-left corner at the button centre.
static func emblem(path: String, min_size: Vector2 = Vector2.ZERO) -> TextureRect:
	var t := TextureRect.new()
	t.custom_minimum_size = min_size
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if path != "" and ResourceLoader.exists(path):
		t.texture = load(path)
	return t

## Mockup flag composition: colour 1 stripe (flex 1.2), bone centre
## stripe (flex .5), colour 2 stripe (flex 1.2), hairline border.
## The star lives only on the Faction Editor preview (mockup
## #flagPreview), centred in the bone stripe.
static func flag(colors: Array, size: Vector2 = Vector2(44, 28)) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 0)
	h.custom_minimum_size = size
	h.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var stripes: Array = []
	if colors.size() >= 2:
		stripes = [[colors[0], 1.2], ["#E9E6DD", 0.5], [colors[1], 1.2]]
	else:
		for c in colors:
			stripes.append([c, 1.0])
	for spec in stripes:
		var r := ColorRect.new()
		r.color = Color.html(str(spec[0])) if str(spec[0]).begins_with("#") else MUTED
		r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.size_flags_stretch_ratio = float(spec[1])
		r.custom_minimum_size = Vector2(0, size.y)
		h.add_child(r)
	return h

static func wrap_label(text: String, size: int = 14, color: Color = MUTED) -> Label:
	var l := label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

static func photo_frame(path: String, min_size: Vector2,
		caption: String = "", caption_side: String = "") -> PanelContainer:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.0510, 0.0784, 0.1059)
	s.border_color = HAIRLINE
	s.set_border_width_all(1)
	s.set_content_margin_all(0)
	p.add_theme_stylebox_override("panel", s)
	var stack := Control.new()
	stack.clip_contents = true
	stack.custom_minimum_size = min_size
	p.add_child(stack)
	var tex := photo(path, Vector2.ZERO)
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	stack.add_child(tex)
	if caption != "":
		var cap := PanelContainer.new()
		var cs := StyleBoxFlat.new()
		cs.bg_color = Color(DEEP, 0.72)
		cs.set_content_margin_all(10)
		cap.add_theme_stylebox_override("panel", cs)
		cap.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		cap.offset_top = -52
		var row := hbox(10)
		cap.add_child(row)
		var name_l := label(caption.to_upper(), 24, BONE, display_bold_font())
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_l)
		row.add_child(telemetry(caption_side, 10, MUTED))
		stack.add_child(cap)
	return p

static func hairline() -> HSeparator:
	var h := HSeparator.new()
	var s := StyleBoxFlat.new()
	s.bg_color = HAIRLINE
	s.content_margin_top = 1
	s.content_margin_bottom = 0
	h.add_theme_stylebox_override("separator", s)
	return h

static func line_edit(text: String = "") -> LineEdit:
	var e := LineEdit.new()
	e.text = text
	e.custom_minimum_size = Vector2(0, 42)
	e.add_theme_font_override("font", text_font())
	e.add_theme_font_size_override("font_size", 16)
	var s := StyleBoxFlat.new()
	s.bg_color = Color(DEEP, 0.72)
	s.border_color = HAIRLINE
	s.set_border_width_all(1)
	s.set_corner_radius_all(0)
	s.content_margin_left = 11
	s.content_margin_right = 11
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	e.add_theme_stylebox_override("normal", s)
	var focus := s.duplicate()
	focus.border_color = BRASS
	e.add_theme_stylebox_override("focus", focus)
	e.add_theme_color_override("font_color", BONE)
	e.add_theme_color_override("caret_color", BRASS)
	return e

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

## Tyler M2.3 text-size setting: multiplier applied to every UI
## label/button/line-edit font size. Set from Store.settings on
## load and from the Settings screen; screens rebuild on change.
static var text_scale := 1.0

static func scaled(size: int) -> int:
	return maxi(8, int(round(float(size) * text_scale)))

## Vertical shift needed so a focused field clears the Android
## on-screen keyboard (Tyler M2.3). Pure layout math, headless-
## testable; main.gd feeds it the real keyboard height.
static func keyboard_shift(field_bottom: float, viewport_height: float,
		keyboard_height: float) -> float:
	if keyboard_height <= 0.0:
		return 0.0
	var visible_bottom := viewport_height - keyboard_height - 12.0
	return clampf(field_bottom - visible_bottom, 0.0, keyboard_height)

## Make every descendant mouse-transparent so a card button owns
## its whole rect (Tyler M2.3 catalog dead zones).
static func make_mouse_transparent(root: Control) -> void:
	for n in root.find_children("*", "Control", true, false):
		if not n is BaseButton:
			(n as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE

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
	l.add_theme_font_size_override("font_size", scaled(size))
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

## Cancel buttons carry a red border everywhere (Tyler M2.3).
static func cancel_button(text: String = "Cancel") -> Button:
	var b: Button = _WButton.new(text, false)
	b.set("cancel", true)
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

## Panel whose height tracks its width at the subject photos' native
## 3:2 aspect (all 122 photos are 1200×800). Fluid boxes (min width
## 0) derive height from the width the layout gives them, so a
## cover-filled image crops only a sliver (Tyler M0.4: images should
## fill their boxes, boxes shaped to minimise cropping — replacing
## M0.3's letterbox). AspectRatioContainer can't do this in a VBox
## (its height collapses to 0), so height is driven via
## custom_minimum_size on resize.
class AspectPanel:
	extends PanelContainer
	var fluid := false
	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED and fluid and size.x > 0.0:
			var h := size.x / 1.5
			if absf(custom_minimum_size.y - h) > 0.5:
				custom_minimum_size.y = h

static func photo(path: String, min_size: Vector2) -> TextureRect:
	var t := TextureRect.new()
	t.custom_minimum_size = min_size
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if path != "" and ResourceLoader.exists(path):
		t.texture = load(path)
	return t

## Subject photo (unit/weapon/attachment/armour/skill): fills its
## box edge-to-edge (cover), and the box is shaped to the photos'
## native 3:2 aspect so cropping is minimal (Tyler M0.4). Pass
## min_size.x = 0 for a fluid-width box whose height derives from
## its laid-out width; fixed boxes must themselves be ~3:2.
## Decorative/map imagery keeps using photo()/backdrop().
static func subject_photo(path: String, min_size: Vector2) -> PanelContainer:
	var p := AspectPanel.new()
	p.fluid = min_size.x <= 0.0
	p.custom_minimum_size = min_size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if p.fluid:
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	else:
		p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.0510, 0.0784, 0.1059)  # mockup .lo-opt-img #0D141B
	s.border_color = Color(HAIRLINE, 0.86)
	s.set_border_width_all(1)
	s.set_content_margin_all(1)
	p.add_theme_stylebox_override("panel", s)
	var t := TextureRect.new()
	t.name = "SubjectPhoto"
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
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
const FLAG_SYMBOLS := ["star", "chevrons", "wings", "shield",
	"spearhead", "anchor", "gear", "flame", "falcon", "compass",
	"mountain", "eye"]

static func flag(colors: Array, size: Vector2 = Vector2(44, 28),
		symbol: String = "star") -> Control:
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
	for i in stripes.size():
		var spec: Array = stripes[i]
		var r := ColorRect.new()
		r.color = Color.html(str(spec[0])) if str(spec[0]).begins_with("#") else MUTED
		r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		r.size_flags_stretch_ratio = float(spec[1])
		r.custom_minimum_size = Vector2(0, size.y)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(r)
		if i == 1 and stripes.size() == 3:
			r.add_child(flag_symbol(symbol, size.y))
	return h

## Flag centre symbol (Tyler M2.3: changeable; star default).
## Star is a glyph; others reuse the drawn squad emblems, tinted
## dark so they read on the bone centre stripe.
static func flag_symbol(symbol: String, height: float) -> Control:
	if symbol == "" or symbol == "star":
		var star := label("★", maxi(10, int(height * 0.62)), SIGNAL_INK,
			display_bold_font())
		star.name = "FlagSymbol"
		star.set_anchors_preset(Control.PRESET_FULL_RECT)
		star.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		star.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return star
	var tex := emblem("res://assets/emblems/%s.svg" % symbol)
	tex.name = "FlagSymbol"
	tex.modulate = Color(0.25, 0.22, 0.18)
	tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	var pad := height * 0.16
	tex.offset_left = pad
	tex.offset_right = -pad
	tex.offset_top = pad
	tex.offset_bottom = -pad
	return tex

static func wrap_label(text: String, size: int = 14, color: Color = MUTED) -> Label:
	var l := label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

## Captioned subject photo frame: same fill-the-box, 3:2-shaped-box
## rule as subject_photo (fluid when min_size.x = 0).
static func photo_frame(path: String, min_size: Vector2,
		caption: String = "", caption_side: String = "") -> PanelContainer:
	var p := AspectPanel.new()
	p.fluid = min_size.x <= 0.0
	p.custom_minimum_size = min_size
	if p.fluid:
		p.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	else:
		p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		p.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.0510, 0.0784, 0.1059)
	s.border_color = HAIRLINE
	s.set_border_width_all(1)
	s.set_content_margin_all(1)
	p.add_theme_stylebox_override("panel", s)
	var stack := Control.new()
	stack.clip_contents = true
	stack.custom_minimum_size = Vector2.ZERO if p.fluid else min_size
	p.add_child(stack)
	var tex := photo(path, Vector2.ZERO)
	tex.name = "SubjectPhoto"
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
	# Clear (x) button: pre-filled text must be deletable in one tap
	# (Tyler M0.4, Android). Touch reaches it as native emulated
	# mouse (M0.6); virtual keyboard explicitly enabled so Android
	# shows it on focus.
	e.clear_button_enabled = true
	e.virtual_keyboard_enabled = true
	e.custom_minimum_size = Vector2(0, maxf(42.0, 42.0 * text_scale))
	e.add_theme_font_override("font", text_font())
	e.add_theme_font_size_override("font_size", scaled(16))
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

## Situation Room theme for the colour picker popup (Tyler M0.4:
## default Godot picker was jarring and near-fullscreen). Graphite
## panel, hairline border, brass accents, Barlow type; the picker
## itself is configured compact in faction_editor (SV square + hue
## bar + hex only — no alpha/intensity/RGB sliders or swatches).
static func color_picker_theme() -> Theme:
	var th := Theme.new()
	th.default_font = text_font()
	th.default_font_size = scaled(15)
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(PANEL, 0.98)
	panel.border_color = HAIRLINE
	panel.set_border_width_all(1)
	panel.border_width_top = 3
	panel.border_color = HAIRLINE
	panel.set_corner_radius_all(0)
	panel.set_content_margin_all(12)
	th.set_stylebox("panel", "PopupPanel", panel)
	th.set_stylebox("background", "ColorPicker", panel)
	th.set_color("font_color", "Label", BONE)
	th.set_color("font_color", "Button", BONE)
	th.set_color("font_hover_color", "Button", BONE)
	th.set_color("font_pressed_color", "Button", SIGNAL_INK)
	th.set_color("font_focus_color", "Button", BONE)
	for state in ["normal", "hover", "pressed", "focus"]:
		var bs := StyleBoxFlat.new()
		bs.bg_color = BRASS if state == "pressed" else Color(PANEL2, 0.9)
		bs.border_color = BRASS if state in ["hover", "focus"] else HAIRLINE
		bs.set_border_width_all(1)
		bs.set_corner_radius_all(0)
		bs.content_margin_left = 10
		bs.content_margin_right = 10
		bs.content_margin_top = 6
		bs.content_margin_bottom = 6
		th.set_stylebox(state, "Button", bs)
	var edit := StyleBoxFlat.new()
	edit.bg_color = Color(DEEP, 0.85)
	edit.border_color = HAIRLINE
	edit.set_border_width_all(1)
	edit.set_corner_radius_all(0)
	edit.content_margin_left = 8
	edit.content_margin_right = 8
	edit.content_margin_top = 5
	edit.content_margin_bottom = 5
	th.set_stylebox("normal", "LineEdit", edit)
	var edit_focus := edit.duplicate()
	edit_focus.border_color = BRASS
	th.set_stylebox("focus", "LineEdit", edit_focus)
	th.set_color("font_color", "LineEdit", BONE)
	th.set_color("caret_color", "LineEdit", BRASS)
	th.set_color("font_color", "SpinBox", BONE)
	return th

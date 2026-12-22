class_name UiKit
## 모든 화면이 함께 쓰는 글꼴, 색, 부품. 색은 로고(검정, 금색)와 모닥불에서 가져왔다.

const MEDIUM := preload("res://assets/fonts/Pretendard-Medium.otf")
const BOLD := preload("res://assets/fonts/Pretendard-Bold.otf")
const BLACK := preload("res://assets/fonts/Pretendard-Black.otf")

const NIGHT := Color("0e0b09")
const COAL := Color("251d18")
const ASH := Color("40332a")
const CREAM := Color("f6efdc")
const MUTED := Color("c2b49a")
const GOLD := Color("efd875")
const EMBER := Color("f0843c")
const HP := Color("e2533a")
const MP := Color("6fa3c7")

const SLANT := 0.14 ## 로고의 기운 면과 맞춘 버튼 기울기

static var _theme: Theme


static func box(fill: Color, radius := 10, slant := 0.0, line := Color.TRANSPARENT, width := 0) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = fill
	b.border_color = line
	b.set_border_width_all(width)
	b.set_corner_radius_all(radius)
	b.skew = Vector2(slant, 0)
	b.anti_aliasing_size = 0.6
	return b


static func _pad(b: StyleBoxFlat, x: float, y: float) -> StyleBoxFlat:
	b.content_margin_left = x
	b.content_margin_right = x
	b.content_margin_top = y
	b.content_margin_bottom = y
	return b


static func theme() -> Theme:
	if _theme:
		return _theme
	var t := Theme.new()
	t.default_font = MEDIUM
	t.default_font_size = 20
	t.set_color("font_color", "Label", CREAM)
	t.set_stylebox("panel", "PanelContainer", _pad(box(COAL, 18), 36, 30))
	t.set_font("font", "Button", BOLD)
	t.set_font_size("font_size", "Button", 22)
	_button_styles(t, "Button", ASH, Color("5a4738"), CREAM)
	t.set_type_variation("PrimaryButton", "Button")
	_button_styles(t, "PrimaryButton", GOLD, Color("fbeaa0"), NIGHT)
	t.set_constant("separation", "HSeparator", 14)
	var line := StyleBoxLine.new()
	line.color = Color(MUTED, 0.25)
	line.thickness = 2
	t.set_stylebox("separator", "HSeparator", line)
	var grabber := box(Color(MUTED, 0.5), 4)
	for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
		t.set_stylebox(state, "VScrollBar", grabber)
	t.set_stylebox("scroll", "VScrollBar", _pad(box(Color(NIGHT, 0.5), 4), 4, 0))
	t.set_stylebox("panel", "TooltipPanel", _pad(box(CREAM, 8), 14, 6))
	t.set_color("font_color", "TooltipLabel", NIGHT)
	t.set_font("font", "TooltipLabel", BOLD)
	t.set_font_size("font_size", "TooltipLabel", 18)
	_theme = t
	return t


static func _button_styles(t: Theme, type: String, fill: Color, hover: Color, text: Color) -> void:
	t.set_stylebox("normal", type, _pad(box(fill, 10, SLANT), 26, 12))
	t.set_stylebox("hover", type, _pad(box(hover, 10, SLANT), 26, 12))
	t.set_stylebox("pressed", type, _pad(box(EMBER, 10, SLANT), 26, 12))
	t.set_stylebox("disabled", type, _pad(box(Color(ASH, 0.45), 10, SLANT), 26, 12))
	var focus := box(Color.TRANSPARENT, 13, SLANT, EMBER, 3)
	focus.draw_center = false
	focus.set_expand_margin_all(5)
	t.set_stylebox("focus", type, focus)
	for state in ["font_color", "font_hover_color", "font_focus_color", "icon_normal_color", "icon_hover_color", "icon_focus_color"]:
		t.set_color(state, type, text)
	for state in ["font_pressed_color", "font_hover_pressed_color", "icon_pressed_color"]:
		t.set_color(state, type, NIGHT)
	t.set_color("font_disabled_color", type, Color(MUTED, 0.45))
	t.set_constant("icon_max_width", type, 24)
	t.set_constant("h_separation", type, 10)


## 화면 전체를 덮는 판으로 만든다. dim이 0보다 크면 뒤를 어둡게 한다.
static func cover(c: Control, dim := 0.0) -> void:
	c.theme = theme()
	c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if dim > 0.0:
		var shade := ColorRect.new()
		shade.color = Color(NIGHT, dim)
		shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		c.add_child(shade)


static func centered(parent: Control, gap := 24) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(center)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	center.add_child(v)
	return v


static func row(gap := 16, children: Array = []) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", gap)
	for c: Control in children:
		h.add_child(c)
	return h


static func label(text: String, size := 20, color := CREAM, font: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if font:
		l.add_theme_font_override("font", font)
	return l


static func title(text: String, size := 44, color := CREAM) -> Label:
	var l := label(text, size, color, BLACK)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


## 게임 화면 위에 바로 올라가는 글자는 외곽선을 둘러 배경과 구분한다.
static func outlined(l: Label, width := 8) -> Label:
	l.add_theme_color_override("font_outline_color", NIGHT)
	l.add_theme_constant_override("outline_size", width)
	return l


static func button(text: String, action: Callable, width := 0, primary := false) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 56)
	if primary:
		b.theme_type_variation = "PrimaryButton"
	if action.is_valid():
		b.pressed.connect(action)
	return b


## 키 이름표. 어떤 키를 누르면 되는지 버튼 옆에 붙인다.
static func keycap(text: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.add_theme_stylebox_override("panel", _pad(box(CREAM, 6), 9, 1))
	var l := label(text, 16, NIGHT, BLACK)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size.x = 12
	p.add_child(l)
	return p


static func icon(texture: Texture2D, size: float, color := Color.WHITE) -> TextureRect:
	var t := TextureRect.new()
	t.texture = texture
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(size, size)
	t.modulate = color
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


static func clock(seconds: int) -> String:
	return "%02d:%02d" % [int(seconds / 60.0), seconds % 60]

class_name UiKit
## 모든 화면이 함께 쓰는 글꼴, 색, 부품. 색은 로고(검정, 금색)와 모닥불에서 가져왔다.
## 화면 부품은 모두 도트로 그린다. 도트 한 칸은 PX 크기로, 게임 속 도트와 같다.

## 굵은 고딕(Gothic A1)을 도트로 바꾼 글꼴
const LOCK := preload("res://assets/ui/lock.png")
const YAME_DICE := preload("res://assets/ui/yame_dice.png")
const REGULAR := preload("res://assets/fonts/YameHeadlineDot12.ttf") ## 본문. 12의 배수 크기에서 선명
const ITALIC := preload("res://assets/fonts/YameHeadlineDot12Italic.ttf") ## REGULAR를 도트 한 칸씩 민 기울임
const BOLD := preload("res://assets/fonts/YameHeadlineDot16.ttf") ## 제목, 버튼. 16의 배수 크기에서 선명

const PX := 3

const NIGHT := Color("0e0b09")
const COAL := Color("251d18")
const ASH := Color("40332a")
const CREAM := Color("f6efdc")
const MUTED := Color("c2b49a")
const GOLD := Color("efd875")
const EMBER := Color("f0843c")
const HP := Color("e2533a")
const MP := Color("6fa3c7")
## 낡은 종이 위에 쓰는 색
const INK := Color("3b2616")
const FADED := Color("7a5a3a")
const PAPER_SLOT := Color("c09c64")

static var _theme: Theme
static var _textures := {}


## 도트 상자. 모서리는 한 칸씩 깎고, 아래를 어둡게 해서 두께를 준다.
## raised가 false면 눌린 모양, fill이 투명하면 테두리만 그린다.
static func box(fill: Color, line := NIGHT, raised := true, pad := Vector2(12, 9), px := PX) -> StyleBoxTexture:
	var b := StyleBoxTexture.new()
	b.texture = _box_texture(fill, line, raised, px)
	b.set_texture_margin_all(5 * px)
	b.content_margin_left = pad.x
	b.content_margin_right = pad.x
	b.content_margin_top = pad.y + (0 if raised else px)
	b.content_margin_bottom = pad.y + (px if raised else 0)
	return b


static func _box_texture(fill: Color, line: Color, raised: bool, px: int) -> ImageTexture:
	var key := "%s %s %s %d" % [fill.to_html(), line.to_html(), raised, px]
	if _textures.has(key):
		return _textures[key]
	const N := 13
	var image := Image.create_empty(N, N, false, Image.FORMAT_RGBA8)
	for y in N:
		for x in N:
			var dx := mini(x, N - 1 - x)
			var dy := mini(y, N - 1 - y)
			var color := fill
			if dx + dy < 2:
				color = Color.TRANSPARENT
			elif dx == 0 or dy == 0 or dx + dy == 2:
				color = line
			elif fill.a > 0.0 and raised:
				if y == N - 2:
					color = fill.darkened(0.3)
			elif fill.a > 0.0 and y == 1:
				color = fill.darkened(0.3)
			if color.a > 0.0 and color != line:
				color.a = fill.a
			image.set_pixel(x, y, color)
	image.resize(N * px, N * px, Image.INTERPOLATE_NEAREST)
	_textures[key] = ImageTexture.create_from_image(image)
	return _textures[key]


## 도트 그림을 정수 배로 키운 텍스처
static func scaled(texture: Texture2D, times: int) -> ImageTexture:
	var key := "%s x%d" % [texture.resource_path if texture.resource_path else str(texture.get_instance_id()), times]
	if not _textures.has(key):
		var image := texture.get_image()
		image.resize(image.get_width() * times, image.get_height() * times, Image.INTERPOLATE_NEAREST)
		_textures[key] = ImageTexture.create_from_image(image)
	return _textures[key]


static func theme() -> Theme:
	if _theme:
		return _theme
	var t := Theme.new()
	t.default_font = REGULAR
	t.default_font_size = 24
	t.set_color("font_color", "Label", CREAM)
	t.set_stylebox("panel", "PanelContainer", panel_box())
	t.set_font("font", "Button", BOLD)
	t.set_font_size("font_size", "Button", 32)
	_button_styles(t, "Button", ASH, Color("5a4738"), CREAM)
	t.set_type_variation("PrimaryButton", "Button")
	_button_styles(t, "PrimaryButton", GOLD, Color("fbeaa0"), NIGHT)
	for small: Array in [["SmallButton", ASH, Color("5a4738"), CREAM], ["SmallPrimaryButton", GOLD, Color("fbeaa0"), NIGHT]]:
		t.set_type_variation(small[0], "Button")
		_button_styles(t, small[0], small[1], small[2], small[3], Vector2(7, 5), 2)
	t.set_type_variation("PaperButton", "Button")
	_button_styles(t, "PaperButton", FADED, INK, CREAM, Vector2(7, 5), 2)
	t.set_color("font_disabled_color", "PaperButton", FADED)
	t.set_stylebox("disabled", "PaperButton", box(PAPER_SLOT, FADED, false, Vector2(7, 5), 2))
	t.set_font_size("font_size", "LineEdit", 24)
	t.set_color("font_color", "LineEdit", CREAM)
	t.set_color("font_placeholder_color", "LineEdit", Color("7d6f5f"))
	t.set_color("caret_color", "LineEdit", GOLD)
	t.set_constant("caret_width", "LineEdit", PX)
	t.set_stylebox("normal", "LineEdit", box(NIGHT, Color("6b5443"), false, Vector2(12, 6)))
	t.set_stylebox("focus", "LineEdit", box(Color.TRANSPARENT, GOLD, false, Vector2(12, 6)))
	t.set_constant("separation", "HSeparator", 15)
	var line := StyleBoxLine.new()
	line.color = ASH
	line.thickness = PX
	t.set_stylebox("separator", "HSeparator", line)
	for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
		t.set_stylebox(state, "VScrollBar", box(MUTED, NIGHT, true, Vector2(6, 6), 2))
	t.set_stylebox("scroll", "VScrollBar", box(NIGHT, NIGHT, false, Vector2(7, 0), 2))
	t.set_stylebox("panel", "TooltipPanel", box(CREAM, NIGHT, true, Vector2(12, 6), 2))
	t.set_color("font_color", "TooltipLabel", NIGHT)
	t.set_font("font", "TooltipLabel", REGULAR)
	t.set_font_size("font_size", "TooltipLabel", 24)
	_theme = t
	return t


static func panel_box(line := Color("6b5443")) -> StyleBoxTexture:
	return box(COAL, line, true, Vector2(36, 30))


static func _button_styles(t: Theme, type: String, fill: Color, hover: Color, text: Color, pad := Vector2(24, 12), px := PX) -> void:
	t.set_stylebox("normal", type, box(fill, NIGHT, true, pad, px))
	t.set_stylebox("hover", type, box(hover, NIGHT, true, pad, px))
	t.set_stylebox("pressed", type, box(EMBER, NIGHT, false, pad, px))
	t.set_stylebox("disabled", type, box(Color("1c1613"), Color("2c231d"), false, pad, px))
	t.set_stylebox("focus", type, box(hover, NIGHT, true, pad, px))
	for state in ["font_color", "font_hover_color", "font_focus_color", "icon_normal_color", "icon_hover_color", "icon_focus_color"]:
		t.set_color(state, type, text)
	for state in ["font_pressed_color", "font_hover_pressed_color", "icon_pressed_color"]:
		t.set_color(state, type, NIGHT)
	t.set_color("font_disabled_color", type, Color("7d6f5f"))
	t.set_constant("h_separation", type, 6)


## 화면 전체를 덮는 판으로 만든다. dim이 0보다 크면 뒤를 어둡게 한다.
static func cover(c: Control, dim := 0.0) -> void:
	c.theme = theme()
	c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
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


## 도트 글꼴은 정해진 배수에서만 또렷하므로 크기를 맞춰 준다. font를 비우면 본문 글꼴을 쓴다.
static func label(text: String, size := 24, color := CREAM, font: Font = REGULAR) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", snap(size, font))
	l.add_theme_font_override("font", font)
	l.add_theme_color_override("font_color", color)
	return l


static func snap(size: int, font: Font) -> int:
	var unit := 16 if font == BOLD else 12
	return maxi(roundi(size / float(unit)), 2) * unit


static func title(text: String, size := 48, color := CREAM) -> Label:
	var l := label(text, size, color, BOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


## 게임 화면 위에 바로 올라가는 글자는 외곽선을 둘러 배경과 구분한다.
static func outlined(l: Label) -> Label:
	l.add_theme_color_override("font_outline_color", NIGHT)
	l.add_theme_constant_override("outline_size", 12 if l.get_theme_font_size("font_size") >= 36 else 8)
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
## YAME DICE를 하나 쓰는 버튼. 하나도 없으면 누를 수 없다.
static func dice_button(text: String, action: Callable) -> Button:
	var b := button(text, action)
	b.icon = YAME_DICE
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.focus_mode = Control.FOCUS_NONE
	b.set_meta("text", text)
	count_dice(b)
	return b


## 버튼에 적힌, 남은 YAME DICE의 수를 고쳐 적는다.
static func count_dice(b: Button) -> void:
	b.text = "%s  (남은 YAME DICE %d개)" % [b.get_meta("text"), SaveData.yame_dice]
	b.disabled = SaveData.yame_dice <= 0


static func paper_button(text: String, action: Callable, min_size: Vector2) -> Button:
	var b := button(text, action)
	b.theme_type_variation = "PaperButton"
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = min_size
	b.add_theme_font_override("font", REGULAR)
	b.add_theme_font_size_override("font_size", 24)
	return b


## 아이템 칸의 배경. 고른 칸처럼 테두리 색을 바꾸면 굵게 그린다.
static func style_cell(b: Button, fill: Color, line := INK) -> void:
	var px := 2 if line == INK else 4
	for state in ["normal", "pressed", "disabled"]:
		b.add_theme_stylebox_override(state, box(fill, line, false, Vector2.ZERO, px))
	b.add_theme_stylebox_override("hover", box(fill.lightened(0.12), line, false, Vector2.ZERO, px))


## 아이템 칸의 오른쪽 위에 강화한 횟수를 "+3"으로 적는다. 강화하지 않았으면 지운다.
static func enhance_mark(b: Button, item: Dictionary) -> void:
	var count := Items.enhance_count(item)
	var mark: Label = b.get_node_or_null("Enhances")
	if mark == null:
		if count == 0:
			return
		mark = label("", 24, GOLD)
		mark.name = "Enhances"
		mark.add_theme_color_override("font_outline_color", NIGHT)
		mark.add_theme_constant_override("outline_size", 6)
		mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		mark.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mark.offset_right = -4
		b.add_child(mark)
	mark.visible = count > 0
	mark.text = "+%d" % count


## 잠근 아이템의 칸 왼쪽 아래에 작은 자물쇠를 놓는다. 풀었으면 지운다.
static func lock_mark(b: Button, item: Dictionary) -> void:
	var mark: Control = b.get_node_or_null("Lock")
	if mark == null:
		if not Items.is_locked(item):
			return
		mark = Control.new()
		mark.name = "Lock"
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mark.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		for part: Array in [[Vector2(2, 0), NIGHT], [Vector2(-2, 0), NIGHT], [Vector2(0, 2), NIGHT], [Vector2(0, -2), NIGHT], [Vector2.ZERO, GOLD]]:
			var lock := icon(LOCK, 2, part[1])
			lock.position = Vector2(5, -27) + part[0]
			mark.add_child(lock)
		b.add_child(mark)
	mark.visible = Items.is_locked(item)


## 칸 한가운데에 그림을 놓는다.
static func cell_icon(b: Button, texture: Texture2D, color := Color.WHITE, times := PX) -> TextureRect:
	var t := icon(texture, times, color)
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(t)
	return t


static func keycap(text: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.add_theme_stylebox_override("panel", box(CREAM, NIGHT, true, Vector2(7, 1), 2))
	var l := label(text, 20, NIGHT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size.x = 12
	p.add_child(l)
	return p


## 조작의 지금 키를 적은 이름표. 키를 바꾸면 따라 바뀐다.
static func action_cap(action: String) -> PanelContainer:
	var cap := keycap(SaveData.key_name(action))
	var words := cap.get_child(0)
	words.set_meta("action", action)
	words.add_to_group(SaveData.KEYCAPS)
	return cap


## 낡은 종이 한 장. 그림 크기(3배) 그대로 쓴다.
static func paper(texture: Texture2D, pad: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	var b := StyleBoxTexture.new()
	b.texture = scaled(texture, PX)
	b.content_margin_left = pad.x
	b.content_margin_right = pad.x
	b.content_margin_top = pad.y
	b.content_margin_bottom = pad.y
	p.add_theme_stylebox_override("panel", b)
	p.custom_minimum_size = texture.get_size() * PX
	return p


static func icon(texture: Texture2D, times := PX, color := Color.WHITE) -> TextureRect:
	var t := TextureRect.new()
	t.texture = scaled(texture, times)
	t.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	t.modulate = color
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


static func clock(seconds: int) -> String:
	return "%02d:%02d" % [int(seconds / 60.0), seconds % 60]


## 글을 width에 맞춰 띄어쓰기에서만 줄을 바꾼다. 엔진의 자동 줄바꿈은 한글 낱말을 가운데에서 자른다.
static func wrap(text: String, width: float, size := 24, font: Font = REGULAR) -> String:
	var lines: PackedStringArray = []
	for paragraph in text.split("\n"):
		var line := ""
		for word in paragraph.split(" "):
			var longer := word if line.is_empty() else line + " " + word
			if not line.is_empty() and font.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
				lines.append(line)
				line = word
			else:
				line = longer
		lines.append(line)
	return "\n".join(lines)

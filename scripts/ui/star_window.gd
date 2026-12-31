class_name StarWindow
extends Control
## TABLE에서 별을 누르면 뜨는 설명 창. 여기서 [ 새기기 ]를 눌러야 별이 새겨진다.
## 테두리와 별빛은 별 주인의 상징 색이고, 오너먼트가 함께 나온다. 스킬 별은 오너먼트 자리에 스킬 카드가 나온다.

signal engraved ## [ 새기기 ]를 눌렀다.
signal used ## 이미 새긴 스킬의 [ 사용하기 ]를 눌렀다.
signal closed

const PX := float(UiKit.PX)
const FILL := Color("10143a")
const SOFT := Color("aab1e0")
const LINE := 32.0
const PAD := 32.0
const CARD_PAD := 310.0 ## 스킬 카드가 있을 때 글이 시작하는 자리
const CREST := 102.0
const BUTTON := 48.0
const CLOSE_WIDTH := 138.0
const LONG := 9 ## 설명이 이보다 여러 줄이면 창을 넓힌다.
const WIDEST := 1232.0
const WIDEN := 160.0 ## 창이 화면보다 높아질 때마다 넓히는 폭
const TAG := 42.0 ## 즐겨찾기와 목표 버튼의 높이
const ROOM := Rect2(24, 92, 1232, 612) ## 창이 놓일 수 있는 화면 범위
## 모서리마다 놓는 장식의 조각들
const CORNER := [Rect2(9, 9, 24, 3), Rect2(9, 9, 3, 24), Rect2(15, 15, 9, 3), Rect2(15, 15, 3, 9), Rect2(39, 9, 3, 3), Rect2(9, 39, 3, 3), Rect2(-3, -3, 9, 9)]

var colors: Array ## 상징 색
var panel := Rect2() ## 창이 놓인 자리
var _crests: Texture2D = load(Crests.SHEET)
var _person := -1
var _has_card := false
var _split := 0.0 ## 이름과 설명을 나누는 줄의 높이
var _time := 0.0


## status는 지금 별의 상태나 새길 수 없는 까닭, action은 버튼의 글, 빈 글이면 [ 닫기 ]만 둔다. tags는 그 위의 작은 버튼들 [글, 켜져 있는지, 색, 할 일]
func _init(player: Player, star: Dictionary, on_right: bool, status: String, action: String, is_ready: bool, is_engraved: bool, tags := []) -> void:
	theme = UiKit.theme()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_person = Crests.of(star)
	colors = Crests.colors(_person)
	_has_card = star.has("space") or star.has("skill") or star.has("summon")
	var left := CARD_PAD if _has_card else PAD
	var width := 760.0 if _has_card else 600.0
	var full := SaveData.key_text(Techs.describe(star))
	if star.id == "yj_stomach" and not player.yongin.traits.is_empty():
		full += "\n얻은 특성: " + SaveData.key_text(", ".join(player.yongin.trait_names()))
	if _rows(full, width - left - PAD) > LONG:
		width += 260.0
	var beside := left if _has_card else PAD + (CREST + 8.0 if _person >= 0 else 0.0)
	var tag_room := TAG + 12.0 if not tags.is_empty() else 0.0
	var text := ""
	var title := ""
	var note := ""
	var head := 0.0
	var body := 0.0
	var height := INF
	width -= WIDEN
	while height > ROOM.size.y and width < WIDEST: # 다 들어갈 때까지 넓힌다.
		width = minf(width + WIDEN, WIDEST)
		text = UiKit.wrap(full, width - left - PAD)
		title = UiKit.wrap(star.name.right(-4) if star.name.begins_with("[") else star.name, width - beside - PAD, 32, UiKit.BOLD)
		head = maxf(0.0 if _has_card else CREST + 10.0 if _person >= 0 else 70.0, 46.0 + (title.count("\n") + 1) * 38.0 + 30.0)
		body = 28.0 + head + 24.0 + ((text.count("\n") + 1) * LINE if text != "" else 0.0) + 12.0
		if _has_card:
			body = maxf(body, 26.0 + SkillCard.SIZE.y + 14.0)
		note = UiKit.wrap(status, width - PAD * 2.0)
		height = body + ((note.count("\n") + 1) * LINE if note != "" else 0.0) + 12.0 + tag_room + BUTTON + 26.0
	var top := minf(maxf(ROOM.get_center().y - height / 2.0, ROOM.position.y), ROOM.end.y - height)
	panel = Rect2(ROOM.end.x - width if on_right else ROOM.position.x, roundf(top), width, height)

	if _has_card:
		var card := SkillCard.new(player, star, true)
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_put(card, Rect2(Vector2(26, 26), SkillCard.SIZE))
	_write(Crests.LIST[_person].name if _person >= 0 else "함께 쓰는 별", Vector2(beside, 24), 24, Crests.readable(colors[0]))
	_write(title, Vector2(beside, 54), 32, Color.WHITE)
	if star.id == "mat_bro":
		get_child(-1).add_child(StruckName.new())
	var kind := "패시브"
	if _has_card:
		kind = SaveData.key_name("attack" if star.has("space") else star.get("key", Techs.key_of(star.get("skill", "")))).to_upper() + " 스킬"
	_write(kind + (", 각인됨" if is_engraved else ""), Vector2(beside, 58 + (title.count("\n") + 1) * 38), 24, SOFT)
	_split = 28.0 + head + 4.0
	_write(text, Vector2(left, _split + 16.0), 24, UiKit.CREAM)
	_write(note, Vector2(PAD, body), 24, SOFT)

	var row := height - BUTTON - 26.0
	var tag_left := PAD
	for tag: Array in tags:
		var b := _tag(tag[0], tag[1], tag[2], tag[3])
		var wide := b.get_theme_font("font").get_string_size(tag[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 28.0
		_put(b, Rect2(tag_left, row - TAG - 12.0, wide, TAG))
		tag_left += wide + 10.0
	if action != "":
		var go := _button(action, (used if is_engraved else engraved).emit, true)
		go.disabled = not is_ready
		if star.has("cost") and not is_engraved:
			# 글과 운명점의 수 사이에 운명점 그림을 놓는다.
			var words := action.rsplit(" ", true, 1)
			go.text = ""
			var color := UiKit.NIGHT if is_ready else Color("8d94c8")
			var line := UiKit.row(10, [UiKit.label(words[0], 32, color, UiKit.BOLD), UiKit.icon(TableScreen.FATE, 1, Color.WHITE if is_ready else Color(0.6, 0.6, 0.7)), UiKit.label(words[1], 32, color, UiKit.BOLD)])
			line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			go.add_child(line)
			for part: Control in [line] + line.get_children():
				part.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_put(go, Rect2(PAD, row, width - PAD * 2.0 - CLOSE_WIDTH - 12.0, BUTTON))
	_put(_button("닫기", closed.emit), Rect2(width - PAD - CLOSE_WIDTH, row, CLOSE_WIDTH, BUTTON))


static func _rows(text: String, width: float) -> int:
	return UiKit.wrap(text, width).count("\n") + 1


func _write(text: String, at: Vector2, font_size: int, color: Color) -> void:
	var l := UiKit.label(text, font_size, color, UiKit.BOLD if font_size == 32 else UiKit.REGULAR)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# 줄 사이를 고르게 맞춘다.
	var font := l.get_theme_font("font")
	l.add_theme_constant_override("line_spacing", int((38.0 if font_size == 32 else LINE) - font.get_height(font_size)))
	l.position = panel.position + at
	add_child(l)


func _button(text: String, action: Callable, is_main := false) -> Button:
	var b := UiKit.button(text, action)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", UiKit.BOLD)
	b.add_theme_font_size_override("font_size", 32)
	var pad := Vector2(8, 2)
	b.add_theme_stylebox_override("normal", UiKit.box(UiKit.GOLD if is_main else Color("1c2150"), Color("fbeaa0") if is_main else Color("4a5190"), false, pad))
	b.add_theme_stylebox_override("hover", UiKit.box(Color("fbeaa0") if is_main else Color("41327d"), Color.WHITE if is_main else TableScreen.LIGHT, false, pad))
	b.add_theme_stylebox_override("pressed", UiKit.box(UiKit.EMBER, UiKit.NIGHT, false, pad))
	b.add_theme_stylebox_override("disabled", UiKit.box(Color("2a2f58"), Color("4a5190"), false, pad))
	for state in ["font_color", "font_hover_color"]:
		b.add_theme_color_override(state, UiKit.NIGHT if is_main else TableScreen.LIGHT)
	b.add_theme_color_override("font_disabled_color", Color("8d94c8"))
	return b


func _tag(text: String, is_on: bool, color: Color, action: Callable) -> Button:
	var b := UiKit.button(text, action)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", UiKit.REGULAR)
	b.add_theme_font_size_override("font_size", 24)
	b.add_theme_color_override("font_color", color if is_on else TableScreen.LIGHT)
	b.add_theme_color_override("font_hover_color", color)
	b.add_theme_stylebox_override("normal", UiKit.box(Color("41327d") if is_on else Color("1c2150"), color if is_on else Color("4a5190"), false, Vector2(8, 2), 2))
	for state in ["hover", "pressed"]:
		b.add_theme_stylebox_override(state, UiKit.box(Color("41327d"), color, false, Vector2(8, 2), 2))
	return b


func _put(c: Control, rect: Rect2) -> void:
	c.custom_minimum_size = rect.size
	c.position = panel.position + rect.position
	c.size = rect.size
	add_child(c)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


## 창 밖을 누르면 닫힌다.
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT] and not panel.has_point(event.position):
		closed.emit()


# --- 그리기 ---

## 색이 여럿이면 왼쪽 위에서 오른쪽 아래로 이어지게 섞는다.
func _across(at: Vector2) -> Color:
	if colors.size() == 1:
		return colors[0]
	var spot := clampf(((at - panel.position) / panel.size).dot(Vector2(0.5, 0.5)), 0.0, 1.0) * (colors.size() - 1)
	var from := mini(int(spot), colors.size() - 2)
	return colors[from].lerp(colors[from + 1], spot - from)


func _draw() -> void:
	var end := panel.end
	draw_rect(Rect2(panel.position + Vector2(PX, 0), panel.size - Vector2(PX * 2, 0)), FILL)
	draw_rect(Rect2(panel.position + Vector2(0, PX), panel.size - Vector2(0, PX * 2)), FILL)
	draw_texture_rect(TableScreen.GLOW, Rect2(panel.position + Vector2(PX, PX), Vector2(220, 220)), false, Color(colors[0], 0.14))
	if _person >= 0:
		# 구석의 큰 오너먼트는 글을 가리지 않게 아주 흐리다. 테두리를 넘지 않는다.
		var big := Vector2.ONE * minf(8.0, floorf((panel.size.y - 30.0) / Crests.SIZE)) * Crests.SIZE
		_crest(Rect2(end - big - Vector2(15, 15), big), 0.09)
		if not _has_card:
			_crest(Rect2(panel.position + Vector2(24, 26), Vector2.ONE * CREST), 1.0)
	for x in range(int(PX), int(panel.size.x - PX), 6):
		var wide := minf(6.0, panel.size.x - PX - x)
		for y: float in [panel.position.y, end.y - PX]:
			var at := Vector2(panel.position.x + x, y)
			draw_rect(Rect2(at, Vector2(wide, PX)), _across(at))
	for y in range(int(PX), int(panel.size.y - PX), 6):
		var high := minf(6.0, panel.size.y - PX - y)
		for x: float in [panel.position.x, end.x - PX]:
			var at := Vector2(x, panel.position.y + y)
			draw_rect(Rect2(at, Vector2(PX, high)), _across(at))
	for side: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var at := Vector2(panel.position.x if side.x > 0 else end.x, panel.position.y if side.y > 0 else end.y)
		for part: Rect2 in CORNER:
			draw_rect(Rect2(at + part.position * side, part.size * side).abs(), _across(at))
	_draw_split()


## 이름과 설명 사이의 점선과 가운데의 마름모
func _draw_split() -> void:
	var from := panel.position.x + (CARD_PAD if _has_card else PAD)
	var to := panel.end.x - PAD
	var middle := roundf((from + to) / 2.0)
	var y := roundf(panel.position.y + _split)
	for x in range(int(from), int(to), 6):
		if absf(x - middle) > 15.0:
			draw_rect(Rect2(x, y, PX, PX), Color(colors[mini(int((x - from) / (to - from) * colors.size()), colors.size() - 1)], 0.75))
	for spot: Vector2 in [Vector2.ZERO, Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2)]:
		draw_rect(Rect2(Vector2(middle, y) + spot * PX, Vector2.ONE * PX), colors[0])


func _crest(rect: Rect2, alpha: float) -> void:
	draw_texture_rect_region(_crests, rect, Crests.region(_person, _time), Color(1, 1, 1, alpha))

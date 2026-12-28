class_name SkinPicker
extends VBoxContainer
## 커스터마이징의 스킨 탭. 얻은 스킨을 눌러 입는다. 얻지 못한 스킨은 그림자만 보인다.

signal picked

const COLUMNS := 7
const HEIGHT := 232.0 ## 한눈에 보이는 높이. 나머지는 굴려서 본다.
const CELL := 72.0
const HINT_HEIGHT := 150.0 ## 이름과 대사 네 줄. 대사의 수가 달라도 칸이 움직이지 않게 비워 둔다.
const HINT_WIDTH := 760.0 ## 이보다 긴 글은 줄을 바꾼다.
const UNKNOWN := Color("0c0a10")

var _cells := {} ## 스킨 id -> 칸. 기본 모습은 빈 문자열
var _plain: HeroView ## 기본 모습 칸의 캐릭터
var _hint := UiKit.label("", 24, UiKit.CREAM)


func _init() -> void:
	add_theme_constant_override("separation", 12)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, HEIGHT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(grid)
	add_child(scroll)
	_hint.custom_minimum_size.y = HINT_HEIGHT
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	add_child(_hint)
	for id: String in [""] + Skins.LIST.keys():
		grid.add_child(_cell(id))
	refresh()


func _cell(id: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(CELL, CELL)
	_cells[id] = b
	if id.is_empty():
		_plain = HeroView.new(SaveData.look, 2)
		_plain.position = Vector2(4, -4)
		b.add_child(_plain)
	else:
		UiKit.cell_icon(b, Skins.face(id), Color.WHITE if id in SaveData.skins else UNKNOWN, 2)
	b.pressed.connect(func():
		if id.is_empty() or id in SaveData.skins:
			SaveData.wear(id)
			refresh()
			picked.emit())
	b.mouse_entered.connect(func(): _hint.text = UiKit.wrap(_describe(id), HINT_WIDTH))
	b.mouse_exited.connect(func(): _hint.text = UiKit.wrap(_describe(SaveData.look.get("costume", "")), HINT_WIDTH))
	return b


func _describe(id: String) -> String:
	if id.is_empty():
		return "기본 모습"
	if id in SaveData.skins:
		return "\n".join([Skins.LIST[id].name] + Skins.LIST[id].get("lines", []))
	var feat := Feats.of_skin(id)
	if not feat.is_empty():
		return "%s: 업적 \"%s\"의 보상입니다" % [Skins.LIST[id].name, Feats.title(feat)]
	return "%s: 테크를 끝까지 열면 얻습니다" % Skins.LIST[id].name


func refresh() -> void:
	_plain.set_look(SaveData.look.merged({"costume": ""}, true))
	var worn: String = SaveData.look.get("costume", "")
	for id: String in _cells:
		UiKit.style_cell(_cells[id], UiKit.COAL, UiKit.GOLD if id == worn else UiKit.INK)
	_hint.text = UiKit.wrap(_describe(worn), HINT_WIDTH)

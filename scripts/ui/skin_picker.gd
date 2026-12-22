class_name SkinPicker
extends VBoxContainer
## 커스터마이징의 스킨 탭. 얻은 스킨을 눌러 입는다. 얻지 못한 스킨은 그림자만 보인다.

signal picked

const COLUMNS := 5
const CELL := 80.0
const UNKNOWN := Color("0c0a10")

var _cells := {} ## 스킨 id -> 칸. 기본 모습은 빈 문자열
var _hint := UiKit.label("", 24, UiKit.CREAM)


func _init() -> void:
	add_theme_constant_override("separation", 12)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	add_child(grid)
	add_child(_hint)
	for id: String in [""] + Skins.LIST.keys():
		grid.add_child(_cell(id))
	_refresh()


func _cell(id: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(CELL, CELL)
	_cells[id] = b
	if id.is_empty():
		var view := HeroView.new(SaveData.look.merged({"costume": ""}, true), 2)
		view.position = Vector2(4, -4)
		b.add_child(view)
		picked.connect(func(): view.set_look(SaveData.look.merged({"costume": ""}, true)))
	else:
		UiKit.cell_icon(b, Skins.face(id), Color.WHITE if id in SaveData.skins else UNKNOWN, 2)
	b.pressed.connect(func():
		if id.is_empty() or id in SaveData.skins:
			SaveData.wear(id)
			_refresh()
			picked.emit())
	b.mouse_entered.connect(func(): _hint.text = _describe(id))
	b.mouse_exited.connect(func(): _hint.text = _describe(SaveData.look.get("costume", "")))
	return b


func _describe(id: String) -> String:
	if id.is_empty():
		return "기본 모습"
	if id in SaveData.skins:
		return Skins.LIST[id].name
	return "%s: 테크를 끝까지 열면 얻습니다" % Skins.LIST[id].name


func _refresh() -> void:
	var worn: String = SaveData.look.get("costume", "")
	for id: String in _cells:
		UiKit.style_cell(_cells[id], UiKit.COAL, UiKit.GOLD if id == worn else UiKit.INK)
	_hint.text = _describe(worn)

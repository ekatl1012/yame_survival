class_name StylePicker
extends VBoxContainer
## 커스터마이징의 머리, 눈, 옷, 체격 탭. 종류를 누르면 바로 입어 보고, 잠긴 것은 YAME DICE로 연 뒤에 입는다.

signal changed(look: Dictionary) ## 보여줄 모습. 입어 보기만 한 것도 들어 있다.

const COLUMNS := 7
const CELL := Vector2(76, 88)
const HEADROOM := {"hair_style": 5, "body": 4} ## 머리가 위로 솟는 갈래에 더하는 칸의 높이(도트)
const FRAME := 4.0 ## 고른 칸의 테두리 두께
const LOCK := preload("res://assets/ui/lock.png")
const FACE_ZOOM := 4 ## 눈 탭의 칸은 얼굴만 크게 보여준다.
const COLOR_NAMES := {"hair": "머리색", "skin": "피부색", "eyes": "눈동자색", "eyes2": "다른 쪽 눈동자색", "dye": "옷 색"}

var _part: String ## Styles.LIST의 갈래
var _colors: Array ## 이 탭에서 고르는 색들
var _tried := "" ## 열지 않고 입어 보기만 한 종류. 없으면 빈 문자열
var _cells := {} ## 종류 -> 칸
var _views := {} ## 종류 -> 칸 안의 캐릭터
var _palettes := {} ## 색의 이름 -> [이름표, 색 칸들]
var _name := UiKit.label("", 24, UiKit.CREAM)
var _buy: Button


func _init(part: String, colors: Array) -> void:
	_part = part
	_colors = colors
	add_theme_constant_override("separation", 8)
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	add_child(grid)
	for id: String in Styles.LIST[part]:
		grid.add_child(_cell(id))
	_buy = UiKit.dice_button("%d개로 열기" % Styles.PRICE, _open)
	_buy.custom_minimum_size.y = 48
	_buy.add_theme_font_size_override("font_size", 24)
	var line := UiKit.row(10, [_name, _buy])
	line.alignment = BoxContainer.ALIGNMENT_BEGIN
	line.custom_minimum_size.y = 48
	add_child(line)
	for color: String in colors:
		_add_palette(color)
	refresh()


## 저장된 모습에 입어 보는 것을 더한 모습
func shown() -> Dictionary:
	var look: Dictionary = SaveData.look.duplicate()
	if not _tried.is_empty():
		look[_part] = _tried
		look.costume = ""
	return look


## 탭을 떠나면 입어 보던 것을 벗는다.
func leave() -> void:
	_tried = ""


func refresh() -> void:
	var now: String = _tried if not _tried.is_empty() else SaveData.look[_part]
	var look: Dictionary = SaveData.look.merged({"costume": ""}, true)
	for id: String in _cells:
		UiKit.style_cell(_cells[id], UiKit.COAL, UiKit.GOLD if id == now else UiKit.INK)
		_views[id].set_look(look.merged({_part: id}, true))
		_cells[id].get_node("Lock").visible = not SaveData.has_style(_part, id)
	_name.text = Styles.LIST[_part][now]
	_buy.visible = not _tried.is_empty()
	UiKit.count_dice(_buy)
	if _palettes.has("eyes2"):
		for piece: Control in _palettes.eyes2:
			piece.visible = now == "odd"
	changed.emit(shown())


func _cell(id: String) -> Button:
	var b := Button.new()
	var room: int = HEADROOM.get(_part, 0)
	b.custom_minimum_size = CELL + Vector2(0, room * 2)
	b.focus_mode = Control.FOCUS_NONE
	var is_face := _part == "eye_style"
	var window := Control.new()
	window.clip_contents = true
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window.position = Vector2.ONE * FRAME
	window.size = b.custom_minimum_size - Vector2.ONE * FRAME * 2.0
	b.add_child(window)
	var view := HeroView.new(SaveData.look, FACE_ZOOM if is_face else 2, room)
	view.position = Vector2(-38, -24) if is_face else Vector2(-2, -4)
	window.add_child(view)
	_views[id] = view
	var lock := UiKit.icon(LOCK, 1)
	lock.name = "Lock"
	lock.position = Vector2(CELL.x - LOCK.get_width() - 5, 5)
	b.add_child(lock)
	b.pressed.connect(_pick.bind(id))
	_cells[id] = b
	return b


func _pick(id: String) -> void:
	if SaveData.has_style(_part, id):
		_tried = ""
		SaveData.look.costume = "" # 스킨을 입은 채로는 보이지 않는다.
		SaveData.set_look(_part, id)
	else:
		_tried = id
	refresh()


func _open() -> void:
	if not _tried.is_empty() and SaveData.buy_style(_part, _tried):
		_pick(_tried)


func _add_palette(color: String) -> void:
	var title := UiKit.label(COLOR_NAMES[color], 24, UiKit.CREAM)
	add_child(title)
	var line := UiKit.row(6)
	line.alignment = BoxContainer.ALIGNMENT_BEGIN
	add_child(line)
	_palettes[color] = [title, line]
	var group := ButtonGroup.new()
	if color == "dye":
		line.add_child(_swatch(color, "", group))
	for tone: String in SaveData.DYES if color == "dye" else SaveData.PALETTES["eyes" if color == "eyes2" else color]:
		line.add_child(_swatch(color, tone, group))


func _swatch(color: String, tone: String, group: ButtonGroup) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.button_group = group
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(38, 34)
	b.button_pressed = SaveData.look[color] == tone
	var fill := Color(tone) if not tone.is_empty() else UiKit.COAL
	if tone.is_empty(): # 옷마다 본래의 색
		b.text = "X"
		b.tooltip_text = "본래 색"
		b.add_theme_font_size_override("font_size", 24)
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
			b.add_theme_color_override(state, UiKit.CREAM)
	b.add_theme_stylebox_override("normal", UiKit.box(fill, UiKit.NIGHT, true, Vector2.ZERO))
	b.add_theme_stylebox_override("hover", UiKit.box(fill.lightened(0.15), UiKit.NIGHT, true, Vector2.ZERO))
	for state in ["pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(state, UiKit.box(fill, UiKit.CREAM, false, Vector2.ZERO))
	b.pressed.connect(func():
		SaveData.look.costume = ""
		SaveData.set_look(color, tone)
		refresh())
	return b

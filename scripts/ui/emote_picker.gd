class_name EmotePicker
extends VBoxContainer
## 커스터마이징의 이모지 탭. 정해진 말을 보여 주고, 직접 적는 두 칸은 YAME DICE로 연 뒤에 적는다.

const LOCK := preload("res://assets/ui/lock.png")
const FIELD := Vector2(400, 52)

var _picked := -1 ## 열려고 누른 잠긴 칸. 없으면 -1
var _cells := {} ## 직접 적는 칸 -> 잠긴 동안 보이는 버튼
var _fields := {} ## 직접 적는 칸 -> 적는 자리
var _name := UiKit.label("", 24, UiKit.CREAM)
var _buy: Button


func _init() -> void:
	add_theme_constant_override("separation", 12)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 8)
	add_child(grid)
	for slot: int in Emotes.LIST:
		var line := _line(slot, UiKit.label(Emotes.LIST[slot]))
		line.custom_minimum_size.x = 270
		grid.add_child(line)
	add_child(UiKit.label("직접 적기 (최대 %d글자)" % Emotes.LENGTH, 24, UiKit.MUTED))
	for slot in Emotes.CUSTOM:
		_cells[slot] = _cell(slot)
		_fields[slot] = _field(slot)
		add_child(_line(slot, UiKit.row(0, [_cells[slot], _fields[slot]])))
	_buy = UiKit.dice_button("%d개로 열기" % Emotes.PRICE, _open)
	_buy.custom_minimum_size.y = 48
	_buy.add_theme_font_size_override("font_size", 24)
	var line := UiKit.row(10, [_name, _buy])
	line.alignment = BoxContainer.ALIGNMENT_BEGIN
	line.custom_minimum_size.y = 48
	add_child(line)
	refresh()


func refresh() -> void:
	for slot in Emotes.CUSTOM:
		var is_open := SaveData.has_emote(slot)
		_cells[slot].visible = not is_open
		_fields[slot].visible = is_open
		UiKit.style_cell(_cells[slot], UiKit.COAL, UiKit.GOLD if slot == _picked else UiKit.INK)
	_name.text = "%d번 칸" % _picked if _picked >= 0 else ""
	_buy.visible = _picked >= 0
	UiKit.count_dice(_buy)


func _line(slot: int, words: Control) -> HBoxContainer:
	var line := UiKit.row(10, [UiKit.keycap(str(slot)), UiKit.icon(Emotes.icon(slot), 2), words])
	line.alignment = BoxContainer.ALIGNMENT_BEGIN
	return line


func _cell(slot: int) -> Button:
	var b := Button.new()
	b.custom_minimum_size = FIELD
	b.focus_mode = Control.FOCUS_NONE
	UiKit.cell_icon(b, LOCK, Color.WHITE, 1)
	b.pressed.connect(func():
		_picked = slot
		refresh())
	return b


func _open() -> void:
	if _picked >= 0 and SaveData.buy_emote(_picked):
		var field: LineEdit = _fields[_picked]
		_picked = -1
		refresh()
		field.grab_focus()


func _field(slot: int) -> LineEdit:
	var field := LineEdit.new()
	field.text = SaveData.emotes.get(str(slot), "")
	field.placeholder_text = "여기에 적기"
	field.max_length = Emotes.LENGTH
	field.custom_minimum_size = FIELD
	field.text_changed.connect(func(text: String):
		var kept := Emotes.filter(text) # 띄어쓰기를 이어 적을 수 있게 앞뒤 빈칸은 저장할 때만 뺀다.
		if kept != text:
			var at := Emotes.filter(text.left(field.caret_column)).length()
			field.text = kept
			field.caret_column = at
		SaveData.set_emote(slot, kept))
	field.text_submitted.connect(func(_text): field.release_focus())
	# 한글의 마지막 글자는 조합이 끝나지 않은 채 창을 벗어나면 text_changed가 오지 않는다.
	field.editing_toggled.connect(func(editing: bool):
		if not editing:
			SaveData.set_emote(slot, field.text)
			field.text = SaveData.emotes.get(str(slot), ""))
	return field

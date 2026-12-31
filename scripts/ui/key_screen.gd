class_name KeyScreen
extends Control
## 조작 키를 바꾸는 창. 키를 누르고, 새로 쓸 키를 누르면 바뀐다. 튜토리얼과 일시정지 화면에서 연다.

signal closed

const COLUMNS := [
	[["move_up", "위로"], ["move_down", "아래로"], ["move_left", "왼쪽"], ["move_right", "오른쪽"], ["attack", "공격"], ["item_skill", "깃털, 꼬리"], ["dash", "대시"]],
	[["skill_q", "스킬 1"], ["skill_e", "스킬 2"], ["skill_r", "스킬 3"], ["profile", "프로필"], ["table", "TABLE"], ["emotes", "이모지 목록"], ["capture", "화면 캡처"]],
]

static var is_waiting := false ## 새로 쓸 키를 누르기를 기다리는 중. 그동안에는 다른 단축키(화면 캡처)가 듣지 않는다.

var _action := "" ## 키를 바꾸려고 고른 조작
var _buttons := {} ## 조작 -> 버튼
var _names := {} ## 조작 -> 이름
var _note := UiKit.label("", 24, UiKit.MUTED)


func _ready() -> void:
	UiKit.cover(self, 0.7)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var panel := PanelContainer.new()
	UiKit.centered(self).add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	panel.add_child(v)
	v.add_child(UiKit.title("키 바꾸기", 32))
	var columns := UiKit.row(48)
	for column: Array in COLUMNS:
		var lines := VBoxContainer.new()
		lines.add_theme_constant_override("separation", 8)
		for line: Array in column:
			lines.add_child(_line(line[0], line[1]))
		columns.add_child(lines)
	v.add_child(columns)
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_note)
	var buttons := UiKit.row(12, [UiKit.button("기본으로", _reset, 180), UiKit.button("완료", _close, 180, true)])
	for b: Button in buttons.get_children():
		b.focus_mode = Control.FOCUS_NONE
	v.add_child(buttons)
	_wait_for("")


func _line(action: String, text: String) -> Control:
	var l := UiKit.label(text)
	l.custom_minimum_size.x = 136
	var b := UiKit.button("", _wait_for.bind(action), 108)
	b.theme_type_variation = "SmallButton"
	b.custom_minimum_size.y = 40
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", UiKit.REGULAR)
	b.add_theme_font_size_override("font_size", 24)
	_buttons[action] = b
	_names[action] = text
	return UiKit.row(8, [l, b])


## action의 새 키를 기다린다. 빈 글이면 기다리지 않는다. 고른 것을 다시 누르면 그만둔다.
func _wait_for(action: String) -> void:
	_action = "" if action == _action else action
	is_waiting = _action != ""
	for each: String in _buttons:
		_buttons[each].text = "..." if each == _action else SaveData.key_name(each)
		_buttons[each].theme_type_variation = "SmallPrimaryButton" if each == _action else "SmallButton"
	_note.text = "새로 쓸 키를 누르세요" if is_waiting else "바꿀 키를 누르세요"


func _reset() -> void:
	SaveData.reset_keys()
	_wait_for("")
	_note.text = "처음 키로 되돌렸습니다"


func _close() -> void:
	closed.emit()
	queue_free()


func _exit_tree() -> void:
	is_waiting = false


## 아래에 깔린 창과 버튼이 반응하지 않게 모든 키를 여기서 받는다.
func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not is_waiting and event.is_action("capture"):
		return
	get_viewport().set_input_as_handled()
	if not event.pressed or event.echo:
		return
	if not is_waiting:
		if event.is_action("pause") or event.is_action("ui_accept"):
			_close()
	elif event.physical_keycode == KEY_ESCAPE:
		_wait_for("")
	elif not SaveData.can_use_key(event.physical_keycode):
		_note.text = "이 키는 쓸 수 없습니다. 다른 키를 누르세요"
	else:
		var other := SaveData.set_key(_action, event.physical_keycode)
		_wait_for("")
		if other != "":
			_note.text = "'%s' 키와 맞바꿨습니다" % _names[other]

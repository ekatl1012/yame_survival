class_name TailPicker
extends Control
## 꼬리잡기를 시작하기 전에 꼬리에 섞을 가짜 색을 고르는 화면. 시간이 다 되면 무작위로 정해진다.

signal picked(color: int)

var _tail: Tail
var _left := Balance.TAIL_PICK
var _note := UiKit.title("", 24, UiKit.MUTED)
var _buttons := {} ## 색 -> 버튼
var _choice := Tail.NONE


func _init(tail: Tail) -> void:
	_tail = tail


func _ready() -> void:
	UiKit.cover(self, 0.9)
	var v := UiKit.centered(self, 24)
	v.add_child(UiKit.title("내 색은 %s" % Tail.NAMES[_tail.mine], 48, Tail.COLORS[_tail.mine]))
	v.add_child(UiKit.title("표적은 %s. 꼬리에 섞을 가짜 색을 고르세요" % Tail.NAMES[_tail.target_of(_tail.mine)], 32))
	var row := UiKit.row(12)
	for color: int in _tail.ring:
		if color != _tail.mine:
			var b := UiKit.button(Tail.NAMES[color], _pick.bind(color), 120)
			for state in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_disabled_color"]:
				b.add_theme_color_override(state, Tail.COLORS[color])
			b.focus_mode = Control.FOCUS_NONE
			_buttons[color] = b
			row.add_child(b)
	v.add_child(row)
	v.add_child(_note)


func _process(delta: float) -> void:
	_left = maxf(_left - delta, 0.0)
	_note.text = "다른 사람을 기다리는 중" if _choice != Tail.NONE else "%d초 뒤 무작위로 정해집니다" % ceili(_left)


func _pick(color: int) -> void:
	if _choice != Tail.NONE:
		return
	_choice = color
	for other: int in _buttons:
		_buttons[other].disabled = true
		_buttons[other].modulate.a = 1.0 if other == color else 0.35
	picked.emit(color)

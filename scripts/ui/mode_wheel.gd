class_name ModeWheel
extends HBoxContainer
## 놀이를 좌우로 넘겨 보는 틀. 가운데에는 만드는 쪽이 채운 것이 놓이고, 양옆의 화살표에는 다음에 나올 놀이의 이름이 적힌다.
## 이동 키(A, D, 좌우 화살표)와 휠로도 넘긴다.

signal turned(index: int)

const ARROW := 48.0

var _names: Array
var _index: int
var _can_turn: Callable ## 지금 키와 휠을 받아도 되는지. 위에 다른 창이 떠 있으면 거짓


## is_mine이 거짓이면 넘길 수 없다. 이름은 side_width가 있을 때만 적는다.
func _init(names: Array, index: int, middle: Control, can_turn: Callable, is_mine := true, side_width := 0.0) -> void:
	_names = names
	_index = index
	_can_turn = can_turn
	add_theme_constant_override("separation", 10)
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for side in [-1, 1]:
		var arrow := UiKit.button("<" if side < 0 else ">", turn.bind(side))
		arrow.custom_minimum_size = Vector2(ARROW, 72)
		arrow.focus_mode = Control.FOCUS_NONE
		arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if not is_mine or names.size() < 2:
			arrow.modulate.a = 0.0
			arrow.disabled = true
			set_process_input(false)
		var parts: Array[Control] = [arrow]
		if side_width > 0.0:
			var near := UiKit.title(str(names[posmod(index + side, names.size())]).replace(" ", "\n"), 24, UiKit.MUTED)
			near.custom_minimum_size.x = side_width
			near.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			parts.append(near)
		if side > 0:
			add_child(middle)
			parts.reverse()
		for part in parts:
			add_child(part)


func turn(step: int) -> void:
	turned.emit(posmod(_index + step, _names.size()))


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not _can_turn.call() or get_viewport().gui_get_focus_owner() is LineEdit:
		return
	var step := 0
	if event is InputEventMouseButton and event.pressed and get_global_rect().has_point(event.global_position):
		step = -1 if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT] else 1 if event.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT] else 0
	elif event.is_action_pressed("move_left", true) or event.is_action_pressed("ui_left", true):
		step = -1
	elif event.is_action_pressed("move_right", true) or event.is_action_pressed("ui_right", true):
		step = 1
	if step != 0:
		get_viewport().set_input_as_handled()
		turn(step)

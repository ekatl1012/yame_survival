class_name JudgeScale
extends Control
## 심판의 저울: 보스 시에나이드가 재는 내 카르마. 왼쪽 접시에 악, 오른쪽 접시에 선이 쌓이고 무거운 쪽으로 기운다.

const PX := 2.0
const SIZE := Vector2(200, 52)
const EVIL := Color("e0503a")
const GOOD := Color("ffdc78")
const BEAM := Color("d8a84a")
const DARK := Color("0c0a10")
const SHOW_AT := 2.0 ## 보스의 이름이 걷힌 뒤에 나타난다(초).
const ARM := 17 ## 가운데에서 접시까지의 도트 수

var evil := 0
var good := 0
var mood := "" ## 시련: 카르마 - 혼돈이나 중립

var _tilt := 0.0
var _age := 0.0
var _evil := UiKit.outlined(UiKit.label("", 24, EVIL, UiKit.BOLD))
var _good := UiKit.outlined(UiKit.label("", 24, GOOD, UiKit.BOLD))
var _mood := UiKit.outlined(UiKit.label("", 24, UiKit.CREAM))


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(640 - SIZE.x / 2.0, 142)
	size = SIZE
	modulate.a = 0.0
	for one: Array in [[_evil, 0.0, 54.0, HORIZONTAL_ALIGNMENT_RIGHT], [_good, 146.0, 54.0, HORIZONTAL_ALIGNMENT_LEFT], [_mood, -60.0, 320.0, HORIZONTAL_ALIGNMENT_CENTER]]:
		one[0].position = Vector2(one[1], 14)
		one[0].size = Vector2(one[2], 28)
		one[0].horizontal_alignment = one[3]
		add_child(one[0])
	_mood.position.y = 46


func _process(delta: float) -> void:
	_age += delta
	modulate.a = clampf((_age - SHOW_AT) * 4.0, 0.0, 1.0)
	_tilt = move_toward(_tilt, clampf((good - evil) / 25.0, -1.0, 1.0), delta * 4.0)
	_evil.text = "악 %d" % evil
	_good.text = "선 %d" % good
	_mood.text = mood
	queue_redraw()


func _draw() -> void:
	var drop := roundi(_tilt * 4.0) # 오른쪽 접시가 내려간 도트 수
	for grow in [1, 0]: # 어두운 테두리를 먼저 깐다.
		_dots(-1, 3, 3, 17, BEAM, grow)
		_dots(-5, 19, 11, 2, BEAM, grow)
		_dots(-2, 0, 5, 3, GOOD, grow)
		for i in range(-ARM, ARM + 1):
			_dots(i, 5 + roundi(drop * i / float(ARM)), 1, 2, BEAM, grow)
		for side: int in [-1, 1]:
			var top := 6 + drop * side
			for k in 5:
				_dots(side * ARM - k, top + k + 1, 1, 1, BEAM, grow)
				_dots(side * ARM + k, top + k + 1, 1, 1, BEAM, grow)
			_dots(side * ARM - 5, top + 6, 11, 2, EVIL if side < 0 else GOOD, grow)


func _dots(x: int, y: int, width: int, height: int, color: Color, grow: int) -> void:
	draw_rect(Rect2(Vector2(SIZE.x / 2.0 + x * PX, 4 + y * PX), Vector2(width, height) * PX).grow(grow * PX), DARK if grow > 0 else color)

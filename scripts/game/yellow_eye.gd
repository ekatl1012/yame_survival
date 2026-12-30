class_name YellowEye
extends Sprite2D
## [ 특색 노란 열쇠 ]의 퀴네에. 평소에는 눈을 감고 등 뒤에 떠 있다가, 리케가 눈을 감는 동안(스킬, 은신) 머리 위로 올라와 노란 눈을 뜬다.

const ID := "riche_yellow"
const SHEET := preload("res://assets/sprites/riche_yellow_eye.png") ## 0~3 감은 채 떠다님, 4 반쯤, 5~8 뜸
const REST := Vector2(-33, -58) ## 오른쪽을 볼 때 감고 있는 자리
const HEIGHT := 65.0 ## 뜬 눈의 높이
const OPEN_TIME := 0.09
const CLOSE_TIME := 0.16
const SHUT_FACE := Vector2i(2, 13) ## 동작 그림에서 리케가 눈을 감은 장면
const OPEN_FACED: Array[String] = ["daze", "boast"] ## 그런 장면이 없는 동작
const VEIL := 0.3 ## 숨은 사람의 투명도. 눈은 흐려지지 않는다.

var _open := 0.0
var _side := 1.0 ## 어느 쪽 등 뒤인지. 돌아서면 미끄러져 옮겨 간다.
var _time := 0.0


func _init() -> void:
	texture = SHEET
	hframes = 9
	position = REST


func step(delta: float, is_watching: bool, is_left: bool, is_veiled: bool) -> void:
	_time += delta
	_open = move_toward(_open, 1.0 if is_watching else 0.0, delta / (OPEN_TIME if is_watching else CLOSE_TIME))
	_side = move_toward(_side, -1.0 if is_left else 1.0, delta * 8.0)
	var drift := int(_time * 5.0) % 4
	frame = drift if _open < 0.3 else 5 + drift if _open > 0.75 else 4
	position = scale * (Vector2(REST.x * _side, REST.y).lerp(Vector2(0, -HEIGHT), _open) + Vector2(sin(_time * 0.9) * 2.0, sin(_time * 1.7) * 2.5)).round()
	self_modulate.a = 1.0 / VEIL if is_veiled else 1.0

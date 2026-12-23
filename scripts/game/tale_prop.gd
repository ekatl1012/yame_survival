class_name TaleProp
extends Sprite2D
## 괴담이 불러낸 형상: 긴 머리 귀신, 문, 모자 쓴 남자, 낡은 TV. 나타났다가 정해진 시간이 지나면 흐려져 사라진다.

const SHEETS := {
	"ghost": preload("res://assets/sprites/tale_ghost.png"),
	"door": preload("res://assets/sprites/tale_door.png"),
	"hat": preload("res://assets/sprites/tale_hat.png"),
	"tv": preload("res://assets/sprites/tale_tv.png"),
}
const FRAMES := 4
const FADE := 0.2

var left := INF ## 사라지기까지 남은 시간(초)
var is_still := false ## 그림을 저절로 넘기지 않는다.

var _kind := ""
var _time := randf()


func _init(kind: String, at: Vector2, time := INF) -> void:
	_kind = kind
	texture = SHEETS[kind]
	hframes = FRAMES
	offset = Vector2(0, 3 - texture.get_height() / 2.0)
	position = at
	left = time
	modulate.a = 0.0
	is_still = kind == "door"


func _process(delta: float) -> void:
	_time += delta
	left -= delta
	if not is_still:
		frame = int(_time * 6.0) % (2 if _kind == "hat" else FRAMES)
	modulate.a = move_toward(modulate.a, 1.0 if left > FADE else 0.0, delta / FADE)
	if left <= 0.0:
		queue_free()


## 이제 사라진다.
func leave() -> void:
	left = minf(left, FADE)


func act(new_frame: int) -> void:
	is_still = true
	frame = new_frame

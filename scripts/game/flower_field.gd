class_name FlowerField
extends Node2D
## 이지러진 꽃밭: 피었다가 시드는 흰 꽃밭. 붉은 예고와 헷갈리지 않게 흰색과 금색으로만 그린다.

const SHEET := "res://assets/effects/flower_field.png"
const BLACK := "res://assets/effects/sheep_field.png" ## [ 검은 양 ]의 검은 꽃밭
const FRAMES := 5 ## 돋아남, 봉오리, 활짝 핀 둘, 시듦
const DRAWN := 64.0 ## 그림에 그려진 반지름
const GROW := 0.32
const TICK := 1.0

var left := 0.0
var radius := 0.0
var is_black := false
var is_told := false ## 플레이어가 피운 꽃밭. 피울 때 모두에게 알렸으므로 보스전에서 또 보내지 않는다.
var is_shown := false ## 다인전에서 다른 사람이 피운 것을 보이기만 한다. 피해와 회복은 피운 사람이 셈한다.

var _age := 0.0
var _tick := TICK
var _sprite := Sprite2D.new()


func _init(size: float, time: float, black := false) -> void:
	is_black = black
	left = time
	radius = size
	z_index = -5
	_sprite.texture = load(BLACK if black else SHEET)
	_sprite.hframes = FRAMES
	_sprite.scale = Vector2.ONE * radius / DRAWN
	add_child(_sprite)


func _process(delta: float) -> void:
	if not is_shown:
		return
	step(delta)
	if left <= 0.0:
		is_shown = false
		wither()


## 1초마다 true
func step(delta: float) -> bool:
	left -= delta
	_age += delta
	_sprite.frame = int(_age / GROW * 2.0) if _age < GROW else 2 + int(_age * 1.6) % 2
	_tick -= delta
	if _tick > 0.0:
		return false
	_tick += TICK
	return true


func wither() -> void:
	_sprite.frame = FRAMES - 1
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)

class_name DieFace
extends Control
## 도트 주사위 한 면(1~6).

const TEXTURE := preload("res://assets/sprites/dice.png")
const SIDE := 26
const ZOOM := 4

var pips := 1:
	set(v):
		pips = v
		queue_redraw()
var _hop := 0.0 ## 바닥에서 떠 있는 높이
var _angle := 0.0


func _init() -> void:
	custom_minimum_size = Vector2(SIDE, SIDE) * ZOOM
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## 튀면서 굴러 들어와 value에서 멈춘다.
func roll(value: int, delay := 0.0) -> void:
	const STEPS := 6
	pips = randi_range(1, 6)
	_set_step(0.0)
	var tween := create_tween()
	tween.tween_interval(maxf(delay, 0.001))
	for i in STEPS:
		tween.tween_callback(func(): pips = value if i == STEPS - 1 else randi_range(1, 6))
		tween.tween_method(_set_step, i / float(STEPS), (i + 1) / float(STEPS), 0.07)


func _set_step(t: float) -> void:
	_hop = snappedf(absf(sin(t * TAU)) * 60.0 * (1.0 - t), ZOOM)
	_angle = snappedf((1.0 - t) * TAU, PI / 8.0)
	queue_redraw()


func _draw() -> void:
	var half := custom_minimum_size / 2.0
	draw_set_transform(half - Vector2(0, _hop), _angle)
	draw_texture_rect_region(TEXTURE, Rect2(-half, custom_minimum_size), Rect2((pips - 1) * SIDE, 0, SIDE, SIDE))

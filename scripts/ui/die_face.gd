class_name DieFace
extends Control
## 주사위 한 면. 눈(1~6)이나 글자를 보여준다.

const PIPS := {
	1: [Vector2(0, 0)],
	2: [Vector2(-1, -1), Vector2(1, 1)],
	3: [Vector2(-1, -1), Vector2(0, 0), Vector2(1, 1)],
	4: [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)],
	5: [Vector2(-1, -1), Vector2(1, -1), Vector2(0, 0), Vector2(-1, 1), Vector2(1, 1)],
	6: [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 0), Vector2(1, 0), Vector2(-1, 1), Vector2(1, 1)],
}

var pips := 0:
	set(v):
		pips = v
		queue_redraw()
var text := "":
	set(v):
		if text != v:
			text = v
			queue_redraw()
var fill := UiKit.GOLD
var ink := UiKit.NIGHT
var _tilt := 0.0 ## 컨테이너가 rotation을 되돌리므로 기울기는 그릴 때 적용한다.
var _size_ratio := 1.0


func _init(side: float, tilt_degrees := 0.0) -> void:
	custom_minimum_size = Vector2(side, side)
	size = custom_minimum_size
	_tilt = tilt_degrees
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## 굴러 들어와 value에서 멈춘다.
func roll(value: int, delay := 0.0) -> void:
	pips = randi_range(1, 6)
	var rest := _tilt
	_size_ratio = 0.0
	var tween := create_tween().set_parallel()
	tween.tween_method(func(v): _size_ratio = v; queue_redraw(), 0.0, 1.0, 0.45).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_method(func(v): _tilt = v, rest - 300.0, rest, 0.45).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for i in 5:
		tween.tween_callback(func(): pips = randi_range(1, 6)).set_delay(delay + i * 0.06)
	tween.tween_callback(func(): pips = value).set_delay(delay + 0.32)


func _draw() -> void:
	var side := custom_minimum_size.x
	var middle := custom_minimum_size / 2.0
	var turn := Transform2D(deg_to_rad(_tilt), Vector2.ONE * _size_ratio, 0.0, middle)
	draw_set_transform_matrix(turn * Transform2D(0.0, -middle))
	draw_style_box(UiKit.box(fill, int(side * 0.2)), Rect2(Vector2.ZERO, custom_minimum_size))
	if text != "":
		var font_size := int(side * (0.5 if text.length() < 3 else 0.4))
		var y := side / 2.0 + (UiKit.BLACK.get_ascent(font_size) - UiKit.BLACK.get_descent(font_size)) / 2.0
		draw_string(UiKit.BLACK, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, side, font_size, ink)
	elif pips > 0:
		for p: Vector2 in PIPS[pips]:
			draw_circle(Vector2(side, side) / 2.0 + p * side * 0.25, side * 0.09, ink, true, -1.0, true)

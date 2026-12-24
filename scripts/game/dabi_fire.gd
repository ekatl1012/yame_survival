class_name DabiFire
extends Node2D
## 다비가 바닥에 남긴 불: 불길 걷기의 발자국과 겁화의 불바다.

const FLAME := preload("res://assets/effects/dabi_flame.png")
const FRAMES := 6
const FRAME := Vector2(14, 22)
const GROUND := Color("101c50")
const FADE := 0.6
const STEP := 12.0 ## 불바다에 불꽃이 서는 간격

var steps: Array[Dictionary] = [] ## 불길 걷기 {at, left}
var seas: Array[Dictionary] = [] ## 겁화 {at, radius, left, tick, count}

var _time := 0.0
var _drawn := false


func _init() -> void:
	top_level = true
	z_as_relative = false
	z_index = -4


func _process(delta: float) -> void:
	_time += delta
	for fire in steps + seas:
		fire.left -= delta
	steps = steps.filter(func(fire): return fire.left > 0.0)
	seas = seas.filter(func(fire): return fire.left > 0.0)
	var busy := not (steps.is_empty() and seas.is_empty())
	if busy or _drawn:
		queue_redraw()
	_drawn = busy


func _draw() -> void:
	for sea in seas:
		_draw_sea(sea)
	for i in steps.size():
		var alpha := clampf(steps[i].left / FADE, 0.0, 1.0)
		draw_circle(steps[i].at, 7.0, Color(GROUND, alpha * 0.45))
	for i in steps.size():
		var alpha := clampf(steps[i].left / FADE, 0.0, 1.0)
		for j in 2:
			_flame(steps[i].at + Vector2(-5.0 + j * 8.0, 2.0 + _noise(i * 2 + j) * 3.0), 0.85 + 0.2 * _noise(i + j * 7), i * 3 + j * 2, alpha)


## 그을린 바닥 위로 불꽃이 촘촘히 선다. 테두리가 가장 높다.
func _draw_sea(sea: Dictionary) -> void:
	var alpha: float = clampf(sea.left / FADE, 0.0, 1.0) * minf((sea.whole - sea.left) * 4.0, 1.0)
	draw_circle(sea.at, sea.radius, Color(GROUND, 0.4 * alpha))
	var rows := int(sea.radius / STEP)
	for y in range(-rows, rows + 1):
		for x in range(-rows, rows + 1):
			var seed_no := (x + 40) * 97 + (y + 40)
			var at := Vector2(x + (0.5 if y % 2 else 0.0), y) * STEP + Vector2(_noise(seed_no), _noise(seed_no + 5)) * 5.0
			var far: float = at.length() / sea.radius
			if far <= 1.0 and (far > 0.85 or absf(_noise(seed_no + 11)) > 0.4):
				_flame(sea.at + at, 0.7 + 0.45 * far * far + 0.15 * _noise(seed_no + 3), seed_no, alpha)


## 불꽃 하나. at은 불꽃의 밑
func _flame(at: Vector2, size: float, phase: int, alpha: float) -> void:
	var frame := (int(_time * 10.0) + phase) % FRAMES
	var box := (FRAME * size).round()
	draw_texture_rect_region(FLAME, Rect2((at - Vector2(box.x / 2.0, box.y)).round(), box), Rect2(Vector2(frame * FRAME.x, 0), FRAME), Color(1, 1, 1, alpha))


static func _noise(i: int) -> float:
	var value := sin(i * 12.9898) * 43758.5453
	return (value - floorf(value)) * 2.0 - 1.0

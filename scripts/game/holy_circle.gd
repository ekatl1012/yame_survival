class_name HolyCircle
extends Node2D
## 바닥의 금빛 자리: 밟으면 선이 쌓이는 기도 자리와, 안에 선 모두가 낫는 광역 회복. 붉은 예고와 헷갈리지 않게 금색으로만, 세계수의 빛은 녹색으로 그린다.

const GOLD := Color("ffdc78")
const LIGHT := Color("fff6cc")
const DEEP := Color("a8752a")
## 세계수의 빛: [테두리, 밝은 곳, 바탕]
const GREEN: Array[Color] = [Color("4fe09a"), Color("d8ffe4"), Color("1c7a52")]
const TICK := 1.0
const GROW := 0.25

var radius := 0.0
var left := 0.0 ## 사라질 때까지(초)

var _is_prayer := false
var _gold := GOLD
var _light := LIGHT
var _deep := DEEP
var _age := 0.0
var _tick := TICK


func _init(at: Vector2, size: float, time: float, is_prayer: bool, is_green := false) -> void:
	position = at.round()
	radius = size
	left = time
	_is_prayer = is_prayer
	z_index = -5
	if is_green:
		_gold = GREEN[0]
		_light = GREEN[1]
		_deep = GREEN[2]


## 1초마다 true
func step(delta: float) -> bool:
	left -= delta
	_age += delta
	queue_redraw()
	_tick -= delta
	if _tick > 0.0:
		return false
	_tick += TICK
	return true


func covers(at: Vector2) -> bool:
	return position.distance_to(at) <= radius


func fade() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.25)
	tween.tween_callback(queue_free)


func _draw() -> void:
	var size := radius * minf(_age / GROW, 1.0)
	for y in range(-int(size), int(size) + 1):
		var half := floorf(sqrt(maxf(size * size - y * y, 0.0)))
		draw_rect(Rect2(-half, y, half * 2.0 + 1.0, 1), Color(_deep if _is_prayer else _gold, 0.6 if _is_prayer else 0.16))
	_ring(size, _gold, 1)
	_ring(size - 3.0, _light, 5)
	if _is_prayer: # 아래로 내려오는 빛기둥과 가운데의 십자 문양
		for i in range(-5, 6):
			_dot(Vector2(i, 0), _light)
			_dot(Vector2(0, i), _light)
		_ring(7.0, _gold, 1)
		for x: float in [-size + 3.0, size - 3.0]:
			draw_rect(Rect2(roundf(x), -26, 1, 26), Color(_gold, 0.35 + 0.2 * sin(_age * 6.0)))
		return
	for i in 10: # 떠오르는 빛 알갱이
		var rise := fmod(_age * 0.5 + i * 0.37, 1.0)
		var at := Vector2.from_angle(i * 2.4) * size * (0.25 + 0.07 * i)
		_dot(at - Vector2(0, rise * 22.0), Color(_light, 1.0 - rise))
		_dot(at - Vector2(0, rise * 22.0 + 1.0), Color(_gold, 1.0 - rise))
	for i in 8: # 천천히 도는 여덟 갈래 별
		var turn := _age * 0.25 + TAU * i / 8.0
		var tip := Vector2.from_angle(turn) * size * 0.62
		var side := Vector2.from_angle(turn + TAU * 3.0 / 8.0) * size * 0.62
		for k in 14:
			_dot(tip.lerp(side, k / 14.0), Color(_gold, 0.55))


## gap도트마다 하나씩 찍은 고리
func _ring(size: float, color: Color, gap: int) -> void:
	var count := maxi(int(TAU * size), 1)
	for i in range(0, count, gap):
		_dot(Vector2.from_angle(TAU * i / count) * size, color)


func _dot(at: Vector2, color: Color) -> void:
	draw_rect(Rect2(at.round(), Vector2.ONE), color)

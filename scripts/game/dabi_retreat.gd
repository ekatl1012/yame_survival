class_name DabiRetreat
extends Node2D
## 다비가 물러나는 모습: 불이 꺼지며 주저앉고, 물방울에 싸여 무대 밖으로 떠난다.

const SIT := 0.9
const WRAP := 0.5
const GO := 2.2
const FAR := 260.0
const WATER := Color("3f7cf0")

var _motion := BossMotion.new(BossDabi.MOVES, BossMotion.ROWS.dabi)
var _side := 1.0
var _age := 0.0
var _from := Vector2.INF


func _init(is_left: bool) -> void:
	z_index = -2 # 연출의 아래, 사람들과 같은 높이
	_side = 1.0 if is_left else -1.0
	_motion.flip_h = is_left
	add_child(_motion)


func _process(delta: float) -> void:
	if _from == Vector2.INF:
		_from = position
	_age += delta
	_motion.hold("sink")
	_motion.step(delta, false)
	var gone := maxf(_age - SIT - WRAP, 0.0)
	var part := gone / GO
	position = _from + Vector2(_side * FAR * part * part, -46.0 * sqrt(part) + sin(_age * 4.0) * 2.0 * part).round()
	modulate.a = 1.0 - smoothstep(0.7, 1.0, part)
	queue_redraw()
	if part >= 1.0:
		queue_free()


func _draw() -> void:
	var size := clampf((_age - SIT) / WRAP, 0.0, 1.0)
	if size <= 0.0:
		return
	var middle := Vector2(0, -13)
	draw_circle(middle, 23.0 * size, Color(WATER, 0.25))
	for i in 56:
		var at := middle + Vector2.from_angle(TAU * i / 56.0) * 24.0 * size * (1.0 + 0.05 * sin(_age * 8.0 + i * 0.45))
		draw_rect(Rect2(at.round(), Vector2(2, 2)), Color("9cd0ff") if i % 7 else Color.WHITE)
	draw_rect(Rect2((middle + Vector2(-13, -15) * size).round(), Vector2(6, 2)), Color.WHITE)
	draw_rect(Rect2((middle + Vector2(-16, -11) * size).round(), Vector2(2, 5)), Color.WHITE)

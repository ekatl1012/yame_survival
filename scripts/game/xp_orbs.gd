class_name XpOrbs
extends Node2D
## 바닥에 떨어진 경험치. 플레이어가 가까이 가면 딸려 와서 먹힌다.

signal collected(amount: int)

const TEXTURE := preload("res://assets/sprites/orb.png")
const MAX_ORBS := 400

var _orbs: Array[Dictionary] = []


func drop(at: Vector2, amount: int) -> void:
	if _orbs.size() >= MAX_ORBS:
		# 너무 많이 쌓이면 가장 오래된 구슬의 경험치를 새 구슬에 합친다.
		amount += _orbs.pop_front().amount
	var offset := Vector2.from_angle(randf() * TAU) * randf_range(0, 6)
	_orbs.append({"pos": at + offset, "amount": amount, "pull": 0.0})


## 멀리 있는 구슬까지 모두 플레이어에게 딸려 온다.
func gather() -> void:
	for orb in _orbs:
		orb.pull = maxf(orb.pull, 1.0)


func step(target: Vector2, pickup_range: float, delta: float) -> void:
	var total := 0
	for i in range(_orbs.size() - 1, -1, -1):
		var orb := _orbs[i]
		var distance: float = orb.pos.distance_to(target)
		if orb.pull > 0.0 or distance <= pickup_range:
			orb.pull = minf(orb.pull + 700.0 * delta, 600.0)
			orb.pos = orb.pos.move_toward(target, orb.pull * delta)
			if orb.pos.distance_to(target) < 5.0:
				total += orb.amount
				_orbs.remove_at(i)
	queue_redraw()
	if total > 0:
		collected.emit(total)


func _draw() -> void:
	var bob := sin(Time.get_ticks_msec() * 0.005)
	for orb in _orbs:
		var size := 0 if orb.amount < 3 else 1 if orb.amount < 10 else 2
		draw_texture_rect_region(TEXTURE, Rect2(orb.pos + Vector2(-5, -5 + bob), Vector2(10, 10)), Rect2(size * 10, 0, 10, 10))

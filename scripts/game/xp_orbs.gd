class_name XpOrbs
extends Node2D
## 바닥에 떨어진 경험치. 플레이어가 가까이 가면 딸려 와서 먹힌다.

signal collected(amount: int)
signal shared(parts: Dictionary) ## 다인전에서 내가 주운 구슬들 {이름: 경험치}

const TEXTURE := preload("res://assets/sprites/orb.png")
const MAX_ORBS := 400

var _orbs: Array[Dictionary] = []
var _taken := {} ## 다인전에서 누군가 이미 주운 구슬의 이름. 주운 것은 모두가 한 번씩 받는다.


## key: 다인전에서 모두가 같은 구슬을 알아보는 이름
func drop(at: Vector2, amount: int, key := "") -> void:
	if key != "" and _taken.has(key):
		return
	var parts := {key: amount} if key != "" else {}
	if _orbs.size() >= MAX_ORBS:
		# 너무 많이 쌓이면 가장 오래된 구슬의 경험치를 새 구슬에 합친다.
		var oldest: Dictionary = _orbs.pop_front()
		amount += oldest.amount
		parts.merge(oldest.get("parts", {})) # 전에 저장한 판의 구슬에는 없다.
	var offset := Vector2.from_angle(randf() * TAU) * randf_range(0, 6)
	_orbs.append({"pos": at + offset, "amount": amount, "pull": 0.0, "parts": parts})


## 멀리 있는 구슬까지 모두 플레이어에게 딸려 온다.
func gather() -> void:
	for orb in _orbs:
		orb.pull = maxf(orb.pull, 1.0)


func step(target: Vector2, pickup_range: float, delta: float) -> void:
	var total := 0
	var taken := {}
	for i in range(_orbs.size() - 1, -1, -1):
		var orb := _orbs[i]
		var distance: float = orb.pos.distance_to(target)
		if orb.pull > 0.0 or distance <= pickup_range:
			orb.pull = minf(orb.pull + 700.0 * delta, 600.0)
			orb.pos = orb.pos.move_toward(target, orb.pull * delta)
			if orb.pos.distance_to(target) < 5.0:
				total += orb.amount
				taken.merge(orb.get("parts", {}))
				_orbs.remove_at(i)
	queue_redraw()
	if total > 0:
		collected.emit(total)
	if not taken.is_empty():
		_taken.merge(taken)
		shared.emit(taken)


## 다른 사람이 주웠다. 아직 받지 않은 것만 받는다.
func take_from_other(parts: Dictionary) -> void:
	var total := 0
	for key: String in parts:
		if _taken.has(key):
			continue
		_taken[key] = parts[key]
		total += parts[key]
		for i in range(_orbs.size() - 1, -1, -1):
			if _orbs[i].get("parts", {}).has(key):
				_orbs[i].amount -= _orbs[i].parts[key]
				_orbs[i].parts.erase(key)
				if _orbs[i].amount <= 0:
					_orbs.remove_at(i)
				break
	if total > 0:
		collected.emit(total)


## 경쟁전: 다른 사람이 먼저 주웠다. 그 구슬은 사라진다.
func vanish(parts: Dictionary) -> void:
	_taken.merge(parts)
	for orb in _orbs:
		for key: String in parts:
			if orb.get("parts", {}).has(key):
				orb.amount -= orb.parts[key]
				orb.parts.erase(key)
	_orbs = _orbs.filter(func(orb): return orb.amount > 0)


func _draw() -> void:
	var bob := sin(Time.get_ticks_msec() * 0.005)
	for orb in _orbs:
		var size := 0 if orb.amount < 3 else 1 if orb.amount < 10 else 2
		draw_texture_rect_region(TEXTURE, Rect2(orb.pos + Vector2(-5, -5 + bob), Vector2(10, 10)), Rect2(size * 10, 0, 10, 10))

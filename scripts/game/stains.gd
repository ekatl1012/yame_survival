class_name Stains
extends Node2D
## 바닥에 한동안 남아 밟은 우리 편을 다치게 하는 자리: 시테러의 명흔과 아르가네스의 푸른 불길.

signal added(method: String, args: Array) ## 다인전에서 다른 화면에도 같은 자리를 남긴다.

const PATCH := preload("res://assets/sprites/stain.png") ## 지름 40의 얼룩 네 가지
const PATCH_SIZE := 40.0
const TICK := 1.0
const FIRST_TICK := 0.3 ## 밟자마자 다치지는 않는다.
const FADE := 0.8
const FIRE_COLORS: Array[Color] = [Color("1c4cc0"), Color("3a8cff"), Color("a8e0ff")]

var danger: Danger

var _patches: Array[Dictionary] = [] ## 명흔. {center, radius, left, look, damage}
var _fires: Array[Dictionary] = [] ## {shape, from, to, half_width, left, damage}
var _waits := {} ## 밟고 있는 우리 편 -> 다음에 다칠 때까지
var _time := 0.0


func _init(new_danger: Danger) -> void:
	danger = new_danger
	z_index = -6


## 붉게 예고한 뒤 명흔을 남긴다. damage는 1초마다 입는 피해.
func add_patch(at: Vector2, radius: float, damage: float) -> void:
	added.emit("add_patch", [at, radius, damage])
	danger.warn_circle(null, at, radius, Balance.STAIN_WARNING, func(_fighters: Array[Fighter]):
		_patches.append({"center": at, "radius": radius, "left": Balance.STAIN_TIME, "look": randi() % 4, "damage": damage})
		if _patches.size() > Balance.STAIN_MAX:
			_patches.pop_front())


func add_fire(from: Vector2, to: Vector2, half_width: float, time: float, damage: float) -> void:
	added.emit("add_fire", [from, to, half_width, time, damage])
	_fires.append({"shape": DangerShape.line(from, to, half_width), "from": from, "to": to, "half_width": half_width, "left": time, "damage": damage})


## 명흔 위인지
func covers(at: Vector2) -> bool:
	return _patches.any(func(patch): return patch.center.distance_to(at) <= patch.radius)


func clear() -> void:
	_patches.clear()
	_fires.clear()
	_waits.clear()
	danger.clear(null)
	queue_redraw()


func step(delta: float, fighters: Array[Fighter]) -> void:
	if _patches.is_empty() and _fires.is_empty():
		return
	_time += delta
	for spot in _patches + _fires:
		spot.left -= delta
	_patches = _patches.filter(func(patch): return patch.left > 0.0)
	_fires = _fires.filter(func(fire): return fire.left > 0.0)
	for fighter in fighters:
		_burn(fighter, delta)
	queue_redraw()


func _burn(fighter: Fighter, delta: float) -> void:
	var damage := 0.0
	var on_patch := false
	for patch in _patches:
		if patch.center.distance_to(fighter.position) <= patch.radius:
			damage = maxf(damage, patch.damage)
			on_patch = true
	for fire in _fires:
		if fire.shape.has(fighter.position):
			damage = maxf(damage, fire.damage)
	if damage <= 0.0:
		_waits.erase(fighter)
		return
	_waits[fighter] = _waits.get(fighter, FIRST_TICK) - delta
	if _waits[fighter] > 0.0:
		return
	_waits[fighter] = TICK
	if fighter is Player:
		(fighter as Player).vector.in_fire = not on_patch
		(fighter as Player).by_sea = on_patch
	if fighter.seep(damage) and on_patch:
		fighter.add_nerve(Balance.STAIN_NERVE)
	if fighter is Player:
		(fighter as Player).vector.in_fire = false
		(fighter as Player).by_sea = false


func _draw() -> void:
	for patch in _patches:
		var size: Vector2 = Vector2.ONE * patch.radius * 2.0
		var alpha := clampf(patch.left / FADE, 0.0, 1.0)
		draw_texture_rect_region(PATCH, Rect2((patch.center - size / 2.0).round(), size), Rect2(patch.look * PATCH_SIZE, 0, PATCH_SIZE, PATCH_SIZE), Color(1, 1, 1, alpha))
		for i in 4: # 떠오르는 푸른 알갱이
			var t := fposmod(_time * 0.6 + i * 0.25, 1.0)
			var at: Vector2 = patch.center + Vector2.from_angle(i * 2.1 + patch.look) * patch.radius * 0.6 + Vector2(0, -t * 9.0)
			draw_rect(Rect2(at.round(), Vector2.ONE), Color("8aa8ff", alpha * (1.0 - t)))
	for fire in _fires:
		_draw_fire(fire)


func _draw_fire(fire: Dictionary) -> void:
	var alpha := clampf(fire.left / FADE, 0.0, 1.0)
	var way: Vector2 = fire.from.direction_to(fire.to)
	var length: float = fire.from.distance_to(fire.to)
	for i in int(length / 2.5):
		var side := sin(i * 12.9898) * 43758.5453
		side = (side - floorf(side)) * 2.0 - 1.0
		var flicker := 0.5 + 0.5 * sin(_time * 11.0 + i * 1.7)
		var at: Vector2 = fire.from + way * i * 2.5 + way.orthogonal() * side * fire.half_width * 0.9
		var tall := roundf((3.0 + 6.0 * flicker) * (1.0 - 0.4 * absf(side)))
		for step_up in 3:
			var part := roundf(tall * (1.0 - step_up * 0.3))
			var wide := 4.0 - step_up
			draw_rect(Rect2((at + Vector2(-wide / 2.0, -part)).round(), Vector2(wide, part)), Color(FIRE_COLORS[step_up], alpha))

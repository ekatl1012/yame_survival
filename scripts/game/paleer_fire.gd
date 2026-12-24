class_name PaleerFire
extends Node2D
## 다비가 바닥에 남긴 불: 불길 걷기의 불길과 겁화의 불바다. 닿아 있으면 조금씩 다친다.

const FLAME := preload("res://assets/effects/paleer_flame.png") ## 일렁이는 불꽃 네 장면
const FRAMES := 4
const STEP := 0.11
const SEA_GAP := 15.0 ## 불바다의 불꽃 사이
const FADE := 0.35

var sea := {} ## 불바다 {center, radius, spots, burns, left}. burns면 닿아 있는 동안 다친다.

var _boss: BossDabi
var _flames: Array[Dictionary] = [] ## {at, left, radius, hand}
var _waits := {} ## 닿은 우리 편 -> 다음에 다칠 때까지
var _time := 0.0


func _init(boss: BossDabi) -> void:
	_boss = boss
	z_as_relative = false
	z_index = -4 # 예고보다 위, 사람들보다 아래


func add(at: Vector2, time: float, radius: float) -> void:
	var hand := _boss.danger.add_moving_circle(at, radius)
	hand.warned = false
	_flames.append({"at": at, "left": time, "radius": radius, "hand": hand})


## 불바다를 radius까지 넓힌다.
func spread(center: Vector2, radius: float) -> void:
	var spots: Array[Vector2] = []
	var ring := 0.0
	while ring <= radius - 6.0:
		var count := maxi(roundi(TAU * ring / SEA_GAP), 1)
		for i in count:
			spots.append(center + Vector2.from_angle(TAU * i / count + ring) * ring)
		ring += SEA_GAP
	spots.sort_custom(func(a, b): return a.y < b.y)
	sea = {"center": center, "radius": radius, "spots": spots, "burns": false, "left": INF}


## 불바다를 거둔다.
func calm() -> void:
	if not sea.is_empty():
		sea.left = minf(sea.left, FADE)
		sea.burns = false


## 조건에 맞는 자리의 불을 끈다.
func douse(is_wet: Callable) -> void:
	for flame in _flames.duplicate():
		if is_wet.call(flame.at):
			_drop(flame)
			_boss._effects.play("paleer_steam", flame.at, 0.0, 0.35)
	if not sea.is_empty():
		sea.spots = sea.spots.filter(func(at): return not is_wet.call(at))


func clear() -> void:
	for flame in _flames.duplicate():
		_drop(flame)


func _drop(flame: Dictionary) -> void:
	_boss.danger.remove_moving(flame.hand)
	_flames.erase(flame)


func _exit_tree() -> void:
	clear()


func step(delta: float) -> void:
	for flame in _flames.duplicate():
		flame.left -= delta
		if flame.left <= 0.0:
			_drop(flame)
	if not sea.is_empty():
		sea.left -= delta
		if sea.left <= 0.0:
			sea = {}
	for fighter in _boss._fighters():
		_waits[fighter] = maxf(_waits.get(fighter, 0.0) - delta, 0.0)
		if _waits[fighter] <= 0.0 and _touches(fighter.position) and not (fighter == _boss._player and _boss._player.is_hidden()):
			_waits[fighter] = Balance.DBOSS_FIRE_TICK
			_boss.singe(fighter, Balance.DBOSS_FIRE_POWER)


func _touches(at: Vector2) -> bool:
	return _flames.any(func(flame): return flame.at.distance_to(at) <= flame.radius) \
			or not sea.is_empty() and sea.burns and sea.spots.any(func(spot): return spot.distance_to(at) <= SEA_GAP * 0.8)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if not sea.is_empty():
		for i in sea.spots.size():
			_draw_flame(sea.spots[i], i, minf(sea.left / FADE, 1.0), 1.0)
	for i in _flames.size():
		_draw_flame(_flames[i].at, i, clampf(_flames[i].left / FADE, 0.0, 1.0), _flames[i].radius / Balance.DBOSS_TRAIL_RADIUS)


func _draw_flame(at: Vector2, turn: int, part: float, size: float) -> void:
	var cell := Vector2(FLAME.get_width() / float(FRAMES), FLAME.get_height())
	var frame := (int(_time / STEP) + turn * 3) % FRAMES
	var shown := (cell * size * Vector2(1.0, part)).round()
	draw_texture_rect_region(FLAME, Rect2((at + Vector2(-shown.x / 2.0, 7.0 - shown.y)).round(), shown), Rect2(Vector2(frame * cell.x, 0), cell))

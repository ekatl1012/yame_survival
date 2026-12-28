class_name GhostFleet
extends Node2D
## 유령 함대의 배와 포탄, 파천살-삼연의 폭풍을 그린다. 맞히는 일은 부른 쪽이 한다.
## 플레이어와 보스가 하나씩 가지고, 다인전에서는 받은 목록을 그대로 그린다.

const SHIP := preload("res://assets/sprites/chh_ship.png")
const SHIP_SIZE := Vector2(112, 128)
const SHIP_FOOT := Vector2(46, 110) ## 물에 닿는 자리
const MUZZLE := Vector2(44, -23) ## 물에 닿는 자리에서 포구까지. 오른쪽을 볼 때
const BALL := preload("res://assets/sprites/chh_ball.png")
const BALL_SIZE := Vector2(32, 32)
const BALL_MIDDLE := Vector2(20, 16)
const STORM := preload("res://assets/sprites/chh_storm.png")
const STORM_SIZE := Vector2(144, 144)
const STORM_FOOT := Vector2(72, 118)
const STORM_FRAMES := 8
const RISE := 0.4 ## 떠오르는 데 걸리는 시간(초)
const SMOKE := 0.24 ## 쏘는 장면
const SINK := 0.55 ## 사라지는 시간
const FOE := Color(0.82, 0.72, 0.86) ## 보스의 배와 폭풍. 내 것과 헷갈리지 않게 가라앉힌다.

var is_foe := false
var ships: Array = [] ## [나온 자리, 쏠 때의 자리, 왼쪽을 보는지, 나온 때, 쏘는 때, 모양]
var balls: Array = [] ## [포구, 닿는 자리, 쏜 때, 닿는 때]
var storms: Array = [] ## [자리, 생긴 때, 걷히는 때, 눈이 열려 있는지]
var clock := 0.0

var _was_drawn := false


func _init(foe := false) -> void:
	is_foe = foe
	top_level = true
	z_as_relative = false
	z_index = -1 # 배와 폭풍이 사람과 적을 가리지 않는다.


func step(delta: float) -> void:
	clock += delta
	ships = _kept(ships, func(ship): return ship[4] + SMOKE + SINK)
	balls = _kept(balls, func(ball): return ball[3])
	storms = _kept(storms, func(storm): return storm[2])
	refresh()


## 끝난 것이 있을 때만 새 목록을 만든다. 다인전에서 달라진 것만 보내기 때문이다.
func _kept(list: Array, ends: Callable) -> Array:
	return list.filter(func(one): return ends.call(one) > clock) if list.any(func(one): return ends.call(one) <= clock) else list


func refresh() -> void:
	var is_busy := not (ships.is_empty() and balls.is_empty() and storms.is_empty())
	if is_busy or _was_drawn:
		queue_redraw()
	_was_drawn = is_busy


## 배를 한 척 띄운다. wait초 뒤에 to에서 쏜다.
func launch(from: Vector2, to: Vector2, is_left: bool, wait: float) -> void:
	ships.append([from.round(), to.round(), is_left, clock, clock + wait, ships.size() % 2])


## 포탄이 닿기까지 걸리는 시간(초)을 돌려준다.
func shoot(from: Vector2, to: Vector2, time := 0.0) -> float:
	if time <= 0.0:
		time = maxf(from.distance_to(to) / Balance.CHH_FLEET_SPEED, 0.05)
	balls.append([from, to, clock, clock + time])
	return time


func raise_storm(at: Vector2, time: float, is_open := true) -> void:
	storms.append([at.round(), clock, clock + time, is_open])


func clear() -> void:
	ships = []
	balls = []
	storms = []
	queue_redraw()


static func muzzle(ship: Array) -> Vector2:
	return ship[1] + MUZZLE * Vector2(-1.0 if ship[2] else 1.0, 1.0)


func _draw() -> void:
	var tint := FOE if is_foe else Color.WHITE
	var hull := Color(tint, 1.0 if is_foe else 0.72) # 열두 척이 겹쳐도 뒤의 적이 보이게 한다.
	var order := ships.duplicate()
	order.sort_custom(func(a, b): return a[1].y < b[1].y)
	for ship: Array in order:
		_put(SHIP, SHIP_SIZE, SHIP_FOOT, Vector2i(_ship_frame(ship), ship[5]), _ship_at(ship), ship[2], hull)
	for ball: Array in balls:
		var at: Vector2 = ball[0].lerp(ball[1], clampf((clock - ball[2]) / maxf(ball[3] - ball[2], 0.01), 0.0, 1.0))
		draw_set_transform(at.round(), ball[0].angle_to_point(ball[1]))
		draw_texture_rect_region(BALL, Rect2(-BALL_MIDDLE, BALL_SIZE), Rect2(Vector2(int(clock * 16.0) % 4, 0) * BALL_SIZE, BALL_SIZE), tint)
	draw_set_transform(Vector2.ZERO)
	for storm: Array in storms:
		var age := clampf(minf((clock - storm[1]) / 0.25, (storm[2] - clock) / 0.4), 0.0, 1.0)
		var color := tint if storm[3] else tint.darkened(0.45)
		color.a = age * (0.6 if is_foe else 0.9) # 안에 선 사람이 보이게 한다.
		_put(STORM, STORM_SIZE, STORM_FOOT, Vector2i(int(clock * 14.0) % STORM_FRAMES, 0), storm[0], false, color)


func _put(sheet: Texture2D, size: Vector2, foot: Vector2, frame: Vector2i, at: Vector2, is_left: bool, tint: Color) -> void:
	draw_set_transform(at.round(), 0.0, Vector2(-1.0 if is_left else 1.0, 1.0))
	draw_texture_rect_region(sheet, Rect2(-foot, size), Rect2(Vector2(frame) * size, size), tint)
	draw_set_transform(Vector2.ZERO)


func _ship_at(ship: Array) -> Vector2:
	var ready_at: float = ship[4] - 0.12
	return ship[0].lerp(ship[1], smoothstep(ship[3] + RISE * 0.6, maxf(ready_at, ship[3] + RISE), clock))


func _ship_frame(ship: Array) -> int:
	if clock < ship[4]:
		var age: float = clock - ship[3]
		return int(age / RISE * 5.0) if age < RISE else 5 + int(ship[4] - clock < 0.12)
	var after: float = clock - ship[4]
	return 7 + int(after / SMOKE * 3.0) if after < SMOKE else mini(10 + int((after - SMOKE) / SINK * 6.0), 15)

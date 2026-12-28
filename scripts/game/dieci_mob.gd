class_name DieciMob
extends Enemy
## 리케가 보스인 T사의 몹, 디에치 협회 다섯 과. 과마다 주먹파(fist)와 열쇠파(key)가 있다.
## 6과는 한 번, 5과는 넓게 또는 두 번, 4과는 달려들거나 뛰어들어 치고, 3과와 2과는 유물을 다룬다.

signal played(sheet: String, at: Vector2, angle: float, size: float) ## 연출을 보여준다.

enum Pose { WALK, STEP, READY, STRIKE }

const SHEETS := {
	"dieci_6_fist": preload("res://assets/sprites/dieci_6_fist.png"),
	"dieci_6_key": preload("res://assets/sprites/dieci_6_key.png"),
	"dieci_5_fist": preload("res://assets/sprites/dieci_5_fist.png"),
	"dieci_5_key": preload("res://assets/sprites/dieci_5_key.png"),
	"dieci_4_fist": preload("res://assets/sprites/dieci_4_fist.png"),
	"dieci_4_key": preload("res://assets/sprites/dieci_4_key.png"),
	"dieci_3_fist": preload("res://assets/sprites/dieci_3_fist.png"),
	"dieci_3_key": preload("res://assets/sprites/dieci_3_key.png"),
	"dieci_2_fist": preload("res://assets/sprites/dieci_2_fist.png"),
	"dieci_2_key": preload("res://assets/sprites/dieci_2_key.png"),
}
## trigger 안에 상대가 들어오면 공격하고, stay보다 가까이 가지는 않는다. push는 맞았을 때 밀리는 정도. warn은 예고(초)
const HABITS := {
	"dieci_6_fist": {"trigger": 40.0, "stay": 25.0, "push": 1.0, "interval": 1.2, "warn": 0.6},
	"dieci_6_key": {"trigger": 60.0, "stay": 42.0, "push": 1.0, "interval": 1.4, "warn": 0.65},
	"dieci_5_fist": {"trigger": 42.0, "stay": 25.0, "push": 0.9, "interval": 1.5, "warn": 0.6},
	"dieci_5_key": {"trigger": 56.0, "stay": 38.0, "push": 0.9, "interval": 1.7, "warn": 0.75},
	"dieci_4_fist": {"trigger": 105.0, "stay": 60.0, "push": 0.6, "interval": 1.9, "warn": 0.7},
	"dieci_4_key": {"trigger": 130.0, "stay": 60.0, "push": 0.6, "interval": 2.1, "warn": 0.85},
	"dieci_3_fist": {"trigger": 54.0, "stay": 30.0, "push": 0.4, "interval": 2.2, "warn": 0.8},
	"dieci_3_key": {"trigger": 205.0, "stay": 155.0, "push": 0.6, "interval": 2.4, "warn": RELIC_TIME},
	"dieci_2_fist": {"trigger": 145.0, "stay": 60.0, "push": 0.2, "interval": 2.6, "warn": 0.75},
	"dieci_2_key": {"trigger": 190.0, "stay": 130.0, "push": 0.2, "interval": 2.8, "warn": RELIC_TIME},
}
const JAB := Vector2(46, 42) ## 주먹: 거리, 각도의 절반
const THRUST := Vector2(68, 7) ## 열쇠 찌르기: 길이, 폭의 절반
const SWEEP := Vector2(64, 75) ## 열쇠 휘두르기: 거리, 각도의 절반
const RUSH := Vector2(120, 10) ## 돌진 주먹: 길이, 폭의 절반
const RUSH_FAR := Vector2(150, 12) ## 2과의 돌진
const RUSH_SPEED := 620.0
const SLAM := 40.0 ## 뛰어들어 내려치기의 반지름
const QUAKE := 62.0 ## 유물 건틀릿으로 땅을 치는 반지름
const QUAKE_RING := 112.0 ## 뒤이어 퍼지는 고리의 바깥
const RELIC := 40.0
const RELIC_TIME := 0.95 ## 유물이 열리기까지. 연출 dieci_relic의 길이와 같다.
const RUSH_DRAWN := 142.0 ## 그림에 그려진 돌진의 길이
const ON_FLOOR: Array[String] = ["dieci_slam", "dieci_quake", "dieci_ring", "dieci_relic", "dieci_open"] ## 캐릭터의 아래에 그리는 연출
const STRIKE_TIME := 0.25
const CHEST := Vector2(0, -10)
const LEAP_TIME := 0.34 ## 뛰어드는 시간과 높이. 내려서는 때에 공격이 떨어진다.
const LEAP_RISE := 40.0
const LEAP_SHORT := 18.0 ## 상대에게서 이만큼 떨어져 내려선다.
const LOST := ["dieci_6_fist", "dieci_6_key", "dieci_5_fist", "dieci_5_key", "dieci_3_key"] ## 밀려나면 공격이 끊긴다.

var kind := ""

var _habit := {}
var _wait := randf_range(0.4, 1.0)
var _time := randf() * 4.0
var _strike := 0.0
var _way := Vector2.RIGHT
var _goal := Vector2.INF ## 돌진이 멈출 자리
var _landing := Vector2.INF ## 뛰어들 자리. 아직 뛰기 전이다.
var _leap := 0.0 ## 땅에 닿을 때까지
var _leap_from := Vector2.ZERO
var _next: Array[Callable] = [] ## 이어지는 공격
var _relics := 0 ## 더 놓을 유물
var _relic_wait := 0.0
var _rest := 0.0 ## 큰 공격을 마치고 멈춰 있는 시간
var _will_rest := false


func _init(new_kind: String, wave: int) -> void:
	kind = new_kind
	super(Balance.dieci_stats(kind, wave), SHEETS[kind], Pose.size())
	_habit = HABITS[kind]
	_sprite.offset = Vector2(0, 3 - _sprite.texture.get_height() / 2.0)


func body() -> Array[Vector2]:
	var points := super()
	points.append(position + Vector2(0, -22))
	return points


func is_charging() -> bool:
	return _goal != Vector2.INF


func charge_way() -> Vector2:
	return position.direction_to(_goal) if is_charging() else Vector2.ZERO


func veer(by: Vector2) -> void:
	if is_charging():
		_goal += by


func bump() -> void:
	_goal = Vector2.INF


## 내달리는 동안에는 상대를 지나쳐 간다.
func keep_off(target: Fighter) -> void:
	if not is_charging():
		super(target)


func is_airborne() -> bool:
	return _leap > 0.0


func is_winding() -> bool:
	return super() or _relics > 0


func chase(target: Fighter, delta: float) -> void:
	position += knockback * _habit.push * delta
	knockback = knockback.move_toward(Vector2.ZERO, FRICTION * delta)
	_strike = maxf(_strike - delta, 0.0)
	if not _tick(delta):
		_settle()
		_sprite.frame = Pose.READY
		return
	if _relics > 0:
		_relic_wait -= delta
		if _relic_wait <= 0.0:
			_relics -= 1
			_relic_wait = Balance.DIECI_RELIC_GAP
			_aim(target)
			_open_relic(target.position, Balance.DIECI_RELIC_POWER)
	if _leap > 0.0:
		_step_leap(delta)
		return
	if is_charging():
		_rush(delta)
		return
	var left := danger.left(self)
	if left > 0.0:
		_sprite.frame = Pose.READY
		if _landing != Vector2.INF and left <= LEAP_TIME:
			_spring()
		return
	_landing = Vector2.INF
	if _strike > 0.0:
		_sprite.frame = Pose.STRIKE
		return
	if not _next.is_empty():
		_aim(target)
		_next.pop_front().call()
		return
	if _will_rest:
		_will_rest = false
		_rest = Balance.DIECI_REST
	if _rest > 0.0:
		_rest -= delta
		_sprite.frame = Pose.WALK
		return
	_walk(target, delta)


func _walk(target: Fighter, delta: float) -> void:
	_time += delta * 6.0 * pace()
	_sprite.frame = int(_time) % 2
	_wait -= delta * pace() * haste
	_aim(target)
	var distance := target.position.distance_to(position)
	if distance > _habit.stay:
		position += _way * speed * pace() * delta
	if _wait <= 0.0 and distance <= _habit.trigger:
		_wait = _habit.interval
		_attack(target)


func _aim(target: Fighter) -> void:
	var gap := target.position - position
	if gap != Vector2.ZERO:
		_way = gap.normalized()
	if absf(_way.x) > 0.1:
		_sprite.flip_h = _way.x < 0.0


## 제어를 잃으면 하던 것을 멈춘다.
func _settle() -> void:
	_goal = Vector2.INF
	_landing = Vector2.INF
	_leap = 0.0
	_next.clear()
	_relics = 0
	_will_rest = false
	_sprite.position = Vector2.ZERO


func flee(from: Vector2, delta: float) -> void:
	_settle()
	super(from, delta)


func betray(prey: Enemy, delta: float) -> bool:
	_settle()
	return super(prey, delta)


func shuffle_to(target: Fighter, delta: float) -> void:
	_settle()
	super(target, delta)


# --- 공격 ---

func _attack(target: Fighter) -> void:
	match kind:
		"dieci_6_fist": _jab(_habit.warn)
		"dieci_6_key": _thrust()
		"dieci_5_fist":
			_jab(_habit.warn)
			_next.append(_jab.bind(Balance.DIECI_AGAIN))
		"dieci_5_key": _sweep()
		"dieci_4_fist": _charge(RUSH)
		"dieci_4_key": _dive(target.position)
		"dieci_3_fist":
			_quake(_habit.warn)
			_next.append(_quake_ring)
		"dieci_3_key": _open_relic(target.position, 1.0)
		"dieci_2_fist":
			_charge(RUSH_FAR)
			_next.append(_quake.bind(Balance.DIECI_AGAIN))
			_will_rest = true
		"dieci_2_key":
			_relics = Balance.DIECI_RELICS
			_relic_wait = 0.0
			_will_rest = true


func _jab(time: float) -> void:
	var from := position
	var way := _way
	_warn(DangerShape.arc(from, way, JAB.x, deg_to_rad(JAB.y)), time, func(): played.emit("dieci_jab", from + CHEST, way.angle(), 1.0))


func _thrust() -> void:
	var from := position
	var way := _way
	_warn(DangerShape.line(from, from + way * THRUST.x, THRUST.y), _habit.warn, func(): played.emit("dieci_thrust", from + CHEST, way.angle(), 1.0))


func _sweep() -> void:
	var from := position
	var way := _way
	_warn(DangerShape.arc(from, way, SWEEP.x, deg_to_rad(SWEEP.y)), _habit.warn, func(): played.emit("dieci_sweep", from + CHEST, way.angle(), 1.0))


func _charge(reach: Vector2) -> void:
	var from := position
	var way := _way
	_warn(DangerShape.line(from, from + way * reach.x, reach.y), _habit.warn, func():
		_goal = from + way * reach.x
		played.emit("dieci_rush", from + CHEST + way * reach.x / 2.0, way.angle(), reach.x / RUSH_DRAWN))


## 상대가 있던 자리로 뛰어들어 내려친다.
func _dive(at: Vector2) -> void:
	_landing = at - position.direction_to(at) * minf(LEAP_SHORT, position.distance_to(at))
	_warn_circle(at, SLAM, _habit.warn, func(): played.emit("dieci_slam", at, 0.0, 1.0))


func _quake(time: float) -> void:
	var at := position
	_warn_circle(at, QUAKE, time, func(): played.emit("dieci_quake", at, 0.0, 1.0))


## 땅을 친 자리의 바깥으로 한 번 더 퍼진다. 안쪽은 안전하다.
func _quake_ring() -> void:
	var at := position
	_warn(DangerShape.ring(at, QUAKE, QUAKE_RING), Balance.DIECI_RING_TIME, func(): played.emit("dieci_ring", at, 0.0, 1.0))


func _open_relic(at: Vector2, power: float) -> void:
	played.emit("dieci_relic", at + Vector2(0, -18), 0.0, 1.0)
	_warn_circle(at, RELIC, RELIC_TIME, func(): played.emit("dieci_open", at, 0.0, 1.0), power)


func _warn(shape: DangerShape, time: float, show: Callable) -> void:
	danger.warn_shape(self, shape, time, _land.bind(show, 1.0))


func _warn_circle(at: Vector2, radius: float, time: float, show: Callable, power := 1.0) -> void:
	danger.warn_circle(self, at, radius, time, _land.bind(show, power))


func _land(fighters: Array[Fighter], show: Callable, power: float) -> void:
	show.call()
	_strike = STRIKE_TIME
	for fighter in fighters:
		fighter.take_damage(damage * power, self)


## 줄의 끝까지 내달린다.
func _rush(delta: float) -> void:
	_strike = STRIKE_TIME
	_sprite.frame = Pose.STRIKE
	position = position.move_toward(_goal, RUSH_SPEED * delta)
	if position == _goal:
		_goal = Vector2.INF


func _spring() -> void:
	_leap_from = position - _landing
	position = _landing
	_landing = Vector2.INF
	_leap = LEAP_TIME
	_sprite.position = _leap_from


func _step_leap(delta: float) -> void:
	_leap = maxf(_leap - delta, 0.0)
	var part := 1.0 - _leap / LEAP_TIME
	_sprite.position = (_leap_from * (1.0 - part) - Vector2(0, sin(part * PI) * LEAP_RISE)).round()
	_sprite.frame = Pose.READY
	if _leap <= 0.0:
		_sprite.position = Vector2.ZERO


func hit(amount: float, push: Vector2) -> bool:
	if push != Vector2.ZERO and kind in LOST:
		danger.clear(self)
		_next.clear()
	return super(amount, push)

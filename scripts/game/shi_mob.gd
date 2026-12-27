class_name ShiMob
extends Enemy
## T사의 몹, 시협회 네 과. 5과는 다가와 짧게 베고, 4과는 한 줄로 돌진하며 베고, 3과는 멀리서 화살을 쏘고 물러난다.
## 2과는 어둠에 숨었다가 상대의 등 뒤에 나타나 두 번 베고, 잠시 멈춘다.

signal played(sheet: String, at: Vector2, angle: float, size: float) ## 연출을 보여준다.

enum Pose { WALK, STEP, READY, STRIKE }

const SHEETS := {
	"shi_5": preload("res://assets/sprites/shi_5.png"),
	"shi_4": preload("res://assets/sprites/shi_4.png"),
	"shi_3": preload("res://assets/sprites/shi_3.png"),
	"shi_2": preload("res://assets/sprites/shi_2.png"),
}
## trigger 안에 상대가 들어오면 공격하고, stay보다 가까이 가지는 않는다. push는 맞았을 때 밀리는 정도. warn은 예고(초)
const HABITS := {
	"shi_5": {"trigger": 46.0, "stay": 27.0, "push": 1.0, "interval": 1.2, "warn": 0.6},
	"shi_4": {"trigger": 100.0, "stay": 60.0, "push": 0.7, "interval": 1.8, "warn": 0.7},
	"shi_3": {"trigger": 205.0, "stay": 160.0, "push": 0.6, "interval": 2.2, "warn": 0.85},
	"shi_2": {"trigger": 170.0, "stay": 60.0, "push": 0.2, "interval": 2.6, "warn": 0.75},
}
const CUT := Vector2(52, 50) ## 베기: 거리, 각도의 절반
const CUT_NEAR := Vector2(60, 60) ## 2과의 베기
const RUSH := Vector2(120, 8) ## 돌진 베기: 길이, 폭의 절반
const RUSH_SPEED := 620.0
const ARROW := Vector2(250, 5)
## 그림에 그려진 크기
const CUT_DRAWN := 52.0
const RUSH_DRAWN := 120.0
const ARROW_DRAWN := 194.0
const STRIKE_TIME := 0.25
const CHEST := Vector2(0, -10)
const HOP_TIME := 0.26 ## 3과가 쏜 뒤 물러나며 뛰는 시간과 높이, 거리
const HOP_RISE := 14.0
const HOP_FAR := 46.0
const SHOW_LEFT := 0.3 ## 숨어서 벨 때, 예고가 이만큼 남으면 모습을 드러낸다.

var kind := ""

var _habit := {}
var _wait := randf_range(0.4, 1.0)
var _time := randf() * 4.0
var _strike := 0.0
var _way := Vector2.RIGHT
var _goal := Vector2.INF ## 돌진이 멈출 자리
var _leap := 0.0 ## 땅에 닿을 때까지
var _leap_from := Vector2.ZERO
var _is_leaving := false ## 쏘고 나서 물러나려는 참이다.
var _is_hidden := false ## 어둠에 숨어 있다. 맞지 않고 보이지 않는다.
var _hide := 0.0 ## 등 뒤로 옮겨 가기까지
var _cuts := 0 ## 등 뒤에서 더 벨 횟수
var _rest := 0.0 ## 두 번 벤 뒤 멈춰 있는 시간


func _init(new_kind: String, wave: int) -> void:
	kind = new_kind
	super(Balance.shi_stats(kind, wave), SHEETS[kind], Pose.size())
	_habit = HABITS[kind]
	_sprite.offset = Vector2(0, 3 - _sprite.texture.get_height() / 2.0)


func body() -> Array[Vector2]:
	if _is_hidden:
		return []
	var points := super()
	points.append(position + Vector2(0, -22))
	return points


func dodges() -> bool:
	return _is_hidden


func is_unseen() -> bool:
	return _is_hidden


## 다인전의 참가자는 숨어 있는지를 방장에게 듣는다.
func is_changed() -> bool:
	return _is_hidden


func change(on: bool) -> void:
	_is_hidden = on
	for part: CanvasItem in [get_child(0), _sprite]: # 그림자와 몸
		part.visible = not on


func can_flee() -> bool:
	return not _is_hidden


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
	return _leap > 0.0 or _hide > 0.0


func chase(target: Fighter, delta: float) -> void:
	position += knockback * _habit.push * delta
	knockback = knockback.move_toward(Vector2.ZERO, FRICTION * delta)
	_strike = maxf(_strike - delta, 0.0)
	if not _tick(delta):
		_settle()
		_sprite.frame = Pose.READY
		return
	if _leap > 0.0:
		_step_leap(delta)
		return
	if _goal != Vector2.INF:
		_rush(delta)
		return
	if _hide > 0.0:
		_step_hide(target, delta)
		return
	var left := danger.left(self)
	if left > 0.0:
		_sprite.frame = Pose.READY
		if _is_hidden and left <= SHOW_LEFT:
			_appear()
		return
	if _is_hidden and _cuts < Balance.SHI_CUTS: # 예고가 거둬졌다.
		_settle()
	if _cuts > 0 and _strike <= 0.0:
		_cut_behind(target)
		return
	if _rest > 0.0:
		_rest -= delta
		_sprite.frame = Pose.STRIKE if _strike > 0.0 else Pose.WALK
		return
	if _is_leaving and _strike <= 0.0:
		_is_leaving = false
		_hop(-_way.rotated(randf_range(-0.5, 0.5)))
		return
	_walk(target, delta)


func _walk(target: Fighter, delta: float) -> void:
	_time += delta * 6.0 * pace()
	_sprite.frame = Pose.STRIKE if _strike > 0.0 else int(_time) % 2
	_wait -= delta * pace() * haste
	if _strike > 0.0:
		return
	_aim(target)
	var distance := target.position.distance_to(position)
	if distance > _habit.stay:
		position += _way * speed * pace() * delta
	if _wait <= 0.0 and distance <= _habit.trigger:
		_wait = _habit.interval
		_attack()


func _aim(target: Fighter) -> void:
	var gap := target.position - position
	if gap != Vector2.ZERO:
		_way = gap.normalized()
	if absf(_way.x) > 0.1:
		_sprite.flip_h = _way.x < 0.0


## 제어를 잃으면 하던 것을 멈추고 모습을 드러낸다.
func _settle() -> void:
	_goal = Vector2.INF
	_leap = 0.0
	_hide = 0.0
	_cuts = 0
	_is_leaving = false
	_sprite.position = Vector2.ZERO
	if _is_hidden:
		_appear()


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

func _attack() -> void:
	var from := position
	var way := _way
	match kind:
		"shi_5": _cut(CUT, _habit.warn)
		"shi_4":
			_warn(DangerShape.line(from, from + way * RUSH.x, RUSH.y), _habit.warn, func():
				_goal = from + way * RUSH.x
				played.emit("shi_rush", from + CHEST + way * RUSH.x / 2.0, way.angle(), RUSH.x / RUSH_DRAWN))
		"shi_3":
			_warn(DangerShape.line(from, from + way * ARROW.x, ARROW.y), _habit.warn, func():
				_is_leaving = true
				played.emit("shi_arrow", from + CHEST + way * ARROW.x / 2.0, way.angle(), ARROW.x / ARROW_DRAWN))
		"shi_2":
			_hide = Balance.SHI_HIDE
			played.emit("shi_veil", position + Vector2(0, -20), 0.0, 1.0)
			change(true)


func _cut(reach: Vector2, time: float) -> void:
	var from := position
	var way := _way
	_warn(DangerShape.arc(from, way, reach.x, deg_to_rad(reach.y)), time, func(): played.emit("shi_slash", from + CHEST, way.angle(), reach.x / CUT_DRAWN))


func _warn(shape: DangerShape, time: float, show: Callable) -> void:
	danger.warn_shape(self, shape, time, func(fighters: Array[Fighter]):
		show.call()
		_strike = STRIKE_TIME
		for fighter in fighters:
			fighter.take_damage(damage, self))


## 줄의 끝까지 내달린다.
func _rush(delta: float) -> void:
	_strike = STRIKE_TIME
	_sprite.frame = Pose.STRIKE
	position = position.move_toward(_goal, RUSH_SPEED * delta)
	if position == _goal:
		_goal = Vector2.INF


## 가볍게 뛰어 물러난다.
func _hop(way: Vector2) -> void:
	_leap_from = -way * HOP_FAR
	position += way * HOP_FAR
	_leap = HOP_TIME
	_sprite.position = _leap_from


func _step_leap(delta: float) -> void:
	_leap = maxf(_leap - delta, 0.0)
	var part := 1.0 - _leap / HOP_TIME
	_sprite.position = (_leap_from * (1.0 - part) - Vector2(0, sin(part * PI) * HOP_RISE)).round()
	_sprite.frame = Pose.STEP
	if _leap <= 0.0:
		_sprite.position = Vector2.ZERO


# --- 2과의 잠행 ---

func _step_hide(target: Fighter, delta: float) -> void:
	_hide = maxf(_hide - delta, 0.0)
	if _hide > 0.0:
		return
	position = target.position - _back_of(target) * Balance.SHI_BEHIND
	_cuts = Balance.SHI_CUTS


## 상대가 보는 쪽. 보는 쪽이 없으면 내가 오던 쪽
func _back_of(target: Fighter) -> Vector2:
	var facing: Variant = target.get("facing")
	return facing.normalized() if facing is Vector2 and facing != Vector2.ZERO else _way


## 첫 번째는 어둠 속에서 예고하고, 두 번째는 다시 겨눠 짧게 예고한다.
func _cut_behind(target: Fighter) -> void:
	_cuts -= 1
	_aim(target)
	_cut(CUT_NEAR, _habit.warn if _is_hidden else Balance.SHI_AGAIN)
	if _cuts <= 0:
		_rest = Balance.SHI_REST


func _appear() -> void:
	change(false)
	played.emit("shi_veil", position + Vector2(0, -20), 0.0, 1.0)


## 5과와 3과는 밀려나면 공격이 끊긴다.
func hit(amount: float, push: Vector2) -> bool:
	if _is_hidden:
		return false
	if push != Vector2.ZERO and kind in ["shi_5", "shi_3"]:
		danger.clear(self)
	return super(amount, push)

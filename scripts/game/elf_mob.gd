class_name ElfMob
extends Enemy
## 엘븐하임의 엘프와 하이엘프. 세계수에서 뛰어내려 와서 빠르게 움직이며 싸운다.
## 검사는 스쳐 지나가며 베고, 궁수는 멀리서 쏘다가 다가가면 뒤로 뛰고, 정령사는 발밑에 바람의 정령을 부른다. 하이엘프는 같은 공격을 더 여러 번 한다.

signal played(sheet: String, at: Vector2, angle: float, size: float) ## 연출을 보여준다.

enum Pose { WALK, STEP, READY, STRIKE }

const SHEETS := {
	"elf_blade": preload("res://assets/sprites/elf_blade.png"),
	"elf_archer": preload("res://assets/sprites/elf_archer.png"),
	"elf_spirit": preload("res://assets/sprites/elf_spirit.png"),
	"high_blade": preload("res://assets/sprites/high_blade.png"),
	"high_archer": preload("res://assets/sprites/high_archer.png"),
	"high_spirit": preload("res://assets/sprites/high_spirit.png"),
}
## trigger 안에 상대가 들어오면 공격하고, stay보다 가까이 가지는 않는다. push는 맞았을 때 밀리는 정도. warn은 예고(초)
const HABITS := {
	"elf_blade": {"trigger": 84.0, "stay": 52.0, "push": 1.0, "interval": 1.5, "warn": 0.6},
	"elf_archer": {"trigger": 170.0, "stay": 128.0, "push": 1.0, "interval": 2.0, "warn": 0.8},
	"elf_spirit": {"trigger": 155.0, "stay": 116.0, "push": 0.9, "interval": 2.4, "warn": 0.9},
	"high_blade": {"trigger": 92.0, "stay": 56.0, "push": 0.4, "interval": 1.9, "warn": 0.65},
	"high_archer": {"trigger": 180.0, "stay": 132.0, "push": 0.4, "interval": 2.3, "warn": 0.9},
	"high_spirit": {"trigger": 165.0, "stay": 120.0, "push": 0.4, "interval": 2.7, "warn": 0.9},
}
const DASH := Vector2(104, 8) ## 스쳐 베기: 길이, 폭의 절반
const ARROW := Vector2(210, 5)
const FAN := 15.0 ## 하이엘프 궁수의 화살 사이의 각도
const GUST := 25.0 ## 바람의 정령이 내려앉는 원
const GUST_FAR := 44.0 ## 하이엘프 정령사가 부르는 정령들 사이의 거리
const GUST_GAP := 0.25
## 그림에 그려진 크기
const SLASH_DRAWN := 88.0
const ARROW_DRAWN := 154.0
const GUST_DRAWN := 32.0
const STRIKE_TIME := 0.25
const CHEST := Vector2(0, -10)
const FALL_TIME := 0.7 ## 세계수에서 뛰어내리는 시간(초)
const FALL_RISE := 46.0 ## 뛰어내리기 전에 솟는 높이
const HOP_TIME := 0.26
const HOP_RISE := 15.0
const HOP_FAR := 46.0
const HOP_WAIT := 2.6 ## 물러나며 뛴 뒤 다시 뛸 때까지
const CLOSE := 66.0 ## 궁수와 정령사는 상대가 이보다 가까우면 뒤로 뛴다.

var kind := ""

var _habit := {}
var _wait := randf_range(0.4, 1.0)
var _hop_wait := 0.0
var _time := randf() * 4.0
var _strike := 0.0
var _way := Vector2.RIGHT
var _again := 0 ## 이어서 더 벨 횟수
var _leap := 0.0 ## 땅에 닿을 때까지
var _leap_time := 1.0
var _leap_from := Vector2.ZERO ## 뛰기 시작한 자리. 내려앉을 자리에서 잰다.
var _is_falling := false ## 세계수에서 뛰어내리는 중. 땅에 닿기 전에는 맞지 않는다.


func _init(new_kind: String, wave: int) -> void:
	kind = new_kind
	super(Balance.elf_stats(kind, wave), SHEETS[kind], Pose.size())
	_habit = HABITS[kind]
	_sprite.offset = Vector2(0, 3 - _sprite.texture.get_height() / 2.0)


func body() -> Array[Vector2]:
	if _is_falling:
		return []
	var points := super()
	points.append(position + Vector2(0, -22))
	return points


func is_airborne() -> bool:
	return _leap > 0.0


func dodges() -> bool:
	return _is_falling


## 다인전의 참가자는 뛰어내리는 중인지를 방장에게 듣는다.
func is_changed() -> bool:
	return _is_falling


func change(on: bool) -> void:
	_is_falling = on


func can_flee() -> bool:
	return not _is_falling


## 가지 위(from)에서 지금 자리로 뛰어내린다.
func fall_from(from: Vector2) -> void:
	danger.clear(self)
	_is_falling = true
	_again = 0
	z_index = 2 # 수관보다 앞에서 뛰어내린다.
	_jump(from, FALL_TIME)


func _jump(from: Vector2, time: float) -> void:
	_leap = time
	_leap_time = time
	_leap_from = from - position
	_sprite.position = _leap_from
	if absf(_leap_from.x) > 4.0:
		_sprite.flip_h = _leap_from.x > 0.0


func chase(target: Fighter, delta: float) -> void:
	_strike = maxf(_strike - delta, 0.0)
	if _leap > 0.0:
		_step_leap(delta)
		return
	position += knockback * _habit.push * delta
	knockback = knockback.move_toward(Vector2.ZERO, FRICTION * delta)
	_hop_wait -= delta
	if not _tick(delta) or danger.left(self) > 0.0:
		_sprite.frame = Pose.READY
		return
	_walk(target, delta)


func _step_leap(delta: float) -> void:
	_tick(delta)
	_leap = maxf(_leap - delta, 0.0)
	var part := 1.0 - _leap / _leap_time
	var rise := FALL_RISE if _is_falling else HOP_RISE
	_sprite.position = (_leap_from * (1.0 - part) - Vector2(0, sin(part * PI) * rise)).round()
	_sprite.frame = Pose.STEP
	if _leap > 0.0:
		return
	_sprite.position = Vector2.ZERO
	z_index = 0
	if _is_falling:
		_is_falling = false
		played.emit("elf_land", position, 0.0, 1.0)


## 제어를 잃으면 뛰던 것을 멈추고 땅에 선다.
func _settle() -> void:
	_leap = 0.0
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


## 땅 위에서 가볍게 뛰어 자리를 옮긴다.
func _hop(way: Vector2) -> void:
	var from := position
	position += way * HOP_FAR
	_jump(from, HOP_TIME)


func _walk(target: Fighter, delta: float) -> void:
	_time += delta * 6.0 * pace()
	_sprite.frame = Pose.STRIKE if _strike > 0.0 else int(_time) % 2
	_wait -= delta * pace() * haste
	if _strike > 0.0:
		return
	var gap := target.position - position
	if gap != Vector2.ZERO:
		_way = gap.normalized()
	if absf(_way.x) > 0.1:
		_sprite.flip_h = _way.x < 0.0
	if _again > 0:
		_again -= 1
		_dash()
		return
	var distance := gap.length()
	if _is_ranged() and distance < CLOSE and _hop_wait <= 0.0:
		_hop_wait = HOP_WAIT
		_hop(-_way.rotated(randf_range(-0.6, 0.6)))
		return
	if distance > _habit.stay:
		position += _way * speed * pace() * delta
	if _wait <= 0.0 and distance <= _habit.trigger:
		_wait = _habit.interval
		_attack(target)


func _is_high() -> bool:
	return kind.begins_with("high")


func _is_ranged() -> bool:
	return not kind.ends_with("blade")


func _attack(target: Fighter) -> void:
	match kind.get_slice("_", 1):
		"blade":
			_again = 1 if _is_high() else 0
			_dash()
		"archer": _shoot()
		"spirit": _call_winds(target)


func _sheet(name: String) -> String:
	return ("high_" if _is_high() else "elf_") + name


## 상대를 지나쳐 가며 벤다.
func _dash() -> void:
	var from := position
	var to := from + _way * DASH.x
	var way := _way
	_warn(DangerShape.line(from, to, DASH.y), _habit.warn * (0.75 if _again == 0 and _is_high() else 1.0), func():
		position = to
		_jump(from, HOP_TIME * 0.6)
		played.emit(_sheet("slash"), from.lerp(to, 0.5) + CHEST, way.angle(), DASH.x / SLASH_DRAWN))


func _shoot() -> void:
	var from := position
	var count := 3 if _is_high() else 1
	for i in count:
		var way := _way.rotated(deg_to_rad(FAN) * (i - (count - 1) / 2.0))
		_warn(DangerShape.line(from, from + way * ARROW.x, ARROW.y), _habit.warn, func(): played.emit(_sheet("arrow"), from + CHEST + way * ARROW.x / 2.0, way.angle(), ARROW.x / ARROW_DRAWN))


## 바람의 정령이 상대의 발밑에 내려앉는다. 하이엘프는 잇달아 셋을 부른다.
func _call_winds(target: Fighter) -> void:
	var side := Vector2.from_angle(randf() * TAU) * GUST_FAR
	for i in 3 if _is_high() else 1:
		var at: Vector2 = target.position + [Vector2.ZERO, side, -side][i]
		_warn(DangerShape.circle(at, GUST), _habit.warn + GUST_GAP * i, func(): played.emit(_sheet("wind"), at + Vector2(0, -4), 0.0, GUST / GUST_DRAWN))


func _warn(shape: DangerShape, time: float, show: Callable) -> void:
	danger.warn_shape(self, shape, time, func(fighters: Array[Fighter]):
		show.call()
		_strike = STRIKE_TIME
		for fighter in fighters:
			fighter.take_damage(damage, self))


## 엘프는 밀려나면 공격이 끊긴다. 하이엘프는 끊기지 않는다.
func hit(amount: float, push: Vector2) -> bool:
	if _is_falling:
		return false
	if push != Vector2.ZERO and not _is_high():
		danger.clear(self)
	return super(amount, push)

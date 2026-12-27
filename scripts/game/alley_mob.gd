class_name AlleyMob
extends Enemy
## 홍원의 몹: 홍원 방랑 무사, 비도꾼, 뒤틀림(등롱, 강시, 사자탈), 홍원 방랑 검객.

signal burst(at: Vector2) ## 등롱이 터진다.

enum Pose { WALK, STEP, READY, STRIKE }

const SHEETS := {
	"rat": preload("res://assets/sprites/fin_rat.png"),
	"dart": preload("res://assets/sprites/fin_dart.png"),
	"lamp": preload("res://assets/sprites/fin_lamp.png"),
	"jiangshi": preload("res://assets/sprites/fin_jiangshi.png"),
	"lion": preload("res://assets/sprites/fin_lion.png"),
	"chief": preload("res://assets/sprites/fin_chief.png"),
}
## trigger 안에 상대가 들어오면 공격하고, stay보다 가까이 가지는 않는다. push는 맞았을 때 밀리는 정도
const HABITS := {
	"rat": {"trigger": 28.0, "stay": 23.0, "push": 1.0, "interval": 0.7},
	"dart": {"trigger": 125.0, "stay": 95.0, "push": 1.0, "interval": 1.4},
	"lamp": {"trigger": 26.0, "stay": 18.0, "push": 0.6, "interval": 0.5},
	"jiangshi": {"trigger": 90.0, "stay": 18.0, "push": 0.0, "interval": 1.0},
	"lion": {"trigger": 120.0, "stay": 60.0, "push": 0.1, "interval": 1.8},
	"chief": {"trigger": 50.0, "stay": 36.0, "push": 0.2, "interval": 1.8},
}
const STRIKE_TIME := 0.22
const BACK_OFF := 62.0 ## 비도꾼은 이보다 가까워지면 물러난다.
const DART_LENGTH := 160.0
const DART_TIME := 0.16
const LAMP_RADIUS := 38.0
const HOP_TIME := 0.8 ## 강시가 뛰어올라 떨어질 때까지
const HOP_HEIGHT := 26.0
const HOP_RADIUS := 22.0
const CHARGE_LENGTH := 150.0
const CHARGE_TIME := 0.24
const DIZZY := 1.5
const CHIEF_REACH := 56.0
const CHEER_REACH := 110.0
const CHEER := 1.2
const STEEL := Color("e8f4ff")
const JADE := Color("8fe6e0")

var kind := ""
var others: Array[Enemy] ## 필드의 모든 적

var _habit := {}
var _wait := randf_range(0.2, 0.8) ## 다음 공격까지 남은 시간(초)
var _time := randf() * 4.0
var _strike := 0.0
var _cheer := 0.0 ## 방랑 검객 곁에서 빨라지는 시간
var _way := Vector2.RIGHT ## 공격하는 방향
var _from := Vector2.ZERO ## 뛰거나 돌진한 자리
var _to := Vector2.ZERO
var _hop := 0.0
var _charge := 0.0
var _after_miss := false ## 사자탈: 돌진이 끝나면 어지러워한다.
var _flight := 0.0 ## 단도가 날아가는 동안


func _init(new_kind: String, wave: int) -> void:
	kind = new_kind
	super(Balance.alley_stats(kind, wave), SHEETS[kind], Pose.size())
	_habit = HABITS[kind]
	_sprite.offset = Vector2(0, 3 - _sprite.texture.get_height() / 2.0)


func body() -> Array[Vector2]:
	var points := super()
	if kind == "lion":
		points.append(position + Vector2(-18.0 if _sprite.flip_h else 18.0, -16))
	if kind in ["lamp", "chief"]:
		points.append(position + Vector2(0, -20))
	return points


func is_charging() -> bool:
	return _charge > 0.0


func is_airborne() -> bool:
	return _hop > 0.0


func charge_way() -> Vector2:
	return _from.direction_to(_to) if is_charging() else Vector2.ZERO


func veer(by: Vector2) -> void:
	_from += by
	_to += by


func bump() -> void:
	_charge = 0.0
	_end_charge()


func pace() -> float:
	return super() * (CHEER if _cheer > 0.0 else 1.0)


func chase(target: Fighter, delta: float) -> void:
	position += knockback * _habit.push * delta
	knockback = knockback.move_toward(Vector2.ZERO, FRICTION * delta)
	_cheer -= delta
	_strike = maxf(_strike - delta, 0.0)
	if _flight > 0.0:
		_flight -= delta
		queue_redraw()
	if not _tick(delta):
		_land_on_feet()
		_sprite.frame = Pose.STEP if kind == "lamp" else Pose.READY
		return
	if kind == "chief":
		_cheer_on()
	if _charge > 0.0:
		_step_charge(delta)
		return
	if danger.left(self) > 0.0:
		_sprite.frame = Pose.READY
		if _hop > 0.0:
			_step_hop(delta)
		return
	_land_on_feet()
	_time += delta * 6.0 * pace()
	_sprite.frame = Pose.STRIKE if _strike > 0.0 else int(_time) % 2
	_wait -= delta * pace() * haste
	if _strike > 0.0:
		return
	var gap := target.position - position
	if absf(gap.x) > 2.0:
		_sprite.flip_h = gap.x < 0
	var distance := gap.length()
	if distance > _habit.stay:
		position += gap.normalized() * speed * pace() * delta
	elif kind == "dart" and distance < BACK_OFF:
		position -= gap.normalized() * speed * 0.8 * pace() * delta
	if _wait <= 0.0 and distance <= _habit.trigger:
		_wait = _habit.interval
		_way = gap.normalized() if gap != Vector2.ZERO else Vector2.RIGHT
		_attack(target)


# --- 공격 ---

func _attack(target: Fighter) -> void:
	match kind:
		"rat":
			danger.warn_shape(self, DangerShape.line(position, position + _way * 36.0, 6.0), 0.5, _land)
		"dart":
			danger.warn_shape(self, DangerShape.line(position, position + _way * DART_LENGTH, 4.0), 0.8, func(fighters: Array[Fighter]):
				_flight = DART_TIME
				_land(fighters))
		"lamp":
			danger.warn_circle(self, position, LAMP_RADIUS, 1.0, func(fighters: Array[Fighter]):
				burst.emit(position)
				_land(fighters)
				gone = true)
		"jiangshi":
			_from = position
			_to = target.position
			_hop = HOP_TIME
			danger.warn_circle(self, _to, HOP_RADIUS, HOP_TIME, func(fighters: Array[Fighter]):
				_come_down(_to, target)
				_land_on_feet()
				_land(fighters))
		"lion":
			_from = position
			_to = position + _way * CHARGE_LENGTH
			danger.warn_shape(self, DangerShape.line(_from, _to, 13.0), 1.0, func(fighters: Array[Fighter]):
				_charge = CHARGE_TIME
				_land(fighters)
				if fighters.is_empty():
					_wait += DIZZY
					_after_miss = true)
		"chief":
			danger.warn_shape(self, DangerShape.arc(position, _way, CHIEF_REACH, deg_to_rad(75)), 1.0, _sweep)


func _land(fighters: Array[Fighter]) -> void:
	_strike = STRIKE_TIME
	for fighter in fighters:
		fighter.take_damage(damage, self)


## 방랑 검객: 벤 뒤 둘레를 고리 모양으로 한 번 더 벤다. 바로 곁이나 멀리는 안전하다.
func _sweep(fighters: Array[Fighter]) -> void:
	_land(fighters)
	danger.warn_shape(self, DangerShape.ring(position, 26.0, 72.0), 1.0, _land)


## 가까운 홍원 방랑 무사와 비도꾼을 다그친다.
func _cheer_on() -> void:
	for other in others:
		if other is AlleyMob and other.kind in ["rat", "dart"] and other.position.distance_to(position) <= CHEER_REACH:
			other._cheer = 0.3


## 뛰어오른 동안에는 그림만 떠오르고, 발밑의 그림자가 떨어질 자리로 옮겨 간다.
func _step_hop(delta: float) -> void:
	_hop = maxf(_hop - delta, 0.0)
	var t := 1.0 - _hop / HOP_TIME
	position = _from.lerp(_to, t)
	_sprite.position.y = -roundf(sin(t * PI) * HOP_HEIGHT)
	_sprite.frame = Pose.STEP


func _land_on_feet() -> void:
	_hop = 0.0
	_sprite.position.y = 0.0


func _step_charge(delta: float) -> void:
	_charge = maxf(_charge - delta, 0.0)
	position = _from.lerp(_to, 1.0 - _charge / CHARGE_TIME)
	_sprite.frame = Pose.STRIKE
	if _charge <= 0.0:
		_end_charge()


func _end_charge() -> void:
	if _after_miss:
		_after_miss = false
		noted.emit("어질어질")
		stun(DIZZY)


func hit(amount: float, push: Vector2) -> bool:
	if push != Vector2.ZERO and kind == "rat": # 밀려나면 주먹을 내지르지 못한다.
		danger.clear(self)
	return super(amount, push)


func _draw() -> void:
	if _flight <= 0.0:
		return
	var tip := Vector2(0, -12) + _way * DART_LENGTH * (1.0 - _flight / DART_TIME)
	for i in 9:
		draw_rect(Rect2((tip - _way * i * 2.0).round(), Vector2(2, 2)), STEEL if i < 5 else JADE)

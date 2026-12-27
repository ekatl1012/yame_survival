class_name NahiaMob
extends Enemy
## 나히아 테마의 몹 넷: 돌격형, 비행형, 괴력형, 재생형. 하는 일은 같고 생김새만 보스에 따라 다르다.
## 이태현이 기다리면 히어로들이, 빌런이 기다리면 빌런들이, 벡터와 다비가 기다리면 둘이 섞여 나온다.

signal played(sheet: String, at: Vector2, angle: float, size: float) ## 연출을 보여준다.

enum Pose { WALK, STEP, READY, STRIKE }

const SHEETS := {
	"hero": {
		"rush": preload("res://assets/sprites/hero_rush.png"),
		"flyer": preload("res://assets/sprites/hero_flyer.png"),
		"brute": preload("res://assets/sprites/hero_brute.png"),
		"regen": preload("res://assets/sprites/hero_regen.png"),
	},
	"villain": {
		"rush": preload("res://assets/sprites/villain_rush.png"),
		"flyer": preload("res://assets/sprites/villain_flyer.png"),
		"brute": preload("res://assets/sprites/villain_brute.png"),
		"regen": preload("res://assets/sprites/villain_regen.png"),
	},
}
const MIXED := "mixed" ## 히어로와 빌런이 섞여 나온다.
## 보스 -> 그 앞에 나오는 몹의 생김새
const LOOKS := {"taehyeon": "hero", "rin": "villain", "rei": "villain", "vector+dabi": MIXED}
## trigger 안에 상대가 들어오면 공격하고, stay보다 가까이 가지는 않는다. push는 맞았을 때 밀리는 정도. warn은 예고(초)
const HABITS := {
	"rush": {"trigger": 54.0, "stay": 26.0, "push": 1.0, "interval": 1.0, "warn": 0.6},
	"flyer": {"trigger": 130.0, "stay": 84.0, "push": 0.6, "interval": 2.0, "warn": 0.6},
	"brute": {"trigger": 58.0, "stay": 30.0, "push": 0.15, "interval": 1.7, "warn": 0.8},
	"regen": {"trigger": 60.0, "stay": 28.0, "push": 0.1, "interval": 1.4, "warn": 0.7},
}
const PUNCH := Vector2(62, 8) ## 돌격형의 곧은 주먹: 길이, 폭의 절반
const DIVE := Vector2(160, 9) ## 비행형의 급강하
const DIVE_SPEED := 700.0
const SLAM := Vector2(68, 80) ## 괴력형의 내려치기: 거리, 각도의 절반
const HOOK := Vector2(58, 50) ## 재생형의 휘두르기
const REGEN_WAIT := 3.0 ## 이만큼 맞지 않으면 회복하기 시작한다.
const REGEN := 0.03 ## 1초에 회복하는 최대 체력의 비율
const REGEN_TINT := Color(0.75, 1.35, 0.8)
const FLY_HEIGHT := 12.0
const CHEST := Vector2(0, -10)
const STRIKE_TIME := 0.26
const PUNCH_LENGTH := 100.0 ## 그림에 그려진 크기
const SLAM_RADIUS := 80.0

var kind := ""
var look := ""

var _habit := {}
var _wait := randf_range(0.3, 0.9) ## 다음 공격까지 남은 시간(초)
var _time := randf() * 4.0
var _strike := 0.0
var _way := Vector2.RIGHT
var _around: float = [-1.0, 1.0].pick_random() ## 상대 둘레를 도는 방향
var _dive_to := Vector2.INF
var _quiet := 0.0 ## 맞지 않은 시간


## 그 보스 앞에 나올 몹 하나의 생김새
static func look_for(boss: String) -> String:
	var kind: String = LOOKS.get(boss, "hero")
	return SHEETS.keys().pick_random() if kind == MIXED else kind


func _init(new_kind: String, new_look: String, wave: int) -> void:
	kind = new_kind
	look = new_look
	super(Balance.nahia_stats(kind, wave), SHEETS[look][kind], Pose.size())
	_habit = HABITS[kind]
	_sprite.offset = Vector2(0, 3 - _sprite.texture.get_height() / 2.0)


func body() -> Array[Vector2]:
	var points := super()
	points.append(position + Vector2(0, -24))
	return points


func is_charging() -> bool:
	return _dive_to != Vector2.INF


func charge_way() -> Vector2:
	return position.direction_to(_dive_to) if is_charging() else Vector2.ZERO


func veer(by: Vector2) -> void:
	if is_charging():
		_dive_to += by


func bump() -> void:
	_dive_to = Vector2.INF


func chase(target: Fighter, delta: float) -> void:
	position += knockback * _habit.push * delta
	knockback = knockback.move_toward(Vector2.ZERO, FRICTION * delta)
	_strike = maxf(_strike - delta, 0.0)
	_time += delta * 6.0 * pace()
	if kind == "flyer":
		_sprite.position.y = roundf(-FLY_HEIGHT * (0.3 if _strike > 0.0 else 1.0) + sin(_time) * 2.0)
	if not _tick(delta):
		_dive_to = Vector2.INF
		_sprite.frame = Pose.READY
		return
	_mend(delta)
	if _dive_to != Vector2.INF:
		position = position.move_toward(_dive_to, DIVE_SPEED * delta)
		_strike = STRIKE_TIME
		if position == _dive_to:
			_dive_to = Vector2.INF
	if danger.left(self) > 0.0:
		_sprite.frame = Pose.READY
		return
	_walk(target, delta)


## 재생형: 한동안 맞지 않으면 상처가 아문다.
func _mend(delta: float) -> void:
	if kind != "regen":
		return
	_quiet += delta
	if _quiet >= REGEN_WAIT and hp < max_hp:
		hp = minf(hp + max_hp * REGEN * delta, max_hp)
		_sprite.modulate *= Color.WHITE.lerp(REGEN_TINT, 0.6 + 0.4 * sin(_time * 1.6))


func _walk(target: Fighter, delta: float) -> void:
	_sprite.frame = Pose.STRIKE if _strike > 0.0 else int(_time) % 2
	_wait -= delta * pace() * haste
	if _strike > 0.0:
		return
	var distance := target.position.distance_to(position)
	_aim(target)
	if kind == "flyer":
		var goal: Vector2 = target.position - _way.rotated(-_around * 0.5) * _habit.stay
		position = position.move_toward(goal, speed * pace() * delta)
	elif distance > _habit.stay:
		position += _way * speed * pace() * delta
	if _wait <= 0.0 and distance <= _habit.trigger:
		_wait = _habit.interval
		_attack()


func _aim(target: Fighter) -> void:
	var gap := target.position - position
	if gap != Vector2.ZERO:
		_way = gap.normalized()
	if absf(gap.x) > 2.0:
		_sprite.flip_h = gap.x < 0


func _attack() -> void:
	var from := position
	var way := _way
	match kind:
		"rush":
			_warn(DangerShape.line(from, from + way * PUNCH.x, PUNCH.y), func(): played.emit("hero_punch", from + CHEST, way.angle(), PUNCH.x / PUNCH_LENGTH))
		"flyer":
			_warn(DangerShape.line(from, from + way * DIVE.x, DIVE.y), func():
				_around *= -1.0
				_dive_to = from + way * DIVE.x
				played.emit("hero_punch", from + CHEST, way.angle(), DIVE.x / PUNCH_LENGTH))
		"brute":
			_warn(DangerShape.arc(from, way, SLAM.x, deg_to_rad(SLAM.y)), func(): played.emit("hero_slam", from, way.angle(), SLAM.x / SLAM_RADIUS))
		"regen":
			_warn(DangerShape.arc(from, way, HOOK.x, deg_to_rad(HOOK.y)), func(): played.emit("hero_slam", from + CHEST, way.angle(), HOOK.x / SLAM_RADIUS))


func _warn(shape: DangerShape, show: Callable) -> void:
	danger.warn_shape(self, shape, _habit.warn, func(fighters: Array[Fighter]):
		show.call()
		_strike = STRIKE_TIME
		for fighter in fighters:
			fighter.take_damage(damage, self))


## 가벼운 몹은 밀려나면 공격이 끊긴다. 비행형은 떠 있어 끊기지 않는다.
func hit(amount: float, push: Vector2) -> bool:
	_quiet = 0.0
	if push != Vector2.ZERO and kind == "rush":
		danger.clear(self)
	return super(amount, push)

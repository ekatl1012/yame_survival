class_name WebMob
extends Enemy
## 거미집의 몹: 약지 신체파의 자동 인형 셋. 모두 직선 찌르기와 가로 베기를 쓴다.

signal played(sheet: String, at: Vector2, angle: float, size: float) ## 연출을 보여준다.

enum Pose { WALK, STEP, READY, STAB, SLASH }

const SHEETS := {
	"blade": preload("res://assets/sprites/web_coat.png"),
	"legs": preload("res://assets/sprites/web_ribs.png"),
	"arms": preload("res://assets/sprites/web_arms.png"),
}
## trigger 안에 상대가 들어오면 공격하고, stay보다 가까이 가지는 않는다. push는 맞았을 때 밀리는 정도.
## stab은 찌르기의 [길이, 폭의 절반, 예고(초)], slash는 베기의 [거리, 각도의 절반, 예고(초)]. slash_range보다 가까우면 벤다. again은 베기를 더 잇는 횟수
const HABITS := {
	"blade": {"trigger": 58.0, "stay": 26.0, "push": 1.0, "interval": 1.0, "stab": [66.0, 6.0, 0.6], "slash": [44.0, 60.0, 0.6], "slash_range": 34.0, "again": 0},
	"legs": {"trigger": 128.0, "stay": 60.0, "push": 0.4, "interval": 1.3, "stab": [140.0, 8.0, 0.75], "slash": [50.0, 65.0, 0.6], "slash_range": 40.0, "again": 0},
	"arms": {"trigger": 92.0, "stay": 34.0, "push": 0.1, "interval": 1.5, "stab": [100.0, 13.0, 0.8], "slash": [74.0, 85.0, 0.8], "slash_range": 66.0, "again": 1},
}
const AGAIN_TIME := 0.55 ## 이어지는 베기의 예고(초)
const STAB_LENGTH := 100.0 ## 그림에 그려진 길이
const SLASH_RADIUS := 80.0
const CHEST := Vector2(0, -8)
const STRIKE_TIME := 0.26

var kind := ""

var _habit := {}
var _wait := randf_range(0.2, 0.8) ## 다음 공격까지 남은 시간(초)
var _time := randf() * 4.0
var _strike := 0.0
var _strike_pose := Pose.STAB
var _way := Vector2.RIGHT
var _again := 0 ## 이어서 벨 횟수


func _init(new_kind: String, wave: int) -> void:
	kind = new_kind
	faction = "finger" # 약지
	super(Balance.web_stats(kind, wave), SHEETS[kind], Pose.size())
	_habit = HABITS[kind]
	_sprite.offset = Vector2(0, 3 - _sprite.texture.get_height() / 2.0)


func body() -> Array[Vector2]:
	var points := super()
	points.append(position + Vector2(0, -24))
	return points


func chase(target: Fighter, delta: float) -> void:
	position += knockback * _habit.push * delta
	knockback = knockback.move_toward(Vector2.ZERO, FRICTION * delta)
	_strike = maxf(_strike - delta, 0.0)
	if not _tick(delta):
		_again = 0
		_sprite.frame = Pose.READY
		return
	if danger.left(self) > 0.0:
		_sprite.frame = Pose.READY
		return
	if _again > 0:
		_again -= 1
		_aim(target)
		_slash(AGAIN_TIME)
		return
	_walk(target, delta)


func _walk(target: Fighter, delta: float) -> void:
	_time += delta * (8.0 if kind == "legs" else 5.0) * pace()
	_sprite.frame = _strike_pose if _strike > 0.0 else int(_time) % 2
	_wait -= delta * pace() * haste
	if _strike > 0.0:
		return
	var distance := target.position.distance_to(position)
	_aim(target)
	if distance > _habit.stay:
		position += _way * speed * pace() * delta
	if _wait <= 0.0 and distance <= _habit.trigger:
		_wait = _habit.interval
		if distance <= _habit.slash_range:
			_again = _habit.again
			_slash(_habit.slash[2])
		else:
			_stab()


func _aim(target: Fighter) -> void:
	var gap := target.position - position
	if gap != Vector2.ZERO:
		_way = gap.normalized()
	if absf(gap.x) > 2.0:
		_sprite.flip_h = gap.x < 0


func _stab() -> void:
	var length: float = _habit.stab[0]
	danger.warn_shape(self, DangerShape.line(position, position + _way * length, _habit.stab[1]), _habit.stab[2], func(fighters: Array[Fighter]):
		played.emit("web_stab", position + CHEST, _way.angle(), length / STAB_LENGTH)
		_land(fighters, Pose.STAB))


func _slash(time: float) -> void:
	var reach: float = _habit.slash[0]
	danger.warn_shape(self, DangerShape.arc(position, _way, reach, deg_to_rad(_habit.slash[1])), time, func(fighters: Array[Fighter]):
		played.emit("web_slash", position + CHEST, _way.angle(), reach / SLASH_RADIUS)
		_land(fighters, Pose.SLASH))


func _land(fighters: Array[Fighter], pose: Pose) -> void:
	_strike = STRIKE_TIME
	_strike_pose = pose
	for fighter in fighters:
		fighter.take_damage(damage, self)


## 가벼운 인형은 밀려나면 공격이 끊긴다.
func hit(amount: float, push: Vector2) -> bool:
	if push != Vector2.ZERO and kind == "blade":
		danger.clear(self)
	return super(amount, push)

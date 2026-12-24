class_name HolyMob
extends Enemy
## 성국의 몹 다섯. 순례자는 촛대로 찌르고, 향로지기는 연기를 깔고, 신전 창병은 길게 찌르고, 종지기는 둘레를 울리고,
## 신전 기사는 정면에서 받는 피해를 절반 막으며 크게 벤다.

signal played(sheet: String, at: Vector2, angle: float, size: float) ## 연출을 보여준다.
signal smoked(at: Vector2) ## 연기를 깐다.

enum Pose { WALK, STEP, READY, STRIKE }

const SHEETS := {
	"pilgrim": preload("res://assets/sprites/holy_pilgrim.png"),
	"censer": preload("res://assets/sprites/holy_censer.png"),
	"lancer": preload("res://assets/sprites/holy_lancer.png"),
	"bellman": preload("res://assets/sprites/holy_bellman.png"),
	"templar": preload("res://assets/sprites/holy_templar.png"),
}
## trigger 안에 상대가 들어오면 공격하고, stay보다 가까이 가지는 않는다. push는 맞았을 때 밀리는 정도. warn은 예고(초)
const HABITS := {
	"pilgrim": {"trigger": 46.0, "stay": 26.0, "push": 1.0, "interval": 1.1, "warn": 0.6},
	"censer": {"trigger": 150.0, "stay": 112.0, "push": 0.8, "interval": 2.4, "warn": 0.85},
	"lancer": {"trigger": 100.0, "stay": 58.0, "push": 0.5, "interval": 1.6, "warn": 0.75},
	"bellman": {"trigger": 48.0, "stay": 28.0, "push": 0.3, "interval": 2.0, "warn": 0.95},
	"templar": {"trigger": 60.0, "stay": 32.0, "push": 0.1, "interval": 1.9, "warn": 1.0},
}
const POKE := Vector2(52, 6) ## 찌르기: 길이, 폭의 절반
const SPEAR := Vector2(116, 6)
const CENSER_HIT := 24.0 ## 향로가 떨어지는 원
const TOLL_RADIUS := 60.0
const CLEAVE := Vector2(74, 58) ## 베기: 거리, 각도의 절반
const POKE_DRAWN := 52.0 ## 그림에 그려진 크기
const SPEAR_DRAWN := 120.0
const TOLL_DRAWN := 66.0
const CLEAVE_DRAWN := 72.0
const STRIKE_TIME := 0.3
const CHEST := Vector2(0, -9)
const SHIELD := Color("dfe8fb")
const SHIELD_REACH := 20.0
const GUARD_SHOW := 0.2 ## 방패로 막은 뒤 호가 밝은 시간(초)

var kind := ""
var player: Player ## 신전 기사가 어느 쪽에서 맞는지 볼 상대. Game이 채운다.

var _habit := {}
var _wait := randf_range(0.3, 0.9)
var _time := randf() * 4.0
var _strike := 0.0
var _way := Vector2.RIGHT
var _guarded := 0.0


func _init(new_kind: String, wave: int) -> void:
	kind = new_kind
	super(Balance.holy_stats(kind, wave), SHEETS[kind], Pose.size())
	_habit = HABITS[kind]
	_sprite.offset = Vector2(0, 3 - _sprite.texture.get_height() / 2.0)


func body() -> Array[Vector2]:
	var points := super()
	if kind in ["bellman", "templar"]:
		points.append(position + Vector2(0, -24))
	return points


## 정면에서 맞으면 방패로 절반을 막는다.
func reduce(amount: float) -> float:
	if not _is_guarding():
		return amount
	_guarded = GUARD_SHOW
	return amount * (1.0 - Balance.TEMPLAR_GUARD)


func _is_guarding() -> bool:
	return kind == "templar" and player and _stun <= 0.0 and absf(_way.angle_to(position.direction_to(player.position))) <= deg_to_rad(Balance.TEMPLAR_ANGLE)


func chase(target: Fighter, delta: float) -> void:
	position += knockback * _habit.push * delta
	knockback = knockback.move_toward(Vector2.ZERO, FRICTION * delta)
	_strike = maxf(_strike - delta, 0.0)
	_guarded = maxf(_guarded - delta, 0.0)
	if kind == "templar":
		queue_redraw()
	if not _tick(delta) or danger.left(self) > 0.0:
		_sprite.frame = Pose.READY
		return
	_walk(target, delta)


func _walk(target: Fighter, delta: float) -> void:
	_time += delta * 5.0 * pace()
	_sprite.frame = Pose.STRIKE if _strike > 0.0 else int(_time) % 2
	_wait -= delta * pace() * haste
	if _strike > 0.0:
		return
	_aim(target, delta)
	var distance := target.position.distance_to(position)
	if distance > _habit.stay:
		position += position.direction_to(target.position) * speed * pace() * delta
	if _wait <= 0.0 and distance <= _habit.trigger:
		_wait = _habit.interval
		_attack(target)


## 신전 기사만 몸을 천천히 돌린다.
func _aim(target: Fighter, delta: float) -> void:
	var gap := target.position - position
	if gap == Vector2.ZERO:
		return
	if kind == "templar":
		var turn := Balance.TEMPLAR_TURN * pace() * delta
		_way = _way.rotated(clampf(_way.angle_to(gap), -turn, turn))
	else:
		_way = gap.normalized()
	if absf(_way.x) > 0.1:
		_sprite.flip_h = _way.x < 0.0


func _attack(target: Fighter) -> void:
	var from := position
	var way := _way
	match kind:
		"pilgrim": _thrust("holy_poke", POKE, POKE_DRAWN)
		"lancer": _thrust("holy_spear", SPEAR, SPEAR_DRAWN)
		"censer":
			var at := target.position
			_warn(DangerShape.circle(at, CENSER_HIT), func():
				played.emit("censer_smoke", at + Vector2(0, -4), 0.0, 1.0)
				smoked.emit(at))
		"bellman":
			_warn(DangerShape.circle(from, TOLL_RADIUS), func(): played.emit("bell_ring", from, 0.0, TOLL_RADIUS / TOLL_DRAWN))
		"templar":
			_warn(DangerShape.arc(from, way, CLEAVE.x, deg_to_rad(CLEAVE.y)), func(): played.emit("holy_cleave", from + CHEST, way.angle(), CLEAVE.x / CLEAVE_DRAWN))


func _thrust(sheet: String, reach: Vector2, drawn: float) -> void:
	var from := position
	var way := _way
	_warn(DangerShape.line(from, from + way * reach.x, reach.y), func(): played.emit(sheet, from + CHEST + way * reach.x / 2.0, way.angle(), reach.x / drawn))


func _warn(shape: DangerShape, show: Callable) -> void:
	danger.warn_shape(self, shape, _habit.warn, func(fighters: Array[Fighter]):
		show.call()
		_strike = STRIKE_TIME
		for fighter in fighters:
			fighter.take_damage(damage, self))


## 순례자는 밀려나면 공격이 끊긴다.
func hit(amount: float, push: Vector2) -> bool:
	if push != Vector2.ZERO and kind == "pilgrim":
		danger.clear(self)
	return super(amount, push)


## 신전 기사가 막고 있는 쪽을 발밑의 호로 보여준다.
func _draw() -> void:
	if kind != "templar" or _stun > 0.0:
		return
	var count := 15
	for i in count:
		var way := _way.rotated(deg_to_rad(Balance.TEMPLAR_ANGLE) * (i * 2.0 / (count - 1) - 1.0))
		draw_rect(Rect2((way * SHIELD_REACH).round(), Vector2(2, 2)), Color(SHIELD, 1.0 if _guarded > 0.0 else 0.45))

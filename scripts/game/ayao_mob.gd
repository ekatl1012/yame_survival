class_name AyaoMob
extends Enemy
## 계원 테마의 몹 아야오 다섯. 모여 있을수록 아프게 때리고, 빛이나 어둠 가운데 하나를 띤다.
## 공격하면 빛이 되고 몸을 웅크리면 어둠이 된다. 먹물과 웅크린 아야오는 늘 어둠에 머물며 때린다.

signal played(sheet: String, at: Vector2, angle: float, size: float) ## 연출을 보여준다.
signal spilled(at: Vector2) ## 먹물 웅덩이를 남긴다.

enum Pose { WALK, STEP, READY, STRIKE }

const SHEETS := {
	"ayao": preload("res://assets/sprites/ayao_small.png"),
	"hopper": preload("res://assets/sprites/ayao_hop.png"),
	"inky": preload("res://assets/sprites/ayao_ink.png"),
	"curled": preload("res://assets/sprites/ayao_curl.png"),
	"giant": preload("res://assets/sprites/ayao_giant.png"),
}
const LIGHT := "light"
const DARK := "dark"
const TONES := {LIGHT: Color("ffffff"), DARK: Color("38486c")}
## trigger 안에 상대가 들어오면 공격하고, stay보다 가까이 가지는 않는다. push는 맞았을 때 밀리는 정도. warn은 예고(초)
const HABITS := {
	"ayao": {"trigger": 50.0, "stay": 26.0, "push": 1.0, "interval": 1.1, "warn": 0.6},
	"hopper": {"trigger": 120.0, "stay": 40.0, "push": 0.8, "interval": 1.8, "warn": 0.5},
	"inky": {"trigger": 150.0, "stay": 112.0, "push": 0.8, "interval": 2.2, "warn": 0.85},
	"curled": {"trigger": 110.0, "stay": 34.0, "push": 0.2, "interval": 1.8, "warn": 0.7},
	"giant": {"trigger": 74.0, "stay": 30.0, "push": 0.1, "interval": 2.0, "warn": 1.1},
}
const BUTT := Vector2(56, 9) ## 박치기: 길이, 폭의 절반
const RAM := Vector2(136, 12) ## 웅크렸다가 하는 센 박치기
const DASH_SPEED := 620.0
const HOPS := 3
const HOP_LENGTH := 46.0
const HOP_RADIUS := 21.0
const SPIT_RADIUS := 24.0
const FLOP_RADIUS := 62.0
const FLOP_LENGTH := 44.0
const CURL_TIME := 2.0
const STRIKE_TIME := 0.28
const BUTT_DRAWN := 100.0 ## 그림에 그려진 크기
const SPLASH_DRAWN := 40.0
const CHEST := Vector2(0, -9)

var kind := ""
var tone := DARK
var others: Array[Enemy] = [] ## Game의 적 목록. 가까운 아야오를 센다.
var curl_left := 0.0

var _habit := {}
var _wait := randf_range(0.3, 0.9)
var _time := randf() * 4.0
var _strike := 0.0
var _way := Vector2.RIGHT
var _goal := Vector2.INF ## 내닫거나 뛰어가는 곳
var _leap_from := Vector2.ZERO
var _hops := 0
var _rim := ShaderMaterial.new()


func _init(new_kind: String, wave: int) -> void:
	kind = new_kind
	super(Balance.garden_stats(kind, wave), SHEETS[kind], Pose.size())
	_habit = HABITS[kind]
	_sprite.offset = Vector2(0, 3 - _sprite.texture.get_height() / 2.0)
	_rim.shader = OUTLINE
	_rim.set_shader_parameter("frames", Pose.size())
	_sprite.material = _rim
	_turn(DARK if _stays_dark() else LIGHT)


## 외곽선의 색으로 지금 어느 쪽인지 보여준다.
func _turn(to: String) -> void:
	tone = to
	_rim.set_shader_parameter("color", TONES[tone])


func _stays_dark() -> bool:
	return kind in ["inky", "curled"]


func body() -> Array[Vector2]:
	var points := super()
	if kind == "giant":
		points.append_array([position + Vector2(-12, -18), position + Vector2(12, -18), position + Vector2(0, -34)])
	return points


## 무리: 가까이 있는 다른 아야오 하나마다 더 아프다.
func force() -> float:
	var near := 0
	for other in others:
		if other != self and other is AyaoMob and other.position.distance_to(position) <= Balance.PACK_REACH:
			near += 1
	return super() * (1.0 + minf(near * Balance.PACK_POWER, Balance.PACK_MAX)) * (1.0 + Balance.LIGHT_POWER if tone == LIGHT else 1.0)


func reduce(amount: float) -> float:
	return amount * (1.0 - (Balance.CURL_GUARD if curl_left > 0.0 else Balance.DARK_GUARD if tone == DARK else 0.0))


func is_charging() -> bool:
	return _goal != Vector2.INF


func charge_way() -> Vector2:
	return position.direction_to(_goal) if is_charging() else Vector2.ZERO


func veer(by: Vector2) -> void:
	if is_charging():
		_goal += by


func bump() -> void:
	_goal = Vector2.INF


func chase(target: Fighter, delta: float) -> void:
	position += knockback * _habit.push * delta
	knockback = knockback.move_toward(Vector2.ZERO, FRICTION * delta)
	_strike = maxf(_strike - delta, 0.0)
	_time += delta * 6.0 * pace()
	if not _tick(delta):
		_stop()
		_sprite.frame = Pose.READY
		return
	if _goal != Vector2.INF:
		_rush(delta)
		return
	if curl_left > 0.0:
		_curl(target, delta)
		return
	if danger.left(self) > 0.0:
		_sprite.frame = Pose.READY
		if kind == "giant": # 뛰어오른 채 떨어질 곳을 노린다.
			_sprite.position.y = -roundf(26.0 * sin(clampf(1.0 - danger.left(self) / _habit.warn, 0.0, 1.0) * PI * 0.5))
		return
	_walk(target, delta)


func _stop() -> void:
	_goal = Vector2.INF
	_hops = 0
	curl_left = 0.0
	_sprite.position.y = 0.0


func _walk(target: Fighter, delta: float) -> void:
	_sprite.position.y = 0.0
	_sprite.frame = Pose.STRIKE if _strike > 0.0 else int(_time) % 2
	_wait -= delta * pace() * haste
	if _strike > 0.0:
		return
	if not _stays_dark():
		_turn(LIGHT)
	_aim(target)
	var distance := target.position.distance_to(position)
	if distance > _habit.stay:
		position += _way * speed * pace() * delta
	elif kind == "inky" and distance < _habit.stay * 0.6:
		position -= _way * speed * 0.7 * pace() * delta
	if _wait <= 0.0 and distance <= _habit.trigger:
		_wait = _habit.interval
		_attack(target)


func _aim(target: Fighter) -> void:
	var gap := target.position - position
	if gap != Vector2.ZERO:
		_way = gap.normalized()
	if absf(gap.x) > 2.0:
		_sprite.flip_h = gap.x < 0.0


func _attack(target: Fighter) -> void:
	_turn(DARK) # 움츠린다.
	match kind:
		"ayao": _butt(BUTT)
		"hopper":
			_hops = HOPS
			_hop(target)
		"inky":
			var at := target.position
			_warn(DangerShape.circle(at, SPIT_RADIUS), func():
				played.emit("ink_splash", at, 0.0, SPIT_RADIUS / SPLASH_DRAWN)
				spilled.emit(at))
		"curled": curl_left = CURL_TIME
		"giant":
			var at := position + _way * minf(position.distance_to(target.position), FLOP_LENGTH)
			_warn(DangerShape.circle(at, FLOP_RADIUS), func():
				_come_down(at, target)
				_sprite.position.y = 0.0
				played.emit("ayao_flop", at, 0.0, FLOP_RADIUS / SPLASH_DRAWN))


func _butt(reach: Vector2) -> void:
	var from := position
	var way := _way
	_warn(DangerShape.line(from, from + way * reach.x, reach.y), func():
		_goal = from + way * reach.x * 0.7
		_leap_from = from
		played.emit("ayao_butt", from + CHEST, way.angle(), reach.x / BUTT_DRAWN))


## 뛰어놀기: 상대 쪽으로 깡충깡충 뛴다.
func _hop(target: Fighter) -> void:
	_aim(target)
	var at := position + _way.rotated(randf_range(-0.35, 0.35)) * minf(position.distance_to(target.position), HOP_LENGTH)
	danger.warn_shape(self, DangerShape.circle(at, HOP_RADIUS), _habit.warn, func(fighters: Array[Fighter]):
		_turn(LIGHT)
		_strike = STRIKE_TIME
		_come_down(at, target)
		_sprite.position.y = 0.0
		played.emit("ayao_flop", at, 0.0, HOP_RADIUS / SPLASH_DRAWN)
		_hurt(fighters)
		_hops -= 1
		if _hops > 0 and is_instance_valid(target):
			_hop(target))


## 웅크린 동안 잘 다치지 않고, 풀리면 세게 들이받는다.
func _curl(target: Fighter, delta: float) -> void:
	_sprite.frame = Pose.READY
	curl_left = maxf(curl_left - delta * haste, 0.0)
	_sprite.position.x = roundf(sin(curl_left * 40.0)) if curl_left < 0.4 else 0.0
	if curl_left <= 0.0:
		_sprite.position.x = 0.0
		_aim(target)
		_butt(RAM)


func _rush(delta: float) -> void:
	position = position.move_toward(_goal, DASH_SPEED * delta)
	_sprite.frame = Pose.STRIKE
	_strike = STRIKE_TIME
	if position == _goal:
		_goal = Vector2.INF


func _warn(shape: DangerShape, show: Callable) -> void:
	danger.warn_shape(self, shape, _habit.warn, func(fighters: Array[Fighter]):
		if not _stays_dark():
			_turn(LIGHT)
		show.call()
		_strike = STRIKE_TIME
		_hurt(fighters))


## 맞은 상대에게 지금의 명암이 묻는다.
func _hurt(fighters: Array[Fighter]) -> void:
	for fighter in fighters:
		if fighter.take_damage(damage, self) and fighter is Player:
			fighter.stain(tone)


## 가벼운 몹은 밀려나면 공격이 끊긴다.
func hit(amount: float, push: Vector2) -> bool:
	if push != Vector2.ZERO and kind in ["ayao", "hopper"]:
		danger.clear(self)
		_hops = 0
	return super(amount, push)

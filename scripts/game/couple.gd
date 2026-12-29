class_name Couple
extends RefCounted
## 유설의와 이성현이 함께 쓰는 기술. 보통 보스전에서는 CQC만 쓰고, 시련에서는 왈츠, 던져 올리기, 등 맞대기,
## 하트, 붉은 실, 받아치기까지 한 바퀴 돌 때마다 순서를 섞어 쓴다.

const PINK := Color("ff9ac0")
const RED := Color("ff5a6a")
const NUMBER := Color("ffe9a8")
const SPIN_WARNING := 1.0 ## 돌거나 실을 당기기 전에 멈춰 있는 시간(초)
const WALTZ_TIME := 5.0
const WALTZ_LENGTH := 176.0
const WALTZ_WIDTH := 10.0
const WALTZ_SPEED := 1.0 ## 초당 라디안
const THREAD_TIME := 5.0
const THREAD_LENGTH := 92.0 ## 실의 가운데에서 한 사람까지
const THREAD_SPEED := 52.0
const THREAD_TURN := 0.85
const HEART_SIZE := 74.0

var _her: BossSeolui
var _him: BossSeonghyeon
var _player: Player
var _effects: Effects
var _area: Rect2
var _bag: Array[Callable] = []

var _dance := "" ## 지금 이어지는 춤. waltz나 thread
var _left := 0.0
var _angle := 0.0
var _turn := 1.0
var _center := Vector2.ZERO
var _beat := 0.0
var _hand := {}


func _init(her: BossSeolui, him: OfficeBoss, player: Player, effects: Effects, area: Rect2) -> void:
	_her = her
	_him = him as BossSeonghyeon
	_player = player
	_effects = effects
	_area = area


## 다음 기술을 시작한다. 끝날 때까지 걸리는 시간(초, 예고의 배수를 곱하기 전)을 돌려준다.
func start() -> float:
	if not _her.trial:
		return _cqc()
	if _bag.is_empty():
		_bag = [_waltz, _throw_up, _back_to_back, _heart, _red_thread, _catch, _cqc]
		_bag.shuffle()
	return _bag.pop_back().call()


func stop() -> void:
	_dance = ""
	_left = 0.0
	if not _hand.is_empty():
		_her.danger.remove_moving(_hand)
		_hand = {}


## 이름을 띄우고 둘 다 끝날 때까지 다른 일을 하지 않게 한다.
func _begin(title: String, time: float) -> float:
	_her.noted.emit(title)
	for person: OfficeBoss in [_her, _him]:
		person._busy = maxf(person._busy, time * person.tempo)
	return time


func _inside(at: Vector2, margin := 60.0) -> Vector2:
	var inner := _area.grow(-margin)
	return at.clamp(inner.position, inner.end)


# --- 이어지는 춤: 왈츠와 붉은 실 ---

func step(delta: float) -> void:
	if _dance == "":
		return
	if not is_instance_valid(_him) or not _him.is_able():
		stop()
		return
	_left -= delta
	_her._busy = 0.1
	_him._busy = 0.1
	var is_moving := _left < (WALTZ_TIME if _dance == "waltz" else THREAD_TIME)
	if is_moving:
		_hand.warned = false
		if _dance == "waltz":
			_turn_waltz(delta)
		else:
			_angle += THREAD_TURN * _turn * delta
			_center = _inside(_center.move_toward(_player.position, THREAD_SPEED * delta), 30.0)
	var way := Vector2.from_angle(_angle)
	var gap := 15.0 if _dance == "waltz" else THREAD_LENGTH
	for person: OfficeBoss in [_her, _him]:
		var to := _center + way * (gap if person == _her else -gap)
		person._dash_speed = 0.0
		person.position = person.position.move_toward(to, 500.0 * delta)
	var reach := WALTZ_LENGTH if _dance == "waltz" else THREAD_LENGTH
	_hand.shape = DangerShape.line(_center - way * reach, _center + way * reach, WALTZ_WIDTH if _dance == "waltz" else 7.0)
	_show(delta, way, reach)
	for person in _player.people():
		if is_moving and _hand.shape.has(person.position):
			person.take_damage(Piece.dice(1, _her.damage * _her.heft(2.4)), _her)
	if _left <= 0.0:
		stop()


func _start_dance(kind: String, time: float) -> float:
	_dance = kind
	_left = SPIN_WARNING * _her.tempo + time
	_turn = [-1.0, 1.0].pick_random()
	_beat = 0.0
	_hand = _her.danger.add_moving(DangerShape.line(Vector2.ZERO, Vector2.RIGHT, 1.0))
	return _left / _her.tempo


## 왈츠: 무대 가운데에서 손을 잡고 돌며 무대를 쓴다. 절반이 지나면 반대로 돈다.
func _waltz() -> float:
	_center = _area.get_center()
	# 플레이어의 옆에서 돌기 시작한다.
	_angle = _center.angle_to_point(_player.position) + PI / 2
	return _begin("왈츠", _start_dance("waltz", WALTZ_TIME))


func _turn_waltz(delta: float) -> void:
	var gone := 1.0 - _left / WALTZ_TIME
	var is_back := gone > 0.55
	# 방향을 바꾸기 전에 잠깐 멈춘다.
	_angle += WALTZ_SPEED * _turn * delta * (0.0 if absf(gone - 0.5) <= 0.05 else -1.0 if is_back else 1.0)


## 붉은 실: 둘 사이에 묶인 실이 칼날이 되어 돌면서 쫓아온다.
func _red_thread() -> float:
	_center = _inside(_player.position + _player.position.direction_to(_area.get_center()) * 90.0)
	_angle = _center.angle_to_point(_player.position) + PI / 2
	return _begin("붉은 실", _start_dance("thread", THREAD_TIME))


func _show(delta: float, way: Vector2, reach: float) -> void:
	_beat -= delta
	if _beat > 0.0:
		return
	var up := Vector2(0, -12)
	if _dance == "waltz":
		_beat = 0.3
		if not _her._motion.is_acting():
			_her._motion.strike("dance")
			_him._motion.strike("cut")
		_effects.play("wolnyeo", _center + up, _angle, 0.7)
		for side in [-1.0, 1.0]:
			_effects.play("plum_burst", _center + way * side * reach * randf_range(0.35, 0.95), 0.0, 0.7)
	else:
		_beat = 0.08
		if not _her._motion.is_acting():
			_her._motion.strike("petals")
			_him._motion.strike("suplex")
		_effects.line(_center - way * reach + up, way, reach * 2.0, RED)


# --- 연계 ---

## 던져 올리기: 이성현이 유설의를 던져 올리고, 유설의가 내리꽂힌 자리를 이성현이 이어서 내려찍는다.
func _throw_up() -> float:
	var time := _begin("던져 올리기", 3.6)
	_him._dash(_her.position + Vector2(14, 2), 500.0)
	_her._after(0.35, func():
		_effects.play("charge", _her.position + Vector2(0, -20))
		_her.leave_ground())
	_her._after(0.8, func():
		var at := _inside(_player.position, 24.0)
		_her.position = at
		_her.strike_ground(at, 58.0, 1.0, 3.5)
		_him._after(0.95, func(): _him.slam(at, 44.0, 0.75, 2.5))
		_him._after(1.45, func():
			_him._act("quake", 0.95)
			_him._warn(DangerShape.ring(at, 44.0, 100.0), 0.95, 2.5, func():
				_effects.play("tremor", at, 0.0, 2.5)
				_him.shaken.emit(6.0))))
	return time


## 등 맞대기: 등을 맞대고 서서 번갈아 자기 앞을 벤다. 벨 때마다 서로의 등 뒤가 안전하다.
func _back_to_back() -> float:
	var time := _begin("등 맞대기", 4.4)
	var at := _inside(_player.position + _player.position.direction_to(_area.get_center()) * 50.0)
	var turn := at.angle_to_point(_player.position)
	_her._dash(at + Vector2.from_angle(turn) * 10.0, 500.0)
	_him._dash(at - Vector2.from_angle(turn) * 10.0, 500.0)
	for i in 5:
		var person: OfficeBoss = _her if i % 2 == 0 else _him
		var way := Vector2.from_angle(turn + i * PI + i * 0.35)
		person._after(0.35 + i * 0.65, func():
			person._act("yuk3" if person == _her else "cut", 0.95)
			person._warn(DangerShape.arc(at, way, 150.0, deg_to_rad(88)), 0.95, 2.3, func():
				_effects.play("yukhap_cut" if person == _her else "crush", at + way * (0.0 if person == _her else 60.0) + Vector2(0, -8), way.angle() if person == _her else 0.0, 2.4 if person == _her else 2.0)))
	return time


## 하트: 하트의 안쪽이 터지고, 이어서 바깥이 모두 터진다.
func _heart() -> float:
	var time := _begin("하트", 3.4)
	var at := _inside(_player.position, HEART_SIZE)
	_her._dash(at + Vector2(-HEART_SIZE - 14.0, 0), 500.0)
	_him._dash(at + Vector2(HEART_SIZE + 14.0, 0), 500.0)
	var heart := PackedVector2Array()
	for i in 48:
		var a := TAU * i / 48.0
		heart.append(at + Vector2(pow(sin(a), 3.0), -(13.0 * cos(a) - 5.0 * cos(2 * a) - 2.0 * cos(3 * a) - cos(4 * a)) / 16.0) * HEART_SIZE)
	var edge := PackedVector2Array([_area.position, Vector2(_area.end.x, _area.position.y), _area.end, Vector2(_area.position.x, _area.end.y)])
	_her._act("petals", 1.4)
	_her._warn(DangerShape.traced([heart], at), 1.4, 3.0, func():
		_effects.play("heart", at, 0.0, HEART_SIZE / 56.0)
		_her.shaken.emit(5.0))
	_him._after(1.4, func():
		_him._act("quake", 1.4)
		_him._warn(DangerShape.traced([edge, heart], at), 1.4, 3.5, func():
			_her.flashed.emit(PINK, 0.25, 0.35)
			_him.shaken.emit(8.0)
			for i in 10:
				_effects.play("plum_burst", at + Vector2.from_angle(TAU * i / 10.0) * randf_range(90.0, 160.0), 0.0, 1.3)))
	return time


## 받아치기: 이성현이 메친 자리로 유설의가 곧바로 작살을 던진다.
func _catch() -> float:
	var time := _begin("받아치기", 3.0)
	_him._dash(_player.position - _him._aim() * 30.0, 520.0)
	var away := _her.position.direction_to(_player.position)
	_her._dash(_inside(_player.position - away * 130.0, 24.0), 420.0)
	_him._after(0.35, func(): _him.grab(0.75, 2.2, func(): _him.toss(_him._aim())))
	for i in 2:
		_her._after(1.4 + i * 0.5, func(): _her.spear(_player.position, 0.75, 2.2))
	return time


## CQC: 번호가 적힌 자리가 한꺼번에 나타나고, 번호 순서대로 터진다.
func _cqc() -> float:
	var count := 6 if _her.trial else 4
	var gap := 0.4 if _her.trial else 0.5
	var time := _begin("CQC", 1.5 + count * gap + 0.2)
	_her.flashed.emit(Color("c8c4d0"), 0.6, 0.55)
	_effects.play("cqc", _her.position + Vector2(0, -14))
	_effects.play("cqc", _him.position + Vector2(0, -14))
	var turn := randf() * TAU
	for i in count:
		var at := _inside(_player.position + (Vector2.ZERO if i == 0 else Vector2.from_angle(turn + i * 2.2) * 58.0), 10.0)
		_burst_at(i, at, 1.5 + i * gap)
		_effects.number(at + Vector2(0, 8), str(i + 1), NUMBER, (1.5 + i * gap) * _her.tempo)
	return time


## 내려찍기, 작살, 메치기, 뇌전낙하가 차례로 돌아온다.
func _burst_at(turn: int, at: Vector2, time: float) -> void:
	# 저마다 처음 맡은 차례에만 힘을 모으고, 다음 차례는 떨어질 때 그 동작으로 휘두른다.
	if turn == 0:
		_him._act("slam", time)
	elif turn == 1:
		_her._act("sakjal", time)
	match turn % 4:
		0: _him._warn_circle(at, 42.0, time, 2.4, func(): _effects.play("seong_slam", at))
		1:
			var way := Vector2.from_angle(randf() * TAU)
			var from := at - way * 110.0
			_her._warn(DangerShape.line(from, at + way * 110.0, 12.0), time, 2.2, func(): _her._show_line("sakjal", from, at + way * 110.0, 120.0))
		2: _him._warn_circle(at, 36.0, time, 2.6, func():
			_him._motion.strike("suplex")
			_effects.play("suplex", at + Vector2(0, -20)))
		3: _her._warn_circle(at, 56.0, time, 3.0, func():
			_her._motion.strike("plunge")
			_effects.play("plunge", at + Vector2(0, -21), 0.0, 0.7)
			_her.shaken.emit(5.0))

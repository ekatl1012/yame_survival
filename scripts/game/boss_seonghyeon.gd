class_name BossSeonghyeon
extends OfficeBoss
## 이성현: 유설의가 맞을 공격을 대신 맞고, 유설의가 쓰러질 때 대신 쓰러진다. 다칠수록 강해진다.

signal shaken(power: float)

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_seonghyeon.png")
const STEEL := Color("7fd8d0")
const GUARD_INTERVAL := 10.0 ## 원호 방어
const GUARD_INTERVAL_TRIAL := 6.0
const GUARD_REACH := 150.0
const WALL_TIME := 3.0 ## 강화 방어
const WALL_ANGLE := 1.2 ## 막는 방향의 폭(라디안)
const GRIT_STEP := 0.05
const GRIT_POWER := 0.02
const GRIT_MAX := 0.3
const SLAMS := 3
const THROW := 84.0
const IMPOSSIBLE_MAX := 0.2 ## 시련: 플레이어의 가장 높은 스탯 10마다 1%

var _guard_wait := 3.0
var _guarded := 0 ## 시련: 지금까지 대신 맞은 수. 그만큼 반격이 커진다.
var _wall := 0.0
var _wall_way := Vector2.DOWN
var _ground := Node2D.new() ## 발밑의 표시와 막고 있는 방향


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 46.0
	_skills = [_crush, _slam, _suplex, _guard_up]
	_set_motion(MOVES, BossMotion.ROWS.seonghyeon)
	_ground.z_index = -1
	_ground.draw.connect(_draw_ground)
	add_child(_ground)


func _wife() -> BossSeolui:
	return duo.other(self) as BossSeolui if duo else null


func status() -> String:
	return "강화 방어" if _wall > 0.0 else "원호 방어" if _guard_wait <= 0.0 else "%d초" % ceili(_guard_wait)


func status_icon() -> String:
	return "plate"


## 불굴의 군인: 다칠수록 더 아프게 때리고 덜 다친다.
func grit() -> float:
	return minf(floorf((1.0 - hp / max_hp) / GRIT_STEP + 0.001) * GRIT_POWER, GRIT_MAX)


func reduce(amount: float) -> float:
	return super(amount) * (1.0 - grit())


func _against(_fighter: Fighter) -> float:
	var more := 0.0
	if trial: # 불가능을 가능하게 한 자
		for stat in PlayerStats.ORDER:
			more = maxf(more, minf(_player.stats.total(stat) * 0.001, IMPOSSIBLE_MAX))
	return (1.0 + grit()) * (1.0 + more)


func _passive_step(delta: float) -> void:
	_guard_wait -= delta
	if _wall > 0.0:
		_wall -= delta
		_busy = 0.1
		_wall_way = _wall_way.slerp(_aim(), minf(delta * 1.2, 1.0)) if not _wall_way.is_zero_approx() else _aim()
		if _wall <= 0.0:
			_burst_wall()
	_ground.queue_redraw()


func _use_skill() -> void:
	super()
	var mate := _wife()
	if mate:
		mate.assist(self)


# --- 기술 ---

func _close_in(gap := 38.0) -> void:
	if position.distance_to(_player.position) > gap + 14.0:
		_dash(_player.position - _aim() * gap, 420.0)


## 부수기: 다가가 앞을 세게 내려친다.
func _crush() -> void:
	_close_in()
	_after(0.12, func():
		var at := position + _aim() * 32.0
		_act("crush", 0.6)
		_warn_circle(at, 40.0, 0.6, 2.2, func():
			_effects.play("crush", at + Vector2(0, -4), 0.0, 1.3)
			shaken.emit(3.0)))


## 내려찍기: 맞으면 맞은 자리에 다시 내려찍는다.
func _slam() -> void:
	noted.emit("내려찍기")
	slam(_player.position, 40.0, 0.7, 2.0, SLAMS - 1)


func slam(at: Vector2, radius: float, time: float, ratio: float, again := 0) -> void:
	_dash(at - position.direction_to(at) * 16.0, 480.0)
	_act("slam", time)
	_warn_circle(at, radius, time, ratio, func():
		_effects.play("seong_slam", at, 0.0, radius / 44.0)
		shaken.emit(4.0), func(fighter: Fighter):
			if fighter == _player and again > 0:
				_after(0.15, func(): slam(_player.position, radius, time, ratio, again - 1)))


## 메치기: 맞으면 유설의가 있는 쪽으로 던져진다.
func _suplex() -> void:
	noted.emit("메치기")
	_close_in(30.0)
	_after(0.15, func(): grab(0.7, 3.0, func():
		var mate := _wife()
		toss(position.direction_to(mate.position) if mate else -_aim())))


func grab(time: float, ratio: float, thrown: Callable) -> void:
	var way := _aim()
	_act("suplex", time)
	_warn(DangerShape.arc(position, way, 66.0, deg_to_rad(50)), time, ratio, func():
		_effects.play("suplex", position + way * 26.0 + Vector2(0, -20))
		shaken.emit(5.0), func(fighter: Fighter):
			if fighter == _player:
				thrown.call())


func toss(way: Vector2) -> void:
	_player.dash(way * THROW, 0.25)


## 강화 방어: 바라보는 쪽에서 오는 공격을 모두 막고, 끝날 때 둘레를 친다.
func _guard_up() -> void:
	noted.emit("강화 방어")
	_wall = WALL_TIME
	_wall_way = _aim()
	_motion.wind("guard", 0.35) # 방패를 세운 채 끝날 때까지 버틴다.
	_effects.play("steel_guard", position + CHEST, 0.0, 1.2)


## 유설의가 운기조식을 하는 동안 플레이어와 유설의 사이에 서서 막는다.
func stand_guard() -> void:
	var mate := _wife()
	if mate == null or not is_able():
		return
	_stop()
	_dash(mate.position + mate.position.direction_to(_player.position) * 34.0, 520.0)
	_guard_up()


func _burst_wall() -> void:
	var at := position
	if not _motion.is_acting():
		_act("guard", 0.55)
	_warn_circle(at, 66.0, 0.55, 2.2, func():
		_effects.play("tremor", at, 0.0, 1.6)
		shaken.emit(5.0))


func _blocks() -> bool:
	return _wall > 0.0 and absf(_wall_way.angle_to(_aim())) <= WALL_ANGLE


func hit(amount: float, push: Vector2) -> bool:
	if _blocks():
		_effects.play("steel_guard", position + CHEST + _wall_way * 10.0, 0.0, 0.8)
		return false
	return super(amount, push)


# --- 유설의를 지키기 ---

func _can_help(mate: OfficeBoss) -> bool:
	return is_able() and mate.position.distance_to(position) <= GUARD_REACH


## 원호 방어: 정해진 때마다 한 번, 가까이 있는 유설의가 맞을 공격을 대신 맞는다.
func guard(mate: OfficeBoss, amount: float) -> bool:
	if not _can_help(mate):
		return false
	if (mate as BossSeolui).is_breathing() and _wall > 0.0 and absf(mate.position.direction_to(position).angle_to(mate.position.direction_to(_player.position))) <= WALL_ANGLE:
		_effects.play("steel_guard", position + CHEST, 0.0, 0.8)
		return true
	amount = reduce(amount)
	if _guard_wait > 0.0 or amount >= hp:
		return false
	_guard_wait = GUARD_INTERVAL_TRIAL if trial else GUARD_INTERVAL
	noted.emit("설의 씨, 괜찮으십니까?")
	_effects.play("steel_guard", mate.position + CHEST, 0.0, 1.2)
	super.hit(amount, Vector2.ZERO)
	if trial and not is_casting() and is_able():
		_counter()
	return true


## 시련: 막을 때마다 반격이 커진다.
func _counter() -> void:
	_guarded += 1
	_effects.number(position + Vector2(0, -76), "위력 +500", STEEL, 1.0, 24)
	var at := position
	var radius := minf(44.0 + _guarded * 6.0, 86.0)
	_act("slam", 0.9)
	_warn_circle(at, radius, 0.9, minf(2.0 + _guarded * 0.3, 4.0), func():
		_effects.play("seong_slam", at, 0.0, radius / 44.0)
		shaken.emit(6.0))


## 유설의 대신 쓰러진다.
func die_for(mate: OfficeBoss) -> void:
	_stop()
	_effects.play("heart", mate.position + CHEST, 0.0, 0.8)
	position = mate.position + mate.position.direction_to(_player.position) * 18.0
	noted.emit("설의 씨... 기다, 리겠습니다.")
	shaken.emit(6.0)
	hp = 0.0
	fallen.emit(false)


func _stop() -> void:
	super()
	_wall = 0.0
	_ground.queue_redraw()


## 원호 방어를 할 수 있으면 발밑에 방패 고리가, 막고 있으면 그 방향에 벽이 보인다.
func _draw_ground() -> void:
	if _guard_wait <= 0.0:
		for i in 24:
			_ground.draw_rect(Rect2((Vector2.from_angle(TAU * i / 24.0) * Vector2(17, 9)).round(), Vector2(2, 2)), Color(STEEL, 0.85))
	if _wall > 0.0:
		for i in 25:
			var way := _wall_way.rotated((i / 12.0 - 1.0) * WALL_ANGLE)
			_ground.draw_rect(Rect2((way * 27.0 + Vector2(0, -8)).round(), Vector2(3, 3)), STEEL)


# --- 시련 ---

func _trial_skills() -> Array[Callable]:
	return [_quake]


## 지축: 가운데에서 바깥으로 고리가 퍼진다. 고리와 고리 사이는 비어 있다.
func _quake() -> void:
	_close_in(60.0)
	_after(0.2, func():
		var at := position
		for i in 3:
			_after(i * 0.4, func():
				if i == 0:
					_act("quake", 0.8)
				_warn(DangerShape.ring(at, i * 44.0, i * 44.0 + 28.0), 0.8, 2.0, func():
					_effects.play("tremor", at, 0.0, (i * 44.0 + 28.0) / 40.0)
					shaken.emit(3.0))))

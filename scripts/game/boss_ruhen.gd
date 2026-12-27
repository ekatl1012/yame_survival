class_name BossRuhen
extends TerraBoss
## 뤼헨: 방패를 세우고 버티며, 아르가네스가 받을 피해를 나누어 받는다.

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_ruhen.png")
const PLATE := 0.03
const PLATE_TIME := 5.0
const BROKEN_STUN := 2.0
const RAM_WARNING := 0.9
const FIRE_TIME := 4.0
const FIRE_RATIO := 0.5

var _plate_left := 0.0


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 50.0
	_skills = [_ram_once, _harden]
	_set_motion(MOVES, BossMotion.ROWS.ruhen)


func _passive_step(delta: float) -> void:
	if _plate_left <= 0.0:
		return
	_plate_left -= delta
	if _plate_left <= 0.0 and shield > 0.0:
		shield = 0.0
		if not _motion.is_acting():
			_act("burst", 0.8)
		_warn_circle(position, 64.0, 0.8, 2.5, func():
			_effects.play("solid", position + CHEST)
			_effects.wave(position, 64.0, Color("e8d0a0")))


func _on_shield_broken() -> void:
	_plate_left = 0.0
	noted.emit("방패가 깨짐")
	stun(BROKEN_STUN)


## 아르가네스 대신 받는 피해. 이것으로는 쓰러지지 않는다.
func cover(amount: float) -> void:
	lose(minf(amount, maxf(hp + shield - 1.0, 0.0)))


func _ram_once() -> void:
	_ram(RAM_WARNING)
	if left_alone:
		_after(RAM_WARNING + 0.5, _ram.bind(RAM_WARNING))


## fire를 주면 지나간 길이 타오른다. wind는 방패를 당겨 힘을 모으는 시간으로, 앞선 공격이 아직 떨어지는 중이면 짧게 준다.
func _ram(time: float, fire := Callable(), wind := time) -> void:
	_after(time - wind, _act.bind("ram", wind))
	var from := position
	var way := _aim()
	var to := (from + way * clampf(from.distance_to(_player.position) + 50.0, 90.0, 190.0)).clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))
	_warn(DangerShape.line(from, to, 15.0), time, 2.0, func():
		_dash(to, 620.0)
		_effects.play("ram", to + CHEST, way.angle(), 1.4)
		if fire.is_valid():
			fire.call(from, to), func(fighter: Fighter): _shove(fighter, way * 56.0))


func _harden() -> void:
	if shield > 0.0:
		_ram_once()
		return
	shield = max_hp * PLATE * (2.0 if left_alone else 1.0)
	_plate_left = PLATE_TIME
	noted.emit("단단해지기")
	_motion.strike("harden")
	_effects.play("harden_up", position + CHEST)


## 불길 돌파: 세 번 돌진하고, 지나간 길이 파랗게 불탄다.
func joint(mate: OfficeBoss) -> float:
	noted.emit("불길 돌파")
	var fire := func(from: Vector2, to: Vector2):
		_effects.play("flame", mate.position + CHEST, mate.position.angle_to_point(to), 1.2)
		mate._motion.strike("flame")
		stains.add_fire(from, to, 14.0, FIRE_TIME, mate.damage * FIRE_RATIO)
	for i in 3:
		_after(i * 1.7, func():
			mate._act("flame", 1.2)
			_ram(1.2, fire))
	return 5.1


func on_left_alone() -> void:
	super()
	noted.emit("무너져도 선 자리")


# --- 시련 ---

func _trial_skills() -> Array[Callable]:
	return [_quake]


## 지축: 고리 네 개가 퍼져 나간 뒤 그대로 돌진한다.
func _quake() -> void:
	noted.emit("부딪쳐 쌓는 벽")
	var at := position
	_act("quake", 0.8)
	for i in 4:
		var inner := 10.0 + i * 44.0
		_after(i * 0.35, func(): _warn(DangerShape.ring(at, inner, inner + 26.0), 0.8, 2.0, func(): _effects.wave(at, inner + 26.0, Color("e8d0a0"))))
	_after(1.6, _ram.bind(RAM_WARNING, Callable(), 0.4))

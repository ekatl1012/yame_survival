class_name BossTanu
extends TerraBoss
## 타누: 체력이 줄 때마다 봉인이 풀려 강해지고, 기술을 쓸 때마다 자기 체력을 잃는다.

const LINES: Array[float] = [0.7, 0.4, 0.1]
const STAGE_POWER := 0.1
const COST := 0.01
const COST_ALONE := 0.02

var stage := 0 ## 풀린 봉인의 수

var _base := 0.0


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 46.0
	_skills = [_yap, _slam]


func pair_up() -> void:
	super()
	_base = damage


func status() -> String:
	return super() if shield > 0.0 else "%d / 3" % stage


func status_icon() -> String:
	return super() if shield > 0.0 else "seal"


func _use_skill() -> void:
	# 자해로는 쓰러지지 않는다.
	hp = maxf(hp - max_hp * (COST_ALONE if left_alone else COST), minf(hp, 1.0))
	if stage >= LINES.size() and _bullseye not in _skills:
		_skills.append(_bullseye)
	super()


func lose(amount: float) -> bool:
	var is_down := super(amount)
	if not is_down:
		_unseal(LINES.filter(func(line): return hp < max_hp * line).size())
	return is_down


func _unseal(count: int) -> void:
	if count <= stage:
		return
	stage = count
	if _base <= 0.0:
		_base = damage
	damage = _base * (1.0 + STAGE_POWER * stage)
	noted.emit("다인슬레이브" if stage == LINES.size() else "%d단계 봉인 해제" % stage)
	_effects.wave(position, 44.0, Color("d83038"))


func _yap() -> void:
	var way := _aim()
	_warn(DangerShape.arc(position, way, 80.0, deg_to_rad(62)), 0.6, 1.5, func(): _effects.play("yap", position + CHEST, way.angle(), 1.75))


## 진심 내려찍기!!: 내려찍고, 바깥 고리가 한 번 더 터진다.
func _slam() -> void:
	var at := _player.position
	slam_at(at, 1.0)
	_warn(DangerShape.ring(at, 42.0, 72.0), 1.4, 1.5, func(): _effects.wave(at, 72.0, Color("e05048")))


func slam_at(at: Vector2, time: float) -> void:
	_warn_circle(at, 40.0, time, 2.5, func():
		_dash(at + Vector2(0, -6), 900.0)
		_effects.play("tanu_slam", at + Vector2(0, 6), 0.0, 1.0))


func _bullseye() -> void:
	var from := position
	var to := _across(from, _aim())[1]
	noted.emit("불스아이네요!!!!")
	_warn(DangerShape.line(from, to, 8.0), 1.4, 4.0, func(): _show_line("bullseye", from + CHEST, to + CHEST, 156.0))


## 내가 돕겠다냥: 타누가 내려찍은 자리를 오태순이 벤다.
func joint(mate: OfficeBoss) -> float:
	mate.noted.emit("내가 돕겠다냥")
	for i in 3:
		_after(i * 2.1, func():
			var at := _player.position
			slam_at(at, 1.0)
			mate._after(1.0, func(): mate._cross_at(at, 76.0, 11.0, 0.8, 1.5, BossTaesun.LIGHT)))
	return 6.2


func on_left_alone() -> void:
	super()
	_unseal(LINES.size())


# --- 시련 ---

func _trial_skills() -> Array[Callable]:
	return [_frenzy]


## 진심 연타: 플레이어를 쫓아 세 번 내려찍고, 마지막에는 바깥 고리까지 터진다.
func _frenzy() -> void:
	for i in 3:
		_after(i * 0.7, func():
			var at := _player.position
			slam_at(at, 0.75)
			if i == 2:
				_warn(DangerShape.ring(at, 42.0, 84.0), 1.15, 2.0, func(): _effects.wave(at, 84.0, Color("e05048"))))

class_name BossYukino
extends TerraBoss
## 유키노: 멀리서 영혼을 쏘고, 발을 묶고, 달빛을 떨어뜨린다.

const MOVES := preload("res://assets/sprites/move_yukino.png")
const SNARE_TIME := 2.0
const DOMAIN_TIME := 6.0
const DOMAIN_INTERVAL := 25.0
const DOMAIN_INTERVAL_ALONE := 15.0
const BEATS := 3
const MOONS := 6
const CENTER := 56.0 ## 월식의 대단원에서 가운데 원의 반지름

var _domain_wait := 9.0


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 110.0
	_skills = [_souls, _shadow]
	_set_motion(MOVES, ["souls", "souls2", "shadow", "domain", "eclipse", "closing"])


func _passive_step(delta: float) -> void:
	_domain_wait -= delta


func _use_gimmick() -> bool:
	if _domain_wait > 0.0:
		return false
	_domain_wait = DOMAIN_INTERVAL_ALONE if left_alone else DOMAIN_INTERVAL
	noted.emit("감춰진 달의 이면")
	_effects.play("domain", _player.position, 0.0, 1.2)
	_player.dimmed_left = DOMAIN_TIME
	var inner := _area.grow(-18)
	for beat in BEATS:
		_after(beat * 2.0, func():
			_act("domain", 1.2)
			for i in MOONS:
				# 하나는 늘 플레이어 가까이에 떨어진다.
				var at := Vector2(randf_range(inner.position.x, inner.end.x), randf_range(inner.position.y, inner.end.y))
				if i == 0:
					at = (_player.position + Vector2.from_angle(randf() * TAU) * randf_range(0, 24)).clamp(inner.position, inner.end)
				_warn_circle(at, 28.0, 1.2, 2.0, func(): _effects.play("eclipse", at + Vector2(0, -26))))
	return true


func _use_skill() -> void:
	super()
	var mate := duo.other(self) if duo else null
	if mate:
		mate.assist(self)


func _souls() -> void:
	var count := 5 if left_alone else 3
	_act("souls", 0.8)
	for i in count:
		_after(i * 0.3, func():
			var from := position
			var to := _across(from, _aim())[1]
			_warn(DangerShape.line(from, to, 8.0), 0.8, 1.2,
					func():
						_motion.strike("souls2" if i % 2 else "souls")
						_effects.fly("soul", from + CHEST, from.direction_to(to), from.distance_to(to), 0.25)))


## 그림자의 권능: 발밑에서 검은 손이 솟는다.
func _shadow() -> void:
	var at := _player.position
	if not _motion.is_acting():
		_act("shadow", 1.0)
	_warn_circle(at, 30.0, 1.0, 1.0, func(): _effects.play("grip", at + Vector2(0, -8), 0.0, 1.5), func(fighter: Fighter):
		if fighter == _player:
			_player.snared_left = SNARE_TIME)


## 월식의 대단원: 바깥이 먼저, 이어서 가운데가 터진다.
func joint(_mate: OfficeBoss) -> float:
	noted.emit("월식의 대단원")
	var inner := _area.grow(-CENTER)
	var at := (_player.position + Vector2.from_angle(randf() * TAU) * randf_range(30.0, 80.0)).clamp(inner.position, inner.end)
	_act("eclipse", 1.4)
	_warn(DangerShape.outside(_area, at, CENTER), 1.4, 3.0, func(): _effects.play("total_eclipse", _area.get_center(), 0.0, 2.6))
	_after(1.95, _act.bind("shadow", 0.85)) # 바깥을 터뜨린 동작을 거둔 뒤, 가운데가 터질 때 지팡이를 짚는다.
	_after(1.4, func(): _warn_circle(at, CENTER, 1.4, 3.0, func(): _effects.play("total_eclipse", at + Vector2(0, -26), 0.0, 1.6)))
	return 3.0


func on_left_alone() -> void:
	super()
	_domain_wait = minf(_domain_wait, 4.0)
	noted.emit("월식")


# --- 시련 ---

func _trial_skills() -> Array[Callable]:
	return [_closing_moon, _grasping]


## 닫히는 달: 달 여덟 개가 둘레를 막고, 이어서 가운데가 터진다. 달과 달 사이로 빠져나가야 한다.
func _closing_moon() -> void:
	var middle := _player.position
	var turn := randf() * TAU
	_act("closing", 1.0)
	for i in 7: # 여덟 번째 자리는 비어 있다.
		var at := middle + Vector2.from_angle(turn + TAU * i / 8.0) * 66.0
		_after(i * 0.06, func(): _warn_circle(at, 26.0, 1.0, 1.8, func(): _effects.play("eclipse", at + Vector2(0, -26))))
	_after(0.5, func(): _warn_circle(middle, 40.0, 1.0, 3.0, func(): _effects.play("total_eclipse", middle + Vector2(0, -26))))


## 쫓아오는 그림자: 발밑에서 검은 손이 세 번 솟는다.
func _grasping() -> void:
	for i in 3:
		_after(i * 0.5, _shadow)

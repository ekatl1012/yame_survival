class_name BossYami
extends OfficeBoss
## 야미: 칼을 넣고 참는 동안 때리면, 맞은 만큼 발도의 줄이 늘어난다.

const PATIENCE_INTERVAL := 12.0
const PATIENCE_TIME := 4.0
const MAX_LINES := 5
const DRAW_WARNING := 0.9
const DRAW_RATIO := 3.0

var _patience_wait := PATIENCE_INTERVAL * 0.6
var _patience := 0.0 ## 참는 시간이 끝날 때까지
var _hits := 0
var _has_atoned := false ## 조감을 되살렸는지


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	_skills = [_step_cut, _breath, _danji]


func status() -> String:
	if _patience > 0.0:
		return "%d" % _lines()
	return "선행" if _can_atone() else ""


func status_icon() -> String:
	return "restraint" if _patience > 0.0 else "light"


func _can_atone() -> bool:
	return trial and not _has_atoned and duo != null and duo.other(self) is BossJogam


## 단 한 번의 악행과 수백 번의 선행(시련): 야미가 서 있으면 쓰러지는 조감을 한 번 되살린다. 되살렸으면 true.
func atone() -> bool:
	if not _can_atone():
		return false
	_has_atoned = true
	noted.emit("단 한 번의 악행과 수백 번의 선행")
	return true


func _lines() -> int:
	return clampi((2 if second else 1) + _hits, 1, MAX_LINES)


func _passive_step(delta: float) -> void:
	_patience_wait -= delta
	if _patience > 0.0:
		_patience -= delta
		_busy = 0.1
		if _patience <= 0.0:
			_draw_sword()


func _use_gimmick() -> bool:
	if _patience_wait > 0.0:
		return false
	_patience_wait = PATIENCE_INTERVAL
	_patience = PATIENCE_TIME
	_hits = 0
	noted.emit("지괴성도ㅡ페이셰니아")
	return true


func hit(amount: float, push: Vector2) -> bool:
	if _patience > 0.0:
		_hits += 1
	return super(amount, push)


## 발도: 플레이어를 지나는 줄들이 부챗살처럼 퍼진다.
func _draw_sword() -> void:
	var way := _aim()
	_effects.play("breath", position + CHEST, way.angle(), 1.4)
	for i in _lines():
		var turn := deg_to_rad(ceili(i / 2.0) * 32.0 * (1 if i % 2 else -1))
		var ends := _across(_player.position, way.rotated(turn))
		_warn(DangerShape.line(ends[0], ends[1], 12.0), DRAW_WARNING, DRAW_RATIO, func():
			_effects.line(ends[0], ends[0].direction_to(ends[1]), ends[0].distance_to(ends[1]), Color("d8c0ff")))
	_patience = 0.0


func _stop() -> void:
	super()
	_patience = 0.0


func _step_cut() -> void:
	var way := _aim()
	_warn(DangerShape.arc(position, way, 92.0, deg_to_rad(58)), 0.6, 2.0, func():
		_dash(position + way * 14.0, 200.0)
		_effects.play("step", position + CHEST, way.angle(), 2.0))


func _breath() -> void:
	var center := position + _aim() * minf(position.distance_to(_player.position), 90.0)
	for i in 2:
		var way := _aim().rotated(PI / 4 if i == 0 else -PI / 4)
		_after(i * 0.4, func():
			_warn(DangerShape.line(center - way * 90.0, center + way * 90.0, 13.0), 0.7, 2.0,
					func(): _effects.line(center - way * 90.0, way, 180.0, Color("c08cf4"))))


func _danji() -> void:
	var ends := _across(_player.position, _aim())
	var at := _player.position
	_warn(DangerShape.line(ends[0], ends[1], 17.0), 1.2, 5.0, func():
		_effects.play("danji", at, 0.0, 1.5)
		_effects.line(ends[0], ends[0].direction_to(ends[1]), ends[0].distance_to(ends[1]), Color("f0e4ff")))


# --- 시련 ---

func _trial_skills() -> Array[Callable]:
	return [_flurry]


## 난도: 플레이어를 쫓아 다섯 줄을 잇달아 긋고, 마지막에 제 둘레를 크게 벤다.
func _flurry() -> void:
	var turn := randf() * TAU
	for i in 5:
		_after(i * 0.32, func(): _cut(_player.position, Vector2.from_angle(turn + i * 2.4), 10.0, 0.7, 1.7, Color("c08cf4")))
	_after(1.7, func():
		var at := position
		_warn_circle(at, 78.0, 0.7, 2.5, func(): _effects.wave(at, 78.0, Color("d8c0ff"))))

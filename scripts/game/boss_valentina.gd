class_name BossValentina
extends OfficeBoss
## 발렌치나: 플레이어의 공격이 빗나갈 때마다 예지안으로 곧바로 되받아친다. 빗나간 공격이 다 쌓이면 처분으로 무대를 다섯 번 가로지른다.
## 싸움이 길어질수록 팔레르모 해체 검술이 쌓여 계속 아파진다.

signal shaken(power: float)

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_valentina.png")
const WALK := 66.0
const SECOND_INTERVAL := 0.8 ## 2막에서 기술 사이의 간격에 곱하는 값
## 기술마다 빨간 자리에서 걸어 나와야 하는 가장 먼 거리(도트)
const WAY_OUT := {"colpi": 30.0, "coniglio": 13.0, "elefante": 62.0, "disposal": 40.0, "cervo": 52.0}
const NOTICE := 0.35 ## 빨간 자리를 알아보고 발을 떼는 시간(초)
const FAIR_SPEED := 86.0 ## 첫 보스 웨이브의 예고는 이 속도(민첩 10)로도 걸어 나올 수 있게 준다.
const FAIR_SPEED_STEP := 2.0 ## 웨이브마다 그 속도가 빨라져, 예고가 원래 길이로 돌아간다.

# 예지안
const COUNT_MAX := 10
const TRIAL_COUNT_MAX := 7
const COUNTER_GAP := 1.5 ## 반격과 반격 사이(초). 그 사이에 빗나간 공격은 세지 않는다.
const COUNTER_RATIO := 1.2
const COUNTER_TURNS := [0.0, 0.3, -0.3, 0.6, -0.6] ## 다른 예고와 겹쳐 나갈 곳이 없으면 이만큼 비껴 긋는다(라디안).
const COUNTER_DELAY := 0.25 ## 그래도 없으면 예고를 이만큼씩 늘린다(초).
const EVADE_LINE := 0.7 ## 시련: 체력이 이 비율 아래로 내려가면 공격을 피한다.
const EVADE := 0.25

# 팔레르모 해체 검술
const PALERMO_EVERY := 60.0
const TRIAL_PALERMO_EVERY := 40.0
const PALERMO_POWER := 0.1

# 기술. 시간은 예고(초), RATIO는 베기 한 번의 피해(공격력의 배수)
const CLOSE_SPEED := 620.0
const CLOSE_IN := 0.18
const COLPI_TIME := 0.8
const COLPI_GAP := 0.32
const COLPI_RADIUS := 84.0
const COLPI_HALF := 32.0 ## 부채꼴 각도의 절반(도)
const COLPI_REACH := 62.0 ## 이보다 멀면 다가선 뒤에 벤다.
const COLPI_RATIO := 1.2
const CONIGLIO_TIME := 0.6
const CONIGLIO_LENGTH := 240.0
const CONIGLIO_WIDTH := 12.0 ## 폭의 절반
const CONIGLIO_RATIO := 1.8
const DASH_SPEED := 1300.0
const ELEFANTE_TIME := 1.1
const ELEFANTE_GAP := 0.3
const ELEFANTE_COUNT := 4
const ELEFANTE_RADIUS := 56.0
const ELEFANTE_STEP := 48.0
const ELEFANTE_RATIO := 1.5
const DISPOSAL_TIME := 1.6
const DISPOSAL_GAP := 0.24
const DISPOSAL_COUNT := 5
const DISPOSAL_WIDTH := 40.0 ## 폭의 절반
const DISPOSAL_RATIO := 1.7
const CROSS_SHIFT := [0.0, -0.5, 0.5, -0.25, 0.25] ## 띠 안에서 줄마다 비켜난 정도(폭의 절반의 배수)
const CROSS_TILT := [0.0, 0.05, -0.05, -0.03, 0.03]
const DISPOSAL_SPEED := 2600.0
const DISPOSAL_REST := 2.5 ## 처분을 쓰고 쉬는 시간(초). 때릴 기회다.
const CERVO_TIME := 0.95
const CERVO_COUNT := 3
const CERVO_GAP := 0.2
const CERVO_RADIUS := 52.0
const CERVO_LEAP := 130.0 ## 한 번에 뛰는 가장 먼 거리
const CERVO_SHORT := 22.0 ## 플레이어의 이만큼 앞에 내려앉는다.
const CERVO_FLY := 0.16 ## 뛰어 있는 시간(초)
const CERVO_RATIO := 1.4
const DRAWN := {"val_colpi": 62.0, "val_cervo": 74.0, "val_elefante": 82.0, "val_coniglio": 200.0, "val_disposal": 420.0} ## 그림 속 반지름이나 길이

const PIP := Vector2(5, 4)
const PIP_COLOR := Color("e8c25a")
const PIP_FULL := Color("ff5a48")

var misses := 0 ## 빗나간 공격의 수
var palermo := 0 ## 팔레르모 해체 검술이 쌓인 수
var is_disposing := false
var mimic: Mimic ## 지금 나가고 있는 플레이어의 공격을 알려 준다. Game이 채운다.

var _fair_speed := FAIR_SPEED
var _age := 0.0 ## 싸움이 이어진 시간(초)
var _counter_wait := 0.0
var _rest := 0.0


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	faction = "finger"
	keep = 66.0
	skill_interval = 1.7
	_skills = [_colpi, _coniglio, _elefante]
	_set_motion(MOVES, BossMotion.ROWS.valentina)
	_fair_speed += FAIR_SPEED_STEP * maxi(wave - 10, 0)


func _trial_skills() -> Array[Callable]:
	return [_cervo]


func status() -> String:
	return "%d" % misses if misses > 0 else ""


func status_icon() -> String:
	return "eye"


func count_max() -> int:
	return TRIAL_COUNT_MAX if trial else COUNT_MAX


func step(delta: float, alone: bool) -> void:
	_age += delta
	_counter_wait = maxf(_counter_wait - delta, 0.0)
	_rest = maxf(_rest - delta, 0.0)
	var stacks := int(_age / (TRIAL_PALERMO_EVERY if trial else PALERMO_EVERY))
	if stacks > palermo:
		palermo = stacks
		noted.emit("팔레르모 해체 검술")
	super(delta, alone)


func _against(_fighter: Fighter) -> float:
	return 1.0 + PALERMO_POWER * palermo


func _ghost_color() -> Color:
	return Color(0.95, 0.5, 0.4)


func _walk(delta: float) -> bool:
	var off := position.distance_to(_player.position) - keep
	if absf(off) < 10.0:
		return false
	var at := position + position.direction_to(_player.position) * signf(off) * WALK * stride() * delta
	position = at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))
	return true


func _on_second() -> void:
	skill_interval *= SECOND_INTERVAL


## 끊기면 처분도 끝난다.
func _stop() -> void:
	super()
	is_disposing = false
	_rest = 0.0


# --- 예지안 ---

## 플레이어의 공격이 빗나갔다. 곧바로 코닐리오로 되받아치고, 다 쌓이면 처분을 쓴다.
func on_missed() -> void:
	if is_disposing or _rest > 0.0 or _counter_wait > 0.0 or misses >= count_max() or not is_able():
		return
	_counter_wait = COUNTER_GAP
	misses += 1
	queue_redraw()
	if misses >= count_max():
		_wait = 0.0 # 하던 것이 끝나는 대로 처분
		return
	noted.emit("예지안")
	_coniglio(true)


## 시련: 공격 하나를 통째로 피한다. 여러 번 베는 공격도 한 번만 정한다. 소환수의 공격은 피하지 않는다.
func dodges() -> bool:
	if not trial or mimic == null or hp >= max_hp * EVADE_LINE or not is_able():
		return false
	var move := mimic.current()
	if move.is_empty():
		return false
	if not move.has("evaded"):
		move.evaded = randf() < EVADE
	return move.evaded


## 빗나간 공격이 다 쌓였으면 처분을 쓴다.
func _use_gimmick() -> bool:
	if misses < count_max():
		return false
	_disposal()
	return true


## 머리 위의 칸들: 빗나간 공격의 수
func _draw() -> void:
	var count := count_max()
	var width := count * (PIP.x + 1.0) - 1.0
	var at := Vector2(-roundf(width / 2.0), -74)
	draw_rect(Rect2(at - Vector2.ONE, Vector2(width, PIP.y) + Vector2.ONE * 2.0), Color("0c0a10"))
	for i in count:
		draw_rect(Rect2(at + Vector2(i * (PIP.x + 1.0), 0), PIP), (PIP_FULL if misses >= count - 2 else PIP_COLOR) if i < misses else Color("6a5254"))


# --- 예고 ---

## 예고가 그 자리에서 걸어 나올 시간보다 짧지 않게 한다. 시련에서는 봐주지 않는다.
func _fair(id: String, time: float) -> float:
	return time if trial else maxf(time, (NOTICE + WAY_OUT[id] / _fair_speed) / tempo)


## 이 모양까지 떨어질 때, 플레이어가 time초 안에 걸어 나갈 수 있는 빈자리가 있는지
func has_way_out(shape: DangerShape, time: float) -> bool:
	var reach := maxf(time * tempo - NOTICE, 0.0) * (minf(_player.stats.move_speed(), _fair_speed) if not trial else _player.stats.move_speed())
	var inner := _area.grow(-6)
	for ring in range(0, int(reach) + 1, 6):
		for i in 16:
			var at := _player.position + Vector2.from_angle(TAU * i / 16.0) * ring
			if inner.has_point(at) and not shape.has(at) and not danger.zones.any(func(zone): return Danger.covers(zone, at)):
				return true
	return false


func _face(way: Vector2) -> void:
	if absf(way.x) > 0.05:
		_sprite.flip_h = way.x < 0.0


## 베는 순간의 동작과 연출. 반격이 끼어들어도 제 동작으로 벤다.
func _slash(move: String, way: Vector2, sheet: String, at: Vector2, size: float, angle := 0.0, mirrored := false) -> void:
	_face(way)
	_motion.strike(move)
	_effects.play(sheet, at, angle, size, false, mirrored)


# --- 기술 ---

## 콜피 디 탈리오: 정면의 좁은 부채꼴을 두 번 벤다.
func _colpi() -> void:
	noted.emit("콜피 디 탈리오")
	if position.distance_to(_player.position) > COLPI_REACH:
		_dash(_player.position - _aim() * COLPI_REACH * 0.8, CLOSE_SPEED)
		_after(CLOSE_IN, _colpi_cut)
	else:
		_colpi_cut()


func _colpi_cut() -> void:
	_dash_speed = 0.0
	var from := position
	var way := _aim()
	var time := _fair("colpi", COLPI_TIME)
	var shape := DangerShape.arc(from, way, COLPI_RADIUS, deg_to_rad(COLPI_HALF))
	var size: float = COLPI_RADIUS / DRAWN.val_colpi
	_face(way)
	_act("colpi", time)
	_warn(shape, time, COLPI_RATIO, func(): _slash("colpi", way, "val_colpi", from, size, way.angle()))
	_warn(shape, time + COLPI_GAP, COLPI_RATIO, func():
		_slash("colpi2", way, "val_colpi2", from, size, way.angle(), true)
		shaken.emit(2.0))


## 세치오나투라 디 코닐리오: 가는 직선을 그으며 스쳐 지나간다. 반격은 다른 예고와 겹쳐도 나갈 곳을 남긴다.
func _coniglio(is_counter := false) -> void:
	if not is_counter:
		noted.emit("세치오나투라 디 코닐리오")
	_dash_speed = 0.0
	var from := position
	var way := _aim()
	var time := _fair("coniglio", CONIGLIO_TIME)
	var size := maxf(CONIGLIO_LENGTH, from.distance_to(_player.position) + 60.0) / CONIGLIO_LENGTH
	var length := CONIGLIO_LENGTH * size
	var shape := _coniglio_line(from, way, size)
	if is_counter:
		var found := false
		for i in 6:
			for turn: float in COUNTER_TURNS:
				shape = _coniglio_line(from, way.rotated(turn), size)
				if has_way_out(shape, time):
					way = way.rotated(turn)
					found = true
					break
			if found:
				break
			time += COUNTER_DELAY
		if not found: # 빠져나갈 길을 못 찾았으면 곧게 벤다.
			shape = _coniglio_line(from, way, size)
	_face(way)
	_act("coniglio", time)
	var to := from + way * length
	_warn(shape, time, COUNTER_RATIO if is_counter else CONIGLIO_RATIO, func():
		_slash("coniglio", way, "val_coniglio", from.lerp(to, 0.5), length / DRAWN.val_coniglio, way.angle())
		_dash(_stay_in(from, to), DASH_SPEED)
		shaken.emit(2.0))


static func _coniglio_line(from: Vector2, way: Vector2, size: float) -> DangerShape:
	return DangerShape.line(from, from + way * CONIGLIO_LENGTH * size, CONIGLIO_WIDTH * size)


## 줄을 벗어나지 않고 무대 안에서 멈출 자리
func _stay_in(from: Vector2, to: Vector2) -> Vector2:
	var inner := Rect2(_area.position + Vector2(20, 30), _area.size - Vector2(40, 38))
	for i in 20:
		var at := to.lerp(from, i / 20.0)
		if inner.has_point(at):
			return at
	return from


## 세치오나투라 디 엘레판테: 앞으로 나아가며 이어진 네 원을 차례로 벤다.
func _elefante() -> void:
	noted.emit("세치오나투라 디 엘레판테")
	var way := _aim()
	var time := _fair("elefante", ELEFANTE_TIME)
	var inner := _area.grow(-30)
	_face(way)
	_act("elefante", time)
	for i in ELEFANTE_COUNT:
		var at := (position + way * ELEFANTE_STEP * (i + 0.5)).clamp(inner.position, inner.end)
		var is_last := i == ELEFANTE_COUNT - 1
		_warn_circle(at, ELEFANTE_RADIUS, time + ELEFANTE_GAP * i, ELEFANTE_RATIO, func():
			_slash("elefante_end" if is_last else "elefante2" if i % 2 else "elefante", way, "val_elefante_end" if is_last else "val_elefante", at, ELEFANTE_RADIUS / DRAWN.val_elefante, way.angle(), i % 2 == 1)
			_dash(at, CLOSE_SPEED)
			shaken.emit(5.0 if is_last else 2.0))


## 처분: 플레이어를 지나 무대를 가로지르는 굵은 띠를 다섯 번 오가며 벤 뒤 숨을 고른다.
func _disposal() -> void:
	noted.emit("처분")
	is_disposing = true
	misses = 0
	queue_redraw()
	var way := _aim()
	var time := _fair("disposal", DISPOSAL_TIME)
	_face(way)
	_act("disposal", time)
	shaken.emit(3.0)
	_cross(0, _across(_player.position, way), time)


## 띠를 한 번 가로지르고 곧바로 다음 번을 예고한다. 띠는 다섯 번이 끝날 때까지 그대로 붉다.
func _cross(turn: int, ends: Array[Vector2], time: float) -> void:
	var is_last := turn == DISPOSAL_COUNT - 1
	var from := ends[turn % 2]
	var to := ends[1 - turn % 2]
	var ray := from.direction_to(to)
	var middle: Vector2 = from.lerp(to, 0.5) + ends[0].direction_to(ends[1]).orthogonal() * DISPOSAL_WIDTH * CROSS_SHIFT[turn]
	_warn(DangerShape.line(ends[0], ends[1], DISPOSAL_WIDTH), time, DISPOSAL_RATIO, func():
		if turn > 0: # 첫 번째는 선 자리에서 뛰쳐나가고, 그 뒤로는 양 끝을 오간다.
			position = _stay_in(to, from)
		_slash("disposal2" if turn % 2 else "disposal", ray, "val_disposal", middle, from.distance_to(to) / DRAWN.val_disposal, ray.angle() + CROSS_TILT[turn])
		_dash(_stay_in(from, to), DISPOSAL_SPEED)
		shaken.emit(4.0)
		if is_last:
			_finish_disposal()
		else:
			_cross(turn + 1, ends, DISPOSAL_GAP), func(fighter: Fighter):
		if is_last: # 멈춰 선 뒤에 붉은 십자가 늦게 터진다. 피해는 이미 주었다.
			_after(0.25, func(): _effects.play("val_cross", fighter.position + CHEST)))


func _finish_disposal() -> void:
	is_disposing = false
	_rest = DISPOSAL_REST
	_busy = maxf(_busy, DISPOSAL_REST)


## 세치오나투라 디 체르보(시련): 플레이어에게 세 번 뛰어들며 내려앉을 때마다 둘레를 벤다.
func _cervo() -> void:
	noted.emit("세치오나투라 디 체르보")
	_leap(0)


func _leap(turn: int) -> void:
	var gap := position.distance_to(_player.position)
	var way := _aim()
	var inner := _area.grow(-30)
	var at := (position + way * clampf(gap - CERVO_SHORT, 0.0, CERVO_LEAP)).clamp(inner.position, inner.end)
	var time := _fair("cervo", CERVO_TIME)
	_face(way)
	_act("cervo", time)
	_after(time - CERVO_FLY, func(): _dash(at, maxf(position.distance_to(at), 1.0) / CERVO_FLY))
	_warn_circle(at, CERVO_RADIUS, time, CERVO_RATIO, func():
		_slash("cervo2" if turn % 2 else "cervo", way, "val_cervo", at, CERVO_RADIUS / DRAWN.val_cervo, way.angle(), turn % 2 == 1)
		shaken.emit(3.0)
		if turn < CERVO_COUNT - 1:
			_after(CERVO_GAP, _leap.bind(turn + 1)))

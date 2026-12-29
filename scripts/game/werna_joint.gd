class_name WernaJoint
extends Node2D
## 베르나와 세레스가 함께 쓰는 기술: 별빛 붕대, 양털 폭죽, 등을 맡기다. 눈앞의 기억과 시련의 마주하기도 여기서 이끈다.
## 바닥에 놓이는 붕대, 양털, 바위, 금빛 자리를 그린다.

const WOOL := preload("res://assets/sprites/wool_ball.png") ## 보통 때와 터지기 직전
const WOOL_SIZE := 28.0
const WOOL_DRAWN := 41.0 ## 그림에 그려진 터지는 크기
const ROLL_TIME := 0.45
const LEAD := 0.6 ## 양털이 자리를 잡고, 붕대를 당기기까지
const SPIN_WARNING := 1.0 ## 붕대가 돌기 전에 멈춰 있는 시간(초)
const STONE_CELL := Rect2(576, 0, 96, 96) ## garden_props의 바위
const STONE_HALF := 17.0 ## 바위가 가리는 폭의 절반
const STONE_DEPTH := 64.0 ## 바위 뒤로 가려지는 길이
const STONE_APART := 0.42 ## 세레스가 보기에 바위끼리 떨어진 각도(라디안)
const CRUMBLE := 0.35 ## 시련에서 솟은 바위가 무너질 때까지
const BACK_SHOT := 0.6
const BEHIND := 28.0 ## 등을 맡기다: 세레스가 베르나의 뒤에 선 거리
const GOLD := Color("f2cf5c")
const LIGHT := Color("fff3c4")
const DARK := Color("a8752a")

var kind := "" ## 지금 하는 것. ribbon, wool, back, memory, face

var _werna: BossWerna
var _ceres: BossCeres
var _player: Player
var _effects: Effects
var _area: Rect2
var _bag: Array[Callable] = []

var _left := 0.0
var _age := 0.0
var _hand := {} ## 별빛 붕대의 자리
var _center := Vector2.ZERO
var _angle := 0.0
var _turn := 1.0
var _beat := 0.0
var _wall := Vector2.DOWN ## 베르나가 막고 있는 방향
var _balls: Array[Dictionary] = [] ## 놓인 양털 {from, at, ready}
var _rolls: Array[Dictionary] = [] ## 굴러가는 양털 {from, to, age}
var _stones: Array[Vector2] = []
var _props: Texture2D = load(Garden.PROPS)
var _stone_age := 0.0
var _gold := Vector2.INF ## 마주하기의 금빛 자리
var _round := 0
var _faced := 0 ## 금빛 자리에 들어가 버틴 횟수
var _wait := 0.0


func _init(werna: BossWerna, ceres: BossCeres, player: Player, effects: Effects, area: Rect2) -> void:
	_werna = werna
	_ceres = ceres
	_player = player
	_effects = effects
	_area = area
	z_index = -4


## 다음 합동기를 시작한다. 끝날 때까지 걸리는 시간(초, 예고의 배수를 곱하기 전)을 돌려준다.
func start() -> float:
	if _bag.is_empty():
		_bag = [_ribbon, _crackers, _back_to_back]
		_bag.shuffle()
	return _bag.pop_back().call()


## 하던 것을 거둔다. 둘 다 준비하던 공격도 사라진다.
func stop() -> void:
	if kind == "":
		return
	_finish()
	_werna._stop()
	_ceres._stop()


func _finish() -> void:
	if kind in ["ribbon", "back"]: # 버티던 자세를 거둔다.
		_werna._motion.land()
		_ceres._motion.land()
	kind = ""
	_balls.clear()
	_stones.clear()
	_gold = Vector2.INF
	if not _hand.is_empty():
		_werna.danger.remove_moving(_hand)
		_hand = {}


## 눈앞의 기억이나 마주하기가 이어지는 중인지
func is_facing() -> bool:
	return kind in ["memory", "face"]


func _exit_tree() -> void:
	_finish()


func _begin(new_kind: String, title: String, time: float) -> float:
	kind = new_kind
	_left = time * _werna.tempo
	_age = 0.0
	_werna.noted.emit(title)
	return time


func _inside(at: Vector2, margin: float) -> Vector2:
	var inner := _area.grow(-margin)
	return at.clamp(inner.position, inner.end)


func step(delta: float) -> void:
	if kind == "":
		return
	if not _werna.is_able() or not _ceres.is_able():
		stop()
		return
	_left -= delta
	_age += delta
	for person: OfficeBoss in [_werna, _ceres]:
		person._busy = maxf(person._busy, 0.1)
	match kind:
		"ribbon": _step_ribbon(delta)
		"back": _step_back(delta)
		"memory", "face": _step_memory(delta)
	if _left <= 0.0 and kind != "":
		_finish()


func _strike(shape: DangerShape, ratio: float) -> void:
	var fighters: Array[Fighter] = _player.company()
	for fighter in fighters:
		if shape.has(fighter.position):
			fighter.take_damage(Piece.dice(1, _werna.damage * _werna.heft(ratio)), _werna)


# --- 별빛 붕대 ---

## 둘 사이에 팽팽히 걸린 금빛 붕대가 천천히 반 바퀴 돈다.
func _ribbon() -> float:
	_center = _inside(_player.position + _player.position.direction_to(_area.get_center()) * 60.0, 50.0)
	_angle = _center.angle_to_point(_player.position) + PI / 2.0
	_turn = [-1.0, 1.0].pick_random()
	var time := _begin("ribbon", "별빛 붕대", SPIN_WARNING + Balance.PAIR_RIBBON_TIME / _werna.tempo)
	_hand = _werna.danger.add_moving(_ribbon_shape())
	_werna._act("wrap", SPIN_WARNING)
	_ceres._act("pull", SPIN_WARNING)
	return time


func _ribbon_shape() -> DangerShape:
	var way := Vector2.from_angle(_angle) * Balance.PAIR_RIBBON.x
	return DangerShape.line(_center - way, _center + way, Balance.PAIR_RIBBON.y)


func _step_ribbon(delta: float) -> void:
	var is_moving := _left < Balance.PAIR_RIBBON_TIME
	if is_moving:
		_hand.warned = false
		_angle += PI / Balance.PAIR_RIBBON_TIME * _turn * delta
	_hand.shape = _ribbon_shape()
	var way := Vector2.from_angle(_angle) * Balance.PAIR_RIBBON.x
	for person: OfficeBoss in [_werna, _ceres]:
		person._dash_speed = 0.0
		person.position = person.position.move_toward(_center + way * (1.0 if person == _werna else -1.0), 500.0 * delta)
		person._sprite.flip_h = (_center.x < person.position.x) != (person == _werna) # 베르나는 붕대를 등 뒤로 당긴다.
	if is_moving:
		_strike(_hand.shape, Balance.PAIR_RIBBON_POWER)


# --- 양털 폭죽 ---

## 양털 세 뭉치를 세레스가 차례로 쏜다. 터질 뭉치가 먼저 반짝인다.
func _crackers() -> float:
	var turn := randf() * TAU
	var spots := [_player.position, _player.position + Vector2.from_angle(turn) * 82.0, _player.position + Vector2.from_angle(turn + 1.9) * 82.0]
	spots.shuffle()
	_werna._act("wool", LEAD)
	_werna._after(LEAD, _werna._motion.land)
	for i in spots.size():
		var ball := {"from": _werna.position, "at": _inside(spots[i], 16.0), "ready": false}
		_balls.append(ball)
		_ceres._after(LEAD + i * Balance.PAIR_CRACKER_GAP, _light.bind(ball))
	return _begin("wool", "양털 폭죽", LEAD + (spots.size() - 1) * Balance.PAIR_CRACKER_GAP + Balance.PAIR_CRACKER_TIME + 0.15)


func _light(ball: Dictionary) -> void:
	ball.ready = true
	_ceres._act("bang", Balance.PAIR_CRACKER_TIME)
	_ceres._warn_circle(ball.at, Balance.PAIR_CRACKER_RADIUS, Balance.PAIR_CRACKER_TIME, Balance.PAIR_CRACKER_POWER, func():
		_balls.erase(ball)
		_ceres._motion.strike("bang")
		_ceres.trace(ball.at)
		_effects.play("wool_burst", ball.at, 0.0, Balance.PAIR_CRACKER_RADIUS / WOOL_DRAWN)
		_ceres.shaken.emit(4.0))


## 따스한 양털이 띠를 따라 굴러가는 모습
func roll(from: Vector2, to: Vector2) -> void:
	_rolls.append({"from": from, "to": to, "age": 0.0})


# --- 등을 맡기다 ---

## 베르나가 앞에서 막고, 세레스가 그 뒤에서 쏜다.
func _back_to_back() -> float:
	_wall = _ceres.position.direction_to(_player.position)
	_beat = LEAD
	_werna._act("guard", LEAD)
	return _begin("back", "등을 맡기다", Balance.PAIR_BACK_TIME / _werna.tempo)


func _step_back(delta: float) -> void:
	_wall = _wall.rotated(clampf(_wall.angle_to(_ceres.position.direction_to(_player.position)), -Balance.PAIR_BACK_TURN * delta, Balance.PAIR_BACK_TURN * delta))
	_werna._dash_speed = 0.0
	_werna.position = _werna.position.move_toward(_ceres.position + _wall * BEHIND, 420.0 * delta)
	_beat -= delta
	if _beat <= 0.0 and _left > BACK_SHOT * _ceres.tempo + 0.05:
		_beat = Balance.PAIR_BACK_GAP
		_ceres._act("bang", BACK_SHOT)
		_ceres._shoot(_ceres._aim(), BACK_SHOT, Balance.GUN_BANG_POWER)


## 베르나의 보호막에 막히는 쪽에서 온 공격인지. 둘 다 지켜 준다.
func blocks(person: OfficeBoss) -> bool:
	return kind == "back" and absf(_wall.angle_to(person.position.direction_to(_player.position))) <= Balance.PAIR_BACK_ANGLE


# --- 눈앞의 기억, 마주하기 ---

## 세레스가 화면 전체를 세 번 쏜다. 보통은 바위 뒤가, 시련에서는 베르나 바로 앞의 금빛 자리가 안전하다.
func remember() -> void:
	_round = 0
	_faced = 0
	_wait = 0.9
	_begin("face" if _werna.trial else "memory", "마주하기" if _werna.trial else "눈앞의 기억", 0.0)
	_left = INF
	var top := Vector2(_area.get_center().x, _area.position.y + 48.0)
	_ceres._dash(top, 520.0)
	if not _werna.trial:
		_werna._dash(top + Vector2(44, 0), 520.0)


func _step_memory(delta: float) -> void:
	_stone_age += delta
	if kind == "face" and not _stones.is_empty() and _stone_age >= CRUMBLE:
		_break_stones()
	if _ceres.danger.left(_ceres) > 0.0:
		return
	_wait -= delta
	if _wait > 0.0:
		return
	if _round >= Balance.PAIR_MEMORY_ROUNDS:
		var has_faced := kind == "face" and _faced >= Balance.PAIR_MEMORY_ROUNDS
		_finish()
		if has_faced:
			for person: OfficeBoss in [_werna, _ceres]:
				person.stun(Balance.PAIR_FACE_STUN)
		return
	_round += 1
	_wait = 0.35
	_stone_age = 0.0
	_put_stones()
	if kind == "face":
		_face()
	else:
		_hide()


func _break_stones() -> void:
	for at in _stones:
		_effects.shatter(at + Vector2(0, -10))
	_stones.clear()


## 첫 바위의 뒤는 플레이어의 가까이에 있다. 나머지는 가려지는 자리가 겹치지 않게 놓는다.
func _put_stones() -> void:
	_stones.clear()
	var eye := _ceres.position
	var near := _inside(_player.position + Vector2.from_angle(randf() * TAU) * Balance.PAIR_MEMORY_REACH, 50.0)
	if near.distance_to(eye) < 110.0:
		near = _inside(eye + eye.direction_to(near) * 110.0, 50.0)
	_stones.append(near - eye.direction_to(near) * STONE_DEPTH * 0.5)
	var inner := _area.grow(-46.0)
	for i in 80:
		if _stones.size() >= 3:
			break
		var at := inner.position + Vector2(randf(), randf()) * inner.size
		if at.distance_to(eye) >= 90.0 and _stones.all(func(stone): return absf(eye.direction_to(at).angle_to(eye.direction_to(stone))) >= STONE_APART):
			_stones.append(at)


## 바위 뒤로 가려지는 자리
func _shadow(stone: Vector2) -> PackedVector2Array:
	var way := _ceres.position.direction_to(stone)
	var side := way.orthogonal()
	return PackedVector2Array([stone + side * STONE_HALF, stone + way * STONE_DEPTH + side * STONE_HALF * 1.25, stone + way * STONE_DEPTH - side * STONE_HALF * 1.25, stone - side * STONE_HALF])


func _hide() -> void:
	var border := PackedVector2Array([_area.position, Vector2(_area.end.x, _area.position.y), _area.end, Vector2(_area.position.x, _area.end.y)])
	var outline: Array[PackedVector2Array] = [border]
	for stone in _stones:
		outline.append_array(Geometry2D.intersect_polygons(border, _shadow(stone)))
	_ceres._act("holy", Balance.PAIR_MEMORY_TIME)
	_ceres._warn(DangerShape.traced(outline, _ceres.position), Balance.PAIR_MEMORY_TIME, Balance.PAIR_MEMORY_POWER, func():
		_show_volley()
		_break_stones())


## 금빛 자리는 이동 속도가 절반이어도 닿는 거리에 생긴다. 베르나는 세레스와 그 자리 사이에 선다.
func _face() -> void:
	var time: float = Balance.PAIR_MEMORY_TIME * _ceres.tempo - 0.8
	var reach := minf(minf(Balance.BASE_MOVE_SPEED, _player.move_speed()) * 0.5 * time, Balance.PAIR_MEMORY_REACH + Balance.PAIR_FACE_RADIUS)
	_gold = _inside(_player.position + Vector2.from_angle(randf() * TAU) * reach, Balance.PAIR_FACE_RADIUS + 4.0)
	_werna._dash(_gold + _gold.direction_to(_ceres.position) * (Balance.PAIR_FACE_RADIUS + 6.0), 520.0)
	var spot := _gold
	_ceres._act("holy", Balance.PAIR_MEMORY_TIME)
	_ceres._warn(DangerShape.outside(_area, spot, Balance.PAIR_FACE_RADIUS), Balance.PAIR_MEMORY_TIME, Balance.PAIR_MEMORY_POWER, func():
		if _player.people().any(func(person): return person.position.distance_to(spot) <= Balance.PAIR_FACE_RADIUS):
			_faced += 1
		_gold = Vector2.INF
		_show_volley())


func _show_volley() -> void:
	_ceres.flashed.emit(LIGHT, 0.25, 0.4)
	_ceres.shaken.emit(8.0)
	for i in 7:
		var way := Vector2.from_angle(PI * (i + 0.5) / 7.0)
		_effects.line(_ceres.position + OfficeBoss.CHEST, way, 330.0, LIGHT)


# --- 그리기 ---

func _process(delta: float) -> void:
	for ball in _rolls:
		ball.age += delta
	_rolls = _rolls.filter(func(ball): return ball.age < ROLL_TIME)
	queue_redraw()


func _draw() -> void:
	if kind == "ribbon":
		_draw_ribbon()
	if kind == "back":
		_draw_wall()
	if _gold != Vector2.INF:
		_draw_gold()
	for ball in _balls:
		_draw_ball(ball.from.lerp(ball.at, clampf(_age / (LEAD * 0.8), 0.0, 1.0)), ball.ready and fmod(_age, 0.2) < 0.13)
	for ball in _rolls:
		_draw_ball(ball.from.lerp(ball.to, ball.age / ROLL_TIME), false)
	var rise := 1.0 - clampf(_stone_age / 0.15, 0.0, 1.0)
	for at in _stones:
		draw_texture_rect_region(_props, Rect2((at + Vector2(-48, -86 + 10.0 * rise)).round(), STONE_CELL.size), STONE_CELL)


func _draw_ball(at: Vector2, is_bright: bool) -> void:
	draw_texture_rect_region(WOOL, Rect2((at - Vector2.ONE * WOOL_SIZE / 2.0 + Vector2(0, -6)).round(), Vector2.ONE * WOOL_SIZE), Rect2(WOOL_SIZE if is_bright else 0.0, 0, WOOL_SIZE, WOOL_SIZE))


func _draw_ribbon() -> void:
	var way := Vector2.from_angle(_angle)
	for i in int(Balance.PAIR_RIBBON.x):
		var at := _center + way * (i * 2.0 - Balance.PAIR_RIBBON.x)
		draw_rect(Rect2((at + Vector2(-1, -4)).round(), Vector2(3, 8)), DARK)
		draw_rect(Rect2((at + Vector2(-1, -3)).round(), Vector2(3, 6)), LIGHT if (i + int(_age * 20.0)) % 9 < 2 else GOLD)


func _draw_wall() -> void:
	for i in 29:
		var way := _wall.rotated((i / 14.0 - 1.0) * Balance.PAIR_BACK_ANGLE)
		var at := (_werna.position + way * 27.0 + Vector2(0, -8)).round()
		draw_rect(Rect2(at - Vector2.ONE, Vector2(5, 5)), DARK)
		draw_rect(Rect2(at, Vector2(3, 3)), LIGHT if i % 4 == 0 else GOLD)


func _draw_gold() -> void:
	var pulse := 0.75 + 0.25 * sin(_age * 8.0)
	draw_circle(_gold, Balance.PAIR_FACE_RADIUS - 1.0, Color(GOLD, 0.35 * pulse))
	for i in 40:
		draw_rect(Rect2((_gold + Vector2.from_angle(TAU * i / 40.0) * (Balance.PAIR_FACE_RADIUS - 1.0)).round(), Vector2(3, 3)), LIGHT if i % 5 == 0 else GOLD)

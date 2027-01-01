class_name BossJaro
extends WernaPair
## 자로: 빠르게 파고들어 베고, 맞힐 때마다 천구성도를 쌓아 운해현현으로 화면을 가른다. 자공과 짝을 이룬다.
## 자공이 지휘하면 다음 기술을 한 번 더 쓰고, 자공이 맞으면 달려와 막는다. 그러고 나면 잠시 굳는다.

const LIGHT := Color("f0e020")
const DARK := Color("141018")
const RED := Color("e0342c")
## 그림에 그려진 크기
const ZON_DRAWN := 69.0
const SUNBO_DRAWN := 48.0
const PYO_DRAWN := 68.0
const HOWI_DRAWN := 70.0
const TRAIL_DRAWN := 156.0
const CHUK_DRAWN := 196.0
const BAND_DRAWN := Vector2(252, 84)
const PUFF := preload("res://assets/sprites/cloud_puff.png")
const ORDER_AT := Vector2(0, -84)
## 머리 위의 令
const ORDER: Array[String] = [
	".....#.....",
	"....#.#....",
	"...#...#...",
	"..#.....#..",
	"##..###..##",
	"...........",
	"..#######..",
	"........#..",
	"....#..#...",
	".....##....",
	"......#....",
]

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_jaro.png")

var map := 0 ## 천구성도
var stance_left := 0.0 ## 초속호위의 자세
var rest_left := 0.0 ## 운해현현을 벤 뒤 쉬는 시간
var frozen_left := 0.0 ## 자공을 막아 준 뒤 굳은 시간
var is_ordered := false ## 자공의 지휘를 받았다. 다음 기술을 한 번 더 쓴다.

var _again := "" ## 한 번 더 쓸 기술
var _again_wait := 0.0
var _cover_wait := 0.0
var _clouds: Array[Dictionary] = [] ## 시련: 남은 구름 {from, to, half, left}
var _sea := Node2D.new()
var _fair_speed := BossValentina.FAIR_SPEED


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	_fair_speed += BossValentina.FAIR_SPEED_STEP * maxi(wave - 10, 0)
	_skills = [_zon, _sunbo, _pyo, _chuk, _howi, _nun]
	_wide = ["_nun"]
	if trial: # 필두, 출진.
		map = Balance.JRBOSS_TRIAL_MAP
	_over.z_index = 1
	_sea.top_level = true
	_sea.z_index = -3
	_sea.draw.connect(_draw_sea)
	add_child(_sea)
	_set_motion(MOVES, BossMotion.ROWS.jaro)


func status() -> String:
	if stance_left > 0.0:
		return "초속호위: 때리지 말 것"
	return "빈틈: 지금 공격할 것" if rest_left > 0.0 or frozen_left > 0.0 else ""


func pips() -> Vector2i:
	return Vector2i(map, Balance.JRBOSS_MAP)


func pip_color() -> Color:
	return LIGHT


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	_cover_wait -= delta
	_step_clouds(delta)
	if not is_able():
		return
	if stance_left > 0.0:
		stance_left = maxf(stance_left - delta, 0.0)
		if stance_left <= 0.0:
			_motion.land()
	rest_left = maxf(rest_left - delta, 0.0)
	frozen_left = maxf(frozen_left - delta, 0.0)
	if stance_left > 0.0 or rest_left > 0.0 or frozen_left > 0.0:
		_busy = maxf(_busy, 0.1)
	_step_again(delta)


func _ghost_color() -> Color:
	return Color(0.95, 0.85, 0.25)


# --- 지휘와 호위 ---

## 당연한 것 아닌가?: 자공이 지휘했다.
func obey() -> void:
	if is_able() and not is_ordered:
		is_ordered = true
		_effects.play("jg_order", position + CHEST)


func _use_skill() -> void:
	super()
	if is_ordered and not in_gimmick and is_casting() and _last_name != "_howi":
		is_ordered = false
		_again = _last_name
		_again_wait = Balance.JRBOSS_AGAIN


func _step_again(delta: float) -> void:
	if _again == "" or is_casting():
		return
	_again_wait -= delta
	if _again_wait > 0.0:
		return
	var skill := _again
	_again = ""
	noted.emit("당연한 것 아닌가?")
	for action in _skills:
		if action.get_method() == skill:
			action.call()


## 준비는 됐나.: 자공이 맞으면 달려와 대신 막는다. 막았으면 true
func cover(mate: OfficeBoss) -> bool:
	if _cover_wait > 0.0 or not is_able() or is_casting():
		return false
	_cover_wait = Balance.JRBOSS_COVER_WAIT
	frozen_left = Balance.JRBOSS_FROZEN
	_busy = maxf(_busy, 0.1)
	noted.emit("준비는 됐나.")
	_dash_speed = 0.0 # 달리던 중이었으면 멈춘다.
	var from := position
	position = (mate.position + mate.position.direction_to(_player.position) * Duo.GAP).clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))
	_face(position.direction_to(_player.position))
	_tile("jr_trail", from + CHEST, position + CHEST, TRAIL_DRAWN, 0.8)
	_effects.play("jr_guard", position + CHEST)
	_motion.strike("howi")
	shaken.emit(2.5)
	return true


## 자공이 먼저 쓰러지면 천구성도가 단번에 가득 차고 곧바로 운해현현을 쓴다.
func on_left_alone() -> void:
	super()
	map = Balance.JRBOSS_MAP
	_wait = 0.1


# --- 기술 ---

## 걸어서 나올 수 있는 예고 시간. 시련에서는 적힌 그대로 쓴다.
func _fair(way_out: float, time: float) -> float:
	return time if trial else maxf(time, (BossValentina.NOTICE + way_out / _fair_speed) / tempo)


func _face(way: Vector2) -> void:
	if absf(way.x) > 0.05:
		_sprite.flip_h = way.x < 0.0


## 맞은 사람이 _player로 바뀌어 있는 동안 부른다.
func _mark(fighter: Fighter) -> void:
	map = mini(map + 1, Balance.JRBOSS_MAP)
	_effects.play("jr_hit", fighter.position + CHEST)
	if fighter == _player:
		_player.jaro_prey.mark(_rolled, self)


## 긴 줄을 그림 여러 장으로 잇는다.
func _tile(sheet: String, from: Vector2, to: Vector2, drawn: float, size := 1.0) -> void:
	var length := from.distance_to(to)
	if length < 8.0:
		return
	var count := maxi(roundi(length / (drawn * size)), 1)
	var way := from.direction_to(to)
	for i in count:
		_effects.play(sheet, from + way * length * (i + 0.5) / count, way.angle(), size if count > 1 else minf(size, length / drawn), false, way.x < 0.0)


## 존명.: 앞을 넓은 부채꼴로 벤다.
func _zon() -> void:
	noted.emit("존명.")
	var way := _aim()
	var from := position
	var size := Balance.JRBOSS_ZON
	_face(way)
	var time := _fair(size.x * 0.5, Balance.JRBOSS_ZON_TIME)
	_act("zon", time)
	_warn(DangerShape.arc(from, way, size.x, deg_to_rad(size.y)), time, Balance.JRBOSS_ZON_POWER, func():
		_effects.play("jr_zon", from + CHEST * 0.5, way.angle(), size.x / ZON_DRAWN, false, way.x < 0.0)
		shaken.emit(3.0), _mark)


## 순보: 짧은 줄을 세 번 잇달아 가로지른다. 2막에는 표각이나 척살이 뒤따른다.
func _sunbo() -> void:
	noted.emit("순보")
	_rush(Balance.JRBOSS_SUNBO_COUNT)


func _rush(left: int) -> void:
	if left <= 0:
		if second: # 천구성
			[_pyo, _chuk].pick_random().call()
		return
	var way := _aim()
	var from := position
	var size := Balance.JRBOSS_SUNBO
	var to := from + way * size.x
	_face(way)
	var time := _fair(size.y + 8.0, Balance.JRBOSS_SUNBO_TIME)
	_act("sunbo", time)
	_warn(DangerShape.line(from, to, size.y), time, Balance.JRBOSS_SUNBO_POWER, func():
		_dash(to, 1100.0)
		_tile("jr_trail", from + CHEST, to + CHEST, TRAIL_DRAWN)
		shaken.emit(1.5), _mark)
	_after(time + Balance.JRBOSS_SUNBO_GAP, _rush.bind(left - 1))


## 표각: 둘레를 걷어차 밀쳐낸다.
func _pyo() -> void:
	noted.emit("표각")
	var at := position
	var radius := Balance.JRBOSS_PYO
	var time := _fair(radius * 0.6, Balance.JRBOSS_PYO_TIME)
	_act("pyo", time)
	_warn_circle(at, radius, time, Balance.JRBOSS_PYO_POWER, func():
		_effects.play("jr_pyo", at + CHEST * 0.5, 0.0, radius / PYO_DRAWN)
		shaken.emit(3.5), func(fighter: Fighter):
			_mark(fighter)
			if fighter == _player:
				_player.dash(at.direction_to(fighter.position) * Balance.JRBOSS_PUSH, 0.16))


## 척살: 무대 끝까지 꿰뚫고 그 끝에 선다.
func _chuk() -> void:
	noted.emit("척살")
	var way := _aim()
	var from := position
	var to := _across(from, way)[1]
	_face(way)
	var time := _fair(Balance.JRBOSS_CHUK + 8.0, Balance.JRBOSS_CHUK_TIME)
	_act("chuk", time)
	_warn(DangerShape.line(from, to, Balance.JRBOSS_CHUK), time, Balance.JRBOSS_CHUK_POWER, func():
		_dash(to, 1600.0)
		_tile("jr_chuk", from + CHEST, to + CHEST, CHUK_DRAWN)
		shaken.emit(4.0), _mark)


## 초속호위: 기다리다가, 때리면 막고 둘레를 되갚는다.
func _howi() -> void:
	noted.emit("초속호위")
	stance_left = Balance.JRBOSS_STANCE * tempo
	_act("howi", Balance.JRBOSS_STANCE)
	_effects.play("jr_stance", position + CHEST)


func _counter() -> void:
	_stop()
	map = mini(map + Balance.JRBOSS_GUARD_MAP, Balance.JRBOSS_MAP)
	_effects.play("jr_guard", position + CHEST)
	var at := position
	var radius := Balance.JRBOSS_HOWI
	var time := _fair(radius * 0.5, Balance.JRBOSS_HOWI_TIME)
	_act("howi", time)
	_warn_circle(at, radius, time, Balance.JRBOSS_HOWI_POWER, func():
		_effects.play("jr_howi", at + CHEST * 0.5, 0.0, radius / HOWI_DRAWN)
		shaken.emit(4.0), _mark)


func hit(amount: float, push: Vector2) -> bool:
	if stance_left > 0.0 and is_able():
		_counter()
		return false
	return super(amount, push)


## 그 눈으로는 쫓지 못할 거다.: 엇갈린 줄 다섯을 차례로 가로지른다. 첫 줄은 나를 지나고, 나머지는 조금씩 비켜 간다.
func _nun() -> void:
	noted.emit("그 눈으로는 쫓지 못할 거다.")
	var middle := _player.position
	var size := Balance.JRBOSS_NUN
	var turn := randf() * PI
	var side := [-1.0, 1.0].pick_random() as float
	var first := _fair(size.y + 24.0, Balance.JRBOSS_NUN_TIME)
	_act("nun", first)
	for i in Balance.JRBOSS_NUN_COUNT:
		var way := Vector2.from_angle(turn + PI * i / Balance.JRBOSS_NUN_COUNT)
		if i % 2 == 1:
			way = -way
		var off := 0.0 if i == 0 else side * randf_range(Balance.JRBOSS_NUN_OFF.x, Balance.JRBOSS_NUN_OFF.y)
		var at := middle + Vector2.from_angle(turn + PI * i / Balance.JRBOSS_NUN_COUNT).orthogonal() * off
		var from := at - way * size.x / 2.0
		var to := at + way * size.x / 2.0
		_warn(DangerShape.line(from, to, size.y), first + i * Balance.JRBOSS_NUN_STEP, Balance.JRBOSS_NUN_POWER, func():
			position = from.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))
			_dash(to, 2600.0)
			_face(way)
			_motion.strike("nun")
			_tile("jr_trail", from + CHEST, to + CHEST, TRAIL_DRAWN, 0.9)
			_effects.play("jr_cut", at + CHEST, way.angle())
			shaken.emit(2.0), _mark)


# --- 운해현현 ---

func _use_gimmick() -> bool:
	if map < Balance.JRBOSS_MAP:
		return false
	map = 0
	_unhae()
	return true


## 넓은 띠로 무대를 가른다. 시련에서는 구름이 남고, 둘 다 2막이면 북두칠성의 선을 따라 벤다.
func _unhae() -> void:
	noted.emit("운해현현")
	var is_taught := _is_taught()
	if is_taught:
		noted.emit("스승의 가르침")
	var half := Balance.JRBOSS_TAUGHT if is_taught else Balance.JRBOSS_UNHAE
	var bands := _dipper() if is_taught else _band()
	var time := _fair(half + 10.0, Balance.JRBOSS_UNHAE_TIME)
	_face(_aim())
	_act("unhae", time)
	_effects.play("jr_stance", position + CHEST)
	for band: Array in bands:
		_warn(DangerShape.line(band[0], band[1], half), time, Balance.JRBOSS_UNHAE_POWER, func():
			_tile("jr_unhae", band[0], band[1], BAND_DRAWN.x, half * 2.0 / BAND_DRAWN.y), _mark)
	_after(time, func():
		in_gimmick = false
		rest_left = Balance.JRBOSS_REST
		flashed.emit(LIGHT, 0.2, 0.3)
		shaken.emit(8.0)
		if trial: # 구름바다
			for band: Array in bands:
				_clouds.append({"from": band[0], "to": band[1], "half": half, "left": Balance.JRBOSS_CLOUD_TIME}))


func _is_taught() -> bool:
	var mate := partner()
	return trial and second and (mate == null or mate.second)


func _band() -> Array:
	return [_across(_player.position, _aim())]


## 북두칠성의 일곱 점을 이은 선. 무대를 채우도록 넓힌다.
func _dipper() -> Array:
	var box := Rect2(Balance.JGBOSS_DIPPER[0], Vector2.ZERO)
	for spot: Vector2 in Balance.JGBOSS_DIPPER:
		box = box.expand(spot)
	var inner := _area.grow(-34.0)
	var flip := randf() < 0.5
	var points: Array[Vector2] = []
	for spot: Vector2 in Balance.JGBOSS_DIPPER:
		var part := (spot - box.position) / box.size
		points.append(inner.position + Vector2(1.0 - part.x if flip else part.x, part.y) * inner.size)
	var bands := []
	for i in points.size() - 1:
		bands.append([points[i], points[i + 1]] as Array[Vector2])
	return bands


## 구름 속에서는 걸음이 느려진다.
func _step_clouds(delta: float) -> void:
	_sea.queue_redraw()
	if _clouds.is_empty():
		return
	for cloud in _clouds:
		cloud.left -= delta
	_clouds = _clouds.filter(func(cloud): return cloud.left > 0.0)
	for person in _player.people():
		person.slowed = Balance.JRBOSS_CLOUD_SLOW if _clouds.any(func(cloud): return _is_in(cloud, person.position)) else 0.0


static func _is_in(cloud: Dictionary, at: Vector2) -> bool:
	return Geometry2D.get_closest_point_to_segment(at, cloud.from, cloud.to).distance_to(at) <= cloud.half


## 구름바다를 바닥에 그린다. 폭을 덮도록 구름 덩이를 어긋나게 놓는다.
func _draw_sea() -> void:
	for cloud in _clouds:
		var length: float = cloud.from.distance_to(cloud.to)
		var way: Vector2 = cloud.from.direction_to(cloud.to)
		var fade := clampf(minf(Balance.JRBOSS_CLOUD_TIME - cloud.left, cloud.left) * 3.0, 0.0, 1.0)
		var rows := maxi(roundi(cloud.half / 14.0), 1)
		var step_far := 24.0
		for i in ceili(length / step_far):
			for row in rows:
				var seed_at := i * 7 + row * 13
				var along := (i + 0.5 * (row % 2)) * step_far + float(seed_at % 5) * 2.0
				var aside: float = ((row + 0.5) / rows - 0.5) * 2.0 * cloud.half * 0.85
				var drift := sin(_time * 1.3 + seed_at) * 3.0
				var at: Vector2 = cloud.from + way * (along + drift) + way.orthogonal() * aside
				_sea.draw_texture(PUFF, (at - PUFF.get_size() / 2.0).round(), Color(1, 1, 1, fade * (0.34 + 0.12 * (seed_at % 3))))


# --- 정리 ---

func _stop() -> void:
	super()
	stance_left = 0.0
	rest_left = 0.0
	frozen_left = 0.0
	is_ordered = false
	_again = ""


func _leave() -> void:
	super()
	if not _clouds.is_empty():
		_clouds.clear()
		for person in _player.people():
			person.slowed = 0.0


func _draw_over() -> void:
	super()
	if not is_ordered and _again == "":
		return
	var corner := ORDER_AT - Vector2(ORDER[0].length(), ORDER.size()) / 2.0
	for shade: bool in [true, false]:
		for y in ORDER.size():
			for x in ORDER[y].length():
				if ORDER[y][x] == "#":
					var box := Rect2((corner + Vector2(x, y)).round(), Vector2.ONE)
					_over.draw_rect(box.grow(1.0) if shade else box, DARK if shade else RED)

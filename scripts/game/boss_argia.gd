class_name BossArgia
extends OfficeBoss
## 아르지아: 공격이 빗나갈 때마다 분함이 쌓이고, 5가 되면 크게 터뜨린 뒤 지친다.

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_argia.png")
const TRAIN_INTERVAL := 15.0
const FURY := 5
const FURY_SCALE := 1.5
const FURY_EXTRA_WARNING := 0.4 ## 범위가 커진 만큼 피할 시간도 더 준다.
const TIRED_TIME := 3.0
const TIRED_TAKEN := 0.3
const MUD_TIME := 5.0
const MUD_SLOW := 0.3
const ROW := 48.0

var _anger := 0
var _tired := 0.0
var _train_wait := TRAIN_INTERVAL * 0.6
var _is_fury := false ## 지금 예고한 공격이 격분한 공격인지
var _mud: Array[Dictionary] = [] ## {center, radius, left}
var _floor := Node2D.new()


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	_set_motion(MOVES, BossMotion.ROWS.argia)
	_skills = [_whack, _mud_slam]
	_floor.top_level = true
	_floor.z_index = -6
	_floor.draw.connect(_draw_mud)
	add_child(_floor)


func status() -> String:
	return "지침" if _tired > 0.0 else "%d/%d" % [_anger, FURY]


func status_icon() -> String:
	return "anger"


func reduce(amount: float) -> float:
	return amount * (1.0 + TIRED_TAKEN) if _tired > 0.0 else amount


func _passive_step(delta: float) -> void:
	_train_wait -= delta
	_tired = maxf(_tired - delta, 0.0)
	for mud in _mud:
		mud.left -= delta
	_mud = _mud.filter(func(mud): return mud.left > 0.0)
	for person in _player.people():
		person.slowed = MUD_SLOW if _mud.any(func(mud): return mud.center.distance_to(person.position) < mud.radius) else 0.0
	_floor.queue_redraw()


func _use_gimmick() -> bool:
	_is_fury = _anger >= FURY
	if _is_fury:
		_anger = 0
		noted.emit("격분")
		_skills.pick_random().call()
		return true
	if _train_wait > 0.0:
		return false
	_train_wait = TRAIN_INTERVAL
	_train()
	return true


func _on_land(hit_player: bool) -> void:
	if _is_fury:
		_is_fury = false
		_tired = TIRED_TIME
	elif not hit_player:
		_anger = mini(_anger + 1, FURY)


func _scale() -> float:
	return FURY_SCALE if _is_fury else 1.0


## 앞을 후려친다. 잇달아 후려칠 때(is_first가 false)는 앞의 동작을 끊지 않는다.
func _whack(move := "whack", is_first := true) -> void:
	var way := _aim()
	var size := _scale()
	var time := 0.6 + (FURY_EXTRA_WARNING if _is_fury else 0.0)
	if is_first:
		_act(move, time)
	_warn(DangerShape.arc(position, way, 88.0 * size, deg_to_rad(62)), time, 2.0 * size,
			func():
				_motion.strike(move)
				_effects.play("whack", position + CHEST, way.angle(), 1.9 * size),
			func(fighter: Fighter): if fighter == _player: _player.dash(way * 46.0, 0.16))


func _mud_slam() -> void:
	var at := position
	var size := _scale()
	var time := 0.9 + (FURY_EXTRA_WARNING if _is_fury else 0.0)
	_act("mud", time)
	_warn_circle(at, 92.0 * size, time, 2.5 * size, func():
		_effects.play("mud", at, 0.0, 92.0 * size / 78.0)
		_mud.append({"center": at, "radius": 80.0 * size, "left": MUD_TIME}))


## 지옥행 급행 열차: 가로 한 줄을 지나간다. 2막에는 두 줄.
func _train() -> void:
	noted.emit("지옥행 급행 열차")
	_act("train", 1.5)
	var rows: Array[float] = [_player.position.y]
	if second:
		rows.append(_player.position.y + (96.0 if _player.position.y < _area.get_center().y else -96.0))
	for y in rows:
		var from := Vector2(_area.position.x, y)
		var to := Vector2(_area.end.x, y)
		_warn(DangerShape.line(from, to, ROW / 2.0), 1.5, 4.0, func(): _effects.fly("train", from, Vector2.RIGHT, _area.size.x, 0.45))


func _draw_mud() -> void:
	for mud in _mud:
		var fade := minf(mud.left, 1.0)
		for ring in [[1.0, Color("1e1412", 0.75 * fade)], [0.8, Color("3a2820", 0.8 * fade)], [0.5, Color("241814", 0.8 * fade)]]:
			var radius: float = mud.radius * ring[0]
			for y in range(-int(radius), int(radius) + 1):
				var half := roundf(sqrt(radius * radius - y * y) + sin(y * 0.7 + radius) * 3.0)
				_floor.draw_rect(Rect2((mud.center + Vector2(-half, y)).round(), Vector2(half * 2.0, 1)), ring[1])


func _leave() -> void:
	for person in _player.people():
		person.slowed = 0.0


# --- 시련 ---

func _trial_skills() -> Array[Callable]:
	return [_crossing_trains, _rampage]


## 환승: 플레이어를 지나는 가로줄과 세로줄로 열차가 함께 달리고, 한 번 더 따라온다.
func _crossing_trains() -> void:
	noted.emit("지옥행 급행 열차")
	_act("train", 1.1)
	for i in 2:
		_after(i * 0.9, func():
			var at := _player.position
			var row := Vector2(_area.position.x, at.y)
			var column := Vector2(at.x, _area.position.y)
			_warn(DangerShape.line(row, Vector2(_area.end.x, at.y), 20.0), 1.1, 2.5, func():
				_motion.strike("train2" if i else "train")
				_effects.fly("train", row, Vector2.RIGHT, _area.size.x, 0.4))
			_warn(DangerShape.line(column, Vector2(at.x, _area.end.y), 20.0), 1.1, 2.5, func(): _effects.fly("train", column, Vector2.DOWN, _area.size.y, 0.4)))


## 분풀이: 다가가며 세 번 잇달아 후려친다.
func _rampage() -> void:
	for i in 3:
		_after(i * 0.75, func():
			_dash(_player.position - _aim() * 40.0, 420.0)
			_after(0.2, _whack.bind("whack2" if i == 1 else "whack", i == 0)))

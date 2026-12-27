class_name BossDabi
extends PaleerPair
## 다비: 멀리서 불을 놓는다. 불을 쓸 때마다 열기가 오르고, 가득 차면 주저앉아 식힌다. 쓰러져도 죽지 않고 물러난다.

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_dabi.png")
const HOT := Color("bfeaff")
const FLAME := Color("2c78f2")
const SMALL_CHEST := Vector2(0, -9)
## 그림에 그려진 크기
const BURST_DRAWN := 32.0
const STEAM_DRAWN := 44.0
const RUN_BEAT := 0.24 ## 달리는 동작을 되풀이하는 간격
const TRAIL_LAG := 2 ## 동작 그림에 그려진 불길의 뒤에서부터 불길을 놓는다.

var heat := 0.0
var fire: PaleerFire

var _sink_left := 0.0
var _reach := 1.0 ## 불이 넓어진 배수
var _path: Array[Vector2] = [] ## 불길 걷기로 달릴 길
var _marks: Array[Vector2] = [] ## 지나왔지만 아직 불길을 놓지 않은 자리
var _run_beat := 0.0


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = Balance.DBOSS_KEEP
	_skills = [_toss, _spread, _run, _inferno]
	_wide = ["_inferno"]
	_set_motion(MOVES, BossMotion.ROWS.dabi)


func setup(player: Player, effects: Effects, area: Rect2) -> void:
	super(player, effects, area)
	fire = PaleerFire.new(self)
	effects.add_child(fire)


func body() -> Array[Vector2]:
	return [position + Vector2(0, -7), position + Vector2(0, -17)]


func status() -> String:
	return "주저앉음 %.1f" % _sink_left if _sink_left > 0.0 else "열기 %d" % roundi(heat)


func reduce(amount: float) -> float:
	return super(amount) * (Balance.DBOSS_SINK_HURT if _sink_left > 0.0 else 1.0) * (Balance.VDPAIR_WALL_GUARD if _scene and _scene.kind == "wall" else 1.0)


## 불은 젖은 상대에게 덜 아프다.
func _against(fighter: Fighter) -> float:
	return Balance.DBOSS_WET_GUARD if fighter == _player and _player.boss_wet_left > 0.0 else 1.0


## 주저앉아 식히는 중이 아니어서 짝과 함께 움직일 수 있는지
func is_free() -> bool:
	return is_able() and _sink_left <= 0.0


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	fire.step(delta)
	if not is_able():
		return
	if _sink_left > 0.0:
		_step_sink(delta)
	elif not _path.is_empty():
		_step_run(delta)
	elif heat >= Balance.DBOSS_HEAT_MAX and not is_casting() and (_scene == null or _scene.kind == ""):
		_sink()


# --- 열기 ---

func _warm(skill: String) -> void:
	heat = minf(heat + Balance.DBOSS_HEAT[skill] * (Balance.DBOSS_ALONE_HEAT if left_alone else 1.0), Balance.DBOSS_HEAT_MAX)


## 열기가 가득 차면 멈춰서 식힌다. 이때 더 아프게 맞는다.
func _sink() -> void:
	noted.emit("주저앉음")
	_sink_left = Balance.DBOSS_SINK
	_busy = 0.1


func _step_sink(delta: float) -> void:
	_sink_left -= delta
	heat = Balance.DBOSS_HEAT_MAX * maxf(_sink_left, 0.0) / Balance.DBOSS_SINK
	_busy = 0.1
	_motion.hold("sink")


## 젖은 채 불에 맞으면 물이 끓어 그 자리에 증기가 터진다.
func _scald(fighter: Fighter) -> void:
	if fighter != _player or _player.boss_wet_left <= 0.0:
		return
	_player.boss_wet_left = 0.0
	var at := _player.position
	_warn_circle(at, Balance.DBOSS_STEAM_RADIUS, Balance.DBOSS_STEAM_TIME, Balance.DBOSS_STEAM_POWER, func(): _effects.play("paleer_steam", at, 0.0, Balance.DBOSS_STEAM_RADIUS / STEAM_DRAWN))


## 바닥의 불이나 증기에 닿은 동안 조금씩 다친다.
func singe(fighter: Fighter, ratio: float) -> void:
	if fighter.seep(Piece.dice(1, damage * ratio * _against(fighter)), self):
		_scald(fighter)


# --- 기술 ---

## 불꽃 던지기: 내 자리와 양옆에 떨어진다.
func _toss() -> void:
	noted.emit("불꽃 던지기")
	_warm("_toss")
	throw_fire()


func throw_fire() -> void:
	_act("toss", Balance.DBOSS_TOSS_TIME)
	var side := _aim().orthogonal() * Balance.DBOSS_TOSS_SIDE * _reach
	var center := _player.position
	for i in 3:
		_burst(center + side * (i - 1), Balance.DBOSS_TOSS_RADIUS, Balance.DBOSS_TOSS_TIME, Balance.DBOSS_TOSS_POWER)


func _burst(at: Vector2, radius: float, time: float, ratio: float, then := Callable()) -> void:
	radius *= _reach
	_warn_circle(at, radius, time, ratio, func():
		_effects.play("paleer_fire", at, 0.0, radius / BURST_DRAWN)
		if then.is_valid():
			then.call(), _scald)


## 번지는 불씨: 터진 뒤 넷으로 갈라져 한 번 더 터진다. 터진 가운데는 비어 있다.
func _spread() -> void:
	noted.emit("번지는 불씨")
	_warm("_spread")
	_act("spread", Balance.DBOSS_SPREAD_TIME)
	var at := _player.position
	var turn := randf() * TAU
	_burst(at, Balance.DBOSS_SPREAD_RADIUS, Balance.DBOSS_SPREAD_TIME, Balance.DBOSS_SPREAD_POWER, func():
		shaken.emit(3.0)
		for i in 4:
			_burst(at + Vector2.from_angle(turn + i * PI / 2.0) * Balance.DBOSS_SEED_FAR * _reach, Balance.DBOSS_SEED_RADIUS, Balance.DBOSS_SEED_TIME, Balance.DBOSS_SEED_POWER))


## 불길 걷기: 달아나며 지나간 자리에 불길을 남긴다.
func _run() -> void:
	noted.emit("불길 걷기")
	_warm("_run")
	_marks.clear()
	_run_beat = 0.0
	var at := position
	var way := -_aim()
	for i in Balance.DBOSS_RUN_LEGS:
		var best := at
		for turn: float in [0.0, 0.6, -0.6, 1.2, -1.2, 1.8, -1.8]:
			var to := _inside(at + way.rotated(turn + randf_range(-0.2, 0.2)) * Balance.DBOSS_RUN_LEG, 26.0)
			if to.distance_to(at) > Balance.DBOSS_RUN_LEG * 0.6 and (best == at or to.distance_to(_player.position) > best.distance_to(_player.position)):
				best = to
		if best == at:
			break
		_path.append(best)
		way = at.direction_to(best)
		at = best
	_busy = 0.1


func _step_run(delta: float) -> void:
	_busy = 0.1
	_run_beat -= delta
	if _run_beat <= 0.0:
		_run_beat = RUN_BEAT
		_motion.strike("run")
	if absf(_path[0].x - position.x) > 2.0:
		_sprite.flip_h = _path[0].x < position.x
	position = position.move_toward(_path[0], Balance.DBOSS_RUN_SPEED * pace() * delta)
	if _marks.is_empty() or _marks[-1].distance_to(position) >= Balance.DBOSS_TRAIL_GAP:
		_marks.append(position)
	if position == _path[0]:
		_path.pop_front()
	while _marks.size() > (0 if _path.is_empty() else TRAIL_LAG):
		fire.add(_marks.pop_front(), Balance.DBOSS_TRAIL_TIME_TRIAL if trial else Balance.DBOSS_TRAIL_TIME, Balance.DBOSS_TRAIL_RADIUS * _reach)


## 겁화: 다섯 번에 걸쳐 바깥으로 넓어지는 불바다
func _inferno() -> void:
	noted.emit("겁화")
	_warm("_inferno")
	blaze(position, Balance.DBOSS_INFERNO)
	_after(Balance.DBOSS_INFERNO_TIME + Balance.DBOSS_INFERNO.size() * Balance.DBOSS_INFERNO_GAP, fire.calm)


## 그 자리에서 불바다가 차례로 넓어진다. 다 넓어질 때까지 걸리는 시간(초, 예고의 배수를 곱하기 전)을 돌려준다.
func blaze(at: Vector2, sizes: Array[float]) -> float:
	_act("inferno", Balance.DBOSS_INFERNO_TIME)
	for i in sizes.size():
		var radius := sizes[i] * _reach
		var time := Balance.DBOSS_INFERNO_TIME if i == 0 else Balance.DBOSS_INFERNO_GAP
		_after(0.0 if i == 0 else Balance.DBOSS_INFERNO_TIME + (i - 1) * Balance.DBOSS_INFERNO_GAP, func():
			_warn_circle(at, radius, time, Balance.DBOSS_INFERNO_POWER, func():
				_motion.strike("inferno")
				fire.spread(at, radius)
				shaken.emit(3.0), _scald))
	return Balance.DBOSS_INFERNO_TIME + (sizes.size() - 1) * Balance.DBOSS_INFERNO_GAP


# --- 혼자 남거나 물러날 때 ---

func on_left_alone() -> void:
	super()
	_reach = Balance.DBOSS_ALONE_REACH
	_motion.strike("unstable")
	noted.emit("불안정")


func _stop() -> void:
	super()
	_sink_left = 0.0
	_path.clear()
	_marks.clear()
	if fire:
		fire.calm()


## 죽지 않고, 벡터의 물방울에 싸여 무대 밖으로 물러난다.
func _leave() -> void:
	super()
	fire.queue_free()
	var retreat := DabiRetreat.new(_sprite.flip_h)
	retreat.position = position
	_effects.add_child(retreat)


## 머리 위의 열기 막대
func _draw_over() -> void:
	super()
	var at := Vector2(-13, -44)
	var part := heat / Balance.DBOSS_HEAT_MAX
	_over.draw_rect(Rect2(at, Vector2(26, 5)), UiKit.NIGHT)
	_over.draw_rect(Rect2(at + Vector2(1, 1), Vector2(24, 3)), Color("141c3c"))
	var is_hot := part >= 1.0 or _sink_left > 0.0
	_over.draw_rect(Rect2(at + Vector2(1, 1), Vector2(roundf(24.0 * part), 3)), HOT if is_hot and fmod(_time, 0.3) < 0.15 else FLAME)

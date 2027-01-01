class_name BossJagong
extends WernaPair
## 자공: 부채 바람과 바둑판, 북두칠성으로 자리를 읽어 몰아넣는다. 자로와 짝을 이루며, 혼자 남으면 지휘를 그치고 수읽기에 매달린다.
## 맞을 때마다 기량 분석이 쌓이고, 다 차면 한동안 더 아프게 맞는다.

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_jagong.png")
## 그림에 그려진 크기
const FAN_DRAWN := 70.0
const CELL_DRAWN := 44.0

var stance_left := 0.0 ## 수를 읽으며 기다리는 시간
var _fair_speed := BossValentina.FAIR_SPEED


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	_fair_speed += BossValentina.FAIR_SPEED_STEP * maxi(wave - 10, 0)
	_skills = [_command, _swift, _plan, _hush, _read, _star]
	_wide = ["_plan", "_hush", "_star"]
	_set_motion(MOVES, BossMotion.ROWS.jagong)


func status() -> String:
	return "수를 읽는 중: 때리지 말 것" if stance_left > 0.0 else ""


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	if stance_left > 0.0:
		stance_left = maxf(stance_left - delta, 0.0)
		_busy = maxf(_busy, 0.1)
		if stance_left <= 0.0:
			_motion.land()


func _ghost_color() -> Color:
	return Color(0.9, 0.4, 0.4)


## 지휘할 사람이 없으면 수읽기 기술을 더 자주 쓴다.
func _can_use(skill: String) -> bool:
	return not (left_alone and skill in ["_command", "_swift", "_plan"])


func on_left_alone() -> void:
	super()
	skill_interval *= Balance.JGBOSS_ALONE
	noted.emit("수읽기")


# --- 기술 ---

## 걸어서 나올 수 있는 예고 시간. 시련에서는 적힌 그대로 쓴다.
func _fair(way_out: float, time: float) -> float:
	return time if trial else maxf(time, (BossValentina.NOTICE + way_out / _fair_speed) / tempo)


func _face(way: Vector2) -> void:
	if absf(way.x) > 0.05:
		_sprite.flip_h = way.x < 0.0


## 자공에게 맞으면 기량 분석이 쌓인다. 맞은 사람이 _player로 바뀌어 있는 동안 부른다.
func _analyze(fighter: Fighter) -> void:
	if fighter == _player:
		_effects.play("jg_hit", fighter.position + CHEST)
		_player.jagong.mark()


## 당연한 것 아닌가?: 지휘하면 자로가 다음 기술을 한 번 더 쓴다.
func _order() -> void:
	var mate := partner() as BossJaro
	if mate:
		mate.obey()


## 지휘: 앞 부채꼴의 부채 바람. 맞으면 밀려난다.
func _command() -> void:
	noted.emit("지휘")
	_order()
	var way := _aim()
	var from := position
	var size := Balance.JGBOSS_FAN
	_face(way)
	var time := _fair(size.x * 0.45, Balance.JGBOSS_FAN_TIME)
	_act("ji", time)
	_warn(DangerShape.arc(from, way, size.x, deg_to_rad(size.y)), time, Balance.JGBOSS_FAN_POWER, func():
		_effects.play("jg_command", from + CHEST * 0.6, way.angle(), size.x / FAN_DRAWN, false, way.x < 0.0)
		_effects.play("jg_w_command", JagongSkills.beside(from, _sprite.flip_h))
		shaken.emit(3.0), func(fighter: Fighter):
			_analyze(fighter)
			if fighter == _player:
				_player.dash(from.direction_to(fighter.position) * Balance.JGBOSS_PUSH, 0.16))


## 빠른 지휘: 가늘고 곧은 바람
func _swift() -> void:
	noted.emit("빠른 지휘")
	_order()
	var way := _aim()
	_face(way)
	var time := _fair(Balance.JGBOSS_LINE.y + 8.0, Balance.JGBOSS_LINE_TIME)
	_act("quick", time)
	_gust(way, Balance.JGBOSS_LINE, time, Balance.JGBOSS_LINE_POWER, "jg_quick", JagongSkills.QUICK_DRAWN)
	_effects.play("jg_w_quick", JagongSkills.beside(position, _sprite.flip_h))


func _gust(way: Vector2, size: Vector2, time: float, power: float, sheet: String, drawn: float) -> void:
	var from := position
	_warn(DangerShape.line(from, from + way * size.x, size.y), time, power, func():
		_effects.play(sheet, from + CHEST * 0.6 + way * size.x / 2.0, way.angle(), size.x / drawn, false, way.x < 0.0)
		shaken.emit(2.5), _analyze)


## 전략 이행: 바둑판의 칸이 번갈아 두 번 터진다.
func _plan() -> void:
	noted.emit("전략 이행")
	_order()
	_act("plan", Balance.JGBOSS_BOARD_TIME)
	var cell := Balance.JGBOSS_CELL
	var count := Balance.JGBOSS_CELLS
	var corner := _player.position - Vector2.ONE * cell * count / 2.0
	_effects.play("jg_w_plan", JagongSkills.beside(position, _sprite.flip_h))
	var time := _fair(cell * 0.7, Balance.JGBOSS_BOARD_TIME)
	_pop_cells(corner, 0, time)
	_after(time + 0.05, func():
		_act("plan", Balance.JGBOSS_BOARD_AGAIN)
		_pop_cells(corner, 1, _fair(cell * 0.7, Balance.JGBOSS_BOARD_AGAIN)))


## 줄마다 한 칸씩 건너뛴 칸들. 한 사람이 한 번만 맞도록 한 모양으로 묶는다.
func _pop_cells(corner: Vector2, turn: int, time: float) -> void:
	var cell := Balance.JGBOSS_CELL
	var boxes: Array[Rect2] = []
	for y in Balance.JGBOSS_CELLS:
		for x in Balance.JGBOSS_CELLS:
			if (x + y) % 2 == turn:
				boxes.append(Rect2(corner + Vector2(x, y) * cell, Vector2.ONE * cell).grow(-1.0))
	_warn(_boxes(boxes), time, Balance.JGBOSS_BOARD_POWER, func():
		for box in boxes:
			_effects.play("jg_cell", box.get_center(), 0.0, cell / CELL_DRAWN)
		shaken.emit(3.5), _analyze)


static func _boxes(boxes: Array[Rect2]) -> DangerShape:
	var outline: Array[PackedVector2Array] = []
	for box in boxes:
		outline.append(PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]))
	var from: Array[PackedVector2Array] = []
	for box in boxes:
		var points := PackedVector2Array()
		points.resize(4)
		points.fill(box.get_center())
		from.append(points)
	return DangerShape._make(outline, from)


## 언성을 높이지 말게나: 둘레의 소리 고리. 맞으면 잠시 MP를 쓰는 스킬이 막힌다.
func _hush() -> void:
	noted.emit("언성을 높이지 말게나")
	var at := position
	var radius := Balance.JGBOSS_HUSH_RADIUS
	var time := _fair(radius * 0.6, Balance.JGBOSS_HUSH_TIME)
	_act("hush", time)
	_warn_circle(at, radius, time, Balance.JGBOSS_HUSH_POWER, func():
		_effects.play_behind("jg_hush", at + Vector2(0, -4), radius / JagongSkills.HUSH_DRAWN)
		_effects.play("jg_w_hush", JagongSkills.beside(at, _sprite.flip_h))
		shaken.emit(3.5), func(fighter: Fighter):
			_analyze(fighter)
			if fighter == _player:
				_player.jagong.shut())


## 거기까지도 당연히 예상했지.: 기다리다가, 때리면 막고 세 갈래로 되갚는다.
func _read() -> void:
	noted.emit("거기까지도 당연히 예상했지.")
	stance_left = Balance.JGBOSS_STANCE * tempo
	_act("read", Balance.JGBOSS_STANCE)
	_effects.play("jg_seal", position + JagongSkills.SEAL)


func _answer() -> void:
	stance_left = 0.0
	_stop()
	var way := _aim()
	_face(way)
	var time := _fair(Balance.JGBOSS_BLOW.y + 8.0, Balance.JGBOSS_BLOW_TIME)
	_act("read", time)
	_effects.play("jg_w_read", JagongSkills.beside(position, _sprite.flip_h))
	for i: int in [-1, 0, 1]:
		_gust(way.rotated(deg_to_rad(Balance.JGBOSS_BLOW_TURN) * i), Balance.JGBOSS_BLOW, time, Balance.JGBOSS_BLOW_POWER, "jg_read", JagongSkills.READ_DRAWN)


func hit(amount: float, push: Vector2) -> bool:
	if stance_left > 0.0 and is_able():
		_effects.play("steel_guard", position + CHEST, 0.0, 0.8, false, false, Jagong.LIGHT)
		_answer()
		return false
	var mate := partner() as BossJaro
	if mate and is_able() and mate.cover(self): # 준비는 됐나.
		return false
	return super(amount, push)


## 모든 걸 아는 별: 북두칠성의 일곱 점과 그 사이의 선이 차례로 터진다.
func _star() -> void:
	noted.emit("모든 걸 아는 별")
	var last: float = Balance.JGBOSS_STAR_TIME
	_act("star", last)
	_effects.play("jg_star", position + Vector2(0, -58))
	var flip := [-1.0, 1.0].pick_random() as float
	var middle: Vector2 = Balance.JGBOSS_DIPPER[3]
	var points: Array[Vector2] = []
	for spot: Vector2 in Balance.JGBOSS_DIPPER: # 넷째 별이 나의 자리에 온다.
		points.append(_player.position + (spot - middle) * Balance.JGBOSS_STAR_SPAN * Vector2(flip, 1.0))
	for i in points.size():
		var at := points[i]
		var time: float = _fair(Balance.JGBOSS_STAR_RADIUS, last - Balance.JGBOSS_STAR_STEP * (points.size() - 1 - i))
		_warn_circle(at, Balance.JGBOSS_STAR_RADIUS, time, Balance.JGBOSS_STAR_POWER, func():
			_effects.play("jg_beam", at + Vector2(0, -38))
			shaken.emit(2.0), _analyze)
		if i > 0:
			var before := points[i - 1]
			_warn(DangerShape.line(before, at, Balance.JGBOSS_STAR_HALF), time, Balance.JGBOSS_STAR_POWER, func(): _effects.span("jg_thread", before, at), _analyze)
	_after(last, func(): _effects.play("jg_w_star", JagongSkills.beside(position, _sprite.flip_h, 54.0)))


func _stop() -> void:
	super()
	stance_left = 0.0

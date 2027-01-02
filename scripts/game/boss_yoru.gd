class_name BossYoru
extends OfficeBoss
## 시오미 요루: 공격 넷을 쉬지 않고 잇고 칼을 넣는다. 공격이 끝날 때마다 지혜성도의 잔상이 같은 자리를 한 번 더 벤다.
## 칼을 세 번 넣고 나면 잔상이 많은 사람부터 공간참으로 벤다.

signal shaken(power: float)

const ARAYA := "res://assets/sprites/move_yoru_araya.png"
const ARAYA_SKIN := "ryoshu" ## 이 스킨을 입은 사람과 싸우면 흐트러진 뒤 모습이 바뀐다.
const BLUE := Color("7ab8f8")
const PALE := Color("d8f0ff")
const RED := Color("ff4a5c")
const NIGHT := Color8(16, 20, 52)
## 그림에 그려진 크기
const CUT_DRAWN := 70.0
const THREE_DRAWN: Array[float] = [79.0, 77.0, 99.0]
const VOID_DRAWN := 82.0
const END_DRAWN := 316.0
const SLASH_DRAWN := 320.0
const RIFT_DRAWN := 68.0

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_yoru.png")

var cuts := 0 ## 이번에 칼을 뽑고 벤 횟수
var sheathes := 0 ## 마친 수납
var sheathe_left := 0.0
var is_araya := false ## 흐트러진 뒤 아라야의 모습이 되었다.
var cracks: Array[Dictionary] = [] ## 시련: 공간참이 남긴 금 {at, left, seed}

var _yo_cuts: Array[Dictionary] = [] ## 이번 공격이 벤 자리 {shape, show, ratio, way}. 잔상이 되풀이한다.
var _yo_hunt := {} ## 공간참이 쫓는 중 {prey, at, left, hand}
var _was_hit := false ## 방금 벤 것에 누가 맞았는지
var _touched := {} ## 사람 -> 금에 다시 닿을 수 있을 때까지
var _cap := -1 ## 이어 베는 동안 넘어가지 않을 동작의 칸. 음수면 없다.
var _night_left := 0.0
var _night := Polygon2D.new() ## 바닥을 남색으로 덮는다. 예고와 사람은 그 위에 보인다.
var _floor := Node2D.new()
var _form_sheet: Resource ## 지금까지 입고 있던 그림. Texture2D로 적으면 BossLink가 방장의 것으로 덮는다.
var _fair_speed := BossValentina.FAIR_SPEED


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	_fair_speed += BossValentina.FAIR_SPEED_STEP * maxi(wave - 10, 0)
	_skills = [_iyeon, _samyeon, _muhyeong, _jeolmyeong]
	skill_interval = Balance.YOBOSS_GAP
	_night.polygon = PackedVector2Array([Vector2(-3000, -3000), Vector2(3000, -3000), Vector2(3000, 3000), Vector2(-3000, 3000)])
	_night.color = NIGHT
	_night.modulate.a = 0.0
	_night.z_index = -8
	_floor.z_index = -4
	_floor.draw.connect(_draw_cracks)
	for under: Node2D in [_night, _floor]:
		under.top_level = true
		under.z_as_relative = false
		add_child(under)
	_set_motion(MOVES, BossMotion.ROWS.yoru)
	_form_sheet = _motion.texture
	_motion.texture_changed.connect(_on_form)


func setup(player: Player, effects: Effects, area: Rect2) -> void:
	super(player, effects, area)
	if _meets_ryoshu():
		MoveSheets.ask(ARAYA)


func status() -> String:
	return "수납: 지금 공격할 것" if sheathe_left > 0.0 else ""


## 공간참까지 마친 수납
func pips() -> Vector2i:
	return Vector2i(sheathes, Balance.YOBOSS_SHEATHES)


func pip_color() -> Color:
	return BLUE


func step(delta: float, alone: bool) -> void:
	if _motion.forms and _stagger > 0.0: # 흐트러진 자세에는 아이가 나오지 않는다.
		_motion.forms.grow_up()
		_sprite.texture = _motion.forms.pose()
	super(delta, alone)
	_step_night(delta)
	_step_cracks(delta)
	if not is_able():
		return
	_hold_pose()
	if sheathe_left > 0.0:
		sheathe_left -= delta
		_busy = maxf(_busy, 0.1)
		if sheathe_left <= 0.0:
			sheathes += 1
			_busy = 0.0
			_motion.stop()
			_effects.play("yo_petal", position + CHEST)
	if not _yo_hunt.is_empty():
		_busy = maxf(_busy, 0.1)
		_step_hunt(delta)


func _ghost_color() -> Color:
	return Color(0.45, 0.72, 1.0)


## 잔상이 벨 자리가 남아 있는 동안에도 다음 공격을 잇는다.
func is_casting() -> bool:
	return _busy > 0.0 or danger.zones.any(func(zone): return zone.owner == self and not zone.get("blue", false))


## 쉬는 시간은 수납뿐이다.
func _next_wait() -> float:
	return skill_interval


func _use_gimmick() -> bool:
	if sheathes < Balance.YOBOSS_SHEATHES:
		return false
	sheathes = 0
	_gonggan()
	return true


func _use_skill() -> void:
	if cuts >= Balance.YOBOSS_CHAIN:
		_sunap()
		return
	super()
	if not in_gimmick:
		cuts += 1


# --- 료슈와 마주하면 ---

func _meets_ryoshu() -> bool:
	return ResourceLoader.exists(ARAYA) and _player.people().any(func(person): return person.hero.skin() == ARAYA_SKIN)


func _on_second() -> void:
	if not _meets_ryoshu():
		return
	is_araya = true
	_motion.forms = ArayaForms.new()
	_motion.texture = MoveSheets.take(ARAYA)
	_effects.play("yo_petal", position + CHEST)


## 다인전의 손님에게는 그림이 바뀌었다는 소식만 온다. 그때 글리치를 낀다.
func _on_form() -> void:
	var was := _form_sheet
	_form_sheet = _motion.texture
	if not ArayaForms.has_sheet(_form_sheet):
		return
	if _motion.material == null:
		_motion.material = ArayaForms.make_material(_motion)
	if _motion.forms or not is_inside_tree():
		return
	var tween := create_tween()
	for i in roundi(ArayaForms.GLITCH_TIME / ArayaForms.GLITCH_STEP):
		tween.tween_callback(func(): ArayaForms.dress(_motion, was, _form_sheet, i))
		tween.tween_interval(ArayaForms.GLITCH_STEP)
	tween.tween_callback(func(): ArayaForms.dress(_motion, _form_sheet, null, 0))


# --- 베기 ---

## 걸어서 나올 수 있는 예고 시간. 시련에서는 적힌 그대로 쓴다.
func _fair(way_out: float, time: float) -> float:
	return time if trial else maxf(time, (BossValentina.NOTICE + way_out / _fair_speed) / tempo)


func _face(way: Vector2) -> void:
	if absf(way.x) > 0.05:
		_sprite.flip_h = way.x < 0.0


## 맞은 사람이 _player로 바뀌어 있는 동안 부른다.
func _mark(fighter: Fighter) -> void:
	_was_hit = true
	_effects.play("yo_petal", fighter.position + CHEST)
	if fighter == _player:
		_player.yoru_trace.mark()


## 한 번 벤다. way_out은 잔상이 벨 때 걸어 나올 거리, then은 벤 뒤에 부르는 것.
func _slash(shape: DangerShape, time: float, ratio: float, way_out: float, show: Callable, then := Callable(), after := _mark) -> void:
	_warn(shape, time, ratio, func():
		_was_hit = false
		_yo_cuts.append({"shape": shape, "show": show, "ratio": ratio, "way": way_out})
		show.call(), after)
	if then.is_valid():
		var land: Callable = danger.zones[-1].land
		danger.zones[-1].land = func(fighters: Array[Fighter]):
			land.call(fighters)
			if hp > 0.0 and is_able():
				then.call()


## 동작 한 줄에 든 여러 번의 베기를 차례로 보인다. 칼이 닿는 칸이 두 칸씩 떨어져 있다.
func _swing(move: String, turn: int, count: int) -> void:
	_motion.strike(move)
	_motion.skip(turn * 2)
	_cap = BossMotion.WIND + 3 + turn * 2 if turn < count - 1 else -1
	_motion.hold_time = BossMotion.HOLD if _cap < 0 else 3.0


## 이어 베는 사이에는 방금 휘두른 자세로 멈춰 있다.
func _hold_pose() -> void:
	if _cap >= 0 and _motion.is_acting():
		_motion.frame_coords.x = mini(_motion.frame_coords.x, _cap)


## 공격이 끝났다. 지혜성도의 잔상이 벤 자리를 차례대로 다시 벤다. 시련에서는 두 번 벤다.
func _finish() -> void:
	for i in _yo_cuts.size():
		_echo(_yo_cuts[i], i * Balance.YOBOSS_ECHO_STEP, 2 if trial else 1)
	_yo_cuts.clear()
	_after(Balance.YOBOSS_TAIL, func(): pass)


func _echo(cut: Dictionary, late: float, left: int) -> void:
	danger.warn_shape(self, cut.shape, (_fair(cut.way, Balance.YOBOSS_ECHO_TIME) + late) * tempo, func(fighters: Array[Fighter]):
		cut.show.call()
		for fighter in fighters:
			_strike_late(fighter, cut.ratio * Balance.YOBOSS_ECHO_POWER)
		if left > 1:
			_echo(cut, 0.0, left - 1))
	danger.zones[-1]["blue"] = true


## 잔상이 벤다. 보스가 하던 동작은 건드리지 않는다.
func _strike_late(fighter: Fighter, ratio: float) -> void:
	var target := _player
	if fighter is Player:
		_player = fighter
	if fighter.take_damage(Piece.dice(1, damage * heft(ratio) * _against(fighter)), self):
		_mark(fighter)
	_player = target


# --- 기술 ---

## 이연[二連]: 엇갈린 부채꼴 둘을 잇달아 벤다.
func _iyeon() -> void:
	noted.emit("이연[二連]")
	var way := _aim()
	var from := position
	var size := Balance.YOBOSS_IYEON
	var side := [-1.0, 1.0].pick_random() as float
	_face(way)
	var time := _fair(size.x * 0.5, Balance.YOBOSS_IYEON_TIME)
	_act("iyeon", time)
	for i in 2:
		var aim := way.rotated(deg_to_rad(Balance.YOBOSS_IYEON_TURN) * side * (1.0 - 2.0 * i))
		_slash(DangerShape.arc(from, aim, size.x, deg_to_rad(size.y)), time + Balance.YOBOSS_IYEON_GAP * i, Balance.YOBOSS_IYEON_POWER, size.x * 0.5, func():
			_effects.play(["yo_cut", "yo_cut2"][i], from + CHEST * 0.5, aim.angle(), size.x / CUT_DRAWN, false, aim.x < 0.0)
			shaken.emit(1.5), func():
				_swing("iyeon", i, 2)
				if i == 1:
					_finish())


## 삼연[三連]: 다가오며 넓은 부채꼴을 세 번 벤다.
func _samyeon() -> void:
	noted.emit("삼연[三連]")
	_samyeon_step(0)


func _samyeon_step(turn: int) -> void:
	var way := _aim()
	var from := position
	var size := Balance.YOBOSS_SAMYEON
	var radius := size.x + size.y * turn
	_face(way)
	var time := _fair(radius * 0.5, Balance.YOBOSS_SAMYEON_TIME)
	if turn == 0:
		_act("samyeon", time)
	_slash(DangerShape.arc(from, way, radius, deg_to_rad(size.z)), time, Balance.YOBOSS_SAMYEON_POWER, radius * 0.5, func():
		_effects.play(["yo_three", "yo_three2", "yo_three3"][turn], from + CHEST * 0.5, way.angle(), radius / THREE_DRAWN[turn], false, way.x < 0.0)
		shaken.emit(2.0), func():
			_swing("samyeon", turn, 3)
			if turn == 2:
				_finish()
				return
			_dash(position + _aim() * minf(Balance.YOBOSS_SAMYEON_STEP, maxf(position.distance_to(_player.position) - 24.0, 0.0)), 320.0)
			_after(0.12, _samyeon_step.bind(turn + 1)))


## 무형참[無形斬]: 내 자리를 둘러 벤다. 맞으면 같은 자리를 다시 벤다.
func _muhyeong() -> void:
	noted.emit("무형참[無形斬]")
	_face(_aim())
	_void_step(_player.position, 0)


func _void_step(at: Vector2, turn: int) -> void:
	var radius := Balance.YOBOSS_VOID
	var time := _fair(radius, Balance.YOBOSS_VOID_TIME)
	_act("muhyeong", time)
	_slash(DangerShape.circle(at, radius), time, Balance.YOBOSS_VOID_POWER, radius, func():
		_effects.play("yo_void", at + CHEST * 0.5, 0.0, radius / VOID_DRAWN)
		shaken.emit(1.0), func():
			if _was_hit and turn < Balance.YOBOSS_VOID_MOST - 1:
				_void_step(at, turn + 1)
				return
			_yo_cuts.resize(1) # 모두 같은 자리다.
			_finish())


## 절명[絶命]: 바닥이 남색으로 가라앉고, 긴 띠가 무대를 가른다.
func _jeolmyeong() -> void:
	noted.emit("절명[絶命]")
	var way := _aim()
	var from := position
	var ends := _across(from, way)
	_face(way)
	var time := _fair(Balance.YOBOSS_END + 8.0, Balance.YOBOSS_END_TIME)
	_act("jeolmyeong", time)
	_fall_dark(time * tempo + 0.5)
	_slash(DangerShape.line(ends[0], ends[1], Balance.YOBOSS_END), time, Balance.YOBOSS_END_POWER, Balance.YOBOSS_END + 8.0, func():
		_show_line("yo_end", ends[0] + CHEST, ends[1] + CHEST, END_DRAWN, true)
		shaken.emit(4.0), func():
			_dash(from + way * Balance.YOBOSS_END_DASH, 1600.0)
			_finish())


## 발도와 수납: 칼을 천천히 넣는다. 그동안 공격하지 않는다.
func _sunap() -> void:
	noted.emit("수납")
	cuts = 0
	sheathe_left = Balance.YOBOSS_TRIAL_SHEATHE if trial else Balance.YOBOSS_SHEATHE
	_busy = 0.1
	_motion.play("sunap", sheathe_left)


# --- 공간참 ---

## 공간참[空間斬]: 잔상이 많은 사람부터 한 사람씩 쫓는다.
func _gonggan() -> void:
	noted.emit("공간참[空間斬]")
	var prey := _player.people().filter(func(person): return not person.dead)
	prey.shuffle()
	prey.sort_custom(func(a, b): return a.yoru_trace.traces > b.yoru_trace.traces)
	_chase(prey, true)


func _chase(prey: Array, is_first: bool) -> void:
	while not prey.is_empty() and not _is_here(prey[0]):
		prey.pop_front()
	if prey.is_empty():
		_finish()
		return
	var person: Player = prey[0]
	var time := (Balance.YOBOSS_RIFT_CHASE.x if is_first else Balance.YOBOSS_RIFT_CHASE.y) * tempo
	_face(position.direction_to(person.position))
	_act("gonggan", time / tempo + Balance.YOBOSS_RIFT_TIME / tempo)
	_fall_dark(time + Balance.YOBOSS_RIFT_TIME + 0.6)
	_busy = maxf(_busy, 0.1)
	_yo_hunt = {"prey": prey, "at": person.position, "left": time, "hand": danger.add_moving_circle(person.position, Balance.YOBOSS_RIFT)}


static func _is_here(person: Variant) -> bool:
	return is_instance_valid(person) and not person.dead


func _step_hunt(delta: float) -> void:
	var person: Variant = _yo_hunt.prey[0]
	if not _is_here(person):
		_yo_hunt.left = 0.0
	elif not person.is_hidden():
		_yo_hunt.at = _yo_hunt.at.lerp(person.position, 1.0 - exp(-Balance.YOBOSS_RIFT_LAG * delta))
	_yo_hunt.hand.center = _yo_hunt.at
	_yo_hunt.left -= delta
	if _yo_hunt.left > 0.0:
		return
	var prey: Array = _yo_hunt.prey
	var at: Vector2 = _yo_hunt.at
	_drop_hunt()
	prey.pop_front()
	_rift(at, prey)


## 자리가 정해지고 0.5초 뒤에 벤다. 빠르기의 영향을 받지 않는다.
func _rift(at: Vector2, rest: Array) -> void:
	var radius := Balance.YOBOSS_RIFT
	for i in 5:
		var turn := randf() * PI
		_after(i * 0.08 / tempo, func(): _effects.play("yo_slash", at + CHEST * 0.5 + Vector2.from_angle(turn).orthogonal() * randf_range(-14, 14), turn, radius * 2.6 / SLASH_DRAWN))
	_slash(DangerShape.circle(at, radius), Balance.YOBOSS_RIFT_TIME / tempo, Balance.YOBOSS_RIFT_POWER, radius, func():
		_effects.play("yo_rift", at + CHEST * 0.5, 0.0, radius * 1.6 / RIFT_DRAWN)
		shaken.emit(5.0), func():
			if trial:
				cracks.append({"at": at, "left": Balance.YOBOSS_CRACK_TIME, "seed": randi() % 1000})
			_chase(rest, false), _wipe)


## 공간참에 맞으면 잔상이 사라진다.
func _wipe(fighter: Fighter) -> void:
	_was_hit = true
	_effects.play("yo_petal", fighter.position + CHEST)
	if fighter == _player:
		_player.yoru_trace.clear()


func _drop_hunt() -> void:
	if not _yo_hunt.is_empty():
		danger.remove_moving(_yo_hunt.hand)
		_yo_hunt = {}


# --- 바닥 ---

func _fall_dark(time: float) -> void:
	_night_left = maxf(_night_left, time)


func _step_night(delta: float) -> void:
	_night_left -= delta
	_night.modulate.a = move_toward(_night.modulate.a, Balance.YOBOSS_NIGHT if _night_left > 0.0 else 0.0, delta * 3.0)


## 시련: 금에 닿으면 잔상이 쌓인다.
func _step_cracks(delta: float) -> void:
	if cracks.is_empty():
		return
	_floor.queue_redraw()
	for crack in cracks:
		crack.left -= delta
	cracks = cracks.filter(func(crack): return crack.left > 0.0)
	for person: Variant in _touched.keys():
		_touched[person] -= delta
		if _touched[person] <= 0.0:
			_touched.erase(person)
	for person in _player.people():
		if person.dead or person.is_hidden() or _touched.has(person):
			continue
		if cracks.any(func(crack): return crack.at.distance_to(person.position) <= Balance.YOBOSS_RIFT):
			_touched[person] = Balance.YOBOSS_CRACK_AGAIN
			person.yoru_trace.mark()
			_effects.play("yo_petal", person.position + CHEST)


## 허공에 남은 금: 어긋난 빨강과 하늘색 선이 원 안에서 갈라진다.
func _draw_cracks() -> void:
	for crack in cracks:
		var fade := clampf(crack.left * 2.0, 0.0, 1.0)
		var middle: Vector2 = crack.at.round()
		var radius := Balance.YOBOSS_RIFT
		for i in 48: # 닿는 자리의 테두리
			if i % 3 != 2:
				_floor.draw_rect(Rect2((middle + Vector2.from_angle(TAU * i / 48.0) * radius).round(), Vector2(2, 1)), Color(BLUE, 0.9 * fade))
		for i in 7:
			var turn := TAU * i / 7.0 + float(int(crack.seed) % 100) * 0.06
			for far in int(radius) - 2:
				var bend := sin(far * 0.45 + i * 2.1 + int(crack.seed)) * 2.5
				var dot := (middle + Vector2.from_angle(turn) * far + Vector2.from_angle(turn).orthogonal() * bend).round()
				_floor.draw_rect(Rect2(dot + Vector2(-1, 0), Vector2.ONE), Color(RED, 0.55 * fade))
				_floor.draw_rect(Rect2(dot + Vector2(1, 0), Vector2.ONE), Color(BLUE, 0.7 * fade))
				_floor.draw_rect(Rect2(dot, Vector2.ONE), Color(PALE, fade))


# --- 정리 ---

func _stop() -> void:
	super()
	_drop_hunt()
	_yo_cuts.clear()
	sheathe_left = 0.0
	_night_left = 0.0
	_cap = -1
	if _motion:
		_motion.hold_time = BossMotion.HOLD


func _leave() -> void:
	super()
	cracks.clear()
	_floor.queue_redraw()
	_night.modulate.a = 0.0

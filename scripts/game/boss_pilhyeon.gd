class_name BossPilhyeon
extends OfficeBoss
## 표필현: 빠른 식칼로 먼저 찌르고, 때가 되면 쪽지에 적힌 괴담을 현실로 불러온다. 쪽지의 규칙을 지키면 다치지 않는다.
## 공포의 시련에서는 쪽지가 금세 지워지고, 괴담이 이어지는 동안 어둠에 숨어 분신들과 함께 다가온다.

signal shaken(power: float)
signal posted(text: String, time: float) ## 화면 위에 쪽지가 붙는다.
signal called(thing: Enemy, at: Vector2) ## 분신이나 TV를 무대에 놓는다.
signal darkened(time: float)

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_pilhyeon.png")
const WALK := 80.0
const REACH := 46.0
const KNIFE_TIME := 0.5 ## 칼을 겨누는 시간(초). 이보다 짧으면 KNIFE_LEAST
const KNIFE_LEAST := 0.45
const KNIFE_POWER := 1.3
const COMBO_GAP := 0.58 ## 찍고 베고 찌르는 동작 사이(초)
const KNIFE_WIDTH := 9.0
const FAN := 0.3
const SPACE_RADIUS := 38.0
const SHOT_GAP := 0.4
const SHOT_WIDTH := 5.0
const HOMING_SPEED := 128.0
const HOMING_TURN := 2.5 ## 일곱째 탄이 방향을 트는 빠르기(라디안/초)
const HOMING_ARM := 0.7 ## 쏜 사람에게도 맞기 시작할 때까지(초)
const HOMING_STUN := 2.0
const TRANCE := 4.0 ## 의식의 세계
const TRANCE_RADIUS := 42.0
const MIND_MAX := 500.0
const THRILL_MAX := 5
const THRILL_POWER := 0.04
const THRILL_STAGGER := 0.5
const TALE_EVERY := 14.0
const NOTE_TIME := 1.0 ## 쪽지가 붙고 괴담이 시작되기까지
const TIMES := {"back": 4.0, "door": 1.5, "night": 5.0, "tv": 6.0}
const LAST_TIME := 3.0 ## 괴담 넷이 이어질 때 하나의 시간
const BACK_DAMAGE := 0.25
const DOOR_GAP := 40.0 ## 플레이어에게서 문까지
## 문 그림을 놓는 자리. 문 앞의 안전한 자리를 가리지 않게 한다.
const DOOR_SPOTS := {Vector2.UP: Vector2(0, -52), Vector2.RIGHT: Vector2(80, 4), Vector2.DOWN: Vector2(0, 116), Vector2.LEFT: Vector2(-80, 4)}
const DOOR_RADIUS := 92.0
const DOOR_SAFE := 26.0
const STILL_TIME := 0.7 ## 밤에 이보다 오래 멈춰 있으면 베인다.
const HAT_RADIUS := 27.0
const TALE_POWER := 2.7
const ARAYA_LINE := 0.1
const ARAYA_POWER := 5.4
const ARAYA_WIDTH := 44.0
const ARAYA_REST := 3.0
const CUT_WIDTH := 30.0 ## 완성된 아라야사키의 베기 하나
const SEAL_TIME := 10.0
const OVERLAP_LINE := 0.7
const LAST_LINE := 0.4
const LAST_REST := 4.0
const OPEN := 1.3 ## 괴담 넷이 끝난 뒤 받는 피해의 배수
const STALK_SPEED := 64.0
const FOUND_STUN := 1.0
const GLIMPSE_LINE := 0.02
const GLIMPSE_EVERY := 10.0
const GLIMPSES := 2
## 함께 지킬 수 없는 짝: TV가 등 뒤에 있으면 때릴 수 없다.
const CLASHES: Array[Array] = [["back", "tv"], ["door", "night"]]
const KEYS := {"move_left": Vector2.LEFT, "move_right": Vector2.RIGHT, "move_up": Vector2.UP, "move_down": Vector2.DOWN}

var thrill := 0 ## 흥분도
var mind := 0.0 ## 플레이어에게 쌓인 정신 피해
var sealed_key := "" ## 완성된 아라야사키로 봉인한 칸
var eyes := GLIMPSES ## 남은 순간포착

var _wave := 1
var _tale_wait := TALE_EVERY * 0.6
var _bag: Array[String] = []
var _told := {} ## 지금까지 나온 괴담
var _tales: Array[Dictionary] = [] ## 이어지는 괴담 {id, left, ...}
var _queue: Array[String] = [] ## 넷을 잇따라 부를 때 남은 괴담
var _is_last := false ## 결국 언젠가 드러나는 그
var _has_last := false
var _note_left := 0.0
var _history: Array[Callable] = [] ## 방금 쓴 기술 셋
var _shot := {} ## 일곱째 마탄 {hand, at, way, age, left}
var _trance := 0.0
var _trance_tick := 0.0
var _trance_key := ""
var _is_blocked := false ## 이번 정신 피해를 막았거나 잘못 눌렀다.
var _has_erred := false
var _has_araya := false
var _seal_left := 0.0
var _hiding := false
var _open_left := 0.0
var _eye_wait := GLIMPSE_EVERY
var _around := 1.0
var _turn_wait := 0.0


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	_wave = wave
	keep = 54.0
	skill_interval = 1.5
	_wait = 0.4 # 선공
	_skills = [_combo, _throw, _space_dagger, _shades, _bullets, _whisper]
	_set_motion(MOVES, BossMotion.ROWS.pilhyeon)


func status() -> String:
	return "정신 피해 " + Tally.short(mind) if mind > 0.0 else ""


func resist(_is_magic: bool) -> float:
	return 0.0 if _trance > 0.0 else OPEN if _open_left > 0.0 else 1.0


func is_hiding() -> bool:
	return _hiding


func is_dreaming() -> bool:
	return _trance > 0.0


# --- 귀살 ---

func _on_land(hit_player: bool) -> void:
	if hit_player:
		thrill = mini(thrill + 1, THRILL_MAX)


func _against(_fighter: Fighter) -> float:
	return 1.0 + thrill * THRILL_POWER


func _next_wait() -> float:
	return super() * (1.0 - thrill * THRILL_POWER)


func lose(amount: float) -> bool:
	var was_second := second
	var is_down := super(amount)
	if second and not was_second:
		_stagger += thrill * THRILL_STAGGER
		thrill = 0
	return is_down


## 순간포착: 크게 다칠 공격을 알아채고 피한다. 10초마다 두 번까지 시도한다.
func glimpses(amount: float) -> bool:
	if not trial or eyes <= 0 or amount < max_hp * GLIMPSE_LINE or not is_able():
		return false
	eyes -= 1
	return randf() < 0.5


func hit(amount: float, push: Vector2) -> bool:
	var is_down := super(amount, push)
	if _hiding and not is_down and _trance <= 0.0: # 어둠 속의 진짜를 찾아냈다.
		_reveal()
		noted.emit("들켰다")
		danger.clear(self)
		_stun = maxf(_stun, FOUND_STUN)
	return is_down


# --- 움직임 ---

## 옆으로 돌다가 불쑥 거리를 좁힌다.
func _walk(delta: float) -> bool:
	_turn_wait -= delta
	var inner := _area.grow(-28)
	if _turn_wait <= 0.0 or not inner.has_point(position):
		_turn_wait = randf_range(0.4, 1.4)
		_around = [-1.0, 1.0].pick_random()
		keep = randf_range(36.0, 100.0)
	var goal := _player.position + _player.position.direction_to(position).rotated(_around * 0.6) * keep
	var speed := WALK * stride() * (1.0 if _shot.is_empty() else 0.4) # 일곱째 탄을 다루는 동안에는 느리다.
	position = position.move_toward(goal.clamp(inner.position, inner.end), speed * delta)
	return true


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	_step_tales(delta)
	_step_trance(delta)
	_step_shot(delta)
	_open_left = maxf(_open_left - delta, 0.0)
	_seal_left -= delta
	if _seal_left <= 0.0:
		sealed_key = ""
	if trial:
		_eye_wait -= delta
		if _eye_wait <= 0.0:
			_eye_wait = GLIMPSE_EVERY
			eyes = GLIMPSES
	if _hiding and is_able():
		_stalk(delta)
	queue_redraw()


func _passive_step(delta: float) -> void:
	if _tales.is_empty() and _note_left <= 0.0:
		_tale_wait -= delta


## 배수가 붙지 않는 시간으로 기다린다.
func _rest(time: float) -> void:
	_busy = maxf(_busy, time)


func _use_skill() -> void:
	if _trance > 0.0:
		_wait = 0.1
		return
	super()
	if not in_gimmick:
		_history.append(_skills[_last])
		if _history.size() > 3:
			_history.pop_front()


func _use_gimmick() -> bool:
	if not _has_araya and hp < max_hp * ARAYA_LINE:
		_has_araya = true
		_arayasaki()
		return true
	if not _tales.is_empty() or _note_left > 0.0:
		_wait = 0.1
		return true
	if trial and not _has_last and _told.size() >= TIMES.size() and hp < max_hp * LAST_LINE:
		_has_last = true
		_is_last = true
		_queue.assign(TIMES.keys())
		_queue.shuffle()
		noted.emit("결국 언젠가 드러나는 그")
		_post([_queue.pop_front()])
		return true
	if _tale_wait <= 0.0:
		_tale_wait = TALE_EVERY
		_post(_pick_tales())
		return true
	return false


# --- 칼 ---

func _way_from(at: Vector2) -> Vector2:
	var way := at.direction_to(_player.position)
	return way if way != Vector2.ZERO else Vector2.DOWN


## 분신도 같은 칼을 쓰므로, 진짜가 쓸 때만 동작을 시작한다.
func _swing(by: Enemy, move: String) -> void:
	if by == self:
		_motion.wind(move, maxf(KNIFE_TIME * tempo, KNIFE_LEAST))


## 분신의 칼이 떨어질 때 진짜의 동작이 따라 움직이지 않게 한다.
func _strike_by(fighters: Array[Fighter], by: Enemy, show: Callable) -> void:
	var motion := _motion
	if by != self:
		_motion = null
	_strike_down(fighters, KNIFE_POWER, show, Callable())
	_motion = motion


## 찍기: 작은 원
func chop(by: Enemy, at: Vector2) -> void:
	var center := at + _way_from(at) * minf(at.distance_to(_player.position), 34.0)
	_swing(by, "chop")
	danger.warn_circle(by, center, 28.0, maxf(KNIFE_TIME * tempo, KNIFE_LEAST), _strike_by.bind(by, func(): _effects.play("knife", center)))


## 베기: 부채꼴
func _slash(by: Enemy, at: Vector2) -> void:
	var way := _way_from(at)
	_swing(by, "slash")
	danger.warn_shape(by, DangerShape.arc(at, way, REACH * 1.5, deg_to_rad(70)), maxf(KNIFE_TIME * tempo, KNIFE_LEAST), _strike_by.bind(by, func(): _effects.play("knife_slash", at + CHEST, way.angle(), 1.5)))


## 찌르기: 긴 띠
func stab(by: Enemy, at: Vector2) -> void:
	var way := _way_from(at)
	var to := at + way * REACH * 2.9
	_swing(by, "stab")
	danger.warn_shape(by, DangerShape.line(at, to, KNIFE_WIDTH), maxf(KNIFE_TIME * tempo, KNIFE_LEAST), _strike_by.bind(by, _show_line.bind("knife_stab", at + CHEST, to + CHEST, 98.0)))


## 찍고 베고 찌르기를 무작위 순서로 잇는다.
func _combo() -> void:
	noted.emit("찍고 베고 찌르기")
	var moves: Array[Callable] = [chop, _slash, stab]
	moves.shuffle()
	for i in moves.size():
		_after(i * COMBO_GAP / tempo, func():
			if position.distance_to(_player.position) > 60.0:
				_dash(_player.position - _aim() * 44.0, 420.0)
			_after(0.12, func(): moves[i].call(self, position)))


## 투척술: 셋 중 진한 하나만 진짜다. 진짜는 끝에서 플레이어 쪽으로 한 번 꺾인다.
func _throw() -> void:
	noted.emit("투척술")
	_act("throw", 0.6)
	var from := position
	var way := _aim()
	var real := randi_range(-1, 1)
	for i in [-1, 0, 1]:
		var ray := way.rotated(i * FAN)
		var wall := _across(from, ray)[1]
		var to := from.move_toward(wall, from.distance_to(_player.position) + 46.0)
		if i == real:
			_warn(DangerShape.line(from, to, KNIFE_WIDTH), 0.6, 1.8, func():
				_show_line("knife_stab", from + CHEST, to + CHEST, 98.0)
				_bend_knife(to))
		else:
			danger.warn_shape(self, DangerShape.line(from, to, KNIFE_WIDTH - 2.0), 0.6 * tempo, func(fighters: Array[Fighter]):
				_effects.line(from, ray, from.distance_to(to), Color(0.5, 0.5, 0.62, 0.7))
				if _player in fighters:
					_player.hazed_left = 3.0
					noted.emit("환술"), true)


func _bend_knife(from: Vector2) -> void:
	var to := _across(from, _way_from(from))[1]
	_warn(DangerShape.line(from, to, KNIFE_WIDTH), 0.6, 1.8, _show_line.bind("knife_stab", from + CHEST, to + CHEST, 98.0))


## 공간의 단검: 플레이어 곁에 꽂은 단검으로 순간이동해 둘레를 벤다.
func _space_dagger() -> void:
	noted.emit("공간의 단검")
	var hops := randi_range(1, 3) if trial else 1
	for i in hops:
		_after(i * 0.75, func():
			var inner := _area.grow(-24)
			var at := (_player.position + Vector2.from_angle(randf() * TAU) * 12.0).clamp(inner.position, inner.end)
			_effects.line(position + CHEST, (position + CHEST).direction_to(at), position.distance_to(at), Color("c8ccd8"))
			_act("dagger", 0.6)
			_warn_circle(at, SPACE_RADIUS, 0.6, 1.9, func():
				_effects.play("puff", position + CHEST)
				position = at
				_effects.play("space_cut", at + CHEST * 0.5, 0.0, SPACE_RADIUS / 50.0)
				shaken.emit(2.5)))


func _shades() -> void:
	noted.emit("그림자 분신술")
	_motion.strike("shade")
	vanish(position)
	for side in [-1.0, 1.0]:
		var inner := _area.grow(-24)
		called.emit(PilhyeonShade.new(self, false), (_player.position + Vector2(side * randf_range(56.0, 84.0), randf_range(-34.0, 34.0))).clamp(inner.position, inner.end))
	_rest(0.4)


func vanish(at: Vector2) -> void:
	_effects.play("puff", at + CHEST)


## 마탄: 여섯 발은 곧게, 일곱째 탄은 플레이어를 끝까지 따라간다.
func _bullets() -> void:
	noted.emit("마탄")
	for i in 6:
		_after(i * SHOT_GAP / tempo * 0.8, func():
			var from := position
			var to := _across(from, _aim().rotated(randf_range(-0.06, 0.06)))[1]
			if i == 0:
				_act("shot", SHOT_GAP * 1.3)
			_warn(DangerShape.line(from, to, SHOT_WIDTH), SHOT_GAP * 1.3, 1.5, func():
				_effects.line(from + CHEST, from.direction_to(to), from.distance_to(to), Color("5c6cd8"))))
	_after(6 * SHOT_GAP / tempo * 0.8 + 0.4, func():
		_drop_shot()
		_motion.strike("shot")
		noted.emit("일곱째 마탄")
		_shot = {"hand": danger.add_moving_circle(position, 8.0), "at": position, "way": _aim(), "age": 0.0, "left": 8.0})


func _step_shot(delta: float) -> void:
	if _shot.is_empty():
		return
	_shot.age += delta
	_shot.left -= delta
	var goal := (_player.position - _shot.at as Vector2).angle()
	_shot.way = Vector2.from_angle(rotate_toward(_shot.way.angle(), goal, HOMING_TURN * delta))
	_shot.at += _shot.way * HOMING_SPEED * delta
	_shot.hand.center = _shot.at
	if _shot.age > HOMING_ARM and _shot.at.distance_to(position) < 17.0 and not _hiding:
		_effects.play("shadow_burst", _shot.at)
		_drop_shot()
		noted.emit("마탄에 맞았다")
		shaken.emit(4.0)
		stun(HOMING_STUN)
	elif _shot.at.distance_to(_player.position) < 11.0:
		_effects.play("shadow_burst", _shot.at, 0.0, 0.7)
		_drop_shot()
		if not _player.is_hidden():
			_on_land(_player.take_damage(Piece.dice(1, damage * heft(2.0) * _against(_player)), self))
	elif _shot.left <= 0.0:
		_drop_shot()


func _drop_shot() -> void:
	if not _shot.is_empty():
		danger.remove_moving(_shot.hand)
		_shot = {}


# --- 거짓된 악마의 속삭임 ---

func _whisper() -> void:
	noted.emit("거짓된 악마의 속삭임")
	var at := _player.position
	_act("whisper", 1.0)
	danger.warn_circle(self, at, TRANCE_RADIUS, 1.0 * tempo, func(fighters: Array[Fighter]):
		_motion.land()
		_effects.play("mind", at + Vector2(0, -10), 0.0, 2.0)
		if _player in fighters and not _player.is_staggered():
			_stop_moves()
			_drop_shot()
			_trance = TRANCE
			_trance_tick = 1.0
			_player.is_entranced = true
			_ask_key()
			darkened.emit(0.6))


## 의식의 세계에서는 서로 공격할 수 없다. 1초마다 뜨는 방향키를 누르면 그 정신 피해를 막는다.
func _step_trance(delta: float) -> void:
	if _trance <= 0.0:
		return
	_trance -= delta
	_trance_tick -= delta
	_rest(0.1)
	if _player.is_staggered() or _trance <= 0.0:
		_wake()
		return
	if not _is_blocked and not _has_erred:
		for key: String in KEYS:
			if _player.has_pressed(key):
				_is_blocked = key == _trance_key
				_has_erred = not _is_blocked
	if _trance_tick > 0.0:
		return
	_trance_tick += 1.0
	if _is_blocked:
		noted.emit("버텼다")
	else:
		mind += randi_range(1, 100)
		_effects.play("mind", _player.position + Vector2(0, -12))
		_effects.number(_player.position + Vector2(0, -30), "정신 피해 " + Tally.short(mind), PilhyeonSkills.DREAD_COLOR, 0.9)
		if mind >= MIND_MAX:
			mind = 0.0
			_player.stagger()
	_ask_key()


func _ask_key() -> void:
	_trance_key = KEYS.keys().pick_random()
	_is_blocked = false
	_has_erred = false


func _wake() -> void:
	_trance = 0.0
	_player.is_entranced = false


# --- 괴담 ---

## 네 가지가 한 번씩 다 나오기 전에는 같은 것이 나오지 않는다. 시련에서는 둘씩 겹치기도 한다.
func _pick_tales() -> Array[String]:
	var picks: Array[String] = [_draw_tale("")]
	if trial and hp < max_hp * OVERLAP_LINE:
		var other := _draw_tale(picks[0])
		if other != "":
			picks.append(other)
	return picks


## with와 함께 지킬 수 있는 괴담 하나를 꺼낸다.
func _draw_tale(with: String) -> String:
	if _bag.is_empty():
		_bag.assign(TIMES.keys())
		_bag.shuffle()
	for id in _bag:
		if id != with and not CLASHES.any(func(pair): return id in pair and with in pair):
			_bag.erase(id)
			return id
	return ""


## 쪽지를 붙이고, 잠시 뒤 괴담을 시작한다.
func _post(ids: Array[String]) -> void:
	_stop_moves()
	_note_left = NOTE_TIME if not _is_last else 0.35
	_motion.wind("note", _note_left)
	var texts := ids.map(func(id): return Pilhyeon.TALES[id].name)
	posted.emit("\n".join(texts), NOTE_TIME if trial else NOTE_TIME + TIMES[ids[0]])
	_tales.assign(ids.map(func(id): return {"id": id, "left": LAST_TIME if _is_last else TIMES[id], "is_on": false}))


## 앞선 기술의 예고를 거둔다.
func _stop_moves() -> void:
	danger.clear(self)
	_later.clear()


func _step_tales(delta: float) -> void:
	if _tales.is_empty() or _player.dead:
		return
	if _note_left > 0.0:
		_rest(0.1)
		_note_left -= delta
		if _note_left <= 0.0:
			_motion.land()
			for tale in _tales:
				_begin(tale)
			if trial:
				_hide()
		return
	if not trial:
		_rest(0.1)
	for tale in _tales.duplicate():
		tale.left -= delta
		call("_step_" + tale.id, tale, delta)
		if tale.left <= 0.0 and tale in _tales:
			_end(tale)
	if _tales.is_empty():
		_after_tales()


func _begin(tale: Dictionary) -> void:
	tale.is_on = true
	_told[tale.id] = true
	darkened.emit(0.5)
	match tale.id:
		"back":
			tale.way = _player.facing
			tale.prop = _add_prop("ghost", _player.position - tale.way * 20.0)
			tale.hand = danger.add_moving_circle(_player.position - tale.way * 24.0, 13.0)
		"door": _open_doors(tale)
		"night":
			_player.shaded = 0.5
			tale.still = 0.0
			tale.last = _player.position
			tale.prop = _add_prop("hat", _player.position + Vector2(34, -10))
		"tv":
			var inner := _area.grow(-40)
			tale.tv = TaleTv.new(_wave, 1.0 if not _is_last else 0.5)
			called.emit(tale.tv, (_player.position + Vector2.from_angle(randf() * TAU) * randf_range(60.0, 110.0)).clamp(inner.position, inner.end))


func _end(tale: Dictionary) -> void:
	_tales.erase(tale)
	if is_instance_valid(tale.get("prop")):
		tale.prop.leave()
	for prop: Variant in tale.get("props", []):
		if is_instance_valid(prop):
			prop.leave()
	if tale.has("hand"):
		danger.remove_moving(tale.hand)
	match tale.id:
		"night": _player.shaded = 1.0
		"tv":
			if is_instance_valid(tale.get("tv")) and not tale.tv.gone and tale.tv.hp > 0.0:
				tale.tv.gone = true
				if tale.left <= 0.0:
					_retell()


## 이야기가 끝나지 않으면 방금 쓴 기술 셋이 한꺼번에 다시 나온다.
func _retell() -> void:
	noted.emit("이야기는 계속된다")
	_reveal()
	for move in _history.duplicate():
		move.call()


func _after_tales() -> void:
	if _is_last and not _queue.is_empty():
		_post([_queue.pop_front()])
		return
	_reveal()
	if _is_last:
		_is_last = false
		_open_left = LAST_REST
		_rest(LAST_REST)
		noted.emit("드러났다")
	_wait = 0.5


## 뒤를 돌아보지 마라: 처음 바라보던 쪽의 반대를 보면 크게 다친다.
func _step_back(tale: Dictionary, delta: float) -> void:
	tale.prop.position = tale.prop.position.lerp(_player.position - tale.way * 20.0, minf(delta * 10.0, 1.0))
	tale.hand.center = _player.position - tale.way * 24.0
	if _player.facing.dot(tale.way) > -0.5:
		return
	tale.left = -1.0
	_effects.play("scare", _player.position + Vector2(0, -12), 0.0, 2.0)
	shaken.emit(8.0)
	noted.emit("돌아봤다")
	if _player.office.untouchable <= 0.0:
		_player.take_sure_damage(_player.stats.max_hp() * BACK_DAMAGE)


## 문은 이미 열려있다: 문 넷 가운데 하나만 닫혀 있다. 그 앞에서만 손이 닿지 않는다.
func _open_doors(tale: Dictionary) -> void:
	var center := _player.position.clamp(_area.position + Vector2(76, 76), _area.end - Vector2(76, 76))
	var ways: Array[Vector2] = [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]
	var closed: Vector2 = ways.pick_random()
	for other in _tales: # 등 뒤를 보지 않고도 갈 수 있는 쪽에 둔다.
		if other.id == "back":
			closed = Vector2(signf(_player.facing.x), 0) if absf(_player.facing.x) > 0.5 else Vector2(0, signf(_player.facing.y))
	var spot := center + closed * DOOR_GAP
	tale.props = []
	for way in ways:
		var prop := _add_prop("door", center + DOOR_SPOTS[way])
		prop.act(0 if way == closed else 2)
		tale.props.append(prop)
	var outline: Array[PackedVector2Array] = [DangerShape._circle(center, DOOR_RADIUS), DangerShape._circle(spot + CHEST * 0.6, DOOR_SAFE)]
	danger.warn_shape(self, DangerShape.traced(outline, center), TIMES.door, _strike_down.bind(TALE_POWER, func():
		shaken.emit(5.0)
		for i in ways.size():
			if ways[i] != closed:
				if is_instance_valid(tale.props[i]):
					tale.props[i].act(3)
				_effects.play("grasp_dark", center + ways[i] * DOOR_GAP * 0.7 + CHEST * 0.5, (-ways[i]).angle()), func(fighter: Fighter):
		if fighter == _player:
			_player.dash(position.direction_to(_player.position) * -minf(position.distance_to(_player.position) - 24.0, 60.0), 0.2)))


func _step_door(_tale: Dictionary, _delta: float) -> void:
	pass


## 밤은 늘 내 곁에 있다: 멈춰 서면 모자 쓴 남자가 그 자리를 벤다.
func _step_night(tale: Dictionary, delta: float) -> void:
	tale.prop.position = tale.prop.position.lerp(_player.position + Vector2(30, -8), minf(delta * 3.0, 1.0))
	tale.still = 0.0 if _player.position.distance_to(tale.last) > 20.0 * delta else tale.still + delta
	tale.last = _player.position
	if tale.still < STILL_TIME or _trance > 0.0:
		return
	tale.still = 0.0
	var at := _player.position
	tale.prop.position = at + Vector2(22, 0)
	danger.warn_circle(self, at, HAT_RADIUS, 0.5, _strike_down.bind(TALE_POWER, func(): _effects.play("hat_slash", at + CHEST, 0.0, 1.3), Callable()))


func _step_tv(tale: Dictionary, _delta: float) -> void:
	if not is_instance_valid(tale.tv) or tale.tv.gone or tale.tv.hp <= 0.0:
		noted.emit("이야기가 끊겼다")
		tale.left = 0.0


func _add_prop(kind: String, at: Vector2) -> TaleProp:
	var prop := TaleProp.new(kind, at)
	get_parent().add_child(prop)
	return prop


# --- 무대 뒤의 살인마 ---

## 어둠에 숨어 분신 둘과 함께 다가온다. 진짜만 발밑에 그림자가 있다.
func _hide() -> void:
	if _hiding:
		return
	_hiding = true
	vanish(position)
	_sprite.self_modulate = PilhyeonShade.TINT
	_motion.self_modulate = PilhyeonShade.TINT
	var inner := _area.grow(-26)
	var turn := randf() * TAU
	for i in 3:
		var at := (_player.position + Vector2.from_angle(turn + TAU * i / 3.0) * 96.0).clamp(inner.position, inner.end)
		if i == 0:
			position = at
		else:
			called.emit(PilhyeonShade.new(self, true), at)


func _reveal() -> void:
	if not _hiding:
		return
	_hiding = false
	_sprite.self_modulate = Color.WHITE
	_motion.self_modulate = Color.WHITE
	vanish(position)


func _stalk(delta: float) -> void:
	if danger.left(self) > 0.0 or _trance > 0.0:
		return
	_wait = maxf(_wait, 0.1)
	if position.distance_to(_player.position) > 34.0:
		position = position.move_toward(_player.position, STALK_SPEED * pace() * delta)
		_sprite.frame = Pose.WALK if fmod(_time, 0.4) < 0.2 else Pose.IDLE
		_sprite.flip_h = _player.position.x < position.x
		_motion.flip_h = _sprite.flip_h
		if not _motion.is_acting():
			_motion.step(0.0, true)
	else:
		chop(self, position)


# --- 아라야사키 ---

func _arayasaki() -> void:
	_clear_tales()
	darkened.emit(0.8)
	posted.emit(PilhyeonSkills.QUOTE, 2.0)
	if not trial:
		_cut_all(_aim(), 2.0, ARAYA_WIDTH)
		_after(2.1 / tempo, _spend)
		return
	var keys: Array[String] = _player.pilhyeon.sealable()
	if not _player.techs.skill_on("skill_r").is_empty():
		keys.append("skill_r")
	if not keys.is_empty():
		sealed_key = keys.pick_random()
		_seal_left = SEAL_TIME
	var turn := randf() * PI
	for i in 3:
		_after((i * 1.05) / tempo, func(): _cut_all(Vector2.from_angle(turn + i * PI / 3.0), 1.0, CUT_WIDTH))
	_after(3.3 / tempo, _spend)


## 플레이어를 지나 무대를 가로지르는 넓은 베기. time에는 배수를 곱하지 않는다.
func _cut_all(way: Vector2, time: float, width: float) -> void:
	var ends := _across(_player.position, way)
	_motion.wind("araya", time)
	danger.warn_shape(self, DangerShape.line(ends[0], ends[1], width), time, _strike_down.bind(ARAYA_POWER, func():
		_show_line("arayasaki", ends[0], ends[1], 160.0)
		shaken.emit(10.0), Callable()))


## 쓰고 나면 남은 체력의 절반을 잃고 멈춘다.
func _spend() -> void:
	hp = maxf(hp * 0.5, 1.0)
	noted.emit("숨을 고른다")
	_rest(ARAYA_REST)


# --- 정리 ---

func _clear_tales() -> void:
	for tale in _tales.duplicate():
		tale.left = 1.0 # 끊긴 이야기는 되풀이되지 않는다.
		_end(tale)
	_queue.clear()
	_note_left = 0.0
	_is_last = false
	_reveal()


func _stop() -> void:
	super()
	_clear_tales()
	_wake()


func is_tied() -> bool:
	return _trance > 0.0 or not _tales.is_empty() or not _shot.is_empty()


func let_go() -> void:
	_clear_tales()
	_wake()
	_drop_shot()


func _leave() -> void:
	_drop_shot()
	_player.shaded = 1.0
	_player.hazed_left = 0.0


## 머리 위의 눈동자(남은 순간포착)와 흥분도, 어둠 속의 눈빛, 막을 방향키
func _draw() -> void:
	if _hiding:
		PilhyeonShade.draw_eyes(self, _sprite.flip_h)
		return
	for i in thrill:
		draw_rect(Rect2(Vector2(-14 + i * 6, -66), Vector2(5, 3)), Color("0c0a10"))
		draw_rect(Rect2(Vector2(-13 + i * 6, -65), Vector2(3, 1)), Color("e8e4ee"))
	if trial:
		for i in GLIMPSES:
			var at := Vector2(-9 + i * 12, -74)
			draw_rect(Rect2(at + Vector2(-1, -1), Vector2(9, 6)), Color("0c0a10"))
			draw_rect(Rect2(at, Vector2(7, 4)), Color("f0ecf4") if i < eyes else Color("34303c"))
			if i < eyes:
				draw_rect(Rect2(at + Vector2(3, 0), Vector2(2, 4)), Color("16141c"))
	if not _shot.is_empty():
		var spot: Vector2 = _shot.at - position + Vector2(0, -8)
		draw_rect(Rect2(spot - Vector2(4, 4), Vector2(8, 8)), Color("101430"))
		draw_rect(Rect2(spot - Vector2(3, 3), Vector2(6, 6)), Color("5c6cd8"))
		draw_rect(Rect2(spot - Vector2(1, 1), Vector2(2, 2)), Color.WHITE)
	if _trance > 0.0:
		_draw_key(_player.position - position + Vector2(0, -52))


func _draw_key(at: Vector2) -> void:
	draw_rect(Rect2(at - Vector2(10, 10), Vector2(20, 20)), Color("0c0a10"))
	draw_rect(Rect2(at - Vector2(9, 9), Vector2(18, 18)), Color("5a8a5a") if _is_blocked else Color("8a3038") if _has_erred else Color("e8e4ee"))
	var way: Vector2 = KEYS[_trance_key]
	for i in 5: # 화살표 머리
		var row := at + way * (5 - i)
		var side := way.orthogonal().abs()
		draw_rect(Rect2((row - side * i - Vector2(0.5, 0.5)).round(), side * (i * 2) + Vector2.ONE), Color("16141c"))
	for i in 5:
		draw_rect(Rect2((at - way * i - Vector2(1, 1)).round(), Vector2(3, 3)), Color("16141c"))

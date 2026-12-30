class_name BossSeolui
extends OfficeBoss
## 유설의: 육합검과 작살로 매화를 새기고, 셋이 모이면 낙뢰를 부른다. 쓰러질 때 이성현이 살아 있으면 대신 쓰러진다.

signal shaken(power: float)
signal flashed(color: Color, time: float, power: float)

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_seolui.png")
const PLUM := Color("ffc4dc")
const THUNDER := Color("8cc8ff")
const PLUM_MAX := 3
const PLUM_FADE := 8.0
const BREATH_INTERVAL := 12.0
const BREATH_TIME := 3.0
const BREATH_HEAL := 0.04
const BREATH_HITS := 3
const TIRED_TIME := 3.0 ## 주화입마
const TIRED_HURT := 1.3
const WRATH_LINE := 0.03
const WRATH_POWER := 1.4
const WRATH_SIZE := 0.9
const DANCE_TIME := 3.0
const DANCE_RADIUS := 42.0
const DANCE_SPEED := 46.0
const DIVE_TIME := 1.5
const DIVE_STOP := 0.5 ## 떨어지기 전에 그림자가 멈춰 있는 시간
const DIVE_RADIUS := 62.0
const STUN_TIME := 0.5
const ASSIST_CHANCE := 0.4
const ASSIST_CHANCE_TRIAL := 0.7
const LEFT_HP := 0.3 ## 이성현이 대신 쓰러졌을 때 남는 체력
const LEFT_HP_TRIAL := 0.5
const LEFT_POWER := 1.2
const LEFT_INTERVAL := 0.8
const THUNDER_INTERVAL := 3.0 ## 시련: 혼자 남은 뒤 낙뢰가 떨어지는 간격
const REVIVE_HP := 0.15 ## 시련: 광신
const REVIVE_TIME := 3.0
const CQC_INTERVAL := 15.0
const COUPLE_INTERVAL := 9.0 ## 시련: 둘이 함께 쓰는 기술의 간격

var _plums := 0 ## 플레이어에게 새긴 매화
var _plum_left := 0.0
var _landed := 0 ## 이번 육합검을 맞힌 수
var _breath := 0.0
var _breath_wait := 7.0
var _breath_hits := 0
var _tired := 0.0
var _is_wrathful := false
var _power := 1.0 ## 이번 기술의 피해와 범위에 곱하는 값
var _size := 1.0
var _dance := 0.0
var _dance_beat := 0.0
var _dance_turn := false
var _dive := 0.0
var _away := false ## 뛰어올라 그림자만 남았다.
var _hand := {} ## danger에 올려 둔 움직이는 자리
var _immune := 0.0
var _has_revived := false
var _thunder_wait := THUNDER_INTERVAL
var _couple: Couple


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	_skills = [_yukhap, _sakjal, _scabbard, _wolnyeo, _plunge]
	_set_motion(MOVES, BossMotion.ROWS.seolui)


func _husband() -> BossSeonghyeon:
	return duo.other(self) as BossSeonghyeon if duo else null


func status() -> String:
	if _breath > 0.0:
		return "%d/%d" % [_breath_hits, BREATH_HITS]
	return "주화입마" if _tired > 0.0 else "분노" if _is_wrathful else "%d/%d" % [_plums, PLUM_MAX]


func status_icon() -> String:
	return "breath" if _breath > 0.0 or _tired > 0.0 else "anger" if _is_wrathful else "petal"


## 뛰어오른 동안에는 맞지 않는다.
func body() -> Array[Vector2]:
	return [] if _away else super()


func reduce(amount: float) -> float:
	return super(amount) * (TIRED_HURT if _tired > 0.0 else 1.0)


func step(delta: float, alone: bool) -> void:
	_immune = maxf(_immune - delta, 0.0)
	_tired = maxf(_tired - delta, 0.0)
	super(delta, alone)
	if _immune > 0.0:
		_sprite.modulate *= Color(1.5, 1.2, 1.5)
	if _breath > 0.0:
		_sprite.modulate *= Color(1.1, 1.3, 1.5)
	if not is_able():
		return
	_step_dance(delta)
	_step_dive(delta)
	if _couple:
		_couple.step(delta)


func _passive_step(delta: float) -> void:
	_plum_left -= delta
	if _plum_left <= 0.0:
		_plums = 0
	_breath_wait -= delta
	if _tired > 0.0:
		_busy = 0.1
	_step_breath(delta)
	if trial and left_alone:
		_thunder_wait -= delta
		if _thunder_wait <= 0.0:
			_thunder_wait = THUNDER_INTERVAL
			_thunder(0.9)


func _use_gimmick() -> bool:
	if _plums >= PLUM_MAX:
		_plums = 0
		noted.emit("천매낙강기-진")
		for i in 3:
			_after(i * 0.45, func():
				_act("petals", 0.8)
				_thunder(0.8))
		return true
	if _breath_wait > 0.0:
		return false
	_breath_wait = BREATH_INTERVAL
	_breath = BREATH_TIME
	_breath_hits = 0
	_motion.wind("breath", BREATH_TIME)
	noted.emit("운기조식")
	_effects.play("breathe_in", position + CHEST)
	var mate := _husband()
	if mate:
		mate.stand_guard()
	return true


## 분노는 다음 기술에 쓴다. 운기조식과 천매낙강기에는 쓰지 않고 남겨 둔다.
func _use_skill() -> void:
	var was_wrathful := _is_wrathful
	_power = WRATH_POWER if _is_wrathful else 1.0
	_size = WRATH_SIZE if _is_wrathful else 1.0
	_is_wrathful = false
	super()
	if in_gimmick:
		_is_wrathful = was_wrathful


func _engrave() -> void:
	_plums = mini(_plums + 1, PLUM_MAX)
	_plum_left = PLUM_FADE
	_effects.play("plum_burst", _player.position + Vector2(0, -12), 0.0, 0.7)


func _thunder(time: float) -> void:
	var at := _player.position
	_warn_circle(at, 25.0, time, 2.0, func(): _effects.play("plum_thunder", at + Vector2(0, -34)))


# --- 기술 ---

## 육합검: 원, 직선, 부채꼴이 늘 같은 순서로 이어진다. 셋을 모두 맞히면 매화를 새긴다.
func _yukhap() -> void:
	_landed = 0
	var landed := func(fighter: Fighter):
		if fighter == _player:
			_landed += 1
			if _landed == 3:
				_engrave()
	_dash(_player.position - _aim() * 44.0, 420.0)
	_after(0.1, func():
		var at := position + _aim() * 30.0
		_act("yuk1", 0.45)
		_warn_circle(at, 40.0 * _size, 0.45, 1.3 * _power, func(): _effects.play("yukhap", position + CHEST, position.angle_to_point(at), 1.3), landed))
	_after(0.6, func():
		var from := position
		var way := _aim()
		var to := from + way * 110.0 * _size
		_act("yuk2", 0.45)
		_warn(DangerShape.line(from, to, 12.0), 0.45, 1.3 * _power, func(): _show_line("yukhap_stab", from + CHEST, to + CHEST, 98.0), landed))
	_after(1.1, func():
		var way := _aim()
		_act("yuk3", 0.45)
		_warn(DangerShape.arc(position, way, 84.0 * _size, deg_to_rad(65)), 0.45, 1.6 * _power, func(): _effects.play("yukhap_cut", position + CHEST, way.angle(), 1.4), landed))


## 작살: 맞으면 끌려가 검집치기까지 맞는다.
func _sakjal() -> void:
	noted.emit("작살")
	spear(_player.position, 0.7, 2.0, true)


func spear(at: Vector2, time: float, ratio: float, pulls := false) -> void:
	var from := position
	var way := from.direction_to(at) if from != at else Vector2.DOWN
	var to := from + way * maxf(200.0 * _size, from.distance_to(at) + 40.0)
	_act("sakjal", time)
	_warn(DangerShape.line(from, to, 11.0), time, ratio * _power, func(): _show_line("sakjal", from + CHEST, to + CHEST, 120.0), func(fighter: Fighter):
		if not pulls or fighter != _player:
			return
		var gap := position - _player.position
		_player.dash(gap.limit_length(maxf(gap.length() - 28.0, 0.0)), 0.18)
		_after(0.15, _scabbard))


## 검집치기: 짧고 빠르며, 맞으면 잠깐 기절한다.
func _scabbard() -> void:
	if position.distance_to(_player.position) > 60.0:
		_dash(_player.position - _aim() * 40.0, 420.0)
	_after(0.12, func():
		var way := _aim()
		_act("scabbard", 0.45)
		_warn(DangerShape.arc(position, way, 62.0 * _size, deg_to_rad(50)), 0.45, 1.4 * _power, func(): _effects.play("scabbard", position + CHEST, way.angle(), 1.2), func(fighter: Fighter):
			fighter.stunned = maxf(fighter.stunned, STUN_TIME * tempo)
			if fighter == _player:
				_engrave()))


## 월녀설의조화검: 춤추며 천천히 따라온다.
func _wolnyeo() -> void:
	var at := position
	_act("dance", 0.8)
	_warn_circle(at, 58.0 * _size, 0.8, 2.0 * _power, func():
		_effects.play("wolnyeo", at + CHEST, 0.0, 1.1)
		_dance = DANCE_TIME
		_busy = 0.1
		_dance_beat = 0.0
		_hand = danger.add_moving_circle(position, DANCE_RADIUS * _size)
		_hand.warned = false)


func _step_dance(delta: float) -> void:
	if _dance <= 0.0:
		return
	_dance -= delta
	_busy = 0.1
	position += _aim() * DANCE_SPEED * (1.3 if trial else 1.0) * delta
	_hand.center = position
	_dance_beat -= delta
	if _dance_beat <= 0.0:
		_dance_beat = 0.42
		_motion.strike("dance" if _dance_turn else "dance2") # 박자마다 도는 쪽을 바꾼다.
		_dance_turn = not _dance_turn
		_effects.play("wolnyeo", position + CHEST, randf() * TAU, _hand.radius / 50.0)
	for person in _player.people():
		if position.distance_to(person.position) <= _hand.radius:
			person.take_damage(Piece.dice(1, damage * heft(1.3 * _power)), self)
	if _dance <= 0.0:
		_drop_hand()


## 뇌전낙하: 뛰어올라 그림자만 따라오다가, 멈춘 자리에 내리꽂힌다.
func _plunge() -> void:
	noted.emit("뇌전낙하")
	_effects.play("charge", position + CHEST)
	leave_ground()
	_dive = DIVE_TIME * tempo
	_hand = danger.add_moving_circle(position, DIVE_RADIUS * _size)


func _step_dive(delta: float) -> void:
	if _dive <= 0.0:
		return
	_dive -= delta
	_busy = 0.1
	position = position.move_toward(_player.position, 260.0 * delta)
	_hand.center = position
	if _dive > DIVE_STOP * tempo:
		return
	_dive = 0.0
	_drop_hand()
	strike_ground(position, DIVE_RADIUS * _size, DIVE_STOP, 4.0 * _power)


func leave_ground() -> void:
	_away = true
	_show_motion(true)


## 뛰어오른 동안에는 그림자만 남는다.
func _show_motion(on: bool) -> void:
	super(on)
	if _away:
		_sprite.visible = false
		_motion.visible = false


## 하늘에서 at에 내리꽂힌다.
func strike_ground(at: Vector2, radius: float, time: float, ratio: float) -> void:
	_warn_circle(at, radius, time, ratio, func():
		position = at
		_return()
		_motion.strike("plunge")
		_effects.play("plunge", at + Vector2(0, -30.0 * radius / 80.0), 0.0, radius / 80.0)
		flashed.emit(THUNDER, 0.2, 0.3)
		shaken.emit(8.0))


func _return() -> void:
	_away = false
	_show_motion(true)


func _drop_hand() -> void:
	danger.remove_moving(_hand)
	_hand = {}


# --- 운기조식 ---

func is_breathing() -> bool:
	return _breath > 0.0


func _step_breath(delta: float) -> void:
	if _breath <= 0.0:
		return
	_breath -= delta
	_busy = 0.1
	if _breath <= 0.0:
		recover(max_hp * BREATH_HEAL)
		_motion.land()
		_effects.play("breathe", position + CHEST)
		_effects.number(position + Vector2(0, -34), "+" + Tally.short(ceilf(max_hp * BREATH_HEAL)), Color("8fe08a"))


func _break_breath() -> void:
	_breath = 0.0
	_tired = TIRED_TIME
	_motion.stop()
	noted.emit("주화입마")
	shaken.emit(3.0)


# --- 둘이 함께 ---

func has_joint() -> bool:
	return true


func joint_interval() -> float:
	return COUPLE_INTERVAL if trial else CQC_INTERVAL


## 보통 보스전에서는 CQC만, 시련에서는 둘의 합동기 일곱 가지를 돌아가며 쓴다.
func joint(mate: OfficeBoss) -> float:
	if _couple == null:
		_couple = Couple.new(self, mate, _player, _effects, _area)
	_power = 1.0
	_size = 1.0
	return _couple.start()


func _can_help(mate: OfficeBoss) -> bool:
	return is_able() and mate.is_able() and not _away and _tired <= 0.0


## 원호 공격: 이성현이 기술을 쓰면 뒤따라 찌른다.
func assist(mate: OfficeBoss) -> void:
	if not _can_help(mate) or _assist_wait > 0.0 or is_breathing() or _player.is_hidden() or randf() >= (ASSIST_CHANCE_TRIAL if trial else ASSIST_CHANCE):
		return
	_assist_wait = ASSIST_REST
	noted.emit("원호 공격")
	_assist_strike()


func _assist_strike() -> void:
	var from := position
	var to := from + _aim() * maxf(150.0, from.distance_to(_player.position) + 24.0)
	_act("yuk2", 0.6)
	_warn(DangerShape.line(from, to, 9.0), 0.6, 1.5, func(): _show_line("yukhap_stab", from + CHEST, to + CHEST, 98.0))


func on_left_alone() -> void:
	super()
	damage *= LEFT_POWER
	skill_interval *= LEFT_INTERVAL


# --- 맞고 버티기 ---

func hit(amount: float, push: Vector2) -> bool:
	if _immune > 0.0:
		return false
	var mate := _husband()
	if mate and mate.guard(self, amount):
		return false
	if _breath > 0.0:
		_breath_hits += 1
		if _breath_hits >= BREATH_HITS:
			_break_breath()
	return super(amount, push)


func lose(amount: float) -> bool:
	if _immune > 0.0:
		return false
	if super(amount):
		return not _is_saved()
	if amount >= max_hp * WRATH_LINE and not _is_wrathful:
		_is_wrathful = true
		noted.emit("분노")
	return false


## 이성현이 살아 있으면 대신 쓰러지고, 시련에서 혼자 남았으면 한 번 다시 일어난다.
func _is_saved() -> bool:
	var mate := _husband()
	if mate and mate.hp > 0.0:
		hp = max_hp * (LEFT_HP_TRIAL if trial else LEFT_HP)
		_immune = 1.5
		_stop()
		mate.die_for(self)
		return true
	if not trial or _has_revived:
		return false
	_has_revived = true
	hp = max_hp * REVIVE_HP
	_immune = REVIVE_TIME
	_stagger = 0.0
	_stop()
	noted.emit("광신")
	shaken.emit(6.0)
	_effects.play("plum_burst", position + CHEST, 0.0, 2.0)
	return true


func _stop() -> void:
	super()
	_dance = 0.0
	_dive = 0.0
	_breath = 0.0
	_return()
	_drop_hand()
	if _couple:
		_couple.stop()


# --- 시련 ---

func _trial_skills() -> Array[Callable]:
	return [_petals]


## 흩날리는 매화: 꽃잎이 플레이어의 둘레에 차례로 떨어지고, 마지막에 가운데가 터진다.
func _petals() -> void:
	_act("petals", 0.9)
	var at := _player.position
	var turn := randf() * TAU
	for i in 6:
		_after(i * 0.12, func():
			var spot := at + Vector2.from_angle(turn + TAU * i / 6.0) * 52.0
			_warn_circle(spot, 25.0, 0.9, 1.6, func(): _effects.play("plum_burst", spot + Vector2(0, -8), 0.0, 1.0)))
	_after(0.9, func(): _warn_circle(at, 34.0, 0.8, 2.2, func(): _effects.play("ice_bloom", at + Vector2(0, -8), 0.0, 1.3)))

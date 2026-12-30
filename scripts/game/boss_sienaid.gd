class_name BossSienaid
extends WernaPair
## 시에나이드: 1단계에는 도를 검으로 쥐고, 2단계에는 사람이 된 도와 함께, 3단계에는 도가 검과 사람을 오가는 동안 싸운다.
## 심판의 저울로 플레이어의 카르마를 재고, 기도로 회복한다. 처음 쓰러지면 세계수의 힘으로 한 번 되살아난다. 도가 언제 나오고 돌아가는지도 여기서 정한다.

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_sienaid.png")
static var BARE_MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_sienaid_bare.png")
const BARE := preload("res://assets/sprites/boss_sienaid_bare.png")
const LIGHT := Color("ffdc78")
## 그림에 그려진 크기
const SLASH_DRAWN := 68.0
const WAVE_DRAWN := 200.0
const SEAL_DRAWN := 50.0
const BREATH_DRAWN := 120.0
const SPEAR_DRAWN := 320.0
const LEAF := Color("8ff0b4")
const SWAY := 10 ## 무릎을 꿇고 빛이 모이는 동안 되풀이하는 장면의 처음

var stage := 0 ## 0 칠흑의 검, 1 나의 친우, 2 여신의 뜻
var evil := 0 ## 플레이어의 카르마 - 악
var good := 0 ## 플레이어의 카르마 - 선
var faith := 0 ## 시련: 쌓이는 신앙
var sealed_key := "" ## 봉인으로 잠근 스킬의 칸
var scale_view := JudgeScale.new() ## 화면 위의 저울. Game이 HUD에 붙인다.

var _do: BossDo
var _seal_left := 0.0
var _dodge_wait := 0.0
var _inferno_wait := Balance.PRIEST_INFERNO_EVERY
var _pray_wait := Balance.PRIEST_PRAY_EVERY
var _pray_left := 0.0 ## 기도가 끝날 때까지
var _pray_hits := 0
var _field_wait := 0.0
var _field: HolyCircle
var _prayers: Array[HolyCircle] = [] ## 밟지 않은 기도 자리
var _bless_wait := 0.0
var _faith_wait := Balance.PRIEST_FAITH_EVERY
var _form_left := 0.0 ## 도의 모습이 바뀔 때까지
var _back_wait := 0.0 ## 쓰러진 도가 다시 나올 수 있을 때까지
var _is_joining := false ## 도가 검이 되어 날아오는 중
var _has_risen := false ## 세계수의 힘으로 이미 되살아났는지
var _fall_left := 0.0 ## 다시 일어서기 시작할 때까지
var _rise_left := 0.0 ## 다 일어설 때까지
var _rise_hp := 0.0 ## 되살아날 체력(최대 체력의 비율)
var _is_swaying := false
var _roots: Array[HolyCircle] = [] ## 밟지 않은 세계수의 빛
var _burns: Array[Dictionary] = [] ## {fighter, left, wait}


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	second_line = Balance.PRIEST_LINES[1]
	skill_interval = Balance.PRIEST_REST
	_skills = [_slash, _wave, _seal, _breath, _bless, _gungnir]
	_wide = ["_wave", "_breath", "_gungnir"]
	_set_motion(MOVES, BossMotion.ROWS.sienaid)


func pair_up() -> void:
	stagger_time = Balance.PRIEST_HALT


func status() -> String:
	if is_rising() and trial:
		return "소생 %d%%" % roundi(_rise_hp * 100.0)
	if _pray_left > 0.0:
		return "기도 %d/%d" % [_pray_hits, _pray_need()]
	return "%d" % faith if faith > 0 else ""


func status_icon() -> String:
	return "" if _pray_left > 0.0 else "sie_faith"


## 첫 걸음에 도를 찾아 검으로 쥔다.
func _meet() -> void:
	for person in duo.members:
		if person is BossDo:
			_do = person
	_do.serve(self)
	_form_left = Balance.PARTNER_FIRST
	if _player.techs.has("siren_yukino"):
		evil = Balance.JUDGE_FOE
	danger.evaded.connect(_on_evaded)


func step(delta: float, alone: bool) -> void:
	if _do == null:
		_meet()
	if is_rising():
		_step_burns(delta)
		_step_rise(delta)
		return
	super(delta, alone)
	_seal_left -= delta
	if _seal_left <= 0.0:
		sealed_key = ""
	_step_burns(delta)
	_step_circles(delta)
	_back_wait -= delta
	_dodge_wait -= delta
	_show_scale()
	if not is_able():
		return
	_inferno_wait -= delta
	_pray_wait -= delta
	_field_wait -= delta
	_bless_wait -= delta
	if trial:
		_faith_wait -= delta
		if _faith_wait <= 0.0:
			_faith_wait += Balance.PRIEST_FAITH_EVERY
			faith = mini(faith + 1, Balance.SIE_FAITH_MAX)
	_step_pray(delta)
	if stage == 1 and hp <= max_hp * Balance.PRIEST_LINES[2]:
		_enter_last()
	_step_form(delta)


# --- 단계와 도의 모습 ---

func has_do() -> bool:
	return _do != null and _do.is_out


## 65% 아래에서 흐트러졌다. 일어나면 도가 나온다.
func lose(amount: float) -> bool:
	if is_rising():
		return false
	var is_down := super(amount)
	if is_down and not _has_risen:
		_fall()
		return false
	if is_down:
		_do.dismiss()
	elif second and stage == 0:
		stage = 1
		_form_left = 0.0
		_field_wait = Balance.PRIEST_FIELD_EVERY * 0.3
	return is_down


# --- 세계수의 소생 ---

func is_rising() -> bool:
	return _fall_left > 0.0 or _rise_left > 0.0


## 세계수가 부서졌으면 되살아나지 못한다.
func forbid_rise() -> void:
	_has_risen = true


## 처음 쓰러지면 무릎을 꿇고, 세계수의 녹색 기운을 받아 다시 일어선다. 그동안은 다치지 않는다.
## 시련에서는 녹색 빛이 놓이고, 밟아 끊은 만큼 되찾는 체력이 줄어든다.
func _fall() -> void:
	noted.emit("세계수의 소생")
	_has_risen = true
	second = true
	hp = 1.0
	_stagger = 0.0
	_stun = 0.0
	_shield = 0.0
	_stop()
	if duo:
		duo.break_joint(self)
	if has_do():
		_effects.shatter(_do.position + CHEST)
		_do.hide_away()
	_hold_sword(true)
	_rise_hp = Balance.PRIEST_ROOTS_HP.x if trial else Balance.PRIEST_RISE_HP
	_fall_left = Balance.PRIEST_FALL_TIME + (Balance.PRIEST_ROOTS_TIME if trial else 0.0)
	_show_motion(true)
	_motion.play("fall", Balance.PRIEST_FALL_TIME)
	shaken.emit(4.0)
	if trial:
		_plant_roots()


func _plant_roots() -> void:
	var turn := randf() * TAU
	var inner := _area.grow(-Balance.PRIEST_PRAYER_RADIUS - 6.0)
	for i in Balance.PRIEST_ROOTS:
		var way := Vector2.from_angle(turn + TAU * i / Balance.PRIEST_ROOTS)
		var at := (_area.get_center() + way * _area.size * 0.36).clamp(inner.position, inner.end)
		var root := HolyCircle.new(at, Balance.PRIEST_PRAYER_RADIUS, _fall_left, true, true)
		_effects.add_child(root)
		_roots.append(root)


func _step_rise(delta: float) -> void:
	_tick(delta)
	_show_motion(true)
	_motion.step(delta, false)
	for root in _roots.duplicate():
		root.step(delta)
		if _is_stepped(root):
			_roots.erase(root)
			root.fade()
			_rise_hp -= Balance.PRIEST_ROOTS_HP.y
			_effects.shatter(root.position + Vector2(0, -6))
			_effects.number(root.position + Vector2(0, -26), "소생 -%d%%" % roundi(Balance.PRIEST_ROOTS_HP.y * 100.0), LEAF, 1.2)
	if _fall_left > 0.0:
		_fall_left -= delta
		if _fall_left <= 0.0:
			_begin_rise()
		elif not _is_swaying and _fall_left <= Balance.PRIEST_ROOTS_TIME and trial:
			_is_swaying = true
			_motion.play("fall", 0.8, SWAY, true)
		return
	_rise_left -= delta
	hp = maxf(max_hp * _rise_hp * clampf(1.0 - _rise_left / Balance.PRIEST_RISE_TIME, 0.0, 1.0), 1.0)
	if _rise_left <= 0.0:
		_stand_again()


## 서 있는 누군가가 밟았는지
func _is_stepped(circle: HolyCircle) -> bool:
	return _player.people().any(func(person): return not person.dead and circle.covers(person.position))


func _begin_rise() -> void:
	_rise_left = Balance.PRIEST_RISE_TIME
	_motion.play("rise", Balance.PRIEST_RISE_TIME)
	flashed.emit(LEAF, 0.4, 0.25)
	for root in _roots:
		root.fade()
	_roots.clear()


## 되살아났다. 도도 곧 다시 나온다.
func _stand_again() -> void:
	hp = max_hp * _rise_hp
	stage = 1
	_motion.stop()
	_form_left = 0.0
	_back_wait = 0.0
	_wait = 0.8
	_inferno_wait = maxf(_inferno_wait, Balance.PRIEST_INFERNO_EVERY * 0.5)
	_pray_wait = maxf(_pray_wait, Balance.PRIEST_PRAY_EVERY * 0.5)
	shaken.emit(5.0)
	_effects.wave(position, 60.0, LEAF)


func _enter_last() -> void:
	stage = 2
	noted.emit("여신의 뜻")
	flashed.emit(LIGHT, 0.3, 0.3)
	_form_left = 0.0 if has_do() else _form_left


## 2단계에는 도가 늘 나와 있고, 3단계와 시련에서는 때가 되면 모습을 바꾼다.
func _step_form(delta: float) -> void:
	if _is_joining or stage == 0 and not trial:
		return
	if stage != 1 or not has_do():
		_form_left -= delta
	if not is_calling() or is_casting():
		return
	if has_do():
		if _do.is_able() and not _do.is_casting():
			_become_sword()
	elif _back_wait <= 0.0:
		_call_do()


## 도의 모습을 바꾸려고 하던 기술이 끝나기를 기다리는지
func is_calling() -> bool:
	if _form_left > 0.0 or _is_joining or stage == 0 and not trial:
		return false
	return stage != 1 if has_do() else _back_wait <= 0.0


func _call_do() -> void:
	noted.emit("나의 친우여")
	_form_left = Balance.PRIEST_FORM_TIME
	_hold_sword(false)
	_do.come_out(position + Vector2(30 if _player.position.x < position.x else -30, 6))
	_motion.strike("bless")
	_wait = maxf(_wait, 0.8)


## 도가 검이 되어 손에 돌아왔거나, 사람이 되어 손을 떠났다.
func _hold_sword(on: bool) -> void:
	_sprite.texture = SHEETS.sienaid if on else BARE
	_motion.texture = MOVES if on else BARE_MOVES
	skill_interval = Balance.PRIEST_REST if on else Duo.INTERVAL


## 합동기: 검이 되어라. 날아오는 길과 내려칠 자리를 함께 예고한다.
func _become_sword() -> void:
	noted.emit("검이 되어라")
	var time := Balance.PRIEST_JOINT_TIME
	var way := _aim()
	_do.fly_to(position, time)
	_is_joining = true
	_sprite.flip_h = way.x < 0.0
	_act("catch", time + Balance.PRIEST_JOINT_LATE)
	danger.warn_shape(self, DangerShape.line(_do.position, position, Balance.PRIEST_JOINT_HALF), time * tempo, func(fighters: Array[Fighter]):
		_hurt(fighters, Balance.PRIEST_JOINT_POWER)
		_is_joining = false
		_do.hide_away()
		_hold_sword(true)
		_form_left = Balance.PRIEST_FORM_TIME)
	var inner := _area.grow(-20)
	var at := (position + way * Balance.PRIEST_CRASH.y).clamp(inner.position, inner.end)
	_warn_circle(at, Balance.PRIEST_CRASH.x, time + Balance.PRIEST_JOINT_LATE, Balance.PRIEST_CRASH_POWER, func():
		_effects.play("do_slash", at, way.angle(), 1.0, false, way.x < 0.0)
		_effects.wave(at, Balance.PRIEST_CRASH.x, BossDo.DARK)
		shaken.emit(7.0))


## 날아오던 도가 멈췄다. 합동기를 거두고 나중에 다시 한다.
func lose_blade() -> void:
	if _is_joining:
		_stop()
		_form_left = 3.0


## 도가 쓰러져 검으로 돌아왔다.
func on_felled() -> void:
	_back_wait = Balance.PARTNER_BACK_TRIAL if trial else Balance.PARTNER_BACK
	_form_left = 0.0
	_do.hide_away()
	if hp <= 0.0:
		return
	_hold_sword(true)
	_halt(Balance.PRIEST_HALT)


## 하던 것을 모두 놓치고 time초 동안 멈춘다.
func _halt(time: float) -> void:
	_stop()
	_stagger = maxf(_stagger, time)


## 멈춰 있는 동안에도 동작 그림을 쓴다.
func _show_motion(on: bool) -> void:
	super(on or _stagger > 0.0)
	if on or _stagger <= 0.0:
		return
	if not _motion.is_acting():
		_motion.strike("stun")
	_motion.step(get_process_delta_time(), false)


func _on_second() -> void:
	_motion.stop()


# --- 심판의 저울 ---

func weigh(more_evil: int, more_good: int) -> void:
	evil = mini(evil + more_evil, Balance.JUDGE_MAX)
	good = mini(good + more_good, Balance.JUDGE_MAX)


## 빨간 자리에서 맞지 않고 벗어났다.
func _on_evaded(owner_of_zone: Enemy, _shape: String) -> void:
	if _dodge_wait <= 0.0 and (owner_of_zone == self or owner_of_zone == _do):
		_dodge_wait = Balance.JUDGE_WAIT
		weigh(0, Balance.JUDGE_DODGE)


func _show_scale() -> void:
	scale_view.evil = evil
	scale_view.good = good
	var mood := _mood()
	scale_view.mood = "카르마 - 혼돈" if mood > 0 else "카르마 - 중립" if mood < 0 else ""


## 시련: 둘의 체력 비율이 벌어지면 혼돈(1), 비슷하면 중립(-1). 도가 검이면 꺼진다.
func _mood() -> int:
	if not trial or not has_do():
		return 0
	var gap := absf(hp / max_hp - _do.hp / _do.max_hp)
	return 1 if gap > Balance.CHAOS_GAP else -1 if gap <= Balance.NEUTRAL_GAP else 0


## 서로 주고받는 피해에 곱하는 값
func mood_power() -> float:
	var mood := _mood()
	return 1.0 + Balance.CHAOS_MORE if mood > 0 else 1.0 - Balance.NEUTRAL_LESS if mood < 0 else 1.0


func reduce(amount: float) -> float:
	return super(amount) * mood_power() * (1.0 - faith * Balance.PRIEST_FAITH_GUARD)


func _against(_fighter: Fighter) -> float:
	return (Duo.DAMAGE if has_do() else 1.0) * mood_power()


## 스킬에 맞았다. 악이 쌓이고, 기도하고 있었으면 끊기에 가까워진다.
func on_skilled() -> void:
	if is_rising():
		return
	weigh(Balance.JUDGE_HIT, 0)
	if _pray_left <= 0.0 or _do.blocks_lady():
		return
	_pray_hits += 1
	if _pray_hits >= _pray_need():
		_pray_left = 0.0
		_end_guard()
		_motion.stop()
		_effects.shatter(position + CHEST)
		noted.emit("기도가 끊겼다")


## 시련: 도가 막아선 쪽에서 때리면 도가 대신 맞는다.
func hit(amount: float, push: Vector2) -> bool:
	if is_rising():
		return false
	if _do and _do.blocks_lady():
		_effects.play("steel_guard", _do.position + CHEST, 0.0, 0.8, false, false, BossDo.DARK)
		_do.hit(amount, Vector2.ZERO)
		return false
	return super(amount, push)


# --- 회복 ---

## 앞 단계의 체력까지는 돌아가지 않는다.
func mend(ratio: float) -> void:
	var cap := max_hp * Balance.PRIEST_LINES[stage]
	super(minf(ratio, maxf(cap - hp, 0.0) / max_hp))


## 둘 가운데 체력 비율이 낮은 쪽
func _weaker() -> WernaPair:
	return _do if has_do() and _do.hp / _do.max_hp < hp / max_hp else self


func _is_hurt() -> bool:
	return hp < max_hp * Balance.PRIEST_LINES[stage] - 1.0 or has_do() and _do.hp < _do.max_hp - 1.0


func _pray_need() -> int:
	return Balance.PRIEST_PRAY_HITS_TRIAL if trial else Balance.PRIEST_PRAY_HITS


## 집중 회복: 멈춰 서서 기도한다. 스킬로 맞히면 끊긴다.
func _pray() -> void:
	noted.emit("집중 회복")
	_pray_wait = Balance.PRIEST_PRAY_EVERY
	_pray_left = Balance.PRIEST_PRAY_TIME
	_pray_hits = 0
	_busy = 0.1
	_motion.wind("heal", Balance.PRIEST_PRAY_TIME)
	if trial and has_do() and _do.is_able():
		_do.start_guard()


func _step_pray(delta: float) -> void:
	if _pray_left <= 0.0:
		return
	_pray_left -= delta
	_busy = 0.1
	if _pray_left > 0.0:
		return
	_end_guard()
	_motion.land()
	var one := _weaker()
	one.mend(Balance.PRIEST_PRAY_HEAL)
	if one != self:
		_effects.play("sie_heal", one.position + CHEST)
	_busy = 0.3


func _end_guard() -> void:
	if _do:
		_do.is_guarding = false


## 광역 회복: 금빛 원 안에 선 모두가 1초마다 낫는다. 플레이어도 낫는다.
func _open_field() -> void:
	noted.emit("광역 회복")
	_field_wait = Balance.PRIEST_FIELD_EVERY
	_motion.strike("field")
	_busy = 0.5
	_field = HolyCircle.new(position, Balance.PRIEST_FIELD_RADIUS, Balance.PRIEST_FIELD_TIME + 0.05, false)
	_effects.add_child(_field)


func _step_circles(delta: float) -> void:
	for spot in _prayers.duplicate():
		spot.step(delta)
		if _is_stepped(spot):
			_prayers.erase(spot)
			weigh(0, Balance.JUDGE_PRAYER)
			_effects.play("sie_heal", spot.position + Vector2(0, -12))
			_effects.number(spot.position + Vector2(0, -26), "선 +%d" % Balance.JUDGE_PRAYER, LIGHT)
			spot.fade()
	if _field == null:
		return
	if _field.step(delta):
		_heal_field()
	if _field.left <= 0.0:
		_field.fade()
		_field = null


func _heal_field() -> void:
	for person: WernaPair in [self, _do]:
		if (person == self or has_do()) and _field.covers(person.position):
			person.mend(Balance.PRIEST_FIELD_HEAL)
	var team: Array[Fighter] = _player.company()
	for fighter in team:
		if fighter.dead or not _field.covers(fighter.position):
			continue
		var before := fighter.hp
		var amount := fighter.stats.max_hp() * Balance.PRIEST_FIELD_HEAL
		if fighter is RemotePlayer:
			(fighter as RemotePlayer).pass_heal(amount)
		else:
			fighter.heal(amount)
		if fighter.hp > before:
			_effects.number(fighter.position + Vector2(0, -34), "+" + Tally.short(ceilf(fighter.hp - before)), HEALED)


# --- 기술 고르기 ---

func _use_gimmick() -> bool:
	if _inferno_wait > 0.0:
		return false
	_inferno()
	return true


## 큰 기술, 모습 바꾸기, 회복을 먼저 살피고, 남으면 기술을 고른다.
func _use_skill() -> void:
	if _use_gimmick():
		in_gimmick = true
	elif is_calling():
		_wait = 0.1
	elif _pray_wait <= 0.0 and _is_hurt():
		_pray()
	elif stage > 0 and _field_wait <= 0.0 and _field == null:
		_open_field()
	else:
		super()


## 단계마다 쓰는 기술이 다르다. 검으로 하는 기술은 검을 쥐고 있을 때만 쓴다.
func _can_use(skill: String) -> bool:
	match skill:
		"_slash", "_wave": return stage != 1 and not has_do()
		"_breath": return stage > 0
		"_bless": return stage > 0 and _bless_wait <= 0.0
		"_gungnir": return stage == 2
	return true


func _face(way: Vector2) -> void:
	if absf(way.x) > 0.05:
		_sprite.flip_h = way.x < 0.0


# --- 기술 ---

## 전진패도: 앞을 한쪽부터 두 번 벤다.
func _slash() -> void:
	noted.emit("전진패도")
	var from := position
	var way := _aim()
	var side := -1.0 if randf() < 0.5 else 1.0
	_face(way)
	_act("slash", Balance.PRIEST_SLASH_TIME)
	for i in 2:
		var ray := way.rotated(side * Balance.PRIEST_SLASH_TILT * (1 - i * 2))
		_warn(DangerShape.arc(from, ray, Balance.PRIEST_SLASH.x, deg_to_rad(Balance.PRIEST_SLASH.y)), Balance.PRIEST_SLASH_TIME + Balance.PRIEST_SLASH_GAP * i, Balance.PRIEST_SLASH_POWER, func():
			_motion.strike("slash2" if i else "slash")
			_effects.play("sie_slash", from + CHEST, ray.angle(), Balance.PRIEST_SLASH.x / SLASH_DRAWN, false, i == 1)
			shaken.emit(2.0))


## 도[刀] 검기: 나란한 세 띠. 가운데가 먼저 지나가고 양옆이 뒤따른다.
func _wave() -> void:
	noted.emit("도[刀] 검기")
	var from := position
	var way := _aim()
	var length := Balance.PRIEST_WAVE.x
	_face(way)
	_act("wave", Balance.PRIEST_WAVE_TIME)
	for i in 3:
		var at := from + way.orthogonal() * (i - 1) * Balance.PRIEST_WAVE.y * 2.0
		var is_side := i != 1
		_warn(DangerShape.line(at, at + way * length, Balance.PRIEST_WAVE.y - 0.5), Balance.PRIEST_WAVE_TIME + (Balance.PRIEST_WAVE_GAP if is_side else 0.0), Balance.PRIEST_WAVE_POWER, func():
			_motion.strike("wave")
			_effects.play("do_wave", at + way * length / 2.0, way.angle(), length / WAVE_DRAWN, false, way.x < 0.0)
			shaken.emit(2.0))


## 신성 구현 - 봉인: 맞으면 가장 최근에 쓴 스킬이 잠긴다.
func _seal() -> void:
	noted.emit("신성 구현 - 봉인")
	var at := _player.position
	_face(position.direction_to(at))
	_act("seal", Balance.PRIEST_SEAL_TIME)
	_warn_circle(at, Balance.PRIEST_SEAL_RADIUS, Balance.PRIEST_SEAL_TIME, Balance.PRIEST_SEAL_POWER, func(): _effects.play("sie_seal", at, 0.0, Balance.PRIEST_SEAL_RADIUS / SEAL_DRAWN), func(fighter: Fighter):
		if fighter == _player and _player.last_key != "":
			sealed_key = _player.last_key
			_seal_left = Balance.PRIEST_SEAL_LOCK
			_effects.number(_player.position + Vector2(0, -44), "봉인", LIGHT, 1.2))


## 신성 브레스: 넓은 부채꼴을 한쪽 끝부터 쓸고 간다. 한 번의 브레스에는 한 번만 맞는다.
func _breath() -> void:
	noted.emit("신성 브레스")
	var from := position
	var way := _aim()
	var side := -1.0 if randf() < 0.5 else 1.0
	var steps := Balance.PRIEST_BREATH_STEPS
	var half := deg_to_rad(Balance.PRIEST_BREATH.y) / steps
	var burnt: Array[Fighter] = []
	_face(way)
	_motion.wind("breath", (Balance.PRIEST_BREATH_TIME + Balance.PRIEST_BREATH_SWEEP) * tempo)
	for i in steps:
		var ray := way.rotated(side * half * (2 * i - steps + 1))
		var time := Balance.PRIEST_BREATH_TIME + Balance.PRIEST_BREATH_SWEEP * i / (steps - 1)
		danger.warn_shape(self, DangerShape.arc(from, ray, Balance.PRIEST_BREATH.x, half), time * tempo, func(fighters: Array[Fighter]):
			_face(ray)
			_effects.play("sie_breath_gold", from + CHEST, ray.angle(), Balance.PRIEST_BREATH.x / BREATH_DRAWN)
			for fighter in fighters:
				if fighter not in burnt and _hurt([fighter] as Array[Fighter], Balance.PRIEST_BREATH_POWER):
					burnt.append(fighter)
					_burn(fighter)
			if i == steps - 1:
				_motion.land())


## 화상: 1초마다 조금씩 다친다.
func _burn(fighter: Fighter) -> void:
	_burns = _burns.filter(func(burn): return burn.fighter != fighter)
	_burns.append({"fighter": fighter, "left": Balance.PRIEST_BURN_TICKS, "wait": 1.0})


func _step_burns(delta: float) -> void:
	for burn in _burns.duplicate():
		if not is_instance_valid(burn.fighter) or burn.fighter.dead:
			_burns.erase(burn)
			continue
		burn.wait -= delta
		if burn.wait > 0.0:
			continue
		burn.wait += 1.0
		burn.left -= 1
		_effects.play("sie_burn", burn.fighter.position + Vector2(0, -9))
		burn.fighter.seep(Piece.dice(1, damage * Balance.PRIEST_BURN), self)
		if burn.left <= 0:
			_burns.erase(burn)


## 여신의 가호: 체력이 낮은 쪽을 보호막으로 감싼다.
func _bless() -> void:
	noted.emit("여신의 가호")
	_bless_wait = Balance.PRIEST_BLESS_EVERY
	_busy = 0.5
	var one := _weaker()
	one.raise_shield(Balance.PRIEST_BLESS_SHIELD, Balance.PRIEST_BLESS_TIME)
	_motion.strike("bless", one != self)
	if one != self:
		_effects.play("sie_guard", one.position + CHEST)


## 궁니르: 굵은 띠를 따라 창이 떨어지고, 꽂힌 자리에서 충격파가 퍼진다.
func _gungnir() -> void:
	noted.emit("궁니르")
	var way := _aim()
	var ends := _across(_player.position, way)
	var inner := _area.grow(-24)
	var at := _player.position.clamp(inner.position, inner.end)
	_face(way)
	_motion.wind("gungnir", Balance.PRIEST_SPEAR_TIME * tempo)
	_warn(DangerShape.line(ends[0], ends[1], Balance.PRIEST_SPEAR_HALF), Balance.PRIEST_SPEAR_TIME, Balance.PRIEST_SPEAR_POWER, func():
		_effects.play("sie_lance", ends[0].lerp(ends[1], 0.5), way.angle(), ends[0].distance_to(ends[1]) / SPEAR_DRAWN, false, way.x < 0.0)
		shaken.emit(7.0)
		danger.warn_circle(self, at, Balance.PRIEST_SHOCK_RADIUS, Balance.PRIEST_SHOCK_TIME * tempo, func(fighters: Array[Fighter]):
			_effects.wave(at, Balance.PRIEST_SHOCK_RADIUS, Sienaid.SILVER)
			shaken.emit(4.0)
			_hurt(fighters, Balance.PRIEST_SHOCK_POWER)))


## 지옥 염화: 악에서 선을 뺀 만큼 화면 전체를 태운다. 선이 악에 못지않으면 스스로 멈춘다.
func _inferno() -> void:
	noted.emit("지옥 염화")
	_inferno_wait = Balance.PRIEST_INFERNO_EVERY
	var time := Balance.PRIEST_INFERNO_TIME
	_motion.wind("inferno", time)
	var middle := _area.get_center()
	danger.warn_shape(self, DangerShape.line(Vector2(_area.position.x, middle.y), Vector2(_area.end.x, middle.y), _area.size.y / 2.0), time, _judge, true)
	var count := Balance.PRIEST_PRAYERS_TRIAL if trial else Balance.PRIEST_PRAYERS
	var turn := randf() * TAU
	var inner := _area.grow(-Balance.PRIEST_PRAYER_RADIUS - 6.0)
	for i in count:
		var far := Vector2.from_angle(turn + TAU * i / count) * randf_range(Balance.PRIEST_PRAYER_FAR.x, Balance.PRIEST_PRAYER_FAR.y)
		for flip: Vector2 in [Vector2.ONE, Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]: # 벽에 몰려 있으면 안쪽으로 뒤집어 놓는다.
			if inner.has_point(_player.position + far * flip) and not _prayers.any(func(spot): return spot.position.distance_to(_player.position + far * flip) < 40.0):
				far *= flip
				break
		var spot := HolyCircle.new((_player.position + far).clamp(inner.position, inner.end), Balance.PRIEST_PRAYER_RADIUS, time, true)
		_effects.add_child(spot)
		_prayers.append(spot)


func _judge(fighters: Array[Fighter]) -> void:
	var weight := evil - good
	evil = 0
	good = 0
	_clear_prayers()
	if weight <= 0:
		noted.emit("지옥 염화 취소")
		faith = maxi(faith - Balance.PRIEST_FAITH_LOSS, 0)
		_effects.shatter(position + Vector2(0, -40))
		_halt(Balance.PRIEST_INFERNO_HALT)
		return
	_motion.land()
	flashed.emit(LIGHT, 0.4, 0.35)
	shaken.emit(8.0)
	for i in 9:
		_effects.play("sie_inferno", _area.position + _area.size * Vector2((i % 3 + 0.5) / 3.0, (int(i / 3.0) + 0.7) / 3.0) + Vector2(randf_range(-26, 26), randf_range(-20, 20)))
	for fighter in fighters:
		_effects.play("sie_inferno", fighter.position + Vector2(0, -16))
	_hurt(fighters, Balance.PRIEST_INFERNO_POWER * weight / Balance.JUDGE_MAX)


func _clear_prayers() -> void:
	for spot in _prayers:
		spot.fade()
	_prayers.clear()


## 동작과 상관없이 다치게 한다. 누구든 맞았으면 true.
func _hurt(fighters: Array[Fighter], ratio: float) -> bool:
	var landed := false
	for fighter in fighters:
		landed = fighter.take_damage(Piece.dice(1, damage * heft(ratio) * _against(fighter)), self) or landed
	return landed


# --- 정리와 그리기 ---

func _stop() -> void:
	super()
	_pray_left = 0.0
	_end_guard()
	_clear_prayers()
	if _is_joining:
		_is_joining = false
		_form_left = 3.0
		_do.give_up()


func _leave() -> void:
	super()
	_burns.clear()
	sealed_key = ""
	if _field:
		_field.fade()
		_field = null
	scale_view.queue_free()
	for root in _roots:
		root.fade()
	_roots.clear()


## 기도를 끊기까지 남은 칸
func _draw_over() -> void:
	super()
	if _pray_left <= 0.0:
		return
	var need := _pray_need()
	for i in need:
		var at := Vector2(-need * 4.0 + i * 8.0, -76)
		_over.draw_rect(Rect2(at, Vector2(7, 7)), Color("0c0a10"))
		_over.draw_rect(Rect2(at + Vector2.ONE, Vector2(5, 5)), Color("6a5a34") if i < _pray_hits else LIGHT)

class_name BossAnastasia
extends OfficeBoss
## 아냐스타샤 볼코바: 멀찍이 서서 화살을 쏘고, 붙으면 활로 후려친 뒤 물러난다. 오래 싸울수록 숙취가 깊어져 세지지만, 심장을 겨눌 때 끊으면 처음으로 돌아간다.
## 후회의 시련에서는 체력이 다한 뒤에도 잠시 버틴다.

signal shaken(power: float)

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_anastasia.png")
const BOW := Vector2(26, -51) ## 화살이 나가는 자리. 옆을 볼 때
const DUEL_DRAWN := 78.0 ## 그림에 그려진 크기
const TIP := Color("ff4a4a")

var _sharp := false ## 집중: 다음 기술이 더 아프다.
var _sharp_now := false ## 집중이 붙은 기술을 쓰는 중
var _sober := 0.0 ## 숙취가 깊어진 시간
var _heat := -1.0 ## 심장 노리기의 예열. 음수면 겨누고 있지 않다.
var _hurt := 0.0 ## 겨누는 동안 받은 피해
var _hands: Array[Dictionary] = [] ## 나를 따라오는 붉은 줄
var _again := false ## 이번 심장 노리기 뒤에 한 번 더 겨눈다.
var _cover_wait := 0.0
var _road := 0.0 ## 시련, 돌아가는 여행길
var _last_stand := 0.0 ## 시련, 역전의 용사로 버티는 시간
var _has_stood := false


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = Balance.ABOSS_KEEP
	_skills = [_pierce, _duel, _retreat, _focus, _heart]
	_set_motion(MOVES, BossMotion.ROWS.anastasia)


func status() -> String:
	if _last_stand > 0.0:
		return "역전 %d초" % ceili(_last_stand)
	if _heat >= 0.0:
		return "심장 노리기"
	if _sharp:
		return "집중"
	return "숙취 %+d%%" % roundi(Anastasia.hangover_at(_sober) * 100.0)


func status_icon() -> String:
	return "ana_hang"


func pips() -> Vector2i:
	return Vector2i(maxi(int(_heat), 0), Balance.ABOSS_HEAT_MAX)


## 후회의 편지: 상대의 피해 주사위에서 가장 큰 눈이 가장 작은 눈이 된다.
func regrets() -> bool:
	return trial


func _passive_step(delta: float) -> void:
	if trial: # 시련에서 빨라지는 것은 기믹이 돌아오는 때뿐이다.
		_cover_wait -= delta
		delta /= Trials.boss("hurry")
	else:
		_cover_wait -= delta
	_sober += delta
	_road = maxf(_road - delta, 0.0)
	if _heat >= 0.0:
		_step_heart(delta)


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	if _last_stand > 0.0: # 기절해 있어도 버틸 수 있는 시간은 흐른다.
		_last_stand -= delta
		if _last_stand <= 0.0:
			_stop()
			hp = 0.0
			fallen.emit(false)


func _on_second() -> void:
	if trial:
		noted.emit("돌아가는 여행길")
		_road = Balance.ABOSS_ROAD_TIME


# --- 붙는 값 ---

func _against(_fighter: Fighter) -> float:
	return (1.0 + Anastasia.hangover_at(_sober)) * (1.0 + (Balance.ABOSS_FOCUS if _sharp_now else 0.0)) \
			* (1.0 + (Balance.ABOSS_ROAD if _road > 0.0 else 0.0)) * (1.0 + (Balance.ANA_TURN_POWER if _last_stand > 0.0 else 0.0))


func lose(amount: float) -> bool:
	if _last_stand > 0.0 or _has_stood: # 다 버틴 뒤에는 스스로 쓰러진다.
		return false
	if trial and not _has_stood and amount >= hp:
		_stand_up()
		return false
	if _heat >= 0.0:
		_hurt += amount
		if _hurt >= max_hp * Balance.ABOSS_HEART_BREAK and amount < hp:
			var is_down := super(amount)
			_break_heart()
			return is_down
	return super(amount)


## 역전의 용사: 체력 1로 버티며 더 세게 싸우다가 쓰러진다.
func _stand_up() -> void:
	_has_stood = true
	second = true
	hp = 1.0
	_stop()
	_stagger = 0.0
	_stun = 0.0
	_last_stand = Balance.ANA_TURN_TIME
	_wait = 0.6
	noted.emit("역전의 용사")
	_effects.wave(position + CHEST, 90.0, AnastasiaSkills.GOLD)
	shaken.emit(8.0)


func stun(time: float) -> void:
	if _last_stand <= 0.0:
		super(time)


func _stop() -> void:
	super()
	_drop_heart()
	_sharp_now = false


func _leave() -> void:
	_drop_heart()


# --- 기술 ---

func _use_skill() -> void:
	_sharp_now = _sharp
	_sharp = false
	var far := position.distance_to(_player.position)
	if far < Balance.ABOSS_NEAR and _last not in [1, 2]: # 붙으면 후려치거나 물러난다.
		_last = [1, 2].pick_random()
		if not is_locked(_skills[_last].get_method()):
			_skills[_last].call()
			return
	super()


func _face(way: Vector2) -> void:
	_sprite.flip_h = way.x < 0.0


func _muzzle(from: Vector2, way: Vector2) -> Vector2:
	return from + Vector2(signf(way.x) * BOW.x if absf(way.x) >= absf(way.y) else 0.0, BOW.y)


## 화살 한 대가 줄을 따라 끝까지 날아간다.
func _loose(from: Vector2, to: Vector2, size: float) -> void:
	var start := from + CHEST * 0.5 + from.direction_to(to) * 20.0 # 붉은 줄과 어긋나 보이지 않게 줄 위로 난다.
	var end := to + CHEST * 0.5
	var way := start.direction_to(end)
	_effects.line(start, way, start.distance_to(end), Color("ffd0c0"))
	_effects.fly("ana_bolt", start + way * AnastasiaSkills.TAIL * size, way, maxf(start.distance_to(end) - (AnastasiaSkills.TAIL + 40.0) * size, 8.0), 0.12, Color.WHITE, size)


## 집중한 뒤에는 화살촉이 붉게 빛난다.
func _glint(way: Vector2) -> void:
	if _sharp_now:
		_effects.play("ana_focus", _muzzle(position, way), 0.0, 0.7, false, false, TIP)


## 맞은 자리의 연출
func _bite(fighter: Fighter, way: Vector2, size: float, sheet := "ana_hit") -> void:
	_effects.play(sheet, fighter.position + CHEST, way.angle(), size)
	shaken.emit(4.0 * size)


## 관통샷: 긴 줄 하나. 2막에는 두 발을 잇따라 쏜다.
func _pierce() -> void:
	noted.emit("관통샷")
	for i in 2 if second else 1:
		_after(i * (Balance.ABOSS_SHOT_TIME + 0.12), _pierce_one)


func _pierce_one() -> void:
	var from := position
	var way := _aim()
	_face(way)
	_glint(way)
	_act("shot", Balance.ABOSS_SHOT_TIME)
	var to := from + way * Balance.ABOSS_SHOT.x
	_warn(DangerShape.line(from, to, Balance.ABOSS_SHOT.y), Balance.ABOSS_SHOT_TIME, Balance.ABOSS_SHOT_POWER, func():
		_loose(from, to, 1.1)
		shaken.emit(3.0), func(fighter: Fighter): _bite(fighter, way, 1.0))


## 일대일 결투: 활로 두 번 후려친다. 맞으면 급소가 드러난다.
func _duel() -> void:
	noted.emit("일대일 결투")
	for i in 2:
		_after(i * (Balance.ABOSS_DUEL_TIME * 0.75), func():
			var way := _aim()
			var from := _inside(position + way * clampf(position.distance_to(_player.position) - 26.0, 0.0, Balance.ABOSS_DUEL_STEP))
			_face(way)
			_dash(from, 200.0)
			_act("duel2" if i == 1 else "duel", Balance.ABOSS_DUEL_TIME)
			_warn(DangerShape.arc(from, way, Balance.ABOSS_DUEL.x, deg_to_rad(Balance.ABOSS_DUEL.y)), Balance.ABOSS_DUEL_TIME, Balance.ABOSS_DUEL_POWER, func():
				_motion.strike("duel2" if i == 1 else "duel")
				_effects.play("ana_duel", from + CHEST * 0.5, way.angle(), Balance.ABOSS_DUEL.x / DUEL_DRAWN, false, (way.x < 0.0) != (i == 1))
				shaken.emit(3.0 + 2.0 * i), func(fighter: Fighter):
					_bite(fighter, way, 1.0, "ana_cut_hit")
					_expose(fighter)))


func _expose(fighter: Fighter) -> void:
	if fighter == _player:
		_player.anastasia.expose()


func _inside(at: Vector2) -> Vector2:
	return at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))


## 물러나며 쏘기: 뒤로 뛰며 짧은 줄 셋
func _retreat() -> void:
	noted.emit("물러나며 쏘기")
	var way := _aim()
	var from := _inside(position - way * Balance.ABOSS_BACK_STEP)
	_face(way)
	_dash(from, 260.0)
	_glint(way)
	_act("support", Balance.ABOSS_BACK_TIME)
	for i in 3:
		var ray := way.rotated(deg_to_rad(Balance.ABOSS_BACK_SPREAD) * (i - 1))
		var to := from + ray * Balance.ABOSS_BACK.x
		_warn(DangerShape.line(from, to, Balance.ABOSS_BACK.y), Balance.ABOSS_BACK_TIME, Balance.ABOSS_BACK_POWER, func():
			_loose(from, to, 0.8)
			if i == 1:
				shaken.emit(2.5), func(fighter: Fighter): _bite(fighter, ray, 0.7))


## 집중: 멈춰서 시가를 고쳐 문다. 다음 기술이 더 아프다.
func _focus() -> void:
	noted.emit("집중")
	_act("focus", Balance.ABOSS_FOCUS_TIME * 0.5)
	_after(Balance.ABOSS_FOCUS_TIME * 0.5, func():
		_motion.land()
		_effects.play("ana_focus", position + Vector2(0, -20)))
	_after(Balance.ABOSS_FOCUS_TIME, func():
		_sharp = true
		_sharp_now = false
		_wait = minf(_wait, 0.4))


# --- 심장 노리기 ---

## 붉은 줄이 나를 따라오고 예열이 쌓인다. 예열이 쌓이면 줄이 늘어난다.
func _heart() -> void:
	noted.emit("심장 노리기")
	_again = second
	_take_aim(0.0)


func _take_aim(heat: float) -> void:
	_drop_heart()
	_heat = heat
	_hurt = 0.0
	_motion.play("heartaim", 0.8)


func _roads(way: Vector2) -> Array[Vector2]:
	var count := 1 if _heat < Balance.ABOSS_HEAT_TWO else 2 if _heat < Balance.ABOSS_HEAT_MAX else 3
	var ways: Array[Vector2] = []
	for i in count:
		ways.append(way.rotated(deg_to_rad(Balance.ABOSS_HEART_SPREAD) * (i - (count - 1) / 2.0)))
	return ways


func _heart_line(way: Vector2) -> DangerShape:
	return DangerShape.line(position, position + way * Balance.ABOSS_HEART.x, Balance.ABOSS_HEART.y)


func _step_heart(delta: float) -> void:
	_busy = maxf(_busy, 0.2)
	var before := int(_heat)
	_heat = minf(_heat + delta / tempo, Balance.ABOSS_HEAT_MAX)
	var way := _aim()
	_face(way)
	if int(_heat) > before:
		_effects.play("ana_focus", _muzzle(position, way), 0.0, 0.5, false, false, TIP)
	if _heat >= Balance.ABOSS_HEAT_MAX:
		_fire_heart(way)
		return
	var ways := _roads(way)
	while _hands.size() < ways.size():
		_hands.append(danger.add_moving(_heart_line(way)))
	for i in ways.size():
		_hands[i].shape = _heart_line(ways[i])


## 줄이 멈추고, 한 박자 뒤 화살이 꿰뚫는다.
func _fire_heart(way: Vector2) -> void:
	var ways := _roads(way)
	_drop_heart()
	var from := position
	_act("heart", Balance.ABOSS_HEART_TIME)
	for i in ways.size():
		var ray := ways[i]
		var to := from + ray * Balance.ABOSS_HEART.x
		_warn(DangerShape.line(from, to, Balance.ABOSS_HEART.y), Balance.ABOSS_HEART_TIME, Balance.ABOSS_HEART_POWER, func():
			_loose(from, to, 1.5)
			if i == 0:
				shaken.emit(8.0), func(fighter: Fighter): _bite(fighter, ray, 1.0, "ana_heart_hit"))
	if _again:
		_again = false
		_after(Balance.ABOSS_HEART_TIME + 0.4, func(): _take_aim(Balance.ABOSS_HEAT_TWO))


func _drop_heart() -> void:
	_heat = -1.0
	for hand in _hands:
		danger.remove_moving(hand)
	_hands.clear()


## 겨누는 동안 충분히 때렸다.
func _break_heart() -> void:
	if _stagger > 0.0: # 이 한 방에 흐트러졌으면 이미 멈췄다.
		_sober = 0.0
		return
	noted.emit("조준이 끊겼다")
	_again = false
	_sober = 0.0
	_effects.play("ana_cut_hit", position + CHEST, 0.0, 1.2)
	shaken.emit(5.0)
	_drop_heart()
	stun(Balance.ABOSS_HEART_STUN)


# --- 원호 사격 ---

## 몹의 공격이 떨어졌다. 나를 맞혔으면 그 자리로 화살이 날아온다.
func on_mob_struck(attacker: Enemy, is_hit: Callable) -> void:
	if attacker == self or attacker.is_boss or attacker.is_thing or _cover_wait > 0.0 or not is_able() or _player.dead or _player.is_hidden() or not is_hit.call(_player.position):
		return
	_cover_wait = Balance.ANA_COVER_REST
	noted.emit("원호 사격")
	var from := position
	var at := _player.position
	if not is_casting():
		_face(from.direction_to(at))
		_act("support", Balance.ABOSS_COVER_TIME)
	_warn_circle(at, Balance.ABOSS_COVER, Balance.ABOSS_COVER_TIME, Balance.ABOSS_COVER_POWER, func():
		_loose(from, at, 0.8)
		_effects.play("ana_hit", at + CHEST * 0.5, from.angle_to_point(at), 0.8))

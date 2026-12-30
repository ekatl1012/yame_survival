class_name BossTimje
extends OfficeBoss
## 팀제: 빠르게 다가와 베고, 모은 기만큼 크게 이어 벤다. 고대 영혼의 목소리에 휘둘려 가끔 엉뚱한 쪽을 베고, 때때로 어디선가 목소리가 들리면 그쪽으로 달려가 날뛴다.
## 체력이 절반 아래면 불반의 파편이 발현한다.

signal shaken(power: float)
signal strayed(shape: DangerShape, damage: float) ## 피아를 가리지 못한 공격이 떨어졌다. 옆의 몹도 다친다.

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_timje.png")
## 그림에 그려진 크기
const MAK_DRAWN := 62.0
const MAGI_DRAWN := 240.0

var charge := 0 ## 기
var _is_lost := false ## 이번 기술은 피아를 가리지 못한다.
var _is_gathering := false ## 모으며베기를 예고하는 중
var _hurt := 0.0 ## 그동안 받은 피해
var _slip := 0.0 ## 마력베기: 비켜서는 동안 맞지 않는다.
var _shield := 0.0 ## 혈류 전환의 보호막
var _shield_most := 1.0
var _flow_wait := Balance.TBOSS_FLOW_EVERY * 0.6
var _voice_wait := Balance.TBOSS_CALL_EVERY * 0.5 ## 다음 목소리가 들릴 때까지
var _is_raving := false ## 목소리를 쫓아 날뛰는 중
var _shard := 0.0 ## 불반의 파편이 남은 시간
var _shard_rest := 0.0
var _shard_cost := 0.0
var _tired := 0.0 ## 지친 동안 더 아프게 맞는다.
var _still := 0.0 ## 시련, 현상 유지: 상대의 아이템 효과가 멈춘 시간
var _aura := TimjeSkills.make_aura()


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 56.0
	_skills = [_mak, _gather, _burst, _magi, _lance]
	if trial:
		_still = Balance.TBOSS_STILL
	add_child(_aura)
	_set_motion(MOVES, BossMotion.ROWS.timje)


func status() -> String:
	if _shield > 0.0:
		return "혈류 전환 %d%%" % ceili(_shield / _shield_most * 100.0)
	if _still > 0.0:
		return "현상 유지 %d초" % ceili(_still)
	if _is_raving:
		return "목소리"
	if _tired > 0.0:
		return "지침"
	return "불반 %d초" % ceili(_shard) if _shard > 0.0 else ""


func status_icon() -> String:
	return "tj_charge"


func pips() -> Vector2i:
	return Vector2i(charge, Balance.TBOSS_CHARGE_MAX)


func stride() -> float:
	return super() * Balance.TBOSS_SPEED * (1.0 + (Balance.TBOSS_SHARD_SPEED if _shard > 0.0 else 0.0))


## 현상 유지: 상대의 아이템 효과가 멈춰 있는지
func stills() -> bool:
	return _still > 0.0


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	_aura.visible = _shard > 0.0
	_aura.frame = int(_time * 10.0) % TimjeSkills.AURA_FRAMES


func _passive_step(delta: float) -> void:
	_flow_wait -= delta
	_voice_wait -= delta
	if trial: # 시련에서 빨라지는 것은 기믹이 돌아오는 때뿐이다.
		delta /= Trials.boss("hurry")
	_still = maxf(_still - delta, 0.0)
	_slip = maxf(_slip - delta, 0.0)
	_tired = maxf(_tired - delta, 0.0)
	if _shard > 0.0:
		_shard -= delta
		_shard_cost -= delta
		if _shard_cost <= 0.0:
			_shard_cost += Balance.TBOSS_SHARD_EVERY
			_spend(Balance.TBOSS_SHARD_COST)
		if _shard <= 0.0:
			_shard = 0.0
			_shard_rest = Balance.TBOSS_SHARD_REST
			_tired = Balance.TBOSS_TIRED
			noted.emit("불반의 파편ㅡ꺼짐")
	elif second:
		_shard_rest -= delta
		if _shard_rest <= 0.0:
			_kindle()


## 체력이 절반 아래로 내려가 흐트러졌다가 일어선다.
func _on_second() -> void:
	_kindle()


func _kindle() -> void:
	noted.emit("불반의 파편")
	_shard = Balance.TBOSS_SHARD_TIME
	_shard_cost = Balance.TBOSS_SHARD_EVERY
	_effects.play("tj_shard", position + CHEST)
	shaken.emit(4.0)
	if not is_casting():
		_motion.strike("shard")


# --- 붙는 값 ---

func _against(_fighter: Fighter) -> float:
	return (1.0 + (Balance.TBOSS_SHARD_POWER if _shard > 0.0 else 0.0)) * (1.0 + (Balance.TBOSS_VOICE_POWER if trial and _is_lost else 0.0))


func reduce(amount: float) -> float:
	return super(amount) * (1.0 + (Balance.TBOSS_TIRED_TAKEN if _tired > 0.0 else 0.0))


func dodges() -> bool:
	return _slip > 0.0 and is_able()


## 스스로 체력을 잃는다. 이것으로는 쓰러지지도 흐트러지지도 않는다.
func _spend(ratio: float) -> void:
	hp = maxf(hp - max_hp * ratio, minf(hp, max_hp * (0.02 if second else second_line)))


func lose(amount: float) -> bool:
	if _is_gathering:
		_hurt += amount
	if _shield > 0.0:
		var blocked := minf(_shield, amount)
		_shield -= blocked
		amount -= blocked
		if _shield <= 0.0:
			_break_shield()
	return super(amount)


func _stop() -> void:
	super()
	_shield = 0.0
	_slip = 0.0
	_is_gathering = false
	_is_raving = false
	_is_lost = false


# --- 고대 영혼의 목소리 ---

## 기술을 쓸 때마다 피아를 가리는지 정한다.
func _use_skill() -> void:
	_is_lost = false
	if _use_gimmick():
		in_gimmick = true
		return
	_is_lost = randf() < (Balance.TBOSS_VOICE_TRIAL if trial else Balance.TBOSS_VOICE)
	if _is_lost:
		noted.emit("고대 영혼의 목소리")
		_effects.play("tj_voice", position + Vector2(0, -34), 0.0, 0.5)
	if not _is_lost and _last != 4 and position.distance_to(_player.position) > Balance.TBOSS_LANCE_FAR and not is_locked("_lance"):
		_last = 4
		_lance()
		return
	super()


func _aim() -> Vector2:
	return Vector2.from_angle(randf() * TAU) if _is_lost else super()


## 예고하고 때린다. 피아를 가리지 못하는 공격이면 옆의 몹도 다친다.
func _swing(shape: DangerShape, time: float, ratio: float, show: Callable, after := Callable()) -> void:
	var is_stray := _is_lost
	_warn(shape, time, ratio, func():
		show.call()
		if is_stray:
			strayed.emit(shape, damage * ratio), after)


func _face(way: Vector2) -> void:
	_sprite.flip_h = way.x < 0.0


func _use_gimmick() -> bool:
	if _voice_wait <= 0.0:
		_hear()
	elif _flow_wait <= 0.0:
		_flow()
	else:
		return false
	return true


## 목소리: 멈춰 서서 귀를 기울이다가, 목소리가 들린 곳으로 달려가며 닥치는 대로 벤다. 마치면 지쳐서 틈이 난다.
func _hear() -> void:
	noted.emit("어디선가 목소리가 들린다")
	_voice_wait = Balance.TBOSS_CALL_EVERY
	_is_raving = true
	var from := position
	var to := from
	for i in 8: # 너무 가까운 곳이면 다시 고른다.
		to = _inside(from + Vector2.from_angle(randf() * TAU) * Balance.TBOSS_CALL_FAR)
		if to.distance_to(from) > Balance.TBOSS_CALL_FAR * 0.6:
			break
	_face(to - from)
	_motion.play("voice", Balance.TBOSS_CALL_TIME)
	for i in 3:
		_after(i * Balance.TBOSS_CALL_TIME / 3.0 / tempo, func(): _effects.play("tj_voice", to))
	var count := Balance.TBOSS_RAVE_COUNT + (2 if second else 0)
	var start := Balance.TBOSS_CALL_TIME / tempo
	for i in count:
		_after(start + i * Balance.TBOSS_RAVE_TIME, _rave.bind(i, from.lerp(to, (i + 1.0) / count)))
	_after(start + count * Balance.TBOSS_RAVE_TIME, func():
		_is_lost = true
		_act("burst", Balance.TBOSS_RAVE_END)
		_swing(DangerShape.circle(to, Balance.TBOSS_RAVE_REACH.y), Balance.TBOSS_RAVE_END, Balance.TBOSS_GI_POWER, func():
			for turn in 3:
				_effects.play("tj_gi", to + CHEST * 0.5, TAU * turn / 3.0, Balance.TBOSS_RAVE_REACH.y / TimjeSkills.GI_DRAWN)
			shaken.emit(6.0)
			_is_raving = false
			noted.emit("지침")
			_tired = Balance.TBOSS_TIRED
			_busy = maxf(_busy, Balance.TBOSS_TIRED)))


func _rave(turn: int, at: Vector2) -> void:
	_is_lost = true
	_dash(at, 420.0)
	var way := _aim()
	_face(way)
	_act(["cut", "cut2", "cut3"][turn % 3], Balance.TBOSS_RAVE_TIME)
	_swing(DangerShape.arc(at, way, Balance.TBOSS_RAVE_REACH.x, deg_to_rad(80)), Balance.TBOSS_RAVE_TIME, Balance.TBOSS_MAK_POWER, func():
		_effects.play("tj_cut" + ["", "2", "3"][turn % 3], at + CHEST * 0.5, way.angle(), Balance.TBOSS_RAVE_REACH.x / MAK_DRAWN, false, way.x < 0.0)
		shaken.emit(2.0))


# --- 혈류 전환 ---

## 보호막을 두르고 4초를 버틴다. 깨면 기절하고, 못 깨면 기가 가득 찬다.
func _flow() -> void:
	noted.emit("혈류 전환")
	_flow_wait = Balance.TBOSS_FLOW_EVERY
	_spend(Balance.TBOSS_FLOW_COST)
	_shield_most = max_hp * Balance.TBOSS_FLOW_SHIELD
	_shield = _shield_most
	_motion.play("guard", 0.8)
	for i in 5:
		_after(i * Balance.TBOSS_FLOW_TIME / 5.0 / tempo, func(): _effects.play("tj_flow", position + CHEST))
	_after(Balance.TBOSS_FLOW_TIME / tempo, func():
		_shield = 0.0
		charge = Balance.TBOSS_CHARGE_MAX
		_motion.stop()
		noted.emit("기가 가득 찼다"))


func _break_shield() -> void:
	noted.emit("보호막이 깨졌다")
	_effects.play("tj_echo", position + CHEST, 0.0, 1.6)
	shaken.emit(4.0)
	stun(Balance.TBOSS_FLOW_STOP)


# --- 기술 ---

func _inside(at: Vector2) -> Vector2:
	return at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))


## 막베기: 한 걸음씩 다가오며 세 번
func _mak() -> void:
	noted.emit("막베기")
	for i in 3:
		_after(i * (Balance.TBOSS_MAK_TIME + 0.08), _mak_cut.bind(i))


func _mak_cut(turn: int) -> void:
	var way := _aim()
	_face(way)
	_act(["cut", "cut2", "cut3"][turn], Balance.TBOSS_MAK_TIME)
	var from := _inside(position + way * Balance.TBOSS_MAK_STEP) if _is_lost else _inside(position + way * clampf(position.distance_to(_player.position) - 26.0, 0.0, Balance.TBOSS_MAK_STEP))
	_dash(from, 160.0)
	_swing(DangerShape.arc(from, way, Balance.TBOSS_MAK.x, deg_to_rad(Balance.TBOSS_MAK.y)), Balance.TBOSS_MAK_TIME, Balance.TBOSS_MAK_POWER, func():
		_effects.play("tj_cut" + ["", "2", "3"][turn], from + CHEST * 0.5, way.angle(), Balance.TBOSS_MAK.x / MAK_DRAWN, false, way.x < 0.0))


## 모으며베기: 두 번 베고 기를 얻는다. 예고하는 동안 충분히 때리면 얻지 못한다.
func _gather() -> void:
	noted.emit("모으며베기")
	_is_gathering = true
	_hurt = 0.0
	var from := position
	for i in 2:
		_after(i * 0.45, func():
			var way := _aim()
			_face(way)
			_act("charge2" if i == 1 else "charge", Balance.TBOSS_CHARGE_TIME if i == 0 else 0.6)
			_swing(DangerShape.arc(from, way, Balance.TBOSS_CHARGE.x, deg_to_rad(Balance.TBOSS_CHARGE.y)), Balance.TBOSS_CHARGE_TIME, Balance.TBOSS_CHARGE_POWER, func():
				_motion.strike("charge2" if i == 1 else "charge")
				_effects.play("tj_charge", from + CHEST * 0.5, way.angle(), Balance.TBOSS_CHARGE.x / TimjeSkills.CHARGE_DRAWN, false, (way.x < 0.0) != (i == 1))
				if i == 1:
					_take_charge()))


func _take_charge() -> void:
	_is_gathering = false
	if _hurt >= max_hp * Balance.TBOSS_CHARGE_BREAK:
		noted.emit("기를 놓쳤다")
		return
	charge = mini(charge + 2, Balance.TBOSS_CHARGE_MAX)


## 기써베기: 기를 2씩 써서 한 번에서 세 번까지. 벨 때마다 나를 향해 돈다.
func _burst() -> void:
	noted.emit("기써베기")
	var count := 1 + charge / 2
	charge = charge % 2
	for i in count:
		_after(i * (Balance.TBOSS_GI_TIME + 0.1), func():
			var from := position
			var way := _aim()
			_face(way)
			_act("burst2" if i % 2 == 1 else "burst", Balance.TBOSS_GI_TIME)
			_swing(DangerShape.arc(from, way, Balance.TBOSS_GI.x, deg_to_rad(Balance.TBOSS_GI.y)), Balance.TBOSS_GI_TIME, Balance.TBOSS_GI_POWER, func():
				_effects.play("tj_gi", from + CHEST * 0.5, way.angle(), Balance.TBOSS_GI.x / TimjeSkills.GI_DRAWN, false, (way.x < 0.0) != (i % 2 == 1))
				shaken.emit(4.0)))


## 마력베기: 옆으로 비켜선 뒤 긴 줄 모양으로 가른다. 비켜서는 동안 맞지 않는다.
func _magi() -> void:
	noted.emit("마력베기")
	var side: Vector2 = _aim().orthogonal() * [-1.0, 1.0].pick_random()
	var from := _inside(position + side * Balance.TBOSS_MAGI_SLIP)
	_slip = Balance.TBOSS_MAGI_SLIP_TIME
	_dash(from, 300.0)
	var way := _aim() if _is_lost else from.direction_to(_player.position)
	if way == Vector2.ZERO:
		way = Vector2.DOWN
	_face(way)
	_act("arts", Balance.TBOSS_MAGI_TIME)
	var to := from + way * Balance.TBOSS_MAGI.x
	_swing(DangerShape.line(from, to, Balance.TBOSS_MAGI.y), Balance.TBOSS_MAGI_TIME, Balance.TBOSS_MAGI_POWER, func():
		_show_line("tj_ray", from + CHEST * 0.5, to + CHEST * 0.5, MAGI_DRAWN, true)
		shaken.emit(2.0))


## 선혈의 창: 자기 체력을 조금 쓰고 창 셋을 차례로 던진다.
func _lance() -> void:
	noted.emit("선혈의 창")
	_spend(Balance.TBOSS_LANCE_COST)
	_effects.play("tj_flow", position + CHEST)
	for i in 3:
		_after(i * Balance.TBOSS_LANCE_GAP, func():
			var from := position
			var way := _aim()
			_face(way)
			if i == 0:
				_act("lance", Balance.TBOSS_LANCE_TIME)
			_swing(DangerShape.line(from, from + way * Balance.TBOSS_LANCE.x, Balance.TBOSS_LANCE.y), Balance.TBOSS_LANCE_TIME, Balance.TBOSS_LANCE_POWER, func():
				_motion.strike("lance")
				_effects.fly("tj_lance", from + CHEST * 0.5, way, Balance.TBOSS_LANCE.x, 0.22), _jolt))


## 시련, 오리지늄 파장 충격: 창에 맞으면 잠시 더 아프게 맞는다.
func _jolt(fighter: Fighter) -> void:
	if trial and fighter == _player:
		_player.timje.shock()

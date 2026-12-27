class_name BossTaehyeon
extends OfficeBoss
## 이태현: 제 피를 깎아 혈마법을 쓰고, 물어서 되찾는다. 기술이 빗나갈수록 스스로 약해진다.

signal shaken(power: float)
signal flashed(color: Color, time: float, power: float)
signal pooled(pool: Node2D) ## 바닥에 피 웅덩이를 놓는다.

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_taehyeon.png")
const BLOOD := Color("c83040")
const BLEED := 0.8 ## 혈창에 맞으면 흘리는 피(공격력의 배수)
const BLEED_TIME := 3.0
const LANCE := Vector2(150, 9) ## 길이, 폭의 절반
const LANCE_TIME := 0.5
const SWEEP := Vector2(88, 55) ## 거리, 각도의 절반
const SWEEP_TIME := 0.72
const BITE_RADIUS := 38.0
const BITE_TIME := 0.8
const BITE_HEAL := 0.04
const BITE_MISS := 1.5 ## 흡혈이 빗나가면 멈춰 있는 시간
const THORN := Vector2(180, 13)
const THORN_TIME := 0.62
const THORN_COST := 0.01
const VEIL_COST := 0.03
const VEIL_SHIELD := 0.05 ## 장막의 보호막(최대 체력의 비율)
const VEIL_TIME := 4.0
const VEIL_WARN := 1.1
const VEIL_RADIUS := 84.0
const VEIL_STUN := 2.0
const CHAIN_WIDTH := 9.0
const CHAIN_TIME := 0.7
const RAIN_COST := 0.02
const RAIN_COUNT := 6
const RAIN_GAP := 0.38
const RAIN_RADIUS := 25.0
const RAIN_TIME := 0.8
const STEAL_TIME := 8.0
const STEAL_HITS := 5
const UNBROKEN_SHIELD := 0.1
const UNBROKEN_HASTE := 0.8
const DON_LINE := 0.3
const DON_CHARGES := 3
const DON_TIME := 1.0
const DON_WIDTH := 17.0
const DON_SPEED := 1300.0
const DON_REST := 3.0
## 꿈의 시련
const POOL_TIME := 8.0
const POOL_HEAL := 0.015
const POOL_RIPE := 1.5 ## 웅덩이가 생기고 이만큼 지나면 밟으러 간다.
const ALLURE_TIME := 1.0
const ALLURE_LOOK := 0.5 ## 바라보는 쪽과 이태현의 방향이 이보다 비슷하면 마주 본 것
const CHARM_TIME := 2.0
const MIMIC_LINES: Array[float] = [0.7, 0.4] ## 흉내의 단계가 오르는 체력
const MIMIC_REACH := 1.2
const MIMIC_DASH := 120.0
const WINGS_BEATS := 3
const WINGS_FEATHERS := 12
const WINGS_TIME := 1.0
const WINGS_REST := 4.0
const WINGS_HURT := 1.3
const WINGS_HEIGHT := 30.0
const RISE_SHIELD := 0.15
const RISE_TIME := 10.0
const RISE_HEAL := 0.2

var stolen_key := "" ## 능력 흡수로 훔친 스킬의 칸

var _stolen_left := 0.0
var _stolen_hits := 0
var _shield := 0.0
var _shield_full := 1.0
var _shield_kind := "" ## veil, unbroken, rise
var _shield_left := 0.0
var _has_done_don := false
var _look := {} ## 마주 보고 있으면 플레이어의 발밑에 뜨는 붉은 자리
var _look_left := 0.0
var _has_flown := false
var _height := 0.0 ## 떠 있는 높이
var _rises := 0.0
var _fallen := 0.0 ## 날개가 녹아 떨어진 뒤 멈춰 있는 시간
var _has_risen := false
var _pools: Array[BloodPool] = []


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 72.0
	skill_interval = 1.55
	_skills = [_lance, _bite, _thorn, _veil, _chains, _rain]
	_set_motion(MOVES, BossMotion.ROWS.taehyeon)


func _trial_skills() -> Array[Callable]:
	return [_allure]


func status() -> String:
	return "%d" % ceili(_shield_left) if _shield > 0.0 else ""


func status_icon() -> String:
	return "blood_shield"


# --- 피 ---

## 혈마법에 제 체력을 쓴다. 시련에서는 그 자리에 피 웅덩이가 남는다.
func _spend(ratio: float) -> void:
	hp = maxf(hp - max_hp * ratio, 1.0)
	_effects.play("blood_spill", position + CHEST)
	if trial:
		var pool := BloodPool.new()
		pool.position = position + Vector2.from_angle(randf() * TAU) * randf_range(50.0, 90.0)
		pool.position = pool.position.clamp(_area.position + Vector2(24, 34), _area.end - Vector2(24, 12))
		_pools.append(pool)
		pooled.emit(pool)


func _wound(fighter: Fighter) -> void:
	if fighter == _player:
		_player.add_bleed(_player.beside_blow(damage * BLEED), BLEED_TIME)


func _reach() -> float:
	return MIMIC_REACH if trial and hp < max_hp * MIMIC_LINES[0] else 1.0


## 찌르고, 찌르고, 휩쓴다.
func _lance() -> void:
	for i in 2:
		_after(i * (LANCE_TIME + 0.08), _stab)
	_after(2 * (LANCE_TIME + 0.08), _sweep)


func _stab() -> void:
	var from := position
	var way := _aim()
	var length := LANCE.x * _reach()
	_act("stab", LANCE_TIME)
	_warn(DangerShape.line(from, from + way * length, LANCE.y), LANCE_TIME, 1.8, func(): _effects.play("blood_lance", from + CHEST, way.angle(), length / 112.0), _wound)


func _sweep() -> void:
	var from := position
	var way := _aim()
	var radius := SWEEP.x * _reach()
	_act("sweep", SWEEP_TIME)
	_warn(DangerShape.arc(from, way, radius, deg_to_rad(SWEEP.y)), SWEEP_TIME, 2.2, func():
		_effects.play("blood_sweep", from + CHEST, way.angle(), radius / 52.0)
		if trial and hp < max_hp * MIMIC_LINES[1]: # 휩쓸고 나서 한 번 더 꿰뚫는다.
			_rush(MIMIC_DASH), _wound)


func _rush(length: float) -> void:
	var from := position
	var to := from + _aim() * length
	_act("charge", 0.7)
	_warn(DangerShape.line(from, to, 11.0), 0.7, 1.8, func():
		_effects.play("blood_dash", from + CHEST, from.angle_to_point(to), length / 60.0)
		_dash(to, 700.0), _wound)


## 달려들어 문다. 맞히면 회복하고 스킬 하나를 훔친다. 빗나가면 빈틈이 생긴다.
func _bite() -> void:
	noted.emit("흡혈")
	_act("bite", BITE_TIME)
	var at := _player.position
	var way := _aim()
	var bitten := [false]
	danger.warn_circle(self, at, BITE_RADIUS, BITE_TIME * tempo, func(fighters: Array[Fighter]):
		_dash(at - way * 20.0, 900.0)
		_strike_down(fighters, 2.4, func(): _effects.play("blood_bite", at + Vector2(0, -12), 0.0, 1.2), func(_fighter: Fighter): bitten[0] = true)
		if bitten[0]:
			hp = minf(hp + max_hp * BITE_HEAL, max_hp)
			_effects.number(position + Vector2(0, -56), "+", BLOOD, 0.8, 32)
			_steal()
		else:
			_busy = maxf(_busy, BITE_MISS))


## 가시 세 갈래. 갈래 사이가 비어 있다.
func _thorn() -> void:
	_spend(THORN_COST)
	_act("thorn", THORN_TIME)
	var from := position
	var way := _aim()
	for i in 3:
		var ray := way.rotated((i - 1) * 0.75)
		_warn(DangerShape.arc(from, ray, THORN.x, deg_to_rad(THORN.y)), THORN_TIME, 2.0, func():
			for k in 3:
				_effects.play("blood_spear", from + ray * (50.0 + k * 52.0) + Vector2(0, -34)))


## 사방으로 뻗는 사슬 네 줄. 맞으면 끌려가 혈창까지 이어진다.
func _chains() -> void:
	_act("chain", CHAIN_TIME)
	var from := position
	var way := _aim()
	for i in 4:
		var ends := _across(from, way.rotated(i * PI / 4.0))
		_warn(DangerShape.line(ends[0], ends[1], CHAIN_WIDTH), CHAIN_TIME, 1.6, Callable(), func(fighter: Fighter):
			if fighter != _player:
				return
			_player.dash(from + _player.position.direction_to(from) * -34.0 - _player.position, 0.2)
			_after(0.3, _stab))
	_after(CHAIN_TIME, func(): _effects.play("blood_chain", from + CHEST, way.angle() - 0.2, 1.5))


## 창의 비: 여섯 번, 그때그때 플레이어의 발밑을 노린다.
func _rain() -> void:
	noted.emit("창의 비")
	_act("rain", RAIN_TIME)
	_spend(RAIN_COST)
	for i in RAIN_COUNT:
		_after(i * RAIN_GAP, func():
			var at := _player.position
			_warn_circle(at, RAIN_RADIUS, RAIN_TIME, 1.6, func():
				_motion.strike("rain")
				_effects.play("blood_spear", at + Vector2(0, -34))))


# --- 보호막 ---

## 장막: 4초 안에 깨지 못하면 둘레가 터지고, 깨면 기절한다.
func _veil() -> void:
	if _shield > 0.0:
		_thorn()
		return
	noted.emit("장막")
	_spend(VEIL_COST)
	_effects.play("blood_veil", position + CHEST, 0.0, 1.3)
	_raise(VEIL_SHIELD, VEIL_TIME, "veil")
	_motion.strike("veil")
	_busy = 0.4


func _raise(ratio: float, time: float, kind: String) -> void:
	_shield_full = max_hp * ratio
	_shield = _shield_full
	_shield_left = time
	_shield_kind = kind
	queue_redraw()


func _drop_shield() -> void:
	_shield = 0.0
	_shield_kind = ""
	queue_redraw()


func _step_shield(delta: float) -> void:
	if _shield <= 0.0:
		return
	var before := _shield_left
	_shield_left -= delta
	if _shield_kind == "veil":
		var line := VEIL_WARN * tempo
		if before > line and _shield_left <= line:
			if not is_casting(): # 다른 기술을 쓰는 중이면 그 동작을 끊지 않는다.
				_act("veil", VEIL_WARN)
			_warn_circle(position, VEIL_RADIUS, VEIL_WARN, 2.6, func():
				_effects.play("blood_burst", position + CHEST, 0.0, VEIL_RADIUS / 60.0)
				shaken.emit(4.0))
	if _shield_left > 0.0:
		return
	if _shield_kind == "rise":
		hp = minf(hp + max_hp * RISE_HEAL, max_hp)
		noted.emit("체력 회복")
	_drop_shield()


func _break_shield() -> void:
	var kind := _shield_kind
	_drop_shield()
	_effects.shatter(position + CHEST)
	if kind == "veil":
		noted.emit("장막이 깨졌다")
		stun(VEIL_STUN)


func lose(amount: float) -> bool:
	if _shield > 0.0:
		_shield -= amount
		if _shield > 0.0:
			queue_redraw()
			return false
		amount = -_shield
		_break_shield()
	if trial and not _has_risen and hp - amount <= 0.0:
		_rise_again()
		return false
	return super(amount)


## 꺾이지 않는 마음: 쓰러질 피해를 받고도 한 번 일어선다.
func _rise_again() -> void:
	_has_risen = true
	hp = 1.0
	_stop()
	_land()
	noted.emit("꺾이지 않는 마음")
	flashed.emit(Color("6c0c18"), 0.35, 0.5)
	_raise(RISE_SHIELD, RISE_TIME, "rise")


func hit(amount: float, push: Vector2) -> bool:
	if stolen_key != "":
		_stolen_hits += 1
		if _stolen_hits >= STEAL_HITS:
			_give_back()
	return super(amount, push)


func resist(is_magic: bool) -> float:
	return super(is_magic) * (WINGS_HURT if _fallen > 0.0 else 1.0)


# --- 능력 흡수 ---

func _steal() -> void:
	if stolen_key != "":
		return
	var keys := ["skill_q", "skill_e", "skill_r"].filter(func(key): return not _player.skill_on(key).is_empty())
	if keys.is_empty():
		return
	stolen_key = keys.pick_random()
	_stolen_left = STEAL_TIME
	_stolen_hits = 0
	noted.emit("능력 흡수")


func _give_back() -> void:
	stolen_key = ""


# --- 때가 되면 ---

func _on_second() -> void:
	noted.emit("꺾이지 않는 마음")
	_raise(UNBROKEN_SHIELD, 10.0, "unbroken")


func _next_wait() -> float:
	return super() * (UNBROKEN_HASTE if _shield_kind == "unbroken" else 1.0)


func _use_gimmick() -> bool:
	if trial and second and not _has_flown:
		_has_flown = true
		_fly()
		return true
	if hp < max_hp * DON_LINE and not _has_done_don:
		_has_done_don = true
		_false_don()
		return true
	return false


## 찐돈 흉내: 무대를 가로지르는 돌진 세 번. 다 쓰면 지쳐 멈춘다.
func _false_don() -> void:
	noted.emit("찐돈 흉내")
	flashed.emit(Color("6c0c18"), 0.35, 0.4)
	_effects.play("blood_burst", position + CHEST, 0.0, 1.2)
	for i in DON_CHARGES:
		_after(0.5 + i * (DON_TIME + 0.4), _charge)
	_after(0.5 + DON_CHARGES * (DON_TIME + 0.4), func(): _busy = maxf(_busy, DON_REST))


func _charge() -> void:
	var from := position
	var to := _across(from, _aim())[1]
	_act("charge", DON_TIME)
	_warn(DangerShape.line(from, to, DON_WIDTH), DON_TIME, 3.0, func():
		_effects.play("blood_charge", from + CHEST, from.angle_to_point(to), from.distance_to(to) / 168.0)
		_dash(to, DON_SPEED)
		shaken.emit(6.0), _wound)


func _passive_step(hurried: float) -> void:
	var delta := hurried / Trials.boss("hurry") if trial else hurried # 여기의 시간은 시련에서도 빨라지지 않는다.
	_step_shield(delta)
	_fallen = maxf(_fallen - delta, 0.0)
	if stolen_key != "":
		_stolen_left -= delta
		if _stolen_left <= 0.0:
			_give_back()
	_height = move_toward(_height, _rises, delta * 90.0)
	_sprite.position.y = -_height
	_motion.position.y = -_height
	if _height > 0.0:
		queue_redraw()
	_step_look(delta)
	_step_pools(delta)


# --- 꿈의 시련 ---

## 매료: 눈이 빛나는 동안 이태현을 바라보고 있으면 홀려서 걸어간다.
func _allure() -> void:
	noted.emit("매료")
	_effects.play("allure", position + Vector2(0, -52), 0.0, 1.5)
	_look_left = ALLURE_TIME
	_motion.wind("allure", ALLURE_TIME)
	_busy = maxf(_busy, _look_left + 0.2)


func _is_watched() -> bool:
	return _player.facing.dot(_player.position.direction_to(position)) > ALLURE_LOOK


func _step_look(delta: float) -> void:
	if _look_left <= 0.0:
		return
	_look_left -= delta
	var watched := _is_watched() and not _player.is_hidden()
	if not watched:
		_close_eye()
	else:
		if _look.is_empty():
			_look = danger.add_moving_circle(_player.position, 20.0)
		_look.center = _player.position
	if _look_left > 0.0:
		return
	_motion.land()
	_close_eye()
	if watched:
		_player.charm(self, CHARM_TIME)
		_effects.play("allure", _player.position + Vector2(0, -44))


func _close_eye() -> void:
	if not _look.is_empty():
		danger.remove_moving(_look)
		_look = {}


## 이카로스: 날아올라 깃털을 흩뿌리다가, 날개가 녹아 떨어진다.
func _fly() -> void:
	noted.emit("이카로스")
	_rises = WINGS_HEIGHT
	queue_redraw()
	for i in WINGS_BEATS:
		_after(0.6 + i * (WINGS_TIME + 0.25), _scatter.bind(i))
	_after(0.7 + WINGS_BEATS * (WINGS_TIME + 0.25), func():
		_land()
		noted.emit("녹아내린 날개")
		shaken.emit(7.0)
		_effects.play("blood_burst", position + CHEST, 0.0, 1.0)
		_fallen = WINGS_REST
		_busy = maxf(_busy, WINGS_REST))


func _scatter(turn: int) -> void:
	var from := position
	_act("fly", WINGS_TIME)
	var start := _aim().angle() + (TAU / WINGS_FEATHERS / 2.0 if turn == 1 else 0.0)
	for i in WINGS_FEATHERS:
		var ray := Vector2.from_angle(start + TAU * i / WINGS_FEATHERS)
		var to := _across(from, ray)[1]
		if to.distance_to(from) < 12.0:
			continue
		_warn(DangerShape.line(from, to, 6.0), WINGS_TIME, 1.8, func(): _effects.fly("feather", from + CHEST, ray, from.distance_to(to), 0.3))


func _land() -> void:
	_rises = 0.0
	queue_redraw()


## 웅덩이를 이태현이 밟으면 회복하고, 플레이어가 밟으면 사라진다.
func _step_pools(delta: float) -> void:
	for pool in _pools.duplicate():
		pool.left -= delta
		var is_drunk: bool = pool.position.distance_to(position) < BloodPool.RADIUS
		if is_drunk:
			hp = minf(hp + max_hp * POOL_HEAL, max_hp)
			_effects.number(position + Vector2(0, -56), "+", BLOOD, 0.8, 32)
		if is_drunk or pool.left <= 0.0 or _player.people().any(func(person): return pool.position.distance_to(person.position) < BloodPool.RADIUS):
			_effects.play("blood_spill", pool.position)
			_pools.erase(pool)
			pool.queue_free()


## 시련에서는 고인 피를 밟으러 다닌다.
func _walk(delta: float) -> bool:
	for pool in _pools:
		if pool.left < POOL_TIME - POOL_RIPE:
			position = position.move_toward(pool.position, WALK_SPEED * stride() * delta)
			return true
	return super(delta)


func _stop() -> void:
	super()
	_look_left = 0.0
	_close_eye()
	_land()
	_height = 0.0
	queue_redraw()
	_sprite.position.y = 0.0
	_motion.position.y = 0.0


func _leave() -> void:
	_give_back()
	for pool in _pools:
		pool.queue_free()
	_pools.clear()


# --- 그림 ---

func _draw() -> void:
	if _height > 0.0:
		_draw_wings()
	if _shield <= 0.0:
		return
	# 핏빛 고리. 보호막이 줄어든 만큼 짧아진다.
	var part := _shield / _shield_full
	var count := 40
	for i in count:
		var turn := TAU * i / count
		var at := (Vector2(0, -22) + Vector2.from_angle(turn - PI / 2.0) * Vector2(27, 33)).round()
		var is_left := i < count * part
		draw_rect(Rect2(at - Vector2.ONE * 2.0, Vector2.ONE * 4.0), Color("14040a"))
		draw_rect(Rect2(at - Vector2.ONE, Vector2.ONE * 2.0), Color("f04858") if is_left else Color("3c1018"))


## 등 뒤에 펼친 흰 날개. 끝이 녹아 있다.
func _draw_wings() -> void:
	for side: float in [-1.0, 1.0]:
		var root := Vector2(side * 5.0, -30.0 - _height)
		for i in 7:
			var way := Vector2(side, -0.75 + i * 0.24).normalized()
			var tip := root + way * (40.0 - i * 3.5)
			draw_line(root.round(), tip.round(), Color("8c7c80"), 5.0)
			draw_line(root.round(), tip.round(), Color("fbf6ee"), 3.0)
			draw_rect(Rect2(tip.round() - Vector2.ONE, Vector2(3, 3)), Color("e8aa5a"))

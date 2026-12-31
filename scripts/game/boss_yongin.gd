class_name BossYongin
extends OfficeBoss
## 용인::조감: 레플리카로 아홉 무기를 바꿔 휘두르고, 불을 뿜은 뒤에는 무대를 통째로 얼린다. 절대영도는 불씨 자리에서만 피할 수 있다.
## 체력이 절반이면 5초 동안 무적이 된 뒤 더 세지고, 30%면 기절했다가 벽력일섬으로 일어난다.

signal shaken(power: float)

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_yongin.png")
static var EMBER: Texture2D: ## 불씨 자리. 여섯 장면이 되풀이된다.
	get: return MoveSheets.take("res://assets/effects/yj_ember.png")
static var ICE: Texture2D: ## 얼어붙은 사람을 덮는 얼음. 여덟 장면 가운데 ICE_WHOLE이 다 언 모습
	get: return MoveSheets.take("res://assets/effects/yj_ice.png")
const EMBER_FRAMES := 6
const ICE_FRAMES := 8
const ICE_WHOLE := 3
const AMBER := Color("ffd27a") ## 레플리카의 호박빛
const GOLD := Color("ffe14a") ## 역전의 한방의 금빛 무기
const BODY := Color(1.25, 1.1, 0.62) ## 체력이 절반 아래일 때의 몸
const WARM := Color("d8c46a")
## 그림에 그려진 크기
const BOLT := Vector2(0, -62) ## 번개가 떨어진 자리에서 그림의 가운데까지
const BOLT_DRAWN := 26.0
const BREATH_DRAWN := 120.0
const ZERO_DRAWN := 200.0
const IAI_DRAWN := Vector2(480, 20) ## 길이와 폭의 절반
const EMBER_SPOTS: Array[Vector2] = [Vector2(50, 0), Vector2(95, 86), Vector2(95, -86)] ## 뿜는 쪽을 오른쪽으로 놓은 자리
const CLOSE_IN := 0.2 ## 짧은 무기를 쓰기 전에 다가서는 시간(초)
const CLOSE_SPEED := 620.0

var embers: Array[Vector2] = [] ## 파이어브레스가 남긴 불씨 자리

var _ember_left := 0.0
var _ices: Array[Vector2] = [] ## 절대영도에 얼어붙은 사람의 자리
var _ice_left := 0.0
var _sense_wait := 0.0 ## 육감으로 다시 피할 수 있을 때까지
var _edge_left := 0.0 ## 무적이 이어지는 시간
var _faint_left := 0.0 ## 기절해 있는 시간
var _has_fainted := false
var _has_turned := false ## 역전의 한방을 썼다.
var _fair_speed := BossValentina.FAIR_SPEED
var _floor := Node2D.new()
var _top := Node2D.new()


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	skill_interval = Balance.YJ_BOSS_INTERVAL
	second_line = 0.0 # 흐트러지는 대신 _check_lines()의 기믹이 나온다.
	_fair_speed += BossValentina.FAIR_SPEED_STEP * maxi(wave - 10, 0)
	_skills = [_shift, _rush, _thunder, _breath, _zero]
	_set_motion(MOVES, BossMotion.ROWS.yongin)
	for part: Node2D in [_floor, _top]:
		part.top_level = true
		part.z_as_relative = false
		add_child(part)
	_floor.z_index = -4 # 바닥의 예고보다 위, 몸보다 아래
	_floor.draw.connect(_draw_embers)
	_top.z_index = 2
	_top.draw.connect(_draw_ices)


func status() -> String:
	if _edge_left > 0.0:
		return "무적 %.1f" % _edge_left
	if _faint_left > 0.0:
		return "기절 %.1f" % _faint_left
	return "육감" if _sense_wait <= 0.0 else ""


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	_sense_wait = maxf(_sense_wait - delta, 0.0)
	_edge_left = maxf(_edge_left - delta, 0.0)
	_ember_left = maxf(_ember_left - delta, 0.0)
	if _ember_left <= 0.0:
		embers.clear()
	_ice_left = maxf(_ice_left - delta, 0.0)
	if _ice_left <= 0.0:
		_ices.clear()
	_check_lines()
	if _faint_left > 0.0:
		_faint_left -= delta
		_busy = maxf(_busy, 0.1)
		if _faint_left <= 0.0:
			_iai(Balance.YJ_BOSS_IAI_COUNT_TRIAL if trial else 1)
	_motion.self_modulate = _body_color()
	_floor.queue_redraw()
	_top.queue_redraw()


## 다른 사람의 화면
func hold(_me: Player, _delta: float) -> void:
	_floor.queue_redraw()
	_top.queue_redraw()


## 무적인 동안에는 금빛이 일렁이고, 그 뒤로는 금빛으로 남는다.
func _body_color() -> Color:
	if not second:
		return Color.WHITE
	return BODY.lerp(Color(1.8, 1.6, 0.9), 0.5 + 0.5 * sin(_time * 14.0)) if _edge_left > 0.0 else BODY


func _ghost_color() -> Color:
	return Color(0.95, 0.78, 0.4) if second else Color(0.6, 0.75, 0.45)


# --- 주고받는 피해 ---

func _against(_fighter: Fighter) -> float:
	return 1.0 + (Balance.YJ_BOSS_EDGE_POWER if second and _edge_left <= 0.0 else 0.0)


func resist(is_magic: bool) -> float:
	return 0.0 if _edge_left > 0.0 else super(is_magic)


func reduce(amount: float) -> float:
	return super(amount) * (1.0 + (Balance.YJ_BOSS_FAINT_TAKEN if _faint_left > 0.0 else 0.0))


func hit(amount: float, push: Vector2) -> bool:
	return false if _edge_left > 0.0 else super(amount, push)


func lose(amount: float) -> bool:
	if _edge_left > 0.0:
		return false
	var is_down := super(amount)
	if not is_down:
		_check_lines()
	return is_down


func is_able() -> bool:
	return super() and _faint_left <= 0.0


func stun(time: float) -> void:
	if _faint_left <= 0.0 and _edge_left <= 0.0:
		super(time)


## 육감: 10초에 한 번 공격을 피한다.
func can_dodge() -> bool:
	return _sense_wait <= 0.0 and _edge_left <= 0.0 and is_able()


func spend_sense() -> void:
	_sense_wait = Balance.YJ_BOSS_SENSE


func dodges() -> bool:
	if not can_dodge():
		return false
	spend_sense()
	noted.emit("육감")
	return true


# --- 체력에 따라 한 번씩 나오는 것 ---

func _check_lines() -> void:
	if hp <= 0.0 or _edge_left > 0.0:
		return
	if not second and hp <= max_hp * Balance.YJ_BOSS_EDGE_LINE:
		_edge()
	elif second and not _has_fainted and hp <= max_hp * Balance.YJ_BOSS_FAINT_LINE:
		_faint()


func _edge() -> void:
	second = true
	_edge_left = Balance.YJ_BOSS_EDGE_TIME
	_stun = 0.0
	noted.emit("겁쟁이의 검, 용기의 검날")
	_effects.wave(position + CHEST, 90.0, GOLD)
	shaken.emit(6.0)


func _faint() -> void:
	_has_fainted = true
	_stop()
	_stun = 0.0
	_faint_left = Balance.YJ_BOSS_FAINT_TIME
	_busy = Balance.YJ_BOSS_FAINT_TIME
	_motion.play("daze", 0.8)
	noted.emit("기절")
	shaken.emit(4.0)


## 벽력일섬: 일어나며 넓은 줄을 무대 끝까지 벤다. 시련에서는 방향을 바꿔 한 번 더 벤다.
func _iai(count: int) -> void:
	in_gimmick = true
	noted.emit("벽력일섬")
	var from := position
	var way := _aim()
	var to: Vector2 = _across(from, way)[1]
	var time := _fair(Balance.YJ_BOSS_IAI_HALF, Balance.YJ_BOSS_IAI_TIME)
	_face(way)
	_act("iai", time, true)
	danger.warn_shape(self, DangerShape.line(from, to, Balance.YJ_BOSS_IAI_HALF), time * tempo, func(fighters: Array[Fighter]):
		var size := maxf(from.distance_to(to) / IAI_DRAWN.x, Balance.YJ_BOSS_IAI_HALF / IAI_DRAWN.y)
		_effects.play("yj_iai", from.lerp(to, 0.5) + CHEST * 0.5, way.angle(), size, false, way.x < 0.0)
		_dash(to, Balance.YJ_BOSS_IAI_SPEED * tempo)
		shaken.emit(10.0)
		_cleave(fighters))
	if count > 1:
		_after(time + 0.45 / tempo, _iai.bind(count - 1))


## 최대 체력의 비율만큼 잃는다. 피할 수는 있지만 보호막과 피해 감소로는 줄지 않는다.
func _cleave(fighters: Array[Fighter]) -> void:
	_strike = STRIKE_TIME
	_motion.land()
	var was := [blow_cap, sure_ratio]
	blow_cap = 0.0
	sure_ratio = 1.0
	for fighter in fighters:
		if is_instance_valid(fighter) and fighter.take_damage(fighter.stats.max_hp() * Balance.YJ_BOSS_IAI_LOSS, self):
			_burst(fighter)
	blow_cap = was[0]
	sure_ratio = was[1]


## 역전의 한방(시련): 금빛 무기로 한 번 크게 휘두른다. 휘두르기 전에 끊기면 다시 쓴다.
func _use_gimmick() -> bool:
	if not trial or not second or _has_turned or _edge_left > 0.0:
		return false
	noted.emit("역전의 한방")
	_effects.wave(position + CHEST, 60.0, GOLD)
	_draw_arm(RuenArms.LIST.pick_random().id, Balance.YJ_BOSS_TURN_TIME, Balance.YJ_BOSS_SHIFT_POWER * Balance.YJ_BOSS_TURN_POWER, true)
	return true


# --- 기술 ---

func _use_skill() -> void:
	if _use_gimmick():
		in_gimmick = true
		return
	var open: Array[Callable] = _skills.filter(_can_use)
	if open.size() > 1 and _last >= 0:
		open.erase(_skills[_last])
	var skill: Callable = open.pick_random()
	_last = _skills.find(skill)
	skill.call()


## 절대영도는 숨을 불씨 자리가 남아 있을 때만 쓴다.
func _can_use(skill: Callable) -> bool:
	return not is_locked(skill.get_method()) and (skill.get_method() != &"_zero" or not embers.is_empty())


## 빨간 자리에서 way_out만큼 걸어 나올 시간보다 예고가 짧지 않게 한다. 시련에서는 봐주지 않는다.
func _fair(way_out: float, time: float) -> float:
	return time if trial else maxf(time, (BossValentina.NOTICE + way_out / _fair_speed) / tempo)


func _face(way: Vector2) -> void:
	if absf(way.x) > 0.05:
		_sprite.flip_h = way.x < 0.0


func _burst(fighter: Fighter) -> void:
	_effects.play("yj_hit", fighter.position + CHEST, randf_range(-0.35, 0.35))


## 형태변환: 레플리카가 아홉 무기 가운데 하나로 바뀐다.
func _shift() -> void:
	noted.emit("형태변환")
	_draw_arm(RuenArms.LIST.pick_random().id, Balance.YJ_BOSS_SHIFT_TIME, Balance.YJ_BOSS_SHIFT_POWER, false)


## 짧은 무기는 닿는 곳까지 다가선 뒤에 겨눈다.
func _draw_arm(id: String, time: float, ratio: float, is_gold: bool) -> void:
	var reach: float = RuenArms.CIRCLES[id][0] if RuenArms.CIRCLES.has(id) else {"stiletto": 40.0, "greatsword": 56.0, "scythe": 90.0}.get(id, 0.0)
	if reach > 0.0 and position.distance_to(_player.position) > reach:
		_dash(_player.position - _aim() * reach, CLOSE_SPEED)
		_after(CLOSE_IN, _swing.bind(id, time, ratio, is_gold))
	else:
		_swing(id, time, ratio, is_gold)


func _swing(id: String, time: float, ratio: float, is_gold: bool) -> void:
	var from := position
	var way := _aim()
	var middle := RuenArms.safe_spot(_player.position).clamp(_area.grow(-RuenArms.SAFE).position, _area.grow(-RuenArms.SAFE).end) if id == "chain" else from
	var to: Vector2 = from + way * RuenArms.LINES[id][0] if RuenArms.LINES.has(id) else Vector2.INF
	time = _fair(BossRuen.WAY_OUT[id], time)
	_face(way)
	_act(id, time)
	_warn(_shape_of(id, middle, way, to), time, ratio, func():
		RuenArms.show(_effects, id, middle, way, 1.0, false, to, GOLD if is_gold else AMBER)
		shaken.emit(6.0 if is_gold else 3.0)
		if is_gold:
			_has_turned = true, _burst)


## 무기마다 맞는 자리. from은 채찍이면 닿지 않는 원의 가운데
func _shape_of(id: String, from: Vector2, way: Vector2, to: Vector2) -> DangerShape:
	match id:
		"axe", "maul": return DangerShape.circle(RuenArms.center(id, from, way), RuenArms.CIRCLES[id][1])
		"bastard": return RuenArms.spiral(RuenArms.center(id, from, way), way, RuenArms.CIRCLES[id][1])
		"stiletto", "rapier": return DangerShape.line(from, to, RuenArms.LINES[id][1])
		"cone": return RuenArms.horn(from, to, RuenArms.LINES.cone[1])
		"chain": return DangerShape.outside(_area, from, RuenArms.SAFE)
	return DangerShape.arc(from, way, RuenArms.ARCS[id][0], deg_to_rad(RuenArms.ARCS[id][1]))


## 충왕: 긴 줄을 따라 두 번 잇따라 돌진한다.
func _rush() -> void:
	noted.emit("충왕")
	_rush_once(Balance.YJ_BOSS_DASH_COUNT)


func _rush_once(count: int) -> void:
	var dash := Balance.YJ_BOSS_DASH
	var from := position
	var way := _aim()
	var to := from + way * dash.x
	var time := _fair(dash.y, Balance.YJ_BOSS_DASH_TIME)
	_face(way)
	_act("dash", time, true)
	_warn(DangerShape.line(from, to, dash.y), time, Balance.YJ_BOSS_DASH_POWER, func():
		_dash(to, Balance.YJ_BOSS_DASH_SPEED * tempo)
		shaken.emit(3.0), _burst)
	if count > 1: # 다 달려간 뒤에 다시 겨눈다.
		_after(time + dash.x / Balance.YJ_BOSS_DASH_SPEED / tempo + 0.05, _rush_once.bind(count - 1))


## 뇌전: 내 둘레에 번개가 안쪽부터 차례로 떨어진다. 시련의 마나하트는 열 번 내리친다.
func _thunder() -> void:
	noted.emit("뇌전")
	var data := Balance.YJ_BOSS_THUNDER
	var spots := thunder_spots(_player.position, _aim(), Balance.YJ_BOSS_THUNDER_COUNT_TRIAL if trial else Balance.YJ_BOSS_THUNDER_COUNT, _area)
	var time := _fair(data.x, data.y)
	_act("thunder", time)
	for i in spots.size():
		_after(i * data.z, func(): _warn_circle(spots[i], data.x, time, Balance.YJ_BOSS_THUNDER_POWER, func():
			show_thunder(_effects, spots[i])
			shaken.emit(1.5), _burst))


## at에서 소용돌이로 퍼지는 자리들. 보스 이담연의 책갈피도 쓴다.
static func thunder_spots(at: Vector2, way: Vector2, count: int, area: Rect2) -> Array[Vector2]:
	var inner := area.grow(-8.0)
	var spots: Array[Vector2] = []
	for i in count:
		spots.append((at + way.rotated(i * 2.4) * Balance.YJ_BOSS_THUNDER_SPREAD * sqrt(i)).clamp(inner.position, inner.end))
	return spots


static func show_thunder(effects: Effects, at: Vector2) -> void:
	var size := Balance.YJ_BOSS_THUNDER.x / BOLT_DRAWN
	effects.play("yj_thunder", at + BOLT * size, 0.0, size)


## 파이어브레스: 큰 부채꼴에 불을 뿜고 불씨 자리 셋을 남긴다.
func _breath() -> void:
	noted.emit("파이어브레스")
	var data := Balance.YJ_BOSS_BREATH
	var from := position
	var way := _aim()
	var far := from.distance_to(_player.position)
	var time := _fair(clampf(minf(far * sin(deg_to_rad(data.y)), data.x - far), 0.0, data.x), Balance.YJ_BOSS_BREATH_TIME)
	_face(way)
	_act("breath", time)
	_warn(DangerShape.arc(from, way, data.x, deg_to_rad(data.y)), time, Balance.YJ_BOSS_BREATH_POWER, func():
		_effects.play("yj_breath", from + CHEST * 0.5, way.angle(), data.x / BREATH_DRAWN, false, way.x < 0.0)
		shaken.emit(5.0)
		_leave_embers(from, way), _burst)


## 겹치면 겹친 곳이 얼어붙으므로 서로 떨어뜨려 놓는다. 벽에 막힌 자리는 둘레의 다른 곳으로 옮긴다.
func _leave_embers(from: Vector2, way: Vector2) -> void:
	var inner := _area.grow(-Balance.YJ_BOSS_EMBER * 0.6)
	embers.clear()
	for spot in EMBER_SPOTS.slice(0, Balance.YJ_BOSS_EMBER_COUNT):
		var at: Vector2 = from + spot.rotated(way.angle())
		var turn := 0
		while turn < 200 and (not inner.has_point(at) or embers.any(func(ember): return ember.distance_to(at) < Balance.YJ_BOSS_EMBER * 2.0 + 2.0)):
			at = from + Vector2.from_angle(randf() * TAU) * randf_range(30.0, 130.0 + turn)
			turn += 1
		if turn < 200:
			embers.append(at.round())
	_ember_left = Balance.YJ_BOSS_EMBER_TIME


## 절대영도: 무대 전체를 얼린다. 불씨 자리만 안전하고, 얼리고 나면 불씨도 꺼진다.
func _zero() -> void:
	noted.emit("절대영도")
	var at := position
	var way_out: float = embers.map(func(ember): return maxf(ember.distance_to(_player.position) - Balance.YJ_BOSS_EMBER + 6.0, 0.0)).min()
	var time := _fair(way_out, Balance.YJ_BOSS_ZERO_TIME)
	_ember_left = maxf(_ember_left, time * tempo + 0.2)
	_act("zero", time)
	_warn(DangerShape.spared(_area, embers.duplicate(), Balance.YJ_BOSS_EMBER), time, Balance.YJ_BOSS_ZERO_POWER, func():
		var corners := [_area.position, _area.end, Vector2(_area.position.x, _area.end.y), Vector2(_area.end.x, _area.position.y)]
		_effects.play_behind("yj_zero", at, corners.map(func(corner): return corner.distance_to(at)).max() / ZERO_DRAWN)
		shaken.emit(8.0)
		_ember_left = minf(_ember_left, 0.4), _chill)


func _chill(fighter: Fighter) -> void:
	_burst(fighter)
	if fighter is Player:
		fighter.cage(Balance.YJ_BOSS_ZERO_SLOW)
	if trial: # 마나하트
		fighter.stunned = maxf(fighter.stunned, Balance.YJ_BOSS_ZERO_FREEZE)
		_ices.append(fighter.position)
		_ice_left = Balance.YJ_BOSS_ZERO_FREEZE


# --- 바닥과 얼음 ---

func _draw_embers() -> void:
	var fade := clampf(_ember_left / 0.4, 0.0, 1.0)
	var glow := 0.5 + 0.5 * sin(_time * 6.0)
	for at in embers:
		_draw_frame(_floor, EMBER, EMBER_FRAMES, int(_time * 10.0) % EMBER_FRAMES, at, fade)
		_floor.draw_arc(at, Balance.YJ_BOSS_EMBER, 0.0, TAU, 40, Color(WARM, (0.6 + 0.3 * glow) * fade), 2.0)


func _draw_ices() -> void:
	for at in _ices:
		var frame := ICE_WHOLE if _ice_left > 0.25 else ICE_WHOLE + 1 + int((0.25 - _ice_left) / 0.25 * (ICE_FRAMES - ICE_WHOLE - 1.01))
		_draw_frame(_top, ICE, ICE_FRAMES, frame, at + CHEST, 1.0)


static func _draw_frame(on: Node2D, sheet: Texture2D, frames: int, frame: int, at: Vector2, alpha: float) -> void:
	var size := Vector2(sheet.get_width() / float(frames), sheet.get_height())
	on.draw_texture_rect_region(sheet, Rect2((at - size / 2.0).round(), size), Rect2(Vector2(size.x * frame, 0), size), Color(1, 1, 1, alpha))


func _leave() -> void:
	embers.clear()
	_ices.clear()
	_floor.queue_redraw()
	_top.queue_redraw()

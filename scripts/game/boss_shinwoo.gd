class_name BossShinwoo
extends OfficeBoss
## 한신우: 철퇴와 검을 꺼내 쓴다. 삼검식은 일검, 이검, 삼검 차례로 나가고, 삼검을 쓰면 체력을 태우고 흐트러진다. 처음 쓰러지면 한 번 되살아난다.

signal shaken(power: float)

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_shinwoo.png")
const THORN := preload("res://assets/effects/sw_thorn_wrap.png")
const BLADES: Array[String] = ["one", "two", "three"]
const NAMES: Array[String] = ["일검", "이검", "삼검"]
const BAND_DRAWN := Vector2(480, 44) ## 그림에 그려진 길이와 폭의 절반

var blade_at := 0 ## 다음에 쓸 검
var chaos := 0
var has_risen := false
var drop_left := 0.0 ## 삼검을 쓰고 흐트러져 있는 시간
var rise_left := 0.0 ## 되살아나는 동안 다치지 않는다.
var sun_left := 0.0 ## 태양에 눈이 부셔 모두의 시야가 좁아진 시간
var aims: Array[Vector2] = [] ## 세 발의 총성이 따라가는 자리

var _cap := 0.0 ## 지금 떨어지는 검의 한도에 곱하는 값. 0이면 다른 기술과 같다.
var _fair_speed := BossValentina.FAIR_SPEED
var _floor := Node2D.new()
var _top := Node2D.new()


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	_fair_speed += BossValentina.FAIR_SPEED_STEP * maxi(wave - 10, 0)
	_skills = [_mace, _unknown, _shots, _hole, _blade]
	_set_motion(MOVES, BossMotion.ROWS.shinwoo)
	_motion.stalls = Shinwoo.STALLS
	_floor.top_level = true
	_floor.z_as_relative = false
	_floor.z_index = -4
	_floor.draw.connect(_draw_aims)
	add_child(_floor)
	_top.z_index = 1
	_top.draw.connect(_draw_top)
	add_child(_top)


func status() -> String:
	if rise_left > 0.0:
		return "되살아나는 중"
	if drop_left > 0.0:
		return "흐트러짐 %.1f" % drop_left
	return "혼돈 %d" % chaos


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	rise_left = maxf(rise_left - delta, 0.0)
	sun_left = maxf(sun_left - delta, 0.0)
	if drop_left > 0.0:
		drop_left = maxf(drop_left - delta, 0.0)
		_busy = maxf(_busy, 0.1)
	_step_shared(_effects.player)


## 다른 사람의 화면
func hold(me: Player, _delta: float) -> void:
	_step_shared(me)


func _step_shared(me: Player) -> void:
	if sun_left > 0.0 and me and not me.dead:
		me.dimmed_left = maxf(me.dimmed_left, 0.2)
	_floor.queue_redraw()
	_top.queue_redraw()


func _ghost_color() -> Color:
	return Color(0.85, 0.45, 0.4)


## 마지막에 꺼낸 무기를 들고 걷는다.
func _act(move: String, time: float, is_plain := false) -> void:
	_motion.rest_move = "" if move == "mace" else "sword"
	super(move, time, is_plain)


# --- 주고받는 피해 ---

## 시련: 체력을 잃은 만큼 강해진다.
func _against(_fighter: Fighter) -> float:
	return 1.0 + Balance.SWBOSS_TRIAL_LOST * (1.0 - clampf(hp / max_hp, 0.0, 1.0)) if trial else 1.0


## 삼검식은 한 번에 깎는 체력의 한도가 다른 기술보다 높다.
func heft(ratio: float) -> float:
	super(ratio)
	if _cap > 0.0:
		blow_weight = _cap
	return ratio


func _on_land(hit_player: bool) -> void:
	_cap = 0.0
	if hit_player:
		chaos = mini(chaos + Balance.SWBOSS_CHAOS_GAIN, Balance.SWBOSS_CHAOS)


func resist(is_magic: bool) -> float:
	return 0.0 if rise_left > 0.0 else super(is_magic)


func reduce(amount: float) -> float:
	return super(amount) * (1.0 + (Balance.SWBOSS_DROP_TAKEN if drop_left > 0.0 else 0.0))


func hit(amount: float, push: Vector2) -> bool:
	return false if rise_left > 0.0 else super(amount, push)


func lose(amount: float) -> bool:
	if rise_left > 0.0:
		return false
	var is_down := super(amount)
	if is_down and not has_risen:
		_rise()
		return false
	return is_down


func is_able() -> bool:
	return super() and drop_left <= 0.0 and rise_left <= 0.0


func stun(time: float) -> void:
	if drop_left <= 0.0 and rise_left <= 0.0:
		super(time)


## 무한히 피어나는 신념
func _rise() -> void:
	has_risen = true
	second = true
	_stagger = 0.0
	_stun = 0.0
	hp = max_hp * Balance.SWBOSS_RISE
	_stop()
	drop_left = 0.0
	rise_left = Balance.SWBOSS_RISE_TIME
	_busy = Balance.SWBOSS_RISE_TIME
	_wait = 0.4
	skill_interval *= Balance.SWBOSS_RISE_QUICK
	_motion.rest_move = "sword"
	_motion.play("thorn", Balance.SWBOSS_RISE_TIME)
	noted.emit("무한히 피어나는 신념")
	_effects.play("sw_bloom", position + CHEST, 0.0, 1.3)
	shaken.emit(7.0)


func _stop() -> void:
	super()
	aims.clear()
	_cap = 0.0


# --- 기술 ---

## 걸어서 나올 수 있는 예고 시간. 시련에서는 적힌 그대로 쓴다.
func _fair(way_out: float, time: float) -> float:
	return time if trial else maxf(time, (BossValentina.NOTICE + way_out / _fair_speed) / tempo)


func _face(way: Vector2) -> void:
	if absf(way.x) > 0.05:
		_sprite.flip_h = way.x < 0.0


func _use_gimmick() -> bool:
	if chaos < Balance.SWBOSS_CHAOS:
		return false
	_space()
	return true


## 피를 머금은 철퇴: 둘레를 내려친다.
func _mace() -> void:
	if position.distance_to(_player.position) > Balance.SWBOSS_MACE_NEAR:
		_unknown()
		return
	noted.emit("피를 머금은 철퇴")
	var from := position
	var size := Balance.SWBOSS_MACE
	var time := _fair(size.x * 0.6, size.y)
	_face(_aim())
	_act("mace", time)
	_warn_circle(from, size.x, time, Balance.SWBOSS_MACE_POWER, func():
		_effects.play_behind("sw_mace", from, size.x / ShinwooSkills.MACE_DRAWN)
		shaken.emit(4.0))


## 미지의 검술: 꿰뚫기, 가르기, 찢기를 잇는다.
func _unknown() -> void:
	noted.emit("미지의 검술")
	_form(0)


func _form(at: int) -> void:
	var way := _aim()
	var from := position
	var ratio := Balance.SWBOSS_FORM_POWERS[at]
	var time := Balance.SWBOSS_FORM_TIME
	_face(way)
	match at:
		0:
			var size := Balance.SWBOSS_PIERCE
			var goal := from + (_player.position - from).limit_length(size.x)
			time = _fair(size.y, time)
			_warn_circle(goal, size.y, time, ratio, func():
				var far := maxf(from.distance_to(goal) + 14.0, 40.0)
				var ray := from.direction_to(goal) if from != goal else way
				_effects.play("sw_pierce", from + CHEST * 0.6 + ray * far / 2.0, ray.angle(), far / ShinwooSkills.PIERCE_DRAWN, false, ray.x < 0.0)
				shaken.emit(1.5))
		1:
			var size := Balance.SWBOSS_CLEAVE
			time = _fair(size.y, time)
			_warn(DangerShape.line(from, from + way * size.x, size.y), time, ratio, func():
				_effects.play("sw_cleave", from + CHEST * 0.6 + way * size.x / 2.0, way.angle(), size.x / ShinwooSkills.CLEAVE_DRAWN, false, way.x < 0.0)
				shaken.emit(2.0))
		2:
			var size := Balance.SWBOSS_REND
			time = _fair(size.x * 0.5, time)
			_warn(DangerShape.arc(from, way, size.x, deg_to_rad(size.y)), time, ratio, func():
				_effects.play("sw_rend", from + CHEST * 0.6, way.angle(), size.x / ShinwooSkills.REND_DRAWN, false, way.x < 0.0)
				shaken.emit(3.0))
	_act(["pierce", "cleave", "rend"][at], time)
	if at < 2:
		_after(time + 0.12, func():
			_dash(position + _aim() * minf(Balance.SWBOSS_FORM_STEP, maxf(position.distance_to(_player.position) - 30.0, 0.0)), 300.0)
			_form(at + 1))


## 세 발의 총성: 작은 원 셋이 차례로 나를 따라오다가 멈춘 뒤 쏜다.
func _shots() -> void:
	noted.emit("세 발의 총성")
	aims.clear()
	_act("shots", Balance.SWBOSS_SHOT_CHASE + Balance.SWBOSS_SHOT_LOCK)
	for i in 3:
		aims.append(_player.position + Vector2.from_angle(TAU * i / 3.0 - PI / 2.0) * 46.0)
	for i in 3:
		_after(Balance.SWBOSS_SHOT_CHASE + i * Balance.SWBOSS_SHOT_GAP, func():
			if aims.is_empty():
				return
			var at: Vector2 = aims.pop_front()
			_warn_circle(at, Balance.SWBOSS_SHOT_RADIUS, _fair(Balance.SWBOSS_SHOT_RADIUS * 0.5, Balance.SWBOSS_SHOT_LOCK), Balance.SWBOSS_SHOT_POWER, func():
				var muzzle := position + Vector2(-20.0 if _sprite.flip_h else 20.0, -30)
				_effects.play("sw_flash", muzzle, muzzle.angle_to_point(at))
				_effects.span("sw_burst", muzzle, at)
				_effects.play("sw_shots", at, muzzle.angle_to_point(at))
				shaken.emit(2.0)))


func _passive_step(delta: float) -> void:
	for i in aims.size():
		aims[i] = aims[i].lerp(_player.position, 1.0 - exp(-delta * 9.0))


## 구멍: 무대를 꿰뚫는 한 발을 쏘고 태양으로 눈을 멀게 한다.
func _hole() -> void:
	noted.emit("구멍")
	var size := Balance.SWBOSS_HOLE
	var way := _aim()
	var from := position
	var to: Vector2 = _across(from, way)[1]
	_face(way)
	_act("hole", size.y)
	_effects.play("sw_charge", from + Vector2(signf(way.x) * 24.0, -26))
	_warn(DangerShape.line(from, to, size.x), size.y, Balance.SWBOSS_HOLE_POWER, func():
		var muzzle := from + CHEST + way * 20.0
		_effects.play("sw_flash", muzzle, way.angle(), 1.8)
		_effects.span("sw_hole", muzzle, to + CHEST)
		_effects.play("sw_sun", from + Vector2(0, -60))
		sun_left = Balance.SWBOSS_SUN_TIME
		shaken.emit(6.0))


## 한신우ㅡ공간참: 쌓인 혼돈을 모두 쓴다.
func _space() -> void:
	noted.emit("한신우ㅡ공간참")
	chaos = 0
	var size := Balance.SWBOSS_SPACE
	var at := _player.position
	var time := _fair(size.x, size.y)
	_face(_aim())
	_act("space", time)
	_warn_circle(at, size.x, time, Balance.SWBOSS_SPACE_POWER, func():
		_effects.play("sw_space", at, 0.0, size.x / ShinwooSkills.SPACE_DRAWN)
		shaken.emit(7.0))


## 한신우ㅡ삼검식
func _blade() -> void:
	in_gimmick = true
	var at := blade_at
	blade_at = (blade_at + 1) % BLADES.size()
	noted.emit("삼검식 " + NAMES[at])
	_effects.play("sw_gather", position + CHEST, 0.0, 1.0 + at * 0.35)
	if at == 2:
		_three(2 if trial and has_risen else 1)
		return
	var time := _fair(Balance.SWBOSS_BAND, Balance.SWBOSS_BLADE_TIMES[at])
	var way := Vector2.RIGHT if at == 0 else Vector2.DOWN
	var ends := _across(_player.position.clamp(_area.position, _area.end), way)
	_face(_aim())
	_act(BLADES[at], time)
	_warn(DangerShape.line(ends[0], ends[1], Balance.SWBOSS_BAND), time, Balance.SWBOSS_BLADE_POWERS[at], func():
		_cap = Balance.SWBOSS_BLADE_CAPS[at]
		_effects.play("sw_band" if at == 0 else "sw_band2", ends[0].lerp(ends[1], 0.5), way.angle(), maxf(ends[0].distance_to(ends[1]) / BAND_DRAWN.x, Balance.SWBOSS_BAND / BAND_DRAWN.y))
		shaken.emit(6.0 + at * 2.0))


## 삼검: 여덟 갈래로 벤다. 시련에서는 틈 쪽으로 한 번 더 베고, 되살아난 뒤에는 더 빠르게 두 번 쓴다.
func _three(count: int) -> void:
	var quick := Balance.SWBOSS_TRIAL_QUICK if trial and has_risen else 1.0
	var size := Balance.SWBOSS_FAN
	var time := Balance.SWBOSS_BLADE_TIMES[2] / quick
	var turn := randf() * TAU
	_cut_eight(turn, time)
	var whole := time
	if trial:
		var again := Balance.SWBOSS_TRIAL_AGAIN / quick
		_after(time + 0.1, _cut_eight.bind(turn + PI / Balance.SWBOSS_FAN_COUNT, again))
		whole += again + 0.1
	_after(whole + 0.25, func():
		if count > 1:
			_three(count - 1)
		else:
			_drop())


func _cut_eight(turn: float, time: float) -> void:
	var from := position
	var size := Balance.SWBOSS_FAN
	var outline: Array[PackedVector2Array] = []
	for i in Balance.SWBOSS_FAN_COUNT:
		var points := PackedVector2Array([from])
		for j in 5:
			points.append(from + Vector2.from_angle(turn + TAU * i / Balance.SWBOSS_FAN_COUNT + deg_to_rad(size.y) * (j / 2.0 - 1.0)) * size.x)
		outline.append(points)
	_act("three", time)
	_warn(DangerShape.traced(outline, from), time, Balance.SWBOSS_BLADE_POWERS[2], func():
		_cap = Balance.SWBOSS_BLADE_CAPS[2]
		_effects.play("sw_three", from, 0.0, 1.0)
		for i in Balance.SWBOSS_FAN_COUNT:
			var way := Vector2.from_angle(turn + TAU * i / Balance.SWBOSS_FAN_COUNT)
			_effects.play("sw_two", from + way * size.x * 0.5, way.angle(), size.x / ShinwooSkills.TWO_DRAWN, false, way.x < 0.0)
		shaken.emit(11.0))


## 태운 체력만큼 지쳐 흐트러진다.
func _drop() -> void:
	hp = maxf(hp - max_hp * Balance.SWBOSS_LOSS, 1.0)
	drop_left = Balance.SWBOSS_DROP_TIME
	_busy = Balance.SWBOSS_DROP_TIME
	_motion.play("daze", 0.8)
	noted.emit("흐트러짐")


# --- 바닥과 몸의 그림 ---

func _draw_aims() -> void:
	for at in aims:
		_floor.draw_arc(at, Balance.SWBOSS_SHOT_RADIUS, 0.0, TAU, 28, Color("e04a40"), 1.5)
		for i in 4:
			var way := Vector2.from_angle(PI / 2.0 * i)
			_floor.draw_line(at + way * (Balance.SWBOSS_SHOT_RADIUS - 6.0), at + way * (Balance.SWBOSS_SHOT_RADIUS + 4.0), Color("ffb4a4"), 1.5)


func _draw_top() -> void:
	if has_risen:
		var size := Vector2(THORN.get_width() / 6.0, THORN.get_height())
		_top.draw_texture_rect_region(THORN, Rect2(Vector2(-size.x / 2.0, -size.y + 8.0), size), Rect2(Vector2(int(_time * 8.0) % 6 * size.x, 0), size))
	if drop_left <= 0.0 and rise_left <= 0.0 and not is_casting(): # 다음에 쓸 검. 기술 이름이 뜨는 동안에는 감춘다.
		ShinwooSkills.write(_top, Vector2(0, -80), NAMES[blade_at])

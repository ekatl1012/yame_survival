class_name BossJinyeong
extends OfficeBoss
## 이진영: 별을 불러 부순다. 궁지에 몰리면 흐트러짐을 떨치고 몸을 줄여 전인화한다. 그 뒤로는 다른 기술만 쓴다.

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_jinyeong.png")
static var SMALL_MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_jinyeong_s.png")
const SMALL := preload("res://assets/sprites/boss_jinyeong_s.png")
const FIRE := preload("res://assets/effects/jin_fire.png")
const FLOW := "res://assets/effects/jin_flow.png"
const FIRE_FRAMES := 8
const FLOW_FRAMES := 12
const SMALL_HEIGHT := 26.0
const AWAY := Vector2(-99999, -99999) ## 사라져 있는 동안의 몸
## 그림에 그려진 크기
const IAI_DRAWN := 190.0
const SPIN_DRAWN := 50.0
const CRESCENT_DRAWN := 42.0
const CUT_DRAWN := 112.0
const BURST_DRAWN := 66.0
const CALL_DRAWN := 84.0
const TRAIL_DRAWN := 392.0

var is_small := false ## 소인화하고 전인화한 뒤
var fires: Array[Dictionary] = [] ## 발도가 지나간 자리의 불 {from, to}

var _has_drawn := false ## 발도로 싸움을 열었다.
var _next_fire := 0.0 ## 시련: 체력이 이 비율까지 줄면 발도를 한 번 더 쓴다.
var _flow_left := 0.0 ## 수신류
var _flow_room := 0.0 ## 이번 수신류가 더 되돌려 줄 수 있는 피해
var _pull_left := 0.0
var _is_away := false ## 청륜을 쓰는 동안 사라졌다.
var _fire_wait := 0.0
var _floor := Node2D.new() ## 바닥의 불과 발밑의 별빛
var _water := Sprite2D.new()
var _shade: Sprite2D ## 발밑의 그림자


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 66.0
	_shade = get_child(0)
	_skills = [_crescent, _call, _break]
	_set_motion(MOVES, BossMotion.ROWS.jinyeong)
	_floor.top_level = true
	_floor.z_index = Effects.BEHIND
	_floor.draw.connect(_draw_floor)
	add_child(_floor)
	_water.texture = load(FLOW)
	_water.hframes = FLOW_FRAMES
	_water.position = Vector2(0, -12)
	_water.visible = false
	add_child(_water)


func status() -> String:
	return "수신류 %d초" % ceili(_flow_left) if _flow_left > 0.0 else "전인화" if is_small else ""


func body() -> Array[Vector2]:
	if _is_away:
		return [AWAY]
	return [position + Vector2(0, -7)] if is_small else super()


func height() -> float:
	return SMALL_HEIGHT if is_small else super()


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	_flow_left = maxf(_flow_left - delta, 0.0)
	if _water.visible and _flow_left <= 0.0:
		_motion.stop()
	_water.visible = _flow_left > 0.0
	_water.frame = int(_time * 12.0) % FLOW_FRAMES
	_step_fire(delta)
	_floor.queue_redraw()


func _passive_step(delta: float) -> void:
	if _pull_left > 0.0:
		_pull_left -= delta
		if not _player.is_hidden():
			_player.position = _player.position.move_toward(position, Balance.JBOSS_PULL_SPEED * delta)


# --- 맞을 때 ---

func reduce(amount: float) -> float:
	if _is_untouched():
		return 0.0
	return super(amount) * (1.0 - Balance.JBOSS_GIANT_GUARD if is_small else 1.0)


func _is_untouched() -> bool:
	return _flow_left > 0.0 or _is_away


## 수신류로 플레이어가 직접 쓴 공격을 되돌려 줄 수 있는지
func returns() -> bool:
	return _flow_left > 0.0


## 수신류: 받을 피해를 키워서 되돌려 준다. 한 번의 수신류가 돌려주는 피해에는 한도가 있다.
func turn_back(amount: float) -> void:
	var back := minf(amount * Balance.JBOSS_FLOW_RETURN, _flow_room)
	noted.emit("수신류")
	_effects.play("jin_turn", position + Vector2(0, -12))
	var before := _player.hp
	blow_weight = 1.0
	if back > 0.0 and _player.take_damage(back, self):
		_flow_room -= before - _player.hp


func lose(amount: float) -> bool:
	if _is_untouched():
		return false
	var line := Balance.JBOSS_SMALL_LINE_TRIAL if trial else Balance.JBOSS_SMALL_LINE
	var is_time := not is_small and hp - amount <= max_hp * line and hp > amount
	if is_time:
		second = true # 이번 피해로는 흐트러지지 않는다.
	if super(amount):
		return true
	if is_time:
		_shrink()
	return false


## 흐트러짐을 떨치고 소인화한 뒤 곧바로 전인화한다.
func _shrink() -> void:
	is_small = true
	_stagger = 0.0
	_stun = 0.0
	_sprite.position.x = 0.0
	_stop()
	noted.emit("전인화")
	damage *= 1.0 + Balance.JBOSS_GIANT_POWER
	_motion.texture = SMALL_MOVES
	_sprite.texture = SMALL
	_motion.play("shrink", 0.8)
	_show_motion(true)
	_effects.play("jin_shrink", position + Vector2(0, -20), 0.0, 1.5)
	_effects.play("jin_giant", position + Vector2(0, -40))
	_skills = [_fan, _flow, _wheel]
	_last = -1
	_chain = 0
	_has_drawn = false
	_next_fire = hp / max_hp - Balance.JBOSS_FIRE_STEP
	_busy = 0.9
	_wait = 0.3


# --- 기술 ---

func _use_gimmick() -> bool:
	if _has_drawn and not (trial and is_small and hp <= max_hp * _next_fire):
		return false
	if _has_drawn:
		_next_fire -= Balance.JBOSS_FIRE_STEP
	_has_drawn = true
	_iai()
	return true


## 발도: 길게 가르고 지나간 뒤 둘레를 한 바퀴 벤다. 전인화한 뒤에는 지나간 자리가 불탄다.
func _iai() -> void:
	noted.emit("이진영ㅡ발도")
	_act("iai", Balance.JBOSS_IAI_TIME)
	var from := position
	var to := _inside(from + _aim() * Balance.JBOSS_IAI.x)
	_warn(DangerShape.line(from, to, Balance.JBOSS_IAI.y), Balance.JBOSS_IAI_TIME, Balance.JBOSS_IAI_POWER, func():
		_dash(to, 1100.0)
		_show_line("jin_iai", from + CHEST * 0.5, to + CHEST * 0.5, IAI_DRAWN, true)
		if is_small:
			_light(from, to))
	_warn_circle(to, Balance.JBOSS_SPIN_RADIUS, Balance.JBOSS_IAI_TIME + Balance.JBOSS_SPIN_LATE, Balance.JBOSS_IAI_POWER, func():
		_effects.play("jin_spin", to + CHEST * 0.5, 0.0, Balance.JBOSS_SPIN_RADIUS / SPIN_DRAWN))


## 검기 날리기: 제자리에서 초승달 둘을 날리고, 이어서 더 큰 하나를 날린다.
func _crescent() -> void:
	noted.emit("검기 날리기")
	for i in 3:
		_after(i * Balance.JBOSS_CRESCENT_GAP, _fly.bind(i == 2))


func _fly(is_big: bool) -> void:
	_act("crescent2" if is_big else "crescent", Balance.JBOSS_CRESCENT_TIME)
	var half := Balance.JBOSS_CRESCENT_BIG if is_big else Balance.JBOSS_CRESCENT.y
	_throw(_aim(), half, Balance.JBOSS_CRESCENT_TIME, Balance.JBOSS_CRESCENT_BIG_POWER if is_big else Balance.JBOSS_CRESCENT_POWER)


func _throw(way: Vector2, half: float, time: float, power: float) -> void:
	var from := position
	_warn(DangerShape.line(from, from + way * Balance.JBOSS_CRESCENT.x, half), time, power, func():
		var s := half / CRESCENT_DRAWN * 1.3
		_effects.fly("jin_crescent", from + CHEST * 0.5, way, Balance.JBOSS_CRESCENT.x - 20.0, 0.32, Color.WHITE, s))


## 별부르기: 별빛을 모아 플레이어를 끌어당기고, 곧바로 파성을 쓴다. 시련에서는 두 번 끌어당긴다.
func _call() -> void:
	noted.emit("별부르기")
	var pulls := 2 if trial else 1
	for i in pulls:
		_after(i * Balance.JBOSS_PULL_GAP, func():
			_act("call", Balance.JBOSS_CALL_TIME)
			_effects.play("jin_call", position + CHEST, 0.0, Balance.JBOSS_BREAK_RADIUS / CALL_DRAWN))
		_after(i * Balance.JBOSS_PULL_GAP + Balance.JBOSS_CALL_TIME, func(): _pull_left = Balance.JBOSS_PULL_TIME)
	_after((pulls - 1) * Balance.JBOSS_PULL_GAP + Balance.JBOSS_CALL_TIME, _break)


## 파성: 둘레를 크게 부순다. 쓰고 나면 잠시 서 있다.
func _break() -> void:
	noted.emit("파성")
	_act("burst", Balance.JBOSS_BREAK_TIME)
	var at := position
	_warn_circle(at, Balance.JBOSS_BREAK_RADIUS, Balance.JBOSS_BREAK_TIME, Balance.JBOSS_BREAK_POWER, func():
		_effects.play("jin_burst", at + Vector2(0, -12), 0.0, Balance.JBOSS_BREAK_RADIUS / BURST_DRAWN)
		_busy = maxf(_busy, Balance.JBOSS_BREAK_REST))


# --- 전인화한 뒤의 기술 ---

## 강기 날리기: 세 갈래로 날리고, 앞을 크게 벤다.
func _fan() -> void:
	noted.emit("강기 날리기")
	_act("fan", Balance.JBOSS_FAN_TIME)
	var way := _aim()
	for i in 3:
		_throw(way.rotated((i - 1) * Balance.JBOSS_FAN_TURN), Balance.JBOSS_CRESCENT.y, Balance.JBOSS_FAN_TIME, Balance.JBOSS_FAN_POWER)
	_after(Balance.JBOSS_FAN_TIME + 0.1, func():
		var ahead := _aim()
		var from := position
		_act("wheel", Balance.JBOSS_CUT_TIME)
		_warn(DangerShape.arc(from, ahead, Balance.JBOSS_CUT.x, deg_to_rad(Balance.JBOSS_CUT.y)), Balance.JBOSS_CUT_TIME, Balance.JBOSS_CUT_POWER, func():
			_effects.play("jin_cut", from + CHEST * 0.5 + ahead * Balance.JBOSS_CUT.x * 0.47, ahead.angle(), Balance.JBOSS_CUT.x / CUT_DRAWN, false, ahead.x < 0.0)))


## 수신류: 멈춰 서서 물결로 모든 공격을 흘리고, 플레이어가 직접 쓴 공격은 되돌려 준다.
func _flow() -> void:
	noted.emit("수신류")
	_flow_left = Balance.JBOSS_FLOW_TIME
	_flow_room = _player.stats.max_hp() * Balance.JBOSS_FLOW_CAP
	_busy = Balance.JBOSS_FLOW_TIME
	_motion.play("flow", 1.0, 4, true)


## 백청검 제 4초 - 청륜: 사라진 채 플레이어를 지나는 긴 궤적을 잇달아 긋는다.
func _wheel() -> void:
	noted.emit("백청검 제 4초 - 청륜")
	_effects.play("jin_shrink", position + CHEST)
	_go_away(true)
	var turn := randf() * TAU
	for i in Balance.JBOSS_TRAILS:
		_after(i * Balance.JBOSS_TRAIL_GAP, func():
			var ends := _across(_player.position, Vector2.from_angle(turn + i * 2.4))
			_warn(DangerShape.line(ends[0], ends[1], Balance.JBOSS_TRAIL_HALF), Balance.JBOSS_TRAIL_TIME, Balance.JBOSS_TRAIL_POWER, func():
				_show_line("jin_trail", ends[0], ends[1], TRAIL_DRAWN, true)))
	_after(Balance.JBOSS_AWAY_TIME, func():
		position = _inside(_player.position + Vector2.from_angle(randf() * TAU) * keep)
		_was = position # 순간이동이라 잔상을 남기지 않는다.
		_go_away(false)
		_effects.play("jin_shrink", position + CHEST))


func _go_away(on: bool) -> void:
	_is_away = on
	for part: Sprite2D in [_motion, _sprite]: # 어둠 위에 한 번 더 그리는 그림까지 함께 사라진다.
		part.self_modulate.a = 0.0 if on else 1.0
	_shade.visible = not on


# --- 바닥의 불 ---

func _light(from: Vector2, to: Vector2) -> void:
	fires.append({"from": from, "to": to})
	if fires.size() > Balance.JBOSS_FIRES:
		fires.pop_front()


func _step_fire(delta: float) -> void:
	_fire_wait -= delta
	if _fire_wait > 0.0 or fires.is_empty():
		return
	_fire_wait = Balance.JBOSS_FIRE_TICK
	var fighters: Array[Fighter] = _player.company()
	for fighter in fighters:
		if fires.any(func(fire): return Geometry2D.get_closest_point_to_segment(fighter.position, fire.from, fire.to).distance_to(fighter.position) <= Balance.JBOSS_FIRE_HALF):
			fighter.seep(Piece.dice(1, damage * Balance.JBOSS_FIRE_POWER), self)


# --- 정리와 그리기 ---

func _inside(at: Vector2) -> Vector2:
	return at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))


func _stop() -> void:
	super()
	_pull_left = 0.0
	_flow_left = 0.0
	_go_away(false)


func _leave() -> void:
	fires.clear()
	_floor.queue_redraw()


func _draw_floor() -> void:
	var size := FIRE.get_size() / Vector2(FIRE_FRAMES, 1)
	for fire in fires:
		var count := maxi(ceili(fire.from.distance_to(fire.to) / 26.0), 1)
		for i in count + 1:
			var at: Vector2 = fire.from.lerp(fire.to, i / float(count))
			var frame := (int(_time * 10.0) + i * 3) % FIRE_FRAMES
			_floor.draw_texture_rect_region(FIRE, Rect2((at - Vector2(size.x / 2.0, size.y - 8.0)).round(), size), Rect2(Vector2(size.x * frame, 0), size))
	if is_small and not _is_away:
		JinyeongSkills.draw_ring(_floor, position.round(), _time, 15.0, true)

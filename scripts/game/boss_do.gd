class_name BossDo
extends WernaPair
## 도: 평소에는 시에나이드가 쥔 칠흑의 검이고, 사람이 되면 함께 싸운다. 맞을수록 축적이 쌓여 다음 공격이 아파진다.
## 체력이 다하면 죽지 않고 검으로 돌아간다. 모습을 바꾸는 때는 시에나이드가 정한다.

signal vanished ## 검이 되어 맞지 않는다.
signal returned

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_do.png")
const DARK := Color("9c8cbc")
const STACK := preload("res://assets/ui/count_stack.png")
const SLASH_DRAWN := 68.0 ## 그림에 그려진 크기

var stacks := 0 ## 축적
var is_out := false ## 사람으로 나와 있는지
var is_guarding := false ## 시련: 기도하는 시에나이드의 앞을 막아선다.

var _lady: BossSienaid
var _lost := 0.0 ## 아직 축적이 되지 않은 잃은 체력(최대 체력의 비율)
var _guard_angle := 0.0
var _spends_all := false


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 46.0
	second_line = -1.0 # 흐트러지지 않는다.
	_skills = [_draw_out, _release, _shadow_step]
	_wide = ["_release"]
	_set_motion(MOVES, BossMotion.ROWS["do"])


## 짝을 맺고, 검의 모습으로 시작한다.
func serve(lady: BossSienaid) -> void:
	_lady = lady
	hide_away()


## 체력은 시에나이드의 정해진 비율이다. 피해는 함께 나와 있을 때에만 줄어든다.
func pair_up() -> void:
	max_hp *= Balance.PARTNER_HP
	hp = max_hp
	skill_interval = Duo.INTERVAL


func status() -> String:
	return "축적 %d" % stacks if stacks > 0 else ""


# --- 검과 사람 ---

## 사람이 되어 나온다. 쓰러졌었다면 체력을 되찾고 나온다.
func come_out(at: Vector2) -> void:
	is_out = true
	visible = true
	if hp <= 0.0:
		hp = max_hp
		stacks = 0
	position = at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))
	_was = Vector2.INF
	_wait = 1.0
	duo.members.append(self)
	returned.emit()
	_sprite.flip_h = _player.position.x < position.x
	_motion.strike("appear")


func hide_away() -> void:
	_stop()
	is_out = false
	is_guarding = false
	visible = false
	_shield = 0.0
	duo.members.erase(self)
	vanished.emit()


## 시에나이드가 쓰러졌다.
func dismiss() -> void:
	if not is_out:
		queue_free()
		return
	_stop()
	duo.members.erase(self)
	gone = true


## 시에나이드에게 날아가며 검이 된다.
func fly_to(at: Vector2, time: float) -> void:
	_stop()
	_act("turn", time)
	_busy = time * tempo
	_after(time - 0.2, func(): _dash(at, maxf(position.distance_to(at), 1.0) / 0.18))


func _ghost_color() -> Color:
	return DARK


# --- 때마다 ---

func step(delta: float, alone: bool) -> void:
	if is_guarding:
		_stand_guard(delta)
	super(delta, alone)


## 막아선 채 플레이어 쪽으로 천천히 돈다.
func _stand_guard(delta: float) -> void:
	_busy = 0.1
	_guard_angle = rotate_toward(_guard_angle, _lady.position.angle_to_point(_player.position), Balance.PARTNER_GUARD_TURN * delta)
	position = position.move_toward(_lady.position + Vector2.from_angle(_guard_angle) * 24.0, 320.0 * delta)
	_sprite.flip_h = position.x < _lady.position.x


func start_guard() -> void:
	give_up()
	is_guarding = true
	_guard_angle = _lady.position.angle_to_point(_player.position)


## 플레이어가 막고 있는 쪽에서 때리는지
func blocks_lady() -> bool:
	return is_out and is_guarding and is_able() \
			and absf(angle_difference(_guard_angle, _lady.position.angle_to_point(_player.position))) <= Balance.PARTNER_GUARD_ANGLE


func _use_skill() -> void:
	if _lady.is_calling():
		_wait = 0.1
		return
	super()


func _can_use(skill: String) -> bool:
	return skill != "_release" or stacks >= Balance.PARTNER_RELEASE_STACKS


# --- 축적 ---

func on_skilled() -> void:
	_lady.weigh(Balance.JUDGE_HIT, 0)


func reduce(amount: float) -> float:
	return super(amount) * _lady.mood_power()


func _against(_fighter: Fighter) -> float:
	return Duo.DAMAGE * (1.0 + stacks * Balance.STACK_POWER) * _lady.mood_power()


## 공격하고 나면 축적이 절반으로 줄어든다.
func _on_land(_hit_player: bool) -> void:
	stacks = 0 if _spends_all else stacks >> 1
	_spends_all = false


## 죽지 않고 검으로 돌아간다.
func lose(amount: float) -> bool:
	if not is_out:
		return false
	var before := hp
	var is_down := super(amount)
	_lost += maxf(before - maxf(hp, 0.0), 0.0) / max_hp
	var count := int(_lost * 100.0 + 0.001)
	_lost = maxf(_lost - count / 100.0, 0.0)
	stacks = mini(stacks + count * Balance.STACK_GAIN, Balance.STACK_MAX)
	if is_down:
		hp = 0.0
		_effects.play("do_appear", position + Vector2(0, -14))
		_lady.on_felled()
	return false


# --- 기술 ---

func _face(way: Vector2) -> void:
	if absf(way.x) > 0.05:
		_sprite.flip_h = way.x < 0.0


## 발도: 가는 직선을 그으며 스쳐 지나간다.
func _draw_out() -> void:
	noted.emit("발도")
	var way := _aim()
	var from := position
	var to := from + way * Balance.PARTNER_DRAW.x
	_face(way)
	_act("draw", Balance.PARTNER_DRAW_TIME)
	_warn(DangerShape.line(from, to, Balance.PARTNER_DRAW.y), Balance.PARTNER_DRAW_TIME, Balance.PARTNER_DRAW_POWER, func():
		_effects.line(from + CHEST, way, Balance.PARTNER_DRAW.x, DARK)
		_dash(_stay_in(from, to), 1200.0)
		shaken.emit(2.0))


## 줄을 벗어나지 않고 무대 안에서 멈출 자리
func _stay_in(from: Vector2, to: Vector2) -> Vector2:
	var inner := Rect2(_area.position + Vector2(20, 30), _area.size - Vector2(40, 38))
	for i in 20:
		var at := to.lerp(from, i / 20.0)
		if inner.has_point(at):
			return at
	return from


## 되갚기: 쌓인 축적을 한꺼번에 터뜨린다.
func _release() -> void:
	noted.emit("되갚기")
	_act("release", Balance.PARTNER_RELEASE_TIME)
	var at := position
	_warn_circle(at, Balance.PARTNER_RELEASE_RADIUS, Balance.PARTNER_RELEASE_TIME, Balance.PARTNER_RELEASE_POWER, func():
		_spends_all = true
		_effects.wave(at, Balance.PARTNER_RELEASE_RADIUS, DARK)
		shaken.emit(5.0))


## 그림자 걸음: 플레이어의 등 뒤에 나타나 벤다.
func _shadow_step() -> void:
	noted.emit("그림자 걸음")
	_effects.play("puff", position + Vector2(0, -12))
	var way := _player.facing
	var at := (_player.position - way * Balance.PARTNER_STEP_BEHIND).clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))
	position = at
	_was = at
	way = _aim()
	_face(way)
	_act("step", Balance.PARTNER_STEP_TIME)
	_warn(DangerShape.arc(at, way, Balance.PARTNER_STEP.x, deg_to_rad(Balance.PARTNER_STEP.y)), Balance.PARTNER_STEP_TIME, Balance.PARTNER_STEP_POWER, func():
		_effects.play("do_slash", at + CHEST, way.angle(), Balance.PARTNER_STEP.x / SLASH_DRAWN, false, way.x < 0.0)
		shaken.emit(2.0))


func _stop() -> void:
	super()
	_spends_all = false
	if _lady:
		_lady.lose_blade()


## 머리 위의 축적
func _draw_over() -> void:
	super()
	if stacks <= 0:
		return
	var at := Vector2(-22, -72)
	_over.draw_texture(STACK, at - Vector2(4, 5))
	_over.draw_rect(Rect2(at + Vector2(9, -1), Vector2(36, 6)), Color("0c0a10"))
	_over.draw_rect(Rect2(at + Vector2(10, 0), Vector2(ceilf(34.0 * stacks / Balance.STACK_MAX), 4)), Color("e8dcff") if stacks >= Balance.PARTNER_RELEASE_STACKS else DARK)

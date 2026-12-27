class_name BossRuen
extends OfficeBoss
## 뤼엔: 신탁 단말기 카두세우스에서 아홉 무기 가운데 하나를 꺼내 쓴다. 느린 무기는 약하고, 빠른 무기는 아프다.
## 순서도 박자도 정해져 있지 않고, 꺼낸 무기를 거두고 다른 무기로 바꿔 쥐기도 한다.
## 무기를 쓸 때마다 대행 - 헤르메스가 쌓이고, 9가 되면 아홉 무기를 처음부터 끝까지 이어서 휘두른다.

signal shaken(power: float)

const BARE_SHEET := preload("res://assets/sprites/boss_ruen_bare.png")
static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_ruen.png")
static var BARE_MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_ruen_bare.png")
## 무기가 쌓는 헤르메스 -> [예고(초), 피해의 배수]
const TIERS := {1: [1.15, 1.4], 2: [0.95, 2.2], 3: [0.78, 3.2]}
## 무기마다 빨간 자리에서 걸어 나와야 하는 가장 먼 거리(도트)
const WAY_OUT := {"axe": 34.0, "stiletto": 12.0, "bastard": 16.0, "maul": 66.0, "rapier": 12.0, "greatsword": 50.0, "chain": 34.0, "cone": 42.0, "scythe": 88.0}
const NOTICE := 0.35 ## 빨간 자리를 알아보고 발을 떼는 시간(초)
const FAIR_SPEED := 86.0 ## 첫 보스 웨이브의 예고는 이 속도(민첩 10)로도 걸어 나올 수 있게 준다.
const FAIR_SPEED_STEP := 2.0 ## 웨이브마다 그 속도가 빨라져, 예고가 원래 길이로 돌아간다.
const SIZE := 1.25 ## 테크의 무기보다 이만큼 크다.
const WALK := 74.0
const CLOSE_IN := 0.2 ## 짧은 무기를 쓰기 전에 다가서는 시간(초)
const CLOSE_SPEED := 620.0
const CHARGE_SPEED := 1100.0
const REPLICA_POWER := 1.2 ## 레플리카의 공격이 더 아픈 정도
const REPLICA_WARN := 0.72 ## 레플리카에서 무기마다의 예고(초)
const REPLICA_GAP := 0.84
const REPLICA_START := 0.9
const REPLICA_BREATH := 0.12 ## 한 무기가 떨어지고 다음 무기를 겨누기까지의 시간(초)
const REPLICA_REST := 2.4 ## 레플리카를 다 쓰고 숨을 고르는 시간(초). 때릴 기회다.
const SECOND_INTERVAL := 1.1
const RHYTHM := Vector2(0.2, 1.45) ## 다음 무기까지의 간격에 곱하는 값의 범위
const PACE := Vector2(0.86, 1.2) ## 예고에 곱하는 값의 범위
const AGAIN := 0.2 ## 무기를 곧바로 하나 더 꺼낼 확률
const SECOND_AGAIN := 0.38 ## 2막
const AGAIN_WAIT := 0.12
const SWITCH := 0.24 ## 꺼낸 무기를 거두고 다른 무기로 바꿔 쥘 확률
const TRIAL_SWITCH := 0.36
const SWITCH_TIME := Vector2(0.25, 0.5) ## 바꿔 쥐기까지의 시간(초)
const SLIP := 0.3 ## 무기를 꺼내기 전에 플레이어 둘레의 다른 자리로 파고들 확률
const SLIP_SPEED := 900.0
const SLIP_TIME := 0.15
const LIE := 0.4 ## 시련에서 머리 위에 다른 무기의 이름을 띄울 확률
const TWIN := 0.5 ## 시련에서 약한 무기를 하나 더 꺼내 겹칠 확률
const TWIN_WAIT := 0.35
const PIP := Vector2(5, 3)

var hermes := 0 ## 대행 - 헤르메스
var is_blue := false ## 레플리카를 쓴 뒤라 푸른빛이 섞인다.

var _fair_speed := FAIR_SPEED
var _around := 1.0 ## 플레이어 둘레를 도는 방향
var _turn_wait := 0.0


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	faction = "index" # 검지
	keep = 58.0
	skill_interval = 1.45
	_set_motion(MOVES, BossMotion.ROWS.ruen)
	_fair_speed += FAIR_SPEED_STEP * maxi(wave - 10, 0)


## 예고가 그 무기의 자리에서 걸어 나올 시간보다 짧지 않게 한다. 시련에서는 봐주지 않는다.
func _fair(id: String, time: float) -> float:
	return time if trial else maxf(time, NOTICE + WAY_OUT[id] / _fair_speed)


func status() -> String:
	return "%d" % hermes if hermes > 0 else ""


func status_icon() -> String:
	return "hermes"


func _next_wait() -> float:
	return AGAIN_WAIT if randf() < (SECOND_AGAIN if second else AGAIN) else super() * randf_range(RHYTHM.x, RHYTHM.y)


func _use_skill() -> void:
	if hermes >= RuenArms.HERMES_MAX:
		in_gimmick = true
		_replica()
		return
	var arm: Dictionary = RuenArms.LIST.filter(func(one): return not is_locked(one.id)).pick_random()
	var use := _switch.bind(arm) if randf() < (TRIAL_SWITCH if trial else SWITCH) else _take.bind(arm)
	if randf() < SLIP:
		_slip()
		_after(SLIP_TIME, use)
	else:
		use.call()


func _skill_names() -> Array:
	return RuenArms.LIST.map(func(arm): return arm.id)


## 플레이어 둘레의 아무 쪽으로나 순식간에 파고든다.
func _slip() -> void:
	_dash(_player.position + Vector2.from_angle(randf() * TAU) * randf_range(46.0, 104.0), SLIP_SPEED)


## 한 무기를 겨누다가 거두고, 자리를 옮기며 다른 무기로 바꿔 쥔다.
func _switch(arm: Dictionary) -> void:
	noted.emit(arm.name)
	_swing(arm.id, _fair(arm.id, TIERS[arm.hermes][0]), TIERS[arm.hermes][1])
	_later.clear()
	_after(randf_range(SWITCH_TIME.x, SWITCH_TIME.y), func():
		danger.clear(self)
		_slip()
		_after(SLIP_TIME, _take.bind(RuenArms.LIST.filter(func(other): return other.id != arm.id).pick_random())))


func _take(arm: Dictionary) -> void:
	# 불신의 시련에서는 뜨는 이름을 믿을 수 없다. 빨간 자리만이 진짜다.
	noted.emit(RuenArms.LIST.pick_random().name if trial and randf() < LIE else arm.name)
	hermes = mini(hermes + arm.hermes, RuenArms.HERMES_MAX)
	queue_redraw()
	var tier: Array = TIERS[arm.hermes]
	_draw_arm(arm.id, _fair(arm.id, tier[0] * randf_range(PACE.x, PACE.y)), tier[1])
	if trial and randf() < TWIN:
		var light := RuenArms.LIST.filter(func(other): return other.hermes == 1 and other.id != arm.id)
		_after(CLOSE_IN + TWIN_WAIT, _swing.bind(light.pick_random().id, TIERS[1][0], TIERS[1][1]))


## 옆으로 돌다가 갑자기 방향과 거리를 바꾼다.
func _walk(delta: float) -> bool:
	_turn_wait -= delta
	var inner := _area.grow(-30)
	if _turn_wait <= 0.0 or not inner.has_point(position):
		_turn_wait = randf_range(0.3, 1.3)
		_around = [-1.0, 1.0].pick_random()
		keep = randf_range(40.0, 115.0)
	var goal := _player.position + _player.position.direction_to(position).rotated(_around * 0.7) * keep
	position = position.move_toward(goal.clamp(inner.position, inner.end), WALK * stride() * delta)
	return true


## 짧은 무기는 닿는 곳까지 다가선 뒤에 겨눈다.
func _draw_arm(id: String, time: float, ratio: float) -> void:
	var reach := _reach_of(id)
	var gap := position.distance_to(_player.position)
	if reach > 0.0 and gap > reach:
		_dash(_player.position - _aim() * reach, CLOSE_SPEED)
		_after(CLOSE_IN, _swing.bind(id, time, ratio))
	else:
		_swing(id, time, ratio)


## 이보다 멀면 다가간다. 멀리 닿는 무기는 0
static func _reach_of(id: String) -> float:
	if RuenArms.CIRCLES.has(id):
		return RuenArms.CIRCLES[id][0] * SIZE
	return {"stiletto": 46.0, "greatsword": 70.0, "scythe": 110.0}.get(id, 0.0)


func _swing(id: String, time: float, ratio: float) -> void:
	var from := position
	var way := _aim()
	if absf(way.x) > 0.05:
		_sprite.flip_h = way.x < 0.0
	_act(id, time)
	var show := func(to := Vector2.INF): RuenArms.show(_effects, id, from, way, SIZE, is_blue, to)
	match id:
		"axe", "maul":
			_warn_circle(RuenArms.center(id, from, way, SIZE), RuenArms.CIRCLES[id][1] * SIZE, time, ratio, func():
				show.call()
				if id == "maul":
					shaken.emit(4.0), _burst)
		"bastard":
			_warn(RuenArms.spiral(RuenArms.center(id, from, way, SIZE), way, RuenArms.CIRCLES[id][1] * SIZE), time, ratio, show, _burst)
		"stiletto", "rapier":
			var to: Vector2 = from + way * RuenArms.LINES[id][0] * SIZE
			_warn(DangerShape.line(from, to, RuenArms.LINES[id][1] * SIZE), time, ratio, show.bind(to), _burst)
		"greatsword", "scythe":
			_warn(DangerShape.arc(from, way, RuenArms.ARCS[id][0] * SIZE, deg_to_rad(RuenArms.ARCS[id][1])), time, ratio, func():
				show.call()
				shaken.emit(3.0), _burst)
		"chain":
			_whip(time, ratio)
		"cone": # 무대 끝까지 돌진한다.
			var to: Vector2 = _across(from, way)[1]
			_warn(RuenArms.horn(from, to, RuenArms.LINES.cone[1] * SIZE), time, ratio, func():
				show.call(to)
				_dash(to, CHARGE_SPEED)
				shaken.emit(4.0), _burst)


## 플레이어 가까이의 원 하나만 빼고 무대 전체를 후려친다.
func _whip(time: float, ratio: float) -> void:
	var inner := _area.grow(-RuenArms.SAFE)
	var spot := RuenArms.safe_spot(_player.position).clamp(inner.position, inner.end)
	_warn(DangerShape.outside(_area, spot, RuenArms.SAFE), time, ratio, func():
		RuenArms.show(_effects, "chain", spot, Vector2.RIGHT, 1.0, is_blue)
		shaken.emit(5.0), _burst)


## 맞은 우리 편에게 튀는 섬광
func _burst(fighter: Fighter) -> void:
	RuenArms.burst(_effects, fighter.position, is_blue)


# --- 퓨리오소 - 레플리카 ---

## 아홉 무기를 차례로 모두 쓴다. 은신, 보호막, 피해 감소로는 막을 수 없고 빨간 자리에서 벗어나야 한다.
func _replica() -> void:
	noted.emit("퓨리오소 - 레플리카")
	relentless = true
	_effects.play("whiskey", position + CHEST, 0.0, 1.6)
	shaken.emit(5.0)
	_after(REPLICA_START * 0.5, func(): noted.emit(RuenArms.QUOTE))
	var at := REPLICA_START
	for i in RuenArms.LIST.size():
		var arm: Dictionary = RuenArms.LIST[i]
		var close := CLOSE_IN if _reach_of(arm.id) > 0.0 else 0.0
		var time := _fair(arm.id, REPLICA_WARN - close)
		_after(at, func():
			hermes = RuenArms.HERMES_MAX - 1 - i
			queue_redraw()
			_draw_arm(arm.id, time, TIERS[arm.hermes][1] * REPLICA_POWER))
		at += maxf(REPLICA_GAP, close + time + REPLICA_BREATH) * randf_range(1.0, 1.35) # 순서는 정해져 있어도 박자는 알 수 없다.
	_after(at + 0.1, _finish_replica)


func _finish_replica() -> void:
	relentless = false
	hermes = 0
	is_blue = true
	queue_redraw()
	_busy = maxf(_busy, REPLICA_REST * tempo)


## 레플리카가 끊기면 쌓은 것도 사라진다.
func _stop() -> void:
	super()
	if relentless:
		relentless = false
		hermes = 0
		queue_redraw()


# --- 2막 ---

## 상처를 가린 가면이 깨져 떨어진다.
func _on_second() -> void:
	_effects.shatter(position + Vector2(0, -40))
	_sprite.texture = BARE_SHEET
	_motion.texture = BARE_MOVES
	skill_interval = SECOND_INTERVAL


## 머리 위의 아홉 칸: 쌓인 대행 - 헤르메스
func _draw() -> void:
	var width := RuenArms.HERMES_MAX * (PIP.x + 1.0) - 1.0
	var at := Vector2(-roundf(width / 2.0), -68)
	draw_rect(Rect2(at - Vector2.ONE, Vector2(width, PIP.y) + Vector2.ONE * 2.0), Color("0c0a10"))
	for i in RuenArms.HERMES_MAX:
		draw_rect(Rect2(at + Vector2(i * (PIP.x + 1.0), 0), PIP), (RuenArms.BLUE if is_blue else Color("e8e4ee")) if i < hermes else Color("34303c"))

class_name BossJogam
extends OfficeBoss
## 조감: 정확한 간격으로 내리치고, 2막에는 무대 가운데의 시곗바늘이 한 바퀴씩 돈다.

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_jogam.png")
const RINGS := 3
const SWEEP_INTERVAL := 15.0
const SWEEP_TIME := 6.0
const SWEEP_WARNING := 1.2 ## 돌기 전에 멈춰 있는 시간
const HAND_LENGTH := 186.0
const HAND_WIDTH := 11.0
const RISE_HP := 0.5 ## 야미가 되살렸을 때의 체력
const RISE_TIME := 2.0

var _sweep_wait := 0.0
var _sweep := 0.0 ## 바늘이 도는 남은 시간(예고 포함)
var _angle := 0.0
var _hand := {} ## danger에 올려 둔 바늘의 예고
var _moves_left: Array[String] = [] ## 똑딱에서 남은 동작
var _clock := Node2D.new()


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	_set_motion(MOVES, BossMotion.ROWS.jogam)
	_skills = [_slam, _ground, _harpoon]
	_clock.top_level = true
	_clock.z_index = -6
	_clock.draw.connect(_draw_clock)
	add_child(_clock)


func status() -> String:
	return "강림" if second else ""


func status_icon() -> String:
	return "faith"


func _on_second() -> void:
	noted.emit("백야")
	_effects.play("ground", _area.get_center(), 0.0, 2.4)
	_clock.queue_redraw()


func _passive_step(delta: float) -> void:
	if not second:
		return
	_sweep_wait -= delta
	if _sweep <= 0.0:
		return
	_sweep -= delta
	if _sweep < SWEEP_TIME:
		_angle += TAU / SWEEP_TIME * delta
		_hand.warned = false
	var center := _area.get_center()
	_hand.shape = DangerShape.line(center, center + Vector2.from_angle(_angle) * HAND_LENGTH, HAND_WIDTH)
	for person in _player.people():
		if _sweep < SWEEP_TIME and _hand.shape.has(person.position):
			person.take_damage(Piece.dice(1, damage * heft(3.0)), self)
	if _sweep <= 0.0:
		_remove_hand()


func _use_gimmick() -> bool:
	if not second or _sweep_wait > 0.0:
		return false
	_sweep_wait = SWEEP_INTERVAL
	_sweep = SWEEP_WARNING + SWEEP_TIME
	# 플레이어의 반대쪽에서 돌기 시작한다.
	_angle = _area.get_center().angle_to_point(_player.position) + PI
	_hand = danger.add_moving(DangerShape.line(Vector2.ZERO, Vector2.RIGHT, 1.0))
	_motion.strike("clock")
	return true


func _on_land(_hit_player: bool) -> void:
	if not _moves_left.is_empty():
		_motion.strike(_moves_left.pop_front())


func _slam() -> void:
	var at := _player.position
	_act("slam", 0.6)
	_warn_circle(at, 36.0, 0.6, 2.0, func(): _effects.play("clock", at, 0.0, 1.15))


## 땅다지기: 고리가 안에서 밖으로 퍼진다. 고리와 고리 사이는 비어 있다.
func _ground() -> void:
	var at := position
	_act("stomp", 0.7)
	for i in RINGS:
		var inner := 14.0 + i * 50.0
		_after(i * 0.5, func():
			_warn(DangerShape.ring(at, inner, inner + 30.0), 0.7, 2.0, func():
				_motion.strike("stomp2" if i % 2 else "stomp")
				_effects.play("ground", at, 0.0, (inner + 30.0) / 78.0)))


func _harpoon() -> void:
	_act("jab", 0.6)
	for i in 3:
		_after(i * 0.6, func():
			var at := _player.position
			_effects.play("barrage", at + Vector2(0, -14))
			_warn_circle(at, 28.0, 0.6, 1.5, func():
				_motion.strike(["jab", "jab2", "jab3"][i])
				_effects.play("harpoon", at + Vector2(0, -14))
				if i == 2:
					_dash(at + at.direction_to(position) * 30.0, 700.0)))


## 야미가 서 있으면 한 번 되살아난다.
func lose(amount: float) -> bool:
	var mate := duo.other(self) if duo else null
	if amount < hp or not mate is BossYami or not mate.atone():
		return super(amount)
	hp = max_hp * RISE_HP
	second = true
	_stop()
	duo.break_joint(self)
	_stagger = RISE_TIME
	noted.emit("부활")
	_effects.play("holy_form", position + Vector2(0, -30))
	return false


func _stop() -> void:
	super()
	_moves_left.clear()
	_remove_hand()


func _remove_hand() -> void:
	_sweep = 0.0
	danger.remove_moving(_hand)
	_hand = {}


func _draw_clock() -> void:
	var center := _area.get_center()
	var pale := Color("e8dcb8", 0.35)
	for i in 240:
		_clock.draw_rect(Rect2((center + Vector2.from_angle(TAU * i / 240.0) * 176.0).round(), Vector2(2, 2)), pale)
	for i in 60:
		var way := Vector2.from_angle(TAU * i / 60.0)
		for j in (14 if i % 5 == 0 else 5):
			_clock.draw_rect(Rect2((center + way * (170.0 - j)).round(), Vector2(2, 2) if i % 5 == 0 else Vector2.ONE), pale)


# --- 시련 ---

func _trial_skills() -> Array[Callable]:
	return [_tick_tock]


## 똑딱: 십자 모양의 바늘이 플레이어를 지나고, 박자마다 45도씩 돌아간다.
func _tick_tock() -> void:
	_moves_left = []
	for beat in (4 if second else 3):
		var move := "tock" if beat % 2 else "tick"
		_moves_left.append_array([move, move]) # 박자마다 줄 두 개가 함께 떨어진다.
	_act("tick", 0.8)
	for beat in (4 if second else 3):
		_after(beat * 0.5, func():
			var at := _player.position
			_effects.play("clock", at, 0.0, 0.8)
			for i in 2:
				_cut(at, Vector2.from_angle(beat * PI / 4 + i * PI / 2), 9.0, 0.8, 2.0, Color("f0dc9a")))

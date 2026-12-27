class_name BossGayeomae
extends OfficeBoss
## 가여매: 맞을 때마다 죄가 쌓여 심판받는다. 2막에는 깨져가는 알을 모두 깨야 쓰러진다.

signal eggs_laid(spots: Array[Vector2])

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_gayeomae.png")
const SIN_MAX := 3
const SIN_RATIO := 0.15
const SIN_FADE := 8.0
const EGGS := 3
const EGG_HP := 0.025
const CLOUD_TIME := 3.0

var is_waiting := false ## 체력이 0이 되어 알이 깨지기를 기다린다. 이때는 맞지 않는다.

var _sin := 0
var _sin_left := 0.0


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	_set_motion(MOVES, BossMotion.ROWS.gayeomae)
	_skills = [_triple, _curtain, _cross]


func status() -> String:
	return "깨져가는 알" if is_waiting else "%d/%d" % [_sin, SIN_MAX]


func status_icon() -> String:
	return "egg" if is_waiting else "sin"


func _passive_step(delta: float) -> void:
	if _sin > 0:
		_sin_left -= delta
		if _sin_left <= 0.0:
			_sin -= 1
			_sin_left = SIN_FADE


func _on_land(hit_player: bool) -> void:
	if not hit_player:
		return
	_sin += 1
	_sin_left = SIN_FADE
	if _sin >= SIN_MAX:
		_sin = 0
		noted.emit("심판")
		_effects.play("judgement", _player.position + Vector2(0, -14))
		# 심판으로는 죽지 않는다.
		_player.take_sure_damage(_player.beside_blow(minf(_player.stats.max_hp() * SIN_RATIO, maxf(_player.hp - 1.0, 0.0))))


func lose(amount: float) -> bool:
	if is_waiting:
		return false
	if super(amount):
		is_waiting = true
		hp = 1.0
		_stop()
		noted.emit("종말새")
		var spots: Array[Vector2] = []
		var turn := randf() * TAU
		for i in EGGS:
			spots.append(_area.get_center() + Vector2.from_angle(turn + TAU * i / EGGS) * 120.0)
		eggs_laid.emit(spots)
	return false


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	if is_waiting and alone:
		fallen.emit(false)


func _triple() -> void:
	_act("cut", 0.6)
	for i in 3:
		_after(i * 0.3, func():
			var ends := _across(_player.position, _aim().rotated([0.0, 0.9, -0.9][i]))
			var middle := _player.position
			var way := ends[0].direction_to(ends[1])
			_warn(DangerShape.line(middle - way * 110.0, middle + way * 110.0, 11.0), 0.6, 1.2, func():
				_motion.strike(["cut", "cut2", "cut3"][i])
				_effects.line(middle - way * 110.0, way, 220.0, Color("ff9a88"))))


func _curtain() -> void:
	var at := position
	_act("curtain", 0.8)
	_warn_circle(at, 96.0, 0.8, 2.5, func():
		_effects.play("curtain", at, 0.0, 96.0 / 78.0)
		_cover(_player.position, 9, Vector2(40, 100), CLOUD_TIME))


func _cross() -> void:
	var way := _aim()
	var ends := _across(position, way)
	_act("pierce", 1.0)
	_warn(DangerShape.line(ends[0], ends[1], 24.0), 1.0, 4.0, func():
		_show_line("cloudcut", ends[0], ends[1], 124.0)
		_dash(ends[1] - way * 24.0, 1200.0))


# --- 시련 ---

func _trial_skills() -> Array[Callable]:
	return [_cage]


## 새장: 네 줄이 플레이어를 가두고, 이어서 한가운데가 터진다. 가운데와 창살 사이에 서야 한다.
func _cage() -> void:
	var at := _player.position
	var turn := randf() * PI / 2
	_act("cage", 0.8)
	for i in 4:
		var way := Vector2.from_angle(turn + i * PI / 2)
		var middle := at + way * 60.0
		var side := way.orthogonal() * 120.0
		_warn(DangerShape.line(middle - side, middle + side, 11.0), 0.8, 2.0, func(): _effects.line(middle - side, side.normalized(), 240.0, Color("ff9a88")))
	_after(0.35, func(): _warn_circle(at, 30.0, 0.85, 3.0, func():
		_motion.strike("cut3")
		_effects.play("curtain", at, 0.0, 30.0 / 78.0)))
	_after(1.1, func(): _warn(DangerShape.ring(at, 30.0, 100.0), 0.9, 2.5, func():
		_motion.strike("curtain")
		_effects.play("curtain", at, 0.0, 100.0 / 78.0)))

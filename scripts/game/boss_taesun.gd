class_name BossTaesun
extends TerraBoss
## 오태순: 연기 속으로 사라졌다 나타나 베고, 빛을 모아 타누를 지킨다.

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_taesun.png")
const LIGHT := Color("ffe08a")
const HIDE_TIME := 1.5
const AMBUSH := 1.5 ## 연막 다음 공격의 배수
const SHINE_TIME := 2.0
const SHINE_HITS := 3
const AID := 0.04
const RELEASE_INTERVAL := 12.0
const SAFE_RADIUS := 42.0
const BOMB_INTERVAL := 14.0 ## 시련: 연막탄
const BOMB_TIME := 5.0
const BOMB_RADIUS := 100.0
const SMOKE := Color("9aa0aa")

var _hidden := 0.0
var _ambush := 1.0
var _shine := 0.0
var _hits := 0
var _release_wait := 6.0
var _bomb_wait := 5.0
var _bomb_left := 0.0 ## 연기가 걷힐 때까지
var _bomb_at := Vector2.ZERO


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 60.0
	_skills = [_smoke, _cross, _aid]
	_set_motion(MOVES, BossMotion.ROWS.taesun)


func status() -> String:
	return "성검의 빛 %d/%d" % [_hits, SHINE_HITS] if _shine > 0.0 else super()


func status_icon() -> String:
	return "light" if _shine > 0.0 else super()


## 연기 속에 있는 동안에는 맞지 않는다.
func body() -> Array[Vector2]:
	return [] if _hidden > 0.0 else super()


func _use_gimmick() -> bool:
	if trial and _bomb_wait <= 0.0:
		_throw_bomb()
		return true
	if not left_alone or _release_wait > 0.0:
		return false
	_release_wait = RELEASE_INTERVAL
	noted.emit("성검개방")
	_act("release", 1.8)
	var at := position
	_warn(DangerShape.outside(_area, at, SAFE_RADIUS), 1.8, 3.0 * _spend(), func(): _effects.play("release", _area.get_center(), 0.0, 1.9))
	return true


func _passive_step(delta: float) -> void:
	_bomb_wait -= delta
	_bomb_left -= delta
	for person in _player.people():
		if _bomb_left > 0.0 and person.position.distance_to(_bomb_at) < BOMB_RADIUS:
			person.dimmed_left = maxf(person.dimmed_left, 0.2)
	if left_alone:
		_release_wait -= delta
	if _hidden > 0.0:
		_hidden -= delta
		_busy = 0.1
		if _hidden <= 0.0:
			_show_up()
	if _shine > 0.0:
		_shine -= delta
		_busy = 0.1
		_sprite.modulate *= Color(1.5, 1.4, 0.9)
		if _shine <= 0.0:
			_give_light()


func _smoke() -> void:
	_effects.play("smoke", position + Vector2(0, -8), 0.0, 1.2)
	_hidden = HIDE_TIME
	_motion.stop()
	_sprite.visible = false


func _show_up() -> void:
	_sprite.visible = true
	_ambush = AMBUSH
	_motion.strike("appear")
	var inner := _area.grow(-30)
	position = (_player.position + Vector2.from_angle(randf() * TAU) * 62.0).clamp(inner.position, inner.end)
	_effects.play("smoke", position + Vector2(0, -8), 0.0, 0.8)


## 연기 속에 있는 동안에는 동작 그림도 보이지 않는다.
func _show_motion(on: bool) -> void:
	super(on)
	if _hidden > 0.0:
		_sprite.visible = false
		_motion.visible = false


func _spend() -> float:
	var power := _ambush
	_ambush = 1.0
	return power


func _cross() -> void:
	var power := _spend()
	_act("cross", 0.9)
	if left_alone:
		_after(1.2, _act.bind("cross2", 0.4))
	for i in (2 if left_alone else 1):
		_after(i * 0.7, func(): _cross_at(_player.position, 84.0, 11.0, 0.9, 2.0 * power, LIGHT))


## 성검의 빛: 다 모이면 타누에게 보호막을 준다.
func _aid() -> void:
	_shine = SHINE_TIME
	_hits = 0
	_motion.wind("aid", SHINE_TIME)
	noted.emit("성검의 빛")


func _give_light() -> void:
	_motion.land()
	var mate := duo.other(self) if duo else null
	if mate == null:
		return
	mate.shield = mate.max_hp * AID
	_effects.play("aid", mate.position + Vector2(0, -24))


func hit(amount: float, push: Vector2) -> bool:
	if _shine > 0.0:
		_hits += 1
		if _hits >= SHINE_HITS:
			_shine = 0.0
			_motion.stop()
			noted.emit("빛이 흩어짐")
	return super(amount, push)


func on_left_alone() -> void:
	super()
	_skills.erase(_aid)
	if _shine > 0.0:
		_motion.stop()
	_shine = 0.0
	noted.emit("성검현현")
	_effects.play("holy_form", position + Vector2(0, -30))


func _stop() -> void:
	super()
	_shine = 0.0
	if _hidden > 0.0:
		_hidden = 0.0
		_sprite.visible = true


# --- 시련 ---

func _trial_skills() -> Array[Callable]:
	return [_sword_rain]


## 연막탄: 터진 자리에 연기가 깔려 붉은 영역까지 가린다. 연기 속에서는 시야도 좁아진다.
func _throw_bomb() -> void:
	_bomb_wait = BOMB_INTERVAL
	noted.emit("연막탄")
	_act("throw", 1.0)
	var at := _player.position
	_warn_circle(at, 40.0, 1.0, 1.5, func():
		_effects.play("smoke", at + Vector2(0, -8), 0.0, 1.6)
		_bomb_at = at
		_bomb_left = BOMB_TIME
		_cover(at, 5, Vector2(8, 30), BOMB_TIME, SMOKE)
		_cover(at, 11, Vector2(50, BOMB_RADIUS), BOMB_TIME, SMOKE))


## 빛의 비: 플레이어의 자리와 그 둘레 세 곳에 십자 베기가 잇달아 떨어진다.
func _sword_rain() -> void:
	var power := _spend()
	var turn := randf() * TAU
	_act("rain", 0.85)
	for i in 4:
		_after(i * 0.35, func():
			var at := _player.position + (Vector2.ZERO if i == 0 else Vector2.from_angle(turn + TAU * i / 3.0) * 46.0)
			_cross_at(at, 60.0, 10.0, 0.85, 1.7 * power, LIGHT))

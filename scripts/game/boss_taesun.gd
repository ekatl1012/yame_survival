class_name BossTaesun
extends TerraBoss
## 오태순: 연기 속으로 사라졌다 나타나 베고, 빛을 모아 타누를 지킨다.

const LIGHT := Color("ffe08a")
const HIDE_TIME := 1.5
const AMBUSH := 1.5 ## 연막 다음 공격의 배수
const SHINE_TIME := 2.0
const SHINE_HITS := 3
const AID := 0.04
const RELEASE_INTERVAL := 12.0
const SAFE_RADIUS := 42.0

var _hidden := 0.0
var _ambush := 1.0
var _shine := 0.0
var _hits := 0
var _release_wait := 6.0


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 60.0
	_skills = [_smoke, _cross, _aid]


func status() -> String:
	return "성검의 빛 %d/%d" % [_hits, SHINE_HITS] if _shine > 0.0 else super()


func status_icon() -> String:
	return "light" if _shine > 0.0 else super()


## 연기 속에 있는 동안에는 맞지 않는다.
func body() -> Array[Vector2]:
	return [] if _hidden > 0.0 else super()


func _use_gimmick() -> bool:
	if not left_alone or _release_wait > 0.0:
		return false
	_release_wait = RELEASE_INTERVAL
	noted.emit("성검개방")
	var at := position
	_warn(DangerShape.outside(_area, at, SAFE_RADIUS), 1.8, 3.0 * _spend(), func(): _effects.play("release", _area.get_center(), 0.0, 1.9))
	return true


func _passive_step(delta: float) -> void:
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
	_sprite.visible = false


func _show_up() -> void:
	_sprite.visible = true
	_ambush = AMBUSH
	var inner := _area.grow(-30)
	position = (_player.position + Vector2.from_angle(randf() * TAU) * 62.0).clamp(inner.position, inner.end)
	_effects.play("smoke", position + Vector2(0, -8), 0.0, 0.8)


func _spend() -> float:
	var power := _ambush
	_ambush = 1.0
	return power


func _cross() -> void:
	var power := _spend()
	for i in (2 if left_alone else 1):
		_after(i * 0.7, func(): _cross_at(_player.position, 84.0, 11.0, 0.9, 2.0 * power, LIGHT))


## 성검의 빛: 다 모이면 타누에게 보호막을 준다.
func _aid() -> void:
	_shine = SHINE_TIME
	_hits = 0
	noted.emit("성검의 빛")


func _give_light() -> void:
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
			noted.emit("빛이 흩어짐")
	return super(amount, push)


func on_left_alone() -> void:
	super()
	_skills.erase(_aid)
	_shine = 0.0
	noted.emit("성검현현")
	_effects.play("holy_form", position + Vector2(0, -30))


func _stop() -> void:
	super()
	_shine = 0.0
	if _hidden > 0.0:
		_hidden = 0.0
		_sprite.visible = true

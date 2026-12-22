class_name Remains
extends Enemy
## 퇴행 시테러의 유해. 가까운 시테러가 와서 먹으면 강해진다. 세 번 맞히면 부서진다.

const TEXTURE := preload("res://assets/sprites/remains.png")
const HITS := 3
const CALL_REACH := 120.0
const BLINK := 1.5 ## 사라지기 전에 깜박이는 시간(초)

var family := ""
var eater: Seaborn
var others: Array[Enemy] ## 필드의 모든 적
var gone := false

var _left := Balance.REMAINS_TIME
var _hits := HITS
var _time := 0.0


func _init(new_family: String) -> void:
	family = new_family
	super({"hp": 1.0, "damage": 0.0, "speed": 0.0, "xp": 0}, TEXTURE, HITS)
	_sprite.offset = Vector2(0, 3 - TEXTURE.get_height() / 2.0)
	is_thing = true


func chase(_target: Fighter, delta: float) -> void:
	_tick(delta)
	_time += delta
	knockback = Vector2.ZERO
	_sprite.frame = HITS - maxi(_hits, 1)
	if eater == null:
		_left -= delta
		_call_eater()
	_sprite.visible = _left > BLINK or fmod(_time, 0.24) < 0.14
	if _left <= 0.0:
		vanish()


func _call_eater() -> void:
	var best := CALL_REACH
	for other in others:
		var distance := other.position.distance_to(position)
		if other is Seaborn and distance <= best and other.can_eat():
			best = distance
			eater = other
	if eater:
		eater.food = self


## Game이 다음 프레임에 치운다.
func vanish() -> void:
	gone = true


func hit(_amount: float, _push: Vector2) -> bool:
	_flash = 0.09
	_hits -= 1
	return _hits <= 0


## 맞은 것이 아닌 피해로는 부서지지 않는다.
func lose(_amount: float) -> bool:
	return false


func fall() -> void:
	super()
	vanish()

class_name Dummy
extends Enemy
## 연습장의 허수아비. 움직이지도 때리지도 않고, 맞은 만큼 바로 다시 차올라 쓰러지지 않는다.

const SHEET := preload("res://assets/sprites/scarecrow.png")
const TITLE := "허수아비"
const SWAY := 0.12

var _home := Vector2.ZERO
var _shaken := 0.0


func _init(wave: int, as_boss: bool) -> void:
	super({"hp": Balance.boss_stats(wave).hp, "damage": 0.0, "speed": 0.0, "xp": 0}, SHEET, 1)
	_sprite.offset = Vector2(0, 3 - SHEET.get_height() / 2.0)
	kind_id = "scarecrow"
	is_boss = as_boss
	is_huge = true
	always_seen = true


func stand(at: Vector2) -> void:
	_home = at
	position = at


func chase(_target: Fighter, delta: float) -> void:
	_tick(delta)
	position = _home # 밀리거나 끌려가도 제자리에 선다.
	knockback = Vector2.ZERO
	_shaken = maxf(_shaken - delta * 3.0, 0.0)
	_sprite.rotation = sin(_shaken * 20.0) * SWAY * _shaken


func hit(amount: float, push: Vector2) -> bool:
	_shaken = 1.0
	return super(amount, push)


## 준 피해를 셀 수 있게 한 번은 깎이고, Game이 센 다음에 refill()로 채운다.
func lose(amount: float) -> bool:
	hp -= amount
	return false


func refill() -> void:
	hp = max_hp


func can_flee() -> bool:
	return false

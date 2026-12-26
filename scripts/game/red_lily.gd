class_name RedLily
extends Enemy
## 보스 실라가 피운 붉은 수국. 곁에 실라가 있으면 혈흔이 빨리 쌓인다. 피해와 상관없이 두 번 맞으면 진다.

const SHEET := preload("res://assets/sprites/sila_lily.png")
const FRAMES := 4

var _time := randf() * 4.0


func _init() -> void:
	super({"hp": Balance.VBOSS_LILY_HITS, "damage": 0.0, "speed": 0.0, "xp": 0}, SHEET, FRAMES)
	_sprite.offset = Vector2(0, 4 - SHEET.get_height() / 2.0)
	is_thing = true
	on_board = true
	always_seen = true


func hit(_amount: float, _push: Vector2) -> bool:
	return super(1.0, Vector2.ZERO)


func chase(_target: Fighter, delta: float) -> void:
	_tick(delta)
	knockback = Vector2.ZERO
	_time += delta
	_sprite.frame = int(_time * 4.0) % FRAMES

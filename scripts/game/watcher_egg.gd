class_name WatcherEgg
extends Enemy
## 어둠파수꾼이 바닥에 낳은 알. 때가 되면 땅강아쥐 두 마리가 나온다. 낳은 어둠파수꾼이 쓰러지면 함께 사라진다.

signal hatched(at: Vector2)

const TEXTURE := preload("res://assets/sprites/ruin_watcher_egg.png")

var mother: RuinMob

var _left := Balance.FLOOR_EGG_TIME
var _time := 0.0


func _init(new_mother: RuinMob, wave: int) -> void:
	mother = new_mother
	var stats := Balance.dog_stats(wave)
	super({"hp": stats.hp * Balance.FLOOR_EGG_HP, "damage": 0.0, "speed": 0.0, "xp": 0}, TEXTURE, 3)
	_sprite.offset = Vector2(0, 3 - TEXTURE.get_height() / 2.0)
	is_thing = true


func chase(_target: Fighter, delta: float) -> void:
	_tick(delta)
	knockback = Vector2.ZERO
	_time += delta
	_left -= delta
	_sprite.frame = clampi(int((1.0 - _left / Balance.FLOOR_EGG_TIME) * 3.0), 0, 2)
	_sprite.position.x = roundf(sin(_time * 40.0)) if _left < 1.5 else 0.0
	if not is_instance_valid(mother) or mother.hp <= 0.0:
		gone = true
	elif _left <= 0.0:
		gone = true
		hatched.emit(position)

class_name Enemy
extends Node2D
## 모든 몹의 공통 동작: 플레이어를 쫓아와 문다. 몹을 추가할 때는 이 클래스를 상속한다.

const SHADOW := preload("res://assets/sprites/shadow.png")
const BITE_RANGE := 17.0
const BITE_INTERVAL := 0.8
const RADIUS := 11.0

var hp := 1.0
var damage := 1.0
var speed := 1.0
var xp := 1
var knockback := Vector2.ZERO

var _sprite := Sprite2D.new()
var _time := randf() * 4.0
var _bite := 0.0
var _flash := 0.0


func _init(data: Dictionary, texture: Texture2D) -> void:
	hp = data.hp
	damage = data.damage
	speed = data.speed * randf_range(0.9, 1.1)
	xp = data.xp
	var shadow := Sprite2D.new()
	shadow.texture = SHADOW
	add_child(shadow)
	_sprite.texture = texture
	_sprite.hframes = 4
	_sprite.offset = Vector2(0, -9)
	add_child(_sprite)


func chase(player: Player, delta: float) -> void:
	var to_player := player.position - position
	var distance := to_player.length()
	position += knockback * delta
	knockback = knockback.move_toward(Vector2.ZERO, 700.0 * delta)
	if distance > BITE_RANGE * 0.9:
		position += to_player / distance * speed * delta
	_time += delta * 9.0
	_sprite.frame = int(_time) % 4
	if absf(to_player.x) > 2.0:
		_sprite.flip_h = to_player.x < 0
	_bite = maxf(_bite - delta, 0.0)
	if distance < BITE_RANGE and _bite <= 0.0 and player.take_damage(damage):
		_bite = BITE_INTERVAL
	_flash = maxf(_flash - delta, 0.0)
	_sprite.modulate = Color(4, 4, 4) if _flash > 0.0 else Color.WHITE


## 쓰러지면 true.
func hit(amount: float, push: Vector2) -> bool:
	hp -= amount
	knockback = push
	_flash = 0.09
	return hp <= 0.0

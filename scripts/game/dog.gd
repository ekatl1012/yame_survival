class_name Dog
extends Enemy
## 기본 몹: 들개. 가장 가까운 상대를 쫓아와 멈춰 선 뒤, 붉게 예고한 자리를 문다.

var _time := randf() * 4.0
var _bite := 0.0 ## 다시 물 수 있을 때까지 남은 시간(초)


func _init(wave: int) -> void:
	super(Balance.dog_stats(wave), preload("res://assets/sprites/dog.png"), 4)
	_sprite.offset = Vector2(0, -9)


func chase(target: Fighter, delta: float) -> void:
	position += knockback * delta
	knockback = knockback.move_toward(Vector2.ZERO, FRICTION * delta)
	if not _tick(delta) or danger.left(self) > 0.0:
		return
	var to_target := target.position - position
	var distance := (to_target * Vector2(BODY_WIDTH, 1.0)).length()
	if distance > Balance.BITE_RANGE * 0.9:
		position += to_target.normalized() * speed * pace() * delta
	_time += delta * 9.0
	_sprite.frame = int(_time) % 4
	if absf(to_target.x) > 2.0:
		_sprite.flip_h = to_target.x < 0
	_bite = maxf(_bite - delta * haste, 0.0)
	if distance < Balance.BITE_RANGE and _bite <= 0.0:
		_bite = Balance.BITE_INTERVAL
		danger.warn_circle(self, target.position, Balance.BITE_RADIUS, Balance.BITE_WARNING, _land)


func _land(fighters: Array[Fighter]) -> void:
	for fighter in fighters:
		fighter.take_damage(damage, self)


func hit(amount: float, push: Vector2) -> bool:
	if push != Vector2.ZERO: # 밀려나면 물지 못한다.
		danger.clear(self)
	return super(amount, push)

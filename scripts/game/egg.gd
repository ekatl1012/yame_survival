class_name Egg
extends Enemy
## 가여매의 깨져가는 알. 움직이지도 공격하지도 않는다.


func _init(wave: int) -> void:
	var data := Balance.boss_stats(wave)
	data.hp *= BossGayeomae.EGG_HP
	super(data, preload("res://assets/sprites/egg.png"), 3)
	_sprite.offset = Vector2(0, 2 - _sprite.texture.get_height() / 2.0)
	is_boss = true
	on_board = true
	always_seen = true


func chase(_target: Fighter, delta: float) -> void:
	_tick(delta)
	knockback = Vector2.ZERO
	_sprite.frame = clampi(int((1.0 - hp / max_hp) * 3.0), 0, 2)

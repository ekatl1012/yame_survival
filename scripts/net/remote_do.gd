class_name RemoteDo
extends Node2D
## 다인전에서 다른 사람의 시에나이드가 내보낸, 사람으로 나온 도. 보여주기만 하고, 다치는 것은 주인 쪽에서 셈한다.

var _motion: BossMotion
var _hero := HeroSprite.new() ## 백야상주를 따르는 동안의 모습
var _goal: Glide
var _acts := 0
var _wind := 0.0
var _is_moving := false
var _health := 1.0


## row: [자리, 움직이는지, 왼쪽을 보는지, 동작의 수, 가장 최근의 동작, 절망을 입었는지, 빌린 모습, 남은 체력의 비율]
func _init(row: Array) -> void:
	var shadow := Sprite2D.new()
	shadow.texture = Fighter.SHADOW
	shadow.z_index = -1
	add_child(shadow)
	_hero.visible = false
	add_child(_hero)
	var look := DoAlly.DESPAIR if row[5] else DoAlly.ID
	_motion = BossMotion.new(SkinMoves.sheet(look), SkinMoves.rows(look))
	add_child(_motion)
	_motion.strike("appear")
	position = row[0]
	_goal = Glide.new(position)
	_acts = row[3]


func take(row: Array, sent: int, late: float) -> void:
	_goal.hear(row[0], sent, late, RemotePlayer.JUMP, row[1])
	_is_moving = row[1]
	_motion.flip_h = row[2]
	if position.distance_to(row[0]) > RemotePlayer.JUMP:
		position = row[0]
	if row[3] > _acts:
		if row[4] == "draw":
			_wind = DoAlly.WIND
			_motion.wind("draw", DoAlly.WIND)
		else:
			_motion.strike("step")
	_acts = row[3]
	_hero.follow(row[6])
	_health = row[7]
	queue_redraw()


func _process(delta: float) -> void:
	position = position.lerp(_goal.ahead(RemotePlayer.FOLLOW), 1.0 - exp(-delta * RemotePlayer.FOLLOW))
	if _wind > 0.0:
		_wind -= delta
		if _wind <= 0.0:
			_motion.land()
			if _hero.visible:
				_hero.strike()
	_motion.step(delta, _is_moving)
	_hero.visible = not _hero.lent().is_empty()
	_motion.visible = not _hero.visible
	if _hero.visible:
		_hero.animate(Vector2.LEFT if _motion.flip_h else Vector2.RIGHT, _is_moving, delta)


func _draw() -> void:
	DoAlly.draw_health(self, _health)

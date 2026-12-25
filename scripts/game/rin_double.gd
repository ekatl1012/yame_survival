class_name RinDouble
extends Enemy
## 보스 린이 쇠로 만든 가짜. 허리의 사슬이 흔들리지 않는 것으로 가려낸다.
## 보통은 한 대 맞으면 터지며 쇳조각을 남긴다. 합리의 시련의 분신은 부서지지 않고 받은 피해를 되돌린다.

const LIFE := 12.0
const REFLECT := 0.2
const REFLECT_MAX := 0.15 ## 한 번에 되돌리는 피해의 한도(내 최대 체력의 비율)
const REFLECT_WAIT := 0.5
const SPEED := 46.0

var master: BossRin
var lasts := false ## 시련의 분신

var _motion := BossMotion.new(BossRin.MOVES, BossMotion.ROWS.rin)
var _left := LIFE
var _reflect_wait := 0.0
var _time := randf() * 3.0


func _init(boss: BossRin, stays: bool) -> void:
	master = boss
	lasts = stays
	super({"hp": 1.0, "damage": boss.damage, "speed": 0.0, "xp": 0}, OfficeBoss.SHEETS.rin, OfficeBoss.Pose.size(), OfficeBoss.SHADOW)
	_sprite.offset = Vector2(0, 3 - _sprite.texture.get_height() / 2.0)
	_sprite.visible = false
	add_child(_motion)
	is_thing = true
	is_spawn = true
	on_board = true
	always_seen = true


func wear(is_masked: bool) -> void:
	_sprite.texture = BossRin.MASKED if is_masked else OfficeBoss.SHEETS.rin
	_motion.texture = BossRin.MASKED_MOVES if is_masked else BossRin.MOVES


func chase(target: Fighter, delta: float) -> void:
	_tick(delta)
	knockback = Vector2.ZERO
	_time += delta
	_left -= delta
	_reflect_wait -= delta
	if not is_instance_valid(master) or master.hp <= 0.0 or not lasts and _left <= 0.0:
		gone = true
		return
	_sprite.flip_h = target.position.x < position.x
	var is_walking := false
	if lasts: # 진짜의 맞은편에 선다.
		var goal := master.stand_across()
		is_walking = position.distance_to(goal) > 12.0
		if is_walking:
			position = position.move_toward(goal, SPEED * delta)
	_motion.flip_h = _sprite.flip_h
	_motion.modulate = _sprite.modulate
	_motion.step(delta, is_walking)
	queue_redraw()


func puppet_figure() -> Sprite2D:
	return _motion


func is_changed() -> bool:
	return _sprite.texture == BossRin.MASKED


func change(on: bool) -> void:
	if on != is_changed():
		wear(on)


func tick_puppet(delta: float) -> void:
	super(delta)
	_sprite.flip_h = _motion.flip_h
	_motion.modulate = _sprite.modulate


func body() -> Array[Vector2]:
	return [position + Vector2(0, -7), position + Vector2(0, -24)]


func hit(amount: float, _push: Vector2) -> bool:
	_flash = 0.09
	return lose(amount)


func lose(amount: float) -> bool:
	if not lasts:
		if not gone:
			gone = true
			master.burst_double(position)
		return false
	if _reflect_wait <= 0.0:
		_reflect_wait = REFLECT_WAIT
		master.reflect(self, amount * REFLECT, REFLECT_MAX)
	return false


func _draw() -> void:
	BossRin.draw_belt(self, _sprite.flip_h, 0.0)

class_name PilhyeonShade
extends Enemy
## 보스 표필현의 그림자 분신. 한 대만 맞아도 사라진다. 기술을 하나 쓰고 사라지거나,
## 공포의 시련에서는 괴담이 이어지는 동안 진짜와 함께 어둠 속에서 다가온다.

const LIFE := 1.1 ## 나타나서 기술을 쓰기까지(초)
const TINT := Color(0.16, 0.15, 0.2)
const EYES := Vector2(1, -39) ## 발에서 눈까지

var master: BossPilhyeon
var is_stalking := false ## 어둠에 숨어 다가온다.

var _wait := LIFE
var _has_struck := false
var _speed := 0.0


func _init(boss: BossPilhyeon, stalks: bool) -> void:
	master = boss
	is_stalking = stalks
	super({"hp": 1.0, "damage": boss.damage, "speed": 0.0, "xp": 0}, OfficeBoss.SHEETS.pilhyeon, OfficeBoss.Pose.size())
	_sprite.offset = Vector2(0, 3 - _sprite.texture.get_height() / 2.0)
	_sprite.self_modulate = TINT
	get_child(0).visible = false # 그림자가 없는 것으로 진짜와 가려낸다.
	is_thing = true
	is_spawn = true
	on_board = true
	always_seen = true
	_speed = randf_range(0.8, 1.1)


func chase(target: Fighter, delta: float) -> void:
	_tick(delta)
	knockback = Vector2.ZERO
	if not is_instance_valid(master) or master.hp <= 0.0 or is_stalking and not master.is_hiding():
		gone = true
		return
	if master.is_dreaming(): # 의식의 세계에서는 서로 공격할 수 없다.
		danger.clear(self)
		_wait = maxf(_wait, 0.3)
		return
	_sprite.flip_h = target.position.x < position.x
	_wait -= delta
	var is_winding_up := danger.left(self) > 0.0
	_sprite.frame = OfficeBoss.Pose.READY if is_winding_up else OfficeBoss.Pose.WALK if is_stalking and fmod(_wait, 0.4) < 0.2 else OfficeBoss.Pose.IDLE
	queue_redraw()
	if is_stalking:
		if is_winding_up:
			return
		if position.distance_to(target.position) > 34.0:
			position = position.move_toward(target.position, BossPilhyeon.STALK_SPEED * _speed * delta)
		elif _wait <= 0.0:
			_wait = 1.4
			master.chop(self, position)
		return
	if _wait > 0.0 or is_winding_up:
		return
	if _has_struck:
		gone = true
		master.vanish(position)
		return
	_has_struck = true
	if randf() < 0.5:
		master.chop(self, position)
	else:
		master.stab(self, position)


## 어둠 속에서는 눈빛만 보인다.
func _draw() -> void:
	draw_eyes(self, _sprite.flip_h)


static func draw_eyes(on: Node2D, is_flipped: bool) -> void:
	var at := EYES * Vector2(-1.0 if is_flipped else 1.0, 1.0)
	for side in [-2, 2]:
		on.draw_rect(Rect2(at + Vector2(side - 1, 0), Vector2(2, 1)), Color.WHITE)

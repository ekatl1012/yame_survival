class_name CallistoDoll
extends Fighter
## 칼리스토가 부른 자동 인형. 거미집의 몹과 같은 그림이지만 상앗빛 외곽선을 두른다.
## 스스로 가까운 적에게 다가가 공격한다. 적이 노리지는 않지만, 공격이 떨어지는 자리에 있으면 다친다.

signal struck(doll: CallistoDoll, way: Vector2)

const NAME := "신체파 자동인형"
const STRIKE_TIME := 0.24
const FAR := 260.0 ## 플레이어와 이보다 멀어지면 곁으로 옮겨 온다.
const EDGE := Color("f4ecd8")
const APART := 20.0 ## 다른 인형과 떨어지는 거리

var kind := ""
var max_hp := 1.0
var home := Vector2.ZERO ## 싸울 적이 없을 때 플레이어의 곁에 서는 자리
var sprite := Sprite2D.new()

var _player: Player
var _enemies: Array[Enemy]
var _data := {}
var _wait := randf_range(0.3, 0.7)
var _strike := 0.0
var _again := 0
var _again_wait := 0.0
var _time := randf() * 4.0
var _pose := WebMob.Pose.SLASH


func _init(player: Player, enemies: Array[Enemy], new_kind: String, at: Vector2) -> void:
	super()
	kind = new_kind
	_player = player
	_enemies = enemies
	_data = Balance.CAL_DOLLS[kind]
	max_hp = player.stats.max_hp() * _data.hp
	hp = max_hp
	position = at
	hero.visible = false
	dress(sprite, kind)
	add_child(sprite)


## 공격하는 장면인지
static func is_striking(frame: int) -> bool:
	return frame == WebMob.Pose.SLASH or frame == WebMob.Pose.STAB


## 그 종류의 그림을 입힌다. 다른 사람의 인형을 그릴 때도 쓴다.
static func dress(to: Sprite2D, look: String) -> void:
	to.texture = WebMob.SHEETS[look]
	to.hframes = WebMob.Pose.size()
	to.offset = Vector2(0, 3 - to.texture.get_height() / 2.0)
	to.material = ShaderMaterial.new()
	to.material.shader = Enemy.OUTLINE
	to.material.set_shader_parameter("frames", to.hframes)
	to.self_modulate = Color(1.0, 0.94, 0.86)


func _process(delta: float) -> void:
	if _player.dead or dead:
		return
	var from := position
	_step(delta)
	hero.modulate = sprite.modulate
	Vigil.dress(hero, sprite, Vector2.ZERO, position != from, delta)


func _step(delta: float) -> void:
	_invincible = maxf(_invincible - delta, 0.0)
	_wait = maxf(_wait - delta, 0.0)
	_strike = maxf(_strike - delta, 0.0)
	sprite.modulate = HURT_COLOR if _invincible > 0.0 else Color.WHITE
	queue_redraw()
	if _again > 0:
		_again_wait -= delta
		if _again_wait <= 0.0:
			_again -= 1
			_hit(_nearest())
	if _strike > 0.0:
		sprite.frame = _pose
		return
	var foe := _nearest()
	var is_near := foe != null and position.distance_to(foe.position) <= _reach()
	if is_near and _wait <= 0.0:
		_wait = _data.every
		_again = _data.hits - 1
		_again_wait = STRIKE_TIME + 0.1
		_hit(foe)
		return
	sprite.frame = WebMob.Pose.READY if is_near else WebMob.Pose.WALK
	if not is_near:
		_walk(foe, delta)


func _reach() -> float:
	return _data.reach * 0.85 + Enemy.RADIUS


func _walk(foe: Enemy, delta: float) -> void:
	if position.distance_to(_player.position) > FAR:
		position = _player.position + home
		return
	var goal := foe.position if foe else _player.position + home
	if position.distance_to(goal) <= 4.0:
		return
	_face(goal.x - position.x)
	_time += delta * 6.0
	sprite.frame = int(_time) % 2
	move_to(position.move_toward(goal, _data.speed * delta))


func _face(side: float) -> void:
	if absf(side) > 1.0:
		sprite.flip_h = side < 0.0


## 인형에게서 가장 가까운 적. 플레이어에게서 너무 먼 적은 쫓지 않는다.
func _nearest() -> Enemy:
	var nearest: Enemy = null
	for enemy in _enemies:
		if enemy.is_unseen() or enemy.position.distance_to(_player.position) > Balance.CAL_DOLL_SEEK:
			continue
		if nearest == null or enemy.position.distance_squared_to(position) < nearest.position.distance_squared_to(position):
			nearest = enemy
	return nearest


func _hit(foe: Enemy) -> void:
	_strike = STRIKE_TIME
	_pose = WebMob.Pose.SLASH if _data.angle > 0.0 else WebMob.Pose.STAB
	if foe:
		_face(foe.position.x - position.x)
		facing = position.direction_to(foe.position)
	if hero.lent():
		hero.strike()
	struck.emit(self, facing)


# --- 맞을 때 ---

func take_damage(amount: float, attacker: Enemy = null) -> bool:
	return super(amount * (attacker.force() if attacker else 1.0), attacker)


func _lose(amount: float) -> void:
	hp -= amount
	if hp <= 0.0 and not dead:
		leave()
		died.emit()


## 인형이라 신경 손상을 받지 않는다.
func add_nerve(_amount: float) -> void:
	pass


## 무너져 사라진다.
func leave() -> void:
	if dead:
		return
	dead = true
	fade(self)


static func fade(thing: CanvasItem) -> void:
	var tween := thing.create_tween()
	tween.tween_property(thing, "modulate:a", 0.0, 0.35)
	tween.tween_callback(thing.queue_free)


## 머리 위의 체력
func _draw() -> void:
	var at := Vector2(-9, Vigil.BAR if hero.lent() else -sprite.texture.get_height() - 2.0)
	draw_rect(Rect2(at, Vector2(18, 3)), UiKit.NIGHT)
	draw_rect(Rect2(at + Vector2.ONE, Vector2(ceilf(16.0 * clampf(hp / max_hp, 0.0, 1.0)), 1)), UiKit.HP)

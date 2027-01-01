class_name EloiseDragon
extends Fighter
## 엘로이즈가 부른 드래고네트와 드레이크. 플레이어의 곁을 날며 가까운 적을 저절로 공격한다.
## 적이 노리지는 않지만, 공격이 떨어지는 자리에 있으면 드래고네트는 다친다. 드레이크는 다치지 않는다.

signal struck(dragon: EloiseDragon, foe: Enemy)

const SHEETS := {"dragonet": preload("res://assets/sprites/move_dragonet.png"), "drake": preload("res://assets/sprites/move_drake.png")}
const ROWS := {"dragonet": 2, "drake": 4}
const FOOT := {"dragonet": Vector2(6, -30), "drake": Vector2(4, -62)} ## 그림의 가운데에서 발까지
const MOUTH := {"dragonet": Vector2(16, -22), "drake": Vector2(46, -62)}
const COLUMNS := 16
const LAND := 8 ## 공격이 닿는 장면
const SPOTS: Array[Vector2] = [Vector2(-40, -16), Vector2(40, -16), Vector2(0, -38)] ## 플레이어의 곁에서 맴도는 자리
const WINDS := {"dragonet": 0.3, "drake": 0.55} ## 준비하는 시간(초)

var kind := ""
var max_hp := 1.0
var shield := 0.0
var shield_left := 0.0
var turn := 0 ## 몇 번째 자리에 서는지
var sprite := Sprite2D.new()

var _player: Player
var _enemies: Array[Enemy]
var _data := {}
var _wait := randf_range(0.4, 0.9)
var _act := -1.0 ## 공격을 시작한 뒤 지난 시간. 음수면 공격하지 않는다.
var _has_struck := false
var _foe: Enemy
var _time := randf() * 4.0


func _init(player: Player, enemies: Array[Enemy], new_kind: String, at: Vector2, ratio := 1.0) -> void:
	super()
	kind = new_kind
	_player = player
	_enemies = enemies
	_data = Balance.EL_DRAKE if kind == "drake" else Balance.EL_DRAGONET
	max_hp = maxf(player.stats.max_hp() * Balance.EL_DRAGONET.hp, 1.0)
	hp = max_hp * ratio
	position = at
	hero.visible = false
	dress(sprite, kind)
	add_child(sprite)


## 그 종류의 그림을 입힌다. 다른 사람의 것을 그릴 때와 보스의 것에도 쓴다.
static func dress(to: Sprite2D, look: String) -> void:
	to.texture = SHEETS[look]
	to.hframes = COLUMNS
	to.vframes = ROWS[look]
	to.offset = FOOT[look]
	to.frame = rest_frame(look, 0.0, false)


static func face(to: Sprite2D, look: String, side: float) -> void:
	if absf(side) > 1.0:
		to.flip_h = side < 0.0
		to.offset.x = FOOT[look].x * (-1.0 if to.flip_h else 1.0)


static func rest_frame(look: String, time: float, is_moving: bool) -> int:
	return (ROWS[look] - 1) * COLUMNS + (int(time * 11.0) % 6 if is_moving else 6 + int(time * 7.0) % 8)


## 기술 한 줄에서 지금 보일 장면. time초 만에 닿는다.
static func act_frame(row: int, passed: float, time: float) -> int:
	return row * COLUMNS + (int(passed / time * LAND) if passed < time else mini(LAND + int((passed - time) / 0.05), COLUMNS - 1))


func is_drake() -> bool:
	return kind == "drake"


func mouth() -> Vector2:
	return position + MOUTH[kind] * Vector2(-1.0 if sprite.flip_h else 1.0, 1.0)


func _process(delta: float) -> void:
	if _player.dead or dead:
		return
	var from := position
	_step(delta)
	hero.modulate = sprite.modulate
	Vigil.dress(hero, sprite, sado_apart(kind, turn), position != from, delta)


## 사도끼리, 그리고 주인과 겹치지 않게 벌려 그리는 거리. 실제로 있는 자리는 그대로이다.
static func sado_apart(look: String, place: int) -> Vector2:
	return Vector2(0, 36) if look == "drake" else Vector2(signf(SPOTS[place % SPOTS.size()].x) * 20.0, 0)


## 공격이 닿은 뒤의 장면인지
static func has_landed(frame: int) -> bool:
	return frame >= LAND and frame < COLUMNS


func _step(delta: float) -> void:
	var most := maxf(_player.stats.max_hp() * Balance.EL_DRAGONET.hp, 1.0) # 내 최대 체력이 달라지면 비율을 지키며 따라간다.
	hp *= most / max_hp
	max_hp = most
	_invincible = maxf(_invincible - delta, 0.0)
	shield_left = maxf(shield_left - delta, 0.0)
	if shield_left <= 0.0:
		shield = 0.0
	_wait = maxf(_wait - delta, 0.0)
	_time += delta
	sprite.modulate = HURT_COLOR if _invincible > 0.0 else Color.WHITE
	queue_redraw()
	var is_moving := _fly(delta)
	if _act >= 0.0:
		_step_act(delta)
		return
	sprite.frame = rest_frame(kind, _time, is_moving)
	if _wait <= 0.0:
		_foe = _nearest()
		if _foe:
			_wait = _data.every
			_act = 0.0
			_has_struck = false
			face(sprite, kind, _foe.position.x - position.x)


func _step_act(delta: float) -> void:
	_act += delta
	sprite.frame = act_frame(0, _act, WINDS[kind])
	if not _has_struck and _act >= WINDS[kind]:
		_has_struck = true
		if not is_instance_valid(_foe) or _foe not in _enemies:
			_foe = _nearest()
		if _foe:
			if hero.lent():
				hero.strike()
			struck.emit(self, _foe)
	if _act >= WINDS[kind] + 0.4:
		_act = -1.0


## 플레이어의 곁을 맴돈다. 드레이크는 뒤쪽 위에 머문다.
func _fly(delta: float) -> bool:
	var goal := _player.position
	if is_drake():
		goal += Vector2(-58.0 if _player.facing.x >= 0.0 else 58.0, -8.0)
	else:
		goal += SPOTS[turn % SPOTS.size()]
		if hero.lent().is_empty(): # 사도는 땅에 서므로 떠다니지 않는다.
			goal += Vector2(sin(_time * 1.3 + turn * 2.0) * 7.0, cos(_time * 1.7 + turn) * 4.0)
	var gap := position.distance_to(goal)
	if gap > Balance.EL_FAR:
		position = goal
		return false
	if gap <= 3.0:
		return false
	position = position.move_toward(goal, minf(_data.speed, 30.0 + gap * 3.0) * delta) # 날아다니므로 구조물에 막히지 않는다.
	if _act < 0.0:
		face(sprite, kind, goal.x - position.x if gap > 16.0 else _player.facing.x * 2.0)
	return gap > 12.0


func _nearest() -> Enemy:
	var nearest: Enemy = null
	for enemy in _enemies:
		if enemy.is_unseen() or enemy.hp <= 0.0 or enemy.position.distance_to(_player.position) > _data.seek:
			continue
		if nearest == null or enemy.position.distance_squared_to(position) < nearest.position.distance_squared_to(position):
			nearest = enemy
	return nearest


# --- 맞을 때 ---

func take_damage(amount: float, attacker: Enemy = null) -> bool:
	if is_drake():
		return false
	amount *= attacker.force() if attacker else 1.0
	var blocked := minf(shield, amount)
	shield -= blocked
	return super(amount - blocked, attacker)


func take_sure_damage(amount: float) -> void:
	if not is_drake():
		super(amount)


func raise_shield(amount: float, time: float) -> void:
	shield = maxf(shield, amount)
	shield_left = maxf(shield_left, time)


func heal(amount: float) -> void:
	hp = minf(hp + maxf(amount, 0.0) * Ember.heal(), max_hp)


func _lose(amount: float) -> void:
	hp -= amount
	if hp <= 0.0 and not dead:
		leave()
		died.emit()


## 사람이 아니라 신경 손상을 받지 않는다.
func add_nerve(_amount: float) -> void:
	pass


func leave() -> void:
	if dead:
		return
	dead = true
	CallistoDoll.fade(self)


## 머리 위의 체력. 드레이크는 남은 시간을 보인다.
func _draw() -> void:
	var ratio := _player.eloise.drake_left / Balance.EL_DRAKE.time if is_drake() else hp / max_hp
	draw_bar(self, kind, ratio, Eloise.LIGHT if is_drake() else UiKit.HP, shield / max_hp, sado_apart(kind, turn) + Vector2(0, Vigil.BAR) if hero.lent() else Vector2.ZERO)


static func draw_bar(on: CanvasItem, look: String, ratio: float, color: Color, cover := 0.0, sado := Vector2.ZERO) -> void:
	var at := Vector2(-9, -44) if look == "dragonet" else Vector2(-20, -112)
	if sado != Vector2.ZERO:
		at = sado + Vector2(at.x, 0)
	var wide := -at.x * 2.0
	on.draw_rect(Rect2(at, Vector2(wide, 3)), UiKit.NIGHT)
	on.draw_rect(Rect2(at + Vector2.ONE, Vector2(ceilf((wide - 2.0) * clampf(ratio, 0.0, 1.0)), 1)), color)
	if cover > 0.0:
		on.draw_rect(Rect2(at + Vector2(1, 0), Vector2(ceilf((wide - 2.0) * clampf(cover, 0.0, 1.0)), 1)), Color("bcd0ff"))

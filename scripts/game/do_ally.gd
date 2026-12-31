class_name DoAlly
extends Fighter
## 사람으로 나온 도. 스스로 가까운 적에게 다가가 벤다. 적이 노리지는 않지만, 공격이 떨어지는 자리에 있으면 다친다.
## 체력은 Sienaid가 들고 있고, 다하면 검으로 돌아간다.

signal struck(enemy: Enemy, way: Vector2)

const ID := "do"
const DESPAIR := "do_despair" ## 시에나이드나 도의 [ 절망 ]을 입었을 때의 모습
const BESIDE := Vector2(-22, 3) ## 싸울 적이 없으면 플레이어의 옆에 선다.
const REACH := 26.0
const FAR := 220.0 ## 플레이어와 이보다 멀어지면 곁으로 옮겨 온다.
const WIND := 0.18 ## 베기 전에 자세를 잡는 시간(초)

var _player: Player
var _enemies: Array[Enemy]
var _motion: BossMotion
var _wait := 0.4
var _wind := 0.0
var _target: Enemy
var acts := 0 ## 지금까지 한 동작의 수
var last_act := "" ## 가장 최근의 동작. 다인전에서 다른 사람에게 알린다.


func _init(player: Player, enemies: Array[Enemy]) -> void:
	super()
	_player = player
	_enemies = enemies
	hero.visible = false
	position = player.position + BESIDE
	var look := DESPAIR if player.sienaid.is_deep() else ID
	_motion = BossMotion.new(SkinMoves.sheet(look), SkinMoves.rows(look))
	add_child(_motion)
	_motion.strike("appear")


func _process(delta: float) -> void:
	if _player.dead:
		return
	var from := position
	_wait = maxf(_wait - delta, 0.0)
	_invincible = maxf(_invincible - delta, 0.0)
	_motion.modulate = HURT_COLOR if _invincible > 0.0 else Color.WHITE
	queue_redraw()
	if _wind > 0.0:
		_wind -= delta
		if _wind <= 0.0:
			_strike()
	else:
		_target = _nearest()
		_move(delta)
		if _target and _wait <= 0.0 and position.distance_to(_target.position) <= REACH + Enemy.RADIUS:
			_wait = Balance.DO_EVERY
			_wind = WIND
			_face(_target.position.x - position.x)
			_motion.wind("draw", WIND)
			_note("draw")
	_motion.step(delta, position != from)
	hero.visible = not hero.lent().is_empty()
	_motion.visible = not hero.visible
	if hero.visible:
		hero.modulate = _motion.modulate
		hero.animate(Vector2.LEFT if _motion.flip_h else Vector2.RIGHT, position != from, delta)


## 플레이어에게서 가장 가까운 적이 아니라, 도에게서 가장 가까운 적을 고른다. 너무 먼 적은 쫓지 않는다.
func _nearest() -> Enemy:
	var nearest: Enemy = null
	for enemy in _enemies:
		if enemy.position.distance_to(_player.position) > Balance.DO_SEEK:
			continue
		if nearest == null or enemy.position.distance_squared_to(position) < nearest.position.distance_squared_to(position):
			nearest = enemy
	return nearest


func _move(delta: float) -> void:
	if position.distance_to(_player.position) > FAR:
		position = _player.position + BESIDE
		_motion.strike("step")
		_note("step")
		return
	var goal := _player.position + BESIDE
	if _target:
		goal = _target.position + _target.position.direction_to(position) * REACH
	if position.distance_to(goal) > 3.0:
		_face(goal.x - position.x)
		position = position.move_toward(goal, Balance.DO_SPEED * delta)


func _note(act: String) -> void:
	acts += 1
	last_act = act


func _face(side: float) -> void:
	if absf(side) > 1.0:
		_motion.flip_h = side < 0.0


func _strike() -> void:
	_motion.land()
	if hero.visible:
		hero.strike()
	if is_instance_valid(_target) and _target in _enemies:
		struck.emit(_target, position.direction_to(_target.position))


# --- 맞을 때 ---

func take_damage(amount: float, attacker: Enemy = null) -> bool:
	if dead or _invincible > 0.0 or not _player.sienaid.is_out():
		return false
	_player.sienaid.on_attacked(attacker)
	return super(amount * (attacker.force() if attacker else 1.0), attacker)


func _lose(amount: float) -> void:
	_player.sienaid.hurt_do(amount)


## 검이 사람이 된 것이라 신경 손상을 받지 않는다.
func add_nerve(_amount: float) -> void:
	pass


## 머리 위의 체력
func _draw() -> void:
	draw_health(self, _player.sienaid.do_left)


static func draw_health(on: CanvasItem, part: float) -> void:
	var at := Vector2(-9, -62)
	on.draw_rect(Rect2(at, Vector2(18, 3)), UiKit.NIGHT)
	on.draw_rect(Rect2(at + Vector2.ONE, Vector2(ceilf(16.0 * part), 1)), UiKit.HP)

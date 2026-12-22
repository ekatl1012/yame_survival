class_name Player
extends Node2D

signal died
signal staggered
signal attacked(origin: Vector2, direction: Vector2)

const SHADOW := preload("res://assets/sprites/shadow.png")
const HURT_COLOR := Color(1.0, 0.45, 0.4)

var stats := PlayerStats.new()
var inventory := Inventory.new()
var hp := stats.max_hp()
var mp := stats.max_mp()
var facing := Vector2.DOWN
var dead := false
var stagger_left := 0.0 ## 흐트러짐이 끝날 때까지 남은 시간(초)
var hero := HeroSprite.new()

var _cooldown := 0.0
var _invincible := 0.0


func _init() -> void:
	z_index = 1 # 적에게 둘러싸여도 캐릭터가 가려지지 않게 한다.
	var shadow := Sprite2D.new()
	shadow.texture = SHADOW
	add_child(shadow)
	add_child(hero)


func _ready() -> void:
	hero.set_look(SaveData.look)


func _process(delta: float) -> void:
	if dead:
		return
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if direction != Vector2.ZERO:
		# 8방향으로 맞춰 공격 방향이 화면에 보이는 방향과 같게 한다.
		facing = Vector2.from_angle(snappedf(direction.angle(), PI / 4))
		position += direction * move_speed() * delta
	hero.animate(facing, direction != Vector2.ZERO, delta, 8.0 * move_speed() / 86.0)

	mp = minf(mp + Balance.MP_REGEN_PER_SEC * delta, stats.max_mp())
	stagger_left = maxf(stagger_left - delta, 0.0)
	hero.set_cracked(is_staggered())
	_invincible = maxf(_invincible - delta, 0.0)
	hero.set_tint(HURT_COLOR if _invincible > 0.0 else Color.WHITE)
	_cooldown = maxf(_cooldown - delta, 0.0)
	if _cooldown <= 0.0 and Input.is_action_pressed("attack"):
		_cooldown = stats.attack_interval()
		attacked.emit(position + Vector2(0, -9), facing)


func take_damage(amount: float) -> bool:
	if dead or _invincible > 0.0:
		return false
	var before := hp / stats.max_hp()
	hp = maxf(hp - amount, 0.0)
	var after := hp / stats.max_hp()
	_invincible = Balance.HIT_INVINCIBLE_TIME
	if hp <= 0.0:
		dead = true
		hero.set_tint(Color(0.6, 0.55, 0.6))
		hero.rotation = PI / 2
		died.emit()
	elif Balance.STAGGER_HP_LINES.any(func(line): return before >= line and after < line):
		stagger()
	return true


## 스킬이 MP를 쓸 때 부른다. MP가 모자라면 쓰지 않고 false. 0이 되면 흐트러진다.
func use_mp(amount: float) -> bool:
	if amount <= 0.0:
		return true
	if mp < amount:
		return false
	mp -= amount
	if mp <= 0.0:
		stagger()
	return true


## 흐트러짐: 이동속도와 시야가 절반이 되고 스킬과 패시브가 봉인된다.
## 스킬과 패시브를 추가할 때는 is_staggered()가 true이면 발동하지 않게 한다.
func stagger() -> void:
	stagger_left = Balance.STAGGER_TIME
	staggered.emit()


func is_staggered() -> bool:
	return stagger_left > 0.0


func move_speed() -> float:
	return stats.move_speed() * (Balance.STAGGER_SPEED_MULT if is_staggered() else 1.0)


func sight() -> float:
	return stats.sight() * (Balance.STAGGER_SIGHT_MULT if is_staggered() else 1.0)


func heal(amount: float) -> void:
	hp = minf(hp + amount, stats.max_hp())


## 최대 체력이 늘 수 있는 변경을 실행하고, 늘어난 만큼 체력을 회복한다.
func change_stats(change: Callable) -> void:
	var before := stats.max_hp()
	change.call()
	heal(maxf(stats.max_hp() - before, 0.0))

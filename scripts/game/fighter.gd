class_name Fighter
extends Node2D
## 같은 입력으로 움직이고 공격하는 우리 편: 플레이어와 소환된 아군.

signal died
signal attacked(fighter: Fighter)
signal shocked(fighter: Fighter) ## 신경 손상이 터졌다.

const SHADOW := preload("res://assets/sprites/fighter_shadow.png")
const HURT_COLOR := Color(1.0, 0.45, 0.4)
const STUN_COLOR := Color(0.5, 0.62, 1.0)

static var is_busy := false ## 창을 열어 둔 동안. 다인전에서는 멈추지 않으므로 움직이거나 공격하지 않게 한다.

var stats := PlayerStats.new()
var hp := stats.max_hp()
var facing := Vector2.DOWN
var dead := false
var hero := HeroSprite.new()

var land := Callable() ## 갈 수 있는 자리로 옮겨 주는 함수. Game이 채운다. 움직인 바로 그 프레임에 불러야 빨라도 벽 밖이 비치지 않는다.
var glide := Callable() ## 돌진할 때 land 대신 쓰는 함수. 구조물에 막히면 면을 타고 미끄러진다.
var has_walked := false ## 이번 프레임에 스스로 움직였는지. 벽에 막혀 제자리여도 true

var nerve := 0.0 ## 신경 손상
var stunned := 0.0 ## 신경 손상으로 기절한 시간(초)

var is_seeping := false ## 조금씩 들어오는 피해를 받는 중인지

var _nerve_rest := 0.0 ## 터진 뒤 다시 쌓이기 시작할 때까지
var _nerve_quiet := 0.0 ## 줄어들기 시작할 때까지
var _cooldown := 0.0
var _invincible := 0.0


func _init() -> void:
	var shadow := Sprite2D.new()
	shadow.texture = SHADOW
	shadow.z_index = -1 # 앞에 선 몹의 그림자가 캐릭터를 덮지 않게 한다.
	add_child(shadow)
	add_child(hero)


## 이동과 공격 입력을 처리한다. speed는 이동 속도, interval은 공격 쿨타임.
func act(delta: float, speed: float, interval: float) -> void:
	has_walked = false
	_step_nerve(delta)
	if stunned > 0.0:
		hero.animate(facing, false, delta, 0.0)
		_invincible = maxf(_invincible - delta, 0.0)
		hero.set_tint(STUN_COLOR)
		return
	var direction := _steer()
	if direction != Vector2.ZERO:
		# 8방향으로 맞춰 공격 방향이 화면에 보이는 방향과 같게 한다.
		facing = Vector2.from_angle(snappedf(direction.angle(), PI / 4))
		has_walked = speed * delta > 0.0
		move_to(position + direction * speed * delta)
	hero.animate(facing, direction != Vector2.ZERO, delta, 8.0 * speed / 86.0)
	_invincible = maxf(_invincible - delta, 0.0)
	hero.set_tint(HURT_COLOR if _invincible > 0.0 else Color.WHITE)
	_step_attack(delta, interval)


## 벽이나 바다, 나무 속이면 그 앞에 멈춘다.
func move_to(at: Vector2) -> void:
	position = land.call(at) if land.is_valid() else at


## 돌진으로 at까지 간다.
func rush_to(at: Vector2) -> void:
	position = glide.call(at) if glide.is_valid() else at


## 움직이려는 방향
func _steer() -> Vector2:
	if is_busy:
		return Vector2.ZERO
	return Input.get_vector("move_left", "move_right", "move_up", "move_down")


func _step_attack(delta: float, interval: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	if _cooldown <= 0.0 and not is_busy and Input.is_action_pressed("attack"):
		_cooldown = interval
		hero.strike()
		attacked.emit(self)


## 맞았으면 true. attacker는 피해를 준 몹.
func take_damage(amount: float, _attacker: Enemy = null) -> bool:
	if dead or _invincible > 0.0:
		return false
	_invincible = Balance.HIT_INVINCIBLE_TIME
	_lose(amount)
	return true


## 보호막이나 피해 감소로 막을 수 없는 피해
func take_sure_damage(amount: float) -> void:
	if not dead:
		_lose(amount)


## 바닥이나 둘레에서 조금씩 들어오는 피해. 맞은 뒤의 짧은 무적과 상관없이 들어오고, 무적을 만들지도 않는다.
func seep(amount: float, attacker: Enemy = null) -> bool:
	var before := _invincible
	_invincible = 0.0
	is_seeping = true
	var landed := take_damage(amount, attacker)
	is_seeping = false
	_invincible = before
	return landed


## 신경 손상을 쌓는다. 가득 차면 터진다.
func add_nerve(amount: float) -> void:
	if dead or _nerve_rest > 0.0:
		return
	nerve = minf(nerve + amount, Balance.NERVE_MAX)
	_nerve_quiet = Balance.NERVE_QUIET
	if nerve >= Balance.NERVE_MAX:
		_burst()


func calm() -> void:
	nerve = 0.0
	stunned = 0.0


func _burst() -> void:
	nerve = 0.0
	_nerve_rest = Balance.NERVE_REST
	stunned = Balance.NERVE_STUN
	shocked.emit(self)
	take_sure_damage(stats.max_hp() * Balance.NERVE_BURST)


func _step_nerve(delta: float) -> void:
	stunned = maxf(stunned - delta, 0.0)
	_nerve_rest = maxf(_nerve_rest - delta, 0.0)
	_nerve_quiet = maxf(_nerve_quiet - delta, 0.0)
	if _nerve_quiet <= 0.0:
		nerve = maxf(nerve - Balance.NERVE_FADE * delta, 0.0)


## 체력이 절반 아래인지
func is_low() -> bool:
	return hp < stats.max_hp() * 0.5


func heal(amount: float) -> void:
	_mend(amount * Ember.heal())


## 회복을 줄이는 것과 상관없이 체력을 채운다.
func _mend(amount: float) -> void:
	hp = minf(hp + maxf(amount, 0.0), stats.max_hp()) # 회복량이 음수로 셈해져도 체력을 깎지 않는다.


func _lose(amount: float) -> void:
	hp = maxf(hp - amount, 0.0)
	if hp <= 0.0:
		dead = true
		hero.set_tint(Color(0.6, 0.55, 0.6))
		hero.rotation = PI / 2
		hero.stop_motion()
		died.emit()


## 마검ㅡ레바테인의 지속 피해. 막거나 줄이지 못하고 1에서 멈추며, 맞은 것으로 치지 않는다.
func wither(amount: float) -> void:
	if not dead:
		hp = maxf(hp - amount, minf(hp, 1.0))


## 남은 공격 쿨타임을 줄인다.
func rest_strike(time: float) -> void:
	_cooldown = maxf(_cooldown - time, 0.0)

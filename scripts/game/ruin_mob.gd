class_name RuinMob
extends Enemy
## 태독시(멸망한 서울 도심)의 몹: 땅강아쥐, 웨어울프, 어둠파수꾼.

signal played(sheet: String, at: Vector2, angle: float, size: float) ## 연출을 보여준다.
signal laid(at: Vector2) ## 어둠파수꾼이 바닥에 알을 낳는다.
signal hatched(at: Vector2) ## 심은 알이 깨어난다.

enum Pose { WALK, STEP, READY, STRIKE, EXTRA, HOWL }

const SHEETS := {
	"pup": preload("res://assets/sprites/ruin_pup.png"),
	"wolf": preload("res://assets/sprites/ruin_wolf.png"),
	"watcher": preload("res://assets/sprites/ruin_watcher.png"),
}
const FRAMES := {"pup": 5, "wolf": 6, "watcher": 4}
## trigger 안에 상대가 들어오면 공격하고, stay보다 가까이 가지는 않는다. push는 맞았을 때 밀리는 정도
const HABITS := {
	"pup": {"trigger": 27.0, "stay": 22.0, "push": 1.0, "interval": 0.7},
	"wolf": {"trigger": 150.0, "stay": 26.0, "push": 0.2, "interval": 1.2},
	"watcher": {"trigger": 165.0, "stay": 90.0, "push": 0.0, "interval": 1.5},
}
const HATCHED := "pup_hatched" ## 알에서 나온 땅강아쥐. 경험치와 아이템을 주지 않는다.
const CHEST := Vector2(0, -12)
const STRIKE_TIME := 0.24

const POP_REACH := 76.0 ## 땅강아쥐가 이만큼 다가오면 튀어나온다.
const DIG_REACH := 190.0 ## 이보다 멀어지면 다시 땅으로 들어간다.
const POP_TIME := 0.3
const BITE_LENGTH := 34.0

const CLAW_TIME := 0.6
const CLAW_REACH := 50.0
const CLAW_ANGLE := 58.0
const CLAW_RANGE := 42.0 ## 이보다 멀면 할퀴지 않고 뛰어 덮친다.
const LEAP_TIME := 0.8
const LEAP_RADIUS := 30.0
const LEAP_HEIGHT := 30.0
const HOWL_TIME := 0.9
const FURY_TIME := 5.0
const FURY := 1.3
const CHEER := 1.2
const CHEER_REACH := 120.0

const TENTACLE_LENGTH := 180.0
const TENTACLE_WIDTH := 9.0
const STAB_TIME := 0.8
const STAB_GAP := 0.42 ## 촉수 셋이 벌어진 각도(라디안)
const ERUPT_TIME := 0.7
const ERUPT_RADIUS := 21.0
const PLANT_TIME := 1.0
const LAY_EVERY := 12.0
const EGGS := 2 ## 한 번에 낳는 알
const EGGS_MAX := 4
const STUN_RATIO := 0.4

var kind := ""
var others: Array[Enemy] ## 필드의 모든 적
var is_buried := false ## 땅속에 있으면 맞지 않고, 솟은 흙만 보인다.
var host: Fighter ## 어둠파수꾼이 알을 심은 상대
var egg_left := 0.0 ## 심은 알이 깨어날 때까지 남은 시간
var egg_grip := 0 ## 이만큼 더 맞히면 심은 알이 떨어진다.

var _habit := {}
var _wait := randf_range(0.2, 0.8) ## 다음 공격까지 남은 시간(초)
var _time := randf() * 4.0
var _strike := 0.0
var _pop := 0.0
var _way := Vector2.RIGHT
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _leap := 0.0
var _again := 0 ## 잇달아 하는 공격이 몇 번 남았는지
var _howl := 0.0
var _has_howled := false
var _fury := 0.0
var _cheer := 0.0
var _lay := LAY_EVERY * 0.4
var _turn := 0 ## 어둠파수꾼이 쓸 기술의 차례
var _is_erupting := false


func _init(new_kind: String, wave: int) -> void:
	is_spawn = new_kind == HATCHED
	kind = "pup" if is_spawn else new_kind
	super(Balance.ruin_stats(kind, wave), SHEETS[kind], FRAMES[kind])
	_habit = HABITS[kind]
	_sprite.offset = Vector2(0, 3 - _sprite.texture.get_height() / 2.0)
	if is_spawn:
		xp = 0
		_pop = POP_TIME
	elif kind == "pup":
		_bury(true)


func body() -> Array[Vector2]:
	if is_buried:
		return []
	var points := super()
	if kind != "pup":
		points.append(position + Vector2(0, -24))
	if kind == "watcher":
		points.append(position + Vector2(0, -42))
	return points


## 땅속까지는 닿지 않는다.
func dodges() -> bool:
	return is_buried


## 다인전의 참가자는 땅속에 있는지를 방장에게 듣는다. 모르면 튀어나온 뒤에도 맞지 않는다.
func is_changed() -> bool:
	return is_buried


func change(on: bool) -> void:
	is_buried = on


func is_airborne() -> bool:
	return _leap > 0.0


func pace() -> float:
	return super() * (FURY if _fury > 0.0 else 1.0) * (CHEER if _cheer > 0.0 else 1.0)


func can_flee() -> bool:
	return kind != "watcher" and not is_buried and _pop <= 0.0


func stun(time: float) -> void:
	super(time * (STUN_RATIO if kind == "watcher" else 1.0))


func chase(target: Fighter, delta: float) -> void:
	position += knockback * _habit.push * delta
	knockback = knockback.move_toward(Vector2.ZERO, FRICTION * delta)
	_strike = maxf(_strike - delta, 0.0)
	_cheer -= delta
	_fury -= delta
	if host:
		_step_planted(delta)
	if not _tick(delta):
		_stand()
		_sprite.frame = Pose.READY
		return
	if kind == "watcher":
		_step_eggs(delta)
	if is_buried:
		_step_under(target, delta)
		return
	if _pop > 0.0:
		_pop = maxf(_pop - delta, 0.0)
		_sprite.position.y = -roundf(sin(_pop / POP_TIME * PI) * 13.0)
		_sprite.frame = Pose.STRIKE
		return
	if _howl > 0.0:
		_howl -= delta
		_sprite.frame = Pose.HOWL
		return
	if danger.left(self) > 0.0:
		_sprite.frame = Pose.READY
		if _leap > 0.0:
			_step_leap(delta)
		return
	_stand()
	if _again > 0:
		_attack_again(target)
		return
	_is_erupting = false
	_walk(target, delta)


func _walk(target: Fighter, delta: float) -> void:
	_time += delta * (6.0 if kind != "watcher" else 2.5) * pace()
	_sprite.frame = Pose.STRIKE if _strike > 0.0 else int(_time) % 2
	if kind == "watcher":
		_sprite.position.y = roundf(sin(_time * 1.6) * 2.0)
	_wait -= delta * pace() * haste
	if _strike > 0.0:
		return
	if kind == "wolf" and not _has_howled and hp < max_hp * 0.5:
		_howl_out()
		return
	var gap := target.position - position
	if absf(gap.x) > 2.0:
		_sprite.flip_h = gap.x < 0
	var distance := gap.length()
	if kind == "pup" and distance > DIG_REACH and not is_spawn:
		_bury(true)
		return
	if distance > _habit.stay:
		position += gap.normalized() * speed * pace() * delta
	if _wait <= 0.0 and distance <= _habit.trigger:
		_wait = _habit.interval
		_way = gap.normalized() if gap != Vector2.ZERO else Vector2.RIGHT
		_attack(target, distance)


func _stand() -> void:
	_leap = 0.0
	if kind != "watcher":
		_sprite.position.y = 0.0


# --- 땅강아쥐 ---

func _bury(on: bool) -> void:
	is_buried = on
	_sprite.frame = Pose.EXTRA if on else Pose.STRIKE
	if not on:
		_pop = POP_TIME
		_wait = 0.25


func _step_under(target: Fighter, delta: float) -> void:
	_time += delta * 7.0
	_sprite.frame = Pose.EXTRA
	_sprite.position.y = float(int(_time) % 2)
	var gap := target.position - position
	position += gap.normalized() * speed * pace() * delta
	_sprite.flip_h = gap.x < 0
	if gap.length() <= POP_REACH:
		_bury(false)
		played.emit("dig", position + Vector2(0, -4), 0.0, 1.0)


# --- 공격 ---

func _attack(target: Fighter, distance: float) -> void:
	match kind:
		"pup":
			danger.warn_shape(self, DangerShape.line(position, position + _way * BITE_LENGTH, 6.0), 0.5, _land)
		"wolf":
			if distance <= CLAW_RANGE:
				_again = 1
				_claw()
			else:
				_from = position
				_to = target.position
				_leap = LEAP_TIME
				danger.warn_circle(self, _to, LEAP_RADIUS, LEAP_TIME, func(fighters: Array[Fighter]): _pounce(fighters, target))
		"watcher":
			_turn += 1
			if _turn % 3 == 0 and not others.any(func(other): return other is RuinMob and other.host):
				_plant()
			elif _turn % 2 == 0:
				_is_erupting = true
				_again = 2
				_erupt(target)
			else:
				_stab()


## 이어지는 할퀴기와 솟구치는 촉수는 그때의 상대를 다시 겨눈다.
func _attack_again(target: Fighter) -> void:
	_again -= 1
	var gap := target.position - position
	_way = gap.normalized() if gap != Vector2.ZERO else _way
	_sprite.flip_h = _way.x < 0
	if _is_erupting:
		_erupt(target)
	else:
		_claw()


func _claw() -> void:
	danger.warn_shape(self, DangerShape.arc(position, _way, CLAW_REACH, deg_to_rad(CLAW_ANGLE)), CLAW_TIME, func(fighters: Array[Fighter]):
		played.emit("claw", position + CHEST, _way.angle(), 1.15)
		_land(fighters))


func _pounce(fighters: Array[Fighter], target: Fighter) -> void:
	_come_down(_to, target)
	_stand()
	played.emit("dig", position + Vector2(0, -4), 0.0, 1.6)
	_land(fighters)


## 뛰어오른 동안에는 그림만 떠오르고, 그림자가 떨어질 자리로 옮겨 간다.
func _step_leap(delta: float) -> void:
	_leap = maxf(_leap - delta, 0.0)
	var t := 1.0 - _leap / LEAP_TIME
	position = _from.lerp(_to, t)
	_sprite.position.y = -roundf(sin(t * PI) * LEAP_HEIGHT)
	_sprite.frame = Pose.EXTRA


## 울부짖으면 자신과 가까운 땅강아쥐가 빨라진다.
func _howl_out() -> void:
	_has_howled = true
	_howl = HOWL_TIME
	_fury = FURY_TIME + HOWL_TIME
	noted.emit("아우우")
	for other in others:
		if other is RuinMob and other.kind == "pup" and other.position.distance_to(position) <= CHEER_REACH:
			other._cheer = FURY_TIME


func _land(fighters: Array[Fighter]) -> void:
	_strike = STRIKE_TIME
	for fighter in fighters:
		fighter.take_damage(damage, self)


# --- 어둠파수꾼 ---

func _tentacle(way: Vector2) -> DangerShape:
	return DangerShape.line(position, position + way * TENTACLE_LENGTH, TENTACLE_WIDTH)


## 촉수 셋이 부채꼴로 뻗는다.
func _stab() -> void:
	for i in [-1, 0, 1]:
		var way := _way.rotated(i * STAB_GAP)
		danger.warn_shape(self, _tentacle(way), STAB_TIME, func(fighters: Array[Fighter]):
			played.emit("tendril", position + CHEST, way.angle(), 1.0)
			_land(fighters))


## 상대의 발밑에서 촉수가 솟는다. 세 번 이어진다.
func _erupt(target: Fighter) -> void:
	var at := target.position
	danger.warn_circle(self, at, ERUPT_RADIUS, ERUPT_TIME, func(fighters: Array[Fighter]):
		played.emit("tendril_up", at + Vector2(0, -20), 0.0, 1.0)
		_land(fighters))


## 플레이어가 맞으면 끌려와 몸에 알이 심긴다.
func _plant() -> void:
	noted.emit("알 심기")
	danger.warn_shape(self, _tentacle(_way), PLANT_TIME, func(fighters: Array[Fighter]):
		played.emit("tendril", position + CHEST, _way.angle(), 1.0)
		_strike = STRIKE_TIME
		for fighter in fighters:
			var before := fighter.hp
			fighter.take_damage(damage * 0.5, self)
			if fighter is Player and not fighter.dead and fighter.hp < before:
				fighter.dash(-_way * maxf(fighter.position.distance_to(position) - 40.0, 0.0), 0.2)
				host = fighter
				egg_left = Balance.PLANT_TIME
				egg_grip = Balance.PLANT_GRIP)


func _step_planted(delta: float) -> void:
	egg_left -= delta
	if egg_left > 0.0:
		return
	var victim := host
	host = null
	hatched.emit(victim.position)
	victim.take_damage(victim.stats.max_hp() * Balance.PLANT_DAMAGE, self)


func _step_eggs(delta: float) -> void:
	_lay -= delta
	if _lay > 0.0 or danger.left(self) > 0.0:
		return
	_lay = LAY_EVERY
	var count := others.filter(func(other): return other is WatcherEgg and other.mother == self).size()
	for i in mini(EGGS, EGGS_MAX - count):
		laid.emit(position + Vector2((-1 if i % 2 == 0 else 1) * randf_range(24, 44), randf_range(4, 22)))


func hit(amount: float, push: Vector2) -> bool:
	if push != Vector2.ZERO and kind == "pup": # 밀려나면 물지 못한다.
		danger.clear(self)
	if host:
		egg_grip -= 1
		if egg_grip <= 0:
			host = null
			noted.emit("알이 떨어졌다")
	return super(amount, push)


func fall() -> void:
	super()
	host = null

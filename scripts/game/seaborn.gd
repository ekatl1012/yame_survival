class_name Seaborn
extends Enemy
## 테라기담 1의 몹 시테러: 여섯 계열이 심해, 부영양, 퇴행으로 나뉜다.
## 때리면 신경 손상이 쌓인다. 퇴행은 유해를 남기고, 다른 시테러가 그것을 먹고 강해진다.

signal left_behind(family: String, at: Vector2) ## 유해를 남긴다.

enum Pose { WALK, STEP, READY, STRIKE }

const GRADES: Array[String] = ["deep", "eutrophic", "regressed"]
const SHEETS := {
	"predator_deep": preload("res://assets/sprites/sea_predator_deep.png"),
	"predator_eutrophic": preload("res://assets/sprites/sea_predator_eutrophic.png"),
	"predator_regressed": preload("res://assets/sprites/sea_predator_regressed.png"),
	"spewer_deep": preload("res://assets/sprites/sea_spewer_deep.png"),
	"spewer_eutrophic": preload("res://assets/sprites/sea_spewer_eutrophic.png"),
	"spewer_regressed": preload("res://assets/sprites/sea_spewer_regressed.png"),
	"founder_deep": preload("res://assets/sprites/sea_founder_deep.png"),
	"founder_eutrophic": preload("res://assets/sprites/sea_founder_eutrophic.png"),
	"founder_regressed": preload("res://assets/sprites/sea_founder_regressed.png"),
	"swirler_deep": preload("res://assets/sprites/sea_swirler_deep.png"),
	"swirler_eutrophic": preload("res://assets/sprites/sea_swirler_eutrophic.png"),
	"swirler_regressed": preload("res://assets/sprites/sea_swirler_regressed.png"),
	"guide_deep": preload("res://assets/sprites/sea_guide_deep.png"),
	"guide_eutrophic": preload("res://assets/sprites/sea_guide_eutrophic.png"),
	"guide_regressed": preload("res://assets/sprites/sea_guide_regressed.png"),
	"reaper_deep": preload("res://assets/sprites/sea_reaper_deep.png"),
	"reaper_eutrophic": preload("res://assets/sprites/sea_reaper_eutrophic.png"),
	"reaper_regressed": preload("res://assets/sprites/sea_reaper_regressed.png"),
}
## trigger 안에 상대가 들어오면 공격하고, stay보다 가까이 가지는 않는다. push는 맞았을 때 밀리는 정도
const HABITS := {
	"predator": {"trigger": 26.0, "stay": 22.0, "push": 1.0},
	"spewer": {"trigger": 95.0, "stay": 70.0, "push": 1.0},
	"founder": {"trigger": 44.0, "stay": 32.0, "push": 0.5},
	"swirler": {"trigger": 0.0, "stay": 16.0, "push": 0.5},
	"guide": {"trigger": 52.0, "stay": 38.0, "push": 0.2},
	"reaper": {"trigger": 115.0, "stay": 30.0, "push": 0.3},
}
const STRIKE_TIME := 0.2
const EAT_REACH := 14.0
const GLOW := Color("4fb4ff")
const HIDDEN_ALPHA := 0.55
const STAIN_SPEED := 1.3 ## 포식자가 명흔 위에서 빨라지는 배수
const SPIT_REACH := 320.0 ## 분출자가 명흔 위의 상대에게 쏠 수 있는 거리
const AURA := 34.0
const REAPER_CLOSE := 34.0

var family := ""
var grade := 0
var ate := "" ## 먹은 유해의 계열
var stains: Stains
var fighters: Callable ## 살아 있는 우리 편 모두를 돌려준다.
var food: Remains ## 먹으러 가는 유해

var _nerve := 0.0
var _data := {} ## Balance.SEABORN_FAMILY
var _habit := {}
var _wait := randf_range(0.2, 0.8) ## 다음 공격까지 남은 시간(초)
var _time := randf() * 4.0
var _strike := 0.0
var _eating := 0.0
var _aura := {} ## 소용자 둘레의 붉은 원. danger.moving에 올린 것
var _pulse := 0.0
var _drip := 0.0 ## 인도자가 다음 명흔을 흘릴 때까지
var _stacks := 0.0 ## 열초자가 맞힌 횟수
var _missed := 0.0 ## 열초자가 맞히지 못한 시간(초)


func _init(kind: String, wave: int) -> void:
	family = kind.get_slice("_", 0)
	grade = GRADES.find(kind.get_slice("_", 1))
	var stats := Balance.seaborn_stats(family, grade, wave)
	super(stats, SHEETS[kind], Pose.size())
	_nerve = stats.nerve
	_data = Balance.SEABORN_FAMILY[family]
	_habit = HABITS[family]
	_sprite.offset = Vector2(0, 3 - _sprite.texture.get_height() / 2.0)


func body() -> Array[Vector2]:
	var points := super()
	if family in ["guide", "reaper"]:
		points.append(position + Vector2(0, -22))
	return points


func chase(target: Fighter, delta: float) -> void:
	var casting := danger.left(self) > 0.0
	if casting and family != "predator":
		knockback = Vector2.ZERO
	position += knockback * _habit.push * delta
	knockback = knockback.move_toward(Vector2.ZERO, FRICTION * delta)
	var can_act := _tick(delta)
	_strike = maxf(_strike - delta, 0.0)
	_wait -= delta * haste
	_calm_down(delta)
	_sprite.self_modulate.a = HIDDEN_ALPHA if family == "reaper" and _on_stain() else 1.0
	if family == "swirler":
		_step_aura(delta, can_act)
	if not can_act:
		_drop_food()
		return
	if family == "guide" and hp < max_hp * 0.5:
		_step_drip(delta)
	if casting:
		_sprite.frame = Pose.READY
		return
	_time += delta * 6.0
	_sprite.frame = Pose.STRIKE if _strike > 0.0 else int(_time) % 2
	if food:
		_go_eat(delta)
		return
	var gap := target.position - position
	if absf(gap.x) > 2.0:
		_sprite.flip_h = gap.x < 0
	var distance := gap.length()
	if distance > _habit.stay and _strike <= 0.0:
		_walk(gap, delta)
	if _wait > 0.0 or family == "swirler":
		return
	if distance <= _habit.trigger or _can_spit(target, distance):
		_wait = _data.interval
		_attack(target, distance)


func _walk(gap: Vector2, delta: float) -> void:
	var rate := STAIN_SPEED if family == "predator" and _on_stain() else 1.0
	position += gap.normalized() * speed * rate * pace() * delta


func _on_stain() -> bool:
	return stains.covers(position)


# --- 공격 ---

func _attack(target: Fighter, distance: float) -> void:
	var way := position.direction_to(target.position)
	if way == Vector2.ZERO:
		way = Vector2.RIGHT
	match family:
		"predator":
			danger.warn_shape(self, DangerShape.line(position, position + way * 34.0, 6.0), 0.5, _land)
		"spewer":
			if _can_spit(target, distance):
				danger.warn_circle(self, target.position, 22.0, 1.0, _land)
				return
			var thorns := 5 if grade == 1 else 3
			for i in thorns:
				var ray := way.rotated(deg_to_rad(28.0) * (i * 2.0 / (thorns - 1) - 1.0))
				danger.warn_shape(self, DangerShape.line(position, position + ray * 110.0, 5.0), 1.0, _land)
		"founder":
			danger.warn_circle(self, position + way * 26.0, 24.0, 0.9, _land)
		"guide":
			danger.warn_shape(self, DangerShape.arc(position, way, 62.0, deg_to_rad(55)), 1.2, _land)
		"reaper":
			if distance < REAPER_CLOSE:
				danger.warn_shape(self, DangerShape.arc(position, way, 40.0, deg_to_rad(60)), 0.9, _land.bind(2.0))
			else:
				danger.warn_shape(self, DangerShape.line(position, position + way * 130.0, 5.0), 0.7, _land)


## 분출자는 명흔을 밟은 상대라면 멀리서도 쏜다.
func _can_spit(target: Fighter, distance: float) -> bool:
	return family == "spewer" and distance <= SPIT_REACH and stains.covers(target.position)


func _land(hit_fighters: Array[Fighter], ratio := 1.0) -> void:
	_strike = STRIKE_TIME
	for fighter in hit_fighters:
		var before := fighter.hp
		if fighter.take_damage(damage * ratio, self):
			_sting(fighter, _nerve, fighter.hp >= before)


## 신경 손상을 쌓는다. 다 막은 공격은 절반만 쌓는다.
func _sting(fighter: Fighter, amount: float, is_blocked: bool) -> void:
	_stacks = minf(_stacks + 1.0, Balance.REAPER_STACKS)
	_missed = 0.0
	var player := fighter as Player
	if player:
		player.by_sea = true
	fighter.add_nerve(amount * (Balance.NERVE_BLOCKED if is_blocked else 1.0) * (2.0 if ate == "spewer" else 1.0))
	if player:
		player.by_sea = false


## 소용자: 둘레의 붉은 원 안에 있으면 1초마다 다친다. 기절했거나 먹는 동안에는 원이 사라진다.
func _step_aura(delta: float, can_act: bool) -> void:
	if not can_act or _eating > 0.0:
		_end_aura()
		return
	if _aura.is_empty():
		_aura = danger.add_moving_circle(position, AURA * (1.3 if grade == 1 else 1.0))
		_pulse = 1.0
	_aura.center = position
	_pulse -= delta
	if _pulse > 0.0:
		return
	_pulse = 1.0
	for fighter: Fighter in fighters.call():
		if not fighter.dead and fighter.position.distance_to(position) <= _aura.radius:
			var before := fighter.hp
			if fighter.seep(damage, self):
				_sting(fighter, _nerve * (2.0 if _on_stain() else 1.0), fighter.hp >= before)


func _end_aura() -> void:
	if not _aura.is_empty():
		danger.remove_moving(_aura)
		_aura = {}


## 인도자: 체력이 절반 아래면 발밑에 명흔을 흘린다.
func _step_drip(delta: float) -> void:
	_drip -= delta
	if _drip <= 0.0:
		_drip = 1.5 if grade == 1 else 2.0
		_stain(1.0)


func _stain(size: float) -> void:
	stains.add_patch(position, Balance.STAIN_RADIUS * size, damage / Balance.SEABORN[family][grade].damage * Balance.STAIN_DAMAGE)


## 열초자: 한동안 맞히지 못하면 쌓인 것이 줄어든다.
func _calm_down(delta: float) -> void:
	_missed += delta
	if _missed > Balance.REAPER_QUIET:
		_stacks = maxf(_stacks - Balance.REAPER_FADE * delta, 0.0)


func force() -> float:
	var more := 0.0
	if family == "reaper":
		more += 0.1 if grade == 1 else 0.15
	if ate == "reaper":
		more += 0.08
	return super() * (1.0 + more * floorf(_stacks))


# --- 버티기 ---

func hit(amount: float, push: Vector2) -> bool:
	if push != Vector2.ZERO and family == "predator": # 밀려나면 찌르지 못한다.
		danger.clear(self)
	return super(amount, push)


func dodges() -> bool:
	if _is_hindered():
		if ate == "predator":
			ate = ""
			_glow(false)
		return false
	var miss := 1.0
	if family == "predator":
		miss -= Balance.DODGE[grade]
	if ate == "predator":
		miss *= 1.0 - Balance.DODGE_ATE
	return randf() >= miss


## 기절, 속박, 둔화에 걸려 있는지
func _is_hindered() -> bool:
	return _stun > 0.0 or pace() < 1.0


func resist(is_magic: bool) -> float:
	return 0.7 if is_magic and (family == "founder" or ate == "founder") else 1.0


func reduce(amount: float) -> float:
	if family == "guide" and hp < max_hp * 0.5 or ate == "guide" and hp < max_hp * 0.4:
		amount *= 0.5
	if family == "reaper" and _on_stain():
		amount *= 0.7
	return amount


func can_flee() -> bool:
	return family != "swirler"


func stun(time: float) -> void:
	super(time * (1.0 - _data.stun_cut) * (0.5 if ate == "swirler" else 1.0))


# --- 유해 ---

func can_eat() -> bool:
	return ate.is_empty() and food == null and _stun <= 0.0 and danger.left(self) <= 0.0


func _go_eat(delta: float) -> void:
	if food.gone:
		_drop_food()
		return
	var gap := food.position - position
	if gap.length() > EAT_REACH:
		_walk(gap, delta)
		return
	_sprite.frame = Pose.READY
	_eating += delta
	if _eating < Balance.EAT_TIME:
		return
	ate = food.family
	hp = minf(hp + max_hp * Balance.EAT_HEAL, max_hp)
	if ate == "swirler":
		ills.haste = 2.0
	food.vanish()
	_drop_food()
	_glow(true)


func _drop_food() -> void:
	_eating = 0.0
	if food:
		food.eater = null
	food = null


## 유해를 먹은 시테러는 몸 둘레가 파랗게 빛난다.
func _glow(on: bool) -> void:
	_sprite.material = null
	if on:
		show_outline()
		_sprite.material.set_shader_parameter("color", GLOW)


func fall() -> void:
	super()
	_end_aura()
	_drop_food()
	if family == "founder" and _stun <= 0.0:
		_stain(1.5 if grade == 1 else 1.0)
	if grade == 2:
		left_behind.emit(family, position)

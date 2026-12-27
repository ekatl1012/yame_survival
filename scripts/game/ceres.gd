class_name Ceres
extends RefCounted
## 테라기담 2의 세레스 테크로 쌓이는 상태들: 탄창과 재장전, 신성탄, 신성, 취약, 선택의 결과.
## 적을 때리는 일은 CeresSkills가 한다.

signal noted(text: String)
signal fired ## 탄을 한 발 썼다.

const ID := "ceres"
const STATS: Array[String] = ["str", "agi"]
const HOLY := Color("ffe28a")
const SILVER := Color("dfe8f4")
const RADIANCE := Color("ffd860")

var ammo := Balance.MAGAZINE
var is_holy := false ## 지금 탄창에 든 것이 신성탄인지
var reloads := 0 ## 이번 웨이브에 재장전한 횟수
var reload_left := 0.0
var reload_time := Balance.RELOAD_TIME ## 지금 재장전에 걸리는 시간
var weak_left := 0.0 ## 재장전 뒤의 취약
var sanctity := 0 ## 신성
var is_primed := false ## 반짝반짝!: 다음 탕!이 더 아프다.

var _p: Player
var _sanct_wait := Balance.SANCT_TIME
var _choice_wait := Balance.CHOICE_TIME


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	weak_left = maxf(weak_left - delta, 0.0)
	if _p.is_staggered() or not has_gun():
		return
	if ammo <= 0 and reload_left <= 0.0:
		reload()
	elif reload_left > 0.0:
		reload_left -= delta
		if reload_left <= 0.0:
			_load()
	_step_sanctity(delta)
	_step_choice(delta)


func start_wave() -> void:
	reloads = 0
	sanctity = 0
	reload_left = 0.0
	weak_left = 0.0
	is_holy = false
	is_primed = false
	ammo = size()
	_sanct_wait = Balance.SANCT_TIME
	_choice_wait = Balance.CHOICE_TIME


func is_open() -> bool:
	return _p.techs.passive("silver") > 0.0


## 재장전할 일이 있는지. 시련에서 세레스의 별 없이 탄을 쓰는 스킬만 들고 와도 재장전한다.
func has_gun() -> bool:
	return is_open() or _p.techs.opened().any(func(id):
		return id == "bang" or need(_p.techs.star(id).get("skill", "")) > 0)


# --- 탄창 ---

## 탄창에 들어가는 탄의 수. 흐트러져도 줄지 않는다.
func size() -> int:
	return Balance.MAGAZINE + sanctity + int(_p.techs.passive("chariot")) + int(_p.inventory.effect("mag_more", ID))


## 그 스킬에 드는 탄. 0이면 탄을 쓰지 않는 스킬이다. 남은 탄을 모두 쓰는 스킬은 한 발만 있어도 된다.
static func need(skill: String) -> int:
	var info: Dictionary = Techs.SKILLS.get(skill, {})
	return 1 if info.has("empties") else info.get("ammo", 0)


## 지금 그 스킬을 쓸 수 없는 까닭
func cast_block(skill: String) -> String:
	var count := need(skill)
	if count <= 0:
		return ""
	if reload_left > 0.0:
		return "재장전 %.1f초" % reload_left
	return "탄이 모자라 재장전합니다" if ammo < count else ""


func can_fire() -> bool:
	return reload_left <= 0.0 and ammo > 0


## 탄이 가득 찼거나 이미 재장전하고 있으면 아무 일도 없다.
func reload() -> void:
	if reload_left <= 0.0 and ammo < size():
		reload_time = Balance.QUICK_RELOAD if _p.passive("quick_hands") > 0.0 else Balance.RELOAD_TIME
		reload_left = reload_time


func reload_ratio() -> float:
	return clampf(1.0 - reload_left / reload_time, 0.0, 1.0)


func _load() -> void:
	reload_left = 0.0
	reloads += 1
	weak_left = Balance.WEAK_TIME
	is_holy = _p.passive("sanctity") > 0.0 and reloads % (Balance.HOLY_EVERY - int(_p.inventory.effect("holy_sooner", ID))) == 0
	if is_holy:
		sanctity = mini(sanctity + 1, Balance.SANCT_MAX)
		noted.emit("신성탄")
	ammo = size()


func spend(count: int) -> void:
	count = mini(count, ammo)
	ammo -= count
	for i in count:
		fired.emit()


func add_ammo(count: int) -> void:
	if reload_left <= 0.0:
		ammo = mini(ammo + count, size())


# --- 붙는 값 ---

func power() -> float:
	return _p.passive("choice_result") + _lone_power()


## 지난 꿈의 펜던트: 시야 안의 적이 하나뿐일 때
func _lone_power() -> float:
	var ratio := _p.inventory.effect("lone")
	return ratio if ratio > 0.0 and _p.is_facing_one else 0.0


## 신성탄으로 늘어나는 피해의 배수
func holy_power() -> float:
	return 1.0 + Balance.HOLY_POWER if is_holy else 1.0


## 전차: 탄이 넉넉할 때 쓰는 Q/E/R
func chariot_power() -> float:
	return 1.0 + Balance.CHARIOT_POWER if _p.passive("chariot") > 0.0 and ammo >= Balance.CHARIOT_LINE else 1.0


## 취약으로 더 받는 피해의 비율
func weakness() -> float:
	if weak_left <= 0.0:
		return 0.0
	return (Balance.QUICK_WEAK if _p.techs.passive("quick_hands") > 0.0 else Balance.WEAK_HURT) * (1.0 - _p.inventory.effect("weak_ease"))


## 지난 꿈의 펜던트와 검푸른 씨앗: 시테러에게 받는 피해가 줄어드는 비율
func guard(attacker: Enemy) -> float:
	return _p.inventory.effect("seaborn_guard") if attacker is Seaborn else 0.0


## 검푸른 씨앗: 시야 안의 적이 느려지는 비율. 보스는 느려지지 않는다.
func seed_slow(enemy: Enemy) -> float:
	if enemy.is_boss or enemy.is_thing:
		return 0.0
	var slow := _p.inventory.effect("seed_seaborn" if enemy is Seaborn else "seed_slow")
	return slow if slow > 0.0 and enemy.position.distance_to(_p.position) <= _p.sight() else 0.0


# --- 시간이 지나며 일어나는 일 ---

func _step_sanctity(delta: float) -> void:
	if sanctity <= 0:
		return
	_sanct_wait -= delta
	if _sanct_wait <= 0.0:
		_sanct_wait += Balance.SANCT_TIME
		_p.heal(_p.stats.max_hp() * Balance.SANCT_HEAL * sanctity)


## 선택의 결과: 아군의 체력을 받아 오고, 아군이 없으면 내가 잃는다. 이것으로는 쓰러지거나 흐트러지지 않는다.
func _step_choice(delta: float) -> void:
	if _p.passive("choice_result") <= 0.0:
		return
	_choice_wait -= delta
	if _choice_wait > 0.0:
		return
	_choice_wait += Balance.CHOICE_TIME
	var most := _p.stats.max_hp()
	if _p.allies.is_empty():
		_p.lose_hp(clampf(_p.hp - most * Balance.CHOICE_FLOOR, 0.0, most * Balance.CHOICE_SELF))
		return
	for ally in _p.allies:
		var full := ally.stats.max_hp()
		ally.hp -= clampf(ally.hp - full * Balance.CHOICE_FLOOR, 0.0, full * Balance.CHOICE_ALLY)
	_p.heal(most * Balance.CHOICE_HEAL)

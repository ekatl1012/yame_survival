class_name Sienaid
extends RefCounted
## 용살기담의 시에나이드와 도[刀] 테크로 쌓이는 상태들: 신성력, 신앙, 카르마, 축적, 여신의 축복, 사람으로 나온 도.
## 적을 때리는 일은 SienaidSkills가 한다.

signal noted(text: String)
signal risen ## 세계수의 힘으로 되살아났다.
signal returned ## 도가 검으로 돌아왔다.

const ID := "sienaid"
const STATS: Array[String] = ["agi", "mag"]
const GOLD := Color("ffdc78")
const DEEP := Color("8cb8f8") ## [ 절망 ]의 푸른 물빛
const SILVER := Color("c8e4f0")
const DARK := Color("9c8cbc")
const HOME := "elvenheim" ## 세계수가 있는 테마
const FOE := "siren_yukino" ## 나의 원수, 나의 친우여. 용살기담에 나올 세이렌::유키노. 테라기담의 유키노는 아니다.
## 마물로 보는 몹. 시테러는 모두 마물이다.
const MONSTERS: Array[String] = ["lamp", "jiangshi", "lion", "pup", "wolf", "watcher", "regen"]

var holiness := 0.0 ## 신성력
var faith := 0 ## 시에나이드ㅡ신앙
var good := 0 ## 카르마 - 선
var stacks := 0 ## 축적
var bless_left := 0.0 ## 여신의 축복이 끝날 때까지(초)
var do_left := 0.0 ## 사람으로 나온 도에게 남은 체력의 비율. 0이면 검으로 돌아와 있다.

var is_home := false ## 엘븐하임에 있는지
var has_risen := false ## 이 테마에서 이미 되살아났는지

var _p: Player
var _faith_wait := Balance.SIE_FAITH_TIME
var _hit_wait := 0.0
var _lost := 0.0 ## 아직 축적이 되지 않은 잃은 체력(최대 체력의 비율)


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	bless_left = maxf(bless_left - delta, 0.0)
	_hit_wait = maxf(_hit_wait - delta, 0.0)
	do_left = minf(do_left, 1.0)
	if _p.hero.costume == ID and _p.is_revealed != is_out(): # 도가 나와 있는 동안에는 빈손이다.
		_p.is_revealed = is_out()
	if _p.passive("holiness") > 0.0:
		var is_short := _p.passive("sie_guide") > 0.0 and holiness < Balance.GUIDE_LINE
		gain_holiness((Balance.HOLINESS_REGEN + (Balance.GUIDE_REGEN if is_short else 0.0)) * delta)
	if _p.passive("sie_faith") > 0.0:
		_faith_wait -= delta
		if _faith_wait <= 0.0:
			_faith_wait += Balance.SIE_FAITH_TIME
			_gain_faith()


## 신성력의 빛깔. 스킨에 따라 다르다.
func glow() -> Color:
	return DEEP if is_deep() else GOLD


## 시에나이드나 도의 [ 절망 ]을 입었는지
func is_deep() -> bool:
	return _p.hero.skin() in [SkinMoves.DESPAIR, DoAlly.DESPAIR]


func start_wave() -> void:
	good = 0
	if has_holiness():
		holiness = maxf(holiness, Balance.HOLINESS_START + _p.inventory.effect("holy_start")) # 남은 신성력은 다음 웨이브로 이어진다.


func start_theme(at_home: bool) -> void:
	is_home = at_home
	has_risen = false


## 세계수의 자식: 엘븐하임에서 한 번 되살아난다.
func endure() -> bool:
	if not is_home or has_risen or _p.techs.passive("world_child") <= 0.0:
		return false
	has_risen = true
	_p.hp = maxf(_p.hp, _p.stats.max_hp() * maxf(Balance.WORLD_CHILD_HP, _p.inventory.effect("rise_hp")))
	_p.office.untouchable = maxf(_p.office.untouchable, Balance.WORLD_CHILD_TIME)
	noted.emit("세계수의 자식")
	risen.emit()
	return true


# --- 신성력 ---

func has_holiness() -> bool:
	return _p.techs.passive("holiness") > 0.0


func gain_holiness(amount: float) -> void:
	if has_holiness():
		holiness = minf(holiness + amount * (1.0 + faith * Balance.SIE_FAITH_GAIN), Balance.HOLINESS_MAX)


## 도움 스킬에서 나온 값의 절반을 신성력으로 얻는다.
func gain_from(value: float) -> void:
	gain_holiness(minf(value * Balance.HOLINESS_PART, Balance.HOLINESS_CAP))


## 신성력을 쓰는 스킬이면 쓰고, 쓰기 전의 신성력으로 늘어나는 피해의 배수를 돌려준다.
func spend(skill: String) -> float:
	var info: Dictionary = Techs.SKILLS[skill]
	if not info.has("holy"):
		return 1.0
	var power := 1.0 + holiness * Balance.HOLINESS_POWER
	holiness = maxf(holiness - info.holy, 0.0)
	faith = maxi(faith - info.get("faith", 0), 0)
	return power


## 지금 그 스킬을 쓸 수 없는 까닭
func cast_block(skill: String) -> String:
	if skill == "do_call" and is_out():
		return "도가 이미 나와 있습니다"
	var info: Dictionary = Techs.SKILLS.get(skill, {})
	if holiness < info.get("holy", 0):
		return "신성력이 모자랍니다"
	if faith < info.get("faith", 0):
		return "시에나이드ㅡ신앙이 모자랍니다"
	return ""


# --- 신앙과 카르마 ---

func _gain_faith() -> void:
	faith = mini(faith + 1, Balance.SIE_FAITH_MAX)


## 스킬로 적을 맞혔다.
func on_skill_hit(enemy: Enemy) -> void:
	if enemy.ill("evil") > 0 and _hit_wait <= 0.0 and _p.passive("sie_faith") > 0.0:
		_hit_wait = Balance.SIE_FAITH_HIT
		_gain_faith()


## 나나 아군이 맞았다. 때린 적에게 악이 쌓인다.
func on_attacked(attacker: Enemy) -> void:
	_stain(attacker, Balance.EVIL_STRUCK)


## 적의 공격이 떨어졌다. 빗나갔어도 악이 쌓인다. 맞힌 공격은 on_attacked에서 이미 세었다.
func on_attempt(attacker: Enemy) -> void:
	_stain(attacker, Balance.KARMA_STEP)


func _stain(attacker: Enemy, amount: int) -> void:
	if attacker == null or attacker.is_thing or attacker.ills.evil_wait > 0.0 or _p.passive("karma") <= 0.0:
		return
	attacker.ills.evil_wait = Balance.EVIL_WAIT
	attacker.ills.evil = maxi(mini(attacker.ills.evil + amount, Balance.KARMA_MAX), attacker.ills.evil)


## 여신의 가호를 썼다. value는 나온 보호막의 값
func on_guard(value: float) -> void:
	gain_from(value)
	if _p.passive("karma") > 0.0:
		good = mini(good + Balance.KARMA_STEP, Balance.KARMA_MAX)
	if _p.passive("sie_bless") > 0.0:
		bless_left = Balance.SIE_BLESS_TIME


## 여신의 인도와 달빛 망토: 가끔 공격을 피한다.
func dodges() -> bool:
	if randf() < _p.passive("sie_guide"):
		gain_holiness(Balance.GUIDE_GAIN)
		noted.emit("여신의 인도")
		return true
	if randf() < _p.inventory.effect("evade"):
		noted.emit("회피")
		return true
	return false


# --- 도와 축적 ---

## 도가 사람으로 나와 있는지
func is_out() -> bool:
	return do_left > 0.0


## 전진패도로 피해를 줬다. 도가 나와 있으면 그 일부를 신성력으로 얻는다.
func on_blade(dealt: float) -> void:
	if is_out() and dealt > 0.0:
		gain_holiness(dealt * Balance.DO_HOLY)


func call_do() -> void:
	do_left = 1.0


func do_max_hp() -> float:
	return _p.stats.max_hp() * Balance.DO_HP


func do_hp() -> float:
	return do_max_hp() * do_left


func heal_do(amount: float) -> void:
	if is_out():
		do_left = minf(do_left + amount / do_max_hp(), 1.0)


## 도가 다친다. 체력이 다하면 검으로 돌아오고, 쿨타임은 이때부터 센다.
func hurt_do(amount: float) -> void:
	if not is_out():
		return
	do_left = maxf(do_left - amount / do_max_hp(), 0.0)
	if not is_out():
		_p.start_cooldown("do_call")
		noted.emit("도[刀] 귀환")
		returned.emit()


## 검이 손에 없는 동안 도[刀]의 SPACE는 신성력의 빛이 된다.
func form(strike: String) -> String:
	return "sie_light" if strike == "do_slash" and is_out() else strike


## 체력을 잃을 때마다 부른다. 별과 마검이 함께 있으면 두 배로 쌓인다.
func on_lost(ratio: float) -> void:
	var rate := (1 if _p.techs.passive("do_stack") > 0.0 else 0) + (1 if _p.inventory.effect("do_stack") > 0.0 else 0)
	if rate <= 0:
		return
	_lost += ratio
	var count := int(_lost * 100.0 + 0.001)
	_lost = maxf(_lost - count / 100.0, 0.0)
	stacks = mini(stacks + count * Balance.STACK_GAIN * rate, Balance.STACK_MAX)


## SPACE 스킬에 곱하는 축적의 배수. 맞혔으면 축적이 절반으로 줄어든다.
func spend_on_space(landed: bool) -> float:
	var is_open := _p.passive("do_stack") > 0.0
	if is_out() and is_open: # 도가 나와 있는 동안에는 도가 쓴다.
		return 1.0
	return spend_stacks(landed) if _p.inventory.effect("do_stack") > 0.0 or is_open and _p.strike() == "do_slash" else 1.0


func spend_stacks(landed: bool) -> float:
	var power := 1.0 + stacks * Balance.STACK_POWER
	if landed:
		stacks = stacks >> 1
	return power


# --- 붙는 값 ---

func guard() -> float:
	return faith * Balance.SIE_FAITH_GUARD + good * Balance.GOOD_GUARD + _p.inventory.effect("robe_guard")


## 여신의 축복: 나와 아군이 주는 피해가 늘어나는 비율
func power() -> float:
	return Balance.SIE_BLESS_POWER if bless_left > 0.0 else 0.0


## 그 적에게만 붙는 추가 피해의 비율. owner는 스킬의 주인
func power_against(enemy: Enemy, owner: String) -> float:
	var total := _p.passive("purity") if is_monster(enemy) else 0.0
	return total + (enemy.ill("evil") * Balance.EVIL_HURT if owner == ID and _p.passive("karma") > 0.0 else 0.0)


static func is_monster(enemy: Enemy) -> bool:
	return not enemy.is_boss and not enemy.is_thing and (enemy is Seaborn or enemy.kind_id.get_slice("_", 0) in MONSTERS)


## 궁니르: R 스킬에 곱하는 값
func spear_power(skill: String) -> float:
	if Techs.key_of(skill) != "skill_r":
		return 1.0
	return 1.0 + _p.inventory.effect("r_power") + (_p.inventory.effect("spear_power") if skill == "sie_gungnir" else 0.0)

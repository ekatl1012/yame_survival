class_name Mable
extends RefCounted
## 테라기담 2의 메이블 테크로 쌓이는 상태들: 자동 회피, 흉터, 흘려 넘기기, 매복자. 보스 메이블이 나에게 남긴 흉터도 여기 둔다.
## 스킬과 연출은 MableSkills가 맡는다.

signal noted(text: String)
signal dodged ## 자동으로 공격을 피했다.
signal slipped(attacker: Enemy) ## 흘려 넘기기로 공격을 피했다.

const ID := "mable"
const GOLD := Color("f0d070")
const SCAR_ICON := preload("res://assets/ui/ill_scar.png")

var parry_left := 0.0 ## 흘려 넘기기: 단검을 세우고 있는 동안
var worn := 0 ## 자동 회피를 이어 한 횟수. 확률이 1/(1+worn)이 된다.
var ambush_left := 0.0 ## 매복자: 회피한 뒤 첫 스킬이 강해지는 시간
var swift_left := 0.0 ## 끈 묶은 부츠: 회피한 뒤 빨라진 시간
var blow_reach := 1.0 ## 지금 나가는 메이블 스킬의 범위에 곱하는 값
var scars := 0 ## 보스 메이블이 나에게 남긴 흉터
var scar_left := 0.0
var scars_deep := false ## 시련의 깊어지는 흉터. 하나하나는 얕지만 겹친다.

var _p: Player
var _restore := 0.0 ## 줄어든 회피 확률이 한 단계 돌아오기까지
var _strap_wait := 0.0


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	parry_left = maxf(parry_left - delta, 0.0)
	ambush_left = maxf(ambush_left - delta, 0.0)
	swift_left = maxf(swift_left - delta, 0.0)
	_strap_wait = maxf(_strap_wait - delta, 0.0)
	scar_left = maxf(scar_left - delta, 0.0)
	if scar_left <= 0.0 or _p.passive("undefined") > 0.0:
		_heal_scars()
	if worn <= 0:
		return
	_restore -= delta
	if _restore <= 0.0:
		_restore += Balance.MAB_RESTORE
		worn -= 1


func start_wave() -> void:
	worn = 0
	_heal_scars()


func finish_wave() -> void:
	parry_left = 0.0
	ambush_left = 0.0
	swift_left = 0.0
	_heal_scars()


# --- 회피 ---

## 은둔 생활로 지금 공격을 피할 확률. 흐트러지면 0이다.
func chance() -> float:
	if _p.passive("mab_hermit") <= 0.0:
		return 0.0
	var more := _p.inventory.effect("mab_cloak")
	return minf(Balance.MAB_DODGE + _p.stats.total("agi") * Balance.MAB_DODGE_AGI + more, Balance.MAB_DODGE_MAX + more) / (1.0 + worn)


## 이번 공격을 피했는지. 흘려 넘기기가 먼저이고, 그것은 자동 회피의 확률을 줄이지 않는다.
func dodges(attacker: Enemy) -> bool:
	if parry_left > 0.0:
		parry_left = 0.0
		scar(attacker, Balance.MAB_PARRY_SCAR)
		slipped.emit(attacker)
		return true
	if not _slips():
		return false
	if _p.passive("mab_awe") > 0.0:
		scar(attacker, Balance.MAB_SCAR_TIME)
	noted.emit("회피")
	dodged.emit()
	return true


func _slips() -> bool:
	if randf() < chance():
		worn += 1
		_restore = Balance.MAB_RESTORE
		return true
	if not _p.techs.has("mab_hermit") and randf() < _p.inventory.effect("mab_evade"):
		return true
	return randf() < Trials.bonus("dodge") / 100.0


## 무엇으로 피했든 적의 공격을 피할 때마다 부른다.
func on_evade() -> void:
	if _p.passive("mab_ambush") > 0.0:
		ambush_left = Balance.MAB_AMBUSH_TIME
	if _p.inventory.effect("dodge_speed") > 0.0:
		swift_left = Balance.MAB_BOOTS_TIME
	if _p.inventory.effect("dodge_mp") > 0.0 and _strap_wait <= 0.0:
		_strap_wait = Balance.MAB_STRAP_WAIT
		_p.gain_mp(_p.inventory.effect("dodge_mp"))


# --- 흉터 ---

## 적에게 흉터를 남긴다. 이미 흉터가 있으면 새로 남지 않는다.
func scar(enemy: Enemy, time: float) -> void:
	if not is_instance_valid(enemy) or enemy.is_thing:
		return
	if enemy.ills.scar <= 0.0:
		enemy.ills.scar = time + _p.inventory.effect("scar_more")


## 흉터를 time초로 다시 채운다. 더 오래 남은 것은 줄이지 않는다.
func renew(enemy: Enemy, time: float) -> void:
	if is_instance_valid(enemy) and not enemy.is_thing:
		enemy.ills.scar = maxf(enemy.ills.scar, time + _p.inventory.effect("scar_more"))


## 위엄: 메이블의 스킬이 맞으면 흉터를 남긴다.
func on_hit(enemy: Enemy, blow: Dictionary) -> void:
	if blow.has("skill") and blow.get("owner", "") == ID and _p.passive("mab_awe") > 0.0:
		scar(enemy, Balance.MAB_SCAR_TIME)


## 벌어진 흉터: 그 적에게만 붙는 추가 피해의 비율
func power_against(enemy: Enemy) -> float:
	return _p.passive("mab_wound") if enemy.ill("scar") > 0.0 else 0.0


# --- 매복자 ---

## 피해를 주는 스킬이 나가기 직전에 부른다. 매복자가 켜져 있으면 다 쓰고, 이번 피해에 곱할 값을 돌려준다.
func ready_blow(skill: String) -> float:
	blow_reach = 1.0
	if ambush_left <= 0.0 or _p.passive("mab_ambush") <= 0.0 or Techs.SKILLS.get(skill, Techs.STRIKES.get(skill, {})).get("owner", "") != ID:
		return 1.0
	ambush_left = 0.0
	blow_reach = 1.0 + Balance.MAB_AMBUSH_REACH
	noted.emit("매복자")
	return 1.0 + Balance.MAB_AMBUSH_POWER


# --- 보스가 남긴 흉터 ---

## deep은 시련의 깊어지는 흉터
func wound(deep: bool) -> void:
	if _p.passive("undefined") > 0.0 or _p.werna.wards():
		return
	scars_deep = deep
	scars = mini(scars + 1, Balance.MBOSS_SCAR_MAX if deep else 1)
	scar_left = (Balance.MBOSS_DEEP_TIME if deep else Balance.MBOSS_SCAR_TIME) * _p.werna.harm_time()


func _heal_scars() -> void:
	scars = 0
	scar_left = 0.0


## 이동속도에 곱하는 값
func drag() -> float:
	return 1.0 - scars * (Balance.MBOSS_DEEP_SLOW if scars_deep else Balance.MBOSS_SCAR_SLOW)


## 주는 피해에 곱하는 값
func hindered() -> float:
	return 1.0 - scars * (Balance.MBOSS_DEEP_WEAK if scars_deep else Balance.MBOSS_SCAR_WEAK)


## 끈 묶은 부츠로 더 빨라진 비율
func speed() -> float:
	return _p.inventory.effect("dodge_speed") if swift_left > 0.0 else 0.0

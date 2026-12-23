class_name Seonghyeon
extends RefCounted
## 태독시의 이성현 테크로 쌓이는 상태들: 불굴의 군인, 버티기, 순정강철, 기다리겠습니다, CQC.
## 진동과 스킬은 SeonghyeonSkills가 맡는다.

signal noted(text: String)
signal shielded ## 순정강철이 공격을 막았다.
signal waited ## 기다리겠습니다가 시작되었다.

const ID := "seonghyeon"

var free_keys: Array[String] = [] ## MP와 쿨타임 없이 한 번 더 쓸 수 있는 칸
var free_left := 0.0
var hidden_left := 0.0 ## 적이 노리지 못하는 동안
var can_hold := true ## 버티기를 이번 웨이브에 쓸 수 있다.
var has_held := false ## 이번 웨이브에 버텼다.

var _p: Player
var _with_seolui := 0.0 ## 유설의의 스킬을 쓴 뒤 막아 주는 시간
var _steel_wait := 0.0


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	free_left = maxf(free_left - delta, 0.0)
	if free_left <= 0.0:
		free_keys.clear()
	hidden_left = maxf(hidden_left - delta, 0.0)
	_with_seolui = maxf(_with_seolui - delta, 0.0)
	_steel_wait = maxf(_steel_wait - delta, 0.0)
	_p.stats.insists = _p.passive("insist") > 0.0


func start_wave() -> void:
	can_hold = not has_held # 버틴 다음 웨이브에는 쉰다.
	has_held = false


func finish_wave() -> void:
	free_left = 0.0
	free_keys.clear()
	hidden_left = 0.0


## 불가능을 가능하게 한 자: 보스전이 시작될 때 부른다. 웨이브가 끝나면 사라진다.
func on_boss() -> void:
	var more := _p.techs.passive("impossible")
	if more <= 0.0:
		return
	_p.change_stats(func():
		for stat in PlayerStats.ORDER:
			_p.stats.add_boost(stat, more))
	noted.emit("불가능을 가능하게 한 자")


# --- 붙는 값 ---

## 불굴의 군인: 잃은 체력만큼 늘어나는 비율. 주는 피해와 받는 피해 감소가 같다.
func grit() -> float:
	if _p.passive("unyielding") <= 0.0:
		return 0.0
	var lost := 1.0 - _p.hp / _p.stats.max_hp()
	return minf(floorf(lost / Balance.UNYIELD_STEP + 0.001) * Balance.UNYIELD_POWER, Balance.UNYIELD_MAX)


# --- 순정강철 ---

## 스킬을 쓸 때마다 부른다. owners는 그 스킬의 주인
func on_used(owner: String) -> void:
	if owner == Seolui.ID:
		_with_seolui = Balance.STEEL_TIME


## 이번 공격을 이성현이 대신 막았는지
func blocks() -> bool:
	if _with_seolui <= 0.0 or _steel_wait > 0.0 or _p.passive("pure_steel") <= 0.0:
		return false
	_steel_wait = Balance.STEEL_EVERY - _p.inventory.effect("quick_steel")
	noted.emit("괜찮으십니까?")
	shielded.emit()
	return true


# --- 버티기 ---

func endure() -> bool:
	if _p.techs.passive("hold_on") <= 0.0 or not can_hold or has_held:
		return false
	has_held = true
	_p.hp = 1.0
	noted.emit("버티기")
	wait()
	return true


## 설의 씨... 기다, 리겠습니다: 버티기나 광신이 발동하면 잠시 몸을 숨긴다.
func wait() -> void:
	var healing := _p.techs.passive("i_wait")
	if healing <= 0.0:
		return
	hidden_left = Balance.WAIT_TIME
	_p.heal(_p.stats.max_hp() * healing)
	noted.emit("설의 씨... 기다, 리겠습니다.")
	waited.emit()


# --- CQC ---

func start_cqc() -> void:
	free_left = Balance.SEONG_CQC_TIME
	free_keys.assign(["skill_q", "skill_e"])


func is_free(key: String) -> bool:
	return key in free_keys


## 그 칸의 스킬을 공짜로 썼다. 공짜가 아니면 false.
func take_free(key: String) -> bool:
	if not is_free(key):
		return false
	free_keys.erase(key)
	return true

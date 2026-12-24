class_name Dabi
extends RefCounted
## 나히아의 다비 테크와 아이템으로 이어지는 상태들: 열기, 불길 걷기, 화상 크림.
## 적을 때리는 일은 DabiSkills가 한다.

signal burst ## 불안정: 열기가 가득 차 터진다.

const ID := "dabi"
const FIRE := Color("6cc0ff")
const STATS: Array[String] = ["mag", "agi"] ## 남은 불씨로 오르는 스탯

var heat := 0.0 ## 열기
var run_left := 0.0 ## 불길 걷기로 빨라진 시간(초)
var is_sheltered := false ## 꺼지지 않는 겁화: 내 겁화 안에 있다. DabiSkills가 채운다.

var _p: Player
var _quiet := 0.0 ## 불 스킬을 쓰지 않은 시간(초)
var _burn_wait := 1.0
var _burst_wait := 0.0
var _creams := 0 ## 이번 웨이브에 화상 크림으로 회복한 횟수


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	run_left = maxf(run_left - delta, 0.0)
	_burst_wait = maxf(_burst_wait - delta, 0.0)
	if heat <= 0.0:
		return
	_quiet += delta
	if _quiet >= (Balance.HEAT_QUIET_COLD if _p.techs.passive("cold_feet") > 0.0 else Balance.HEAT_QUIET):
		heat = maxf(heat - Balance.HEAT_COOL * delta, 0.0)
	if heat >= Balance.HEAT_MOST and _burst_wait <= 0.0 and _p.passive("dabi_unstable") > 0.0:
		_burst_wait = Balance.UNSTABLE_WAIT
		heat = Balance.UNSTABLE_HEAT
		burst.emit()
	_burn_wait -= delta
	if _burn_wait <= 0.0:
		_burn_wait += 1.0
		_scald()


func start_wave() -> void:
	heat = 0.0
	run_left = 0.0
	_quiet = 0.0
	_burn_wait = 1.0
	_burst_wait = 0.0
	_creams = 0


# --- 열기 ---

## 불 스킬을 썼다. 다비의 별이 없으면 열기도 없다.
func add_heat(amount: float) -> void:
	if amount <= 0.0 or _p.techs.passive("heat") <= 0.0:
		return
	heat = minf(heat + amount, Balance.HEAT_MOST)
	_quiet = 0.0


## 열기의 단계. 0은 그대로, 1은 뜨거움, 2는 가득 참
func stage() -> int:
	return 2 if heat >= Balance.HEAT_MOST else 1 if heat >= Balance.HEAT_LINE else 0


## 스스로 타서 잃는 체력. 이것으로는 체력이 10% 아래로 내려가지도 흐트러지지도 않는다.
func _scald() -> void:
	if _p.passive("heat") <= 0.0 or is_sheltered and _p.passive("endless_inferno") > 0.0:
		return
	var ratio: float = Balance.HEAT_LOSS[stage()] * (1.0 - _p.passive("cold_feet")) * (1.0 - _p.inventory.effect("heat_less")) * (1.0 - _p.inventory.effect("heat_half"))
	var most := _p.stats.max_hp()
	_p.lose_hp(minf(most * ratio, maxf(_p.hp - most * Balance.HEAT_FLOOR, 0.0)))


# --- 맞았을 때 ---

## 화상 크림
func on_hurt() -> void:
	var ratio := _p.inventory.effect("cream")
	if ratio <= 0.0 or _p.dead or _creams >= Balance.CREAMS:
		return
	_creams += 1
	_p.heal(_p.stats.max_hp() * ratio)


# --- 붙는 값 ---

## 다비의 스킬 피해에 곱하는 값
func skill_power(owner: String) -> float:
	return 1.0 + Balance.HEAT_POWER[stage()] if _is_mine(owner) else 1.0


## 식지 않는 열: 다비의 스킬 쿨타임에 곱하는 값
func rest(owner: String) -> float:
	return 1.0 - _p.passive("unfading_heat") if stage() > 0 and _is_mine(owner) else 1.0


func _is_mine(owner: String) -> bool:
	return ID in owner.split("+") and _p.passive("heat") > 0.0


func speed() -> float:
	return (Balance.RUN_SPEED if run_left > 0.0 else 0.0) + floori(heat / 10.0) * _p.passive("warm_step")

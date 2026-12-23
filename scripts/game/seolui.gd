class_name Seolui
extends RefCounted
## 태독시의 유설의 테크로 쌓이는 상태들: 검술 둔재, 검 뽑기, 분노, 운기조식, 대장간, 광신.
## 매화와 낙뢰처럼 적에게 닿는 일은 SeoluiSkills가 한다.

signal noted(text: String)
signal breathed(is_done: bool) ## 운기조식을 시작했거나 마쳤다.

const ID := "seolui"

var dull_hits := 0 ## 육합검을 맞힌 수
var forged := 0.0 ## 이번 웨이브에 벼린 무기로 늘어난 SPACE 스킬 피해
var cast_power := 1.0 ## 이번 스킬의 피해에 곱하는 값
var is_wrathful := false ## 분노: 다음 스킬이 강해진다.
var combo := 1.0 ## 유설의ㅡCQC로 이어 쓰는 동안의 피해 배수
var charging := 0.0 ## 뇌전낙하를 모으는 남은 시간
var deviated := 0.0 ## 주화입마로 스킬을 쓰지 못하는 시간
var steady := 0.0 ## 운기조식 뒤에 흐트러짐이 짧아지는 시간
var has_revived := false ## 광신: 이번 판에 이미 일어났다.

var _p: Player
var _is_fresh := true ## 이번 웨이브에 아직 SPACE 스킬을 쓰지 않았다.
var _calm := 0.0
var _swinging := 0.0
var _still := 0.0
var _breath_wait := 0.0
var _reach := 1.0
var _taesan := 0.0
var _partner := "" ## 유설의와 이성현 가운데 방금 스킬을 쓴 사람


func _init(player: Player) -> void:
	_p = player


func step(delta: float, is_moving: bool) -> void:
	_calm += delta
	_swinging = maxf(_swinging - delta, 0.0)
	charging = maxf(charging - delta, 0.0)
	deviated = maxf(deviated - delta, 0.0)
	steady = maxf(steady - delta, 0.0)
	_taesan = maxf(_taesan - delta, 0.0)
	_p.stats.top_strength = _taesan > 0.0
	_step_breath(delta, is_moving)


func start_wave() -> void:
	_is_fresh = true
	is_wrathful = false
	forged = 0.0
	if _p.techs.passive("forge") > 0.0:
		_forge(_p.stats.other_die(Balance.FORGE.keys().back()))


func _forge(face: int) -> void:
	for line: int in Balance.FORGE:
		if face <= line:
			forged = Balance.FORGE[line][1]
			noted.emit("대장간: %s" % Balance.FORGE[line][0])
			return


func finish_wave() -> void:
	combo = 1.0
	_taesan = 0.0
	charging = 0.0


# --- 붙는 값 ---

## 검술 둔재로 늘어난 피해(%)
func dull() -> int:
	return mini(floori(dull_hits / float(Balance.DULL_HITS)), Balance.DULL_MAX)


## SPACE 스킬의 피해가 늘어나는 비율
func space_power() -> float:
	return (dull() * 0.01 * _p.passive("dullard")) + (forged if _p.passive("forge") > 0.0 else 0.0)


## 모든 스킬의 피해에 곱하는 값
func skill_power() -> float:
	return cast_power * combo


func power_against(enemy: Enemy) -> float:
	return _p.passive("dull_shout") if enemy.hp > _p.hp else 0.0


## 이번 스킬의 범위에 곱하는 값
func reach() -> float:
	return _reach


func speed() -> float:
	return -0.5 if charging > 0.0 else 0.0


## 막기: 육합검을 휘두르는 동안 앞에서 오는 피해가 줄어드는 비율
func guard(attacker: Enemy) -> float:
	if _swinging <= 0.0 or attacker == null or _p.facing.dot(_p.position.direction_to(attacker.position)) <= 0.0:
		return 0.0
	return _p.passive("parry")


func is_taesan() -> bool:
	return _taesan > 0.0


func push_mountain() -> void:
	_taesan = Balance.TAESAN_TIME


## 운기조식을 마친 지 얼마 안 되었으면 짧아지는 흐트러짐(초)
func stagger_less() -> float:
	return Balance.BREATH_STAGGER if steady > 0.0 else 0.0


# --- 때리기 ---

## 스킬을 쓸 때마다 부른다. 분노는 이 스킬에 쓴다. owner는 그 스킬의 주인
func on_cast(owner := "") -> void:
	_calm = 0.0
	cast_power = _pair_up(owner)
	_reach = 1.0
	if is_wrathful and _p.passive("wrath") > 0.0:
		cast_power *= 1.0 + _p.passive("wrath")
		_reach = Balance.WRATH_RANGE
	is_wrathful = false


## 커플링: 유설의와 이성현의 스킬을 번갈아 쓰면 커지는 피해의 배수
func _pair_up(owner: String) -> float:
	if owner not in [ID, Seonghyeon.ID]:
		return 1.0
	var is_paired := _partner != "" and _partner != owner
	_partner = owner
	return 1.0 + (_p.inventory.effect("couple_ring") if is_paired else 0.0)


## SPACE 스킬을 휘두른다. 검 뽑기가 발동했으면 true.
func on_strike(strike: String) -> bool:
	var is_drawn := _p.passive("unsheathe") > 0.0 and (_is_fresh or _calm >= Balance.UNSHEATHE_TIME)
	_is_fresh = false
	on_cast(Techs.STRIKES[strike].get("owner", ""))
	if strike == "yukhap":
		_swinging = Balance.PARRY_TIME
	if is_drawn:
		noted.emit("검 뽑기")
		_p.rest_strike(_p.strike_interval() * 0.5)
	return is_drawn


## 육합검이 적을 맞힐 때마다 부른다.
func on_yukhap() -> void:
	if _p.passive("dullard") <= 0.0 or dull() >= Balance.DULL_MAX:
		return
	dull_hits += 1
	if dull_hits % Balance.DULL_HITS == 0:
		noted.emit("검술 둔재 +%d%%" % dull())


# --- 맞고 버티기 ---

## 체력을 잃을 때마다 부른다. ratio는 최대 체력에서 잃은 비율
func on_hurt(ratio: float) -> void:
	if ratio >= Balance.WRATH_LINE and _p.passive("wrath") > 0.0 and not is_wrathful:
		is_wrathful = true
		noted.emit("분노")
	if is_breathing():
		_break_breath()


## 광신: 한 판에 한 번 다시 일어난다.
func endure() -> bool:
	if _p.techs.passive("zealot") <= 0.0 or has_revived:
		return false
	has_revived = true
	_p.hp = maxf(_p.hp, _p.stats.max_hp() * Balance.ZEALOT_HP)
	_p.office.untouchable = maxf(_p.office.untouchable, Balance.ZEALOT_TIME)
	noted.emit("광신")
	_p.seonghyeon.wait()
	return true


# --- 운기조식 ---

func is_breathing() -> bool:
	return _still >= Balance.BREATH_START


func _step_breath(delta: float, is_moving: bool) -> void:
	_breath_wait = maxf(_breath_wait - delta, 0.0)
	if is_moving or _breath_wait > 0.0 or _p.passive("breathing") <= 0.0:
		_still = 0.0
		return
	var was := is_breathing()
	_still += delta
	if is_breathing() and not was:
		noted.emit("운기조식")
		breathed.emit(false)
	if _still < Balance.BREATH_START + Balance.BREATH_TIME:
		return
	_still = 0.0
	_breath_wait = Balance.BREATH_EVERY
	steady = Balance.BREATH_STAGGER_TIME
	_p.restore_mp(Balance.BREATH_MP)
	_p.heal(_p.stats.max_hp() * Balance.BREATH_HP)
	breathed.emit(true)
	if randf() < Balance.BREATH_MAG:
		_p.change_stats(_p.stats.raise.bind("mag", 1))
		noted.emit("마력 +1")


func _break_breath() -> void:
	_still = 0.0
	_breath_wait = Balance.BREATH_EVERY
	if randf() >= Balance.DEVIATE_CHANCE:
		return
	deviated = Balance.DEVIATE_TIME
	_p.mp = maxf(_p.mp - Balance.DEVIATE_MP, minf(_p.mp, 1.0))
	noted.emit("주화입마")

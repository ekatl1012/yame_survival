class_name Vector
extends RefCounted
## 나히아의 벡터 테크와 아이템으로 이어지는 상태들: 모아 둔 물, 처음 때린 적, 쓰러뜨린 수, 수분 피막.
## 적을 때리는 일은 VectorSkills가 한다.

signal noted(text: String)

const ID := "vector"
const BLUE := Color("7cc0ff")
const STATS: Array[String] = ["str", "mag"] ## 마지막 구원으로 오르는 스탯
const FIERY: Array[String] = ["arganess", "dabi"] ## 불로 때리는 보스

var water := 0 ## 모아 둔 물(L)
var kills := 0 ## 거짓 구원자: 다음 근력까지 쓰러뜨린 수
var saved := 0 ## 거짓 구원자로 이번 판에 오른 근력
var victims := 0 ## 연쇄 살해자: 다음 스탯까지 쓰러뜨린 수
var wave_raised := 0 ## 연쇄 살해자로 이번 웨이브에 오른 스탯
var in_fire := false ## 바닥의 불길에 데는 중. Stains가 채운다.

var _p: Player
var _gather := 0.0 ## 물이 모이기 시작한 뒤 지난 시간(초)


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	_p.stats.bluffs = _p.passive("bluff") > 0.0
	if _p.passive("water") <= 0.0: # 흐트러진 동안에는 모이지 않는다.
		return
	water = mini(water, most())
	if water >= most():
		_gather = 0.0
		return
	_gather += delta
	var time := Balance.WATER_TIME_DEEP if _p.passive("deep_water") > 0.0 else Balance.WATER_TIME
	if _gather >= time:
		_gather -= time
		gain(1)


func start_wave() -> void:
	wave_raised = 0
	_gather = 0.0
	water = Balance.WATER_START if _p.techs.passive("water") > 0.0 else 0


func finish_wave() -> void:
	if _p.techs.passive("cash_grab") > 0.0 and not _p.inventory.is_fateless and randf() < _p.techs.passive("cash_grab"):
		_p.inventory.fate_points += 1
		noted.emit("현금 강탈: 운명점 +1")
	_p.inventory.fate_points += int(_p.inventory.effect("wave_fate"))


# --- 물 ---

## 담을 수 있는 물(L)
func most() -> int:
	return clampi(floori(_p.stats.total("mag") / Balance.WATER_MAG), Balance.WATER_LEAST, Balance.WATER_MOST) + int(_p.passive("deep_water"))


func gain(amount: int) -> void:
	if _p.passive("water") > 0.0:
		water = mini(water + amount, most())


## 그 스킬에 물을 쓰고, 늘어나는 피해의 배수를 돌려준다.
func spend(skill: String) -> float:
	var info: Dictionary = Techs.SKILLS[skill]
	if not info.has("water") or _p.techs.passive("water") <= 0.0:
		return 1.0
	var used := mini(water, info.water[0])
	water -= used
	return 1.0 + used * info.water[1]


## 그 SPACE 스킬이 적을 적시는지
func wets(strike: String) -> bool:
	return strike == "water_blade" or _p.passive("water") > 0.0


## 물이 넉넉한지
func is_full_enough() -> bool:
	return water >= Balance.WATER_LINE


# --- 쓰러뜨렸을 때 ---

func on_kill(enemy: Enemy) -> void:
	if enemy.is_thing:
		return
	if enemy.ill("wet") > 0.0:
		gain(1)
	if _p.passive("false_savior") > 0.0:
		_save()
	if _p.passive("serial_killer") > 0.0:
		victims += 1
		if victims >= Balance.VICTIMS:
			victims = 0
			_grow()


## 거짓 구원자
func _save() -> void:
	if randf() < Balance.SAVIOR_CHANCE:
		_p.gain_mp(Balance.SAVIOR_MP)
	kills += 1
	if kills < Balance.SAVIOR_KILLS:
		return
	kills = 0
	if saved < Balance.SAVIOR_MOST:
		saved += 1
		_p.change_stats(_p.stats.raise.bind("str", 1))


## 연쇄 살해자
func _grow() -> void:
	if wave_raised >= Balance.VICTIM_MOST:
		return
	wave_raised += 1
	var stat: String = PlayerStats.ORDER.pick_random()
	_p.change_stats(_p.stats.raise.bind(stat, 1))
	noted.emit("%s +1" % PlayerStats.NAMES[stat])


# --- 붙는 값 ---

## 허세: 그 적을 처음 때렸으면, 방금 굴린 주사위를 한 번 더 굴려 높은 쪽을 쓴 것으로 바꾸는 배수
func bluff(enemy: Enemy) -> float:
	if not _p.stats.bluffs:
		return 1.0
	var ratio := _p.stats.take_bluff()
	if enemy.ills.is_bluffed:
		return 1.0
	enemy.ills.is_bluffed = true
	return ratio


## 받는 피해가 줄어드는 비율. 물이 넉넉하면 몸에 두른 물이 막고, 불에는 더 강하다.
func guard(attacker: Enemy) -> float:
	var total := _p.inventory.effect("start_guard") if _p.wave_time() < Balance.MASK_TIME else 0.0
	if attacker and attacker.ill("wet") > 0.0:
		total += _p.inventory.effect("wet_guard")
	if _p.passive("water_film") > 0.0 and is_full_enough():
		total += Balance.FILM_FIRE if in_fire or attacker and attacker.kind_id in FIERY else _p.passive("water_film")
	return total


## 곧, 구원해 드리겠습니다: 그 적에게만 붙는 추가 피해의 비율
func power_against(enemy: Enemy) -> float:
	return _p.passive("soon_saved") if enemy.ill("wet") > 0.0 and enemy.hp <= enemy.max_hp * Balance.SAVED_LINE else 0.0


## 버클 워커
func speed() -> float:
	return _p.inventory.effect("water_speed") if is_full_enough() else 0.0

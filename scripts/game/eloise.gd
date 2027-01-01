class_name Eloise
extends RefCounted
## 테라기담 2의 엘로이즈 테크로 쌓이는 상태들: 모아 둔 피해, 고요한 시간, 함께 쓰러뜨린 수, 축제 용품.
## 스킬과 연출, 드래고네트와 드레이크는 EloiseSkills가 맡는다.

signal noted(text: String)
signal unlocked ## 미래로 나아갈 열쇠: 모아 둔 피해만큼 모두에게 보호막을 줄 때가 되었다.

const ID := "eloise"
const LIGHT := Color("7078c8")
const SHOTS: Array[String] = ["el_bolt", "el_over"]
const CALLS: Array[String] = ["el_form", "el_again"]
enum Bag { NONE, MAT, CRACKER, FAN, SNOW }
const BAG_NAMES: Array[String] = ["", "꽃잎 돗자리", "여름 폭죽", "단풍 부채", "눈꽃 생성기"]

var pack: Array = [] ## 곁에 있는 드래고네트마다 남은 체력의 비율. 다음 웨이브와 이어 하기에도 남는다.
var drake_left := 0.0
var company := 0 ## 함께 있는 아군의 수. EloiseSkills가 채운다.
var kills := 0 ## 나와 아군이 쓰러뜨린 수
var stored := 0.0 ## 나와 아군이 받은 피해
var bag := Bag.NONE ## 이번 웨이브에 꺼낸 축제 용품

var _waves := 0
var _has_unlocked := false
var _quiet := 0.0
var _heal_wait := 0.0
var _bag_wait := 0.0
var _glow := 0.0
var _p: Player


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	drake_left = maxf(drake_left - delta, 0.0)
	_p.stats.agi_tilt = _tilt()
	if not _has_unlocked and _p.wave_time() >= Balance.EL_KEY_WAIT:
		_has_unlocked = true
		if _p.passive("el_key") > 0.0 and stored > 0.0:
			unlocked.emit()
			stored = 0.0
	_step_quiet(delta)
	if bag == Bag.MAT and _p.inventory.effect("el_bag") > 0.0:
		_bag_wait -= delta
		if _bag_wait <= 0.0:
			_bag_wait += Balance.EL_BAG_EVERY
			_p.heal(_p.stats.max_hp() * Balance.EL_BAG_HEAL)
	elif bag == Bag.SNOW:
		_bag_wait = maxf(_bag_wait - delta, 0.0)


func start_wave() -> void:
	_has_unlocked = false
	_glow = 0.0
	_bag_wait = 0.0
	bag = Bag.NONE
	if _p.inventory.effect("el_bag") > 0.0:
		bag = [Bag.MAT, Bag.CRACKER, Bag.FAN, Bag.SNOW].pick_random()
		noted.emit(BAG_NAMES[bag])


func finish_wave() -> void:
	_p.stats.agi_tilt = 0.0
	if _p.techs.passive("el_deliver") <= 0.0 or _p.inventory.is_fateless:
		return
	_waves += 1
	if _waves >= Balance.EL_DELIVER_EVERY:
		_waves = 0
		_p.inventory.fate_points += 1
		noted.emit("배달의 증표: 운명점 +1")


# --- 나와 아군이 겪는 일 ---

## 나나 아군이 lost만큼 다쳤다.
func on_hurt(lost: float, is_me: bool) -> void:
	if _p.techs.passive("el_key") > 0.0:
		stored += lost * _p.techs.passive("el_key")
	if is_me:
		_quiet = 0.0


## 나나 아군이 적을 쓰러뜨렸다.
func on_kill() -> void:
	if _p.techs.passive("el_days") <= 0.0:
		return
	kills += 1
	if kills % Balance.EL_DAYS_KILLS == 0 and kills <= roundi(Balance.EL_DAYS_MAX / _p.techs.passive("el_days")) * Balance.EL_DAYS_KILLS:
		noted.emit("이대로의 나날들 +%d%%" % roundi(days() * 100.0))


func _step_quiet(delta: float) -> void:
	_quiet += delta
	if _quiet < Balance.EL_QUIET or _p.passive("el_justice") <= 0.0:
		_heal_wait = 0.0
		return
	_heal_wait -= delta
	if _heal_wait <= 0.0:
		_heal_wait += 1.0
		_p.heal(_p.stats.max_hp() * _p.passive("el_justice"))


## 고요한 지 충분히 지나 회복하고 있는지
func is_quiet() -> bool:
	return _quiet >= Balance.EL_QUIET


# --- 스킬을 쓸 때 ---

func is_call(star: Dictionary) -> bool:
	return star.has("summon") or star.get("skill", "") in CALLS


## 스킬의 MP에 곱하는 값. 구속의 끈은 소환하는 스킬에만 붙는다.
func thrift(star: Dictionary) -> float:
	return 1.0 - _p.inventory.effect("el_string") if is_call(star) else 1.0


## 푸른 휘광: 스킬이 나가기 바로 전에, 이번에 쓸 MP만큼 세진다.
func ready(mp: float) -> void:
	_glow = floorf(_p.mp_cost(mp) / 10.0) * _p.inventory.effect("el_glow")


func on_spent(mp: float) -> void:
	if _p.inventory.effect("el_glow") > 0.0 and _p.mp_cost(mp) >= Balance.EL_GLOW_MP:
		_p.mp = minf(_p.mp + Balance.EL_GLOW_BACK, _p.stats.max_mp()) # 마력으로 늘리면 쓴 MP보다 많이 돌아오므로 적힌 만큼만 준다.


func cast_block(skill: String) -> String:
	if skill == "el_form" and pack.size() >= Balance.EL_PACK:
		return "드래고네트가 이미 %d마리입니다" % Balance.EL_PACK
	if skill == "el_again" and pack.size() < Balance.EL_PACK:
		return "드래고네트가 %d마리여야 합니다 (지금 %d)" % [Balance.EL_PACK, pack.size()]
	return ""


# --- 붙는 값 ---

func days() -> float:
	return minf(floorf(kills / float(Balance.EL_DAYS_KILLS)) * _p.passive("el_days"), Balance.EL_DAYS_MAX)


## 가하는 모든 피해가 늘어나는 비율
func power() -> float:
	return days() + Trials.bonus("allied") / 100.0 * mini(company, Balance.EL_ALLIES_MAX)


func key_power() -> float:
	return 1.0 + _glow


func power_against(blow: Dictionary) -> float:
	return _p.inventory.effect("el_wing") if blow.get("magic", false) else 0.0


func speed() -> float:
	return Balance.EL_BAG_SPEED if bag == Bag.FAN and _p.inventory.effect("el_bag") > 0.0 else 0.0


## 늦잠 자는 카나리아: 민첩을 이만큼 다르게 셈한다.
func _tilt() -> float:
	var more := _p.passive("el_canary")
	if more <= 0.0:
		return 0.0
	return Balance.EL_SLEEP_AGI if _p.wave_time() < Balance.EL_SLEEP else more


## 내 공격이 맞았다. dealt는 실제로 준 피해
func on_hit(enemy: Enemy, dealt: float) -> void:
	if dealt <= 0.0 or bag == Bag.NONE or _p.inventory.effect("el_bag") <= 0.0:
		return
	if bag == Bag.CRACKER:
		enemy.ills.add_burn(dealt * Balance.EL_BAG_BURN)
	elif bag == Bag.SNOW and _bag_wait <= 0.0:
		_bag_wait = Balance.EL_BAG_EVERY
		var slow := Balance.EL_BAG_SLOW.y if enemy.is_boss else Balance.EL_BAG_SLOW.x
		enemy.ills.heel_slow = maxf(slow, enemy.ills.heel_slow if enemy.ills.heel > 0.0 else 0.0)
		enemy.ills.heel = maxf(enemy.ills.heel, Balance.EL_BAG_SLOW_TIME)

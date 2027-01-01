class_name Shinwoo
extends RefCounted
## 태독시의 한신우 테크로 쌓이는 상태들: 미지의 검술의 차례, 혼돈, 삼검식의 차례와 버프, 가시덩굴, 신념.
## 스킬과 연출은 ShinwooSkills가 맡는다.

signal noted(text: String)
signal bloomed ## 무한히 피어나는 신념: 되살아났다.
signal released ## 데미지 방출: 맞은 만큼 둘레로 돌려준다.
signal crowned ## 가시관: 아군을 회복할 때가 되었다.
signal dropped ## 스스로 흐트러졌다.
signal shared ## 스스로 그리고 다같이 피어내는 신념: 팀원에게도 나눈다.

const ID := "shinwoo"
const LIGHT := Color("a84a46")
const GOLD := Color("ffd24a") ## 삼검식의 빛
const SWORD := "sw_sword"
const FORMS: Array[String] = ["sw_pierce", "sw_cleave", "sw_rend", "sw_space"] ## 꿰뚫기, 가르기, 찢기, 공간참
const MACE := "sw_mace"
const SPACES: Array[String] = ["sw_pierce", "sw_cleave", "sw_rend", "sw_space", "sw_mace"]
const BLADE := "sw_blade"
const BLADES: Array[String] = ["sw_one", "sw_two", "sw_three"] ## 일검, 이검, 삼검
const STALLS := {"one": 0.14, "two": 0.18, "three": 0.24} ## 삼검식은 닿은 자리에서 무겁게 멈춘다(초).

var step_at := 0 ## 다음에 나갈 초식
var chaos := 0
var near := 0 ## 가까운 적의 수. ShinwooSkills가 채운다.
var company := 0 ## 팀원과 소환된 아군의 수. ShinwooSkills가 채운다.
var swings := 0 ## 유도 미사일
var mace_kills := 0
var mace_gain := 0 ## 철퇴로 오른 근력
var blade_at := 0 ## 다음에 쓸 검. 웨이브가 바뀌어도 이어진다.
var buff := "" ## 마지막에 쓴 검의 버프
var buff_left := 0.0
var burned := 0.0 ## 그 검에 태운 MP나 체력의 비율
var safe_left := 0.0 ## 다치지 않는 동안
var drop_left := 0.0 ## 삼검을 다 휘두를 때까지. 끝나면 흐트러진다.
var thorn_left := 0.0
var hidden_left := 0.0 ## 구멍: 적이 나를 노리지 못하는 동안
var has_bloomed := false ## 이번 10웨이브에 이미 되살아났는지
var together_left := 0.0
var met := {} ## 이번 웨이브에 나를 맞힌 적의 종류
var goal := 0 ## 미지수의 검: 맞혀야 하는 숫자와 지금까지 더한 값
var counted := 0
var clown_wait := 0.0

var _lifted := 0.0 ## 모든 스탯에 잠시 더해 둔 값
var _release_wait := 0.0
var _crown_wait := 0.0
var _p: Player


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	safe_left = maxf(safe_left - delta, 0.0)
	hidden_left = maxf(hidden_left - delta, 0.0)
	together_left = maxf(together_left - delta, 0.0)
	clown_wait = maxf(clown_wait - delta, 0.0)
	_release_wait = maxf(_release_wait - delta, 0.0)
	_crown_wait = maxf(_crown_wait - delta, 0.0)
	if buff_left > 0.0:
		buff_left -= delta
		if buff_left <= 0.0:
			_end_buff()
	if drop_left > 0.0:
		drop_left -= delta
		if drop_left <= 0.0:
			drop_left = 0.0
			_p.faint()
			dropped.emit()
	if thorn_left > 0.0:
		thorn_left -= delta
		if thorn_left <= 0.0:
			thorn_left = 0.0
			_p.faint()
			dropped.emit()
	_lift()


func start_wave() -> void:
	step_at = 0
	chaos = 0
	if _p.techs.passive("sw_chaos") > 0.0:
		chaos = maxi(int(_p.inventory.effect("sw_start")), 1)
	met.clear()
	clown_wait = 0.0


## 10웨이브 묶음이 새로 시작된다.
func start_block() -> void:
	has_bloomed = false


func finish_wave() -> void:
	_end_buff()
	safe_left = 0.0
	drop_left = 0.0
	thorn_left = 0.0
	hidden_left = 0.0
	together_left = 0.0
	_lifted = 0.0 # 잠시 오른 스탯은 Player가 함께 지운다.


# --- 모든 스탯 ---

## 자립 그리고 의지, 스스로 그리고 다같이 피어내는 신념. 웨이브가 끝나면 지워지므로 모자란 만큼만 다시 더한다.
func _lift() -> void:
	var want := Balance.SW_TOGETHER if together_left > 0.0 else 0.0
	var alone := _p.techs.passive("sw_stand")
	if alone > 0.0:
		want += alone if company <= 0 else float(mini(company, Balance.SW_STAND_MAX))
	if is_equal_approx(want, _lifted):
		return
	var more := want - _lifted
	_lifted = want
	_p.change_stats(func():
		for stat in PlayerStats.ORDER:
			_p.stats.add_boost(stat, more))


## 팀원의 신념을 나누어 받을 때도 부른다.
func rise(time: float) -> void:
	together_left = maxf(together_left, time)


func _share() -> void:
	if _p.passive("sw_together") > 0.0:
		rise(Balance.SW_TOGETHER_TIME)
		noted.emit("다같이 피어내는 신념")
		shared.emit()


func on_stagger_end() -> void:
	_share()


# --- 미지의 검술 ---

func is_using() -> bool:
	return _p.techs.strike == SWORD


## 이번에 나갈 SPACE 공격. 혼돈, 4차원, 철퇴는 검술의 일부라서 흐트러져도 듣는다.
func form(strike: String) -> String:
	if strike != SWORD:
		return strike
	if is_opened():
		return "sw_space"
	if near >= Balance.SW_MACE_NEAR and _p.techs.passive("sw_mace") > 0.0:
		return MACE
	if step_at >= 3 and not _can_fold():
		return FORMS[0]
	return FORMS[step_at]


## 한신우ㅡ공간참을 네 번째로 쓸 수 있는지
func _can_fold() -> bool:
	return _p.techs.passive("sw_fourth") > 0.0 and chaos >= Balance.SW_CHAOS_MAX and _p.mp >= Balance.SW_SPACE_MP


## 삼검의 버프로 SPACE가 모두 공간참이 되는 동안
func is_opened() -> bool:
	return buff == BLADES[2] and is_using()


## 휘두르고 난 뒤: 드는 것을 치르고 다음 초식으로 넘어간다.
func after_swing(strike: String) -> void:
	swings += 1
	if is_opened() or strike == MACE:
		return
	var at := FORMS.find(strike)
	if at == 3:
		_p.lose_mp(Balance.SW_SPACE_MP)
	if at == 3 or chaos < Balance.SW_CHAOS_FREE:
		_p.lose_hp(_p.stats.max_hp() * Balance.SW_COSTS[at])
	step_at = (at + 1) % FORMS.size()


## SPACE가 맞았다.
func on_space_hit(hits_boss: bool) -> void:
	add_chaos(2 if hits_boss else 1)
	if is_opened():
		_p.heal(_p.stats.max_hp() * Balance.SW_THREE_HEAL)


func add_chaos(count: int) -> void:
	if _p.techs.passive("sw_chaos") <= 0.0:
		return
	var before := chaos
	chaos = mini(chaos + count, Balance.SW_CHAOS_MAX)
	if before < Balance.SW_CHAOS_MAX and chaos >= Balance.SW_CHAOS_MAX:
		noted.emit("혼돈 %d" % chaos)


func reach(strike: String) -> float:
	return 1.0 + Balance.SW_CHAOS_MORE if strike in SPACES and chaos >= Balance.SW_CHAOS_STRONG else 1.0


func rolls_twice(strike: String) -> bool:
	return strike in SPACES and chaos >= Balance.SW_CHAOS_TWICE


## 철퇴로 셋을 처치할 때마다 근력이 오른다.
func on_mace_kill() -> void:
	if _p.techs.passive("sw_mace") <= 0.0 or mace_gain >= Balance.SW_MACE_GAIN_MAX:
		return
	mace_kills += 1
	if mace_kills >= Balance.SW_MACE_KILLS:
		mace_kills = 0
		mace_gain += 1
		_p.change_stats(_p.stats.raise.bind("str", 1))
		noted.emit("피를 머금은 철퇴: 근력 +1")


# --- 삼검식 ---

func active(star: Dictionary) -> Dictionary:
	if star.get("id", "") != BLADE:
		return star
	var blade := BLADES[blade_at]
	return {"id": blade, "name": Techs.SKILLS[blade].name, "key": star.key, "skill": blade}


## MP나 체력을 태우고, 태운 비율을 돌려준다. 다음 검으로 넘어간다.
func burn(blade: String) -> float:
	blade_at = (BLADES.find(blade) + 1) % BLADES.size()
	if blade == BLADES[2]:
		var before := _p.hp
		safe_left = maxf(safe_left, Balance.SW_THREE_SAFE)
		_p.lose_hp(maxf(_p.hp - 1.0, 0.0))
		if _p.crosses_line(before, _p.hp):
			drop_left = Balance.SW_THREE_SAFE
		return clampf((before - _p.hp) / _p.stats.max_hp(), 0.0, 1.0)
	var had := _p.mp
	_p.lose_mp(_p.mp * 0.5 if blade == BLADES[0] else maxf(_p.mp - 1.0, 0.0))
	return clampf((had - _p.mp) / _p.stats.max_mp(), 0.0, 1.0)


## 검이 떨어졌다. 미지의 검술을 끼고 있을 때만 버프를 얻는다.
func land(blade: String, ratio: float) -> void:
	add_chaos(Balance.SW_BLADE_CHAOS)
	if not is_using():
		return
	buff = blade
	burned = ratio
	buff_left = Balance.SW_BUFF_TIMES[BLADES.find(blade)]


func _end_buff() -> void:
	buff = ""
	buff_left = 0.0
	burned = 0.0


func _has_buff(at: int) -> bool:
	return buff == BLADES[at] and is_using()


## SPACE 스킬 피해가 늘어나는 비율
func space_power() -> float:
	return (burned * Balance.SW_ONE_BUFF if _has_buff(0) else 0.0) + (Balance.SW_CHAOS_MORE if is_using() and chaos >= Balance.SW_CHAOS_STRONG else 0.0)


## SPACE 쿨타임에 곱하는 값
func strike_rest() -> float:
	return 1.0 - burned * Balance.SW_TWO_BUFF if _has_buff(1) else Balance.SW_THREE_REST if _has_buff(2) else 1.0


# --- 붙는 값 ---

## 가하는 모든 피해가 늘어나는 비율
func power() -> float:
	return (burned * Balance.SW_THREE_BUFF if _has_buff(2) else 0.0) + (Balance.SW_THORN_POWER if thorn_left > 0.0 else 0.0) \
			+ (_p.inventory.effect("sw_clown") if clown_wait <= 0.0 else 0.0) + Trials.bonus("sw_faith") / 100.0 * lost()


## 잃은 체력의 비율
func lost() -> float:
	return 1.0 - clampf(_p.hp / _p.stats.max_hp(), 0.0, 1.0)


func power_against(enemy: Enemy, blow: Dictionary) -> float:
	var sum := _p.passive("sw_witness") if enemy.is_boss else 0.0
	if met.has(_kind(enemy)):
		sum += _p.passive("sw_bloom")
	if enemy.is_boss and blow.get("from", "") in BLADES:
		sum += _p.passive("sw_cutall")
	return sum


func guard(attacker: Enemy) -> float:
	if attacker == null:
		return 0.0
	return (_p.passive("sw_bloom") if met.has(_kind(attacker)) else 0.0) + (Balance.SW_WITNESS_GUARD if attacker.is_boss and _p.passive("sw_witness") > 0.0 else 0.0)


static func _kind(enemy: Enemy) -> String:
	return enemy.kind_id if enemy.kind_id != "" else str(enemy.get_script().get_global_name())


# --- 맞을 때 ---

func is_safe() -> bool:
	return safe_left > 0.0


## 한신우ㅡ방어
func blocks() -> bool:
	if randf() >= _p.passive("sw_guard"):
		return false
	noted.emit("방어")
	return true


func on_hurt(attacker: Enemy) -> void:
	if attacker and _p.techs.passive("sw_bloom") > 0.0 and not met.has(_kind(attacker)):
		met[_kind(attacker)] = true
		noted.emit("피어난 신념")
	if _p.inventory.effect("sw_clown") > 0.0:
		clown_wait = Balance.SW_CLOWN_WAIT
	if _p.passive("sw_release") > 0.0 and _release_wait <= 0.0:
		_release_wait = Balance.SW_RELEASE_WAIT
		released.emit()
	if _p.inventory.effect("sw_crown") > 0.0 and _crown_wait <= 0.0:
		_crown_wait = Balance.SW_CROWN_WAIT
		crowned.emit()


## 상처 입은 자의 걸음: 체력이 1 아래로 내려가지 않는다.
func holds() -> bool:
	return thorn_left > 0.0


## 무한히 피어나는 신념
func endure() -> bool:
	var ratio := _p.passive("sw_endless")
	if ratio <= 0.0 or has_bloomed:
		return false
	has_bloomed = true
	_p.hp = maxf(_p.stats.max_hp() * ratio, 1.0)
	safe_left = maxf(safe_left, Balance.SW_ENDLESS_SAFE)
	noted.emit("무한히 피어나는 신념")
	bloomed.emit()
	_share()
	return true


# --- 미지수의 검 ---

func has_number() -> bool:
	return _p.inventory.effect("sw_number") > 0.0


## 1d6을 더한다. 숫자와 꼭 맞으면 true
func count_up() -> bool:
	if goal <= 0:
		_new_goal()
	counted += randi_range(1, 6)
	var is_match := counted == goal
	if counted >= goal:
		_new_goal()
	return is_match


func _new_goal() -> void:
	goal = randi_range(1, 20)
	counted = 0

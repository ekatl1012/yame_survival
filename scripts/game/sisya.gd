class_name Sisya
extends RefCounted
## 테라기담 2의 시샤 테크로 쌓이는 상태들: 악보, 사시단청호, 빨라지는 선율과 광란, 소중한 순간, 책사의 표식, 사냥의 전략.
## 스킬과 연출은 SisyaSkills가 맡는다. 소중한 순간의 조건은 시샤가 아니어도 세어, 다인전에서 같은 팀에게 알린다.

signal noted(text: String)
signal scouted ## 책사가 가장 가까운 적에게 표식을 남길 때가 되었다.

const ID := "sisya"
const LIGHT := Color("7fa8e0")
const CROSS := "sis_cross"
const STATS: Array[String] = ["agi", "pro"]
const MARK_ICON := preload("res://assets/ui/ill_sis_mark.png")

var score := 0 ## 악성되어 가는 악보
var tea := 0 ## 사시단청호
var melody := 0 ## 빨라지는 선율
var frenzy_left := 0.0 ## 선율을 모두 쓴 뒤 준 피해만큼 회복하는 시간
var gone_left := 0.0 ## 진혼곡으로 모습을 감춘 시간
var met: Array[bool] = [false, false, false] ## 소중한 순간의 조건 가운데 내가 채운 것
var won: Array[bool] = [false, false, false] ## 모두가 함께 채워 소중한 순간을 얻은 것

var _p: Player
var _scored_at := -1 ## 악보를 얻은 프레임. 한 번 휘둘러 여럿을 맞혀도 1만 얻는다.
var _tuned := false ## 음색의 기억: 이번 웨이브에 이미 썼다.
var _tune_left := 0.0
var _heal_room := 0.0
var _heal_wait := 0.0
var _quiet := 0.0 ## 흐트러지지 않고 버틴 시간
var _keys := {} ## 이번 웨이브에 쓴 칸
var _bitten := {} ## 보스의 번호 -> 내가 깎은 체력의 비율
var _hunt_wait := 0.0
var _scout_wait := 0.0
var _shell_wait := 0.0


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	frenzy_left = maxf(frenzy_left - delta, 0.0)
	gone_left = maxf(gone_left - delta, 0.0)
	_tune_left = maxf(_tune_left - delta, 0.0)
	_hunt_wait = maxf(_hunt_wait - delta, 0.0)
	_p.stats.agi_more = 0.0 if _p.is_staggered() else melody * Balance.SIS_MELODY_MORE
	_heal_wait -= delta
	if _heal_wait <= 0.0:
		_heal_wait = 1.0
		_heal_room = _p.stats.max_hp() * Balance.SIS_HEAL_CAP
	_step_shell(delta)
	_step_scout(delta)
	_step_dear(delta)


func start_wave() -> void:
	_clear()
	score = int(_p.inventory.effect("sis_pin"))
	if _p.techs.passive("sis_van") > 0.0:
		_p.restore_mp(Balance.SIS_VAN_MP)


func finish_wave() -> void:
	_clear()


func _clear() -> void:
	score = 0
	tea = 0
	melody = 0
	frenzy_left = 0.0
	gone_left = 0.0
	met.fill(false)
	won.fill(false)
	_tuned = false
	_tune_left = 0.0
	_quiet = 0.0
	_keys.clear()
	_bitten.clear()
	_hunt_wait = Balance.SIS_HUNT_EVERY
	_scout_wait = 1.0
	_shell_wait = Balance.SIS_SHELL_EVERY
	_p.stats.agi_more = 0.0


# --- 때리고 쓰는 순간 ---

## SPACE, Q, E, R 스킬을 쓸 때마다 부른다. 누구의 스킬이든 센다.
func on_cast(skill: String, key: String) -> void:
	_keys[key] = true
	if skill in Matthias.HARMLESS or skill == Techs.BASIC or _p.passive("sis_tea") <= 0.0 or tea >= Balance.SIS_TEA_MAX:
		return
	tea += 1
	if tea == Balance.SIS_TEA_MAX:
		noted.emit("사시단청호")


## 음색의 기억: 웨이브마다 처음 쓰는 Q나 R 공격 스킬의 주사위가 가장 높은 눈으로 나온다. 붙으면 true
func tune(skill: String) -> bool:
	_tune_left = 0.0
	if _tuned or _p.passive("sis_tone") <= 0.0 or skill in Matthias.HARMLESS or Techs.key_of(skill) not in ["skill_q", "skill_r"]:
		return false
	_tuned = true
	_tune_left = Balance.SIS_TONE_TIME
	noted.emit("음색의 기억")
	return true


func is_tuned() -> bool:
	return _tune_left > 0.0


## 내 공격이 맞았다. dealt는 실제로 깎은 체력
func on_hit(enemy: Enemy, dealt: float) -> void:
	if dealt <= 0.0:
		return
	if enemy.is_boss:
		var id := enemy.get_instance_id()
		_bitten[id] = _bitten.get(id, 0.0) + dealt / maxf(enemy.max_hp, 1.0)
		if _bitten[id] >= Balance.SIS_DEAR_BITE:
			met[2] = true
	if _p.passive("sis_score") > 0.0 and Engine.get_process_frames() != _scored_at:
		_scored_at = Engine.get_process_frames()
		score = mini(score + 1, Balance.SIS_SCORE_MAX)
	_drink(dealt)


func on_kill() -> void:
	met[2] = true


## 광란과 소중한 순간의 회복. 둘을 합쳐 1초에 최대 체력의 2%까지
func _drink(dealt: float) -> void:
	var ratio := 0.0
	if frenzy_left > 0.0:
		ratio += maxf(_p.passive("sis_accel"), Balance.SIS_FRENZY_HEAL)
	if dear() >= 1:
		ratio += Balance.SIS_DEAR_HEAL
	var amount := minf(dealt * ratio, _heal_room)
	if amount > 0.0:
		_heal_room -= amount
		_p.heal(amount)


## 빨라지는 선율을 얻는다. 얻은 뒤의 선율을 돌려주고, 5 이상이면 모두 써서 광란이 된다. 광란 동안에는 얻지 못해 0이다.
func gain_melody(amount: int) -> int:
	if frenzy_left > 0.0:
		return 0
	melody = mini(melody + amount, Balance.SIS_MELODY_MAX)
	var gained := melody
	if melody >= Balance.SIS_MELODY_SPEND:
		frenzy_left = float(melody)
		melody = 0
		noted.emit("광란 %d초" % gained)
	return gained


# --- 사냥의 전략, 책사, 소라 조개 ---

## 스킬의 MP에 곱하는 값
func thrift() -> float:
	return 1.0 - _p.passive("sis_hunt") if _hunt_wait <= 0.0 else 1.0


## MP를 쓰는 스킬을 썼다.
func on_spent(mp: float) -> void:
	if mp <= 0.0 or _p.techs.passive("sis_hunt") <= 0.0:
		return
	if _hunt_wait <= 0.0:
		_hunt_wait = Balance.SIS_HUNT_EVERY
	if not _p.is_staggered():
		_p.restore_mp(Balance.SIS_HUNT_BACK)


func _step_scout(delta: float) -> void:
	if _p.passive("sis_van") <= 0.0:
		return
	_scout_wait -= delta
	if _scout_wait <= 0.0:
		_scout_wait = 0.5 # 보이는 적이 없으면 잠시 뒤에 다시 찾는다.
		scouted.emit()


func rest_scout() -> void:
	_scout_wait = Balance.SIS_VAN_EVERY


func _step_shell(delta: float) -> void:
	var amount := _p.inventory.effect("sis_shell")
	if amount <= 0.0:
		return
	_shell_wait -= delta
	if _shell_wait <= 0.0:
		_shell_wait += Balance.SIS_SHELL_EVERY
		_p.gain_mp(amount)


# --- 미래를 비추는 빛 ---

func dear() -> int:
	return won.count(true) if _p.passive("sis_light") > 0.0 else 0


func _step_dear(delta: float) -> void:
	_quiet = 0.0 if _p.is_staggered() else _quiet + delta
	if _quiet >= Balance.SIS_DEAR_QUIET:
		met[0] = true
	if not met[1] and not _keys.is_empty():
		met[1] = _slots().all(func(key): return _keys.has(key))
	if _p.techs.passive("sis_light") <= 0.0:
		return
	for i in won.size():
		if met[i] and not won[i] and _p.friends.all(func(friend): return friend.dead or friend.has_flag("dear%d" % i)):
			won[i] = true
			noted.emit("소중한 순간 %d" % won.count(true))


## 스킬을 장착한 칸
func _slots() -> Array[String]:
	var list: Array[String] = []
	if _p.techs.strike != Techs.BASIC:
		list.append("attack")
	for key: String in ["skill_q", "skill_e", "skill_r"]:
		if _p.techs.skill_on(key).has("skill"):
			list.append(key)
	return list


# --- 붙는 값 ---

## 가하는 모든 피해가 늘어나는 비율
func power() -> float:
	return score * _p.passive("sis_score") + (_p.passive("sis_tea") if tea >= Balance.SIS_TEA_MAX else 0.0) + (Balance.SIS_DEAR_POWER if dear() >= 3 else 0.0)


func power_against(enemy: Enemy) -> float:
	var abyss := _p.passive("sis_abyss")
	return (abyss if enemy.is_boss else 0.0) + (Balance.SIS_ABYSS_SEA if abyss > 0.0 and enemy is Seaborn else 0.0)


## appassionato: 십자난무에 곱하는 값
func flair(strike: String) -> float:
	if strike != CROSS or _p.passive("sis_appa") <= 0.0:
		return 1.0
	return 1.0 + minf((_p.stats.total("agi") + _p.stats.total("pro")) * Balance.SIS_APPA, _p.passive("sis_appa"))


func guard(attacker: Enemy) -> float:
	var sum := _p.passive("sis_aegir") if attacker is Seaborn or _p.by_sea else 0.0
	if dear() >= 2:
		sum += Balance.SIS_DEAR_GUARD_BOSS if attacker and attacker.is_boss else Balance.SIS_DEAR_GUARD
	return sum


func speed() -> float:
	var sum := melody * Balance.SIS_MELODY_MORE
	if melody > 0 or frenzy_left > 0.0:
		sum += _p.inventory.effect("sis_boots")
	if _p.wave_time() < Balance.SIS_MAP_TIME:
		sum += _p.inventory.effect("sis_map")
	return sum


## 쌓이는 신경 손상에 곱하는 값
func calm() -> float:
	return Balance.SIS_AEGIR_NERVE if _p.passive("sis_aegir") > 0.0 else 1.0

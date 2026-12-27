class_name Remiel
extends RefCounted
## 도시 유람기 2의 레밀 레미엘 테크로 쌓이는 상태들: 갈증, 작살, 달의 울음, 마지막 슬롯.
## 스킬과 연출은 RemielSkills가 맡는다.

signal noted(text: String)

const ID := "remiel"
const STATS: Array[String] = ["str", "vit", "agi"]
const BLOOD := Color("e01c34")
const HOOK_ICON := preload("res://assets/ui/ill_hook.png")
const CRUMBLE_ICON := preload("res://assets/ui/ill_crumble.png")
const AGILE: Array[String] = ["remi_cut", "remi_flash", "remi_blood", "remi_family"] ## 마지막 슬롯이 될 수 있는 민첩 스킬
const NOBLE: Array[String] = ["remi_flash", "remi_blood", "remi_family"] ## 고귀한 여신이 세게 하는 스킬
const KEYS := {"skill_q": "Q", "skill_e": "E", "skill_r": "R"}

var hooked: Enemy ## 작살이 박힌 적
var is_fighting := false ## 싸울 적이 남아 있는지. RemielSkills가 채운다.
var cast_keys: Array[String] = [] ## 최강: 지금까지 한 번씩 쓴 칸
var has_slot := false ## 다음 민첩 스킬이 마지막 슬롯이다.
var steady_left := 0.0 ## 마지막 슬롯을 쓰는 동안 흐트러지지 않는다.
var gift := 0.0 ## 고귀한 여신: 이번 스킬의 주사위에 더하는 값

var _p: Player
var _dry := 0.0 ## 출혈 중인 적을 때리지 못한 시간
var _hook_frame := -1
var _moon_wait := 0.0
var _kill_wait := 0.0
var _sip_left := 0.0
var _met := {} ## 이번 웨이브에 스킬로 때린 적


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	steady_left = maxf(steady_left - delta, 0.0)
	_moon_wait = maxf(_moon_wait - delta, 0.0)
	_kill_wait = maxf(_kill_wait - delta, 0.0)
	if hooked != null and (not is_instance_valid(hooked) or hooked.gone or hooked.is_queued_for_deletion() or hooked.hp <= 0.0):
		hooked = null
	if is_fighting and _p.passive("remi_thirst") > 0.0:
		_dry += delta


func start_wave() -> void:
	hooked = null
	_met.clear()
	_dry = 0.0
	_moon_wait = 0.0
	steady_left = 0.0


func finish_wave() -> void:
	hooked = null
	is_fighting = false
	_dry = 0.0


# --- 갈증 ---

func thirst_time() -> float:
	return Balance.REMI_THIRST_TIME + _p.inventory.effect("remi_candy")


func is_thirsty() -> bool:
	return _p.passive("remi_thirst") > 0.0 and _dry >= thirst_time()


## 갈증이 생길 때까지 남은 시간
func thirst_left() -> float:
	return maxf(thirst_time() - _dry, 0.0)


# --- 붙는 값 ---

## 레미엘의 스킬 피해에 곱하는 값. owner는 스킬의 주인들(+로 이음)
func skill_power(owner: String) -> float:
	return 1.0 - Balance.REMI_THIRST_WEAK if is_thirsty() and ID in owner.split("+") else 1.0


## 시 협회: 나보다 느린 적에게 더 준다.
func power_against(enemy: Enemy) -> float:
	return _p.passive("remi_shi") if _p.passive("remi_shi") > 0.0 and not enemy.is_thing and enemy.speed * enemy.pace() < _p.move_speed() else 0.0


## 시 협회: 웨이브마다 그 적을 처음 때리는 스킬에 더하는 피해
func first_blow(enemy: Enemy) -> float:
	if _p.passive("remi_shi") <= 0.0 or _met.has(enemy.get_instance_id()):
		return 0.0
	_met[enemy.get_instance_id()] = true
	return Balance.REMI_FIRST_BLOW


# --- 스킬이 맞을 때 ---

## 공격이나 스킬을 한 번 쓸 때마다 부른다.
func ready_sip() -> void:
	_sip_left = _p.stats.max_hp() * Balance.REMI_SIP_CAP


## dealt는 실제로 깎은 체력. was_bleeding은 때리기 전에 출혈 중이었는지
func on_hit(enemy: Enemy, dealt: float, owner: String, from: String, was_bleeding: bool) -> void:
	if was_bleeding:
		_dry = 0.0
		if ID in owner.split("+") and _p.passive("remi_thirst") > 0.0 and _p.boss_wet_left <= 0.0:
			var sip := minf(dealt * Balance.REMI_SIP, _sip_left)
			if sip > 0.0:
				_sip_left -= sip
				_p.heal(sip)
	if from in Techs.SKILLS:
		hook(enemy)
	var veil := _p.inventory.effect("remi_veil", owner)
	if veil > 0.0 and dealt > 0.0:
		_p.raise_shield(minf(_p.shield + dealt * veil, _p.stats.max_hp() * Balance.REMI_VEIL_CAP), Balance.REMI_VEIL_TIME)


## 작살은 한 번에 하나. 같은 스킬에 함께 맞은 적 가운데 최대 체력이 가장 많은 적에게 박힌다.
func hook(enemy: Enemy) -> void:
	if _p.passive("remi_harpoon") <= 0.0 or enemy.is_thing or enemy.hp <= 0.0:
		return
	var frame := Engine.get_process_frames()
	if is_instance_valid(hooked) and (frame != _hook_frame or enemy.max_hp <= hooked.max_hp):
		return
	hooked = enemy
	_hook_frame = frame


## 혈귀: 출혈 중이던 적을 쓰러뜨렸다.
func on_kill(enemy: Enemy) -> void:
	if enemy == hooked:
		hooked = null
	if _p.passive("blood_kin") > 0.0 and enemy.ill("bleed") > 0.0 and _kill_wait <= 0.0:
		_kill_wait = 1.0
		_p.heal(_p.stats.max_hp() * _p.passive("blood_kin"))


# --- 스킬을 쓸 때 ---

## Q, E, R 스킬을 쓰기 직전. 이 스킬에 더 드는 MP를 돌려준다.
func on_cast(skill: String, key: String, cost: float) -> float:
	gift = 0.0
	if _p.passive("remi_moon") > 0.0 and _moon_wait <= 0.0:
		_moon_wait = Balance.REMI_MOON_REST
		_p.raise_shield(_p.stats.max_hp() * Balance.REMI_MOON_SHIELD, Balance.REMI_MOON_TIME)
		_p.restore_mp(Balance.REMI_MOON_MP)
	var more := 0.0
	if skill in NOBLE and _p.passive("remi_goddess") > 0.0 and _p.mp - _p.mp_cost(cost) > _p.stats.max_mp() * 0.5:
		gift = Balance.REMI_NOBLE_POWER
		more = Balance.REMI_NOBLE_MP
	return more


## Q, E, R 스킬을 쓴 뒤. 셋을 한 번씩 모두 쓰면 다음 민첩 스킬이 마지막 슬롯이 된다.
func after_cast(key: String) -> void:
	gift = 0.0
	if _p.passive("remi_best") <= 0.0 or has_slot or not KEYS.has(key) or key in cast_keys:
		return
	cast_keys.append(key)
	if cast_keys.size() >= KEYS.size():
		cast_keys.clear()
		has_slot = true
		noted.emit("마지막 슬롯")


## 이번 민첩 스킬에서 민첩을 몇 배로 칠지
func take_slot(skill: String) -> float:
	if not has_slot or skill not in AGILE or _p.passive("remi_best") <= 0.0:
		return 1.0
	has_slot = false
	steady_left = Balance.REMI_STEADY_TIME
	return Balance.REMI_SLOT


func slot_text() -> String:
	if has_slot:
		return "마지막 슬롯"
	return " ".join(KEYS.keys().map(func(key): return KEYS[key] if key in cast_keys else "·"))

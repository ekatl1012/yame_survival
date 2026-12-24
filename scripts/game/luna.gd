class_name Luna
extends RefCounted
## 용살기담의 루나 테크와 아이템으로 이어지는 상태들: 봉인 해제, 거울 파편, 굳건한 신앙으로 버티기, 맞았을 때의 장신구.
## 적을 때리는 일은 LunaSkills가 한다.

signal noted(text: String)
signal shattered ## 거울 파편이 모두 모였다.
signal locked(enemy: Enemy) ## 누군가의 봉인 자물쇠가 때린 적을 막는다.
signal puppeted(enemy: Enemy) ## 꼭두각시 인형이 때린 적을 부린다.

const ID := "luna"
const WHITE := Color("fff6dc")
const GRAY := Color("c2c2cc")
const SILVER := Color("dce4f0")

var unsealed_left := 0.0 ## 봉인 해제가 끝날 때까지 남은 시간(초)
var mirrors := 0 ## 거울 파편
var is_holding := false ## 굳건한 신앙으로 버티는 중. 체력 대신 MP가 줄어든다.

var _p: Player
var _mirror_wait := 0.0
var _lock_wait := 0.0
var _puppet_wait := 0.0


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	unsealed_left = maxf(unsealed_left - delta, 0.0)
	_mirror_wait = maxf(_mirror_wait - delta, 0.0)
	_lock_wait = maxf(_lock_wait - delta, 0.0)
	_puppet_wait = maxf(_puppet_wait - delta, 0.0)
	if _p.hero.costume == ID and _p.is_revealed != is_unsealed(): # 풀려 있는 동안에만 자물쇠 없는 모습이다.
		_p.is_revealed = is_unsealed()
	check()
	if is_holding and _p.mp <= 0.0: # 맞지 않고 MP를 다 썼다.
		_p.take_sure_damage(0.0)


func finish_wave() -> void:
	if is_holding:
		_p.hp = maxf(_p.hp, _p.stats.max_hp() * Balance.FAITH_LINE)
		_stand_up()


# --- 봉인 해제 ---

func is_unsealed() -> bool:
	return unsealed_left > 0.0


func unseal() -> void:
	unsealed_left = Balance.UNSEAL_TIME


## 봉인 해제를 놓은 칸은 풀려 있는 동안 혼돈 구현이 된다.
func active(star: Dictionary) -> Dictionary:
	return _p.techs.star("luna_chaos") if star.get("id", "") == "luna_unseal" and is_unsealed() and _p.techs.has("luna_chaos") else star


## 신성은 풀려 있는 동안 회색이다.
func sheet(name: String) -> String:
	return name + "_free" if is_unsealed() and Effects.SHEETS.has(name + "_free") else name


func color() -> Color:
	return GRAY if is_unsealed() else WHITE


# --- 맞았을 때 ---

## 체력이나 MP를 잃을 때마다 부른다.
func on_hurt(attacker: Enemy) -> void:
	if _p.dead:
		return
	if _p.passive("luna_mirror") > 0.0 and _mirror_wait <= 0.0:
		_mirror_wait = Balance.MIRROR_WAIT
		mirrors += 1
		if mirrors >= Balance.MIRRORS:
			mirrors = 0
			shattered.emit()
	if attacker == null:
		return
	if _p.inventory.effect("attack_lock") > 0.0 and _lock_wait <= 0.0:
		_lock_wait = Balance.LOCK_WAIT
		locked.emit(attacker)
	if _p.inventory.effect("puppet") > 0.0 and _puppet_wait <= 0.0:
		_puppet_wait = Balance.PUPPET_WAIT
		puppeted.emit(attacker)


## 나약한 육체: 신성을 쓸 때마다 가끔 체력을 잃는다. 이것으로는 쓰러지지도 흐트러지지도 않는다.
func strain() -> void:
	if _p.passive("frail_body") > 0.0 and randf() < Balance.FRAIL_CHANCE:
		noted.emit("나약한 육체")
		_p.lose_hp(_p.stats.max_hp() * Balance.FRAIL_COST)


# --- 굳건한 신앙 ---

## 흐트러져도 봉인되지 않는다.
func can_hold() -> bool:
	return not is_holding and _p.mp > 0.0 and _p.techs.passive("luna_faith") > 0.0


func hold() -> void:
	is_holding = true
	noted.emit("굳건한 신앙")


## 체력을 충분히 되찾았으면 버티기를 끝낸다.
func check() -> void:
	if is_holding and _p.hp >= _p.stats.max_hp() * Balance.FAITH_LINE - 0.001:
		_stand_up()


func _stand_up() -> void:
	is_holding = false
	if not _p.is_staggered():
		_p.end_stagger()


# --- 붙는 값 ---

## 교단: MP가 넉넉하면 덜 다친다.
func guard() -> float:
	return _p.passive("cult") if _p.mp >= _p.stats.max_mp() * Balance.CULT_LINE else 0.0


func power_against(enemy: Enemy) -> float:
	return _p.passive("dragon_tale") if enemy.is_boss else 0.0


## 루나의 스킬 피해에 곱하는 값
func skill_power(owner: String) -> float:
	return 1.0 + Balance.UNSEAL_POWER if is_unsealed() and ID in owner.split("+") else 1.0


func sight() -> float:
	return 1.0 + _p.passive("luna_sight")


## 벗은 안대: 메두사의 눈과 마안이 닿는 거리의 배수
func gaze_reach() -> float:
	return 1.0 + _p.passive("luna_gaze_reach")

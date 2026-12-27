class_name Rei
extends RefCounted
## 나히아의 키리사키 레이 테크로 쌓이는 상태들: 투시, 약점 식별, 약자 멸시. 그리고 보스 레이가 나에게 건 것들.
## 적을 때리는 일은 ReiSkills가 한다.

const ID := "rei"
const STATS: Array[String] = ["str", "mag"]
const CUTS: Array[String] = ["make", "control", "boost", "core"] ## 개성 절단의 네 효과
const CUT_NAMES := {"make": "생성 절단", "control": "제어 절단", "boost": "강화 절단", "core": "핵심 절단"}
const CUT_ICONS := {
	"make": preload("res://assets/ui/cut_make.png"),
	"control": preload("res://assets/ui/cut_control.png"),
	"boost": preload("res://assets/ui/cut_boost.png"),
	"core": preload("res://assets/ui/cut_core.png"),
}
const PINK := Color("e83c8c")

## 보스 레이가 건 것
var exposed_left := 0.0 ## 약점 식별: 육체 절단에 더 아프게 맞는다.
var exposed_hits := 0 ## 시련에서는 레이를 이만큼 때려야 풀린다.
var blocked_left := 0.0 ## 기능 차단
var cut := "" ## 개성 절단으로 잘린 것
var cut_left := 0.0
var cut_key := "" ## 생성 절단으로 잠긴 칸. attack이면 SPACE

var sore_left := 0.0 ## 불의의 시련의 보상: 피해를 받은 뒤 더 아프게 때리는 시간

var _p: Player
var _sip_left := 0.0 ## 이번 공격으로 약자 멸시가 더 회복할 수 있는 양


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	if exposed_hits <= 0:
		exposed_left = maxf(exposed_left - delta, 0.0)
	blocked_left = maxf(blocked_left - delta, 0.0)
	cut_left = maxf(cut_left - delta, 0.0)
	sore_left = maxf(sore_left - delta, 0.0)


func clear() -> void:
	exposed_left = 0.0
	exposed_hits = 0
	blocked_left = 0.0
	cut_left = 0.0


# --- 붙는 값 ---

## 내 체력이 절반 이상인지
func is_haughty() -> bool:
	return _p.hp >= _p.stats.max_hp() * Balance.SCORN_LINE


func guard(attacker: Enemy) -> float:
	var ratio := 0.0
	if attacker and attacker.ill("watched") > 0.0 and _p.passive("watching") > 0.0:
		ratio += _p.passive("watching") + _p.inventory.effect("watch_guard")
	if is_haughty():
		ratio += _p.passive("cold_hand") + _p.inventory.effect("scorn_guard")
	return ratio


func power() -> float:
	return (_p.passive("scorn") + Trials.bonus("haughty") / 100.0 if is_haughty() else 0.0) + (Trials.bonus("grudge_hit") / 100.0 if sore_left > 0.0 else 0.0)


## 적의 공격에 다쳤다. 스스로 잃은 체력과 지속 피해는 여기에 오지 않는다.
func on_hurt(attacker: Enemy) -> void:
	if attacker:
		sore_left = Balance.GRUDGE_HIT_TIME


func power_against(enemy: Enemy) -> float:
	var ratio := _p.passive("weak_spot") if enemy.ill("exposed") > 0.0 else 0.0
	return ratio + (Balance.SCORN_WEAK if _is_beneath(enemy) and _p.passive("scorn") > 0.0 else 0.0)


## 보스가 건 것 때문에 줄어든 피해의 배수
func hindered() -> float:
	return 1.0 - Balance.REI_BLOCK_WEAK if blocked_left > 0.0 else 1.0


func speed() -> float:
	return _p.inventory.effect("scorn_speed") if is_haughty() else 0.0


## 보스가 건 것 때문에 느려진 이동속도의 배수
func drag() -> float:
	return (1.0 - Balance.REI_BLOCK_SLOW if blocked_left > 0.0 else 1.0) * (1.0 - Balance.CUT_SLOW if is_cut("make") else 1.0)


## 얕볼 상대인지: 보스가 아니거나 체력이 절반 아래
func _is_beneath(enemy: Enemy) -> bool:
	return not enemy.is_boss or enemy.hp <= enemy.max_hp * Balance.SCORN_LINE


# --- 투시, 약점 식별, 약자 멸시 ---

## 공격 한 번을 시작할 때마다 부른다. 약자 멸시의 회복 한도가 새로 정해진다.
func ready_sip() -> void:
	var cap := (Balance.SCORN_CAP_MORE if _p.passive("look_down") > 0.0 else Balance.SCORN_CAP) + _p.inventory.effect("scorn_cap")
	_sip_left = _p.stats.max_hp() * cap


## 이 적을 때리면 체력을 빼앗는지. 맞기 전의 체력으로 정한다.
func sips(enemy: Enemy) -> bool:
	return _p.passive("scorn") > 0.0 and is_haughty() and _is_beneath(enemy)


func sip(dealt: float) -> void:
	var amount := minf(dealt * Balance.SCORN_LEECH, _sip_left)
	_sip_left -= amount
	_p.heal(amount)


## 내 공격에 맞고 살아남은 적에게 남긴다.
func mark(enemy: Enemy, is_strike: bool) -> void:
	if enemy.is_thing:
		return
	if _p.passive("watching") > 0.0:
		var time := Balance.REI_WATCH_DEEP if _p.passive("deep_watch") > 0.0 else Balance.REI_WATCH_TIME
		enemy.ills.watched = maxf(enemy.ills.watched, time + _p.inventory.effect("watch_time"))
	if is_strike and _p.passive("weak_spot") > 0.0:
		enemy.ills.exposed = Balance.EXPOSE_TIME


## 급소: 쌍검술의 두 번째 베기에 곱하는 값
func second_cut(enemy: Enemy) -> float:
	return Balance.VITAL_SPOT if _p.passive("vital_spot") > 0.0 and enemy.ill("exposed") > 0.0 else 1.0


## 개성 절단의 지속 시간. 마력으로 늘어난다.
func cut_time() -> float:
	return clampf(_p.stats.total("mag") / Balance.CUT_STEP, Balance.CUT_MIN, Balance.CUT_MAX) + _p.inventory.effect("cut_time")


# --- 보스 레이가 거는 것 ---

func is_cut(kind: String) -> bool:
	return cut_left > 0.0 and cut == kind


## 개성 절단에 맞았다. 잠글 스킬이 하나뿐이면 잠그는 대신 다친다.
func suffer(kind: String) -> void:
	if _p.passive("undefined") > 0.0:
		return
	cut = kind
	cut_left = Balance.CUT_BOSS_TIME[kind]
	cut_key = ""
	if kind != "make":
		return
	var keys: Array[String] = []
	if _p.techs.strike != Techs.BASIC:
		keys.append("attack")
	for key: String in ["skill_q", "skill_e", "skill_r"]:
		if not _p.techs.skill_on(key).is_empty():
			keys.append(key)
	if keys.size() >= 2:
		cut_key = keys.pick_random()
	else:
		_p.take_sure_damage(_p.beside_blow(_p.stats.max_hp() * Balance.CUT_BOSS_HURT))


## 그 칸이 개성 절단으로 잠겼는지
func locks(key: String) -> bool:
	return is_cut("core") or is_cut("make") and key == cut_key


func expose(time: float, hits := 0) -> void:
	if _p.passive("undefined") <= 0.0:
		exposed_left = time
		exposed_hits = hits


## 시련: 레이를 때릴 때마다 드러난 약점이 가려진다.
func on_struck_back() -> void:
	if exposed_hits > 0:
		exposed_hits -= 1
		if exposed_hits == 0:
			exposed_left = 0.0


func block(time: float) -> void:
	if _p.passive("undefined") <= 0.0:
		blocked_left = time

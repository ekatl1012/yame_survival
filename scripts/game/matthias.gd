class_name Matthias
extends RefCounted
## 도시 유람기 2의 마티아스 테크로 플레이어에게 쌓이는 상태들: 마검의 봉인, 꽂힌 검, 원한 갚기, 치기 어림.
## 적을 때리는 일은 MatthiasSkills가 한다.

signal noted(text: String)
signal avenged(attacker: Enemy) ## 원한 갚기: 맞아서 반격한다.

const ID := "matthias"
const PETERPAN := "matthias_peterpan" ## 업적으로 얻는 다른 모습
const UNWRAPS: Array[String] = ["mat_unwrap1", "mat_unwrap2", "mat_unwrap3"] ## 저절로 나가는 스킬. 별과 스킬의 이름이 같다.
## 피해를 주지 않아 봉인을 풀지 않는 스킬
const HARMLESS: Array[String] = ["guard", "harden_up", "solid", "sharpen", "aid", "smoke", "holy_form", "kynee", "ric_kynee", "syzygy", "bookmark", "whisper", "taesan", "seolui_cqc", "seong_cqc", "shade",
	"jin_small", "jin_giant", "jin_true", "yeh_judge_time", "yeh_slay_time", "sila_135", "sila_geom", "mab_parry", "warm_wool", "luna_medusa", "luna_unseal", "sie_guard", "sie_heal", "srn_requiem"]

var seal := -1 ## 마검의 봉인. 유적 속 검의 봉인을 열지 않았으면 -1
var opened: Array[String] = [] ## 이번 웨이브에 이미 나간 저절로 나가는 스킬
var waiting: Array[String] = [] ## 곧 차례로 나갈 스킬
var gap_left := 0.0 ## 다음 스킬이 저절로 나갈 때까지(초)
var is_young := false ## 치기 어림이 이번 웨이브 동안 붙어 있는지
var payback_wait := 0.0 ## 원한 갚기가 다시 준비될 때까지(초)
var sword_left := 0.0 ## 던진 검이 꽂혀 있는 시간(초)
var sword_at := Vector2.ZERO

var _p: Player
var _has_staggered := false


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	gap_left = maxf(gap_left - delta, 0.0)
	payback_wait = maxf(payback_wait - delta, 0.0)
	sword_left = maxf(sword_left - delta, 0.0)
	_p.hero.set_sword(4 if sword_left > 0.0 else stage_of(seal))


## 봉인이 left만큼 남았을 때 풀린 단계: 0(봉인)부터 3(레바테인). 검을 열지 않았으면(-1) 0
static func stage_of(left: int) -> int:
	return 0 if left < 0 else Balance.MAT_SEAL_LINES.filter(func(line): return left <= line).size()


func on_open(star: Dictionary) -> void:
	if star.get("passive", {}).has("mat_seal"):
		_wrap()


func start_wave() -> void:
	_has_staggered = false
	payback_wait = 0.0
	_wrap()


func finish_wave() -> void:
	_wrap()


## 검을 다시 싸맨다.
func _wrap() -> void:
	seal = (Balance.MAT_SEAL_OPEN if _p.inventory.effect("mat_open") > 0.0 else Balance.MAT_SEAL) if _p.techs.passive("mat_seal") > 0.0 else -1
	opened.clear()
	waiting.clear()
	gap_left = 0.0
	sword_left = 0.0
	is_young = false


# --- 봉인 ---

## SPACE, Q, E, R 스킬을 쓸 때마다 부른다. 누구의 스킬이든 센다.
func on_cast(skill: String) -> void:
	if seal > 0 and skill not in HARMLESS:
		seal -= 1


## 내 공격이 맞았을 때. 봉인이 풀린 만큼 아직 나가지 않은 스킬이 차례를 기다린다.
func on_hit(from: String) -> void:
	if seal < 0 or from in UNWRAPS or _p.is_staggered():
		return
	for i in UNWRAPS.size():
		var skill := UNWRAPS[i]
		if seal <= Balance.MAT_SEAL_LINES[i] and _p.techs.has(skill) and skill not in opened and skill not in waiting:
			waiting.append(skill)


## 원한 스탬핑과 불스아이군!!!은 한 칸을 함께 쓴다. 봉인이 0이면 불스아이군!!!이 나간다.
func active(star: Dictionary) -> Dictionary:
	if star.get("id", "") not in ["mat_stamp", "mat_bullseye"]:
		return star
	if seal == 0 and _p.techs.has("mat_bullseye"):
		return _p.techs.star("mat_bullseye")
	return _p.techs.star("mat_stamp") if _p.techs.has("mat_stamp") else star


## 지금 그 스킬을 쓸 수 없는 까닭. 쓸 수 있으면 빈 문자열.
func cast_block(skill: String) -> String:
	return "봉인이 0이어야 합니다 (지금 %d)" % seal if skill == "mat_bullseye" and seal != 0 else ""


# --- 맞을 때와 흐트러질 때 ---

## 적에게 맞았다. 바닥에서 조금씩 들어오는 피해에는 반격하지 않는다.
func on_attacked(attacker: Enemy) -> void:
	if attacker and not _p.is_seeping and payback_wait <= 0.0 and _p.passive("mat_payback") > 0.0:
		avenged.emit(attacker)


## 흐트러지는 순간. 큰형님으로 바로 벗어나면 true
func on_stagger() -> bool:
	if not _has_staggered and _p.techs.has("mat_youth"):
		is_young = true
		if seal > 0:
			seal = 0
		noted.emit("치기 어림")
	_has_staggered = true
	return _p.techs.has("mat_bro")


# --- 붙는 값 ---

func guard() -> float:
	return Balance.MAT_YOUTH_GUARD if is_young else 0.0


func power() -> float:
	return 0.0 if _p.is_staggered() else opened.size() * Balance.MAT_UNWRAP_POWER


## 모든 공격이 피해의 이만큼 화상을 남긴다. 별과 아이템을 더한다.
func burn_ratio() -> float:
	return _p.inventory.effect("mat_burn") + (Balance.MAT_UNWRAP_BURN if "mat_unwrap3" in opened and not _p.is_staggered() else 0.0)

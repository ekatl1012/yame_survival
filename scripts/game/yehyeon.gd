class_name Yehyeon
extends RefCounted
## 태독시의 이예현 테크로 쌓이는 상태들: 심판의 시간, 도살의 시간, 강림, 그리고 아이템이 붙이는 것들.
## 같은 키의 심판과 도살을 모두 열면 하나로 합쳐진다. 스킬과 연출은 YehyeonSkills가 맡는다.

signal noted(text: String)
signal faded ## 강림이 끝났다.

const ID := "yehyeon"
const JUDGE := "yehyeon_judge" ## 스킨 [ 광기의 심판자 ]
## 합쳐진 스킬 -> 모두 열어야 하는 두 별
const MERGED := {
	"yeh_myeol": ["yeh_flame", "yeh_rampage"],
	"yeh_sal": ["yeh_verdict", "yeh_butcher"],
	"yeh_advent": ["yeh_judge_time", "yeh_slay_time"],
}

var judge_left := 0.0 ## 심판의 시간
var slay_left := 0.0 ## 도살의 시간
var advent_left := 0.0 ## 강림
var jacket_left := 0.0 ## 붉은 안감의 검은 재킷
var feather_used := false ## 대천사의 깃털: 이번 웨이브에 이미 보호막을 얻었다.

var _p: Player


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	judge_left = maxf(judge_left - delta, 0.0)
	slay_left = maxf(slay_left - delta, 0.0)
	jacket_left = maxf(jacket_left - delta, 0.0)
	if advent_left > 0.0:
		advent_left = maxf(advent_left - delta, 0.0)
		_p.start_cooldown("yeh_advent") # 쿨타임은 강림이 끝난 때부터 센다.
		if advent_left <= 0.0:
			faded.emit()
	_p.hero.set_slaying(slay_left > 0.0 or advent_left > 0.0)


func start_wave() -> void:
	feather_used = false


func finish_wave() -> void:
	judge_left = 0.0
	slay_left = 0.0
	jacket_left = 0.0
	if advent_left > 0.0:
		advent_left = 0.0
		faded.emit()


## 지금 가장 오래 남은 버프의 시간(초)
func time_left() -> float:
	return maxf(advent_left, maxf(judge_left, slay_left))


# --- 합쳐진 스킬 ---

## 같은 키의 두 스킬을 모두 열었으면 합쳐진 스킬로 바뀐다.
func active(star: Dictionary) -> Dictionary:
	for skill: String in MERGED:
		if star.get("id", "") in MERGED[skill] and MERGED[skill].all(_p.techs.has):
			return {"id": skill, "name": Techs.SKILLS[skill].name, "key": star.key, "skill": skill}
	return star


## 지금 그 스킬을 쓸 수 없는 까닭. 쓸 수 있으면 빈 문자열.
func cast_block(skill: String) -> String:
	return "이미 강림해 있습니다" if skill == "yeh_advent" and advent_left > 0.0 else ""


# --- 붙는 값 ---

## 가하는 모든 피해가 늘어나는 비율. 흐트러지면 강림만 남는다.
func power() -> float:
	var ratio := Balance.YEH_ADVENT_POWER if advent_left > 0.0 else 0.0
	if jacket_left > 0.0:
		ratio += _p.inventory.effect("red_lining")
	if _p.is_low():
		ratio += _p.passive("mad_heart") + _p.inventory.effect("low_power")
	if _p.is_staggered():
		return ratio
	return ratio + (Balance.YEH_JUDGE_POWER if judge_left > 0.0 else 0.0) + (Balance.YEH_SLAY_POWER if slay_left > 0.0 else 0.0)


## 받는 피해가 줄어드는 비율. 도살의 시간에는 오히려 늘어난다.
func guard() -> float:
	var ratio := Balance.YEH_ADVENT_GUARD if advent_left > 0.0 else 0.0
	if not _p.is_low():
		ratio += _p.passive("just_heart")
	if _p.is_staggered():
		return ratio
	return ratio + (Balance.YEH_JUDGE_GUARD if judge_left > 0.0 else 0.0) + (Balance.YEH_SLAY_GUARD if slay_left > 0.0 else 0.0)


## 그 적에게만 붙는 추가 피해의 비율
func power_against(enemy: Enemy) -> float:
	return _p.passive("calamity_hunter") + Trials.bonus("boss_power") / 100.0 if enemy.is_boss else 0.0


# --- 아이템 ---

## 체력이 절반 아래로 내려가는 순간에 부른다.
func on_low() -> void:
	if feather_used or _p.inventory.effect("feather_shield") <= 0.0 or not _p.techs.has("archangel"):
		return
	feather_used = true
	_p.raise_shield(_p.stats.max_hp() * Balance.FEATHER_SHIELD, Balance.FEATHER_TIME)
	noted.emit("대천사의 깃털")


func on_stagger_end() -> void:
	if _p.inventory.effect("red_lining") > 0.0:
		jacket_left = Balance.JACKET_TIME

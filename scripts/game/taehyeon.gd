class_name Taehyeon
extends RefCounted
## 나히아의 이태현 테크로 쌓이는 상태들: 흡혈귀, 능력 흡수, 이상을 쫓는, 꺾이지 않는 마음, 찐돈 흉내, 그리고 혈마법에 쓰는 체력.
## 적을 때리는 일은 TaehyeonSkills가 한다.

signal noted(text: String)
signal veiled ## 장막이 끝나거나 깨졌다.
signal charged ## 찐돈 흉내의 마지막 돌진

const ID := "taehyeon"
const HELL := "taehyeon_hell" ## [ 영원불멸의 지옥도(진) ]
const HELL_WAVE := 30 ## 이 웨이브를 넘기면 [ 영원불멸의 지옥도(진) ]의 모습이 피폐해진다.
const FORMS: Array[String] = ["blood_lance", "blood_lance", "blood_sweep"] ## 찌르기, 찌르기, 휩쓸기

var form := 0 ## 다음에 나갈 혈창의 동작
var borrowed := "" ## 능력 흡수로 빌린 힘: small, big, boss
var borrowed_left := 0.0
var bite_kills := 0 ## 흡혈로 쓰러뜨린 수
var bite_stat := 0 ## 능력치 흡수로 오른 근력
var unbroken_left := 0.0 ## 꺾이지 않는 마음의 보호막이 남은 시간
var don_left := 0.0 ## 찐돈 흉내가 남은 시간
var veil_left := 0.0 ## 장막이 남은 시간
var feather_wait := 0.0 ## 이카로스의 날개를 다시 쓸 때까지

var _p: Player
var _can_rise := true ## 꺾이지 않는 마음을 이번 웨이브에 아직 쓰지 않았다.
var _drink_left := 0.0 ## 이번 공격으로 흡혈귀가 더 회복할 수 있는 양
var _flow := 0.0 ## 흐르는 피로 더 되찾을 체력
var _flow_left := 0.0


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	_p.hero.set_worn(Ember.wave > HELL_WAVE)
	borrowed_left = maxf(borrowed_left - delta, 0.0)
	feather_wait = maxf(feather_wait - delta, 0.0)
	if _flow_left > 0.0:
		var part := _flow * minf(delta / _flow_left, 1.0)
		_flow -= part
		_flow_left -= delta
		_p.heal(part)
	if unbroken_left > 0.0:
		unbroken_left = maxf(unbroken_left - delta, 0.0)
		if unbroken_left <= 0.0 or _p.shield <= 0.0:
			_calm_down()
	if veil_left > 0.0:
		veil_left -= delta
		if veil_left <= 0.0 or _p.shield <= 0.0:
			veil_left = 0.0
			veiled.emit()
	if don_left > 0.0:
		don_left -= delta
		if don_left <= 0.0:
			don_left = 0.0
			if not _p.is_staggered():
				charged.emit()


func start_wave() -> void:
	_can_rise = true
	form = 0


## 웨이브가 끝나면 빌린 것도 사라진다. 잠깐 오른 스탯은 Player가 지운다.
func finish_wave() -> void:
	borrowed_left = 0.0
	don_left = 0.0
	veil_left = 0.0
	unbroken_left = 0.0


# --- 붙는 값 ---

func guard() -> float:
	return Balance.ABSORB_GUARD if _is_borrowing("big") else 0.0


func power() -> float:
	return (Balance.ABSORB_POWER if _is_borrowing("boss") else 0.0) + (_p.passive("holding") if _p.shield > 0.0 else 0.0)


func speed() -> float:
	var is_weak := _p.hp < _p.stats.max_hp() * Balance.THIRST_LINE
	return (Balance.ABSORB_SPEED if _is_borrowing("small") else 0.0) + (_p.inventory.effect("hurt_speed") if is_weak else 0.0)


## 굳은 피와, 나히아의 두 갈래(히어로, 빌런)가 상대 진영의 몹에게 더하는 피해
func power_against(enemy: Enemy) -> float:
	var hunt := _p.passive("hunt_" + enemy.look) if enemy is NahiaMob else 0.0
	return hunt + (_p.passive("hard_blood") if enemy.ill("bleed") > 0.0 else 0.0)


func _is_borrowing(kind: String) -> bool:
	return borrowed == kind and borrowed_left > 0.0 and not _p.is_staggered()


# --- 혈창과 이상 ---

func lance() -> String:
	return FORMS[form]


## 이상을 쫓는: 지금의 단계. 잠깐 오른 근력은 세지 않는다.
func ideal() -> int:
	if _p.passive("ideal") <= 0.0:
		return 0
	return mini(_ideal_lines() + int(_p.inventory.effect("ideal_stage")), Balance.IDEAL_LINES.size())


func _ideal_lines() -> int:
	var strength := _p.stats.base("str") + int(_p.stats.enhanced.get("str", 0)) + _p.stats.geared("str")
	return Balance.IDEAL_LINES.filter(func(line): return strength >= line).size()


## SPACE 스킬의 범위에 곱하는 값
func reach(strike: String) -> float:
	var ratio := 1.0 + (Balance.DON_REACH if don_left > 0.0 else 0.0)
	return ratio * (1.0 + Balance.IDEAL_REACH) if strike == FORMS[0] and ideal() >= 1 else ratio


## SPACE 스킬의 쿨타임에 곱하는 값
func strike_rest() -> float:
	return 1.0 - Balance.DON_COOLDOWN if don_left > 0.0 else 1.0


## 금빛 가시 투구: 더 오를 단계가 없으면 찐돈 흉내의 쿨타임이 줄어든다(초).
func don_rest() -> float:
	var is_full := _p.techs.passive("ideal") > 0.0 and _ideal_lines() >= Balance.IDEAL_LINES.size()
	return Balance.DON_REST if is_full and _p.inventory.effect("ideal_stage") > 0.0 else 0.0


func start_don() -> void:
	don_left = Balance.DON_TIME_IDEAL if ideal() >= 3 else Balance.DON_TIME


# --- 피 ---

## 혈마법에 쓸 체력. 이것으로는 쓰러지지 않는다.
func blood_cost(skill: String) -> float:
	var cost: float = _p.stats.max_hp() * Techs.SKILLS[skill].blood * (1.0 - _p.inventory.effect("blood_cost"))
	if don_left > 0.0:
		cost *= Balance.DON_BLOOD
	return clampf(cost, 0.0, maxf(_p.hp - 1.0, 0.0))


## 잃은 체력이 더하는 피해
func blood_power(spent: float) -> float:
	return minf(spent, _p.stats.total("str"))


## 흐르는 피: 혈마법이 맞으면 쓴 체력을 조금씩 되찾는다.
func flow_back(spent: float) -> void:
	var ratio := _p.passive("blood_flow")
	if ratio <= 0.0:
		return
	_flow += spent * ratio
	_flow_left = Balance.FLOW_TIME


## SPACE 스킬을 휘두를 때마다 부른다. 흡혈귀의 한도가 새로 정해진다.
func ready_drink() -> void:
	_drink_left = _p.stats.max_hp() * (Balance.THIRST_CAP if _is_thirsty() else Balance.VAMPIRE_CAP) * (1.0 + _p.inventory.effect("drink"))


func _is_thirsty() -> bool:
	return _p.passive("red_thirst") > 0.0 and _p.hp < _p.stats.max_hp() * Balance.THIRST_LINE


## 흡혈귀: 피 흘리던 적에게 준 피해의 일부를 마신다.
func drink(_enemy: Enemy, dealt: float, was_bleeding: bool) -> void:
	var ratio := _p.passive("vampire")
	if not was_bleeding or ratio <= 0.0 or _drink_left <= 0.0:
		return
	var amount := minf(dealt * (Balance.THIRST_HEAL if _is_thirsty() else ratio), _drink_left)
	_drink_left -= amount
	_p.heal(amount)


## 흡혈로 문 적에게서 힘을 빌린다.
func bite(enemy: Enemy, dealt: float, is_down: bool, dog_hp: float) -> float:
	var healed := minf(dealt * Balance.BITE_HEAL, _p.stats.max_hp() * Balance.BITE_CAP * (1.0 + _p.inventory.effect("drink")))
	_p.heal(healed * _p.care())
	if _p.passive("absorb") > 0.0:
		borrowed = "boss" if enemy.is_boss else "small" if enemy.max_hp <= dog_hp * Balance.ABSORB_SMALL else "big"
		borrowed_left = Balance.ABSORB_TIME
		noted.emit({"small": "능력 흡수: 이동속도", "big": "능력 흡수: 단단함", "boss": "능력 흡수: 피해"}[borrowed])
	if is_down and _p.passive("absorb_stat") > 0.0 and bite_stat < Balance.BITE_STAT_MAX:
		bite_kills += 1
		if bite_kills % Balance.BITE_KILLS == 0:
			bite_stat += 1
			_p.change_stats(_p.stats.raise.bind("str", 1))
			noted.emit("근력 +1")
	return healed


# --- 꺾이지 않는 마음 ---

## 체력을 잃을 때마다 부른다. before는 잃기 전의 체력
func on_low(before: float) -> void:
	var line := _p.stats.max_hp() * Balance.UNBROKEN_LINE
	if not _can_rise or _p.dead or before < line or _p.hp >= line or _p.passive("unbroken") <= 0.0:
		return
	_can_rise = false
	unbroken_left = Balance.UNBROKEN_TIME
	_p.raise_shield(_p.stats.max_hp() * _p.passive("unbroken"), Balance.UNBROKEN_TIME)
	_raise(Balance.UNBROKEN_RAISE)
	noted.emit("꺾이지 않는 마음")


func _calm_down() -> void:
	unbroken_left = 0.0
	_raise(-Balance.UNBROKEN_RAISE)


func _raise(amount: int) -> void:
	_p.change_stats(func():
		for stat in PlayerStats.ORDER:
			_p.stats.add_boost(stat, amount))

class_name Terra
extends RefCounted
## 테라기담 1의 테크로 플레이어에게 쌓이는 상태들: 타누, 뤼헨, 유키노, 트렌트, 오태순.
## 피해와 속도에 붙는 값은 Player가 여기서 읽고, 적을 때리는 일은 신호를 받은 TerraSkills가 한다.
## 아르가네스의 소각 손상은 적에게 쌓여서 Ills에 있다.

signal noted(text: String)
signal countered(attacker: Enemy) ## 피로 물들은 마검
signal plate_broken(attacker: Enemy) ## 가호를 받은 아군의 방패를 적이 깼다.
signal solo_broken(attacker: Enemy) ## 아군 없이 두른 부숴지지 않는 방패가 깨졌다.
signal turned(amount: float) ## 이중인격: 회복이 공격으로 바뀐다.
signal bled ## 희생적인 힐로 체력을 잃었다.
signal devoted(targets: Array[Fighter]) ## 희생적인 힐이 돌아온다.

const PEOPLE: Array[String] = ["tanu", "arganess", "ruhen", "yukino", "trent", "taesun"]
const UNSEALS: Array[String] = ["unpack1", "unpack2", "unpack3"]

var seal := 0 ## 피의 봉인
var stage := 0 ## 봉인 해제 단계. 3이면 마검 - 다인슬레이브
var is_countering := false ## 얍!으로 반격하는 중
var plate := 0.0 ## 뤼헨의 방패
var is_hard := false ## 단단해지기: 방패가 남아 있는 동안 받는 피해가 줄어든다.
var blessed: Summon ## 가호를 받은 아군
var souls := 0
var moon := 0 ## 월광
var domain_left := 0.0 ## 감춰진 달의 이면이 끝날 때까지
var is_charged := false ## 공격강화 a: 다음 SPACE 스킬이 강해진다.
var sharpen_wait := 0 ## 공격강화 a를 다시 쓰기까지 더 맞혀야 하는 SPACE 스킬의 수
var light := 0 ## 성광
var holy_left := 0.0 ## 성검현현이 끝날 때까지
var is_released := false ## 이번 성검현현에서 성검개방을 썼다.
var sees_crescendo := false ## 시야 안에 아첼레란도를 쓸 적이 있는지. Game이 채운다.
var sees_grand := false ## 시야 안에 대단원을 쓸 적이 있는지
var smoke_left := 0.0
var aid_left := 0.0 ## 성검의 빛을 아군에게 나눠 주어 약해진 시간(초)
var dark_left := 0.0 ## 이중인격이 이어지는 시간(초)

var bomb_left := 0.0 ## 연막탄
var ring_left := 0.0 ## 공명검이 울리기까지
var endure_left := 0.0 ## 마검ㅡ다인슬레이브로 버티는 시간(초)
var payback := 0.0 ## 이번 스킬에 맞은 적이 함께 받는 확정 피해. 자해로 잃은 체력에서 나온다.

var _p: Player
var _bomb_power := 0.0
var _horn := 0.0 ## 방패 가운데 결연한 사슴의 뿔로 얻은 몫
var _has_endured := false
var steady_left := 0.0 ## 부숴지지 않는 옷으로 흐트러지지 않는 시간(초)
var _has_mended := false ## 이번 웨이브에 부숴지지 않는 옷으로 방패를 다시 채웠다.
var _idle := 0.0 ## 적을 보면서 피해를 주지 못한 시간(초)
var _counter_wait := 0.0
var _stand_wait := 0.0
var _is_solo := false
var _legacy := {} ## 쓰러진 아군에게서 받은 스탯
var _legacy_left := 0.0
var _seal_ready := false ## 이번 스킬이 아직 봉인을 줄이지 않았다.
var _moon_ready := false ## 이번 공격이 아직 월광을 얻지 않았다.
var _dual_wait := Balance.DUAL_EVERY
var _devotion_wait := Balance.DEVOTION_EVERY
var _devotion_left := 0.0 ## 잃은 체력이 회복으로 돌아오기까지
var _devoted_cost := 0.0


func _init(player: Player) -> void:
	_p = player


## sees_enemy는 시야 안에 적이 있는지
func step(delta: float, sees_enemy: bool) -> void:
	_counter_wait = maxf(_counter_wait - delta, 0.0)
	_stand_wait = maxf(_stand_wait - delta, 0.0)
	domain_left = maxf(domain_left - delta, 0.0)
	smoke_left = maxf(smoke_left - delta, 0.0)
	aid_left = maxf(aid_left - delta, 0.0)
	dark_left = maxf(dark_left - delta, 0.0)
	bomb_left = maxf(bomb_left - delta, 0.0)
	ring_left = maxf(ring_left - delta, 0.0)
	endure_left = maxf(endure_left - delta, 0.0)
	steady_left = maxf(steady_left - delta, 0.0)
	if blessed and (not is_instance_valid(blessed) or blessed.dead):
		blessed = null
	if _legacy_left > 0.0:
		_legacy_left -= delta
		if _legacy_left <= 0.0:
			_end_legacy()
	if _p.is_staggered():
		return
	_step_dainsleif(delta, sees_enemy)
	if holy_left > 0.0:
		holy_left -= delta
		if holy_left <= 0.0:
			holy_left = 0.0
			light = 0
			noted.emit("성검현현 끝")
	_step_taesun(delta)


func on_open(star: Dictionary) -> void:
	var effects: Dictionary = star.get("passive", {})
	if effects.has("seal"):
		seal = Balance.SEAL
	if effects.has("souls"):
		souls = _souls(Balance.SOULS_START)


func start_wave() -> void:
	stage = 0
	_idle = 0.0
	seal = Balance.SEAL - int(_p.inventory.effect("seal_start")) if _p.techs.passive("seal") > 0.0 else 0
	_has_endured = false
	_has_mended = false
	steady_left = 0.0
	add_plate(_p.stats.max_hp() * _p.inventory.effect("unbreakable", "ruhen" if _p.techs.has("ruhen") else ""))
	for skill in UNSEALS:
		_p.reset_cooldown(skill)
	if _p.techs.passive("souls") > 0.0:
		souls = _souls(Balance.SOULS_START)
	var strength := _p.techs.passive("wyvern")
	if strength > 0.0:
		_p.stats.add_boost("str", strength)
	blessed = null
	bless()


func finish_wave() -> void:
	stage = 0
	plate = 0.0
	_horn = 0.0
	endure_left = 0.0
	is_hard = false
	_is_solo = false
	domain_left = 0.0
	_p.stats.worn = 0
	_legacy.clear() # 웨이브 동안 늘어난 스탯은 Player가 함께 지운다.
	_legacy_left = 0.0
	_devotion_left = 0.0


# --- 붙는 값 ---

## 가하는 피해가 늘어나는 비율
func power() -> float:
	var from_bomb := _bomb_power if bomb_left > 0.0 else 0.0
	if _p.is_staggered():
		return from_bomb
	return from_bomb + (Balance.SMOKE_POWER if smoke_left > 0.0 else 0.0) - (Balance.AID_COST if aid_left > 0.0 else 0.0)


func speed() -> float:
	return -Balance.AID_COST if aid_left > 0.0 else 0.0


## 그 사람의 스킬에만 곱하는 값
func owner_power(owner: String) -> float:
	return 1.0 + Balance.STAGE_POWER[stage] if "tanu" in owner.split("+") and not _p.is_staggered() else 1.0


## 아군이 가하는 피해의 배수
func ally_power(ally: Summon) -> float:
	return 1.0 + _p.inventory.effect("brooch") + (Balance.DOMAIN_ALLY_POWER if domain_left > 0.0 else 0.0) + (Balance.AID_POWER if ally.aid_left > 0.0 else 0.0)


# --- 바뀌는 스킬 ---

## 고른 별 대신 지금 나갈 스킬의 별
func active(star: Dictionary) -> Dictionary:
	var next := ""
	match star.get("id", ""):
		"unpack1":
			next = (UNSEALS + ["bullseye"])[stage]
			if not _p.techs.has(next):
				next = UNSEALS[stage - 1]
		"tanu_heart":
			next = "scent" if stage == UNSEALS.size() else ""
		"eclipse":
			next = "total_eclipse" if moon >= moon_cost("total_eclipse") else ""
		"holy_form":
			next = "release" if holy_left > 0.0 and holy_left <= Balance.HOLY_LAST and not is_released else ""
	return _p.techs.star(next) if next != "" and _p.techs.has(next) else star


## 이번에 쓰면 봉인이 풀리는 스킬인지
func is_unsealing(skill: String) -> bool:
	return UNSEALS.find(skill) == stage


## 이미 푼 봉인의 스킬을 다시 쓰는 것인지
func is_reusing(skill: String) -> bool:
	return skill in UNSEALS and not is_unsealing(skill)


## 지금 그 스킬을 쓸 수 없는 까닭. 쓸 수 있으면 빈 문자열.
func cast_block(skill: String) -> String:
	if domain_left > 0.0:
		return "감춰진 달의 이면이 펼쳐져 있습니다"
	if is_unsealing(skill) and seal > Balance.SEAL_LINES[stage]:
		return "피의 봉인이 %d 이하여야 합니다 (지금 %d)" % [Balance.SEAL_LINES[stage], seal]
	match skill:
		"sharpen":
			if sharpen_wait > 0:
				return SaveData.key_text("SPACE 스킬을 %d번 더 맞혀야 합니다" % sharpen_wait)
		"accel":
			if not sees_crescendo:
				return "크레센도가 %d인 적이 없습니다" % Balance.CRESCENDO_MAX
		"grand":
			if not sees_grand:
				return "크레센도와 데크레센도가 모두 %d인 적이 없습니다" % Balance.CRESCENDO_MAX
		"eclipse":
			if moon < moon_cost(skill):
				return "월광이 %d 필요합니다 (지금 %d)" % [moon_cost(skill), moon]
		"holy_form":
			if holy_left > 0.0:
				return "성검현현이 이어지고 있습니다"
			if light < Balance.LIGHT_NEED:
				return "성광이 %d 필요합니다 (지금 %d)" % [Balance.LIGHT_NEED, light]
	return ""


# --- 때릴 때 ---

## 스킬을 쓸 때마다 부른다. gives_moon은 월광을 얻을 수 있는 스킬인지.
func on_cast(owner: String, gives_moon: bool, is_free := false) -> void:
	_p.stats.rerolls = Balance.REROLLS if _p.passive("stubborn") > 0.0 else 0
	_seal_ready = true
	_moon_ready = gives_moon
	payback = 0.0
	if "tanu" in owner.split("+") and stage > 0 and not is_free and not _p.is_staggered():
		var before := _p.hp
		_p.lose_hp(_p.stats.max_hp() * Balance.STAGE_COST[stage])
		if stage >= 2 and is_true_blade():
			payback = (before - _p.hp) * Balance.BLADE_PAYBACK


## 한 스킬이 여러 번 때릴 때, 다음 공격도 월광을 얻게 한다.
func next_hit() -> void:
	_moon_ready = true


## 내가 적에게 피해를 주었을 때. dealt는 준 피해.
func on_hit(dealt: float, is_skill: bool) -> void:
	_idle = 0.0
	if not is_skill:
		return
	if _seal_ready:
		_seal_ready = false
		seal = maxi(seal - (2 if is_true_blade() else 1), 0)
	if _moon_ready and _p.passive("moon") > 0.0:
		_moon_ready = false
		moon = mini(moon + 1, Balance.MOON_MAX)
	add_plate(dealt * _p.passive("wall"))


## SPACE 스킬을 쓸 때 공격강화 a를 쓰고, 이번 피해에 곱할 값을 돌려준다. 빗나가면 남는다.
func spend_charge(is_hit: bool) -> float:
	if not is_hit:
		return 1.0
	sharpen_wait = maxi(sharpen_wait - 1, 0)
	if not is_charged:
		return 1.0
	is_charged = false
	return 2.0 + _p.stats.total("pro") * 0.01


func on_kill() -> void:
	if _p.passive("souls") > 0.0:
		gain_souls(1)
	if stage == UNSEALS.size() and is_true_blade():
		_p.shorten_cooldown("bullseye", 1.0)
	if endure_left > 0.0:
		_p.heal(_p.stats.max_hp() * Balance.BLADE_HEAL)


func gain_souls(amount: int) -> void:
	souls = mini(souls + amount, _souls(Balance.SOULS_MAX))


## 영혼 방류에 쓸 영혼을 most까지 쓰고, 쓴 수를 돌려준다.
func spend_souls(most: int) -> int:
	var spent := mini(souls, most)
	souls -= spent
	return spent


## 리치의 논문이 있으면 영혼이 더 많이 쌓인다.
func _souls(base: int) -> int:
	return base + (Balance.THESIS_SOULS if _p.inventory.effect("thesis") > 0.0 else 0)


## 월식과 개기 월식에 드는 월광
func moon_cost(skill: String) -> int:
	return (Balance.TOTAL_ECLIPSE_MOON if skill == "total_eclipse" else Balance.ECLIPSE_MOON) - int(_p.inventory.effect("thesis"))


func _step_dainsleif(delta: float, sees_enemy: bool) -> void:
	if stage < UNSEALS.size() or not sees_enemy:
		_idle = 0.0
		return
	_idle += delta
	if _idle >= Balance.DAINSLEIF_TIME:
		_idle = 0.0
		noted.emit("다인슬레이브")
		_p.lose_hp(_p.stats.max_hp() * Balance.DAINSLEIF_COST)


# --- 맞을 때 ---

## 나나 아군이 맞으면 부른다.
func on_attacked(attacker: Enemy) -> void:
	if attacker == null:
		return
	if _p.passive("counter") > 0.0 and _counter_wait <= 0.0:
		_counter_wait = Balance.COUNTER_WAIT
		countered.emit(attacker)


## 다인전: 같은 팀 사람이 맞으면 부른다. 헛치느라 쿨타임을 쓰지 않게, 때린 적이 내 공격이 닿는 거리에 있을 때만 반격한다.
func on_friend_attacked(attacker: Enemy) -> void:
	if attacker.position.distance_to(_p.position) <= _p.stats.attack_range() + Enemy.RADIUS:
		on_attacked(attacker)


## 단단해지기로 줄어드는 피해. 줄어든 만큼 때린 적에게 돌려준다.
func deflect(amount: float, attacker: Enemy) -> float:
	if _p.strike() == "ram":
		_p.rest_strike(Balance.RAM_REST)
	if not is_hard:
		return 0.0
	var cut := minf(_p.stats.other_die(maxi(int(_p.stats.total("vit") / 3.0), 1)), amount)
	if attacker and cut > 0.0:
		_p.reflected.emit(cut, attacker)
		add_plate(cut * _p.passive("wall"))
	return cut


func add_plate(amount: float) -> void:
	if amount > 0.0:
		plate = minf(plate + amount, plate_max())


func plate_max() -> float:
	return _p.stats.max_hp() * (Balance.UNBREAKABLE_MAX if is_unbreakable() else Balance.PLATE_MAX)


## 부숴지지 않는 옷의 진가가 깨어났는지
func is_unbreakable() -> bool:
	return _p.inventory.effect("true_plate") > 0.0 and _p.techs.passive("stand") > 0.0


## 부숴지지 않는 옷: 웨이브마다 한 번, 깨진 방패가 한도까지 다시 찬다.
func _mend() -> bool:
	if _has_mended or not is_unbreakable():
		return false
	_has_mended = true
	steady_left = Balance.UNBREAKABLE_STEADY
	plate = plate_max()
	noted.emit("부숴지지 않는 옷")
	return true


## 방패가 막아 준 피해
func block(amount: float, attacker: Enemy) -> float:
	if plate <= 0.0 or amount <= 0.0:
		return 0.0
	var blocked := minf(plate, amount)
	plate -= blocked
	_horn = minf(_horn, plate)
	if plate > 0.0:
		return blocked
	is_hard = false
	if _is_solo:
		_is_solo = false
		if attacker:
			solo_broken.emit(attacker)
	var is_mended := _mend()
	if _p.passive("stand") <= 0.0 or _stand_wait > 0.0:
		if is_mended: # 넘친 피해는 다시 찬 방패가 막는다.
			var rest := minf(plate, amount - blocked)
			plate -= rest
			blocked += rest
		return blocked
	_stand_wait = Balance.STAND_WAIT
	_p.heal(maxf(_p.stats.roll("vit") - (amount - blocked) / 5.0, 1.0))
	noted.emit("무너져도 선 자리")
	return amount


## 아군 없이 부숴지지 않는 방패를 두른다.
func plate_alone(amount: float) -> void:
	add_plate(amount)
	_is_solo = true


## 가호를 받을 아군을 정한다.
func bless(ally: Summon = null) -> void:
	if blessed or _p.techs.passive("blessing") <= 0.0:
		return
	blessed = ally if ally or _p.allies.is_empty() else _p.allies.pick_random()


func on_ally_death(ally: Summon) -> void:
	if ally != blessed:
		return
	blessed = null
	if _p.passive("blessing") <= 0.0:
		return
	_end_legacy()
	_legacy = ally.stats.values.duplicate()
	_legacy_left = Balance.LEGACY_TIME
	_p.change_stats(_add_legacy.bind(1.0))
	noted.emit("가호")


func _end_legacy() -> void:
	_p.change_stats(_add_legacy.bind(-1.0))
	_legacy.clear()
	_legacy_left = 0.0


func _add_legacy(sign: float) -> void:
	for stat: String in _legacy:
		_p.stats.add_boost(stat, _legacy[stat] * sign)


func on_stagger() -> void:
	if domain_left > 0.0:
		for friend in _p.friends:
			friend.bond.take_domain(0.0)
	domain_left = 0.0


# --- 아이템 ---

## 마검ㅡ다인슬레이브의 진가가 깨어났는지
func is_true_blade() -> bool:
	return _p.inventory.effect("true_blade") > 0.0 and _p.techs.passive("seal") > 0.0


## 마검ㅡ다인슬레이브: 1단계부터 타누의 스킬이 닿는 범위가 늘어난다.
func blade_reach(owner: String) -> float:
	return Balance.BLADE_REACH if owner == "tanu" and stage >= 1 and is_true_blade() and not _p.is_staggered() else 1.0


## 죽을 피해를 받을 때. 체력 1로 버티면 true.
func endure() -> bool:
	if endure_left > 0.0:
		return true
	if _has_endured or stage < UNSEALS.size() or not is_true_blade():
		return false
	_has_endured = true
	endure_left = Balance.BLADE_ENDURE
	noted.emit("마검ㅡ다인슬레이브")
	return true


## 결연한 사슴의 뿔: SPACE 스킬이 맞으면 방패를 얻는다. ratio는 최대 체력의 비율.
func add_horn(ratio: float) -> void:
	var amount := minf(ratio * _p.stats.max_hp(), ratio * Balance.HORN_FILL * _p.stats.max_hp() - _horn)
	if amount <= 0.0:
		return
	var before := plate
	add_plate(amount)
	_horn += plate - before


## 연막탄: E 스킬을 쓰면 잠깐 강해진다.
func throw_bomb(ratio: float) -> void:
	if ratio > 0.0:
		_bomb_power = ratio
		bomb_left = Balance.BOMB_TIME


# --- 오태순 ---

func _step_taesun(delta: float) -> void:
	if _p.passive("dual") > 0.0:
		_dual_wait -= delta
		if _dual_wait <= 0.0:
			_dual_wait += Balance.DUAL_EVERY
			if _p.stats.other_die(Balance.DUAL_SIDES) == Balance.DUAL_SIDES:
				dark_left = Balance.DUAL_TIME
				noted.emit("이중인격")
	if _p.passive("devotion") > 0.0:
		_devotion_wait = maxf(_devotion_wait - delta, 0.0)
		if _devotion_wait <= 0.0 and _devote():
			_devotion_wait = Balance.DEVOTION_EVERY
	if _devotion_left > 0.0:
		_devotion_left -= delta
		if _devotion_left <= 0.0:
			_finish_devotion()


## 희생적인 힐. 체력을 잃고, 잠시 뒤 나는 더 크게, 아군은 나누어 회복한다. 이 자해로는 흐트러지지 않는다.
func _devote() -> bool:
	if _p.hp >= _p.stats.max_hp() and _hurt_allies().is_empty():
		return false
	var cost := (5 if _p.is_low() else randi_range(1, 5)) * 0.01 * _p.stats.max_hp()
	_p.hp = maxf(_p.hp - cost, minf(_p.hp, 1.0))
	_devoted_cost = cost
	_devotion_left = Balance.DEVOTION_REST
	bled.emit()
	return true


func _finish_devotion() -> void:
	var hurt := _hurt_allies()
	var targets: Array[Fighter] = [_p]
	devoted.emit(targets + hurt)
	var before := light
	give_heal(targets, _devoted_cost * (_p.stats.other_die(Balance.DEVOTION_SIDES) + 1))
	if not hurt.is_empty():
		light = before # 성광은 한 번만 얻는다.
		give_heal(hurt, _devoted_cost * _p.stats.other_die(14) / hurt.size())


## 나를 뺀 우리 편: 소환된 아군과, 다인전의 같은 팀 사람
func company() -> Array[Fighter]:
	var list: Array[Fighter] = []
	list.assign(_p.allies)
	list.append_array(_p.friends)
	return list


func _hurt_allies() -> Array[Fighter]:
	var hurt: Array[Fighter] = []
	hurt.assign(company().filter(func(ally): return ally.hp < ally.stats.max_hp()))
	return hurt


## 회복이나 보호막을 받을 우리 편: 체력 비율이 가장 낮은 아군. 아군이 없으면 나
func weakest() -> Fighter:
	var lowest: Fighter = null
	for ally in company():
		if lowest == null or ally.hp / ally.stats.max_hp() < lowest.hp / lowest.stats.max_hp():
			lowest = ally
	return lowest if lowest else _p


## 내 스킬로 우리 편을 각각 amount만큼 회복한다.
func give_heal(targets: Array[Fighter], amount: float) -> void:
	amount *= _p.care()
	if amount <= 0.0 or targets.is_empty():
		return
	if dark_left > 0.0:
		for i in targets.size():
			turned.emit(amount)
		return
	for target in targets:
		target.heal(amount)
	gain_light()


func gain_light() -> void:
	if _p.passive("light") > 0.0:
		light = mini(light + Balance.LIGHT_GAIN, Balance.LIGHT_MAX)

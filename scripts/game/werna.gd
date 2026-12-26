class_name Werna
extends RefCounted
## 테라기담 2의 베르나 메이어 테크로 쌓이는 상태들: 회복과 그 한도, 붕대, 양털, 반짝이는 동경, 저항, 길잡이별.
## 적을 때리는 일은 WernaSkills가 한다. 아군은 나와 소환된 아군이다.

signal noted(text: String)

const ID := "werna"
const STATS: Array[String] = ["mag", "vit"]
const GOLD := Color("f2cf5c")
const BANDAGE_ICON := preload("res://assets/ui/count_bandage.png")
## 시간이 지나면 풀리는 해로운 효과들. [가진 것, 남은 시간의 이름]
const HARMS: Array[Array] = [["player", "snared_left"], ["player", "dimmed_left"], ["player", "hazed_left"], ["player", "charmed_left"], ["player", "rusty_left"], ["player", "tangled_left"], ["player", "boss_wet_left"], ["player", "boss_trapped_left"],
	["rei", "exposed_left"], ["rei", "blocked_left"], ["rei", "cut_left"]]

var longing := 0 ## 반짝이는 동경
var guides := 0 ## 길잡이별
var resist := 0 ## 저항
var bandage := 0
var wool_left := 0.0
var counter_left := 0.0 ## 피와 살을 꿰매낸 뒤에 반격하는 시간(초)
var counter_ratio := 1.0

var _p: Player
var _longing_wait := 0.0
var _hurt_wait := 0.0 ## 맞아서 동경을 다시 얻을 때까지
var _veil_wait := 0.0 ## 동경의 보호막이 다시 생길 때까지
var _resist_wait := 0.0
var _bandage_wait := 0.0
var _beat_wait := 0.0
var _is_odd := false ## 이번 박자가 홀수 박자인지
var _song_left := 0.0 ## 별자리의 노래
var _counter_wait := 0.0
var _kit_used := false
var _names_used := false
var _praised := "" ## 칭찬 스티커로 다음 웨이브 동안 오를 스탯
var _harms_before: Array = []
var _healed := {} ## 우리 편 -> 지난 1초 동안의 회복 [지난 시간, 최대 체력의 비율]


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	wool_left = maxf(wool_left - delta, 0.0)
	counter_left = maxf(counter_left - delta, 0.0)
	_counter_wait = maxf(_counter_wait - delta, 0.0)
	_song_left = maxf(_song_left - delta, 0.0)
	_step_log(delta)
	_step_bandage(delta)
	_step_longing(delta)
	_step_beat(delta)
	_step_resist(delta)
	_step_kit()


func start_wave() -> void:
	longing = 0
	guides = 0
	bandage = 0
	wool_left = 0.0
	counter_left = 0.0
	_song_left = 0.0
	_longing_wait = Balance.LONGING_TIME
	_hurt_wait = 0.0
	_veil_wait = 0.0
	_beat_wait = Balance.BEAT_TIME
	_is_odd = false
	_kit_used = false
	_names_used = false
	resist = 1 if _p.techs.passive("love_story") > 0.0 else 0
	_resist_wait = Balance.RESIST_TIME
	if _praised != "":
		var stat := _praised
		_praised = ""
		_p.change_stats(_p.stats.add_boost.bind(stat, Balance.PRAISE_RAISE))
		noted.emit("칭찬 스티커: %s +%d" % [PlayerStats.NAMES[stat], Balance.PRAISE_RAISE])


func finish_wave() -> void:
	if _p.inventory.effect("praise") > 0.0:
		_praised = PlayerStats.ORDER.pick_random()


# --- 회복과 보호막 ---

## 나와 소환된 아군
func team() -> Array[Fighter]:
	var list: Array[Fighter] = [_p]
	list.append_array(_p.allies)
	return list


## 내 회복이 닿는 모두. 다인전에서는 같은 팀 사람도 들어간다.
func patients() -> Array[Fighter]:
	var list := team()
	list.append_array(_p.friends)
	return list


## 저마다 최대 체력의 ratio만큼 회복한다.
func mend_all(ratio: float, targets := patients(), is_free := false) -> void:
	for target in targets:
		mend(target, target.stats.max_hp() * ratio, is_free)


## 베르나의 별로 회복한다. 모두 더해 1초에 최대 체력의 MEND_CAP까지이고, is_free면 그 한도에 들지 않는다.
## is_plain이면 다른 효과로 늘어나지 않는다.
func mend(target: Fighter, amount: float, is_free := false, is_plain := false) -> void:
	if target.dead or amount <= 0.0:
		return
	if not is_plain:
		amount *= 1.0 + _care(target)
	var most := target.stats.max_hp()
	if not is_free:
		var used := 0.0
		for entry: Array in _healed.get(target, []):
			used += entry[1]
		amount = minf(amount, maxf(Balance.MEND_CAP - used, 0.0) * most)
		if amount <= 0.0:
			return
		if not _healed.has(target):
			_healed[target] = []
		_healed[target].append([0.0, amount / most])
	if target == _p and _p.terra.dark_left > 0.0:
		_p.terra.turned.emit(amount)
		return
	var spare := amount - (most - target.hp)
	target.heal(amount)
	if spare > 0.0 and _p.passive("beating") > 0.0:
		cover(target, minf(spare * Balance.BEATING_RATIO, most * Balance.BEATING_CAP), Balance.BEATING_TIME)


## 주는 회복이 늘어나는 비율
func _care(target: Fighter) -> float:
	var ratio := 0.0
	if _p.passive("field_doctor") > 0.0 and is_harmed(target):
		ratio += Balance.DOCTOR_CARE
	if _p.passive("memory_heart") > 0.0 and _p.hp <= _p.stats.max_hp() * 0.5:
		ratio += Balance.MEMORY_CARE
	if _p.passive("love_story") > 0.0:
		ratio += Balance.LOVE_CARE
	return ratio + _p.inventory.effect("care", ID)


## 해로운 효과가 걸려 있는지
func is_harmed(target: Fighter) -> bool:
	if target.nerve > 0.0 or target.stunned > 0.0:
		return true
	return target == _p and (_p.mable.scars > 0 or _p.is_bleeding() or _p.is_staggered() or _p.slowed > 0.0 or _p.inked_left > 0.0 or _harms().any(func(left): return left > 0.0))


## 보호막을 준다. 이미 있으면 큰 쪽을 남긴다.
func cover(target: Fighter, amount: float, time: float) -> void:
	if target is Player:
		target.raise_shield(amount, time)
	else:
		(target as Summon).raise_cover(amount, time)


func _step_log(delta: float) -> void:
	for target in _healed.keys():
		for entry: Array in _healed[target]:
			entry[0] += delta
		_healed[target] = _healed[target].filter(func(entry): return entry[0] < 1.0)
		if _healed[target].is_empty():
			_healed.erase(target)


func wrap_bandage(more := true) -> void:
	bandage = Balance.BANDAGES + (int(_p.inventory.effect("bandage_more")) if more else 0)
	_bandage_wait = Balance.BANDAGE_TIME


func _step_bandage(delta: float) -> void:
	if bandage <= 0:
		return
	_bandage_wait -= delta
	if _bandage_wait <= 0.0:
		_bandage_wait += Balance.BANDAGE_TIME
		bandage -= 1
		mend_all(Balance.BANDAGE_HEAL)


# --- 붙는 값 ---

func guard() -> float:
	return _p.passive("field_doctor") + _p.passive("love_story") + ally_guard() + (Balance.BEAT_GUARD if _song_left > 0.0 and _p.passive("serenade") > 0.0 else 0.0)


## 따스한 양털로 나와 아군이 함께 줄이는 피해
func ally_guard() -> float:
	return Balance.WOOL_GUARD if wool_left > 0.0 else 0.0


## 군의관으로 줄어드는 피해와 살리기 위한 싸움으로 늘어나는 피해를 넣은 배수
func power() -> float:
	return (1.0 - penalty()) * (1.0 + (_p.passive("fight_to_save") if _p.shield > 0.0 else 0.0))


## 군의관으로 주는 피해가 줄어드는 비율. 숙련이 높을수록 덜 줄어든다.
func penalty() -> float:
	if _p.passive("field_doctor") <= 0.0:
		return 0.0
	var ratio := maxf(Balance.DOCTOR_PENALTY - floorf(_p.stats.total("pro") / Balance.DOCTOR_STEP) * 0.01, 0.0)
	return ratio * (1.0 - _p.inventory.effect("doctor_ease"))


func speed() -> float:
	return _p.inventory.effect("cover_speed") if _p.shield > 0.0 else 0.0


## 기억할 마음: 아군이 받는 피해에서 내가 대신 받는 비율
func share() -> float:
	return _p.passive("memory_heart") * (0.5 if _p.hp <= _p.stats.max_hp() * 0.5 else 1.0)


# --- 최고조의 최전선 ---

func is_on_stage() -> bool:
	return longing >= Balance.LONGING_MAX and _p.passive("frontline") > 0.0


func _step_longing(delta: float) -> void:
	_hurt_wait = maxf(_hurt_wait - delta, 0.0)
	_veil_wait = maxf(_veil_wait - delta, 0.0)
	if _p.passive("frontline") <= 0.0:
		return
	_longing_wait -= delta
	if _longing_wait <= 0.0:
		_longing_wait += Balance.LONGING_TIME
		_long(1)


func _long(count: int) -> void:
	var before := longing
	longing = mini(longing + count, Balance.LONGING_MAX)
	if before < Balance.LONGING_MAX and longing == Balance.LONGING_MAX:
		noted.emit("반짝임 속 스테이지")


## 맞기 직전. 동경이 보호막으로 바뀐다.
func on_attacked() -> void:
	if _p.passive("frontline") <= 0.0:
		return
	if longing > 0 and _veil_wait <= 0.0:
		_veil_wait = Balance.LONG_VEIL_WAIT
		_p.raise_shield(_p.stats.max_hp() * Balance.LONG_VEIL_RATIO * longing, Balance.LONG_VEIL_TIME)
	if _hurt_wait <= 0.0:
		_hurt_wait = Balance.LONGING_TIME
		_long(1)


## 반짝임 속 스테이지: Q/E/R에 쓴 MP의 일부만큼 회복한다. 다른 효과로 늘거나 줄지 않는다.
func on_spent(mp: float) -> void:
	if is_on_stage():
		mend(_p, minf(_p.mp_cost(mp) * Balance.SHINE_RATIO, _p.stats.max_hp() * Balance.SHINE_CAP), false, true)


# --- 누군가의 사랑 이야기 ---

func _harms() -> Array:
	return HARMS.map(func(harm): return (_p if harm[0] == "player" else _p.rei).get(harm[1]))


## 초록빛 노래: 해로운 효과는 두 배로 빨리 풀리고, 새로 걸리는 것 하나를 저항이 막는다.
func _step_resist(delta: float) -> void:
	if _p.passive("love_story") <= 0.0:
		_harms_before = []
		return
	_resist_wait -= delta
	if _resist_wait <= 0.0:
		_resist_wait += Balance.RESIST_TIME
		resist = 1
	var now := _harms()
	for i in HARMS.size():
		if now[i] <= 0.0:
			continue
		var owner: Object = _p if HARMS[i][0] == "player" else _p.rei
		var is_new: bool = i < _harms_before.size() and _harms_before[i] <= 0.0
		if is_new and wards():
			now[i] = 0.0
			if HARMS[i][1] == "exposed_left":
				_p.rei.exposed_hits = 0
		elif HARMS[i][1] != "exposed_left" or _p.rei.exposed_hits <= 0:
			now[i] = maxf(now[i] - delta, 0.0)
		owner.set(HARMS[i][1], now[i])
	_harms_before = now


## 저항이 있으면 하나를 써서 막는다.
func wards() -> bool:
	if resist <= 0 or _p.passive("love_story") <= 0.0:
		return _p.sila.wards()
	resist -= 1
	noted.emit("저항")
	return true


## 해로운 효과가 이어지는 시간의 배수
func harm_time() -> float:
	return 0.5 if _p.passive("love_story") > 0.0 else 1.0


# --- 성광소야곡 ---

func _step_beat(delta: float) -> void:
	if _p.passive("serenade") <= 0.0:
		return
	_beat_wait -= delta
	if _beat_wait > 0.0:
		return
	_beat_wait += Balance.BEAT_TIME
	_is_odd = not _is_odd
	if not _is_odd:
		_song_left = Balance.BEAT_TIME
		_p.raise_shield(_p.stats.max_hp() * Balance.BEAT_SHIELD, Balance.BEAT_TIME)
	elif guides >= Balance.GUIDES_MAX:
		_p.raise_shield(_p.stats.max_hp() * Balance.BEAT_SHIELD, Balance.BEAT_TIME)
		mend_all(Balance.GUIDE_HEAL * guides)
	else:
		guides += 1
		mend_all(Balance.GUIDE_HEAL * guides)


# --- 반격과 아이템 ---

## 이번에 때린 적에게 반격하는지
func counters() -> bool:
	if counter_left <= 0.0 or _counter_wait > 0.0:
		return false
	_counter_wait = Balance.STITCH_COUNTER_WAIT
	return true


## 약품 가방: 웨이브마다 한 번, 체력이 낮아지면 회복한다.
func _step_kit() -> void:
	if _kit_used or _p.inventory.effect("kit") <= 0.0 or _p.hp > _p.stats.max_hp() * Balance.KIT_LINE:
		return
	_kit_used = true
	_p.heal(_p.stats.max_hp() * _p.inventory.effect("kit"))
	noted.emit("약품 가방")


## 잊지 않은 이름들: 웨이브마다 한 번, 죽을 피해를 버틴다.
func endure() -> bool:
	if _names_used or _p.inventory.effect("names") <= 0.0:
		return false
	_names_used = true
	_p.hp = 1.0
	_p.office.untouchable = maxf(_p.office.untouchable, Balance.NAMES_TIME)
	_p.heal(_p.stats.max_hp() * _p.inventory.effect("names"))
	noted.emit("잊지 않은 이름들")
	return true

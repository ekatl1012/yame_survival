class_name Sila
extends RefCounted
## 테라기담 2의 실라 테크로 쌓이는 상태들: 혈흔, 날염, 사염, 기, 저항과 자해의 한도.
## 스킬과 연출은 SilaSkills가 맡는다.

signal noted(text: String)
signal dyed ## 날염이 시작되었다.

const ID := "sila"
const STATS: Array[String] = ["mag", "vit"]
const BLOOD := Color("e0303a")

var blood := 0 ## 혈흔
var stain := 0 ## 사염
var charge := 0 ## 기
var resist := 0 ## 연사의 저항
var dye_left := 0.0 ## 날염이 남은 시간
var dye_power := 0.0 ## 5개보다 더 태운 혈흔으로 늘어난 스킬 피해
var shelter_left := 0.0 ## 혈전이나 135번째 스테이지로 피해를 덜 받는 시간
var is_fighting := false ## 싸울 적이 남아 있는지. SilaSkills가 채운다.

var _p: Player
var _shelter := 0.0 ## 그동안 줄어드는 비율
var _blood_wait := 0.0
var _drawn_wait := 0.0 ## 혈화로 다시 혈흔을 얻을 때까지
var _charge_wait := 0.0
var _resist_wait := 0.0
var _flow_wait := 0.0 ## 혈류 전환이 다시 일어날 때까지
var _hurt := 0.0 ## 피로 물든 자: 아직 사염이 되지 않은 피해
var _harms: Array[Array] = [] ## 요즘 스스로 잃은 체력 [지난 시간, 최대 체력의 비율]


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	dye_left = maxf(dye_left - delta, 0.0)
	shelter_left = maxf(shelter_left - delta, 0.0)
	_drawn_wait = maxf(_drawn_wait - delta, 0.0)
	_flow_wait = maxf(_flow_wait - delta, 0.0)
	for harm in _harms:
		harm[0] += delta
	_harms = _harms.filter(func(harm): return harm[0] < Balance.SILA_HARM_TIME)
	if Skins.base(_p.hero.costume) == ID and _p.is_revealed != is_dyed(): # 날염 동안에는 붉은 실의 검을 든다.
		_p.is_revealed = is_dyed()
	if not _p.techs.has(ID) or not is_fighting:
		return
	_blood_wait -= delta
	if _blood_wait <= 0.0:
		_blood_wait += Balance.SILA_BLOOD_TIME
		add_blood(1)
	_step_charge(delta)
	_step_resist(delta)
	if stain >= Balance.SILA_STAIN_MAX and not is_dyed() and _p.mp < _p.stats.max_mp():
		stain = 0
		_p.restore_mp(Balance.SILA_STAIN_MP)
		noted.emit("사염")


func start_wave() -> void:
	blood = int(_p.inventory.effect("sila_first"))
	stain = 0
	charge = 0
	resist = 0
	dye_left = 0.0
	shelter_left = 0.0
	_blood_wait = Balance.SILA_BLOOD_TIME
	_drawn_wait = 0.0
	_charge_wait = Balance.SILA_CHARGE_TIME
	_resist_wait = Balance.SILA_RESIST_TIME
	_flow_wait = 0.0
	_hurt = 0.0
	_harms.clear()


func finish_wave() -> void:
	dye_left = 0.0
	shelter_left = 0.0
	is_fighting = false


# --- 혈흔과 날염 ---

func blood_max() -> int:
	return Balance.SILA_BLOOD_MAX + int(_p.inventory.effect("sila_blood_more"))


func add_blood(count: int) -> void:
	blood = clampi(blood + count, 0, blood_max())


func is_dyed() -> bool:
	return dye_left > 0.0


## 혈염검: 혈흔을 모두 태워 날염에 들어간다.
func dye() -> void:
	dye_power = maxi(blood - Balance.SILA_DYE_BLOOD, 0) * Balance.SILA_DYE_POWER
	blood = 0
	dye_left = Balance.SILA_TURN * (randi_range(1, 3) + 1) + _p.inventory.effect("sila_dye_more")
	dyed.emit()


# --- 붙는 값 ---

## 실라의 스킬 피해에 곱하는 값. owner는 스킬의 주인들(+로 이음)
func skill_power(owner: String) -> float:
	if ID not in owner.split("+"):
		return 1.0
	return (1.0 + blood * Balance.SILA_BLOOD_POWER) * (1.0 + (dye_power if is_dyed() else 0.0))


## 실라의 스킬 범위에 곱하는 값
func reach() -> float:
	return 1.0 + blood * Balance.SILA_BLOOD_REACH


func guard() -> float:
	return _p.passive("sila_radiate") + ally_guard()


## 135번째 스테이지로 나와 아군이 함께 줄이는 피해. 혈전으로는 나만 줄어든다.
func ally_guard() -> float:
	return _shelter if shelter_left > 0.0 else 0.0


func shelter(ratio: float, time: float) -> void:
	_shelter = maxf(ratio, ally_guard())
	shelter_left = maxf(shelter_left, time)


## 낡은 가죽신: 날염 동안 더 빨라진 비율
func speed() -> float:
	return _p.inventory.effect("sila_dye_speed") if is_dyed() else 0.0


## 피로 물든 자: 적들이 다른 사람과 아군보다 나를 먼저 노린다.
func draws_eyes() -> bool:
	return _p.passive("sila_stained") > 0.0 and not _p.dead and not _p.is_hidden()


# --- 자해 ---

## 스킬을 쓰느라 최대 체력의 ratio만큼 잃는다. 체력이 너무 낮으면 잃지 않고 false.
## 10초 동안 잃는 양에는 한도가 있고, 이것으로는 쓰러지지도 흐트러지지도 않는다.
func harm(ratio: float) -> bool:
	var most := _p.stats.max_hp()
	if _p.hp <= most * Balance.SILA_HARM_LINE:
		return false
	ratio *= (Balance.SILA_DYE_HARM if is_dyed() else 1.0) * (1.0 - _p.inventory.effect("sila_ease"))
	var used: float = _harms.reduce(func(sum, entry): return sum + entry[1], 0.0)
	ratio = clampf(Balance.SILA_HARM_CAP - used, 0.0, ratio)
	if ratio <= 0.0:
		return true
	var before := _p.hp
	_p.lose_hp(minf(ratio * most, _p.hp - most * Balance.SILA_HARM_LINE))
	var lost := before - _p.hp
	_harms.append([0.0, lost / most])
	if lost > 0.0 and _p.passive("sila_flow") > 0.0 and _flow_wait <= 0.0:
		_flow_wait = Balance.SILA_FLOW_REST
		_p.raise_shield(minf(lost * Balance.SILA_FLOW_RATIO, most * Balance.SILA_FLOW_CAP), Balance.SILA_FLOW_TIME)
	return true


## 혈화의 자해와 혈흔은 연달아 써도 정해진 틈을 두고 일어난다.
func draw_thread() -> void:
	if _drawn_wait > 0.0:
		return
	_drawn_wait = Balance.SILA_HWA_GAP
	if harm(Balance.SILA_HWA_COST):
		add_blood(1)


# --- 사염 ---

func add_stain(count: int) -> void:
	if _p.techs.has(ID):
		stain = mini(stain + count, Balance.SILA_STAIN_MAX)


## 맞아서 체력을 잃었다. ratio는 최대 체력의 비율. 스스로 잃은 것은 세지 않는다.
func on_hurt(ratio: float) -> void:
	if _p.passive("sila_stained") <= 0.0:
		return
	_hurt += ratio
	var count := int(_hurt / Balance.SILA_STAIN_HURT)
	_hurt -= count * Balance.SILA_STAIN_HURT
	add_stain(count)


## 방사: 보호막이 공격을 모두 막았다.
func on_shielded() -> void:
	if _p.passive("sila_radiate") > 0.0:
		add_stain(Balance.SILA_RADIATE_STAIN)


# --- 기와 저항 ---

func _step_charge(delta: float) -> void:
	if _p.passive("sila_charge") <= 0.0 or charge >= Balance.SILA_CHARGE_MAX:
		_charge_wait = Balance.SILA_CHARGE_TIME
		return
	_charge_wait -= delta
	if _charge_wait <= 0.0:
		_charge_wait += Balance.SILA_CHARGE_TIME
		charge += 1


## Q/E/R 스킬을 쓸 때마다 부른다.
func on_cast() -> void:
	_charge_wait = Balance.SILA_CHARGE_TIME


## 모은 기를 모두 쓴다. 이번 스킬의 피해에 곱할 값을 돌려준다.
func spend_charge() -> float:
	var power := 1.0 + charge * Balance.SILA_CHARGE_POWER
	charge = 0
	return power


func _step_resist(delta: float) -> void:
	if _p.passive("sila_burst") <= 0.0 or resist > 0:
		_resist_wait = Balance.SILA_RESIST_TIME
		return
	_resist_wait -= delta
	if _resist_wait <= 0.0:
		_resist_wait = Balance.SILA_RESIST_TIME
		resist = 1


## 연사: 해로운 효과를 한 번 막는다.
func wards() -> bool:
	if resist <= 0 or _p.passive("sila_burst") <= 0.0:
		return false
	resist -= 1
	noted.emit("저항")
	return true


# --- 스킬 ---

## 지금 쓸 수 없는 까닭. 쓸 수 있으면 빈 글자
func cast_block(skill: String) -> String:
	match skill:
		"sila_geom": return "혈흔이 5개 있어야 합니다" if blood < Balance.SILA_DYE_BLOOD else ""
		"sila_gi": return "" if is_dyed() else "날염 동안에만 쓸 수 있습니다"
	return ""

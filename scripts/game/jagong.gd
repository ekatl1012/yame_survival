class_name Jagong
extends RefCounted
## 도시 유람기 2의 자공 테크로 쌓이는 상태들: 지휘로 받은 것, 수읽기, 기량 분석과 분석 결과, 호흡.
## 지휘는 남에게서도 받으므로, 받은 쪽의 것도 여기에 둔다. 스킬과 연출은 JagongSkills가 맡는다.

signal noted(text: String)

const ID := "jagong"
const LIGHT := Color("f07068")
const MATE := "jaro" ## 당연한 것 아닌가?가 듣는 사람
const PUPILS := "가치우의 제자" ## 분석 결과가 두 배로 듣는 팀 효과의 이름
const RESULT_ICON := preload("res://assets/ui/ill_jg_result.png")
const GAUGE_ICON := preload("res://assets/ui/ill_jg_gauge.png")

var breath := 0 ## 호흡
var sign_left := 0.0 ## 천기성을 연 사람의 지휘를 받은 시간
var sign_power := 0.0
var fan_left := 0.0 ## 천기성선을 연 사람의 지휘를 받은 시간
var fan_power := 0.0
var has_twice := false ## 다음 공격이 맞으면 기본 공격이 한 번 더 들어간다.
var again := 0.0 ## 다음 스킬이 한 번 더 들어갈 때의 피해 비율
var echoing := "" ## 지금 한 번 더 들어가고 있는 스킬
var echo_ratio := 0.0
var echo_left := 0.0
var gauge := 0 ## 보스 자공에게 맞아 쌓인 기량 분석
var frail_left := 0.0 ## 그것이 다 차서 더 아프게 맞는 시간
var shut_left := 0.0 ## 언성을 높이지 말게나: MP를 쓰는 스킬이 막힌 시간
var last_force := 0.0 ## 마지막에 맞은 적의 공격 피해

var _orders := {} ## 지휘의 이름 -> [남은 시간, 늘어나는 피해의 비율]
var _p: Player


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	for kind: String in _orders.keys():
		_orders[kind][0] -= delta
		if _orders[kind][0] <= 0.0:
			_orders.erase(kind)
	sign_left = maxf(sign_left - delta, 0.0)
	fan_left = maxf(fan_left - delta, 0.0)
	frail_left = maxf(frail_left - delta, 0.0)
	shut_left = maxf(shut_left - delta, 0.0)
	echo_left = maxf(echo_left - delta, 0.0)
	if echo_left <= 0.0:
		echoing = ""


func start_wave() -> void:
	last_force = 0.0


func finish_wave() -> void:
	breath = 0
	gauge = 0
	frail_left = 0.0
	shut_left = 0.0
	_orders.clear()
	sign_left = 0.0
	fan_left = 0.0
	has_twice = false
	again = 0.0
	echoing = ""
	echo_left = 0.0


# --- 지휘를 받기 ---

## order는 JagongSkills.order()가 만든다. 다인전에서는 TeamBond를 거쳐 온다.
func obey(order: Dictionary) -> void:
	var kind := str(order.get("kind", ""))
	if kind not in Balance.JG_ORDERS:
		return
	var time := _clean(order, "time", 20.0)
	var now: Array = _orders.get(kind, [0.0, 0.0])
	if time > 0.0:
		_orders[kind] = [maxf(now[0], time), maxf(now[1], _clean(order, "power", 1.0))]
	_p.gain_mp(_clean(order, "mp", 100.0))
	if order.get("twice") is bool and order.twice:
		has_twice = true
	again = maxf(again, _clean(order, "again", 1.0))
	if _clean(order, "sign", 1.0) > 0.0:
		sign_left = Balance.JG_SIGN_TIME
		sign_power = _clean(order, "sign", 1.0)
	if _clean(order, "fan", 1.0) > 0.0:
		fan_left = Balance.JG_SIGN_TIME
		fan_power = _clean(order, "fan", 1.0)


static func _clean(order: Dictionary, name: String, most: float) -> float:
	var value: Variant = order.get(name, 0.0)
	return clampf(value, 0.0, most) if (value is float or value is int) and is_finite(value) else 0.0


## 지휘가 여럿이면 가장 센 것 하나만 듣는다.
func order_power() -> float:
	var best := 0.0
	for kind: String in _orders:
		best = maxf(best, _orders[kind][1])
	return best


func order_left() -> float:
	var left := maxf(sign_left, fan_left)
	for kind: String in _orders:
		left = maxf(left, _orders[kind][0])
	return left


func power() -> float:
	return order_power() + (sign_power if sign_left > 0.0 else 0.0)


func rupture() -> float:
	return 1.0 + (fan_power if fan_left > 0.0 else 0.0)


func guard(attacker: Enemy) -> float:
	var less := sign_power if sign_left > 0.0 else 0.0
	if _p.hp >= _p.stats.max_hp() * Balance.JG_FAN_LINE:
		less += _p.passive("jg_fan") + _p.inventory.effect("jg_pauldron")
	if attacker and attacker.ills.jg_sign > 0.0:
		less += Balance.JG_SIGN_GUARD
	return less


func on_hurt(attacker: Enemy) -> void:
	if attacker:
		last_force = attacker.damage * attacker.force()


# --- 수읽기 ---

## 이기면 true
func reads(more := 0.0) -> bool:
	var chance := Balance.JG_READ + more + (_p.stats.total("mag") + _p.stats.total("pro")) * Balance.JG_READ_STAT
	return randf() < minf(chance, Balance.JG_READ_MAX)


# --- 호흡 ---

func on_cast() -> void:
	if _p.passive("jg_breath") > 0.0:
		breath = mini(breath + 1, Balance.JG_BREATH_MAX)


## 호흡이 터지면 스킬이 더 세게 들어간다.
func inhale(blow: Dictionary) -> float:
	return 1.0 + Balance.JG_BREATH_POWER if breath > 0 and blow.has("skill") and randf() < breath * _p.passive("jg_breath") else 1.0


# --- 가량선생 ---

func power_against(enemy: Enemy) -> float:
	var more := _p.passive("jg_scholar")
	if more <= 0.0:
		return 0.0
	return more * (0.5 if enemy.is_boss else 1.0) + enemy.ills.jg_gauge * Balance.JG_GAUGE_POWER


## 회피를 무시하는지. 보스의 회피는 절반만 무시한다.
func is_sure(enemy: Enemy) -> bool:
	return _p.passive("jg_scholar") > 0.0 and (not enemy.is_boss or randf() < 0.5)


## 분석 결과 1마다 더 아프게 들어가는 비율. 자공과 가치우의 제자는 두 배
func result_power() -> float:
	return Balance.JG_RESULT_POWER * (2.0 if _p.passive("jg_result") > 0.0 or is_pupil(_p.hero.skin()) else 1.0)


static func is_pupil(skin: String) -> bool:
	return Crews.LIST.any(func(crew): return crew.name == PUPILS and Crews.has(crew, skin))


func on_hit(enemy: Enemy) -> void:
	if _p.passive("jg_sign") > 0.0:
		enemy.ills.jg_sign = Balance.JG_SIGN_TIME
	if _p.passive("jg_scholar") <= 0.0:
		return
	var ills := enemy.ills
	ills.jg_gauge = mini(ills.jg_gauge + 1, Balance.JG_GAUGE_MAX)
	if ills.jg_gauge >= Balance.JG_GAUGE_MAX and _p.passive("jg_result") > 0.0 and ills.jg_result < Balance.JG_RESULT_MAX:
		ills.jg_gauge = 0
		ills.jg_result += 1
		if enemy.is_boss:
			noted.emit("분석 결과 %d" % ills.jg_result)


# --- 보스 자공에게 맞은 것 ---

func mark() -> void:
	gauge += 1
	if gauge >= Balance.JGBOSS_MARKS:
		gauge = 0
		frail_left = Balance.JGBOSS_MARK_TIME
		noted.emit("분석당했다: 받는 피해 증가")


## 받는 피해에 곱하는 값
func suffer() -> float:
	return 1.0 + (Balance.JGBOSS_MARK_POWER if frail_left > 0.0 else 0.0)


func shut() -> void:
	shut_left = Balance.JGBOSS_SHUT


# --- 아이템 ---

func thrift(star: Dictionary) -> float:
	var owner: String = "damyeon" if star.get("skill") == "bookmark" else Techs.skill_info(star).get("owner", "")
	return 1.0 - _p.inventory.effect("jg_rope", owner)

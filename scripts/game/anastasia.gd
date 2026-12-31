class_name Anastasia
extends RefCounted
## 테라기담 2의 아냐스타샤 볼코바 테크로 쌓이는 상태들: 관통샷과 심장 노리기를 겨눈 시간, 집중, 숙취, 원호 사격술, 용사의 숨결.
## 스킬과 연출은 AnastasiaSkills가 맡는다.

signal noted(text: String)
signal covered(enemy: Enemy, ratio: float) ## 원호 사격술이 나간다.
signal reversed ## 역전의 용사가 되었다.

const ID := "anastasia"
const LIGHT := Color("d8a860")
const BLOOD := Color("a01c28")
const STATS: Array[String] = ["str", "agi"]
const SHOT := "ana_shot"
const HEART := "ana_heart"
const SINGLES: Array[String] = ["ana_shot", "ana_pierce", "ana_heart"] ## 집중이 한 번만 때리는 스킬로 치는 것
const FRAIL_ICON := preload("res://assets/ui/ill_ana_frail.png")

var draw := -1.0 ## 관통샷을 겨눈 시간(초). 음수면 겨누고 있지 않다.
var heat := -1.0 ## 심장 노리기의 집중 예열. 음수면 겨누고 있지 않다.
var focus := 0.0 ## 집중으로 다음 스킬에 붙을 피해의 비율
var frail_left := 0.0 ## 보스의 일대일 결투에 맞아 더 아프게 맞는 시간
var hurt_left := 0.0 ## 그날의 빛나는 별
var trip_left := 0.0 ## 돌아가는 여행길
var breath := 1 ## 용사의 숨결(1~19)
var turn_left := 0.0 ## 역전의 용사로 버티는 시간

var _p: Player
var _loosed := 0.0 ## 방금 놓은 화살을 겨눈 시간. 한 번 쓰면 사라진다.
var _cover_wait := 0.0
var _lit := "" ## 집중이 붙은 스킬
var _lit_power := 0.0
var _hit_ago := 0.0 ## 마지막으로 맞은 뒤 지난 시간
var _low_time := 0.0 ## 체력이 절반 이하로 버틴 시간
var _breath_waits: Array[float] = [Balance.ANA_BREATH_EVERY, 0.0, 0.0, 0.0] ## 숨결을 얻는 길마다 다시 얻을 때까지
var _raiders := {} ## 적의 번호 -> 아군을 때린 뒤 지난 시간


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	frail_left = maxf(frail_left - delta, 0.0)
	hurt_left = maxf(hurt_left - delta, 0.0)
	trip_left = maxf(trip_left - delta, 0.0)
	_cover_wait = maxf(_cover_wait - delta, 0.0)
	if draw >= 0.0 and (_p.strike() != SHOT or _p.is_held()):
		cancel_draw()
	if heat >= 0.0 and _p.stunned <= 0.0:
		var before := int(heat)
		heat = minf(heat + delta, limit())
		if int(heat) > before:
			noted.emit("집중 예열 %d" % int(heat))
	_step_breath(delta)


func start_wave() -> void:
	focus = 0.0
	frail_left = 0.0
	hurt_left = 0.0
	trip_left = 0.0
	_lit = ""
	_cover_wait = 0.0
	_raiders.clear()
	_let_go()


func finish_wave() -> void:
	frail_left = 0.0
	_let_go()
	if turn_left > 0.0: # 버티는 동안 웨이브를 끝냈다.
		turn_left = 0.0
		breath = 1
		_p.hp = maxf(_p.hp, 1.0)
		noted.emit("역전의 용사")


func _let_go() -> void:
	_loosed = 0.0
	if draw >= 0.0 or heat >= 0.0:
		draw = -1.0
		heat = -1.0
		_p.hero.stop_motion()


## 흐트러지면 겨누던 것이 풀린다. 심장 노리기의 쿨타임은 절반만 돈다.
func on_stagger() -> void:
	cancel_draw()
	if heat >= 0.0:
		heat = -1.0
		_p.hero.stop_motion()
		_p.start_cooldown(HEART)
		_p.shorten_cooldown(HEART, _p.skill_wait(HEART) * 0.5)
		noted.emit("집중 예열이 흩어짐")
	if _p.techs.passive("ana_star") > 0.0:
		_p.mp = minf(_p.mp + Balance.ANA_STAR_MP, _p.stats.max_mp())


# --- 관통샷 ---

## 누르고 있는 동안 겨누고, 떼면 true를 돌려준다. wants는 누르고 있는지
func hold(delta: float, wants: bool, is_ready: bool) -> bool:
	if heat >= 0.0:
		return false
	if draw < 0.0:
		if wants and is_ready:
			draw = 0.0
			_p.hero.act("ana_aim")
		return false
	if wants:
		draw += delta
		return false
	if Fighter.is_busy: # 창을 열면 활을 내린다.
		cancel_draw()
		return false
	_loosed = minf(draw, Balance.ANA_DRAW_MAX)
	draw = -1.0
	return true


func cancel_draw() -> void:
	if draw >= 0.0:
		draw = -1.0
		_p.hero.stop_motion()


## 방금 놓은 화살을 겨눈 시간. 저절로 한 번 더 나가는 화살은 겨누지 않은 것으로 친다.
func take_hold() -> float:
	var held := _loosed
	_loosed = 0.0
	return held


## 정조준: 겨눈 시간만큼 세지는 배수
func steady(held: float) -> float:
	return 1.0 + minf(floorf(held / Balance.ANA_STEADY_EVERY) * _p.passive("ana_steady"), Balance.ANA_STEADY_MAX)


static func stretch(held: float) -> float:
	return 1.0 + minf(held, Balance.ANA_DRAW_MAX) * Balance.ANA_DRAW_REACH


# --- 심장 노리기 ---

## 이 별을 지금 누르면 쏘는 것이 아니라 겨누기 시작하는지
func starts_aim(star: Dictionary) -> bool:
	return star.get("skill", "") == HEART and heat < 0.0


func begin_heart() -> void:
	cancel_draw()
	heat = 0.0
	_p.hero.act("ana_heartaim")


func limit() -> float:
	return Balance.ANA_HEAT_MAX + _p.techs.passive("ana_warm")


## 쌓인 예열을 쓴다. 겨누지 않고 나가면(베낀 것, 저절로 나가는 것) ANA_HEAT_FREE로 친다.
func take_heat() -> int:
	var spent := int(heat) if heat >= 0.0 else Balance.ANA_HEAT_FREE
	heat = -1.0
	return clampi(spent, Balance.ANA_HEAT_LEAST, 5)


func cast_block(skill: String) -> String:
	if heat < 0.0:
		return ""
	if skill != HEART:
		return "심장을 겨누는 동안에는 다른 스킬을 쓸 수 없습니다"
	return "집중 예열이 2가 되어야 쏠 수 있습니다" if heat < Balance.ANA_HEAT_LEAST else ""


func is_aiming() -> bool:
	return draw >= 0.0 or heat >= 0.0


## 겨누는 동안 이동속도에 곱하는 값
func drag() -> float:
	var slow := Balance.ANA_HEART_SLOW if heat >= 0.0 else Balance.ANA_DRAW_SLOW if draw >= 0.0 else 0.0
	return 1.0 - slow * (0.5 if _p.inventory.effect("ana_boots") > 0.0 else 1.0)


func sight() -> float:
	return 1.0 + clampf(draw, 0.0, Balance.ANA_DRAW_MAX) * Balance.ANA_DRAW_SIGHT


# --- 붙는 값 ---

## 스킬을 쓸 때마다 부른다. 집중은 다음 스킬 하나에만 붙는다.
func on_cast() -> void:
	_lit = ""


func set_focus() -> void:
	focus = Balance.ANA_FOCUS.pick_random()
	noted.emit("집중 +%d%%" % roundi(focus * 100.0))


## 가하는 모든 피해가 늘거나 줄어드는 비율
func power() -> float:
	return hangover() + (_p.passive("ana_star") if hurt_left > 0.0 else 0.0) + (Balance.ANA_TRIP_POWER if trip_left > 0.0 else 0.0) \
			+ (Balance.ANA_TURN_POWER if turn_left > 0.0 else 0.0)


## 숙취: 처음 5초는 전율로 약해지고, 그 뒤 5초마다 세진다.
func hangover() -> float:
	return hangover_at(_p.wave_time()) if _p.passive("ana_hang") > 0.0 else 0.0


static func hangover_at(time: float) -> float:
	if time < Balance.ANA_HANG_EVERY:
		return -Balance.ANA_TREMBLE
	var gained := minf(floorf(time / Balance.ANA_HANG_EVERY - 1.0) * Balance.ANA_HANG_GAIN, Balance.ANA_HANG_MAX)
	return gained + (Balance.ANA_HANG_MORE if gained >= Balance.ANA_HANG_MAX else 0.0)


## 그 적에게 주는 피해가 늘어나는 비율
func power_against(enemy: Enemy, blow: Dictionary) -> float:
	var sum := 0.0
	if _p.passive("ana_trip") > 0.0 and enemy.hp / maxf(enemy.max_hp, 1.0) > _p.hp / _p.stats.max_hp():
		sum += _p.passive("ana_trip")
	if is_far(enemy):
		sum += _p.inventory.effect("ana_far") + Trials.bonus("far") / 100.0
	if _p.inventory.effect("ana_hero") > 0.0 and Timje.is_might(blow.get("from", "")):
		sum += Balance.ANA_BREATH_POWER * (int(breath >= Balance.ANA_BREATH_HALF) + int(breath >= Balance.ANA_BREATH_MAX))
	return sum + _focused(blow)


func is_far(enemy: Enemy) -> bool:
	return enemy.position.distance_to(_p.position) >= Balance.ANA_FAR


## 집중: 스킬이 처음 맞는 순간에 쓰고, 그 스킬이 이어지는 동안 붙어 있다.
func _focused(blow: Dictionary) -> float:
	var from: String = blow.get("from", "")
	if not blow.has("skill") or from.is_empty():
		return 0.0
	if focus > 0.0:
		_lit = from
		_lit_power = focus + (Balance.ANA_FOCUS_SINGLE if is_single(from) else 0.0)
		focus = 0.0
	return _lit_power if _lit == from else 0.0


## 한 번만 때리는 스킬인지
static func is_single(skill: String) -> bool:
	return skill in SINGLES or Techs.STRIKES.has(skill) and Techs.STRIKES[skill].get("hits", 1) == 1


## 받는 피해에 곱하는 값
func suffer() -> float:
	return 1.0 + (Balance.ANA_FRAIL if frail_left > 0.0 else 0.0)


## 보스의 일대일 결투에 맞았다.
func expose() -> void:
	frail_left = Balance.ANA_FRAIL_TIME


func on_wounded() -> void:
	_hit_ago = 0.0
	if _p.passive("ana_star") > 0.0:
		hurt_left = Balance.ANA_STAR_TIME


# --- 원호 사격술 ---

## 내 공격이 맞았다.
func on_hit(enemy: Enemy, has_allies: bool) -> void:
	_gain_on_hit(enemy)
	if not has_allies:
		_cover(enemy, Balance.ANA_COVER_ALONE)


## 아군의 공격이 맞았다.
func on_ally_hit(enemy: Enemy) -> void:
	_cover(enemy, 1.0)


func _cover(enemy: Enemy, ratio: float) -> void:
	if _cover_wait > 0.0 or heat >= 0.0 or enemy.is_thing or _p.passive("ana_cover") <= 0.0:
		return
	_cover_wait = Balance.ANA_COVER_REST
	covered.emit(enemy, ratio)


# --- “용사”의 검 ---

func _has_sword() -> bool:
	return _p.inventory.effect("ana_hero") > 0.0


func _step_breath(delta: float) -> void:
	_hit_ago += delta
	if turn_left > 0.0:
		turn_left -= delta
		if turn_left <= 0.0:
			turn_left = 0.0
			breath = 1
			_p.give_up()
			return
	if not _has_sword():
		return
	for i in _breath_waits.size():
		_breath_waits[i] = maxf(_breath_waits[i] - delta, 0.0)
	for id: int in _raiders.keys():
		_raiders[id] += delta
		if _raiders[id] > Balance.ANA_BREATH_EVERY:
			_raiders.erase(id)
	_gain(0)
	_low_time = _low_time + delta if _p.hp <= _p.stats.max_hp() * 0.5 else 0.0
	if _low_time >= Balance.ANA_BREATH_EVERY:
		_low_time = 0.0
		_gain(3)


## 그 길로 숨결을 하나 얻는다. 길마다 5초에 한 번이다.
func _gain(way: int) -> void:
	if _breath_waits[way] > 0.0 or turn_left > 0.0:
		return
	_breath_waits[way] = Balance.ANA_BREATH_EVERY
	breath = mini(breath + 1, Balance.ANA_BREATH_MAX)


func _gain_on_hit(enemy: Enemy) -> void:
	if not _has_sword():
		return
	if _raiders.has(enemy.get_instance_id()):
		_gain(1)
	if _hit_ago >= Balance.ANA_BREATH_EVERY:
		_gain(2)


## 아군이 그 적에게 맞았다.
func on_ally_struck(attacker: Enemy) -> void:
	if attacker and _has_sword():
		_raiders[attacker.get_instance_id()] = 0.0


## 쓰러질 피해를 받으면 역전의 용사가 되어 버틴다. 그동안에는 무엇으로도 쓰러지지 않는다.
func endure() -> bool:
	if turn_left > 0.0:
		_p.hp = 1.0
		return true
	if breath < Balance.ANA_BREATH_MAX or not _has_sword():
		return false
	turn_left = Balance.ANA_TURN_TIME
	_p.hp = 1.0
	noted.emit("역전의 용사")
	reversed.emit()
	return true

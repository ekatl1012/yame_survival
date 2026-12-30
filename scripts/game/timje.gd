class_name Timje
extends RefCounted
## 테라기담 2의 팀제 테크로 쌓이는 상태들: 고대 영혼의 목소리, 기, 불반의 파편, 자해와 피해 감소.
## 스킬과 연출은 TimjeSkills가 맡는다.

signal noted(text: String)
signal shard_ended ## 불반의 파편이 저절로 꺼졌다.

const ID := "timje"
const LIGHT := Color("e8ecf4")
const BLOOD := Color("d8283c")
const STATS: Array[String] = ["str", "mag"]
const SLASHES: Array[String] = ["tj_mak", "tj_magi", "tj_charge", "tj_gi"] ## 참격
const GHOST_ICON := preload("res://assets/ui/ill_tj_ghost.png")
const FRAIL_ICON := preload("res://assets/ui/ill_tj_frail.png")
const SHOCK_ICON := preload("res://assets/ui/ill_tj_shock.png")

var charge := 0 ## 기
var is_on := false ## 불반의 파편을 켜 두었는지
var flow_left := 0.0 ## 혈류 전환으로 피해를 덜 받는 시간
var shock_left := 0.0 ## 오리지늄 파장 충격: 보스 팀제의 창에 맞아 더 아프게 맞는 시간
var foul_left := 0.0 ## 이번 공격이 아군도 맞히는 시간. 다음 공격을 쓰면 다시 굴린다.
var fouled := {} ## 이번 공격에 이미 맞은 아군

var _p: Player
var _clock := 0.0
var _swung := {} ## 적의 번호 -> 마지막으로 공격하던 때
var _shard_wait := 0.0
var _slip_wait := 0.0
var _is_first := false ## 이번 스킬이 아직 맞지 않았다.
var _first_at := -1 ## 이번 스킬이 처음 맞은 프레임


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	_clock += delta
	flow_left = maxf(flow_left - delta, 0.0)
	shock_left = maxf(shock_left - delta, 0.0)
	foul_left = maxf(foul_left - delta, 0.0)
	_slip_wait = maxf(_slip_wait - delta, 0.0)
	if not is_on:
		return
	if _p.dead or is_low() or _p.techs.skill_on("skill_r").get("skill", "") != "tj_shard": # 다른 스킬로 바꿔도 꺼진다.
		turn_off()
		return
	_shard_wait -= delta
	if _shard_wait <= 0.0:
		_shard_wait += Balance.TJ_SHARD_EVERY
		harm(Balance.TJ_SHARD_COST)


func start_wave() -> void:
	charge = 0
	is_on = false
	flow_left = 0.0
	shock_left = 0.0
	foul_left = 0.0
	_slip_wait = 0.0
	_swung.clear()


func finish_wave() -> void:
	flow_left = 0.0
	shock_left = 0.0
	foul_left = 0.0
	if is_on:
		turn_off()


# --- 고대 영혼의 목소리 ---

## 공격을 쓸 때마다 한 번 굴린다.
func on_cast() -> void:
	fouled.clear()
	foul_left = Balance.TJ_FOUL_TIME if _p.passive("tj_voice") > 0.0 and randf() < Balance.TJ_FOUL_CHANCE else 0.0
	_is_first = true


## 이번 공격에 아직 맞지 않은 아군이면 맞은 것으로 적고, 줄 피해를 돌려준다.
func take_foul(ally: Fighter, damage: float) -> float:
	if foul_left <= 0.0 or fouled.has(ally):
		return 0.0
	fouled[ally] = true
	return capped(damage, ally.stats.max_hp())


static func capped(damage: float, most: float) -> float:
	return clampf(damage, 0.0, most * Balance.TJ_FOUL_CAP)


# --- 붙는 값 ---

## 그 적에게 주는 피해가 늘거나 줄어드는 비율
func power_against(enemy: Enemy, blow: Dictionary) -> float:
	var sum := 0.0
	if _p.passive("tj_die") > 0.0 and is_idle(enemy):
		sum += _p.passive("tj_die")
	if is_on and blow.get("magic", false):
		sum += Balance.TJ_SHARD_MAGIC
	if _p.passive("tj_crouch") > 0.0:
		if is_faster(enemy):
			sum -= Balance.TJ_CROUCH_WEAK if _p.passive("tj_react") <= 0.0 else 0.0
		elif _p.passive("tj_react") > 0.0 and is_slower(enemy):
			sum += Balance.TJ_REACT_POWER
	if blow.get("magic", false) and blow.has("skill") and _p.inventory.effect("tj_first") > 0.0 and _is_opening():
		sum += _p.inventory.effect("tj_first")
	return sum


func power() -> float:
	return Balance.TJ_SHARD_POWER if is_on else 0.0


func guard(attacker: Enemy) -> float:
	return (Balance.TJ_SHARD_GUARD if is_on else 0.0) + (Balance.TJ_FLOW_GUARD if flow_left > 0.0 else 0.0) \
			+ (_p.passive("tj_crouch") if attacker and is_faster(attacker) else 0.0)


func speed() -> float:
	return Balance.TJ_SHARD_SPEED if is_on else 0.0


## 받는 피해에 곱하는 값
func shocked() -> float:
	return 1.0 + (Balance.TBOSS_SHOCK if shock_left > 0.0 else 0.0)


func shock() -> void:
	shock_left = Balance.TBOSS_SHOCK_TIME


## 피의 반응: 나보다 빠른 적의 공격을 피한다.
func dodges(attacker: Enemy) -> bool:
	var chance := _p.passive("tj_react")
	return chance > 0.0 and is_faster(attacker) and randf() < chance


static func pace_of(enemy: Enemy) -> float:
	var boss := enemy as OfficeBoss
	return OfficeBoss.WALK_SPEED * boss.stride() if boss else enemy.speed * enemy.pace()


func is_faster(enemy: Enemy) -> bool:
	return not enemy.is_thing and pace_of(enemy) > _p.move_speed()


func is_slower(enemy: Enemy) -> bool:
	return pace_of(enemy) < _p.move_speed()


## 그럼 주거: 기절했거나 요즘 공격하지 않은 적인지
func is_idle(enemy: Enemy) -> bool:
	return enemy.stun_left() > 0.0 or _clock - _swung.get(enemy.get_instance_id(), -INF) > Balance.TJ_IDLE_TIME


## 공격을 예고하고 있는 적을 적어 둔다.
func watch(zones: Array[Dictionary]) -> void:
	for zone in zones:
		if is_instance_valid(zone.owner):
			_swung[zone.owner.get_instance_id()] = _clock


## 이번 스킬의 첫 타인지. 한꺼번에 맞은 적은 모두 첫 타로 친다.
func _is_opening() -> bool:
	if _is_first:
		_is_first = false
		_first_at = Engine.get_process_frames()
	return _first_at == Engine.get_process_frames()


# --- 스킬 ---

func add_charge() -> void:
	charge = mini(charge + Balance.TJ_CHARGE_GAIN, Balance.TJ_CHARGE_MAX)


## 기써베기가 한 번 더 벨 기를 쓴다. 모자라면 false.
func spend_charge() -> bool:
	if charge < Balance.TJ_CHARGE_COST:
		return false
	charge -= Balance.TJ_CHARGE_COST
	return true


## 마력베기의 비켜서기가 돌아왔으면 쓰고 true.
func ready_slip() -> bool:
	if _slip_wait > 0.0:
		return false
	_slip_wait = Balance.TJ_SLIP_REST
	return true


func turn_on() -> void:
	is_on = true
	_shard_wait = Balance.TJ_SHARD_EVERY


func turn_off() -> void:
	is_on = false
	_p.start_cooldown("tj_shard")
	shard_ended.emit()


func is_low() -> bool:
	return _p.hp <= _p.stats.max_hp() * Balance.TJ_LOW


## 스스로 최대 체력의 ratio만큼 잃고, 실제로 잃은 양을 돌려준다. 이것으로는 쓰러지지도 흐트러지지도 않는다.
func harm(ratio: float) -> float:
	var before := _p.hp
	_p.lose_hp(_p.stats.max_hp() * ratio)
	return before - _p.hp


func cast_block(skill: String) -> String:
	return "체력이 10%보다 많아야 합니다" if skill == "tj_shard" and not is_on and is_low() else ""


## 근력을 쓰는 공격인지. 이름이 없으면 기본 공격이다.
static func is_might(from: String) -> bool:
	var data: Dictionary = Techs.STRIKES.get(from, Techs.SKILLS.get(from, {}))
	return data.is_empty() or "근력" in data.get("dice", "") + data.get("text", "")

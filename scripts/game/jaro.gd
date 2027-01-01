class_name Jaro
extends RefCounted
## 도시 유람기 2의 자로 테크로 쌓이는 상태들: 각력 [묘], 주살, 천구성도, 천구성, 초속호위.
## 스킬과 연출은 JaroSkills가 맡는다.

signal noted(text: String)
signal guarded ## 초속호위로 나나 팀원이 맞을 공격을 막았다.

const ID := "jaro"
const LIGHT := Color("f0e020")
const MARKS: Array[String] = ["jr_swift", "jr_break"] ## 주살의 종류. Ills의 이름과 같다.
const UNHAE := "jr_unhae"
const TURNS := {"jr_nun": "jr_unhae", "jr_howi": "jr_unhae_e"} ## 운해현현으로 바뀌는 스킬
const BIG: Array[String] = ["jr_nun", "jr_unhae", "jr_unhae_e"] ## 각력의 추가타가 더 센 스킬
const MATES: Array[String] = ["unru", "gayeomae"] ## 준비는 됐나.가 듣는 사람
const SWIFT_ICON := preload("res://assets/ui/ill_jr_swift.png")
const BREAK_ICON := preload("res://assets/ui/ill_jr_break.png")

var force := 0 ## 각력 [묘]
var map := 0 ## 천구성도
var guard_left := 0.0 ## 초속호위의 자세
var scarf_left := 0.0 ## 붕대 목도리
var hunt_uses := 0 ## 천구성으로 피해를 줄인 수
var hunt_left := 0.0 ## 그 수가 다시 차기까지
var is_hunting := false ## 천구성: 다음 스킬이 세진다.
var hunting := "" ## 천구성으로 세진, 지금 쓰고 있는 스킬
var kicking := "" ## 각력을 써서 추가타가 붙은 스킬
var ready_wait := 0.0 ## 준비는 됐나.

var _map_wait := 0.0
var _p: Player


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	guard_left = maxf(guard_left - delta, 0.0)
	scarf_left = maxf(scarf_left - delta, 0.0)
	ready_wait = maxf(ready_wait - delta, 0.0)
	_map_wait = maxf(_map_wait - delta, 0.0)
	hunt_left = maxf(hunt_left - delta, 0.0)
	if hunt_left <= 0.0:
		hunt_uses = 0


func start_wave() -> void:
	pass


## 각력과 천구성도는 다음 웨이브로 이어진다.
func finish_wave() -> void:
	guard_left = 0.0
	scarf_left = 0.0
	hunt_left = 0.0
	hunt_uses = 0
	is_hunting = false
	hunting = ""
	kicking = ""


# --- 천구성도와 운해현현 ---

## 무기 천구성도의 진가가 깨어났는지
func is_awake() -> bool:
	return _p.inventory.effect("jr_map_sword") > 0.0 and _p.techs.has("jr_map")


func need() -> int:
	return Balance.JR_MAP_NEED_GEAR if is_awake() else Balance.JR_MAP_NEED


## 천구성도가 차면 그 눈으로는 쫓지 못할 거다.와 초속호위가 운해현현으로 바뀐다.
func active(star: Dictionary) -> Dictionary:
	if map < need() or not TURNS.has(star.get("skill", "")) or not _p.techs.has(UNHAE):
		return star
	var skill: String = TURNS[star.skill]
	return {"id": skill, "name": Techs.SKILLS[skill].name, "key": star.key, "skill": skill}


## 운해현현을 쓴다.
func spend_map() -> void:
	map = maxi(map - need(), 0)


func add_map(amount: int) -> void:
	if _p.passive("jr_map") > 0.0:
		map = mini(map + amount, Balance.JR_MAP_MAX)


## 적의 주살이 줄었다. 1초에 한 번만 쌓인다.
func draw_map(is_mine: bool) -> void:
	if _map_wait <= 0.0 and _p.passive("jr_map") > 0.0:
		_map_wait = Balance.JR_MAP_GAP
		add_map(Balance.JR_MAP_GAIN if is_mine else Balance.JR_MAP_TEAM)


# --- 각력 [묘] ---

func on_space_hit() -> void:
	if _p.passive("jr_myo") > 0.0:
		force = mini(force + 1, Balance.JR_FORCE_MAX)


## Q, E, R 스킬을 쓸 때. 쿨타임이 돌기 시작한 뒤에 부른다.
func on_cast(skill: String) -> void:
	hunting = skill if is_hunting else ""
	is_hunting = false
	kicking = ""
	if force > 0 and _p.passive("jr_myo") > 0.0:
		force -= 1
		kicking = skill
		if _p.skill_wait(skill) > Balance.COOLDOWN_MIN:
			_p.shorten_cooldown(skill, _p.skill_wait(skill) * Balance.JR_FORCE_REST)


# --- 주살 ---

## 그 적에게 걸린 주살의 종류 수
static func kinds(enemy: Enemy) -> int:
	return int(enemy.ills.jr_swift > 0) + int(enemy.ills.jr_break > 0)


func on_hit(enemy: Enemy) -> void:
	if enemy.is_thing:
		return
	for mark in MARKS:
		if _p.passive(mark) > 0.0 and enemy.ills.get(mark) <= 0 and enemy.ills.get(mark + "_wait") <= 0.0:
			enemy.ills.set(mark, Balance.JR_MARKS)


## 터지는 파열에 곱하는 값
func sheath(enemy: Enemy) -> float:
	return 1.0 + _p.inventory.effect("jr_sheath", ID if enemy.ills.jr_own else "")


## 묘의 필두: 나보다 느린 만큼. 천구성: 세진 스킬.
func power_against(enemy: Enemy, blow: Dictionary) -> float:
	return slower_by(enemy, _p.passive("jr_first")) + (Balance.JR_HOUND_POWER if is_hunted(blow) else 0.0)


## 나보다 몇 할 느린지. most까지
func slower_by(enemy: Enemy, most: float) -> float:
	var mine := _p.move_speed()
	return clampf(1.0 - Timje.pace_of(enemy) / mine, 0.0, most) if most > 0.0 and mine > 0.0 and not enemy.is_thing else 0.0


func is_hunted(blow: Dictionary) -> bool:
	return hunting != "" and blow.get("from", "") == hunting


## 천구성으로 세진 스킬이 더 쌓는 파열
func rupture(blow: Dictionary) -> float:
	return Balance.JR_HOUND_POWER if is_hunted(blow) else 0.0


## 몰차란: 피해 감소를 절반만 받는다.
func cuts_through(blow: Dictionary) -> bool:
	return blow.get("owner", "") == ID and _p.passive("jr_molcha") > 0.0


# --- 맞기 ---

func _is_hunt_open() -> bool:
	return _p.passive("jr_hound") > 0.0 and hunt_uses < Balance.JR_HOUND_USES


func guard(attacker: Enemy) -> float:
	if attacker == null or _p.is_seeped_by(attacker):
		return 0.0
	var less := _p.passive("jr_hound") if _is_hunt_open() else 0.0
	var hat := _p.inventory.effect("jr_hat")
	if hat > 0.0 and slower_by(attacker, 1.0) > 0.0:
		less += hat
	return less


func on_hurt(attacker: Enemy) -> void:
	if attacker == null or _p.is_seeped_by(attacker):
		return
	if _p.inventory.effect("jr_scarf") > 0.0:
		scarf_left = Balance.JR_SCARF_TIME
	if _is_hunt_open():
		if hunt_uses == 0:
			hunt_left = Balance.JR_HOUND_TIME
		hunt_uses += 1
		is_hunting = true


func speed() -> float:
	return _p.inventory.effect("jr_scarf") if scarf_left > 0.0 else 0.0


## 초속호위: 맞을 공격 하나를 막는다.
func blocks() -> bool:
	if guard_left <= 0.0:
		return false
	parry()
	return true


## 내가 맞을 공격이나, 가까운 팀원이 맞을 공격을 막았다.
func parry() -> void:
	guard_left = 0.0
	add_map(Balance.JR_MAP_GUARD)
	guarded.emit()

class_name Unru
extends RefCounted
## 도시 유람기 2의 공운루 테크로 플레이어에게 쌓이는 상태들: 회피, 영혼, 은신, 개화.
## 피해와 속도에 붙는 값은 Player가 여기서 읽고, 적을 때리는 일은 신호를 받은 UnruSkills가 한다.

signal noted(text: String)
signal evaded ## 회피에 성공할 때마다
signal countered(attacker: Enemy) ## 천이성도
signal bloomed(on: bool)
signal turned(is_full: bool) ## 망월과 삭월이 바뀐다.
signal endured ## 실존으로 버텼다.

const EXISTS := {"syzygy": "existence", "remi_border": "remi_exist"} ## 체력이 바닥나면 바뀌는 R: 바뀌기 전의 스킬 -> 실존
const RAISED: Array[String] = ["vit", "str", "agi"] ## 개화하면 오르는 스탯
const SHAPE_NAMES := {"circle": "원", "arc": "부채꼴", "line": "직선", "cells": "칸", "other": "둘레"}

var souls := 0
var used: Array[String] = [] ## 이번 웨이브에 이미 쓴, 웨이브마다 한 번인 스킬
var cast_power := 1.0 ## 이번 스킬의 피해에 곱하는 값
var endured_by := "existence" ## 마지막으로 버티게 해 준 실존
var hidden_left := 0.0
var is_blooming := false
var is_full := true ## 망월이면 true, 삭월이면 false
var worst: Enemy ## 가장 악한 자
var heaven_stack := 0 ## 천이성도 아이템: 회피할 때마다 반격이 곱해진다.
var cheonyi := 0 ## 천이성: 회피할 때마다 쌓이고, 맞으면 줄어든다.
var ambush := 0 ## 퀴네에 아이템: 은신 중에 회피한 횟수
var glance := "" ## 마지막으로 회피한 공격의 모양
var mastered: Array[String] = []

var _p: Player
var _dodges := {} ## 모양 -> 회피한 횟수
var _is_lifted := false ## 장엄제: 회피해서 다음 스킬이 강해진다.
var _counter_wait := 0.0
var _turn_left := 0.0
var _has_endured := false
var _is_outnumbered := false
var _stack_wait := 0.0
var _ambush_left := 0.0 ## 은신이 끝난 뒤 첫 스킬이 강해지는 시간
var _shawl_left := 0.0


func _init(player: Player) -> void:
	_p = player


## seen은 시야 안의 적, enemies는 필드의 모든 적
func step(delta: float, seen: Array, enemies: Array[Enemy]) -> void:
	_stack_wait -= delta
	_shawl_left = maxf(_shawl_left - delta, 0.0)
	if hidden_left > 0.0:
		_ambush_left = Balance.AMBUSH_TIME
	else:
		_ambush_left -= delta
		if _ambush_left <= 0.0:
			ambush = 0
	hidden_left = maxf(hidden_left - delta, 0.0)
	_counter_wait = maxf(_counter_wait - delta, 0.0)
	worst = _find_worst(enemies) if _p.passive("amita") > 0.0 else null
	if not is_blooming:
		return
	_is_outnumbered = seen.size() > _p.allies.size()
	if not is_full:
		for enemy: Enemy in seen:
			enemy.ills.new_moon = maxf(enemy.ills.new_moon, 0.2)
	_turn_left -= delta
	if _turn_left <= 0.0:
		_turn_left += Balance.BLOOM_TURN
		is_full = not is_full
		_p.mp = maxf(_p.mp - _p.stats.max_mp() * _drain() * 0.01, 0.0)
		turned.emit(is_full)
	if _p.mp <= 0.0:
		_wither()
		if not _p.is_staggered():
			_p.stagger()


func start_wave(wave: int) -> void:
	used.clear()
	_has_endured = false
	if wave % 10 != 0: # 10의 배수 웨이브에는 앞 웨이브의 영혼이 이어진다.
		souls = 0
	elif souls > 0:
		_p.stats.add_boost("pro", souls)


## 웨이브 동안 늘어난 스탯은 Player가 함께 지운다.
func finish_wave() -> void:
	if is_blooming:
		is_blooming = false
		bloomed.emit(false)
	glance = mastered[-1] if not mastered.is_empty() else ""
	_dodges.clear()
	hidden_left = 0.0
	_is_lifted = false
	heaven_stack = 0
	cheonyi = 0
	ambush = 0


# --- 회피 ---

## shape는 빠져나온 자리의 모양. 숨은 채 몸으로 흘린 공격이면 빈 문자열.
func on_evade(attacker: Enemy, shape: String) -> void:
	_p.valentina.on_avoid()
	if shape == "":
		_p.mable.on_evade()
	if _p.inventory.effect("shawl") > 0.0:
		_shawl_left = Balance.SHAWL_TIME
	if not _p.techs.has("unru") or _p.is_staggered():
		if _p.techs.has("ric_kynee") and not _p.is_staggered():
			_stack()
		return
	evaded.emit()
	_stack()
	if _p.passive("requiem") > 0.0:
		_is_lifted = true
	if shape != "":
		_remember(shape)
	if _p.passive("heaven") > 0.0 and _counter_wait <= 0.0:
		_counter_wait = Balance.HEAVEN_WAIT - (_p.inventory.effect("tassel") if _p.inventory.effect("heaven_stack") > 0.0 else 0.0)
		countered.emit(attacker)


## 천이성, 그리고 같은 이름의 별을 연 천이성도와 퀴네에 아이템: 회피가 쌓인다.
func _stack() -> void:
	if _stack_wait > 0.0:
		return
	_stack_wait = Balance.STACK_WAIT
	if has_true_heaven():
		heaven_stack = mini(heaven_stack + 1, Balance.HEAVEN_STACKS)
	if _p.passive("cheonyi") > 0.0 and cheonyi < Balance.CHEONYI_MAX:
		cheonyi += 1
		_p.stats.add_boost("agi", Balance.CHEONYI_AGI)
	if has_true_kynee() and hidden_left > 0.0:
		hidden_left += Balance.AMBUSH_HIDE
		ambush = mini(ambush + 1, Balance.AMBUSH_STACKS)


func has_true_heaven() -> bool:
	return _p.inventory.effect("heaven_stack") > 0.0 and _p.techs.passive("heaven") > 0.0


func has_true_kynee() -> bool:
	return _p.inventory.effect("ambush") > 0.0 and (_p.techs.has("kynee") or _p.techs.has("ric_kynee"))


func on_hurt() -> void:
	heaven_stack = 0
	if cheonyi > 0:
		cheonyi -= 1
		_p.stats.add_boost("agi", -Balance.CHEONYI_AGI)


## 천이성으로 늘어나는 SPACE 스킬 피해의 비율
func space_power() -> float:
	return cheonyi * Balance.CHEONYI_SPACE if _p.passive("cheonyi") > 0.0 else 0.0


## 반격에 곱하는 값
func counter_power() -> float:
	return pow(1.0 + _p.inventory.effect("heaven_stack"), heaven_stack)


func shawl_speed() -> float:
	return Balance.SHAWL_SPEED if _shawl_left > 0.0 else 0.0


func shawl_guard() -> float:
	return Balance.SHAWL_GUARD if _shawl_left > 0.0 else 0.0


func _remember(shape: String) -> void:
	glance = shape
	_dodges[shape] = _dodges.get(shape, 0) + 1
	if _p.techs.has("glance") and _dodges[shape] >= Balance.GLANCE_MASTER and shape not in mastered:
		mastered.append(shape)
		noted.emit("숙달: " + SHAPE_NAMES[shape])


# --- 붙는 값 ---

## 그 적에게만 붙는 추가 피해의 비율
func power_against(enemy: Enemy) -> float:
	var total := Balance.WORST_POWER if enemy == worst else 0.0
	if is_blooming and is_full and not _p.is_staggered():
		total += Balance.FULL_MOON_POWER if enemy.is_winding() else Balance.FULL_MOON_OPEN_POWER
	return total


## 가장 악한 자 쪽으로 움직일 때 빨라진다.
func speed() -> float:
	if not is_instance_valid(worst):
		return 0.0
	return Balance.WORST_SPEED if _p.facing.dot(_p.position.direction_to(worst.position)) > 0.7 else 0.0


## 쿨타임이 더 빨리 차는 비율
func haste() -> float:
	return Balance.NEW_MOON_HASTE if is_blooming and not is_full and _is_outnumbered and not _p.is_staggered() else 0.0


func moon_text() -> String:
	if not is_blooming:
		return "-"
	return "%s %d초" % ["망월" if is_full else "삭월", ceili(_turn_left)]


func _find_worst(enemies: Array[Enemy]) -> Enemy:
	var most: Enemy = null
	for enemy in enemies:
		if not enemy.is_thing and (most == null or enemy.max_hp > most.max_hp):
			most = enemy
	return most


# --- 스킬 ---

## 스킬을 쓸 때마다 부른다. 모아 둔 배수는 이 스킬에 쓴다.
func on_cast(skill := "") -> void:
	cast_power = 1.0 + (Balance.OMEN_DODGE if _is_lifted else 0.0)
	_is_lifted = false
	cast_power *= _p.ruen.take_lesson()
	if ambush > 0 and hidden_left <= 0.0 and skill not in ["kynee", "syzygy"]:
		cast_power *= pow(2.0, ambush)
		noted.emit("퀴네에 x%d" % int(pow(2.0, ambush)))
		ambush = 0
	if skill != "" and Techs.SKILLS[skill].get("once", false) and Techs.SKILLS[skill].owner in ["unru", Pilhyeon.ID, Valentina.ID, Remiel.ID]:
		used.append(skill)


## 체력이 바닥나면 R이 실존으로 바뀐다.
func active(star: Dictionary) -> Dictionary:
	var exist: String = EXISTS.get(star.get("id", ""), "")
	if exist != "" and _p.techs.has(exist) and not _has_existed() and _p.hp <= _p.stats.max_hp() * Balance.EXIST_LINE:
		return _p.techs.star(exist)
	return star


## 이번 웨이브에 어느 한 사람의 실존이라도 썼는지
func _has_existed() -> bool:
	return EXISTS.values().any(func(skill): return skill in used)


## 지금 그 스킬을 쓸 수 없는 까닭. 쓸 수 있으면 빈 문자열.
func cast_block(skill: String) -> String:
	if skill in used or skill in EXISTS.values() and _has_existed():
		return "이번 웨이브에는 더 쓸 수 없습니다"
	if skill == "glance" and glance == "":
		return "아직 회피한 공격이 없습니다"
	return ""


## SPACE 스킬이 적을 맞혔을 때
func on_space_hit() -> void:
	if _p.passive("hyeonga") <= 0.0:
		return
	if is_blooming:
		_p.restore_mp(Balance.BLOOM_MP_BACK)
	else:
		_p.gain_mp(_p.passive("hyeonga"))


func on_kill() -> void:
	if _p.techs.passive("reaper") > 0.0:
		souls += 1
		_p.stats.add_boost("pro", 1.0)


func bloom() -> void:
	is_blooming = true
	is_full = true
	_turn_left = Balance.BLOOM_TURN
	_p.reveal("unru")
	_p.change_stats(_raise.bind(Balance.BLOOM_RAISE))
	bloomed.emit(true)


## 개화가 풀린다. 줄어드는 체력으로는 흐트러지지 않는다.
func _wither() -> void:
	is_blooming = false
	_p.change_stats(_raise.bind(-Balance.BLOOM_RAISE))
	bloomed.emit(false)


func _raise(amount: float) -> void:
	for stat in RAISED:
		_p.stats.add_boost(stat, amount)


## 이번에 잃는 최대 MP(%)
func _drain() -> int:
	return maxi(Balance.BLOOM_COST - _p.stats.other_die(maxi(int(_p.stats.total("pro") / 10.0), 1)), 1)


## 실존: 이번 웨이브에 쓰지 않았다면 죽을 피해를 한 번 버틴다.
func endure() -> bool:
	var exist: String = EXISTS.get(_p.techs.skill_on("skill_r").get("id", ""), "")
	if exist == "" or _has_endured or _has_existed() or not _p.techs.has(exist):
		return false
	_has_endured = true
	endured_by = exist
	_p.hp = 1.0
	_p.office.untouchable = Balance.EXIST_TIME
	endured.emit()
	return true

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

const RAISED: Array[String] = ["vit", "str", "agi"] ## 개화하면 오르는 스탯
const SHAPE_NAMES := {"circle": "원", "arc": "부채꼴", "line": "직선", "cells": "칸", "other": "둘레"}

var souls := 0
var used: Array[String] = [] ## 이번 웨이브에 이미 쓴, 웨이브마다 한 번인 스킬
var cast_power := 1.0 ## 이번 스킬의 피해에 곱하는 값
var hidden_left := 0.0
var is_blooming := false
var is_full := true ## 망월이면 true, 삭월이면 false
var worst: Enemy ## 가장 악한 자
var glance := "" ## 마지막으로 회피한 공격의 모양
var mastered: Array[String] = []

var _p: Player
var _dodges := {} ## 모양 -> 회피한 횟수
var _is_lifted := false ## 장엄제: 회피해서 다음 스킬이 강해진다.
var _counter_wait := 0.0
var _turn_left := 0.0
var _has_endured := false
var _is_outnumbered := false


func _init(player: Player) -> void:
	_p = player


## seen은 시야 안의 적, enemies는 필드의 모든 적
func step(delta: float, seen: Array, enemies: Array[Enemy]) -> void:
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


# --- 회피 ---

## shape는 빠져나온 자리의 모양. 숨은 채 몸으로 흘린 공격이면 빈 문자열.
func on_evade(attacker: Enemy, shape: String) -> void:
	if not _p.techs.has("unru") or _p.is_staggered():
		return
	evaded.emit()
	if _p.passive("requiem") > 0.0:
		_is_lifted = true
	if shape != "":
		_remember(shape)
	if _p.passive("heaven") > 0.0 and _counter_wait <= 0.0:
		_counter_wait = Balance.HEAVEN_WAIT
		countered.emit(attacker)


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
	if skill != "" and Techs.SKILLS[skill].get("once", false) and Techs.SKILLS[skill].owner == "unru":
		used.append(skill)


## 체력이 바닥나면 R이 실존으로 바뀐다.
func active(star: Dictionary) -> Dictionary:
	if star.get("id", "") == "syzygy" and _p.techs.has("existence") and "existence" not in used \
			and _p.hp <= _p.stats.max_hp() * Balance.EXIST_LINE:
		return _p.techs.star("existence")
	return star


## 지금 그 스킬을 쓸 수 없는 까닭. 쓸 수 있으면 빈 문자열.
func cast_block(skill: String) -> String:
	if skill in used:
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
	return maxi(Balance.BLOOM_COST - randi_range(1, maxi(int(_p.stats.total("pro") / 10.0), 1)), 1)


## 실존: 이번 웨이브에 쓰지 않았다면 죽을 피해를 한 번 버틴다.
func endure() -> bool:
	if _has_endured or "existence" in used or not _p.techs.has("existence") or _p.techs.skill_on("skill_r").get("id", "") != "syzygy":
		return false
	_has_endured = true
	_p.hp = 1.0
	_p.office.untouchable = Balance.EXIST_TIME
	endured.emit()
	return true

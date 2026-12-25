class_name Duo
extends RefCounted
## 함께 싸우는 보스들. 번갈아 기술을 쓰게 하고, 때가 되면 합동기를 시킨다. 한 명뿐일 때도 쓴다.

const HP := 0.6 ## 두 명일 때 한 명의 체력(보스 한 명의 배수)
const DAMAGE := 0.8
const INTERVAL := 2.7
const STAGGER := 3.0
const JOINT_INTERVAL := 15.0
const MAX_WARNINGS := 2
const GAP := 34.0 ## 서로 이만큼은 떨어져 선다.

var members: Array[OfficeBoss] = []

var _joint_wait := JOINT_INTERVAL
var _joint_left := 0.0 ## 합동기가 끝날 때까지
var _gathering := false ## 합동기를 쓰려고 하던 기술이 끝나기를 기다린다.


func _init(people: Array[OfficeBoss]) -> void:
	members = people
	for person in members:
		person.duo = self
		if members.size() > 1:
			person.pair_up()


## 두 사람을 무대에 나란히 세우고, 기술 쓰는 때를 엇갈리게 한다.
func stand() -> void:
	if members.size() < 2:
		return
	for i in 2:
		members[i].position.x += -40.0 if i == 0 else 40.0
		members[i].delay(i * INTERVAL / 2.0)
	_joint_wait = members[0].joint_interval()


func other(person: OfficeBoss) -> OfficeBoss:
	for member in members:
		if member != person:
			return member
	return null


func step(delta: float, alone: bool) -> void:
	_step_joint(delta)
	for person: OfficeBoss in members.duplicate():
		person.step(delta, alone)
	if members.size() > 1:
		_keep_apart(delta)


## 지금은 그 사람이 새 기술을 쓰지 말아야 하는지
func holds(person: OfficeBoss) -> bool:
	if _gathering or _joint_left > 0.0:
		return true
	var mate := other(person)
	if mate == null:
		return false
	var warnings := (1 if mate.is_casting() else 0) + (0 if person.danger.moving.is_empty() else 1)
	return mate.in_gimmick or warnings >= (MAX_WARNINGS + (1 if person.trial and Trials.boss("tempo") < 1.0 else 0))


## 합동기를 쓰는 중이거나 쓰려고 기다리는지
func is_joined() -> bool:
	return _gathering or _joint_left > 0.0


func _step_joint(delta: float) -> void:
	if members.size() < 2 or not members[0].has_joint():
		return
	if _joint_left > 0.0:
		_joint_left -= delta
		return
	_joint_wait -= delta * (Trials.boss("hurry") if members[0].trial else 1.0)
	if _joint_wait > 0.0:
		return
	_gathering = members.all(func(person): return person.is_able())
	if _gathering and not members.any(func(person): return person.is_casting()):
		_gathering = false
		_joint_wait = members[0].joint_interval()
		_joint_left = members[0].joint(members[1]) * members[0].tempo


## 한 명이 쓰러졌다. 하던 합동기를 거두고 남은 사람을 강하게 한다.
func leave(person: OfficeBoss) -> void:
	var was_joint := _joint_left > 0.0
	members.erase(person)
	_gathering = false
	_joint_left = 0.0
	for mate in members:
		if was_joint:
			mate.give_up()
		mate.on_left_alone()


## 흐트러지거나 기절한 사람이 있으면 합동기도 끊긴다.
func break_joint(person: OfficeBoss) -> void:
	if _joint_left <= 0.0:
		return
	_joint_left = 0.0
	var mate := other(person)
	if mate:
		mate.give_up()


func _keep_apart(delta: float) -> void:
	var gap := members[1].position - members[0].position
	if gap.length() >= GAP or members.any(func(person): return person.is_casting()):
		return
	var push := (gap.normalized() if gap != Vector2.ZERO else Vector2.RIGHT) * 40.0 * delta
	members[0].position -= push
	members[1].position += push

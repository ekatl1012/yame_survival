class_name WernaPair
extends OfficeBoss
## 베르나와 세레스가 함께 쓰는 것: 짝, 합동기, 보호막, 회복, 넓은 기술이 겹치지 않게 고르기. 시에나이드와 도도 이것을 바탕으로 한다.

signal shaken(power: float)
signal flashed(color: Color, time: float, power: float)

const GOLD := Color("f2cf5c")
const VEIL := Color("9fd0f0")
const HEALED := Color("8fe08a")

var _joint: WernaJoint ## 둘의 합동기. 베르나가 만들어 나눠 준다.
var _wide: Array[String] = [] ## 넓은 자리를 덮는 기술. 짝도 넓은 기술을 쓰는 중이면 쓰지 않는다.
var _is_wide := false
var _last_name := ""
var _shield := 0.0
var _shield_full := 1.0
var _shield_left := 0.0
var _over := Node2D.new() ## 몸 위에 그리는 표시


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	_over.draw.connect(_draw_over)
	add_child(_over)


func pair_up() -> void:
	super()
	skill_interval *= Balance.PAIR_INTERVAL
	if not trial:
		tempo *= Balance.PAIR_TEMPO


func joint_interval() -> float:
	return Balance.PAIR_JOINT_INTERVAL


func partner() -> WernaPair:
	return duo.other(self) as WernaPair if duo else null


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	_shield_left -= delta
	if _shield_left <= 0.0:
		_shield = 0.0
	_over.queue_redraw()


## 짝이 넓은 기술을 쓰는 동안에는 좁은 기술만 고른다. 가끔은 넓은 기술도 겹치고, 시련에서는 더 자주 겹친다.
func _use_skill() -> void:
	if _use_gimmick():
		in_gimmick = true
		return
	var mate := partner()
	var is_crowded := mate != null and mate._is_wide and mate.is_casting() and randf() >= (Balance.PAIR_CROWD_TRIAL if trial else Balance.PAIR_CROWD)
	var names := _skill_names()
	var picks := range(names.size()).filter(func(i): return not is_locked(names[i]) and _can_use(names[i]) and not (is_crowded and names[i] in _wide))
	var fresh := picks.filter(func(i): return names[i] != _last_name)
	if fresh.is_empty() and (picks.is_empty() or is_crowded):
		_wait = 0.3
		return
	var pick: int = (picks if fresh.is_empty() else fresh).pick_random()
	_last_name = names[pick]
	_is_wide = _last_name in _wide
	_skills[pick].call()


func _can_use(_skill: String) -> bool:
	return true


# --- 보호막과 회복 ---

func raise_shield(ratio: float, time: float) -> void:
	_shield_full = max_hp * ratio
	_shield = _shield_full
	_shield_left = time


func mend(ratio: float) -> void:
	if hp <= 0.0:
		return
	var before := hp
	hp = minf(hp + max_hp * ratio, max_hp)
	if hp > before:
		_effects.number(position + Vector2(0, -34), "+%d" % ceili(hp - before), HEALED)


func hit(amount: float, push: Vector2) -> bool:
	if _joint and _joint.blocks(self):
		_effects.play("steel_guard", position + CHEST, 0.0, 0.8, false, false, GOLD)
		return false
	return super(amount, push)


func lose(amount: float) -> bool:
	if _shield > 0.0:
		_shield -= amount
		if _shield > 0.0:
			return false
		amount = -_shield
		_shield = 0.0
		_effects.shatter(position + CHEST)
	return super(amount)


# --- 정리 ---

func _stop() -> void:
	super()
	_is_wide = false
	if _joint:
		_joint.stop()


## 한 명이 쓰러지면 합동기는 끝난다.
func _leave() -> void:
	var mate := partner()
	if mate:
		mate._joint = null
	if _joint:
		_joint.queue_free()
		_joint = null


func _draw_over() -> void:
	if _shield <= 0.0:
		return
	var count := 36
	for i in count:
		var at := (Vector2(0, -24) + Vector2.from_angle(TAU * i / count - PI / 2.0) * Vector2(25, 32)).round()
		var is_left := i < ceili(count * _shield / _shield_full)
		_over.draw_rect(Rect2(at, Vector2(2, 2)), VEIL if is_left else Color(VEIL, 0.25))

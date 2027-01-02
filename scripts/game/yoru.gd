class_name Yoru
extends RefCounted
## 도시 유람기 2의 시오미 요루 테크로 쌓이는 상태: 적에게 남는 잔상(Ills.yo_trace).
## 스킬과 연출은 YoruSkills가 맡는다.

signal noted(text: String)

const ID := "yoru"
const RIFT := "yo_rift"
const LIGHT := Color("4a68d0")
const TRACE := Color("8fc4ff")
const DEEP := Color("e0c8ff") ## 공간참-연으로 벨 수 있을 만큼 쌓인 잔상
const TRACE_ICON := preload("res://assets/ui/ill_yo_mark.png")

var _p: Player


func _init(player: Player) -> void:
	_p = player


func step(_delta: float) -> void:
	pass


func start_wave() -> void:
	pass


func finish_wave() -> void:
	pass


## 시오미 요루의 공격이 적의 잔상만큼 더 주는 피해
func bonus(enemy: Enemy, blow: Dictionary) -> float:
	return float(enemy.ills.yo_trace) if blow.get("owner", "") == ID else 0.0


## 맞은 적에게 잔상을 남긴다. dealt는 준 피해에서 잔상으로 늘어난 몫을 뺀 것
func mark(enemy: Enemy, dealt: float, blow: Dictionary) -> void:
	var ratio := _p.passive("yo_mark")
	if ratio <= 0.0 or enemy.is_thing:
		return
	var amount := maxf(dealt * ratio, 1.0) * (1.0 + _p.inventory.effect("yo_robe", blow.get("owner", "")))
	if randf() < _p.passive("yo_twice"):
		amount *= 2.0
	enemy.ills.yo_trace = mini(enemy.ills.yo_trace + maxi(roundi(amount), 1), Balance.YO_TRACE_MOST)


## 공간참-연이 벨 수 있는 적인지
static func is_deep(enemy: Enemy) -> bool:
	return enemy.ills.yo_trace >= Balance.YO_RIFT_NEED

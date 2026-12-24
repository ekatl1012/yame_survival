class_name Favor
extends RefCounted
## 여신의 축복: 신앙의 시련을 깬 뒤로, 한 판에서 한 사람의 테크를 모두 열 때마다 셋 중 하나를 고른다.
## 고른 축복은 그 판이 끝나면 사라지고, 세기는 시련을 깬 횟수를 따른다.

const TRIAL := "sienaid"
const PEOPLE := 3 ## 한 판에 세는 사람의 수
const MOST := 20 ## 이보다 많이 깨도 더 세지지 않는다.
const SKIPPED: Array[String] = ["sword", "spear", "hammer"] ## 폰은 운명점 8이면 끝나서 뺀다.
## step은 시련을 한 번 깰 때마다 세지는 비율
const LIST := {
	"judge": {"name": "단죄", "text": "주는 피해", "sign": "+", "step": 0.01, "icon": preload("res://assets/ui/favor_judge.png")},
	"guard": {"name": "가호", "text": "받는 피해", "sign": "-", "step": 0.005, "icon": preload("res://assets/ui/favor_guard.png")},
	"guide": {"name": "인도", "text": "스킬 쿨타임", "sign": "-", "step": 0.005, "icon": preload("res://assets/ui/favor_guide.png")},
}

var picks := {"judge": 0, "guard": 0, "guide": 0} ## 축복 -> 이번 판에 고른 횟수
var finished: Array[String] = [] ## 이번 판에 테크를 모두 열어 축복을 받은 사람들


static func clears() -> int:
	return mini(SaveData.trial_clears(TRIAL), MOST)


## 그 별을 새겨서 축복을 고를 수 있게 된 사람들. 한 번 돌려준 사람은 다시 세지 않는다.
func finish(star: Dictionary, techs: TechTree) -> Array[String]:
	var list: Array[String] = []
	if clears() <= 0:
		return list
	for id in Skins.finished_by(star, techs):
		var person: String = Skins.LIST[id].get("star", id) # 스킨이 둘인 사람도 한 명이다.
		if person in SKIPPED or person in finished or finished.size() >= PEOPLE:
			continue
		finished.append(person)
		list.append(person)
	return list


func pick(id: String) -> void:
	picks[id] += 1


## 그 축복이 더하거나 줄이는 비율. more는 앞으로 더 고를 횟수
func value(id: String, more := 0) -> float:
	return (picks[id] + more) * clears() * LIST[id].step


## "+5%", "-2.5%"
func text(id: String, more := 0) -> String:
	return "%s%s%%" % [LIST[id].sign, str(snappedf(value(id, more) * 100.0, 0.1)).trim_suffix(".0")]

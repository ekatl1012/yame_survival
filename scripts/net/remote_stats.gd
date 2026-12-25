class_name RemoteStats
extends PlayerStats
## 다른 사람의 스탯 가운데 이쪽에서 알아야 하는 것. 그 사람이 셈한 값을 그대로 쓴다.

var most := 100.0
var most_mp := 0.0 ## 아직 받지 못했으면 0
var speed := 0.0
var totals := {} ## 스탯 -> 모두 더한 값


func max_hp() -> float:
	return most


func max_mp() -> float:
	return most_mp if most_mp > 0.0 else super()


func move_speed() -> float:
	return speed if speed > 0.0 else super()


func total(stat: String) -> float:
	return float(totals[stat]) if totals.has(stat) else super(stat)

class_name YoruTrace
extends RefCounted
## 보스 시오미 요루가 나에게 남기는 잔상. 맞을 때마다 쌓이고, 쌓인 만큼 받는 피해가 늘어난다. 공간참을 맞거나 웨이브가 끝나면 사라진다.

var traces := 0

var _p: Player


func _init(player: Player) -> void:
	_p = player


func mark() -> void:
	traces = mini(traces + Balance.YOBOSS_TRACE, Balance.YOBOSS_TRACE_MOST)


func clear() -> void:
	traces = 0


## 받는 피해의 배수
func suffer() -> float:
	return 1.0 + traces * Balance.YOBOSS_TRACE_POWER

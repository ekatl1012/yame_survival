class_name RemoteYoruTrace
extends YoruTrace
## 다른 사람에게 보스 시오미 요루가 남기는 잔상. 쌓인 수는 그 사람이 알려 준다(Condition.TOLD_VALUES).


func mark() -> void:
	(_p as RemotePlayer)._pass("yo_traced")


func clear() -> void:
	(_p as RemotePlayer)._pass("yo_untraced")

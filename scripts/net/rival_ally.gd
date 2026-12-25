class_name RivalAlly
extends Rival
## 적 팀 사람이 부른 아군을 맡는 상대. 받은 피해는 주인에게 "ally_wound"로 알린다.


func _wince() -> void:
	remote._invincible = maxf(remote._invincible, 0.12)


func dodges() -> bool:
	return false

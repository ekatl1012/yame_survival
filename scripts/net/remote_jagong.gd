class_name RemoteJagong
extends Jagong
## 다른 사람에게 보스 자공이 쌓는 기량 분석과 막는 스킬


func mark() -> void:
	(_p as RemotePlayer)._pass("jg_mark")


func shut() -> void:
	(_p as RemotePlayer)._pass("jg_shut")

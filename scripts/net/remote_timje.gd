class_name RemoteTimje
extends Timje
## 다른 사람에게 보스 팀제가 남기는 파장 충격


func shock() -> void:
	(_p as RemotePlayer)._pass("timje_shock")

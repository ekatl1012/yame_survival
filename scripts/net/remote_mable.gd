class_name RemoteMable
extends Mable
## 다른 사람에게 보스 메이블이 남기는 흉터. 저항할지는 그 사람이 정한다.


func wound(deep: bool) -> void:
	(_p as RemotePlayer)._pass("mable_wound", [deep])

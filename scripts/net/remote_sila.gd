class_name RemoteSila
extends Sila
## 다른 사람의 저항과 감싸기. 남은 저항은 그 사람이 알려 준다.


func wards() -> bool:
	if resist <= 0 or _p.passive("sila_burst") <= 0.0:
		return false
	resist -= 1
	(_p as RemotePlayer)._pass("sila_ward")
	return true


func shelter(ratio: float, time: float) -> void:
	(_p as RemotePlayer)._pass("sila_shelter", [ratio, time])

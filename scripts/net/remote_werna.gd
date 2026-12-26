class_name RemoteWerna
extends Werna
## 다른 사람의 저항. 남은 수는 그 사람이 알려 준다.


func wards() -> bool:
	if resist <= 0 or _p.passive("love_story") <= 0.0:
		return _p.sila.wards()
	resist -= 1
	(_p as RemotePlayer)._pass("ward")
	return true

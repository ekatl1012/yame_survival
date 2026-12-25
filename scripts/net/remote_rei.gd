class_name RemoteRei
extends Rei
## 다른 사람에게 보스 레이가 건 것. 보스가 바로 이어서 보는 값만 이쪽에도 적고, 나머지는 그 사람이 정해 돌려준다.


func suffer(kind: String) -> void:
	if _p.passive("undefined") > 0.0:
		return
	cut = kind
	cut_left = Balance.CUT_BOSS_TIME[kind]
	_pass("rei_suffer", [kind])


func expose(time: float, hits := 0) -> void:
	super(time, hits)
	_pass("rei_expose", [time, hits])


func block(time: float) -> void:
	super(time)
	_pass("rei_block", [time])


func on_struck_back() -> void:
	if exposed_hits > 0:
		_pass("rei_struck")


func clear() -> void:
	super()
	_pass("rei_clear")


func _pass(method: String, args: Array = []) -> void:
	(_p as RemotePlayer)._pass(method, args)

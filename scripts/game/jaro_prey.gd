class_name JaroPrey
extends RefCounted
## 보스 자로가 나에게 거는 주살. 맞을 때마다 쌓이고, 셋이 되면 마지막에 맞은 피해의 절반을 더 받고 사라진다.

signal popped

var marks := 0
var left := 0.0

var _p: Player


func _init(player: Player) -> void:
	_p = player


func step(delta: float) -> void:
	left = maxf(left - delta, 0.0)
	if left <= 0.0:
		marks = 0


func clear() -> void:
	marks = 0
	left = 0.0


## harm은 방금 맞은 피해(줄이기 전의 값)
func mark(harm: float, boss: Enemy) -> void:
	marks += 1
	left = Balance.JRBOSS_PREY_TIME
	if marks >= Balance.JRBOSS_PREY:
		clear()
		popped.emit()
		_p.seep(harm * Balance.JRBOSS_PREY_POWER, boss)

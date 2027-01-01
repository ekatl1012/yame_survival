class_name RemoteJaroPrey
extends JaroPrey
## 다른 사람에게 보스 자로가 거는 주살


func mark(harm: float, boss: Enemy) -> void:
	(_p as RemotePlayer)._pass("jr_prey", [harm, boss])

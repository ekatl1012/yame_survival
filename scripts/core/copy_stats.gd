class_name CopyStats
extends PlayerStats
## 책갈피로 베낀 스킬이 쓰는 스탯. 원래 어떤 스탯을 쓰던 스킬이든 마력으로 계산한다.
## 주사위를 다시 굴리는 패시브와 늘어난 범위는 플레이어의 것을 그대로 따른다.

var ratio := 1.0 ## 보호막과 방패처럼 피해가 아닌 주사위에 곱하는 값

var _from: PlayerStats


func _init(from: PlayerStats) -> void:
	_from = from


func total(stat: String) -> float:
	return _from.total("mag") * (stat.count("+") + 1)


func resolve(stat: String) -> String:
	return stat


func roll(stat: String, mult := 1.0) -> int:
	return roundi(super(stat, mult) * ratio)


func other_die(sides: int) -> int:
	return _from.other_die(sides)


func throw_plain(sides: int) -> int:
	return _from.throw_plain(sides)


func throw_damage(count: int, sides: int, low := 1) -> int:
	return _from.throw_damage(count, sides, low)


func max_hp() -> float:
	return _from.max_hp()


func skill_mult() -> float:
	return _from.skill_mult()


func attack_range() -> float:
	return _from.attack_range()


func add_boost(stat: String, amount: float) -> void:
	_from.add_boost(stat, amount)

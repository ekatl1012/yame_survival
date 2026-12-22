class_name BossTrent
extends TerraBoss
## 트렌트: 파고들어 베고, 맞은 사람에게 크레센도를 쌓는다.

const CRESCENDO_POWER := 0.1
const CUTS: Array[float] = [0.9, 0.8, 0.7, 0.6, 0.5] ## 아첼레란도의 예고가 짧아지는 순서
const CUT_HEAL := 0.005
const COLOR := Color("7cd0ff")


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 48.0
	_skills = [_resonance, _accelerando]


func status() -> String:
	return "크레센도 %d" % _player.crescendo if _player and _player.crescendo > 0 else super()


func status_icon() -> String:
	return "movement" if _player and _player.crescendo > 0 else super()


func _against(fighter: Fighter) -> float:
	return 1.0 + _player.crescendo * CRESCENDO_POWER if fighter == _player else 1.0


func _on_land(hit_player: bool) -> void:
	if hit_player:
		_player.add_crescendo(2 if left_alone else 1)


func _resonance() -> void:
	var way := _aim()
	_warn(DangerShape.arc(position, way, 90.0, deg_to_rad(78)), 0.8, 2.0, func(): _effects.play("resonance", position + CHEST, way.angle(), 1.75))


## 아첼레란도: 다섯 번 점점 빠르게 벤다. 맞힐 때마다 체력을 회복한다.
func _accelerando() -> void:
	var start := 0.0
	for i in CUTS.size():
		_after(start, func():
			var way := _aim().rotated(randf_range(0.5, 1.2) * (1 if i % 2 else -1))
			var from := _player.position - way * 74.0
			_warn(DangerShape.line(from, from + way * 148.0, 11.0), CUTS[i], 1.2, func():
				_effects.line(from, way, 148.0, COLOR)
				_effects.play("accel_end" if i == CUTS.size() - 1 else "accel", from + way * 74.0, way.angle(), 1.4),
				func(_fighter: Fighter): hp = minf(hp + max_hp * CUT_HEAL, max_hp)))
		start += CUTS[i] * 0.8


func on_left_alone() -> void:
	super()
	noted.emit("포르티시모")

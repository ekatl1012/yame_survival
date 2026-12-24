class_name BossTrent
extends TerraBoss
## 트렌트: 파고들어 베고, 맞은 사람에게 크레센도를 쌓는다.

const MOVES := preload("res://assets/sprites/move_trent.png")
const CRESCENDO_POWER := 0.1
const CUTS: Array[float] = [0.9, 0.8, 0.7, 0.6, 0.5] ## 아첼레란도의 예고가 짧아지는 순서
const CUT_HEAL := 0.005
const COLOR := Color("7cd0ff")


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 48.0
	_skills = [_resonance, _accelerando]
	_set_motion(MOVES, ["resonance", "accel", "accel2", "accel_end", "rondo", "rondo2", "cross"])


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
	_act("resonance", 0.8)
	_warn(DangerShape.arc(position, way, 90.0, deg_to_rad(78)), 0.8, 2.0, func(): _effects.play("resonance", position + CHEST, way.angle(), 1.75))


## 아첼레란도: 다섯 번 점점 빠르게 벤다. 맞힐 때마다 체력을 회복한다.
func _accelerando() -> void:
	var start := 0.0
	_act("accel", CUTS[0])
	for i in CUTS.size():
		_after(start, func():
			var way := _aim().rotated(randf_range(0.5, 1.2) * (1 if i % 2 else -1))
			var from := _player.position - way * 74.0
			_warn(DangerShape.line(from, from + way * 148.0, 11.0), CUTS[i], 1.2, func():
				_motion.strike("accel_end" if i == CUTS.size() - 1 else "accel2" if i % 2 else "accel")
				_effects.line(from, way, 148.0, COLOR)
				_effects.play("accel_end" if i == CUTS.size() - 1 else "accel", from + way * 74.0, way.angle(), 1.4),
				func(_fighter: Fighter): hp = minf(hp + max_hp * CUT_HEAL, max_hp)))
		start += CUTS[i] * 0.8


## 플레이어가 선 자리를 엇갈려 벤다.
func _assist_strike() -> void:
	var at := _player.position
	if not _motion.is_acting():
		_act("cross", 0.9)
	_cross_at(at, 70.0, 10.0, 0.9, 1.5, COLOR)


func on_left_alone() -> void:
	super()
	noted.emit("포르티시모")


# --- 시련 ---

func _trial_skills() -> Array[Callable]:
	return [_rondo]


## 론도: 파고든 뒤 제 둘레를 네 방향으로 돌아가며 벤다. 벤 쪽으로 따라 돌면 피할 수 있다.
func _rondo() -> void:
	var way := _aim()
	var spin: float = [-1.0, 1.0].pick_random()
	_dash(_player.position - way * 34.0, 420.0)
	_after(0.2, _act.bind("rondo", 0.75))
	for i in (6 if left_alone else 4):
		_after(0.2 + i * 0.4, func():
			var side := way.rotated(spin * i * PI / 2)
			_warn(DangerShape.arc(position, side, 104.0, deg_to_rad(52)), 0.75, 1.8, func():
				_motion.strike("rondo2" if i % 2 else "rondo")
				_effects.play("resonance", position + CHEST, side.angle(), 2.0)))

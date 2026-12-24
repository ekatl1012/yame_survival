class_name BossArganess
extends TerraBoss
## 아르가네스: 멀리서 푸른 불꽃을 쏜다. 뤼헨이 살아 있으면 받을 피해의 절반을 뤼헨이 대신 받는다.

const MOVES := preload("res://assets/sprites/move_arganess.png")
const SHARE := 0.5
const FLAME_LENGTH := 180.0
const FLAME_DRAWN := 94.0
const SPOTS := 5


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 104.0
	_skills = [_flame, _inferno, _wheel]
	_set_motion(MOVES, ["flame", "inferno", "wheel", "lattice", "lattice2", "pyre"])


func hit(amount: float, push: Vector2) -> bool:
	var mate := duo.other(self) if duo else null
	if mate and mate.guard(self, amount):
		return false
	return super(amount, push)


func lose(amount: float) -> bool:
	var mate := duo.other(self) if duo else null
	if mate is BossRuhen:
		mate.cover(amount * SHARE)
		amount *= 1.0 - SHARE
	return super(amount)


func _flame() -> void:
	_act("flame", 0.8)
	var from := position
	var way := _aim()
	for turn: float in ([0.0, -0.45, 0.45] if left_alone else [0.0]):
		var ray := way.rotated(turn)
		_warn(DangerShape.line(from, from + ray * FLAME_LENGTH, 12.0), 0.8, 1.5,
				func(): _effects.play("flame", from + CHEST, ray.angle(), FLAME_LENGTH / FLAME_DRAWN))


## 업화 작열: 플레이어가 있던 자리를 따라가며 터진다.
func _inferno() -> void:
	_act("inferno", 0.9)
	for i in SPOTS:
		_after(i * 0.3, func():
			var at := _player.position
			_warn_circle(at, 25.0, 0.9, 1.5, func(): _effects.play("inferno", at + Vector2(0, -22))))


## 운명의 수레바퀴: 1에서 4까지 나온 숫자만큼 원이 커진다.
func _wheel() -> void:
	_act("wheel", 2.2)
	var face := randi_range(1, 4)
	_effects.play("wheel", position + Vector2(0, -56))
	_after(1.0, func():
		noted.emit(str(face))
		var at := _player.position
		var radius := 20.0 + face * 14.0
		_warn_circle(at, radius, 1.2, face, func(): _effects.play("deathfire", at + Vector2(0, -6), 0.0, radius / 24.0)))


# --- 시련 ---

func _trial_skills() -> Array[Callable]:
	return [_lattice, _pyre]


## 불의 격자: 나란한 불길이 무대를 가르고, 이어서 그 사이가 타오른다.
func _lattice() -> void:
	_act("lattice", 0.9)
	_after(1.25, _act.bind("lattice2", 0.4))
	var way := _aim()
	var side := way.orthogonal()
	var middle := _player.position
	for turn in 2:
		_after(turn * 0.75, func():
			for i in range(-2, 3):
				var at := middle + side * (i + turn * 0.5) * 52.0
				if _area.has_point(at):
					_cut(at, way, 13.0, 0.9, 2.0, Color("3a8cff")))


## 푸른 화장: 플레이어의 둘레 여섯 자리가 차례로 터지고, 마지막에 가운데가 터진다.
func _pyre() -> void:
	_act("pyre", 0.9)
	var middle := _player.position
	var turn := randf() * TAU
	for i in 7:
		var at := middle + (Vector2.from_angle(turn + TAU * i / 6.0) * 52.0 if i < 6 else Vector2.ZERO)
		_after(i * 0.12, func(): _warn_circle(at, 27.0, 0.9, 1.8, func(): _effects.play("inferno", at + Vector2(0, -22))))

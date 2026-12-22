class_name BossArganess
extends TerraBoss
## 아르가네스: 멀리서 푸른 불꽃을 쏜다. 뤼헨이 살아 있으면 받을 피해의 절반을 뤼헨이 대신 받는다.

const SHARE := 0.5
const FLAME_LENGTH := 180.0
const FLAME_DRAWN := 94.0
const SPOTS := 5


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 104.0
	_skills = [_flame, _inferno, _wheel]


func lose(amount: float) -> bool:
	var mate := duo.other(self) if duo else null
	if mate is BossRuhen:
		mate.cover(amount * SHARE)
		amount *= 1.0 - SHARE
	return super(amount)


func _flame() -> void:
	var from := position
	var way := _aim()
	for turn: float in ([0.0, -0.45, 0.45] if left_alone else [0.0]):
		var ray := way.rotated(turn)
		_warn(DangerShape.line(from, from + ray * FLAME_LENGTH, 12.0), 0.8, 1.5,
				func(): _effects.play("flame", from + CHEST, ray.angle(), FLAME_LENGTH / FLAME_DRAWN))


## 업화 작열: 플레이어가 있던 자리를 따라가며 터진다.
func _inferno() -> void:
	for i in SPOTS:
		_after(i * 0.3, func():
			var at := _player.position
			_warn_circle(at, 25.0, 0.9, 1.5, func(): _effects.play("inferno", at + Vector2(0, -22))))


## 운명의 수레바퀴: 1에서 4까지 나온 숫자만큼 원이 커진다.
func _wheel() -> void:
	var face := randi_range(1, 4)
	_effects.play("wheel", position + Vector2(0, -56))
	_after(1.0, func():
		noted.emit(str(face))
		var at := _player.position
		var radius := 20.0 + face * 14.0
		_warn_circle(at, radius, 1.2, face, func(): _effects.play("deathfire", at + Vector2(0, -6), 0.0, radius / 24.0)))


func on_left_alone() -> void:
	super()
	noted.emit("악의의 범람")

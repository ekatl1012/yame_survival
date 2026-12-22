class_name TerraBoss
extends OfficeBoss
## 테라기담 1의 보스 공통: 보호막과, 짝이 있는지에 따라 바뀌는 것들.

const PUSH_TIME := 0.18

var shield := 0.0


func has_joint() -> bool:
	return true


func status() -> String:
	return "보호막 %d" % ceili(shield) if shield > 0.0 else ""


func status_icon() -> String:
	return "plate"


func lose(amount: float) -> bool:
	if shield > 0.0:
		var blocked := minf(shield, amount)
		shield -= blocked
		amount -= blocked
		if shield <= 0.0:
			_on_shield_broken()
	return super(amount)


func _on_shield_broken() -> void:
	pass


## 맞은 우리 편을 밀어낸다.
func _shove(fighter: Fighter, push: Vector2) -> void:
	if fighter == _player:
		_player.dash(push, PUSH_TIME)
	else:
		fighter.position += push


## 두 줄이 at에서 엇갈리는 베기
func _cross_at(at: Vector2, reach: float, half_width: float, time: float, ratio: float, color: Color) -> void:
	for side in [-1.0, 1.0]:
		var ray := Vector2.from_angle(side * PI / 4)
		var from := at - ray * reach
		_warn(DangerShape.line(from, at + ray * reach, half_width), time, ratio, func(): _effects.line(from, ray, reach * 2.0, color))

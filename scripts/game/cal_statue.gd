class_name CalStatue
extends Enemy
## 보스 칼리스토가 폐장 시간에 세우는 거대한 구조물. 일정한 간격으로 둘레의 원을 공격한다. 부술 수 있다.

signal played(sheet: String, at: Vector2, angle: float, size: float)

const SHEET := CallistoSkills.ART

var _wait := Balance.CAL_STATUE_EVERY * 0.5
var _time := 0.0


func _init(health := 1.0, power := 0.0) -> void:
	super({"hp": health, "damage": power, "speed": 0.0, "xp": 0}, SHEET, CallistoSkills.ART_FRAMES)
	_sprite.offset = CallistoSkills.ART_FOOT
	faction = "finger"
	is_thing = true
	on_board = true
	always_seen = true


## 몸이 커서 가운데의 등뼈까지 맞는다.
func body() -> Array[Vector2]:
	return [position + Vector2(0, -7), position + Vector2(-26, -14), position + Vector2(26, -14), position + Vector2(0, -50)]


func hit(amount: float, _push: Vector2) -> bool:
	return super(amount, Vector2.ZERO)


func chase(_target: Fighter, delta: float) -> void:
	knockback = Vector2.ZERO
	_time += delta
	_sprite.frame = CallistoSkills._art_frame(_time)
	if not _tick(delta) or danger.left(self) > 0.0:
		return
	_wait -= delta * pace()
	if _wait > 0.0:
		return
	_wait = Balance.CAL_STATUE_EVERY - Balance.CAL_STATUE_TIME
	danger.warn_circle(self, position, Balance.CAL_STATUE_RADIUS, Balance.CAL_STATUE_TIME, func(fighters: Array[Fighter]):
		for i in 6:
			played.emit("cal_closing", position + Vector2.from_angle(TAU * i / 6.0) * Balance.CAL_STATUE_RADIUS * 0.62 + CallistoSkills.PILLAR, 0.0, 1.0)
		for fighter in fighters:
			fighter.take_damage(Piece.dice(1, damage * Balance.CAL_STATUE_POWER), self))

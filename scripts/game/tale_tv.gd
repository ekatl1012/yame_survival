class_name TaleTv
extends Enemy
## 이야기는 아직 끝나지 않았다: 보스 표필현이 켜 둔 낡은 TV. 때가 되기 전에 부수면 이야기가 끊긴다.

const HP := 6.0 ## 들개 체력의 배수

var _time := 0.0


func _init(wave: int, ratio := 1.0) -> void:
	super({"hp": Balance.dog_stats(wave).hp * HP * ratio, "damage": 0.0, "speed": 0.0, "xp": 0}, TaleProp.SHEETS.tv, TaleProp.FRAMES)
	_sprite.offset = Vector2(0, 3 - _sprite.texture.get_height() / 2.0)
	is_thing = true
	on_board = true
	always_seen = true


func chase(_target: Fighter, delta: float) -> void:
	_tick(delta)
	knockback = Vector2.ZERO
	_time += delta
	_sprite.frame = int(_time * 8.0) % TaleProp.FRAMES
	queue_redraw()


## 남은 체력
func _draw() -> void:
	var at := Vector2(-16, -height() - 5.0)
	draw_rect(Rect2(at, Vector2(32, 4)), UiKit.NIGHT)
	draw_rect(Rect2(at + Vector2.ONE, Vector2(ceilf(30.0 * clampf(hp / max_hp, 0.0, 1.0)), 2)), UiKit.HP)

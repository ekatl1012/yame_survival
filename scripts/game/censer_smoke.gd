class_name CenserSmoke
extends Node2D
## 향로지기가 깔아 놓은 연기. 안에 서 있는 동안 MP가 조금씩 줄어들고 다치지는 않는다. 겹쳐도 더 빨리 줄지 않는다.

const SHEET := preload("res://assets/effects/censer_haze.png")
const CELL := Vector2(48, 40)
const LOOKS := 4
const PUFFS := 6
const RIM := Color("a8b0cc")
const FADE := 0.6

var _clouds: Array[Dictionary] = [] ## {at, left, age}


func _init() -> void:
	z_index = -6


func add(at: Vector2) -> void:
	_clouds.append({"at": at, "left": Balance.CENSER_TIME, "age": randf() * 4.0})
	queue_redraw()


func clear() -> void:
	_clouds.clear()
	queue_redraw()


func step(delta: float, player: Player) -> void:
	if _clouds.is_empty():
		return
	for cloud in _clouds:
		cloud.left -= delta
		cloud.age += delta
	if _clouds.any(func(cloud): return cloud.at.distance_to(player.position) <= Balance.CENSER_RADIUS):
		player.lose_mp(Balance.CENSER_MP * delta)
	_clouds = _clouds.filter(func(cloud): return cloud.left > 0.0)
	queue_redraw()


func _draw() -> void:
	for cloud in _clouds:
		var alpha := minf(cloud.left / FADE, 1.0)
		for i in 32: # 어디까지 연기인지 보이게 테두리를 찍는다.
			draw_rect(Rect2((cloud.at + Vector2.from_angle(TAU * i / 32.0 + cloud.age * 0.2) * Balance.CENSER_RADIUS).round(), Vector2(2, 2)), Color(RIM, 0.7 * alpha))
		for i in PUFFS:
			var way := Vector2.from_angle(TAU * i / PUFFS + cloud.age * 0.35)
			var at: Vector2 = cloud.at + way * (0.0 if i == 0 else 13.0 + 3.0 * sin(cloud.age * 1.7 + i))
			draw_texture_rect_region(SHEET, Rect2((at - CELL / 2.0).round(), CELL), Rect2(Vector2(i % LOOKS * CELL.x, 0), CELL), Color(1, 1, 1, 0.42 * alpha))

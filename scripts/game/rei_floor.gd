class_name ReiFloor
extends Node2D
## 보스 레이가 무대에 남기는 것들: 꽂힌 칼과, 해부도의 안전한 칸.

const SWORD := preload("res://assets/sprites/rei_sword.png")
const TEAL := Color("48d8c8")

var swords: Array[Dictionary] = [] ## 꽂힌 칼 {at, angle}
var safe: Array[Rect2] = [] ## 지금 안전한 칸
var next: Array[Rect2] = [] ## 다음에 안전한 칸


func _init() -> void:
	top_level = true
	z_index = -4


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	for cell in next:
		_draw_corners(cell.grow(-10.0), Color(TEAL, 0.55), 8.0)
	for cell in safe:
		draw_rect(cell.grow(-2.0), Color(TEAL, 0.16))
		draw_rect(cell.grow(-3.0), TEAL, false, 2.0)
	for sword in swords:
		draw_set_transform(sword.at.round(), sword.angle)
		draw_texture(SWORD, -SWORD.get_size() / 2.0)
	draw_set_transform(Vector2.ZERO)


## 네 귀퉁이만 꺾쇠로 표시한다.
func _draw_corners(rect: Rect2, color: Color, length: float) -> void:
	for x: float in [0.0, 1.0]:
		for y: float in [0.0, 1.0]:
			var at := (rect.position + rect.size * Vector2(x, y)).round()
			var way := Vector2(1.0 - x * 2.0, 1.0 - y * 2.0)
			draw_line(at, at + Vector2(way.x * length, 0), color, 2.0)
			draw_line(at, at + Vector2(0, way.y * length), color, 2.0)

class_name Ground
extends Node2D
## 끝없이 이어지는 바닥. 타일 한 장을 카메라 주변에 반복해서 그린다.

const TEXTURE := preload("res://assets/sprites/ground.png")
const SIZE := 512.0


func _init() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	z_index = -10


func follow(center: Vector2) -> void:
	position = (center / SIZE).floor() * SIZE


func _draw() -> void:
	draw_texture_rect(TEXTURE, Rect2(-SIZE * 2, -SIZE * 2, SIZE * 5, SIZE * 5), true)

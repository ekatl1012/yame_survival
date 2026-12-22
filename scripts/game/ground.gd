class_name Ground
extends Node2D
## 끝없이 이어지는 바닥. 타일 한 장을 카메라 주변에 반복해서 그린다.
## bounds를 정하면 그 안에만 바닥이 있고 밖은 어둡다.

const VOID := Color("0b080c")
const EDGE := Color("5b4a3c")

var texture: Texture2D = preload("res://assets/sprites/ground.png")
var bounds := Rect2()


func _init() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	z_index = -10


func follow(center: Vector2) -> void:
	position = Vector2.ZERO if bounds.has_area() else (center / texture.get_size()).floor() * texture.get_size()


func show_floor(new_texture: Texture2D, new_bounds := Rect2()) -> void:
	texture = new_texture
	bounds = new_bounds
	queue_redraw()


func _draw() -> void:
	var size := texture.get_size()
	var around := Rect2(-size * 2, size * 5)
	if not bounds.has_area():
		draw_texture_rect(texture, around, true)
		return
	draw_rect(Rect2(bounds.get_center() - Vector2(2000, 2000), Vector2(4000, 4000)), VOID)
	draw_rect(bounds.grow(5), Color("1c1418"))
	draw_rect(bounds.grow(4), EDGE)
	draw_rect(bounds.grow(1), Color("1c1418"))
	draw_texture_rect_region(texture, bounds, Rect2(bounds.position.posmodv(size), bounds.size))

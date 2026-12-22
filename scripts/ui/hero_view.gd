class_name HeroView
extends Control
## 화면(UI) 안에 캐릭터를 확대해서 보여준다.

var hero := HeroSprite.new()
var facing := Vector2.DOWN


func _init(look: Dictionary, zoom := 8) -> void:
	custom_minimum_size = Vector2(24, 28) * zoom
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero.scale = Vector2.ONE * zoom
	hero.position = Vector2(12, 27) * zoom
	hero.set_look(look)
	add_child(hero)


func _process(delta: float) -> void:
	hero.animate(facing, false, delta)

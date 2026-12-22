class_name HeroView
extends Control
## 화면(UI) 안에 캐릭터를 확대해서 보여준다.

var hero := HeroSprite.new()
var facing := Vector2.DOWN

var _zoom := 1


## headroom은 머리 장식이나 긴 무기가 들어갈 머리 위의 빈자리(도트).
func _init(look: Dictionary, zoom := 5, headroom := 0) -> void:
	custom_minimum_size = Vector2(36, 42 + headroom) * zoom
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero.position = Vector2(18, 41 + headroom) * zoom
	_zoom = zoom
	set_look(look)
	add_child(hero)


func set_look(look: Dictionary) -> void:
	hero.set_look(look)
	hero.set_zoom(_zoom)


func _process(delta: float) -> void:
	hero.animate(facing, false, delta)

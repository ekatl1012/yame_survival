class_name HeroView
extends Control
## 화면(UI) 안에 캐릭터를 확대해서 보여준다.

const STEP := 0.25 ## 칸을 넘치는 스킨은 이만큼씩 줄여 본다.

var hero := HeroSprite.new()
var facing := Vector2.DOWN

var _zoom := 1
var _foot := Vector2.ZERO ## 발의 자리
var _window: Control ## 넘친 그림을 자르는 칸. 칸이 없으면 null


## headroom은 머리 장식이나 긴 무기가 들어갈 머리 위의 빈자리(도트).
func _init(look: Dictionary, zoom := 5, headroom := 0) -> void:
	custom_minimum_size = Vector2(36, 42 + headroom) * zoom
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_foot = Vector2(18, 41 + headroom) * zoom
	_zoom = zoom
	add_child(hero)
	set_look(look)


## 둘레의 여백 spill까지만 그린다. 날개나 큰 무기로 폭이 넘치는 스킨이면 most까지 넓히고, 그래도 넘치면 줄인다.
func enclose(spill := Vector2.ZERO, most := 0.0) -> void:
	if hero.costume:
		var wide := maxf(custom_minimum_size.x, minf(ceilf(hero.drawn().size.x * hero.scale.x), most))
		_foot.x += (wide - custom_minimum_size.x) / 2.0
		custom_minimum_size.x = wide
	_window = Control.new()
	_window.clip_contents = true
	_window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_window.position = -spill
	_window.size = custom_minimum_size + spill * 2.0
	add_child(_window)
	hero.reparent(_window, false)
	_fit()


func set_look(look: Dictionary) -> void:
	hero.set_look(look)
	_fit()


## 칸에 들어갈 때까지 줄인다. 한 배로도 넘치면 도트가 뭉개지지 않게 더 줄이지 않고 칸의 끝에서 자른다.
func _fit() -> void:
	hero.set_zoom(_zoom)
	if _window and hero.costume:
		var need := hero.drawn()
		var room_up := _foot.y - _window.position.y
		while hero.scale.x > 1.0 and (need.size.x * hero.scale.x > _window.size.x or -need.position.y * hero.scale.x > room_up):
			hero.scale -= Vector2.ONE * STEP
	_place()


## 한쪽으로 긴 그림은 잘리지 않게 옆으로 옮긴다.
func _place() -> void:
	hero.position = _foot
	if _window == null:
		return
	hero.position -= _window.position
	if hero.costume.is_empty():
		return
	var need := hero.drawn()
	var left := -need.position.x * hero.scale.x
	var right := _window.size.x - need.end.x * hero.scale.x
	hero.position.x = roundf((left + right) / 2.0 if left > right else clampf(hero.position.x, left, right))


func _process(delta: float) -> void:
	hero.animate(facing, false, delta)
	_place()

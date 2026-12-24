class_name InkPuddles
extends Node2D
## 먹물 아야오가 뱉은 먹물 웅덩이. 밟고 있는 동안 느려지기만 하고 다치지는 않는다.

const SHEET := preload("res://assets/effects/ink_puddle.png")
const RADIUS := 24.0
const TIME := 3.0
const FADE := 0.5

var _puddles: Array[Dictionary] = [] ## {at, left, flip}


func _init() -> void:
	z_index = -6


func add(at: Vector2) -> void:
	_puddles.append({"at": at, "left": TIME, "flip": randf() < 0.5})
	queue_redraw()


func clear() -> void:
	_puddles.clear()
	queue_redraw()


func step(delta: float, player: Player) -> void:
	if _puddles.is_empty():
		return
	for puddle in _puddles:
		puddle.left -= delta
		if puddle.at.distance_to(player.position) <= RADIUS:
			player.ink()
	_puddles = _puddles.filter(func(puddle): return puddle.left > 0.0)
	queue_redraw()


func _draw() -> void:
	var size := SHEET.get_size()
	for puddle in _puddles:
		var way := -1.0 if puddle.flip else 1.0
		draw_set_transform(puddle.at.round(), 0.0, Vector2(way, 1.0))
		draw_texture(SHEET, -size / 2.0, Color(1, 1, 1, minf(puddle.left / FADE, 1.0)))

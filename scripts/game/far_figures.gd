class_name FarFigures
extends Node2D
## 시야 밖에서도 보이는 적과 소환된 아군을 어둠 위의 공격 예고보다 앞에 한 번 더 그린다.
## 그래서 공격 예고는 어디에서나 캐릭터의 밑에 깔린다.

var _danger: Danger
var _enemies: Array[Enemy]
var _summons: Array[Summon]
var _drawn := false


func _init(danger: Danger, enemies: Array[Enemy], summons: Array[Summon]) -> void:
	_danger = danger
	_enemies = enemies
	_summons = summons


func _process(_delta: float) -> void:
	var busy := _danger.is_busy()
	if busy or _drawn:
		queue_redraw()
	_drawn = busy


func _draw() -> void:
	if not _danger.is_busy():
		return
	var figures: Array[Node2D] = []
	figures.append_array(_enemies.filter(func(enemy): return (enemy.always_seen or enemy.revealed) and enemy.is_visible_in_tree()))
	figures.append_array(_summons)
	figures.sort_custom(func(a, b): return a.position.y < b.position.y)
	for figure in figures:
		for s: Sprite2D in figure.figure() if figure is Enemy else figure.hero.parts():
			if s.is_visible_in_tree():
				draw_sprite(self, s, s.modulate * s.self_modulate * (s.get_parent() as CanvasItem).modulate)


## 다른 노드의 그림을 canvas에 같은 자리로 한 번 더 그린다.
static func draw_sprite(canvas: CanvasItem, s: Sprite2D, color: Color) -> void:
	var cell := s.texture.get_size() / Vector2(s.hframes, s.vframes)
	var at := s.global_position + s.offset - cell / 2.0
	var region := Rect2(Vector2(s.frame_coords) * cell, cell)
	canvas.draw_texture_rect_region(s.texture, Rect2(at, Vector2(-cell.x if s.flip_h else cell.x, cell.y)), region, color)

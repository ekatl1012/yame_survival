class_name BloodSight
extends CanvasLayer
## 짐승의 감각: 화면에 튄 피 너머로 보스 실라와 빨간 영역을 비춰 보인다.


var is_on := false

var _player: Player
var _enemies: Array[Enemy]
var _zones: DangerView
var _shapes := Node2D.new()


func _init(player: Player, danger: Danger, enemies: Array[Enemy]) -> void:
	layer = 0
	follow_viewport_enabled = true
	visible = false
	_player = player
	_enemies = enemies
	_zones = DangerView.new(danger)
	_zones.modulate.a = 0.75
	add_child(_zones)
	_shapes.draw.connect(_draw_shapes)
	add_child(_shapes)


func _process(_delta: float) -> void:
	visible = is_on and _player.passive("beast") > 0.0
	if visible:
		_shapes.queue_redraw()


func _draw_shapes() -> void:
	for enemy in _enemies:
		if enemy is BossSila:
			for s in enemy.figure():
				FarFigures.draw_sprite(_shapes, s, Color(1.0, 1.0, 1.0, 0.8))

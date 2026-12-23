class_name BeastSense
extends Node2D
## 짐승의 감각: 시야 바로 밖의 적을 어둠 위에 그림자로 보여준다.

const SHADE := preload("res://scripts/game/beast_sense.gdshader")

var _player: Player
var _enemies: Array[Enemy]
var _drawn := false


func _init(player: Player, enemies: Array[Enemy]) -> void:
	_player = player
	_enemies = enemies
	material = ShaderMaterial.new()
	material.shader = SHADE


func _process(_delta: float) -> void:
	var is_on := _player.passive("beast") > 0.0
	if is_on or _drawn:
		queue_redraw()
	_drawn = is_on


func _draw() -> void:
	if _player.passive("beast") <= 0.0:
		return
	var sight := _player.sight()
	for enemy in _enemies:
		var away := enemy.position.distance_to(_player.position)
		if away > sight and away <= sight * Balance.BEAST_REACH and not enemy.is_thing:
			for s in enemy.figure():
				FarFigures.draw_sprite(self, s, Color.WHITE)

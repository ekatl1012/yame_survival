class_name MoonFloor
extends Sprite2D
## 감춰진 달의 이면이 펼쳐진 동안 플레이어의 발밑에 깔리는 달의 뒷면.

const PROF := preload("res://assets/effects/prof_moon_floor.png") ## 유키노 - [ 교수 ]의 자주색이 섞인 달
const RADIUS := 96.0 ## 그림 속 달의 반지름(px)

var is_kept := func() -> bool: return _player.terra.domain_left > 0.0 ## 아직 펼쳐져 있는지

var _player: Player
var _time := 0.0


func _init(player: Player) -> void:
	_player = player
	texture = PROF if player.hero.costume == "yukino_prof" else preload("res://assets/effects/moon_floor.png")
	z_index = -4
	modulate.a = 0.0


func _process(delta: float) -> void:
	_time += delta
	position = _player.position
	scale = Vector2.ONE * _player.sight() / RADIUS * minf(0.4 + _time * 2.0, 1.0)
	var is_open: bool = is_kept.call() and not _player.dead
	modulate.a = move_toward(modulate.a, 0.85 if is_open else 0.0, delta * 4.0)
	if not is_open and modulate.a <= 0.0:
		queue_free()

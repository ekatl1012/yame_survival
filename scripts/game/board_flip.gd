class_name BoardFlip
extends Node2D
## 판 뒤집기의 마지막: 체스판이 뒤집히며 화면 밖으로 날아가고, 체스 말들이 나뒹군다.

signal slammed ## 판이 화면 밖 어딘가에 쾅 부딪혔다.

const BOARD := "res://assets/sprites/chessboard.png"
const TOYS := preload("res://assets/sprites/chess_toys.png")
const TOY_COUNT := 6
const TOY_SIZE := 14.0
const TIME := 1.1
const GRAVITY := 520.0

var _board: Texture2D = load(BOARD)
var _age := 0.0
var _half: Vector2
var _toys: Array[Dictionary] = []
var _slammed := false


func _init(area: Rect2) -> void:
	position = area.get_center()
	_half = area.size / 2.0
	for i in 40:
		var at := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _half
		_toys.append({"at": at, "speed": Vector2(at.x * 0.9, randf_range(-360, -160)), "spin": randf_range(-9, 9), "kind": randi() % TOY_COUNT})


func _process(delta: float) -> void:
	_age += delta
	for toy in _toys:
		toy.speed.y += GRAVITY * delta
		toy.at += toy.speed * delta
	if _age >= TIME and not _slammed:
		_slammed = true
		slammed.emit()
	if _age >= TIME * 2.0:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var t := minf(_age / TIME, 1.0)
	if t < 1.0:
		# 앞뒤로 돌면서 오른쪽 위로 날아간다.
		var fold := cos(t * TAU * 1.25)
		draw_set_transform(Vector2(_half.x * 2.4, -_half.y * 2.2) * t * t, t * 1.2, Vector2(1.0 - 0.3 * t, fold if absf(fold) > 0.04 else 0.04))
		draw_texture_rect(_board, Rect2(-_half, _half * 2.0), false, Color.WHITE if fold > 0.0 else Color(0.35, 0.3, 0.32))
	for toy in _toys:
		draw_set_transform(toy.at.round(), snappedf(toy.spin * _age, PI / 8), Vector2.ONE * 2.0)
		draw_texture_rect_region(TOYS, Rect2(-TOY_SIZE / 2, -TOY_SIZE / 2, TOY_SIZE, TOY_SIZE), Rect2(toy.kind * TOY_SIZE, 0, TOY_SIZE, TOY_SIZE))

class_name Rook
extends Piece
## 룩: 느리지만 단단하다. 맞을수록 굳음이 쌓여 둘레를 크게 내려친다.

const ROAD_LENGTH := 4
const ROAD_WARNING := 1.0
const JAB_WARNING := 0.6
const STONE_WARNING := 1.5
const HARDEN_MAX := 5
const TAKEN_MULT := 0.8 ## 거성
const DEALT_MULT := 1.1
const CASTLING_REACH := 2
const CASTLING_HP := 0.3

var _harden := 0
var _castled := false


func _init(wave: int) -> void:
	super("rook", wave, preload("res://assets/sprites/walk_piece_rook.png"), true)


func chase(target: Fighter, delta: float) -> void:
	if not _castled:
		_try_castling()
	super(target, delta)


func _walk_ways() -> Array[Vector2i]:
	return Board.ORTHOGONAL


func _can_reach(goal: Vector2i) -> bool:
	return _harden >= HARDEN_MAX or goal in _around(false) or goal in _best_road(Board.ORTHOGONAL, ROAD_LENGTH, goal)


func _think(target: Fighter) -> void:
	var goal := Board.cell_of(target.position)
	if _harden >= HARDEN_MAX:
		_harden = 0
		queue_redraw()
		_attack(_around(true), STONE_WARNING, _land.bind(2, 2.0, true))
		return
	var near := _around(false)
	if goal in near:
		_attack(near, JAB_WARNING, _land.bind(5, 0.5, false))
		return
	var road := _best_road(Board.ORTHOGONAL, ROAD_LENGTH, goal)
	if road.is_empty():
		return
	_attack(road, ROAD_WARNING, func(fighters: Array[Fighter]):
		_go(road[-1] if board.is_free(road[-1]) else board.nearest_free(Board.center(road[-1])), 0.0)
		_land(fighters, 1, 3.0, false))


## 선 자리와 상하좌우. corners가 true면 둘레 3×3칸
func _around(corners: bool) -> Array[Vector2i]:
	var cells: Array[Vector2i] = [cell]
	for way in Board.ORTHOGONAL + (Board.DIAGONAL if corners else [] as Array[Vector2i]):
		cells.append(cell + way)
	return cells


## 단순하고도 무식하게: 보호막을 두른 플레이어는 다치지 않는다. 스톤 클러스트 스트라이크만 예외.
func _land(fighters: Array[Fighter], count: int, ratio: float, is_stone: bool) -> void:
	for fighter in fighters:
		if not is_stone and fighter == player and player.shield > 0.0:
			noted.emit("막음")
			continue
		fighter.take_damage(dice(count, damage * ratio) * DEALT_MULT, self)


## 캐슬링: 다친 기물과 한 번 자리를 바꿔 대신 막는다.
func _try_castling() -> void:
	for piece: Piece in board.pieces():
		if piece == self or piece.hp >= piece.max_hp * CASTLING_HP or Board.distance(piece.cell, cell) > CASTLING_REACH:
			continue
		_castled = true
		noted.emit("캐슬링")
		var here := cell
		var there := piece.cell
		danger.clear(self)
		danger.clear(piece)
		board.leave(self)
		piece._go(here, 0.0)
		_go(there, 0.0)
		return


func reduce(amount: float) -> float:
	return amount * TAKEN_MULT


func hit(amount: float, push: Vector2) -> bool:
	_harden = mini(_harden + 1, HARDEN_MAX)
	if _harden == HARDEN_MAX:
		_wait = 0.0
	queue_redraw()
	return super(amount, push)


## 굳음: 몸 둘레에 붙은 돌 조각 수로 보여준다.
func _draw() -> void:
	for i in _harden:
		var at := Vector2(-14 + i * 7, -48 + absi(i - 2) * 2)
		draw_rect(Rect2(at + Vector2(-3, -3), Vector2(6, 6)), Color("1a1220"))
		draw_rect(Rect2(at + Vector2(-2, -2), Vector2(4, 4)), Color("a39a8c"))
		draw_rect(Rect2(at + Vector2(-2, -2), Vector2(3, 1)), Color("e0d8c8"))

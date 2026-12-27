class_name Board
extends RefCounted
## 체스판: 칸의 위치와, 어느 칸에 어느 기물이 서 있는지. 한 칸에는 기물이 하나만 선다.

const CELL := 42.0
const SKILL_CELL := 48.0 ## 플레이어의 스킬과 아이템이 "둘레 3×3칸"을 셀 때 쓰는 칸. 체스판의 칸과 따로 둔다.
const ARENA := Vector2i(9, 9) ## 보스전 무대의 칸
const ORTHOGONAL: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const DIAGONAL: Array[Vector2i] = [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1)]

var is_walled: Callable ## 그 자리를 구조물이 막고 있는지
var bounds := Rect2i() ## 비어 있으면 끝없이 이어진 판
var _cells := {} ## 칸 -> Piece


static func cell_of(at: Vector2, side := CELL) -> Vector2i:
	return Vector2i((at / side).floor())


static func center(cell: Vector2i, side := CELL) -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * side


static func rect(cell: Vector2i) -> Rect2:
	return Rect2(Vector2(cell) * CELL, Vector2(CELL, CELL))


static func is_black(cell: Vector2i) -> bool:
	return posmod(cell.x + cell.y, 2) == 1


## 가로, 세로, 대각선을 모두 1로 세는 거리
static func distance(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


## 플레이어의 스킬이 at이 든 칸에서 reach칸까지 닿을 때 spot도 맞는지
static func in_block(at: Vector2, spot: Vector2, reach := 1) -> bool:
	return distance(cell_of(at, SKILL_CELL), cell_of(spot, SKILL_CELL)) <= reach


func contains(cell: Vector2i) -> bool:
	return not bounds.has_area() or bounds.has_point(cell)


func area() -> Rect2:
	return Rect2(Vector2(bounds.position) * CELL, Vector2(bounds.size) * CELL)


func cells() -> Array[Vector2i]:
	var all: Array[Vector2i] = []
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			all.append(Vector2i(x, y))
	return all


## 판 안에 있는 칸만 남긴다.
func inside(list: Array[Vector2i]) -> Array[Vector2i]:
	return list.filter(contains)


func is_free(cell: Vector2i) -> bool:
	return contains(cell) and not _cells.has(cell) and not (is_walled.is_valid() and is_walled.call(center(cell) + Piece.FOOT))


func pieces() -> Array:
	return _cells.values()


func take(piece: Piece, cell: Vector2i) -> void:
	leave(piece)
	_cells[cell] = piece


func leave(piece: Piece) -> void:
	var at = _cells.find_key(piece)
	if at != null:
		_cells.erase(at)


## 가장 가까운 빈칸
func nearest_free(at: Vector2) -> Vector2i:
	var middle := cell_of(at)
	if bounds.has_area():
		middle = middle.clamp(bounds.position, bounds.end - Vector2i.ONE)
	for reach in 40:
		var best := middle
		var shortest := INF
		for y in range(-reach, reach + 1):
			for x in range(-reach, reach + 1):
				var cell := middle + Vector2i(x, y)
				if maxi(absi(x), absi(y)) == reach and is_free(cell) and center(cell).distance_to(at) < shortest:
					best = cell
					shortest = center(cell).distance_to(at)
		if shortest < INF:
			return best
	return middle


## from에서 way로 빈칸만 따라 최대 length칸까지 갈 수 있는 길
func path(from: Vector2i, way: Vector2i, length: int) -> Array[Vector2i]:
	var road: Array[Vector2i] = []
	for i in range(1, length + 1):
		if not is_free(from + way * i):
			break
		road.append(from + way * i)
	return road

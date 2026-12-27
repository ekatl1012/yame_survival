class_name Pawn
extends Piece
## 폰: 곧게 한 칸씩 걷고, 검과 망치는 대각선 앞을, 창은 곧은 앞을 친다.

const TEXTURES := {
	"sword": preload("res://assets/sprites/walk_pawn_sword.png"),
	"spear": preload("res://assets/sprites/walk_pawn_spear.png"),
	"hammer": preload("res://assets/sprites/walk_pawn_hammer.png"),
}
const WARNING := {"sword": 0.5, "spear": 0.6, "hammer": 0.9}
const CROWD_REACH := 2 ## 집단 행동이 닿는 칸 수

var kind: String


func _init(weapon: String, wave: int) -> void:
	super(weapon, wave, TEXTURES[weapon], true)
	kind = weapon


func _walk_ways() -> Array[Vector2i]:
	return Board.ORTHOGONAL


func _can_reach(goal: Vector2i) -> bool:
	return _shapes(cell).any(func(shape): return goal in shape)


func _think(target: Fighter) -> void:
	var goal := Board.cell_of(target.position)
	var shapes := _shapes(cell).filter(func(shape): return goal in shape)
	if not shapes.is_empty():
		_attack(shapes.pick_random(), WARNING[kind], _land)
		return
	var best := cell
	var shortest := INF
	for way in Board.ORTHOGONAL:
		var to := cell + way
		if not board.is_free(to) or to == goal:
			continue
		# 다음에 바로 칠 수 있는 칸을 먼저 고른다.
		var gap := Board.center(to).distance_to(target.position) + randf() * 4.0
		if _shapes(to).any(func(shape): return goal in shape):
			gap = randf()
		if gap < shortest:
			shortest = gap
			best = to
	if best == cell:
		return
	if walks:
		_walk_to(best)
	else:
		_go(best)


## from에 서서 칠 수 있는 모양들
func _shapes(from: Vector2i) -> Array:
	var shapes := []
	for way in Board.ORTHOGONAL:
		var side := Vector2i(way.y, way.x)
		match kind:
			"sword":
				shapes.append([from + way + side, from + way - side] as Array[Vector2i])
			"spear":
				shapes.append([from + way, from + way * 2] as Array[Vector2i])
	if kind == "hammer":
		for way in Board.DIAGONAL:
			var shape: Array[Vector2i] = [from + way]
			for near in Board.ORTHOGONAL:
				shape.append(from + way + near)
			shapes.append(shape)
	return shapes


func _land(fighters: Array[Fighter]) -> void:
	for fighter in fighters:
		match kind:
			"sword": fighter.take_damage(dice(1, damage * 2.0), self)
			"spear": fighter.take_damage(dice(5, damage * 0.4), self)
			"hammer": fighter.take_damage(dice(1, damage * 3.0), self)


## 양파상: 공격을 준비하는 동안에는 밀려나지 않는다.
func hit(amount: float, push: Vector2) -> bool:
	return super(amount, Vector2.ZERO if danger.left(self) > 0.0 else push)


## 집단 행동: 쓰러지면 가까운 폰 하나가 바로 행동한다.
func fall() -> void:
	super()
	var near := board.pieces().filter(func(piece): return piece is Pawn and Board.distance(piece.cell, cell) <= CROWD_REACH)
	if not near.is_empty():
		near.pick_random()._wait = 0.0

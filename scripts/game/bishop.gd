class_name Bishop
extends Piece
## 비숍: 숨어 있다가 대각선으로 미끄러지며 베고, 입힌 피해만큼 회복한다.

const ROAD_LENGTH := 3
const ROAD_WARNING := 0.6
const SPLIT_WARNING := 0.9
const SPLIT_REACH := 2
const SPLIT_INTERVAL := 8.0
const HIDDEN_ALPHA := 0.35
const EVEN_MULT := 1.5
const ODD_MULT := 0.7
const HEAL_RATIO := 0.5
const UNFOLD_TIME := 10.0 ## 피앙게토: 나온 뒤 전개를 얻기까지의 시간(초)
const UNFOLD_MULT := 1.25

var _split_wait := SPLIT_INTERVAL / 2.0
var _age := 0.0


func _init(wave: int) -> void:
	super("bishop", wave, preload("res://assets/sprites/walk_piece_bishop.png"), true)


func chase(target: Fighter, delta: float) -> void:
	_split_wait -= delta
	if _age < UNFOLD_TIME and _age + delta >= UNFOLD_TIME:
		noted.emit("전개")
	_age += delta
	super(target, delta)
	_sprite.self_modulate.a = HIDDEN_ALPHA if _sprite.frame not in [Pose.READY, Pose.STRIKE] else 1.0


func _walk_ways() -> Array[Vector2i]:
	return Board.DIAGONAL


func _can_reach(goal: Vector2i) -> bool:
	return goal in _best_road(Board.DIAGONAL, ROAD_LENGTH, goal)


func _think(target: Fighter) -> void:
	var goal := Board.cell_of(target.position)
	var split := _split_cells()
	if _split_wait <= 0.0 and goal in split:
		_split_wait = SPLIT_INTERVAL
		_attack(split, SPLIT_WARNING, _land.bind(1, 2.5))
		return
	var road := _best_road(Board.DIAGONAL, ROAD_LENGTH, goal)
	if road.is_empty():
		return
	_attack(road, ROAD_WARNING, func(fighters: Array[Fighter]):
		_go(road[-1] if board.is_free(road[-1]) else board.nearest_free(Board.center(road[-1])), 0.0)
		_land(fighters, 4, 0.5))


## 좌우로 갈라 내려찍기: 선 자리와 X자로 두 칸씩
func _split_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = [cell]
	for way in Board.DIAGONAL:
		for i in range(1, SPLIT_REACH + 1):
			cells.append(cell + way * i)
	return cells


func _land(fighters: Array[Fighter], count: int, ratio: float) -> void:
	for fighter in fighters:
		var rolled := dice(count, damage * ratio)
		var amount := rolled * (EVEN_MULT if rolled % 2 == 0 else ODD_MULT) * (UNFOLD_MULT if _age >= UNFOLD_TIME else 1.0)
		if fighter.take_damage(amount, self):
			hp = minf(hp + amount * HEAL_RATIO, max_hp)

class_name Knight
extends Piece
## 나이트: L자로 뛰어내리며 친다. 빗나가면 창으로 한 번 더 찌른다.

const JUMPS: Array[Vector2i] = [
	Vector2i(1, -2), Vector2i(2, -1), Vector2i(2, 1), Vector2i(1, 2),
	Vector2i(-1, 2), Vector2i(-2, 1), Vector2i(-2, -1), Vector2i(-1, -2),
]
const LAND_WARNING := 0.6
const LEAP_TIME := 0.25
const LEAP_HEIGHT := 34.0
const SPEAR_WARNING := 0.5
const SPEAR_REACH := 2
const MISS_REACH := 3 ## 빗나갔을 때 상대가 이 칸 수보다 멀면 찌르지 않는다.
const MISS_RATIO := 0.5
const FAST := 156.0 ## 플레이어가 이만큼 빠르면 가장 자주 뛴다.
const SLOW := 39.0
const FAST_INTERVAL := 0.9
const SLOW_INTERVAL := 1.5

var _landing := Vector2i.ZERO
var _leaping := false


func _init(wave: int) -> void:
	super("knight", wave, preload("res://assets/sprites/piece_knight.png"))
	sure_ratio = Balance.KNIGHT_SURE_RATIO


func chase(target: Fighter, delta: float) -> void:
	# 기마 행진: 플레이어가 빠를수록 자주 뛴다.
	_interval = lerpf(SLOW_INTERVAL, FAST_INTERVAL, clampf(inverse_lerp(SLOW, FAST, player.move_speed()), 0.0, 1.0))
	var left := danger.left(self)
	if _leaping and left <= 0.0:
		_leaping = false
	elif _leaping and left <= LEAP_TIME and knockback == Vector2.ZERO and _move <= 0.0:
		_leaping = false
		_go(_landing if board.is_free(_landing) else board.nearest_free(Board.center(_landing)), LEAP_HEIGHT, left)
	super(target, delta)


func _think(target: Fighter) -> void:
	var goal := Board.cell_of(target.position)
	for way in Board.ORTHOGONAL:
		if goal in _spear_cells(way):
			_spear(way, 1.0)
			return
	var shortest := INF
	for jump in JUMPS:
		var gap := Board.center(cell + jump).distance_to(target.position)
		if board.is_free(cell + jump) and gap < shortest:
			shortest = gap
			_landing = cell + jump
	if shortest < INF:
		_leaping = true
		_attack([_landing], LAND_WARNING, _land.bind(target))


func _land(fighters: Array[Fighter], target: Fighter) -> void:
	for fighter in fighters:
		fighter.take_damage(dice(1, damage * 2.0), self)
	if not fighters.is_empty() or not is_instance_valid(target):
		return
	var gap := Board.cell_of(target.position) - cell
	if maxi(absi(gap.x), absi(gap.y)) <= MISS_REACH and gap != Vector2i.ZERO:
		_spear(Vector2i(signi(gap.x), 0) if absi(gap.x) >= absi(gap.y) else Vector2i(0, signi(gap.y)), MISS_RATIO)


func _spear_cells(way: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for i in range(1, SPEAR_REACH + 1):
		cells.append(cell + way * i)
	return cells


## 스피어 바이 스피어
func _spear(way: Vector2i, ratio: float) -> void:
	_attack(_spear_cells(way), SPEAR_WARNING, func(fighters: Array[Fighter]):
		for fighter in fighters:
			fighter.take_damage(maxi(dice(1, damage * 3.0) - dice(1, damage), 1) * ratio, self))

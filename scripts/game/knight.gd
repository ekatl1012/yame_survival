class_name Knight
extends Piece
## 나이트: L자로 뛰어올라, 내려앉는 칸만 친다.

const JUMPS: Array[Vector2i] = [
	Vector2i(1, -2), Vector2i(2, -1), Vector2i(2, 1), Vector2i(1, 2),
	Vector2i(-1, 2), Vector2i(-2, 1), Vector2i(-2, -1), Vector2i(-1, -2),
]
const LAND_WARNING := 0.6
const NEAR := 5 ## 상대가 이 칸 수 안에 있으면 몇 번 뛰어야 닿는지 세어 본다.
const FAR_JUMP := 1000.0
const LEAP_TIME := 0.25
const LEAP_HEIGHT := 34.0
const FAST := 156.0 ## 플레이어가 이만큼 빠르면 가장 자주 뛴다.
const SLOW := 39.0
const FAST_INTERVAL := 0.9
const SLOW_INTERVAL := 1.5

static var _steps := {} ## 떨어진 칸 -> 닿기까지 뛰어야 하는 횟수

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
	var shortest := INF
	for jump in JUMPS:
		var gap := _jumps_left(goal - cell - jump) * FAR_JUMP + Board.center(cell + jump).distance_to(target.position)
		if board.is_free(cell + jump) and gap < shortest:
			shortest = gap
			_landing = cell + jump
	if shortest < INF:
		_leaping = true
		_attack([_landing], LAND_WARNING, _land)


func _land(fighters: Array[Fighter]) -> void:
	for fighter in fighters:
		fighter.take_damage(dice(1, damage * 2.0), self)


## 그만큼 떨어진 칸에 내려앉으려면 몇 번 더 뛰어야 하는지. 바로 옆 칸에서 맴돌지 않게 한다.
static func _jumps_left(gap: Vector2i) -> int:
	if _steps.is_empty():
		var edge: Array[Vector2i] = [Vector2i.ZERO]
		_steps[Vector2i.ZERO] = 0
		while not edge.is_empty():
			var from: Vector2i = edge.pop_front()
			for jump in JUMPS:
				var to := from + jump
				if not _steps.has(to) and maxi(absi(to.x), absi(to.y)) <= NEAR:
					_steps[to] = _steps[from] + 1
					edge.append(to)
	return _steps.get(gap, NEAR)

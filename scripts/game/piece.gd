class_name Piece
extends Enemy
## 체스 기물 몹의 공통 동작. 칸에서 칸으로만 움직이고, 정해진 간격마다 한 번씩 행동한다.
## 피스 사무소의 거리에서는(walks) 나이트 말고는 제 기물의 방향으로 걸어서 다가온다.

enum Pose { IDLE, READY, STRIKE }

const PIECE_SHADOW := preload("res://assets/sprites/piece_shadow.png")
const FOOT := Vector2(0, 14) ## 칸의 가운데에서 발까지
const SLIDE_SPEED := 420.0
const HOP := 5.0 ## 한 칸씩 걸을 때 들리는 높이
const POSE_BODY := 44.0 ## 그림의 위에서 발밑까지의 도트 수
const WALK_BODY := 47.0 ## 걷는 장면이 함께 든 그림에서의 도트 수
const WALK_FRAMES := 6 ## 걷는 장면은 자세 셋의 뒤에 이어진다.
const WALK_STEP := 0.1 ## 걷는 장면 하나의 시간(초)
const WALK_PACE := 0.85 ## 걷는 빠르기. 들개의 배수
const STRIKE_TIME := 0.2 ## 내려친 자세로 서 있는 시간(초)

var cell := Vector2i.ZERO
var board: Board
var player: Player
var walks := false ## 칸을 튀어 다니지 않고 걸어서 움직인다.

var _interval := 1.0
var _stun_cut := 0.0 ## 기절 시간이 줄어드는 비율
var _wait := 0.0 ## 다음 행동까지 남은 시간(초)
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _move := 0.0 ## 움직임이 끝날 때까지 남은 시간(초)
var _move_total := 1.0
var _hop := 0.0
var _strike_left := 0.0
var _is_walking := false ## 지금의 움직임이 걸음인지
var _walk_time := 0.0


func _init(kind: String, wave: int, texture: Texture2D, can_walk := false) -> void:
	var data := Balance.piece_stats(kind, wave)
	super(data, texture, Pose.size() + (WALK_FRAMES if can_walk else 0), PIECE_SHADOW)
	_sprite.offset = Vector2(0, 2 - (WALK_BODY if can_walk else POSE_BODY) + texture.get_height() / 2.0)
	_interval = data.interval
	_stun_cut = data.stun_cut
	_wait = randf_range(0.3, 1.0) * _interval
	on_board = true


## 판의 at 칸에 선다.
func enter(new_board: Board, at: Vector2i, new_player: Player) -> void:
	board = new_board
	player = new_player
	cell = at
	board.take(self, cell)
	position = Board.center(cell) + FOOT


## 지금 할 행동을 고른다.
func _think(_target: Fighter) -> void:
	pass


## 걸어서 갈 수 있는 방향. 비어 있으면 걷지 않는다.
func _walk_ways() -> Array[Vector2i]:
	return []


## 지금 선 자리에서 칠 수 있는지
func _can_reach(_goal: Vector2i) -> bool:
	return true


func chase(target: Fighter, delta: float) -> void:
	var can_act := _tick(delta)
	_strike_left = maxf(_strike_left - delta, 0.0)
	_sprite.frame = Pose.STRIKE if _strike_left > 0.0 else Pose.READY if danger.left(self) > 0.0 else Pose.IDLE
	if can_act:
		_wait -= delta * pace() * haste
	if _is_walking and knockback != Vector2.ZERO: # 밀리면 걸음을 멈춘다.
		_is_walking = false
		_move = 0.0
	if _move > 0.0:
		if not _is_walking:
			_slide(delta)
		elif can_act:
			_walk(delta)
		return
	if knockback != Vector2.ZERO:
		_drift(delta)
		return
	if not can_act or danger.left(self) > 0.0:
		return
	if walks and _strike_left <= 0.0 and not _can_reach(Board.cell_of(target.position)) and _step_toward(target):
		return
	if _wait <= 0.0:
		_wait = _interval
		_think(target)


## 상대에게 가까워지는 옆 칸으로 걷기 시작한다. 그런 칸이 없으면 false
func _step_toward(target: Fighter) -> bool:
	var best := cell
	var shortest := Board.center(cell).distance_to(target.position)
	for way in _walk_ways():
		var gap := Board.center(cell + way).distance_to(target.position)
		if gap < shortest and board.is_free(cell + way) and cell + way != Board.cell_of(target.position):
			shortest = gap
			best = cell + way
	if best == cell:
		return false
	_walk_to(best)
	return true


func _walk_to(to: Vector2i) -> void:
	_go(to, 0.0, Board.center(cell).distance_to(Board.center(to)) / (speed * WALK_PACE))
	_is_walking = true
	if absf(_to.x - _from.x) > 1.0:
		_sprite.flip_h = _to.x > _from.x # 그림은 왼쪽을 본다.


func _walk(delta: float) -> void:
	_slide(delta * pace())
	_walk_time += delta * pace()
	_sprite.frame = Pose.size() + int(_walk_time / WALK_STEP) % WALK_FRAMES


func _slide(delta: float) -> void:
	_move = maxf(_move - delta, 0.0)
	var t := 1.0 - _move / _move_total
	position = _from.lerp(_to, t)
	_sprite.position.y = -sin(t * PI) * _hop
	knockback = Vector2.ZERO


## 밀려난다. 멈추면 가장 가까운 빈칸에 서고, 원래 칸에서 벗어났으면 준비하던 공격을 놓친다.
func _drift(delta: float) -> void:
	position += knockback * delta
	knockback = knockback.move_toward(Vector2.ZERO, FRICTION * delta)
	if knockback != Vector2.ZERO:
		return
	if Board.cell_of(position - FOOT) == cell:
		_go(cell, 0.0)
		return
	danger.clear(self)
	board.leave(self)
	_go(board.nearest_free(position - FOOT), 0.0)


## 그 칸으로 미끄러진다. hop은 가는 동안 들리는 높이.
func _go(to: Vector2i, hop := HOP, time := 0.0) -> void:
	_is_walking = false
	cell = to
	board.take(self, cell)
	_from = position
	_to = Board.center(cell) + FOOT
	_hop = hop
	_move_total = time if time > 0.0 else maxf(_from.distance_to(_to) / SLIDE_SPEED, 0.05)
	_move = _move_total


## 칸들을 예고하고, 때가 되면 land(맞은 우리 편 목록)를 부른다.
func _attack(cells: Array[Vector2i], time: float, land: Callable) -> void:
	danger.warn(self, board.inside(cells), time / haste, func(fighters: Array[Fighter]):
		_strike_left = STRIKE_TIME
		land.call(fighters))


## 주사위 count개를 굴린 합. sides는 한 개의 가장 큰 눈.
static func dice(count: int, sides: float) -> int:
	var sum := 0
	for i in count:
		sum += randi_range(1, maxi(roundi(sides), 1))
	return sum


## 여러 방향의 길 가운데 상대를 지나거나 상대에게 가장 가까워지는 길. 갈 곳이 없으면 비어 있다.
func _best_road(ways: Array[Vector2i], length: int, goal: Vector2i) -> Array[Vector2i]:
	var best: Array[Vector2i] = []
	var shortest := INF
	for way in ways:
		var road := board.path(cell, way, length)
		while not road.is_empty():
			var gap := Board.center(road[-1]).distance_to(Board.center(goal))
			if goal in road:
				gap = -1.0 / (1.0 + gap)
			if gap < shortest:
				shortest = gap
				best = road.duplicate()
			road.pop_back()
	return best


func stun(time: float) -> void:
	super(time * (1.0 - _stun_cut))


func fall() -> void:
	super()
	board.leave(self)

class_name Piece
extends Enemy
## 체스 기물 몹의 공통 동작. 칸에서 칸으로만 움직이고, 정해진 간격마다 한 번씩 행동한다.

enum Pose { IDLE, READY, STRIKE }

const PIECE_SHADOW := preload("res://assets/sprites/piece_shadow.png")
const FOOT := Vector2(0, 14) ## 칸의 가운데에서 발까지
const SLIDE_SPEED := 420.0
const HOP := 5.0 ## 한 칸씩 걸을 때 들리는 높이
const STRIKE_TIME := 0.2 ## 내려친 자세로 서 있는 시간(초)

var cell := Vector2i.ZERO
var board: Board
var player: Player

var _interval := 1.0
var _stun_cut := 0.0 ## 기절 시간이 줄어드는 비율
var _wait := 0.0 ## 다음 행동까지 남은 시간(초)
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _move := 0.0 ## 움직임이 끝날 때까지 남은 시간(초)
var _move_total := 1.0
var _hop := 0.0
var _strike_left := 0.0


func _init(kind: String, wave: int, texture: Texture2D) -> void:
	var data := Balance.piece_stats(kind, wave)
	super(data, texture, Pose.size(), PIECE_SHADOW)
	_sprite.offset = Vector2(0, 2 - texture.get_height() / 2.0)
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


func chase(target: Fighter, delta: float) -> void:
	var can_act := _tick(delta)
	_strike_left = maxf(_strike_left - delta, 0.0)
	_sprite.frame = Pose.STRIKE if _strike_left > 0.0 else Pose.READY if danger.left(self) > 0.0 else Pose.IDLE
	if can_act:
		_wait -= delta * pace() * haste
	if _move > 0.0:
		_slide(delta)
		return
	if knockback != Vector2.ZERO:
		_drift(delta)
		return
	if can_act and danger.left(self) <= 0.0 and _wait <= 0.0:
		_wait = _interval
		_think(target)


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

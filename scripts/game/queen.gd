class_name Queen
extends Boss
## 보스: 퀸. 기물을 4번 내보내고(1막), 판으로 내려와 싸우다가(2막), 체스판을 뒤엎는다(3막).
## 판 위에서는 2×2칸을 차지하고, cell은 그 왼쪽 위 칸이다.

signal charge_broken ## 기물이 하나 줄었다.
signal descended ## 판으로 내려왔다.
signal flipping ## 판 뒤집기를 시작했다.
signal last_warning ## 판 전체가 터지기 직전의 예고

enum Act { CHILDREN, STUNNED, DUEL, FLIP }

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_queen.png")
const STUN_MOVE := "stun" ## 흐트러진 동안 되풀이하는 줄
const STUN_STEP := 0.12
const SIZE := 2
const CHARGES := 4
## 기물이 4, 3, 2, 1개 남았을 때 내보내는 몹과 봉인하는 스킬 칸의 수
const CHILDREN := [
	{"kinds": {"sword": 3, "spear": 3, "hammer": 2}, "sealed": 3},
	{"kinds": {"knight": 2}, "sealed": 2},
	{"kinds": {"bishop": 2}, "sealed": 1},
	{"kinds": {"rook": 2}, "sealed": 0},
]
const CALL_DELAY := 1.6 ## 기물이 줄고 다음 몹이 나오기까지의 시간(초)
const STUN_TIME := 10.0
const HP := 0.8 ## 기물 네 무리를 먼저 쓰러뜨려야 해서 다른 보스보다 낮다.
const DAMAGE := 0.6 ## 최대 체력에 비례하는 공격이 따로 있어 다른 보스보다 낮다.
const MOVE_INTERVAL := 2.0
const MOVE_WARNING := 0.8
const MOVE_LENGTH := 5
const MOVE_TIME := 0.18
const ROAD_INTERVAL := 8.0
const ROAD_WARNING := 1.2
const FLIP_DELAY := 1.0
const FLIP_WARNING := 1.5
const FLIP_RATIO := 0.2 ## 최대 체력에서 깎는 비율
const LAST_WARNING := 4.0
const LAST_RATIO := 0.8
const SAFE_COUNT := 4
const SAFE_REACH := 2 ## 안전한 칸 하나는 플레이어에게서 이 칸 수 안에 나온다.

const STORM_INTERVAL := 7.0
const STORM_WARNING := 1.3
const STORM_REACH := 3 ## 어전 대국이 플레이어 둘레 몇 칸까지 터지는지

var act := Act.CHILDREN
var crushed: Array[Fighter] = [] ## 마지막 판 뒤집기에 맞은 사람들
var charges := CHARGES
var sealed: Array[String] = [] ## 대국: 지금 봉인된 스킬 칸
var cell := Vector2i.ZERO

var _board: Board
var _player: Player
var _call: Callable ## 몹의 종류 목록을 받아 판에 내보낸다.
var _call_wait := CALL_DELAY
var _called := false
var _stun_left := 0.0
var _move_wait := 0.0
var _road_wait := ROAD_INTERVAL
var _storm_wait := 3.0 ## 시련에서만 쓰는 어전 대국
var _tempo := Trials.boss("tempo") if Trials.active() != "" else 1.0
var _rest := Trials.boss("tempo") if Trials.active() != "" else 1.0 ## 다음 공격까지 쉬는 시간의 배수
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _move := 0.0
var _time := 0.0
var _motion := BossMotion.new(MOVES, ["glide", "road", "tap", "tap2", "flip", STUN_MOVE])
var _next_move := "" ## 앞 동작을 거둔 뒤에 이어서 준비할 동작
var _next_left := 0.0 ## 그 공격이 떨어질 때까지(초)


func _init(wave: int, board: Board, player: Player, call_children: Callable) -> void:
	super(wave, preload("res://assets/sprites/queen.png"), 2, preload("res://assets/sprites/queen_shadow.png"))
	title = "퀸"
	max_hp *= HP
	hp = max_hp
	damage *= DAMAGE
	if Trials.active() == "":
		_rest = 1.0 / Balance.boss_quick(wave)
		_tempo = Balance.boss_tempo(wave)
	_board = board
	_player = player
	_call = call_children
	_sprite.offset = Vector2(0, 6 - _sprite.texture.get_height() / 2.0)
	_sprite.visible = false # 모습은 이어지는 동작이 대신 그린다.
	add_child(_motion)
	visible = false
	_seal()


## 보스전 내내 매 프레임 부른다. alone은 내보낸 몹이 모두 쓰러졌는지.
func step(delta: float, alone: bool) -> void:
	_time += delta
	var can_act := _tick(delta)
	match act:
		Act.CHILDREN:
			_step_children(delta, alone)
		Act.STUNNED:
			_sprite.position.x = roundf(sin(_time * 40.0)) if _time < 0.4 else 0.0
			_stun_left -= delta
			if _stun_left <= 0.0:
				act = Act.DUEL
		Act.DUEL:
			_road_wait -= delta * pace()
			_move_wait -= delta * pace()
			_storm_wait -= delta * pace()
			if _move > 0.0:
				_move = maxf(_move - delta, 0.0)
				position = _from.lerp(_to, 1.0 - _move / MOVE_TIME)
			elif can_act and not is_held("no_core") and not is_held("locked") and danger.left(self) <= 0.0 and not _player.is_hidden():
				_duel()
	_sprite.frame = 1 if act == Act.STUNNED or act == Act.FLIP else 0
	# 뒤에 선 플레이어가 가려지지 않게 비쳐 보인다.
	var behind := absf(_player.position.x - position.x) < 50.0 and _player.position.y < position.y and _player.position.y > position.y - 100.0
	_sprite.self_modulate.a = 0.5 if behind else 1.0
	if act == Act.STUNNED:
		_sprite.modulate = _sprite.modulate * Color(1.0, 0.85, 0.5)
	_show_motion(delta)


## 어둠 위에 한 번 더 그릴 때에도 지금 보이는 그림을 쓴다.
func figure() -> Array[Sprite2D]:
	return [_motion]


## time초 뒤에 떨어질 공격의 동작을 준비한다. 앞의 동작을 하고 있으면 끝까지 보여 준 뒤에 시작한다.
func _prepare(move: String, time: float) -> void:
	_next_move = move
	_next_left = time


func _drop_motion() -> void:
	_next_move = ""
	_motion.stop()


## 맞은 빛, 떨림, 비침은 본래 그림에서 그대로 옮겨 온다.
func _show_motion(delta: float) -> void:
	_next_left -= delta
	if _next_move != "" and not _motion.is_acting():
		_motion.wind(_next_move, _next_left)
		_next_move = ""
	_motion.step(delta, _move > 0.0)
	_motion.modulate = _sprite.modulate
	_motion.self_modulate = _sprite.self_modulate
	_motion.position = _sprite.position
	if act == Act.STUNNED or act == Act.FLIP and not _motion.is_acting():
		_motion.frame_coords = Vector2i(int(_time / STUN_STEP) % BossMotion.COLUMNS, _motion.moves.find(STUN_MOVE))


# --- 1막. 나의 아이들 ---

func _step_children(delta: float, alone: bool) -> void:
	if _called:
		if alone:
			_called = false
			_call_wait = CALL_DELAY
			charges -= 1
			_seal()
			charge_broken.emit()
			if charges == 0:
				_descend()
		return
	_call_wait -= delta
	if _call_wait > 0.0:
		return
	_called = true
	var kinds: Array[String] = []
	var group: Dictionary = CHILDREN[CHARGES - charges].kinds
	for kind: String in group:
		for i in group[kind]:
			kinds.append(kind)
	_call.call(kinds)


func _seal() -> void:
	sealed.assign(["skill_q", "skill_e", "skill_r"])
	sealed.shuffle()
	var count: int = CHILDREN[CHARGES - charges].sealed if charges > 0 else 0
	if charges == 3 and _player.office.all_together(): # 조감: 기물 3에서는 봉인되지 않는다.
		count = 0
	sealed.resize(count)


## 판의 위쪽 가운데로 내려와 잠시 흐트러진다.
func _descend() -> void:
	act = Act.STUNNED
	_stun_left = STUN_TIME
	_time = 0.0
	cell = _board.bounds.position + Vector2i(3, 1)
	position = _foot(cell)
	visible = true
	descended.emit()


func stagger_left() -> float:
	return _stun_left if act == Act.STUNNED else 0.0


# --- 2막. 퀸과의 대결 ---

func _duel() -> void:
	if Trials.active() != "" and _storm_wait <= 0.0:
		_storm_wait = STORM_INTERVAL
		_storm()
	elif _road_wait <= 0.0:
		_road_wait = ROAD_INTERVAL * _rest
		var cells := _block(cell)
		for way in Board.ORTHOGONAL + Board.DIAGONAL:
			_add_road(cells, way, _board.bounds.size.x)
		_prepare("road", ROAD_WARNING * _tempo)
		danger.warn(self, cells, ROAD_WARNING * _tempo, _land.bind(4.0))
	elif _move_wait <= 0.0:
		_move_wait = MOVE_INTERVAL * _rest
		var best := cell
		var best_way := Vector2i.ZERO
		var best_length := 0
		for way in Board.ORTHOGONAL + Board.DIAGONAL:
			for length in range(1, MOVE_LENGTH + 1):
				if not _fits(cell + way * length):
					break
				if best_length == 0 or _middle(cell + way * length).distance_to(_player.position) < _middle(best).distance_to(_player.position):
					best = cell + way * length
					best_way = way
					best_length = length
		var cells: Array[Vector2i] = []
		_add_road(cells, best_way, best_length)
		_prepare("glide", MOVE_WARNING * _tempo)
		danger.warn(self, cells, MOVE_WARNING * _tempo, func(fighters: Array[Fighter]):
			cell = best
			_from = position
			_to = _foot(cell)
			_move = MOVE_TIME
			_land(fighters, 3.0))


## 어전 대국(시련): 플레이어 둘레의 검은 칸과 흰 칸이 번갈아 네 번 터진다. 그동안 퀸은 서 있다.
func _storm() -> void:
	noted.emit("어전 대국")
	_storm_turn(0)


func _storm_turn(turn: int) -> void:
	var here := Board.cell_of(_player.position)
	var is_black := Board.is_black(here) # 늘 플레이어가 선 색이 먼저 터진다.
	var cells: Array[Vector2i] = _board.cells().filter(func(at): return Board.distance(at, here) <= STORM_REACH and Board.is_black(at) == is_black)
	_prepare("tap2" if turn % 2 else "tap", STORM_WARNING * _tempo)
	danger.warn(self, cells, STORM_WARNING * _tempo, func(fighters: Array[Fighter]):
		_land(fighters, 2.5)
		if turn < 3 and act == Act.DUEL:
			_storm_turn(turn + 1))


func _land(fighters: Array[Fighter], ratio: float) -> void:
	_motion.land()
	for fighter in fighters:
		fighter.take_damage(Piece.dice(1, damage * heft(ratio)), self)


## 퀸이 at 칸에 섰을 때 차지하는 칸들
func _block(at: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y in SIZE:
		for x in SIZE:
			cells.append(at + Vector2i(x, y))
	return cells


func _fits(at: Vector2i) -> bool:
	return _block(at).all(_board.contains)


## 퀸이 way로 length칸 움직이며 지나는 칸들을 cells에 더한다.
func _add_road(cells: Array[Vector2i], way: Vector2i, length: int) -> void:
	for i in range(1, length + 1):
		for at in _block(cell + way * i):
			if _board.contains(at) and at not in cells:
				cells.append(at)


func _middle(at: Vector2i) -> Vector2:
	return Vector2(at + Vector2i.ONE) * Board.CELL


func _foot(at: Vector2i) -> Vector2:
	return _middle(at) + Vector2(0, Board.CELL - 12.0)


# --- 3막. 받아들일 수 없는 ---

func can_be_hit() -> bool:
	return act == Act.STUNNED or act == Act.DUEL


func hit(amount: float, _push: Vector2) -> bool:
	return super(amount, Vector2.ZERO)


func lose(amount: float) -> bool:
	if super(amount):
		hp = 1.0
		act = Act.FLIP
		danger.clear(self)
		_drop_motion()
		flipping.emit()
		_flip()
	return false # 판 뒤집기가 끝날 때까지 쓰러지지 않는다.


## 검은 칸, 흰 칸, 판 전체 순서로 터진다.
func _flip() -> void:
	await get_tree().create_timer(FLIP_DELAY, false).timeout
	var black: Array[Vector2i] = _board.cells().filter(Board.is_black)
	_prepare("flip", FLIP_WARNING * _tempo)
	danger.warn(self, black, FLIP_WARNING * _tempo, func(first: Array[Fighter]):
		_crush(first, FLIP_RATIO)
		var white: Array[Vector2i] = _board.cells().filter(func(at): return not Board.is_black(at))
		_prepare("flip", FLIP_WARNING * _tempo)
		danger.warn(self, white, FLIP_WARNING * _tempo, func(second: Array[Fighter]):
			_crush(second, FLIP_RATIO)
			_warn_last()))


func _warn_last() -> void:
	var safe := _safe_cells()
	last_warning.emit()
	_prepare("flip", LAST_WARNING * _tempo)
	danger.warn(self, _board.cells().filter(func(at): return at not in safe), LAST_WARNING * _tempo, func(fighters: Array[Fighter]):
		crushed = fighters.filter(func(f): return not _is_flip_proof(f))
		_crush(crushed, LAST_RATIO)
		fallen.emit(_player in crushed), safe)


func _crush(fighters: Array[Fighter], ratio: float) -> void:
	_motion.land()
	for fighter in fighters.filter(func(f): return not _is_flip_proof(f)):
		fighter.take_sure_damage(fighter.stats.max_hp() * ratio * (Feats.hurt_from(self) if fighter == _player else 1.0)) # 업적의 보상은 내 것만 안다.


## 이음: 여섯 명을 모두 열면 판 뒤집기에 다치지 않는다.
func _is_flip_proof(fighter: Fighter) -> bool:
	return fighter is Player and fighter.office.all_together()


func _safe_cells() -> Array[Vector2i]:
	var all := _board.cells()
	all.shuffle()
	var here := Board.cell_of(_player.position)
	var safe: Array[Vector2i] = []
	for at in all:
		if at != here and Board.distance(at, here) <= SAFE_REACH:
			safe.append(at)
			break
	for at in all:
		if safe.size() < SAFE_COUNT and safe.all(func(other): return Board.distance(at, other) > SAFE_REACH):
			safe.append(at)
	return safe


# --- 몸 ---

func body() -> Array[Vector2]:
	var points: Array[Vector2] = []
	for y in [-72.0, -50.0, -28.0, -6.0]:
		for x in [-26.0, 0.0, 26.0]:
			points.append(position + Vector2(x, y))
	return points


## 기절은 준비하던 공격을 끊지만, 판 뒤집기는 끊지 못한다.
func stun(time: float) -> void:
	if act == Act.DUEL:
		_drop_motion()
		super(time)

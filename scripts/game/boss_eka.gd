class_name BossEka
extends OfficeBoss
## 에카: 붙잡아 끌어당기고, 체력이 줄 때마다 백조들이 무대를 가로지른다.

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_eka.png")
const BOND_INTERVAL := 12.0
const THREAD_TIME := 1.0
const SWAN_LINES: Array[float] = [0.75, 0.5, 0.25]
const SWANS := 6
const SWAN_GAP := 0.5
const LANE := 48.0
const BLEED := 0.3

var _bond_wait := BOND_INTERVAL * 0.6
var _thread := 0.0 ## 푸른 실이 따라오는 남은 시간
var _swans_left: Array[float] = SWAN_LINES.duplicate()
var _swan_ready := false
var _line := Node2D.new()


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	_set_motion(MOVES, BossMotion.ROWS.eka)
	_skills = [_whip, _grasp]
	_line.top_level = true
	_line.z_index = 1
	_line.draw.connect(_draw_thread)
	add_child(_line)


func _passive_step(delta: float) -> void:
	_bond_wait -= delta
	while not _swans_left.is_empty() and hp < max_hp * _swans_left[0]:
		_swans_left.pop_front()
		_swan_ready = true
	if _thread > 0.0:
		_thread -= delta
		_busy = 0.1
		if _thread <= 0.0:
			_cut_thread()
	_line.queue_redraw()


func _use_gimmick() -> bool:
	if _swan_ready:
		_swan_ready = false
		_brothers()
		return true
	if _bond_wait <= 0.0:
		_bond_wait = BOND_INTERVAL
		_thread = THREAD_TIME
		_act("bond", THREAD_TIME) # 실이 끊기고 칼이 떨어질 때까지 치켜든 채 멈춰 있는다.
		noted.emit("인연의 검")
		return true
	return false


func hit(amount: float, push: Vector2) -> bool:
	var is_down := super(amount, push)
	var mate := duo.other(self) if duo else null
	if mate and not is_down:
		mate.assist(self)
	return is_down


func _bleed(fighter: Fighter) -> void:
	if fighter == _player:
		_player.add_bleed(_player.beside_blow(damage * BLEED), 5.0 if second else 3.0)


func _whip() -> void:
	var way := _aim()
	_act("whip", 0.7)
	_warn(DangerShape.arc(position, way, 112.0, deg_to_rad(74)), 0.7, 1.5,
			func(): _effects.play("whip", position + CHEST, way.angle(), 1.6), _bleed)


func _grasp() -> void:
	var way := _aim()
	var from := position
	var to := from + way * 210.0
	_act("grasp", 0.8)
	_warn(DangerShape.line(from, to, 13.0), 0.8, 2.0, func(): _show_line("grasp", from, to, 138.0), func(fighter: Fighter):
		if fighter == _player:
			var gap := position + way * 24.0 - _player.position
			_player.dash(gap, 0.2))


func _cut_thread() -> void:
	var from := position
	var ends := _across(from, _aim())
	var to := ends[1]
	_warn(DangerShape.line(from, to, 18.0), 0.8, 4.0, func(): _show_line("bond", from, to, 129.0), _bleed)


## 엘리야의 오빠들: 백조 여섯 마리가 한 줄씩 차례로 지나간다.
func _brothers() -> void:
	noted.emit("엘리야의 오빠들")
	_act("swan", 0.8)
	var lanes: Array[Vector2i] = [] ## (방향, 줄 번호). 방향 0은 가로, 1은 세로
	for axis in 2:
		var picks := range(int(_area.size.x / LANE))
		picks.shuffle()
		for i in SWANS / 2:
			lanes.append(Vector2i(axis, picks[i]))
	lanes.shuffle()
	for i in lanes.size():
		_after(i * SWAN_GAP, _swan.bind(lanes[i], i % 2 == 0))


func _swan(lane: Vector2i, forward: bool) -> void:
	var way := Vector2.RIGHT if lane.x == 0 else Vector2.DOWN
	var from := _area.position + way.orthogonal().abs() * (lane.y + 0.5) * LANE
	var to := from + way * _area.size.x
	if not forward:
		var swap := from
		from = to
		to = swap
	_warn(DangerShape.line(from, to, LANE / 2.0 - 2.0), 0.8, 2.0, func():
		_motion.strike("swan" if forward else "swan2")
		_effects.fly("swan", from, from.direction_to(to), _area.size.x, 0.5))


func _stop() -> void:
	super()
	_thread = 0.0
	_line.queue_redraw()


func _draw_thread() -> void:
	if _thread <= 0.0:
		return
	var from := position + CHEST
	var to := _player.position + Vector2(0, -9)
	for i in 60:
		var t := i / 59.0
		var sway := sin(t * 12.0 + _time * 9.0) * 5.0 * sin(t * PI)
		_line.draw_rect(Rect2((from.lerp(to, t) + from.direction_to(to).orthogonal() * sway).round(), Vector2(2, 2)), Color("3f8cff"))


# --- 시련 ---

func _trial_skills() -> Array[Callable]:
	return [_turn_whip, _cygnets]


## 앞을 베고 곧바로 돌아서서 뒤를 벤다. 옆으로 빠지거나, 앞을 친 뒤 앞으로 파고들어야 한다.
func _turn_whip() -> void:
	var way := _aim()
	_act("whip", 0.7)
	for i in 2:
		var side := way if i == 0 else -way
		_after(i * 0.55, func(): _warn(DangerShape.arc(position, side, 112.0, deg_to_rad(82)), 0.7, 1.8, func():
			if absf(side.x) > 0.05:
				_sprite.flip_h = side.x < 0.0
			_motion.strike("whip2" if i else "whip")
			_effects.play("whip", position + CHEST, side.angle(), 1.6), _bleed))


## 플레이어가 선 가로줄과 세로줄로 백조가 함께 지나가고, 이어서 그 양옆의 줄로 지나간다.
func _cygnets() -> void:
	noted.emit("엘리야의 오빠들")
	_act("swan", 0.8)
	var here := Vector2i(((_player.position - _area.position) / LANE).floor())
	var count := int(_area.size.x / LANE)
	for turn in 2:
		_after(turn * 0.7, func():
			for step: int in ([0] if turn == 0 else [-1, 1]):
				if here.y + step in range(count):
					_swan(Vector2i(0, here.y + step), step >= 0)
				if here.x + step in range(count):
					_swan(Vector2i(1, here.x + step), step >= 0))

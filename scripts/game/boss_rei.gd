class_name BossRei
extends OfficeBoss
## 키리사키 레이: 약점을 찾아 가르고, 기능을 막고, 개성을 잘라 낸다. 잘린 개성은 잠깐 뒤에 돌아온다.

signal shaken(power: float)
signal flashed(color: Color, time: float, power: float)

const MOVES := preload("res://assets/sprites/move_rei.png")
const TWIN_TIME := 0.6
const TWIN_GAP := 0.3
const TWIN_RADIUS := 76.0
const TWIN_ANGLE := 44.0
const TWIN_TURN := 24.0 ## 두 베기가 엇갈리는 각도
const STAB_TIME := 0.7
const STAB := Vector2(190, 8) ## 길이, 폭의 절반
const EXPOSE_TIME := 6.0
const EXPOSE_HITS := 3 ## 시련에서 약점을 가리려면 레이를 때려야 하는 횟수
const BODY_TIME := 1.2
const BODY_RADIUS := 118.0
const BODY_RADIUS_TRIAL := 90.0
const BODY_MORE := 1.3
const BLOCK_TIME := 1.1
const BLOCK_RADIUS := 82.0
const BLOCK_RADIUS_TRIAL := 64.0
const BLOCK_LAST := 4.0
const THROW_TIME := 0.7
const THROW := Vector2(230, 8)
const THROW_TURN := 30.0
const THROW_BACK := 0.5
const LINES := 3
const LINE_TIME := 1.0
const LINE_GAP := 0.3
const LINE_HALF := 8.0
const SUTURE := 0.6
const QUIRK_TIME := 1.3
const QUIRK := Vector2(300, 23)
const QUIRK_EVERY := 18.0
const QUIRK_LAST := 9.0
const LEAD := 0.22 ## 투시: 이만큼 앞서 움직일 자리를 노린다.
const WATCH_LINE := 0.75
const PERFECT_LINE := 0.25
const PERFECT_GAP := 1.0
const PERFECT_HALF := 18.0
const PERFECT_STUN := 3.0
const SCORN := 0.1 ## 약자 멸시: 약해진 나에게 더하는 피해와, 그 피해에서 되찾는 비율
const SCORN_CAP := 0.005
const LAST_LINE := 0.1
const ALLY_TIME := 0.7 ## 제어를 잃은 아군이 나를 칠 때까지
## 시련
const CELL_FIRST := 1.7
const CELL_TIME := 1.5
const CELL_ROUNDS := 3
const CELL_SAFE := 3
const BLIND_EVERY := 6.0
const BLIND_TIME := 0.85
const BLIND_HALF := 7.0
const DRAWN := 80.0 ## 베는 그림에 그려진 반지름

var _floor := ReiFloor.new()
var _icon := Sprite2D.new() ## 머리 위에 보여줄, 이번에 잘라 낼 것
var _quirk_wait := 7.0
var _blind_wait := BLIND_EVERY
var _has_perfect := false
var _perfect_hits := 0


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 58.0
	skill_interval = 1.5
	_skills = [_twin, _stab, _body, _block, _throw, _lines]
	_set_motion(MOVES, ["twin", "twin2", "stab", "body", "block", "throw", "catch", "lines", "lines2", "quirk"])
	_icon.position = Vector2(0, -74)
	_icon.scale = Vector2.ONE * 1.5
	_icon.hide()
	add_child(_floor)
	add_child(_icon)


func _trial_skills() -> Array[Callable]:
	return [_cross, _diagram]


## 투시: 체력이 75% 아래면 내가 움직이는 쪽을 앞서 노린다.
func _target() -> Vector2:
	var is_walking := Input.get_vector("move_left", "move_right", "move_up", "move_down") != Vector2.ZERO
	if hp >= max_hp * WATCH_LINE or not is_walking:
		return _player.position
	return _player.position + _player.facing * _player.move_speed() * LEAD


func _way_to(at: Vector2) -> Vector2:
	var way := position.direction_to(at)
	return way if way != Vector2.ZERO else Vector2.DOWN


# --- 기술 ---

## 쌍검술: 다가서서 엇갈려 두 번 벤다.
func _twin() -> void:
	noted.emit("쌍검술")
	if position.distance_to(_player.position) > 62.0:
		_dash(_player.position - _aim() * 50.0, 360.0)
	_after(0.14, func():
		var from := position
		var way := _aim()
		_act("twin", TWIN_TIME)
		for i in 2:
			var ray := way.rotated(deg_to_rad(TWIN_TURN) * (1.0 if i == 0 else -1.0))
			_warn(DangerShape.arc(from, ray, TWIN_RADIUS, deg_to_rad(TWIN_ANGLE)), TWIN_TIME + i * TWIN_GAP, 1.4,
					func():
						_motion.strike("twin2" if i else "twin")
						_effects.play("twin_blades", from + CHEST, ray.angle(), TWIN_RADIUS / 64.0, false, i == 1)))


## 약점 식별: 가는 띠를 따라 찔러 들어온다. 맞으면 약점이 드러난다.
func _stab() -> void:
	noted.emit("약점 식별")
	_act("stab", STAB_TIME)
	var from := position
	var way := _way_to(_target())
	_warn(DangerShape.line(from, from + way * STAB.x, STAB.y), STAB_TIME, 1.5, func():
		_effects.play("rei_stab", from + CHEST, way.angle(), STAB.x / 160.0)
		_dash(from + way * STAB.x * 0.8, 900.0), func(fighter: Fighter):
		if fighter == _player:
			_player.rei.expose(EXPOSE_TIME, EXPOSE_HITS if trial else 0))


## 육체 절단: 앞쪽 반원을 크게 가른다.
func _body() -> void:
	noted.emit("육체 절단")
	_act("body", BODY_TIME)
	var from := position
	var way := _aim()
	var radius := BODY_RADIUS_TRIAL if trial else BODY_RADIUS
	_warn(DangerShape.arc(from, way, radius, PI / 2.0), BODY_TIME, 3.0 * (BODY_MORE if _player.rei.exposed_left > 0.0 else 1.0), func():
		_effects.play("body_cut", from + CHEST, way.angle(), radius / DRAWN)
		shaken.emit(5.0))


## 기능 차단: 레이를 둘러싼 원. 맞으면 약하고 느려진다.
func _block() -> void:
	noted.emit("기능 차단")
	_act("block", BLOCK_TIME)
	var from := position
	var radius := BLOCK_RADIUS_TRIAL if trial else BLOCK_RADIUS
	_warn_circle(from, radius, BLOCK_TIME, 1.4, func(): _effects.play("func_block", from + CHEST, 0.0, radius / Balance.BLOCK_DRAWN), func(fighter: Fighter):
		if fighter == _player:
			_player.rei.block(BLOCK_LAST))


## 칼 던지기: 하나는 나에게, 하나는 비스듬히. 칼은 같은 길로 돌아온다.
func _throw() -> void:
	noted.emit("칼 던지기")
	_act("throw", THROW_TIME)
	var from := position
	var way := _way_to(_target())
	for turn: float in [0.0, THROW_TURN * [-1.0, 1.0].pick_random()]:
		var ray := way.rotated(deg_to_rad(turn))
		var to := from + ray * THROW.x
		_warn(DangerShape.line(from, to, THROW.y), THROW_TIME, 1.5, func():
			_effects.fly("rei_sword", from + CHEST * 0.5, ray, THROW.x, 0.16)
			_floor.swords.append({"at": to, "angle": ray.angle()})
			_warn(DangerShape.line(to, from, THROW.y), THROW_BACK / tempo, 1.5, func():
				_floor.swords.clear()
				_motion.strike("catch")
				_effects.fly("rei_sword", to + CHEST * 0.5, -ray, THROW.x, 0.16)))


## 절개선: 무대를 가로지르는 세 줄이 차례로 터진다. 시련에서는 거꾸로 한 번 더 터진다.
func _lines() -> void:
	noted.emit("절개선")
	_act("lines", LINE_TIME)
	var turn := randf() * PI
	var cuts: Array = []
	for i in LINES:
		cuts.append(_across(_target(), Vector2.from_angle(turn + PI * i / LINES)))
		_slit(cuts[i], LINE_TIME + i * LINE_GAP, "lines2" if i % 2 else "lines")
	if not trial:
		return
	for i in LINES:
		var ends: Array = cuts[LINES - 1 - i]
		_after(LINE_TIME + i * LINE_GAP * 2.0, _slit.bind(ends, SUTURE / tempo + LINE_GAP, "lines2" if i % 2 else "lines"))


## move는 줄이 터지는 순간의 동작
func _slit(ends: Array, time: float, move: String) -> void:
	_warn(DangerShape.line(ends[0], ends[1], LINE_HALF), time, 1.6, func():
		_motion.strike(move)
		_show_slit(ends, 1.0))


func _show_slit(ends: Array, width: float) -> void:
	var from: Vector2 = ends[0]
	_effects.line(from, from.direction_to(ends[1]), from.distance_to(ends[1]), Rei.PINK)
	for i in 3:
		_effects.play("incision", from.lerp(ends[1], (i + 1) / 4.0), from.angle_to_point(ends[1]), width)


# --- 개성 절단 ---

func _show_icon(kind: String, time: float) -> void:
	_icon.texture = Rei.CUT_ICONS[kind]
	_icon.show()
	_after(time, _icon.hide)


## 맞은 우리 편의 개성을 잘라 낸다.
func _sever(fighter: Fighter, kind: String) -> void:
	if fighter != _player:
		return
	_player.rei.suffer(kind)
	if not _player.rei.is_cut(kind):
		return
	noted.emit(Rei.CUT_NAMES[kind])
	if kind == "control":
		for i in 2:
			_after((i * (ALLY_TIME + 0.3) + 0.1) / tempo, _turn_allies)


## 제어 절단: 소환된 아군들이 나를 친다. 아군끼리는 다치지 않는다.
func _turn_allies() -> void:
	for ally in _player.allies:
		var from := ally.position
		var way := from.direction_to(_player.position)
		if ally.dead or way == Vector2.ZERO:
			continue
		danger.warn_shape(self, DangerShape.line(from, from + way * 90.0, 7.0), ALLY_TIME, func(fighters: Array[Fighter]):
			_effects.line(from + CHEST * 0.5, way, 90.0, Color("d8d8e0"))
			if _player in fighters:
				_player.take_damage(Piece.dice(1, damage), self))


func _quirk() -> void:
	noted.emit("개성 절단")
	var kind: String = Rei.CUTS.pick_random()
	var from := position
	var way := _way_to(_target())
	_show_icon(kind, QUIRK_TIME)
	_warn_quirk(from, from + way * QUIRK.x, QUIRK.y, QUIRK_TIME, _sever.bind(kind))


func _warn_quirk(from: Vector2, to: Vector2, half: float, time: float, after: Callable) -> void:
	_act("quirk", time)
	_warn(DangerShape.line(from, to, half), time, 2.2, func():
		_motion.strike("quirk")
		_effects.play("quirk_line", from.lerp(to, 0.5), from.angle_to_point(to), from.distance_to(to) / 300.0)
		shaken.emit(4.0), after)


## 완벽한 집도: 네 방향에서 하나씩 잘라 낸다. 모두 피하면 레이가 기절한다.
func _perfect() -> void:
	noted.emit("완벽한 집도")
	flashed.emit(Rei.PINK, 0.4, 0.4)
	_perfect_hits = 0
	var kinds := Rei.CUTS.duplicate()
	kinds.shuffle()
	var turn := randf() * PI
	for i in kinds.size():
		_after(i * PERFECT_GAP, func():
			var ends := _across(_player.position, Vector2.from_angle(turn + PI * i / 4.0))
			_show_icon(kinds[i], PERFECT_GAP - 0.05)
			_warn_quirk(ends[i % 2], ends[1 - i % 2], PERFECT_HALF, PERFECT_GAP, func(fighter: Fighter):
				if fighter == _player:
					_perfect_hits += 1
				_sever(fighter, kinds[i])))
	_after(kinds.size() * PERFECT_GAP + 0.2, func():
		if _perfect_hits == 0:
			noted.emit("집도 실패")
			stun(PERFECT_STUN))


func _use_gimmick() -> bool:
	if hp < max_hp * PERFECT_LINE and not _has_perfect:
		_has_perfect = true
		_perfect()
		return true
	if _quirk_wait <= 0.0 and ills.no_core <= 0.0:
		_quirk_wait = QUIRK_LAST if trial and hp < max_hp * LAST_LINE else QUIRK_EVERY
		_quirk()
		return true
	return false


# --- 멸시의 시련 ---

## 교차 절제: 서로 다른 개성 절단 두 줄이 X자로 겹친다. 효과는 하나만 걸린다.
func _cross() -> void:
	noted.emit("교차 절제")
	var at := _target()
	var turn := randf_range(0.4, PI / 2.0 - 0.4)
	var kinds := Rei.CUTS.duplicate()
	kinds.shuffle()
	var is_done := [false]
	_show_icon(kinds[0], QUIRK_TIME)
	for i in 2:
		var ends := _across(at, Vector2.from_angle(turn if i == 0 else PI - turn))
		_warn_quirk(ends[0], ends[1], PERFECT_HALF, QUIRK_TIME, func(fighter: Fighter):
			if fighter == _player and not is_done[0]:
				is_done[0] = true
				_sever(fighter, kinds[i]))


## 해부도: 바닥이 아홉 칸으로 나뉘고 표시된 칸만 안전하다. 다음 칸이 미리 보인다.
func _diagram() -> void:
	if _player.rei.cut_left > 0.0: # 스킬이 잘려 있으면 쓰지 않는다.
		_lines()
		return
	noted.emit("해부도")
	var rounds: Array = [_first_cells()]
	for i in CELL_ROUNDS - 1:
		rounds.append(_next_cells(rounds[i]))
	var start := 0.0
	for i in CELL_ROUNDS:
		var time := CELL_FIRST if i == 0 else CELL_TIME
		_after(start / tempo, _cut_cells.bind(rounds[i], rounds[i + 1] if i + 1 < CELL_ROUNDS else [], time))
		start += time + 0.02


func _cut_cells(cells: Array, next: Array, time: float) -> void:
	_floor.safe.assign(cells.map(_cell_rect))
	_floor.next.assign(next.map(_cell_rect))
	_motion.wind("lines", time)
	var outline: Array[PackedVector2Array] = [_corners(_area)]
	for rect in _floor.safe:
		outline.append(_corners(rect))
	_warn(DangerShape.traced(outline, _area.get_center()), time / tempo, 2.0, func():
		_floor.safe.clear()
		shaken.emit(4.0)
		for i in 9:
			if i not in cells:
				_effects.play("incision", _cell_rect(i).get_center(), (i % 3 - 1) * 0.7 + 0.8, 1.8))


func _cell_rect(cell: int) -> Rect2:
	var size := _area.size / 3.0
	return Rect2(_area.position + size * Vector2(cell % 3, cell / 3), size)


func _corners(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])


func _touching(cell: int) -> Array:
	return range(9).filter(func(other): return absi(other % 3 - cell % 3) + absi(other / 3 - cell / 3) == 1)


## 처음에는 내가 선 칸의 바로 옆 칸 하나가 꼭 안전하다.
func _first_cells() -> Array:
	var spot := ((_player.position - _area.position) / (_area.size / 3.0)).floor().clamp(Vector2.ZERO, Vector2(2, 2))
	var here := int(spot.x) + int(spot.y) * 3
	var near := _touching(here)
	# 가장 가까운 변 너머의 칸
	near.sort_custom(func(a, b): return _cell_rect(a).get_center().distance_to(_player.position) < _cell_rect(b).get_center().distance_to(_player.position))
	var rest := range(9).filter(func(cell): return cell != here and cell != near[0])
	rest.shuffle()
	return [near[0]] + rest.slice(0, CELL_SAFE - 1)


## 지금의 안전한 칸마다 바로 옆에 다음 안전한 칸이 있게 고른다.
func _next_cells(cells: Array) -> Array:
	var chosen := []
	for cell: int in cells:
		var near := _touching(cell).filter(func(other): return other not in cells)
		if near.is_empty() or near.any(func(other): return other in chosen):
			continue
		chosen.append(near.pick_random())
	return chosen


## 사각의 칼: 시야 밖에서 칼이 날아든다.
func _blind_sword() -> void:
	var way := Vector2.from_angle(randf() * TAU)
	var reach := _player.sight() + 26.0
	var from := _player.position - way * reach
	_warn(DangerShape.line(from, from + way * reach * 2.0, BLIND_HALF), BLIND_TIME / tempo, 1.3,
			func(): _effects.fly("rei_sword", from + CHEST * 0.5, way, reach * 2.0, 0.2))


# --- 매 프레임 ---

func _passive_step(delta: float) -> void:
	_quirk_wait -= delta
	if not trial or hp >= max_hp * WATCH_LINE or in_gimmick or not _floor.safe.is_empty():
		return
	_blind_wait -= delta / Trials.boss("hurry")
	if _blind_wait <= 0.0:
		_blind_wait = BLIND_EVERY
		_blind_sword()


func _strike_down(fighters: Array[Fighter], ratio: float, show: Callable, after: Callable) -> void:
	var before := _player.hp
	super(fighters, ratio, show, after)
	var dealt := before - _player.hp
	if second and dealt > 0.0 and _player.is_low():
		hp = minf(hp + minf(dealt * SCORN, max_hp * SCORN_CAP), max_hp)


## 약자 멸시: 2막부터 체력이 절반 아래인 상대를 더 아프게 벤다.
func _against(fighter: Fighter) -> float:
	return 1.0 + SCORN if second and fighter == _player and _player.is_low() else 1.0


func _on_second() -> void:
	noted.emit("약자 멸시")
	flashed.emit(Rei.PINK, 0.3, 0.3)


func hit(amount: float, push: Vector2) -> bool:
	_player.rei.on_struck_back()
	return super(amount, push)


func _stop() -> void:
	super()
	_icon.hide()
	_floor.swords.clear()
	_floor.safe.clear()
	_floor.next.clear()


func _leave() -> void:
	_player.rei.clear()

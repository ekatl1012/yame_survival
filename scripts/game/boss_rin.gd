class_name BossRin
extends OfficeBoss
## 시로가네 린: 망으로 피할 길을 좁히고 빠른 단일기나 무거운 범위기를 잇는다. 기술마다 바닥에 쇳조각이 남는다.
## 망과 다음 기술 사이는 늘 NET_GAP 넘게 띄워, 피할 자리가 하나는 남게 한다.

signal shaken(power: float)
signal flashed(color: Color, time: float, power: float)
signal called(thing: Enemy, at: Vector2) ## 가짜를 무대에 세운다.

enum Kind { NET, SINGLE, HEAVY }

const MASKED := preload("res://assets/sprites/boss_rin_mask.png")
static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_rin.png")
static var MASKED_MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_rin_mask.png")
const IRON := Color("c4ccdc")
const TANGLE := 0.3 ## 거미줄에 걸리면 느려지는 비율
const TANGLE_TIME := 1.5
const RUST := 0.15 ## 쇳가루가 묻으면 느려지는 비율
const RUST_TIME := 6.0
const NET_GAP := 0.55 ## 망과 다음 기술 사이(초). 시련에서도 줄지 않는다.
const SHARDS := 12
const SHARDS_TRIAL := 18
## 거미줄
const WEB_RINGS: Array[float] = [13.0, 62.0, 118.0, 176.0]
const WEB_RINGS_SHIFTED: Array[float] = [13.0, 38.0, 90.0, 146.0, 176.0]
const WEB_SPOKES := 7
const WEB_HALF := 5.0 ## 줄의 폭의 절반
const WEB_HALF_TRIAL := 7.5
const WEB_TIME := 1.0
const WEB_TIME_TRIAL := 1.5 ## 시련에서는 줄이 굵고 두 번 이어지므로 더 오래 붉다.
const WEB_SECOND := 1.6 ## 시련의 두 번째 거미줄까지. 첫 번째가 터진 뒤에야 붉어진다.
const SPIN_TIME := 2.0
const SPIN := 0.22 ## 시련의 거미줄이 도는 빠르기(라디안/초)
## 철조망
const WIRE_WARN := 0.8
const WIRE_HALF := 4.0
const WIRE_TIME := 3.0
const WIRE_LEAST := 4
const DUST_RADIUS := 62.0
const DUST_WARN := 1.0
const DUST_WARN_TRIAL := 0.85 ## 이보다 짧으면 한가운데에서 걸어 나갈 수 없다.
## 빠른 단일기
const SPIKE_TIME := 0.45
const SPIKE_LOCK := 0.15 ## 방향을 굳힌 뒤 쏘기까지. 시련에서도 줄지 않는다.
const SPIKE_HALF := 5.0
const SPIKE_REACH := 260.0
const SPIKE_GAP := 0.3
const LEAD := 0.16 ## 쇳가루가 묻으면 이만큼 앞서 움직일 자리로 휜다.
const BEAD_TIME := 0.35
const BEAD_HALF := 4.5
const BOUNCES := 2
const RECALL_TIME := 1.0
const RECALL_HALF := 5.0
## 무거운 범위기
const CRUSH_TIME := 1.5
const CRUSH_RADIUS := 98.0
const CRUSH_RADIUS_TRIAL := 68.0
const RING_SPEED := 150.0
const RING_HALF := 6.0
const RING_REACH := 260.0
const RING_GAP := 34.0 ## 끊긴 틈의 절반(도)
const RING_TURN := 55.0 ## 틈이 플레이어 쪽에서 어긋나는 정도(도)
const RING_TURN_TRIAL := 36.0
const GIRDER_TIME := 1.2
const GIRDER := Vector2(92, 13) ## 길이의 절반, 폭의 절반
const GIRDER_WALL := 8.0
const GIRDER_STAY := 5.0
const SWEEP_TIME := 1.3
const SWEEP_RADIUS := 138.0
const SWEEP_RADIUS_TRIAL := 104.0
## 기만, 오만, 태만
const DECEIT_LINE := 0.75
const SLOTH_LINE := 0.25
const DOUBLES := 2
const DOUBLE_AWAY := 92.0
const DOUBLE_SHARDS := 4
const PRIDE := 0.8 ## 가면을 쓰면 기술 사이에 곱하는 값
const VEIL := 0.08
const VEIL_TRIAL := 0.12
const VEIL_TIME := 6.0
const VEIL_STUN := 3.0
const LAST_GIRDERS := 8
const LAST_GIRDERS_TRIAL := 12
const LAST_GAP := 0.5
## 합리의 시련
const PILE_EVERY := 5.0
const PILE := 2
const SWAP_EVERY := 10.0
const BROKEN_LINE := 0.1
const FENCE_LINE := 0.6
const FENCE := 0.866 ## 좁아진 무대의 한 변. 넓이는 4분의 3이 된다.
const FENCE_WARN := 1.6
const CAGE := Vector2(74, 56) ## 철골 우리의 처음 크기의 절반
const CAGE_LAST := Vector2(24, 20)
const CAGE_TIME := 7.0 ## 기본 공격의 쿨타임이 2초라서, 방금 휘둘렀어도 세 번 칠 수 있는 시간
const CAGE_HITS := 3
const PULL_WARN := 1.0
const PULL_TIME := 3.0
const PULL_SPEED := 36.0
const TOUCH_WAIT := 0.5

var doubles: Array[RinDouble] = []

var _floor := IronFloor.new(true)
var _queue: Array[Callable] = [] ## 이어서 쓸 기술
var _last_kind := Kind.HEAVY
var _aims: Array[Dictionary] = [] ## 겨누는 중인 사슬촉 {from, left, hand}
var _chains: Array[Dictionary] = [] ## 쏜 사슬 {points, left}
var _hands: Array[Dictionary] = [] ## 철조망의 붉은 자리
var _wire_left := 0.0
var _spin := {} ## 시련의 도는 거미줄 {web, hand, left, wait}
var _ring := {} ## 짓이기기의 고리 {at, r, gap, hand}
var _walls: Array[Dictionary] = [] ## 떨어진 철골 {from, to, left}
var _touch_waits := {} ## 사람 -> 다시 다칠 때까지
var _shield := 0.0
var _shield_full := 1.0
var _shield_left := 0.0
var _is_masked := false
var _has_deceived := false
var _is_slothful := false
var _pile_wait := PILE_EVERY
var _swap_wait := SWAP_EVERY
var _is_broken := false
var _fence := {}
var _has_fenced := false
var _cage := {} ## {center, half, side, hits, left}
var _has_caged := false
var _pull_left := 0.0


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 96.0
	skill_interval = 1.5
	_skills = [_web, _barbed, _dust, _spike, _beads, _recall, _crush, _girders, _sweep]
	add_child(_floor)
	_set_motion(MOVES, BossMotion.ROWS.rin)


func setup(player: Player, effects: Effects, area: Rect2) -> void:
	super(player, effects, area)
	if trial:
		_wear(true)


func _wear(on: bool) -> void:
	_is_masked = on
	_sprite.texture = MASKED if on else SHEETS.rin
	_motion.texture = MASKED_MOVES if on else MOVES


func status() -> String:
	return "%d" % ceili(_shield_left) if _shield > 0.0 else ""


func status_icon() -> String:
	return "iron_veil"


# --- 기술 고르기 ---

func _use_skill() -> void:
	if _use_gimmick():
		in_gimmick = true
		return
	if _queue.is_empty():
		_plan()
	var skill: Callable = _queue.pop_front()
	if is_locked(skill.get_method()):
		_wait = 0.5
		return
	var kind := _kind_of(skill)
	if kind == Kind.HEAVY and not _spin.is_empty(): # 도는 거미줄이 사라진 뒤에 떨어뜨린다.
		_queue.push_front(skill)
		_wait = 0.1
		return
	_last_kind = kind
	skill.call()
	if kind == Kind.NET:
		_wait = maxf(_wait, NET_GAP)
	elif not _queue.is_empty():
		_wait = minf(_wait, 0.3)


func _kind_of(skill: Callable) -> Kind:
	match skill.get_method():
		"_web", "_barbed", "_dust": return Kind.NET
		"_spike", "_beads", "_recall", "_double_spike": return Kind.SINGLE
	return Kind.HEAVY


## 다음에 쓸 기술을 정한다. 망 뒤에는 자주, 가면을 쓰면 늘 다른 기술을 잇는다.
func _plan() -> void:
	if not trial and not doubles.is_empty(): # 가짜와 섞여 있는 동안에는 쏜 자리로 들키지 않는 기술만 쓴다.
		_queue = [[_web, _dust].pick_random()]
		return
	var single: Callable = [_spike, _beads, _recall].pick_random()
	var heavy: Callable = [_crush, _girders, _sweep].pick_random()
	if trial and randf() < 0.2:
		heavy = _magnet
	if trial and second: # 망, 단일기, 무거운 범위기를 한 번에 잇는다.
		_queue = [[_web, _barbed, _dust].pick_random(), single, heavy]
		return
	var roll := randf()
	if roll > 0.45:
		var pick := single if roll < 0.75 else heavy
		_queue = [pick]
		if _last_kind == Kind.HEAVY and _kind_of(pick) == Kind.HEAVY:
			_queue = [single]
		return
	var net: Callable = [_web, _web, _barbed, _barbed, _dust].pick_random()
	_queue = [net]
	if trial and not doubles.is_empty():
		_queue.append(_double_spike)
	elif _is_masked or randf() < 0.6:
		_queue.append(_crush if net == _barbed else _spike if net == _web else single)


func _next_wait() -> float:
	return super() * (PRIDE if _is_masked or _is_broken else 1.0) * (PRIDE if _is_broken else 1.0)


# --- 쇳조각 ---

func _drop(at: Vector2) -> void:
	_floor.shards.append({"at": at.clamp(_area.position + Vector2(16, 26), _area.end - Vector2(16, 10)), "look": randi() % IronFloor.LOOKS})
	while _floor.shards.size() > (SHARDS_TRIAL if trial else SHARDS):
		_floor.shards.pop_front()


func _drop_around(at: Vector2, count: int, reach := 24.0) -> void:
	for i in count:
		_drop(at + Vector2.from_angle(TAU * i / count + randf()) * reach)


## 우리 편이 공격할 때마다 부른다. 닿은 쇳조각은 부서지고, 거기 묶인 철사도 끊어진다. 우리의 금 간 면도 친다.
func strike_iron(is_hit: Callable) -> void:
	for shard in _floor.shards.duplicate():
		if is_hit.call(shard.at + Vector2(0, -5)):
			_floor.shards.erase(shard)
			_effects.play("iron_break", shard.at + Vector2(0, -5))
			_cut_wires(shard.at)
	if not _cage.is_empty() and _cage_points().any(is_hit):
		_cage.hits += 1
		shaken.emit(2.0)
		_effects.play("iron_break", _cage_points()[2])
		if _cage.hits >= CAGE_HITS:
			_open_cage()


## 칠 수 있는 쇳조각과, 우리의 금 간 면
func iron_points() -> Array[Vector2]:
	var points: Array[Vector2] = []
	for shard in _floor.shards:
		points.append(shard.at + Vector2(0, -5))
	if not _cage.is_empty():
		points.append_array(_cage_points())
	return points


func _cut_wires(at: Vector2) -> void:
	for i in range(_hands.size() - 1, -1, -1):
		var wire := _floor.wires[i]
		if wire[0] == at or wire[1] == at:
			danger.remove_moving(_hands[i])
			_hands.remove_at(i)
			_floor.wires.remove_at(i)


# --- 망 ---

## 거미줄: 내 자리를 중심으로 조여든다. 줄 사이의 빈칸이 안전하다.
func _web() -> void:
	noted.emit("거미줄")
	_act("web", WEB_TIME_TRIAL / tempo if trial else WEB_TIME)
	var at := _player.position
	var turn := randf() * TAU
	_cast_web(at, turn, WEB_RINGS)
	if trial and _shield <= 0.0: # 두 번째는 빈칸이 어긋나고, 잠시 남아 돈다.
		_after(WEB_SECOND / tempo, func(): _cast_web(at, turn + PI / WEB_SPOKES, WEB_RINGS_SHIFTED, true))


func _cast_web(at: Vector2, turn: float, rings: Array[float], spins := false) -> void:
	var web := {"at": at, "turn": turn, "rings": rings, "spokes": WEB_SPOKES, "left": 0.4}
	_warn(_web_shape(web), WEB_TIME_TRIAL / tempo if trial else WEB_TIME, 1.7, func():
		shaken.emit(3.0)
		_floor.webs.append(web)
		if spins:
			_start_spin(web), func(fighter: Fighter):
		if fighter == _player:
			_player.tangled_left = TANGLE_TIME)


## 원에서 빈칸들을 도려낸 모양. 바깥쪽 빈칸일수록 넓다.
func _web_shape(web: Dictionary) -> DangerShape:
	var half := WEB_HALF_TRIAL if trial else WEB_HALF
	var most: float = web.rings[-1] + half
	var outline: Array[PackedVector2Array] = [PackedVector2Array()]
	for i in 40:
		outline[0].append(web.at + Vector2.from_angle(TAU * i / 40.0) * most)
	var part: float = PI / web.spokes
	for k in web.rings.size() - 1:
		var near := maxf(web.rings[k] + half, half / sin(part) + 6.0)
		var far: float = web.rings[k + 1] - half
		if far - near < 14.0:
			continue
		for i in int(web.spokes):
			var middle: float = web.turn + TAU * (i + 0.5) / web.spokes
			var cell := PackedVector2Array()
			for end: Array in [[near, 1.0], [far, -1.0]]:
				var wide := part - asin(minf(half / end[0], 1.0))
				for j in 5:
					cell.append(web.at + Vector2.from_angle(middle + end[1] * wide * (j / 2.0 - 1.0)) * end[0])
			outline.append(cell)
	return DangerShape.traced(outline, web.at)


func _start_spin(web: Dictionary) -> void:
	web.left = SPIN_TIME
	var hand := danger.add_moving(_web_shape(web))
	hand.warned = false
	_spin = {"web": web, "hand": hand, "left": SPIN_TIME, "wait": 0.0}


func _step_spin(delta: float) -> void:
	if _spin.is_empty():
		return
	_spin.left -= delta
	_spin.web.turn += SPIN * delta
	_spin.wait -= delta
	if _spin.wait <= 0.0:
		_spin.wait = 0.05
		_spin.hand.shape = _web_shape(_spin.web)
	_touch(_spin.hand.shape.has, 0.9, func(): _player.tangled_left = TANGLE_TIME)
	if _spin.left <= 0.0:
		_end_spin()


func _end_spin() -> void:
	if not _spin.is_empty():
		_floor.webs.erase(_spin.web)
		danger.remove_moving(_spin.hand)
		_spin = {}


## 철조망: 쇳조각을 가까운 것끼리 이어 나간다. 고리로 닫지 않아 나갈 길이 있다.
func _barbed() -> void:
	noted.emit("철조망")
	_act("barbed", WIRE_WARN)
	_end_wires()
	if _floor.shards.size() < WIRE_LEAST:
		for i in WIRE_LEAST - _floor.shards.size():
			_drop(_player.position + Vector2.from_angle(TAU * i / 3.0 + randf()) * randf_range(48.0, 90.0))
	var spots: Array[Vector2] = []
	for shard in _floor.shards:
		spots.append(shard.at)
	var at: Vector2 = spots.pop_front()
	while not spots.is_empty():
		var next := spots[0]
		for spot in spots:
			if spot.distance_to(at) < next.distance_to(at):
				next = spot
		spots.erase(next)
		var wire := PackedVector2Array([at, next])
		_warn(DangerShape.line(at, next, WIRE_HALF), WIRE_WARN, 1.3, _hang.bind(wire))
		at = next
	_after(WIRE_WARN, func(): _wire_left = WIRE_TIME)


func _hang(wire: PackedVector2Array) -> void:
	for spot in wire:
		if not _floor.shards.any(func(shard): return shard.at == spot): # 매듭이 먼저 부서졌다.
			return
	var hand := danger.add_moving(DangerShape.line(wire[0], wire[1], WIRE_HALF))
	hand.warned = false
	_hands.append(hand)
	_floor.wires.append(wire)


func _step_wires(delta: float) -> void:
	if _hands.is_empty():
		return
	_touch(func(at): return _hands.any(func(hand): return hand.shape.has(at)), 0.8)
	_wire_left -= delta
	if _wire_left <= 0.0:
		_end_wires()


func _end_wires() -> void:
	for hand in _hands:
		danger.remove_moving(hand)
	_hands.clear()
	_floor.wires.clear()
	_wire_left = WIRE_TIME


func _dust() -> void:
	noted.emit("쇳가루")
	var at := _player.position
	var time := DUST_WARN_TRIAL / tempo if trial else DUST_WARN
	_act("dust", time)
	_warn_circle(at, DUST_RADIUS, time, 1.2, func():
		_floor.clouds.append({"at": at, "radius": DUST_RADIUS, "left": 1.6})
		_effects.play("iron_dust", at, 0.0, 1.4), func(fighter: Fighter):
		if fighter == _player:
			_player.rusty_left = RUST_TIME)
	_after(time, _drop_around.bind(at, 2, 40.0))


# --- 빠른 단일기 ---

## 사슬촉: 붉은 띠가 나를 따라오다가 멈추는 순간 쏜다. 시련에서는 쇳조각에서도 날아온다.
func _spike() -> void:
	noted.emit("사슬촉")
	_act("spike", SPIKE_TIME)
	_aim_spike(position)
	if not trial:
		return
	var spots := _floor.shards.map(func(shard): return shard.at)
	spots.shuffle()
	for i in 2:
		_after((i + 1) * SPIKE_GAP / tempo, _aim_spike.bind(spots[i] if i < spots.size() else position))


## 시련의 분신이 쏘는 사슬촉
func _double_spike() -> void:
	if doubles.is_empty():
		_spike()
		return
	_act("spike", SPIKE_TIME)
	_aim_spike(doubles[0].position)


func _aim_spike(from: Vector2) -> void:
	var hand := danger.add_moving(_strip(_spike_road(from), SPIKE_HALF))
	_aims.append({"from": from, "left": maxf(SPIKE_TIME * tempo, SPIKE_LOCK + 0.1), "hand": hand})
	_busy = maxf(_busy, SPIKE_TIME)


## 촉이 날아가는 길. 쇳가루가 묻었으면 내가 움직이는 쪽으로 휜다.
func _spike_road(from: Vector2) -> PackedVector2Array:
	var way := from.direction_to(_player.position)
	if way == Vector2.ZERO:
		way = Vector2.DOWN
	if _player.rusty_left <= 0.0:
		return PackedVector2Array([from, from + way * SPIKE_REACH])
	var gap := from.distance_to(_player.position)
	var goal := _ahead()
	var knee := from + way * gap * 0.55
	return PackedVector2Array([from, knee, knee + knee.direction_to(goal) * (SPIKE_REACH - gap * 0.55)])


## 쇳가루가 묻은 플레이어가 곧 있을 자리
func _ahead() -> Vector2:
	var is_walking := _player.is_walking()
	return _player.position + (_player.facing * _player.move_speed() * LEAD if is_walking else Vector2.ZERO)


func _strip(points: PackedVector2Array, half: float) -> DangerShape:
	if points.size() == 2:
		return DangerShape.line(points[0], points[1], half)
	return DangerShape.traced([Geometry2D.offset_polyline(points, half, Geometry2D.JOIN_MITER, Geometry2D.END_BUTT)[0]] as Array[PackedVector2Array], points[0])


func _step_aims(delta: float) -> void:
	for aim in _aims.duplicate():
		aim.left -= delta
		var road := _spike_road(aim.from)
		if aim.left > SPIKE_LOCK:
			aim.hand.shape = _strip(road, SPIKE_HALF)
			continue
		_aims.erase(aim)
		danger.remove_moving(aim.hand)
		_warn(_strip(road, SPIKE_HALF), SPIKE_LOCK / tempo, 2.6, func():
			_chains.append({"points": road, "left": 0.26})
			_effects.play("iron_spike", road[-1] + CHEST * 0.6, road[-2].angle_to_point(road[-1]), 1.4)
			_drop(road[-1]))


## 쇠구슬: 하나씩 세 번. 시련에서는 무대 끝과 철골에서 두 번까지 튕긴다.
func _beads() -> void:
	noted.emit("쇠구슬")
	for i in 3:
		_after(i * (BEAD_TIME + 0.07), _roll_bead)


func _roll_bead() -> void:
	_act("beads", BEAD_TIME)
	var from := position
	var way := from.direction_to(_ahead() if _player.rusty_left > 0.0 else _player.position)
	var roads := _bounce(from, way if way != Vector2.ZERO else Vector2.DOWN)
	for i in roads.size():
		var road := roads[i]
		_warn(DangerShape.line(road[0], road[1], BEAD_HALF), BEAD_TIME, 1.4, func():
			_effects.fly("iron_bead", road[0] + CHEST * 0.5, road[0].direction_to(road[1]), road[0].distance_to(road[1]), 0.14))
	_after(BEAD_TIME, _drop.bind(roads[-1][1]))


## 구슬이 구르는 길들
func _bounce(from: Vector2, way: Vector2) -> Array[PackedVector2Array]:
	var roads: Array[PackedVector2Array] = []
	for i in (BOUNCES if trial else 0) + 1:
		var end := from + way * 600.0
		var side := Vector2.ZERO
		var inner := _area.grow(-6)
		var corners := [inner.position, Vector2(inner.end.x, inner.position.y), inner.end, Vector2(inner.position.x, inner.end.y)]
		var edges: Array[PackedVector2Array] = []
		for k in 4:
			edges.append(PackedVector2Array([corners[k], corners[(k + 1) % 4]]))
		for wall in _walls:
			edges.append(PackedVector2Array([wall.from, wall.to]))
		for edge in edges:
			var at: Variant = Geometry2D.segment_intersects_segment(from + way * 0.5, end, edge[0], edge[1])
			if at != null:
				end = at
				side = edge[0].direction_to(edge[1]).orthogonal()
		roads.append(PackedVector2Array([from, end]))
		if side == Vector2.ZERO:
			break
		way = way.bounce(side)
		from = end + way * 0.5
	return roads


## 회수: 바닥의 쇳조각이 모두 린에게 날아온다. 시련에서는 되돌아가기도 한다.
func _recall() -> void:
	if _floor.shards.size() < 3:
		_beads()
		return
	noted.emit("회수")
	_act("recall", RECALL_TIME)
	var home := position
	var spots := _floor.shards.map(func(shard): return shard.at)
	for spot: Vector2 in spots:
		if spot.distance_to(home) > 8.0:
			_warn(DangerShape.line(spot, home, RECALL_HALF), RECALL_TIME, 1.5, _pull_shard.bind(spot, home, false))
	if not trial:
		return
	_after(RECALL_TIME + 0.02, func():
		for spot: Vector2 in spots:
			if spot.distance_to(home) > 8.0:
				_warn(DangerShape.line(spot, home, RECALL_HALF), 0.5 / tempo, 1.5, _pull_shard.bind(home, spot, true)))


func _pull_shard(from: Vector2, to: Vector2, is_back: bool) -> void:
	_effects.fly("iron_shard", from + Vector2(0, -6), from.direction_to(to), from.distance_to(to), 0.16)
	if is_back:
		_drop(to)
		return
	for shard in _floor.shards:
		if shard.at == from:
			_floor.shards.erase(shard)
			_cut_wires(from)
			return


# --- 무거운 범위기 ---

## 짓이기기: 바닥의 쇳조각, 철사, 철골을 모두 뭉쳐 내려찍고, 고리가 한 번 퍼진다.
func _crush() -> void:
	noted.emit("짓이기기")
	_act("crush", CRUSH_TIME)
	var at := _player.position
	var radius := CRUSH_RADIUS_TRIAL if trial else CRUSH_RADIUS
	var turn := RING_TURN_TRIAL if trial else RING_TURN
	_gather(at)
	_effects.play("iron_crush", at + Vector2(0, -34), 0.0, 1.5)
	_warn_circle(at, radius, CRUSH_TIME, 3.2, func():
		_effects.play("iron_blast", at, 0.0, radius / 60.0)
		shaken.emit(8.0)
		_drop_around(at, 3, 30.0)
		_ring = {"at": at, "r": 20.0, "gap": at.angle_to_point(_player.position) + deg_to_rad(randf_range(-turn, turn)), "hand": danger.add_moving(_ring_shape(at, 20.0, 0.0))}
		_ring.hand.warned = false)


## 바닥의 철을 모두 at으로 끌어모은다.
func _gather(at: Vector2) -> void:
	for shard in _floor.shards:
		_effects.fly("iron_shard", shard.at + Vector2(0, -6), shard.at.direction_to(at), shard.at.distance_to(at), 0.4)
	_floor.shards.clear()
	_walls.clear()
	_end_wires()


func _ring_shape(at: Vector2, r: float, gap: float) -> DangerShape:
	var points := PackedVector2Array()
	var open := deg_to_rad(RING_GAP)
	for side in 2:
		for i in 33:
			var t := i / 32.0 if side == 0 else 1.0 - i / 32.0
			points.append(at + Vector2.from_angle(gap + open + (TAU - open * 2.0) * t) * (r + RING_HALF if side == 0 else maxf(r - RING_HALF, 1.0)))
	return DangerShape.traced([points] as Array[PackedVector2Array], at)


func _step_ring(delta: float) -> void:
	if _ring.is_empty():
		return
	_ring.r += RING_SPEED * delta
	_ring.hand.shape = _ring_shape(_ring.at, _ring.r, _ring.gap)
	_touch(_ring.hand.shape.has, 1.4)
	if _ring.r > RING_REACH:
		_end_ring()


func _end_ring() -> void:
	if not _ring.is_empty():
		danger.remove_moving(_ring.hand)
		_ring = {}


## 철골 낙하: 떨어진 철골이 한동안 길을 막는다.
func _girders() -> void:
	noted.emit("철골 낙하")
	_act("girder", GIRDER_TIME)
	for i in 3:
		_after(i * GIRDER_TIME * 0.6, _drop_girder.bind(GIRDER_TIME, GIRDER_STAY, true))


func _drop_girder(time: float, stay: float, is_aimed: bool) -> void:
	var at := _player.position if is_aimed else Vector2(randf_range(_area.position.x + 40, _area.end.x - 40), randf_range(_area.position.y + 40, _area.end.y - 30))
	var way := Vector2.from_angle(randf() * PI)
	var from := at - way * GIRDER.x
	var to := at + way * GIRDER.x
	_warn(DangerShape.line(from, to, GIRDER.y), time, 2.6, func():
		_effects.play("iron_girder", at, way.angle())
		shaken.emit(5.0)
		_walls.append({"from": from, "to": to, "left": stay})
		_drop(at + way.orthogonal() * 22.0))


func _step_walls(delta: float) -> void:
	for wall in _walls:
		wall.left -= delta
	_walls = _walls.filter(func(wall): return wall.left > 0.0)
	_floor.girders = _walls
	for person in _player.people():
		_push_out(person)


## 떨어진 철골에 막힌다.
func _push_out(person: Player) -> void:
	for wall in _walls:
		var near := Geometry2D.get_closest_point_to_segment(person.position, wall.from, wall.to)
		var gap := person.position - near
		if gap.length() < GIRDER_WALL + 5.0:
			var out: Vector2 = gap.normalized() if gap != Vector2.ZERO else wall.from.direction_to(wall.to).orthogonal()
			person.position = near + out * (GIRDER_WALL + 5.0)


func is_tied() -> bool:
	return not _cage.is_empty() or _pull_left > 0.0


func hold(me: Player, delta: float) -> void:
	_push_out(me)
	if _player != me:
		return
	if _pull_left > 0.0:
		_pull(delta)
	if not _cage.is_empty():
		_keep_in_cage()


## 철판 휩쓸기: 앞의 넓은 반원. 길을 막던 철골도 함께 쓸려 간다.
func _sweep() -> void:
	noted.emit("철판 휩쓸기")
	_act("sweep", SWEEP_TIME)
	var from := position
	var way := _aim()
	var radius := SWEEP_RADIUS_TRIAL if trial else SWEEP_RADIUS
	_walls.clear()
	_warn(DangerShape.arc(from, way, radius, PI / 2.0), SWEEP_TIME, 2.8, func():
		_effects.play("iron_plate", from + CHEST, way.angle(), radius / 92.0)
		shaken.emit(5.0)
		_drop_around(from + way * radius * 0.6, 2, 26.0), func(fighter: Fighter):
		if fighter == _player:
			_player.dash(from.direction_to(_player.position) * 90.0, 0.2))


## 닿아 있으면 다치는 자리. 사람마다 잠깐씩 쉬며 때린다. after는 다친 사람마다 부르는 것
func _touch(is_in: Callable, ratio: float, after := Callable()) -> void:
	var target := _player
	for person in _player.people():
		if _touch_waits.get(person, 0.0) > 0.0 or person.is_hidden() or not is_in.call(person.position):
			continue
		_touch_waits[person] = TOUCH_WAIT
		_player = person
		if person.take_damage(Piece.dice(1, damage * heft(ratio)), self) and after.is_valid():
			after.call()
	_player = target


# --- 기만, 오만, 태만 ---

func _use_gimmick() -> bool:
	if hp < max_hp * DECEIT_LINE and not _has_deceived:
		_has_deceived = true
		_deceive()
		return true
	if trial and hp < max_hp * FENCE_LINE and not _has_fenced:
		_has_fenced = true
		_close_in()
		return true
	if trial and second and not _has_caged:
		_has_caged = true
		_build_cage()
		return true
	if hp < max_hp * SLOTH_LINE and not _is_slothful:
		_is_slothful = true
		_laze()
		return true
	return false


## 기만: 가짜 둘과 섞인다. 시련에서는 둘로 나뉘어 함께 싸운다.
func _deceive() -> void:
	noted.emit("기만")
	flashed.emit(IRON, 0.3, 0.35)
	_queue.clear()
	var count := 1 if trial else DOUBLES
	var start := randf() * TAU
	var spots: Array[Vector2] = []
	for i in count + 1:
		var spot := _player.position + Vector2.from_angle(start + TAU * i / (count + 1)) * DOUBLE_AWAY
		spots.append(spot.clamp(_area.position + Vector2(24, 34), _area.end - Vector2(24, 12)))
	position = spots.pop_back()
	for spot in spots:
		var double := RinDouble.new(self, trial)
		doubles.append(double)
		_effects.play("iron_fake", spot + CHEST)
		called.emit(double, spot)
	_effects.play("iron_fake", position + CHEST)
	_swap_wait = SWAP_EVERY
	_busy = 0.6


## 가짜가 맞고 터진다.
func burst_double(at: Vector2) -> void:
	_effects.play("iron_fake", at + CHEST)
	_drop_around(at, DOUBLE_SHARDS, 20.0)
	_warn_circle(at, 34.0, 0.6, 1.4, func(): _effects.play("iron_blast", at, 0.0, 34.0 / 60.0))
	doubles = doubles.filter(func(double): return is_instance_valid(double) and not double.gone)


func reflect(double: RinDouble, amount: float, most: float) -> void:
	noted.emit("가짜")
	_effects.play("glance", double.position + Vector2(0, -40))
	_player.take_damage(minf(amount, _player.stats.max_hp() * most), double)


## 시련의 분신이 설 자리: 플레이어를 사이에 두고 맞은편
func stand_across() -> Vector2:
	var at := _player.position + position.direction_to(_player.position) * keep
	return at.clamp(_area.position + Vector2(24, 34), _area.end - Vector2(24, 12))


func _end_doubles() -> void:
	for double in doubles:
		if is_instance_valid(double) and not double.gone:
			double.gone = true
			_effects.play("iron_fake", double.position + CHEST)
	doubles.clear()


## 가면이 옮겨 가며 진짜와 가짜가 자리를 바꾼다.
func _swap() -> void:
	var double := doubles[0]
	var here := position
	position = double.position
	double.position = here
	_wear(randf() < 0.5)
	double.wear(not _is_masked)
	for at: Vector2 in [position, here]:
		_effects.play("iron_fake", at + CHEST)


func _step_doubles(delta: float) -> void:
	doubles = doubles.filter(func(double): return is_instance_valid(double) and not double.gone)
	if doubles.is_empty() or not trial:
		return
	_swap_wait -= delta
	if _swap_wait <= 0.0 and not is_casting():
		_swap_wait = SWAP_EVERY
		_swap()


## 오만: 가면을 쓴다.
func _on_second() -> void:
	_end_doubles()
	noted.emit("오만")
	_wear(true)


## 태만: 팔짱을 끼고 멈춰 쇠 장막을 두른다. 제때 깨지 못하면 철골이 쏟아진다.
func _laze() -> void:
	noted.emit("태만")
	_queue.clear()
	_shield_full = max_hp * (VEIL_TRIAL if trial else VEIL)
	_shield = _shield_full
	_shield_left = VEIL_TIME
	_effects.play("iron_fake", position + CHEST, 0.0, 1.4)
	_busy = VEIL_TIME
	if trial:
		for i in 2:
			_after((i + 1) * 2.0 / tempo, _web)


func _step_shield(delta: float) -> void:
	if _shield <= 0.0:
		return
	_shield_left -= delta
	if _shield_left > 0.0:
		return
	_shield = 0.0
	noted.emit("부숴주지")
	flashed.emit(IRON, 0.3, 0.3)
	_motion.strike("girder")
	var count := LAST_GIRDERS_TRIAL if trial else LAST_GIRDERS
	for i in count:
		_after(i * LAST_GAP / tempo, _drop_girder.bind(1.0, 1.2, i % 2 == 0))


func lose(amount: float) -> bool:
	if _shield > 0.0:
		_shield -= amount
		if _shield > 0.0:
			return false
		amount = -_shield
		_shield = 0.0
		_effects.shatter(position + CHEST)
		noted.emit("장막이 깨졌다")
		stun(VEIL_STUN)
	var is_down := super(amount)
	if trial and not is_down and not _is_broken and hp < max_hp * BROKEN_LINE:
		_is_broken = true
		_wear(false)
		_effects.shatter(position + Vector2(0, -44))
		noted.emit("부서진 가면")
	return is_down


func hit(amount: float, push: Vector2) -> bool:
	if not trial and not doubles.is_empty():
		_end_doubles()
	return super(amount, push)


# --- 합리의 시련 ---

## 자석: 린 쪽으로 천천히 끌려가다가 철판 휩쓸기를 맞는다.
func _magnet() -> void:
	noted.emit("자석")
	_motion.wind("recall", PULL_WARN + PULL_TIME) # 실을 걸고 버티며 끌어당긴다.
	_effects.play("iron_dust", position + CHEST, 0.0, 1.4)
	_after(PULL_WARN / tempo, func(): _pull_left = PULL_TIME)
	_after((PULL_WARN + PULL_TIME) / tempo, _sweep)


func _step_pull(delta: float) -> void:
	if _pull_left <= 0.0:
		return
	_pull_left -= delta
	_pull(delta)


func _pull(delta: float) -> void:
	if _player.position.distance_to(position) > 26.0:
		_player.position = _player.position.move_toward(position, PULL_SPEED * delta)


## 좁아지는 무대: 가시 철사가 싸움터를 둘러싼다.
func _close_in() -> void:
	noted.emit("좁아지는 무대")
	var inner := Rect2(_area.get_center() - _area.size * FENCE / 2.0, _area.size * FENCE)
	var shape := DangerShape.traced([_corners(_area), _corners(inner)] as Array[PackedVector2Array], _area.get_center())
	_warn(shape, FENCE_WARN / tempo, 1.6, func():
		_area = inner
		_fence = {"hand": danger.add_moving(shape), "rect": inner}
		_fence.hand.warned = false
		shaken.emit(4.0))


func _corners(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])


## 철골 우리: 좁아지는 네 면 가운데 금이 간 면을 쳐서 나간다.
func _build_cage() -> void:
	noted.emit("철골 우리")
	_queue.clear()
	_end_spin()
	_end_wires()
	_end_ring()
	_walls.clear()
	var room := _area.grow(-6)
	var center := _player.position.clamp(room.position + CAGE, room.end - CAGE)
	_cage = {"center": center, "half": CAGE, "side": randi() % 4, "hits": 0, "left": CAGE_TIME}
	shaken.emit(5.0)
	_warn(DangerShape.traced([_corners(Rect2(center - CAGE_LAST, CAGE_LAST * 2.0))] as Array[PackedVector2Array], center), CAGE_TIME / tempo, 3.6, func():
		_effects.play("iron_blast", center, 0.0, 0.8)
		shaken.emit(8.0)
		_cage = {})


func _step_cage(delta: float) -> void:
	if _cage.is_empty():
		return
	_cage.left -= delta
	_cage.half = CAGE_LAST.lerp(CAGE, clampf(_cage.left / CAGE_TIME, 0.0, 1.0))
	_keep_in_cage()


func _keep_in_cage() -> void:
	_player.position = _player.position.clamp(_cage.center - _cage.half + Vector2(6, 6), _cage.center + _cage.half - Vector2(6, 6))


## 금이 간 면 위의 점들
func _cage_points() -> Array[Vector2]:
	var way: Vector2 = [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP][_cage.side]
	var points: Array[Vector2] = []
	for i in 5:
		points.append(_cage.center + (way + way.orthogonal() * (i - 2) * 0.4) * _cage.half)
	return points


func _open_cage() -> void:
	_effects.shatter(_cage_points()[2])
	noted.emit("우리가 부서졌다")
	_cage = {}
	danger.clear(self)
	_later.clear()
	_busy = 0.0


func _step_trial(delta: float) -> void:
	_pile_wait -= delta
	if _pile_wait <= 0.0: # 쌓이는 쇠
		_pile_wait = PILE_EVERY
		for i in PILE:
			_drop(Vector2(randf_range(_area.position.x, _area.end.x), randf_range(_area.position.y, _area.end.y)))
	if not _fence.is_empty():
		_touch(func(at): return not _fence.rect.has_point(at), 1.0)
	_step_pull(delta)
	_step_cage(delta)


# --- 매 프레임 ---

func _passive_step(hurried: float) -> void:
	var delta := hurried / Trials.boss("hurry") if trial else hurried # 여기의 시간은 시련에서도 빨라지지 않는다.
	for person: Variant in _touch_waits.keys():
		_touch_waits[person] -= delta
	for cloud in _floor.clouds:
		cloud.left -= delta
	_floor.clouds = _floor.clouds.filter(func(cloud): return cloud.left > 0.0)
	for chain in _chains:
		chain.left -= delta
	_chains = _chains.filter(func(chain): return chain.left > 0.0)
	_step_aims(delta)
	_step_spin(delta)
	_step_wires(delta)
	_step_ring(delta)
	_step_walls(delta)
	_step_doubles(delta)
	_step_shield(delta)
	if trial:
		_step_trial(delta)
	queue_redraw()


func is_casting() -> bool:
	return super() or not _aims.is_empty() or not _cage.is_empty()


func _stop() -> void:
	super()
	_queue.clear()
	for aim in _aims:
		danger.remove_moving(aim.hand)
	_aims.clear()
	_end_spin()
	_end_wires()
	_end_ring()
	_floor.webs.clear()
	_cage = {}
	_pull_left = 0.0


func _leave() -> void:
	_end_doubles()
	if not _fence.is_empty():
		danger.remove_moving(_fence.hand)
	_floor.queue_free()


# --- 그림 ---

func _draw() -> void:
	draw_belt(self, _sprite.flip_h, sin(_time * 5.0))
	draw_set_transform(-position)
	for chain in _chains:
		for i in chain.points.size() - 1:
			IronFloor.draw_chain(self, chain.points[i] + CHEST * 0.6, chain.points[i + 1] + CHEST * 0.6)
	if not _fence.is_empty():
		var corners := _corners(_fence.rect)
		for i in 4:
			IronFloor.draw_wire(self, corners[i], corners[(i + 1) % 4])
	if _pull_left > 0.0:
		for i in 10: # 린에게 빨려 드는 쇳가루
			var t := fmod(_time * 1.4 + i * 0.1, 1.0)
			var from := _player.position + Vector2.from_angle(i * 2.4) * 18.0
			draw_rect(Rect2(from.lerp(position + CHEST, t).round(), Vector2(3, 3)), IRON if i % 2 == 0 else IronFloor.RIM)
	if not _cage.is_empty():
		_draw_cage()
	draw_set_transform(Vector2.ZERO)
	if _shield > 0.0:
		_draw_veil()


## 허리에 늘어진 사슬. sway는 흔들리는 정도(-1~1). 가짜의 것은 흔들리지 않는다.
static func draw_belt(on: Node2D, is_flipped: bool, sway: float) -> void:
	var side := -1.0 if is_flipped else 1.0
	for i in 6:
		var at := (Vector2(side * 5.0 + sway * i * 1.1, -22.0 + i * 2.6 - absf(sway) * i * 0.2)).round()
		on.draw_rect(Rect2(at - Vector2(1, 1), Vector2(3, 3)), IronFloor.RIM)
		on.draw_rect(Rect2(at, Vector2(1, 1) if i % 2 == 0 else Vector2(1, 2)), IronFloor.LIGHT)
	var tip := (Vector2(side * 5.0 + sway * 6.6, -5.5 - absf(sway) * 1.2)).round()
	on.draw_rect(Rect2(tip - Vector2(2, 0), Vector2(5, 1)), IronFloor.WIRE)
	on.draw_rect(Rect2(tip - Vector2(0, 1), Vector2(1, 4)), IronFloor.LIGHT)


func _draw_cage() -> void:
	var corners := _corners(Rect2(_cage.center - _cage.half, _cage.half * 2.0))
	for i in 4: # 위, 오른쪽, 아래, 왼쪽
		var from := corners[i].round()
		var to := corners[(i + 1) % 4].round()
		draw_line(from, to, IronFloor.RIM, 9.0)
		draw_line(from, to, Color("6c768c"), 6.0)
		draw_line(from, to, IronFloor.WIRE, 2.0)
		for corner in [from, to]:
			draw_rect(Rect2(corner - Vector2(5, 5), Vector2(10, 10)), IronFloor.RIM)
			draw_rect(Rect2(corner - Vector2(3, 3), Vector2(6, 6)), IronFloor.LIGHT)
	for i in 5: # 금이 간 면은 노랗게 갈라져 있다.
		var at := _cage_points()[i].round()
		var way := Vector2(3, -4) if i % 2 == 0 else Vector2(-3, -4)
		draw_line(at - way, at + way, Color("ffd860"), 2.0)
		if _cage.hits > i % CAGE_HITS:
			draw_line(at - way.orthogonal(), at + way.orthogonal(), Color("ffd860"), 2.0)


## 쇠 장막: 깨지는 만큼 조각이 줄어든다.
func _draw_veil() -> void:
	var count := 26
	for i in count:
		var turn := TAU * i / count + _time * 0.8
		var at := (Vector2(0, -24) + Vector2.from_angle(turn) * Vector2(27, 34)).round()
		var is_left := i < ceili(count * _shield / _shield_full)
		draw_rect(Rect2(at - Vector2(3, 5), Vector2(6, 10)), IronFloor.RIM)
		draw_rect(Rect2(at - Vector2(2, 4), Vector2(4, 8)), IronFloor.WIRE if is_left else Color("2c3040"))
		if is_left:
			draw_rect(Rect2(at - Vector2(2, 4), Vector2(1, 8)), IronFloor.LIGHT)

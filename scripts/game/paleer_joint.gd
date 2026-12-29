class_name PaleerJoint
extends Node2D
## 벡터와 다비가 함께 쓰는 기술: 증기 폭발, 끓는 비, 물의 장막. 겁화와 해일, 시련의 젖은 무대도 여기서 이끈다.
## 바닥의 물웅덩이와 증기, 물결과 물의 벽을 그린다.

const LANE := 48.0 ## 끓는 비 한 줄의 폭
const FALL := 0.3 ## 빗방울이 떨어지는 모습(초)
const GATHER := 0.45 ## 가운데로 모이기까지
const MIST := preload("res://assets/effects/paleer_mist.png") ## 피어오르는 증기 네 장면
const MIST_FRAMES := 4
const CREST := preload("res://assets/effects/paleer_crest.png") ## 오른쪽으로 밀려가는 물결 네 장면
const CREST_FRAMES := 4
const SEA_MARGIN := 14.0
const DEEP := Color("1c3fb0")
const WATER := Color("3f7cf0")
const LIGHT := Color("9cd0ff")

var kind := "" ## 지금 하는 것. pools, rain, wall, tide, flood

var _vector: BossVector
var _dabi: BossDabi
var _player: Player
var _effects: Effects
var _area: Rect2
var _bag: Array[Callable] = []

var _left := 0.0
var _age := 0.0
var _pools: Array[Dictionary] = [] ## 물웅덩이 {at, radius}
var _drops: Array[Dictionary] = [] ## 떨어지는 빗줄기 {y, wait}
var _mists: Array[Dictionary] = [] ## 남아 있는 증기 {rect, left, hand}. hand가 비었으면 다치지 않는다.
var _waits := {} ## 증기에 닿은 우리 편 -> 다음에 다칠 때까지
var _beat := 0.0
var _flood := Rect2()
var _tides := 0 ## 이번에 밀려올 물결의 수
var _tide_wait := 0.0
var _way := Vector2.RIGHT ## 물결이 나아가는 방향
var _waves: Array[Dictionary] = [] ## {gap, front, view, band, struck}. front는 들어온 쪽 벽에서 나아간 거리
var _high := Node2D.new() ## 사람들 위에 그리는 물결과 물의 벽


func _init(vector: BossVector, dabi: BossDabi, player: Player, effects: Effects, area: Rect2) -> void:
	_vector = vector
	_dabi = dabi
	_player = player
	_effects = effects
	_area = area
	z_as_relative = false
	z_index = -6 # 예고보다 아래
	_high.z_as_relative = false
	_high.z_index = 1
	_high.draw.connect(_draw_high)
	add_child(_high)


## 다음 합동기를 시작한다. 끝날 때까지 걸리는 시간(초, 예고의 배수를 곱하기 전)을 돌려준다.
func start() -> float:
	if _bag.is_empty():
		_bag = [_steam_burst, _boiling_rain, _curtain]
		_bag.shuffle()
	return _bag.pop_back().call()


## 하던 것을 거둔다. 둘 다 준비하던 공격도 사라진다.
func stop() -> void:
	if kind == "":
		return
	_finish()
	_vector._stop()
	_dabi._stop()


func _finish() -> void:
	kind = ""
	_pools.clear()
	_drops.clear()
	_flood = Rect2()
	_dabi.fire.calm()
	for wave in _waves:
		_vector.danger.remove_moving(wave.view)
		_vector.danger.remove_moving(wave.band)
	_waves.clear()


func _exit_tree() -> void:
	_finish()
	for mist in _mists:
		_vector.danger.remove_moving(mist.hand)


func _begin(new_kind: String, title: String, time: float) -> float:
	kind = new_kind
	_left = time * _vector.tempo
	_age = 0.0
	_vector.noted.emit(title)
	return time


func step(delta: float) -> void:
	_step_mists(delta)
	if kind == "":
		return
	if not _vector.is_able() or not _dabi.is_able():
		stop()
		return
	_left -= delta
	_age += delta
	for person: OfficeBoss in [_vector, _dabi]:
		person._busy = maxf(person._busy, 0.1)
	match kind:
		"rain": _step_rain(delta)
		"wall": _step_wall(delta)
		"tide": _step_tide(delta)
	if _left <= 0.0 and kind != "":
		_finish()


# --- 증기 ---

func _add_mist(rect: Rect2, time: float, burns: bool) -> void:
	var hand := {}
	if burns:
		var middle := rect.get_center().y
		hand = _vector.danger.add_moving(DangerShape.line(Vector2(rect.position.x, middle), Vector2(rect.end.x, middle), rect.size.y / 2.0))
		hand.warned = false
	_mists.append({"rect": rect, "left": time, "hand": hand})


func _step_mists(delta: float) -> void:
	for mist in _mists.duplicate():
		mist.left -= delta
		if mist.left <= 0.0:
			_vector.danger.remove_moving(mist.hand)
			_mists.erase(mist)
	for fighter in _vector._fighters():
		_waits[fighter] = maxf(_waits.get(fighter, 0.0) - delta, 0.0)
		if _waits[fighter] <= 0.0 and not (fighter == _player and _player.is_hidden()) and _mists.any(func(mist): return not mist.hand.is_empty() and mist.rect.has_point(fighter.position)):
			_waits[fighter] = Balance.DBOSS_FIRE_TICK
			fighter.seep(Piece.dice(1, _dabi.damage * Balance.VDPAIR_STEAM_POWER), _dabi)


# --- 증기 폭발 ---

## 벡터가 놓은 물웅덩이 넷을 다비가 하나씩 끓인다. 이미 터진 자리는 비어 있다.
func _steam_burst() -> float:
	_vector._act("pools", Balance.VDPAIR_POOL_TIME)
	var center := _vector._inside(_player.position, 70.0)
	var turn := randi() % 4
	var spin: int = [1, 3].pick_random()
	for i in 4:
		var pool := {"at": center + (Vector2.ONE * Balance.VDPAIR_POOL_SIDE).rotated((turn + spin * i) % 4 * PI / 2.0), "radius": Balance.VDPAIR_POOL_RADIUS}
		_pools.append(pool)
		_dabi._after(i * Balance.VDPAIR_POOL_GAP, _boil.bind(pool))
	return _begin("pools", "증기 폭발", Balance.VDPAIR_POOL_TIME + 3.0 * Balance.VDPAIR_POOL_GAP + 0.2)


func _boil(pool: Dictionary) -> void:
	_dabi._act("ignite", Balance.VDPAIR_POOL_GAP)
	_dabi._warn_circle(pool.at, pool.radius, Balance.VDPAIR_POOL_TIME, Balance.VDPAIR_POOL_POWER, func():
		_pools.erase(pool)
		_dabi._motion.strike("ignite")
		_effects.play("paleer_steam", pool.at, 0.0, pool.radius / BossDabi.STEAM_DRAWN)
		_vector.shaken.emit(3.0))


# --- 끓는 비 ---

## 줄지어 떨어진 비가 뜨거운 증기로 남는다. 한 줄만 비어 있고, 먼 줄부터 떨어진다.
func _boiling_rain() -> float:
	_vector._act("rain", Balance.VDPAIR_RAIN_TIME)
	_dabi._act("ignite", Balance.VDPAIR_RAIN_TIME)
	var count := int(_area.size.y / LANE)
	var mine := clampi(int((_player.position.y - _area.position.y) / LANE), 0, count - 1)
	var free: int = [mine - 1, mine + 1].filter(func(row): return row >= 0 and row < count).pick_random()
	var rows := range(count).filter(func(row): return row != free)
	rows.sort_custom(func(a, b): return absi(a - free) > absi(b - free))
	for i in rows.size():
		_vector._after(i * Balance.VDPAIR_RAIN_GAP, _pour.bind(_area.position.y + (rows[i] + 0.5) * LANE))
	return _begin("rain", "끓는 비", Balance.VDPAIR_RAIN_TIME + (rows.size() - 1) * Balance.VDPAIR_RAIN_GAP + 0.2)


func _pour(y: float) -> void:
	var half := Balance.VDPAIR_RAIN_RADIUS
	_drops.append({"y": y, "wait": Balance.VDPAIR_RAIN_TIME * _vector.tempo})
	_vector._warn(DangerShape.line(Vector2(_area.position.x, y), Vector2(_area.end.x, y), half), Balance.VDPAIR_RAIN_TIME, Balance.VDPAIR_RAIN_POWER, func():
		for i in 8:
			_effects.play("paleer_splash", Vector2(_area.position.x + (i + 0.5) * LANE, y), 0.0, 0.8)
		_add_mist(Rect2(_area.position.x, y - half, _area.size.x, half * 2.0), Balance.VDPAIR_RAIN_STEAM, true))


func _step_rain(delta: float) -> void:
	for drop in _drops:
		drop.wait -= delta
	_drops = _drops.filter(func(drop): return drop.wait > 0.0)


# --- 물의 장막 ---

## 벡터가 다비를 물의 벽으로 감싸고, 다비는 그 안에서 불꽃을 던진다. 벽 안의 다비는 덜 다친다.
func _curtain() -> float:
	_vector._act("wall", 0.4)
	_beat = 0.4
	return _begin("wall", "물의 장막", Balance.VDPAIR_WALL_TIME / _vector.tempo)


func _step_wall(delta: float) -> void:
	if _age > 0.4:
		_vector._motion.hold("wall")
	_beat -= delta
	if _beat <= 0.0 and _left > Balance.DBOSS_TOSS_TIME * _dabi.tempo + 0.05:
		_beat = Balance.VDPAIR_WALL_TOSS
		_dabi.throw_fire()


# --- 겁화와 해일 ---

## 가운데에서 불바다가 넓어지고, 한쪽에서 밀려온 물결이 그것을 끈다. 물결에는 빈틈이 하나 있다.
func tide(count: int) -> void:
	_tides = count
	_dabi.fire.clear()
	_begin("tide", "겁화와 해일", 0.0)
	_left = INF
	var center := _area.get_center()
	_dabi._dash(center, 520.0)
	_vector._dash(Vector2(center.x, _area.position.y + 40.0), 520.0)
	_tide_wait = 0.0
	_dabi._after(GATHER, func(): _tide_wait = _dabi.blaze(center, Balance.VDPAIR_TIDE_FIRE) * _dabi.tempo)


func _step_tide(delta: float) -> void:
	if _waves.is_empty():
		if _tide_wait <= 0.0:
			return
		_tide_wait -= delta
		if _tide_wait <= 0.0:
			_dabi.fire.sea.burns = true
			_raise_waves()
		return
	_dabi._motion.hold("inferno")
	for wave in _waves:
		var before: float = wave.front
		wave.front += Balance.VDPAIR_TIDE_SPEED * delta
		if before < 0.0 and wave.front >= 0.0:
			_vector._motion.strike("wave")
			_vector.shaken.emit(6.0)
			wave.band = _vector.danger.add_moving(_wave_shape(wave, 0.0, 0.0))
			wave.band.warned = false
		if wave.front < 0.0:
			continue
		var back: float = maxf(wave.front - Balance.VDPAIR_TIDE_DEPTH, 0.0)
		if back >= _length(): # 무대를 모두 지나갔다.
			_vector.danger.remove_moving(wave.band)
			continue
		wave.band.shape = _wave_shape(wave, back, minf(wave.front, _length()))
		_dabi.fire.douse(func(at): return _along(at) <= wave.front)
		_strike(wave)
	for i in _waves.size():
		_show_view(i)
	if _waves[-1].front > _length() + Balance.VDPAIR_TIDE_DEPTH:
		_finish()


func _length() -> float:
	return _area.size.x if _way.x != 0.0 else _area.size.y


## 물결이 들어온 벽에서 at까지의 거리
func _along(at: Vector2) -> float:
	return (at - _area.get_center()).dot(_way) + _length() / 2.0


## 물결이 놓인 줄에서의 자리. 가운데가 0이다.
func _across(at: Vector2) -> float:
	return (at - _area.get_center()).dot(_way.orthogonal())


## 빈틈까지 이동 속도가 절반이어도 닿고, 가는 길에 불바다를 지나지 않는 쪽을 고른다.
func _raise_waves() -> void:
	_vector._act("wave", Balance.VDPAIR_TIDE_WARN)
	var time := Balance.VDPAIR_TIDE_WARN * _vector.tempo
	var speed := minf(Balance.BASE_MOVE_SPEED, _player.move_speed()) * 0.5
	var picks: Array[Dictionary] = []
	var limit := _area.size.x / 2.0 - Balance.VDPAIR_TIDE_GAP - 14.0
	for way: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
		_way = way
		var mine := _across(_player.position)
		var reach := speed * (time + _along(_player.position) / Balance.VDPAIR_TIDE_SPEED) * 0.9
		for part: float in [-1.0, -0.6, 0.6, 1.0]:
			var gap := clampf(mine + reach * part, -limit, limit)
			if absf(gap - mine) > Balance.VDPAIR_TIDE_GAP * 1.2 and absf(gap - mine) <= reach + 0.1 and _is_clear(_player.position, _player.position + way.orthogonal() * (gap - mine)):
				picks.append({"way": way, "gap": gap})
	if picks.is_empty(): # 어디로도 갈 수 없으면 서 있는 자리를 비운다.
		_way = Vector2.RIGHT
		picks.append({"way": _way, "gap": clampf(_across(_player.position), -limit, limit)})
	var pick: Dictionary = picks.pick_random()
	_way = pick.way
	var gap: float = pick.gap
	for i in _tides:
		_waves.append({"gap": gap, "front": -(time + i * Balance.VDPAIR_TIDE_NEXT) * Balance.VDPAIR_TIDE_SPEED, "view": {}, "band": {}, "struck": []})
		var next := (Balance.VDPAIR_TIDE_GAP + 3.0) * 2.0 * (1.0 if gap <= 0.0 else -1.0)
		gap = clampf(gap + next, -limit, limit)


## 두 점 사이의 길이 불바다에 닿지 않는지
func _is_clear(from: Vector2, to: Vector2) -> bool:
	var sea: Dictionary = _dabi.fire.sea
	return Geometry2D.get_closest_point_to_segment(sea.center, from, to).distance_to(sea.center) > sea.radius + SEA_MARGIN


## 들어온 벽에서 back부터 front까지를 덮는, 빈틈이 있는 자리
func _wave_shape(wave: Dictionary, back: float, front: float) -> DangerShape:
	var side := _way.orthogonal()
	var origin := _area.get_center() - _way * _length() / 2.0
	var wide := _area.size.x / 2.0
	var outline: Array[PackedVector2Array] = []
	for part: Vector2 in [Vector2(-wide, wave.gap - Balance.VDPAIR_TIDE_GAP), Vector2(wave.gap + Balance.VDPAIR_TIDE_GAP, wide)]:
		outline.append(PackedVector2Array([origin + _way * back + side * part.x, origin + _way * front + side * part.x, origin + _way * front + side * part.y, origin + _way * back + side * part.y]))
	return DangerShape.traced(outline, origin)


## 지나갈 자리를 미리 보여준다. 두 번째 물결은 첫 물결이 플레이어를 지난 다음에 보인다.
func _show_view(index: int) -> void:
	var wave: Dictionary = _waves[index]
	var mine := _along(_player.position)
	var is_next: bool = index == 0 or _waves[index - 1].front - Balance.VDPAIR_TIDE_DEPTH > mine
	var is_past: bool = wave.front > mine
	if is_next and not is_past and wave.view.is_empty():
		wave.view = _vector.danger.add_moving(_wave_shape(wave, 0.0, _length()))
	elif is_past and not wave.view.is_empty():
		_vector.danger.remove_moving(wave.view)
		wave.view = {}


func _strike(wave: Dictionary) -> void:
	for fighter in _vector._fighters():
		if fighter in wave.struck or fighter == _player and _player.is_hidden() or not wave.band.shape.has(fighter.position):
			continue
		if fighter.take_damage(Piece.dice(1, _vector.damage * _vector.heft(Balance.VDPAIR_TIDE_POWER)), _vector):
			wave.struck.append(fighter)


# --- 시련: 젖은 무대 ---

## 무대의 절반이 물에 잠기고, 다비가 그 물을 끓인다. 마른 쪽은 이동 속도가 절반이어도 닿는다.
func flood() -> void:
	_dabi.fire.clear()
	_begin("flood", "젖은 무대", 0.0)
	_left = Balance.VDPAIR_FLOOD_TIME + 0.2
	var half := _area.size / 2.0
	var reach := minf(Balance.BASE_MOVE_SPEED, _player.move_speed()) * 0.5 * Balance.VDPAIR_FLOOD_TIME * 0.9
	var wet: Array[Rect2] = [] # 플레이어가 서 있어서 옮겨야 하는 쪽을 먼저 고른다.
	var dry: Array[Rect2] = []
	for side: Rect2 in [Rect2(_area.position, Vector2(half.x, _area.size.y)), Rect2(_area.position + Vector2(half.x, 0), Vector2(half.x, _area.size.y)),
			Rect2(_area.position, Vector2(_area.size.x, half.y)), Rect2(_area.position + Vector2(0, half.y), Vector2(_area.size.x, half.y))]:
		if not side.has_point(_player.position):
			dry.append(side)
			continue
		var out := absf(_player.position.x - _area.get_center().x) if side.size.x < side.size.y else absf(_player.position.y - _area.get_center().y)
		if out <= reach:
			wet.append(side)
	_flood = (dry if wet.is_empty() else wet).pick_random()
	var middle := _flood.get_center().y
	var time := Balance.VDPAIR_FLOOD_TIME / _dabi.tempo
	_vector._act("pools", time)
	_dabi._act("ignite", time)
	_dabi._warn(DangerShape.line(Vector2(_flood.position.x, middle), Vector2(_flood.end.x, middle), _flood.size.y / 2.0), time, Balance.VDPAIR_FLOOD_POWER, func():
		_add_mist(_flood, 0.6, false)
		_flood = Rect2()
		_vector.shaken.emit(7.0))


# --- 그리기 ---

func _process(_delta: float) -> void:
	queue_redraw()
	_high.queue_redraw()


func _draw() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	for pool in _pools:
		var size: float = pool.radius * minf(_age / 0.35, 1.0)
		draw_circle(pool.at, size, Color(DEEP, 0.75))
		draw_circle(pool.at, size - 3.0, Color(WATER, 0.7))
		for i in 3:
			var ring := fmod(now * 0.5 + i / 3.0, 1.0) * size
			draw_arc(pool.at, ring, 0.0, TAU, 40, Color(LIGHT, 0.7 * (1.0 - ring / maxf(size, 1.0))), 1.0)
	if _flood.has_area():
		var part := minf(_age / 0.35, 1.0)
		draw_rect(_flood, Color(WATER, 0.35 * part))
		for i in 90:
			var at := _flood.position + Vector2(fposmod(i * 61.7 + now * 14.0, _flood.size.x), fposmod(i * 37.3, _flood.size.y))
			draw_rect(Rect2(at.round(), Vector2(5 + i % 4 * 3, 1)), Color(LIGHT, 0.75 * part * (0.5 + 0.5 * sin(now * 4.0 + i))))
		draw_rect(_flood, Color(LIGHT, part), false, 2.0)


func _draw_high() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	for mist in _mists:
		_draw_mist(mist, now)
	for drop in _drops:
		if drop.wait < FALL:
			for i in 16:
				var at := Vector2(_area.position.x + (i + 0.5) * 24.0, drop.y - 90.0 * drop.wait / FALL + (i % 3 - 1) * 10.0)
				_high.draw_rect(Rect2(at.round(), Vector2(2, 10)), LIGHT)
				_high.draw_rect(Rect2(at.round() + Vector2(0, 7), Vector2(2, 4)), Color.WHITE)
	if kind == "wall":
		_draw_wall(now)
	for wave in _waves:
		_draw_wave(wave, now)
	_high.draw_set_transform(Vector2.ZERO)


func _draw_mist(mist: Dictionary, now: float) -> void:
	var cell := Vector2(MIST.get_width() / float(MIST_FRAMES), MIST.get_height())
	var rect: Rect2 = mist.rect
	var gap := 30.0
	for row in maxi(roundi(rect.size.y / 44.0), 1):
		for i in int(rect.size.x / gap):
			var at := rect.position + Vector2((i + 0.5 + row % 2 * 0.4) * gap, (row + 0.7) * rect.size.y / maxi(roundi(rect.size.y / 44.0), 1))
			var frame := (int(now / 0.14) + i * 3 + row) % MIST_FRAMES
			_high.draw_texture_rect_region(MIST, Rect2((at - Vector2(cell.x / 2.0, cell.y - 6.0)).round(), cell), Rect2(Vector2(frame * cell.x, 0), cell), Color(1, 1, 1, 0.8 * clampf(mist.left / 0.4, 0.0, 1.0)))


## 다비를 둘러싼 물의 벽
func _draw_wall(now: float) -> void:
	var tall := 40.0 * minf(_age / 0.4, 1.0) * clampf(_left / 0.2, 0.0, 1.0)
	for i in 46:
		var x := i - 23.0
		var y := sqrt(1.0 - x * x / 529.0) * 9.0
		var wave := roundf(sin(now * 7.0 + i * 0.6) * 2.0)
		var top := _dabi.position.round() + Vector2(x, y - tall + wave)
		_high.draw_rect(Rect2(top, Vector2(1, tall - wave)), Color(WATER, 0.42 if absf(x) < 19.0 else 0.75))
		_high.draw_rect(Rect2(top, Vector2(1, 2)), Color.WHITE)
		if i % 6 == 0:
			_high.draw_rect(Rect2(top + Vector2(0, fmod(now * 50.0 + i * 13.0, maxf(tall - 8.0, 1.0))), Vector2(1, 8)), LIGHT)


func _draw_wave(wave: Dictionary, now: float) -> void:
	if wave.front < 0.0 or wave.front - Balance.VDPAIR_TIDE_DEPTH >= _length():
		return
	var cell := Vector2(CREST.get_width() / float(CREST_FRAMES), CREST.get_height())
	var origin := _area.get_center() - _way * _length() / 2.0
	var count := int(_area.size.x / cell.y)
	_high.draw_set_transform(origin, _way.angle())
	for i in count:
		var side := -_area.size.x / 2.0 + i * cell.y
		# 돌린 그림의 아래쪽은 orthogonal()의 반대쪽이다.
		if side + cell.y > -wave.gap - Balance.VDPAIR_TIDE_GAP + 2.0 and side < -wave.gap + Balance.VDPAIR_TIDE_GAP - 2.0:
			continue
		var back: float = wave.front - cell.x
		var shown := maxf(-back, 0.0) # 벽 밖으로 나간 부분은 그리지 않는다.
		var over := maxf(wave.front - _length(), 0.0)
		_high.draw_texture_rect_region(CREST, Rect2(back + shown, side, cell.x - shown - over, cell.y), Rect2(((int(now / 0.09) + i) % CREST_FRAMES) * cell.x + shown, 0, cell.x - shown - over, cell.y))

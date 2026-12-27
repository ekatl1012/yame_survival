class_name BossLuna
extends OfficeBoss
## 루나: 체력이 줄면 자물쇠를 풀고, 더 줄면 안대를 벗는다. 페이즈마다 쓰는 기술이 다르다.
## 공허의 시련에서는 메두사의 눈이 무대 전체에 닿아 거울 뒤에 숨어야 하고, 쓰러진 뒤에 한 번 더 버틴다.

signal shaken(power: float)
signal flashed(color: Color, time: float, power: float)

enum Phase { LOCKED, FREE, EYE }

const FREE_SPRITE := preload("res://assets/sprites/boss_luna_free.png")
const EYE_SPRITE := preload("res://assets/sprites/boss_luna_eye.png")
static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_luna.png")
static var FREE_MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_luna_free.png")
static var EYE_MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_luna_eye.png")
const SHARD := preload("res://assets/effects/luna_shard.png")
const HOLY := Color("fff8e6")
const GRAY := Color("b8bcc8")
const FAITH := Color("5b8ff0") ## 굳건한 신앙의 MP 막대
const FAITH_TINT := Color(0.8, 0.88, 1.25)
const HAND := Vector2(0, -32) ## 단검을 내미는 손의 높이. 동작에 그려진 칼날과 겹쳐 하나로 보인다.
const FLOOR := Vector2(0, -4) ## 시선이 깔리는 높이
const ORBIT := Vector2(23, 9)
const BURST_DRAWN := 100.0 ## 그림에 그려진 크기
const TAINT_DRAWN := 200.0
const WARP_DRAWN := 80.0
const STAB_DRAWN := 88.0
const MEDUSA_DRAWN := 120.0
const STARE_DRAWN := 200.0
const FAN := 0.9 ## 깨진 거울이 루나의 둘레에서 벌어진 각도의 절반(라디안)
const FAN_REACH := 46.0
const PAST := 34.0 ## 파편이 노린 자리를 지나 더 날아가는 길이
const FLY_TIME := 0.16
const NOTICE := 0.35 ## 예고를 보고 발을 떼기까지(초)
const EYE_READY := 0.5 ## 거울 뒤로 뛰기 전에 알아채는 시간(초)
const TOP := 52.0 ## 거울에 비친 눈: 무대 위쪽에 서는 자리

var phase := Phase.LOCKED
var shards := 0 ## 깨진 거울
var is_holding := false ## 굳건한 신앙으로 버티는 중

var _shard_wait := 0.0
var _warp_wait := 0.0
var _veil := 0.0 ## 안대를 벗고 있다. 그동안 서로 공격할 수 없다.
var _medusa_wait := 0.0
var _stare_wait := 0.0
var _stare := {} ## 마안 {hand, way, charge, left, tick}
var _mirrors: LunaMirrors
var _refill := 0.0 ## 큰 거울이 다시 채워질 때까지
var _over := Node2D.new() ## 몸 위에 그리는 파편


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	second_line = Balance.LUNA_LINES[0]
	stagger_time = 3.0
	keep = 40.0
	_skills = [_burst]
	_set_motion(MOVES, BossMotion.ROWS.luna)
	_over.draw.connect(_draw_shards)
	add_child(_over)


func setup(player: Player, effects: Effects, area: Rect2) -> void:
	super(player, effects, area)
	_mirrors = LunaMirrors.new()
	_effects.add_child(_mirrors)


func status() -> String:
	if is_holding:
		return "굳건한 신앙"
	return "거울 파편 %d/%d" % [shards, Balance.LUNA_SHARDS] if phase == Phase.LOCKED and shards > 0 else ""


func status_icon() -> String:
	return "mirror" if phase == Phase.LOCKED and not is_holding else ""


func stride() -> float:
	return super() * (Balance.LUNA_FAITH_SLOW if is_holding else 1.0)


func step(delta: float, alone: bool) -> void:
	_shard_wait -= delta
	_over.queue_redraw()
	if _veil > 0.0 and is_able():
		_step_veil(delta)
	super(delta, alone)
	if is_holding and _flash <= 0.0 and _stun <= 0.0:
		_sprite.modulate *= FAITH_TINT
		_motion.modulate = _sprite.modulate
	if is_able() and phase == Phase.FREE and _motion.texture != FREE_MOVES and not is_casting(): # 봉인을 풀다가 끊겼으면 다시 푼다.
		_unlock()
	if is_able() and phase == Phase.FREE and _motion.texture == FREE_MOVES and not is_holding and hp < max_hp * Balance.LUNA_LINES[1]:
		_unveil()
	_step_refill(delta)


func _passive_step(delta: float) -> void:
	_medusa_wait -= delta
	_stare_wait -= delta
	if phase == Phase.FREE:
		_warp_wait -= delta
	if not _stare.is_empty():
		_step_stare(delta)


# --- 기술 고르기 ---

func _use_gimmick() -> bool:
	if phase == Phase.LOCKED and shards >= Balance.LUNA_SHARDS:
		_throw_shards()
		return true
	if phase == Phase.FREE and _warp_wait <= 0.0:
		_warp()
		return true
	return false


## 지금 쓸 수 있는 기술 가운데 방금 쓴 것과 다른 것을 쓴다. 쓸 것이 없으면 걸어서 다가간다.
func _use_skill() -> void:
	if _use_gimmick():
		in_gimmick = true
		return
	var open: Array[Callable] = _skills.filter(_can_use)
	if open.size() > 1 and _last >= 0 and _last < _skills.size():
		open.erase(_skills[_last])
	if open.is_empty():
		_wait = 0.15
		return
	var skill: Callable = open.pick_random()
	_last = _skills.find(skill)
	skill.call()


func _can_use(skill: Callable) -> bool:
	if is_locked(skill.get_method()) and _skills.size() > 1:
		return false
	match skill.get_method():
		&"_stab": return _player.stunned <= 0.0 and position.distance_to(_player.position) <= Balance.LUNA_STAB_NEAR
		&"_medusa": return _player.stunned <= 0.0 and _medusa_wait <= 0.0
		&"_gaze": return _stare_wait <= 0.0
	return true


## 예고를 보고 걸어서 빠져나갈 수 있는 가장 넓은 모양의 반지름. make는 반지름을 받아 모양을 만든다.
## 벽이나 구석에 몰려 있으면 자리를 좁혀, 나갈 곳을 하나는 남긴다.
func _fair_radius(radius: float, time: float, make: Callable) -> float:
	var walk := minf(_player.move_speed(), Balance.BASE_MOVE_SPEED * 1.1) * maxf(time * tempo - NOTICE, 0.0) - 2.0
	var inner := _area.grow(-6.0)
	var size := radius
	while size > radius * 0.4:
		var shape: DangerShape = make.call(size)
		for i in 24:
			var way := Vector2.from_angle(TAU * i / 24.0)
			for part: float in [0.5, 1.0]:
				var at := (_player.position + way * walk * part).clamp(inner.position, inner.end)
				if not shape.has(at) and not shape.has(at + way * 3.0):
					return size
		size -= 5.0
	return size


func _fair_circle(at: Vector2, radius: float, time: float) -> float:
	return _fair_radius(radius, time, func(size: float): return DangerShape.circle(at, size))


# --- 1페이즈 ---

## 신성 방출: 둘레의 원
func _burst() -> void:
	noted.emit("신성 방출")
	var data: Array = Balance.LUNA_BURST
	_act("burst", data[0])
	var at := position
	var radius := _fair_circle(at, data[1], data[0])
	_warn_circle(at, radius, data[0], data[2], func():
		_effects.play("luna_burst", at, 0.0, radius / BURST_DRAWN)
		shaken.emit(3.0))


## 깨진 거울: 맞을 때마다 파편이 하나씩 떠오른다.
func hit(amount: float, push: Vector2) -> bool:
	if phase == Phase.LOCKED and _shard_wait <= 0.0 and shards < Balance.LUNA_SHARDS and is_able():
		_shard_wait = Balance.LUNA_SHARD_REST
		shards += 1
	return super(amount, push)


## 파편 여섯이 둘레에 벌어졌다가 플레이어가 선 자리로 한꺼번에 날아간다.
func _throw_shards() -> void:
	noted.emit("깨진 거울")
	shards = 0
	var data: Array = Balance.LUNA_SHARD_LINE
	_act("shards", data[0])
	var goal := _player.position
	var back := _aim()
	for i in Balance.LUNA_SHARDS:
		var from := position + back.rotated(lerpf(-1.0, 1.0, i / (Balance.LUNA_SHARDS - 1.0)) * (PI / 2.0 + FAN)) * FAN_REACH
		var way := from.direction_to(goal)
		var to := goal + way * PAST
		_warn(DangerShape.line(from, to, data[1]), data[0], data[2], _show_shard.bind(from, to))


func _show_shard(from: Vector2, to: Vector2) -> void:
	_motion._time = BossMotion.HIT_STEP * 3.0 # 동작에 그려진 파편은 건너뛴다. 날아가는 여섯과 겹쳐 보인다.
	shown.emit("_fly_shard", [from, to])
	_fly_shard(from, to).tween_callback(func(): _effects.play("luna_shatter", to + CHEST, from.angle_to_point(to)))


func _fly_shard(from: Vector2, to: Vector2) -> Tween:
	var shard := Sprite2D.new()
	shard.texture = SHARD
	shard.position = from + CHEST
	shard.rotation = from.angle_to_point(to)
	_effects.add_child(shard)
	var tween := shard.create_tween()
	tween.tween_property(shard, "position", to + CHEST, FLY_TIME)
	tween.tween_callback(shard.queue_free)
	return tween


# --- 2페이즈 ---

func _on_second() -> void:
	shards = 0
	_unlock()


## 자물쇠를 풀고 회색 기운을 크게 내뿜는다.
func _unlock() -> void:
	noted.emit("봉인 해제")
	phase = Phase.FREE
	_last = -1
	_skills = [_taint, _stab]
	_warp_wait = _warp_every() * 0.5
	var data: Array = Balance.LUNA_UNLOCK
	_act("unlock", data[0])
	var at := position
	var radius := _fair_circle(at, data[1], data[0])
	_warn_circle(at, radius, data[0], data[2], func():
		_sprite.texture = FREE_SPRITE
		_motion.texture = FREE_MOVES
		_effects.play("luna_burst_free", at, 0.0, radius / BURST_DRAWN)
		flashed.emit(GRAY, 0.35, 0.35)
		shaken.emit(7.0))


func _warp_every() -> float:
	return Balance.LUNA_WARP_EVERY_TRIAL if trial else Balance.LUNA_WARP_EVERY


## 오염된 거울: 플레이어를 가운데 두고 세 방향(시련에서는 여섯)으로 뻗는 줄
func _taint() -> void:
	noted.emit("오염된 거울")
	var data: Array = Balance.LUNA_TAINT
	_act("mirror", data[0])
	var from := _player.position
	var turn := randf() * TAU
	var count := 6 if trial else 3
	for i in count:
		var to := _until_wall(from, Vector2.from_angle(turn + TAU * i / count), Balance.LUNA_TAINT_LENGTH)
		if from.distance_to(to) < 24.0: # 벽에 바싹 붙은 쪽
			continue
		_mirrors.show_small(to, data[0] * tempo + 0.12)
		_warn(DangerShape.line(from, to, data[1]), data[0], data[2], func(): _show_line("luna_taint", to + CHEST, from + CHEST, TAINT_DRAWN, true))


## from에서 way로 length만큼. 무대 끝에서 멈춘다.
func _until_wall(from: Vector2, way: Vector2, length: float) -> Vector2:
	var wall := _across(from, way)[1]
	return wall if from.distance_to(wall) < length else from + way * length


## 공간 왜곡: 플레이어의 등 뒤에 나타나 좁은 부채꼴을 벤다.
func _warp() -> void:
	noted.emit("공간 왜곡")
	_warp_wait = _warp_every()
	var data: Array = Balance.LUNA_WARP
	var inner := Rect2(_area.position + Vector2(20, 30), _area.size - Vector2(40, 38))
	var behind := _player.position - _player.facing * Balance.LUNA_WARP_GAP
	if not inner.has_point(behind): # 등 뒤가 벽이면 옆으로 돌아 나온다.
		var side := _player.facing.orthogonal() * Balance.LUNA_WARP_GAP
		behind = _player.position + (side if inner.has_point(_player.position + side) else -side)
	_effects.shatter(position + CHEST)
	position = behind.clamp(inner.position, inner.end)
	_was = position # 잔상을 남기지 않는다.
	_effects.shatter(position + CHEST)
	_act("warp", data[0])
	var from := position
	var way := _aim()
	_sprite.flip_h = way.x < 0.0
	_warn(DangerShape.arc(from, way, data[1], deg_to_rad(Balance.LUNA_WARP_ANGLE)), data[0], data[2],
			func(): _effects.play("luna_warp", from + CHEST, way.angle(), data[1] / WARP_DRAWN, false, way.x < 0.0))


## 혼돈의 단검: 앞을 짧게 찌른다. 안대를 벗기 전에는 MP도 함께 깎는다.
func _stab() -> void:
	noted.emit("혼돈의 단검")
	var data: Array = Balance.LUNA_STAB
	_act("stab", data[0])
	var from := position
	var way := _aim()
	var to := from + way * Balance.LUNA_STAB_LENGTH
	var is_free := phase == Phase.FREE
	_warn(DangerShape.line(from, to, data[1]), data[0], data[2], func(): _show_line("luna_chaos", from + HAND, to + HAND, STAB_DRAWN, true), func(fighter: Fighter):
		if fighter == _player and is_free:
			_player.lose_mp(_player.stats.max_mp() * Balance.LUNA_STAB_MP))


# --- 3페이즈 ---

## 안대를 벗는다. 그동안에는 서로 공격할 수 없다.
func _unveil() -> void:
	_stop()
	noted.emit("벗은 안대")
	phase = Phase.EYE
	_last = -1
	_skills = [_medusa, _gaze, _stab]
	_medusa_wait = 0.0
	_stare_wait = 3.0
	_veil = Balance.LUNA_VEIL_TIME
	_motion.wind("unveil", _veil)


func _step_veil(delta: float) -> void:
	_veil -= delta
	_busy = maxf(_busy, 0.1)
	if _veil > 0.0:
		return
	_sprite.texture = EYE_SPRITE
	_motion.texture = EYE_MOVES
	_motion.land()
	flashed.emit(HOLY, 0.3, 0.35)
	_wait = 0.4
	if trial:
		var center := _area.get_center()
		_mirrors.spots = [center + Vector2(-100, 0), center + Vector2(0, 66), center + Vector2(100, 0)] as Array[Vector2]
		_mirrors.fill()


func lose(amount: float) -> bool:
	if _veil > 0.0:
		return false
	if trial and not is_holding and amount >= hp:
		_hold_on()
		return false
	if not is_holding:
		return super(amount)
	hp -= amount # 버티는 동안에는 더 흐트러지지 않는다.
	return hp <= 0.0


func reduce(amount: float) -> float:
	return 0.0 if _veil > 0.0 else super(amount)


func stun(time: float) -> void:
	if _veil <= 0.0:
		super(time)


## 메두사의 눈: 시야 안이면 다치지 않고 굳는다. 시련에서는 무대 전체에 닿는다.
func _medusa() -> void:
	if trial:
		_mirror_eye()
		return
	noted.emit("메두사의 눈")
	_medusa_wait = Balance.LUNA_MEDUSA_REST
	var data: Array = Balance.LUNA_MEDUSA
	_act("medusa", data[0])
	var from := position
	var way := _aim()
	var make := func(size: float): return DangerShape.arc(from, way, size, deg_to_rad(data[2]))
	var radius := _fair_radius(data[1], data[0], make)
	danger.warn_shape(self, make.call(radius), data[0] * tempo, func(fighters: Array[Fighter]):
		_motion.land()
		_effects.play("luna_medusa_wide", from + FLOOR, way.angle(), radius / MEDUSA_DRAWN)
		_freeze(fighters))


func _freeze(fighters: Array[Fighter]) -> void:
	for fighter in fighters:
		fighter.stunned = maxf(fighter.stunned, Balance.LUNA_MEDUSA_STUN)


## 거울에 비친 눈: 큰 거울 뒤만 안전하다. 나를 막은 거울은 깨지고, 제 눈을 본 루나가 굳는다.
## 가장 가까운 거울 뒤까지 걸어갈 시간은 늘 준다.
func _mirror_eye() -> void:
	noted.emit("거울에 비친 눈")
	_medusa_wait = Balance.LUNA_EYE_REST
	_refill = 0.0
	_mirrors.fill()
	var eye := Vector2(_area.get_center().x, _area.position.y + TOP)
	_dash(eye, 520.0)
	var border := PackedVector2Array([_area.position, Vector2(_area.end.x, _area.position.y), _area.end, Vector2(_area.position.x, _area.end.y)])
	var outline: Array[PackedVector2Array] = [border]
	var far := INF
	for at in _mirrors.standing():
		outline.append_array(Geometry2D.intersect_polygons(border, _mirrors.shadow(at, eye)))
		far = minf(far, _player.position.distance_to(at + eye.direction_to(at) * 26.0))
	var time := maxf(Balance.LUNA_MEDUSA[0], (EYE_READY + far / minf(_player.move_speed(), Balance.BASE_MOVE_SPEED * 1.1)) / tempo)
	_act("medusa", time)
	_mirrors.is_shining = true
	danger.warn_shape(self, DangerShape.traced(outline, eye), time * tempo, _open_eye.bind(eye))


func _open_eye(fighters: Array[Fighter], eye: Vector2) -> void:
	_motion.land()
	_mirrors.is_shining = false
	_refill = Balance.LUNA_EYE_STUN
	for i in 3:
		_effects.play("luna_medusa_wide", eye + FLOOR, PI / 2.0 + (i - 1) * 1.2, 1.8)
	flashed.emit(HOLY, 0.3, 0.4)
	shaken.emit(5.0)
	_freeze(fighters)
	for at in _mirrors.standing():
		if Geometry2D.is_point_in_polygon(_player.position, _mirrors.shadow(at, eye)):
			_mirrors.shatter(at)
			for i in 3:
				_effects.shatter(at + Vector2((i - 1) * 12.0, -16.0 - i * 14.0))
			stun(Balance.LUNA_EYE_STUN)
			return


## 눈이 끝나면 거울은 다시 셋이 된다.
func _step_refill(delta: float) -> void:
	if _refill <= 0.0:
		return
	_refill -= delta
	if _refill <= 0.0 and _mirrors.standing().size() < _mirrors.spots.size():
		_mirrors.fill()


## 마안: 가만히 힘을 모은 뒤 5초 동안 바라본다. 시선은 플레이어를 천천히 따라간다.
func _gaze() -> void:
	noted.emit("마안")
	_stare_wait = Balance.LUNA_STARE_REST
	var way := _aim()
	# 굳어 있는 상대에게 쓸 때에도 풀린 뒤에 비켜설 틈을 남긴다.
	var charge := maxf(Balance.LUNA_STARE[0] * tempo, _player.stunned + 0.9)
	_sprite.flip_h = way.x < 0.0
	_motion.wind("gaze", charge)
	_stare = {"way": way, "charge": charge, "left": Balance.LUNA_STARE_TIME, "tick": 0.0, "hand": danger.add_moving(_stare_shape(way))}


func _stare_shape(way: Vector2) -> DangerShape:
	return DangerShape.arc(position, way, Balance.LUNA_STARE[1], deg_to_rad(Balance.LUNA_STARE[2]))


func _step_stare(delta: float) -> void:
	_busy = maxf(_busy, 0.1)
	if _stare.charge > 0.0:
		_stare.charge -= delta
		if _stare.charge <= 0.0:
			_stare.hand.warned = false
		return
	var turn := Balance.LUNA_STARE_TURN * delta
	_stare.way = _stare.way.rotated(clampf(_stare.way.angle_to(position.direction_to(_player.position)), -turn, turn))
	_stare.hand.shape = _stare_shape(_stare.way)
	_sprite.flip_h = _stare.way.x < 0.0
	_motion.hold("gaze")
	_stare.left -= delta
	_stare.tick -= delta
	if _stare.tick <= 0.0:
		_stare.tick += Balance.LUNA_STARE_EVERY
		_effects.play("luna_stare", position + FLOOR, _stare.way.angle(), Balance.LUNA_STARE[1] / STARE_DRAWN)
		var fighters: Array[Fighter] = _player.company()
		for fighter in fighters:
			if _stare.hand.shape.has(fighter.position) and not (fighter == _player and _player.is_hidden()):
				fighter.seep(Piece.dice(1, damage * Balance.LUNA_STARE_POWER), self)
	if _stare.left <= 0.0:
		_end_stare()
		_motion.land()


func _end_stare() -> void:
	if not _stare.is_empty():
		danger.remove_moving(_stare.hand)
		_stare = {}


# --- 공허의 시련 ---

## 굳건한 신앙: 체력이 다하면 MP 막대로 한 번 더 버틴다. 느려지지만 기술은 계속 쓴다.
func _hold_on() -> void:
	is_holding = true
	max_hp *= Balance.LUNA_FAITH
	hp = max_hp
	bar_color = FAITH
	second = true
	noted.emit("굳건한 신앙")
	flashed.emit(FAITH, 0.35, 0.35)
	shaken.emit(5.0)


# --- 정리와 그리기 ---

func _stop() -> void:
	super()
	_end_stare()
	if _mirrors:
		_mirrors.is_shining = false
		_mirrors.clear_small()


func _leave() -> void:
	if _mirrors:
		_mirrors.queue_free()
		_mirrors = null


func _ghost_color() -> Color:
	return GRAY


## 몸 둘레를 도는 거울 파편
func _draw_shards() -> void:
	var size := SHARD.get_size()
	for i in shards:
		var angle := _time * 1.6 + TAU * i / Balance.LUNA_SHARDS
		var at := Vector2(cos(angle), sin(angle)) * ORBIT + Vector2(0, -22 + sin(_time * 3.0 + i) * 2.0)
		_over.draw_set_transform(at.round(), 0.0, Vector2.ONE)
		_over.draw_texture(SHARD, -size / 2.0)
	_over.draw_set_transform(Vector2.ZERO)

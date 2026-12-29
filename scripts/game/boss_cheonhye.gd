class_name BossCheonhye
extends OfficeBoss
## 이천혜: 걸은 자리가 바다가 되고, 오래 끌수록 서로 더 아프다. 유령 함대로 무대를 덮고, 체력이 절반 아래면 파천살-삼연을 쓴다.

signal shaken(power: float)
signal flashed(color: Color, time: float, strength: float)
signal vanished
signal returned

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_cheonhye.png")
const TINT := Color(0.8, 0.72, 0.88) ## 내 이천혜의 연출과 헷갈리지 않게 가라앉힌다.
const FOAM := Color("d8e4ff")

var sea := SeaFloor.new(true)
var fleet := GhostFleet.new(true)
var frenzy := 0 ## 귀살이 쌓인 수
var eyes: Array[Vector2] = [] ## 파천살-삼연을 피할 폭풍의 눈

var _frenzy_wait := Balance.CHH_BOSS_GWISAL_EVERY
var _hide := 0.0 ## 귀신 걸음걸이로 사라져 있는 시간
var _hide_wait := Balance.CHH_BOSS_HIDE_EVERY * 0.6
var _aloft := 0.0 ## 파천살-삼연으로 떠 있는 시간
var _sky_wait := 0.0
var _rest := 0.0 ## 내려친 뒤 멈춰 있는 시간
var _last_step := Vector2.INF
var _fair_speed := BossValentina.FAIR_SPEED
var _shade: Sprite2D
var _top := Node2D.new()


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	_shade = get_child(0)
	keep = 60.0
	skill_interval = Balance.CHH_BOSS_INTERVAL
	max_hp *= Balance.CHH_BOSS_HP
	hp = max_hp
	_fair_speed += BossValentina.FAIR_SPEED_STEP * maxi(wave - 10, 0)
	_skills = [_cut_twice, _song, _fleet, _sunsal, _three, _pacheon]
	_set_motion(MOVES, BossMotion.ROWS.cheonhye)
	_top.top_level = true
	_top.z_as_relative = false
	_top.z_index = 2
	_top.draw.connect(_draw_top)
	for part: Node2D in [sea, fleet, _top]:
		add_child(part)


func status() -> String:
	return "귀살 %d" % frenzy + ("  숨 고르기" if _rest > 0.0 else "")


func status_icon() -> String:
	return "chh_gwisal"


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	sea.step(delta)
	fleet.step(delta)
	_rest = maxf(_rest - delta, 0.0)
	_frenzy_wait -= delta
	if _frenzy_wait <= 0.0:
		_frenzy_wait += Balance.CHH_BOSS_GWISAL_EVERY
		if frenzy < Balance.CHH_BOSS_GWISAL_MOST:
			frenzy += 1
			noted.emit("귀살")
	_spread()
	_show_body()
	_top.queue_redraw()


## 다른 사람의 화면
func hold(_me: Player, _delta: float) -> void:
	_top.queue_redraw()


func _passive_step(delta: float) -> void:
	_sky_wait = maxf(_sky_wait - delta, 0.0)
	_hide_wait = maxf(_hide_wait - delta, 0.0)
	if _hide > 0.0:
		_step_hide(delta / (Trials.boss("hurry") if trial else 1.0))


## 귀살과 바다
func _against(fighter: Fighter) -> float:
	return (1.0 + frenzy * Balance.CHH_BOSS_GWISAL.x) * (1.0 + Balance.CHH_BOSS_SEA_HURT if sea.covers(fighter.position) else 1.0)


func reduce(amount: float) -> float:
	return super(amount) * (1.0 + frenzy * Balance.CHH_BOSS_GWISAL.y) * (1.0 + Balance.CHH_BOSS_REST_HURT if _rest > 0.0 else 1.0)


func _on_second() -> void:
	skill_interval *= Balance.CHH_BOSS_SECOND


func _use_gimmick() -> bool:
	if second and _sky_wait <= 0.0:
		_sky()
	elif _hide_wait <= 0.0:
		_vanish()
	else:
		return false
	return true


## 순살의 자리가 다시 터지기를 기다리는 동안에는 움직인다.
func is_casting() -> bool:
	return _busy > 0.0 or danger.zones.any(func(zone): return zone.owner == self and not zone.get("echo", false))


# --- 대해의 군주 ---

## 걸은 자리가 바다가 된다. 시련에서는 파천살-삼연이 끝날 때까지 마르지 않는다.
func _spread() -> void:
	if is_unseen() or _last_step.distance_to(position) < Balance.CHH_SEA_STEP:
		return
	_last_step = position
	if sea.is_deep(position, Balance.CHH_BOSS_SEA.x * 0.5) and trial:
		return
	if trial and sea.patches.size() >= Balance.CHH_BOSS_SEA_MOST:
		sea.patches.pop_front()
	sea.add(position, Balance.CHH_BOSS_SEA.x, SeaFloor.FOREVER if trial else Balance.CHH_BOSS_SEA.y)


# --- 귀신 걸음걸이 ---

func is_unseen() -> bool:
	return _hide > 0.0 or _aloft > 0.0


func _show_body() -> void:
	_motion.self_modulate.a = 0.0 if is_unseen() else 1.0
	_shade.visible = not is_unseen()


func figure() -> Array[Sprite2D]:
	return [] if is_unseen() else super()


## 사라졌다 나타난 것은 돌진이 아니다.
func _leave_ghost(delta: float) -> void:
	if is_unseen() or _was.is_finite() and position.distance_to(_was) > 40.0:
		_was = position
	else:
		super(delta)


func _ghost_color() -> Color:
	return Color(0.45, 0.6, 0.95)


func _vanish() -> void:
	noted.emit("귀신 걸음걸이")
	_hide_wait = Balance.CHH_BOSS_HIDE_EVERY
	_hide = Balance.CHH_BOSS_HIDE
	_busy = 0.1
	_effects.play_behind("chh_song", position, 0.4, true, TINT)
	vanished.emit()


## 잔물결로 자리를 알리며 등 뒤로 돌아가 순살을 쓴다.
func _step_hide(delta: float) -> void:
	_hide = maxf(_hide - delta, 0.0)
	_busy = maxf(_busy, 0.05)
	var goal := _inside(_player.position - _player.facing * 70.0)
	position = position.move_toward(goal, WALK_SPEED * 2.2 * delta)
	if _hide > 0.0:
		return
	_was = position
	_busy = 0.0
	_effects.play_behind("chh_song", position, 0.4, false, TINT)
	returned.emit()
	_sunsal()


func _inside(at: Vector2) -> Vector2:
	return at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))


# --- 예고 ---

## 빨간 자리에서 way_out만큼 걸어 나올 시간보다 예고가 짧지 않게 한다. 시련에서는 봐주지 않는다.
func _fair(way_out: float, time: float) -> float:
	return time if trial else maxf(time, (BossValentina.NOTICE + way_out / (_fair_speed * (1.0 - Balance.CHH_BOSS_SEA_SLOW))) / tempo)


func _face(way: Vector2) -> void:
	if absf(way.x) > 0.05:
		_sprite.flip_h = way.x < 0.0


# --- 기술 ---

## 검술 연마: 앞을 두 번 벤다.
func _cut_twice() -> void:
	noted.emit("검술 연마")
	var cut := Balance.CHH_BOSS_CUT
	_slash("cut", _aim(), cut.x, cut.y, cut.z, Balance.CHH_BOSS_CUT_POWER)
	_after(_fair(cut.x * 0.5, cut.z), func(): _slash("cut2", _aim(), cut.x, cut.y, cut.z * 0.7, Balance.CHH_BOSS_CUT_POWER))


## 부채꼴로 한 번 벤다.
func _slash(move: String, way: Vector2, radius: float, angle: float, time: float, ratio: float) -> void:
	var at := position
	time = _fair(radius * 0.5, time)
	_face(way)
	_act(move, time, true)
	_warn(DangerShape.arc(at, way, radius, deg_to_rad(angle)), time, ratio, func():
		_effects.play("chh_three", at + CHEST * 0.5, way.angle(), radius / CheonhyeSkills.THREE_DRAWN, false, move in ["cut2", "three2"], TINT)
		shaken.emit(2.0))


## 칼의 노래: 고리가 세 번 퍼진다. 고리마다 틈이 하나씩 있다.
func _song() -> void:
	noted.emit("칼의 노래")
	var at := position
	var wide := Balance.CHH_BOSS_SONG_WIDE
	var time := _fair(wide * 0.7, Balance.CHH_BOSS_SONG_TIME)
	_act("song", time)
	for i in 3:
		var hole := _aim().angle() + randf_range(0.5, 1.1) * (1.0 if randf() < 0.5 else -1.0)
		_warn(_broken_ring(at, wide * i, wide * (i + 1), hole), time + Balance.CHH_BOSS_SONG_GAP * i, Balance.CHH_BOSS_SONG_POWER, func():
			_effects.play_behind("chh_song", at, wide * (i + 1) / CheonhyeSkills.SONG_DRAWN, false, TINT)
			shaken.emit(1.5))


## hole 쪽이 트인 고리
static func _broken_ring(center: Vector2, inner: float, outer: float, hole: float) -> DangerShape:
	var half := Balance.CHH_BOSS_SONG_HOLE
	var points := PackedVector2Array()
	var from := PackedVector2Array()
	for side: Array in [[outer, 0, 40], [maxf(inner, 1.0), 40, 0]]:
		for turn in 41:
			var ray := Vector2.from_angle(hole + half + (TAU - half * 2.0) * lerpf(side[1], side[2], turn / 40.0) / 40.0)
			points.append(center + ray * side[0])
			from.append(center + ray * maxf(inner, 1.0))
	return DangerShape.formed(points, from)


## 유령 함대: 줄마다 포격한다. 두 줄은 비어 있다. 체력이 절반 아래면 내 자리를 차례로 겨눈다.
func _fleet() -> void:
	noted.emit("유령 함대")
	_act("fleet", 0.7)
	if second:
		_aim_fleet()
		return
	var is_right := randf() < 0.5
	_volley(is_right)
	if trial: # 반대쪽에서 한 번 더 온다.
		_after(1.0, _volley.bind(not is_right))


func _volley(is_right: bool) -> void:
	var count := Balance.CHH_BOSS_FLEET_ROWS
	var high := _area.size.y / count
	var mine := clampi(int((_player.position.y - _area.position.y) / high), 0, count - 1)
	var near := range(count).filter(func(row): return row != mine and absi(row - mine) <= 3)
	var free := [near.pick_random()]
	free.append(range(count).filter(func(row): return absi(row - free[0]) > 1).pick_random())
	var time := _fair(high * (absi(free[0] - mine) + 0.6), Balance.CHH_BOSS_FLEET_TIME)
	var rows: Array[Rect2] = []
	var start := _area.end.x if is_right else _area.position.x
	var goal := _area.position.x if is_right else _area.end.x
	var side := -1.0 if is_right else 1.0
	for row in count:
		if row in free:
			continue
		var y := _area.position.y + (row + 0.5) * high
		rows.append(Rect2(_area.position.x, roundf(y - high / 2.0), _area.size.x, roundf(y + high / 2.0) - roundf(y - high / 2.0)))
		var foot := Vector2(start - (GhostFleet.MUZZLE.x - 10.0 + 12.0 * (row % 2)) * side, y - 8.0 - GhostFleet.MUZZLE.y)
		fleet.launch(foot, foot, is_right, time * tempo - 0.12)
	_warn(DangerShape.lanes(rows, start), time, Balance.CHH_BOSS_FLEET_POWER, func(): shaken.emit(5.0))
	_after(time - 0.12 / tempo, func():
		for row in rows:
			var y := row.get_center().y - 8.0
			fleet.shoot(Vector2(start, y), Vector2(goal, y), 0.34))


## 배가 옮겨 다니며 내가 선 자리를 하나씩 겨눈다.
func _aim_fleet() -> void:
	var aim := Balance.CHH_BOSS_AIM
	var time := _fair(aim.x, aim.y)
	for i in Balance.CHH_FLEET_SHIPS:
		_after(i * aim.z, func():
			var at := _player.position
			var is_right := i % 2 == 1
			var edge := _area.end.x + 26.0 if is_right else _area.position.x - 26.0
			var foot := Vector2(edge, clampf(at.y + 15.0, _area.position.y + 20.0, _area.end.y + 10.0))
			fleet.launch(foot + Vector2(0, randf_range(-30, 30)), foot, is_right, time * tempo - 0.3)
			var ship: Array = fleet.ships[-1]
			_warn_circle(at, aim.x, time, Balance.CHH_BOSS_AIM_POWER, func():
				_effects.play("chh_boom", at + CheonhyeSkills.BOOM, 0.0, aim.x / 26.0, false, false, TINT)
				shaken.emit(1.5))
			_after(time - 0.3 / tempo, func(): fleet.shoot(GhostFleet.muzzle(ship), at + Vector2(0, -6), 0.3)))


## 순살: 곧게 베고 지나간다. 벤 자리는 2초 뒤 다시 터진다.
func _sunsal() -> void:
	noted.emit("순살")
	var from := position
	var way := _aim()
	var to: Vector2 = _across(from, way)[1]
	var half := Balance.CHH_BOSS_SUNSAL_HALF
	var time := _fair(half, Balance.CHH_BOSS_SUNSAL_TIME)
	_face(way)
	_act("dash", time, true)
	_warn(DangerShape.line(from, to, half), time, Balance.CHH_BOSS_SUNSAL_POWER, func():
		_show_cut(from, to)
		_dash(to - way * 12.0, 900.0)
		shaken.emit(3.0)
		_echo(from, to))


func _show_cut(from: Vector2, to: Vector2) -> void:
	_effects.play("chh_sunsal", from.lerp(to, 0.5) + CHEST * 0.5, from.angle_to_point(to), from.distance_to(to) / CheonhyeSkills.SUNSAL_DRAWN, false, to.x < from.x, TINT)


## 벤 자리에 남은 두 번째 피해. 기다리는 동안 보스는 하던 일을 한다.
func _echo(from: Vector2, to: Vector2) -> void:
	danger.warn_shape(self, DangerShape.line(from, to, Balance.CHH_BOSS_SUNSAL_HALF), Balance.CHH_SUNSAL_LATE, func(fighters: Array[Fighter]):
		_show_cut(from, to)
		for fighter in fighters:
			fighter.take_damage(Piece.dice(1, damage * heft(Balance.CHH_BOSS_SUNSAL_POWER) * _against(fighter)), self))
	danger.zones[-1]["echo"] = true


## 삼검식: 나아가며 세 번 벤다. 뒤로 갈수록 넓다.
func _three() -> void:
	noted.emit("삼검식")
	_three_step(0)


func _three_step(turn: int) -> void:
	var three := Balance.CHH_BOSS_THREE
	var way := _aim()
	var radius := three.x + three.y * turn
	var time := _fair(radius * 0.5, three.z * (1.0 if turn == 0 else 0.8))
	_slash(["three", "three2", "three3"][turn], way, radius, 70.0, time, Balance.CHH_BOSS_THREE_POWER)
	if turn < 2:
		_after(time + 0.05, func():
			_dash(position + _aim() * 30.0, 300.0)
			_after(0.12, _three_step.bind(turn + 1)))


## 파천검도: 뛰어들어 크게 내려친다. 맞은 자리는 바다가 된다.
func _pacheon() -> void:
	noted.emit("파천검도")
	var at := _inside(_player.position)
	var radius := Balance.CHH_BOSS_PACHEON.x
	var time := _fair(radius, Balance.CHH_BOSS_PACHEON.y)
	_face(position.direction_to(at))
	_act("pacheon", time)
	_after(time - 0.2 / tempo, func(): _dash(at - Vector2(-22.0 if _sprite.flip_h else 22.0, 0), 700.0))
	_warn_circle(at, radius, time, Balance.CHH_BOSS_PACHEON_POWER, func():
		_effects.play("chh_sky", at + CheonhyeSkills.SPLASH, 0.0, radius / CheonhyeSkills.SKY_DRAWN, false, false, TINT)
		_flood(at, radius)
		shaken.emit(5.0))


func _flood(at: Vector2, radius: float) -> void:
	sea.add(at, radius, SeaFloor.FOREVER if trial else Balance.CHH_BOSS_SEA.y)


# --- 파천살-삼연 ---

## 두 번 베어 폭풍을 남기고 하늘로 뛰어오른다. 폭풍의 눈만 안전하다.
func _sky() -> void:
	noted.emit("파천살-삼연")
	_sky_wait = Balance.CHH_BOSS_SKY_EVERY
	_dash_speed = 0.0
	var spots := _pick_eyes()
	var time := 0.95
	for i in 2:
		_after(i * (time + 0.15), func():
			_dash(spots[i], 420.0)
			_after(0.15, func(): _slash("three" if i == 0 else "three2", _aim(), Balance.CHH_BOSS_THREE.x, 70.0, time - 0.2, Balance.CHH_BOSS_THREE_POWER)))
	_after((time + 0.15) * 2.0 + 0.3, _rise.bind(spots))


## 폭풍을 세울 두 자리. 첫 자리는 걸어서 닿을 곳에 둔다.
func _pick_eyes() -> Array[Vector2]:
	var inner := _area.grow(-Balance.CHH_BOSS_STORM)
	var near := (_player.position + Vector2.from_angle(randf() * TAU) * randf_range(50.0, 80.0)).clamp(inner.position, inner.end).round()
	var list: Array[Vector2] = [near]
	for turn in 60:
		var at := Vector2(randf_range(inner.position.x, inner.end.x), randf_range(inner.position.y, inner.end.y)).round()
		if at.distance_to(near) > Balance.CHH_BOSS_STORM * 2.0 and at.distance_to(near) < (150.0 if trial else INF):
			list.append(at)
			return list
	list.append((_area.get_center() * 2.0 - near).clamp(inner.position, inner.end).round())
	return list


func _rise(spots: Array[Vector2]) -> void:
	var time := Balance.CHH_BOSS_SKY_TIME
	var closed := randi() % 2 if trial else -1 # 시련에서는 폭풍 하나의 눈이 닫혀 있다.
	eyes.clear()
	for i in spots.size():
		fleet.raise_storm(spots[i], time * tempo + 0.5, i != closed)
		if i != closed:
			eyes.append(spots[i])
			_warn(DangerShape.ring(spots[i], Balance.CHH_BOSS_EYE, Balance.CHH_BOSS_STORM), time * 0.4, Balance.CHH_BOSS_STORM_POWER)
	_effects.play("chh_boom", position + CheonhyeSkills.BOOM, 0.0, 1.0, false, false, TINT)
	_aloft = 1.0
	_effects.play("chh_song", position, 0.0, 0.5, false, false, TINT)
	vanished.emit()
	_warn(DangerShape.spared(_area, eyes.duplicate(), Balance.CHH_BOSS_EYE), time, Balance.CHH_BOSS_SKY_POWER, _fall)


func _fall() -> void:
	position = _inside(_area.get_center())
	if eyes.any(func(eye): return eye.distance_to(position) < Balance.CHH_BOSS_EYE + 24.0): # 숨은 사람의 위에 내리지 않는다.
		position = _inside(position + eyes[0].direction_to(position + Vector2(0.1, 0)) * (Balance.CHH_BOSS_EYE + 30.0))
	_was = position
	_aloft = 0.0
	eyes.clear()
	returned.emit()
	_effects.play("chh_sky", position + CheonhyeSkills.SPLASH, 0.0, 1.6, false, false, TINT)
	shaken.emit(10.0)
	flashed.emit(Cheonhye.LIGHT, 0.35, 0.35)
	if trial:
		sea.drain()
	else:
		_flood(position, Balance.CHH_PACHEON_SEA.x)
	_rest = Balance.CHH_BOSS_REST
	_busy = maxf(_busy, Balance.CHH_BOSS_REST)
	_motion.play("daze", 0.7)


func _draw_top() -> void:
	if _hide > 0.0: # 귀신 걸음걸이의 잔물결
		for i in 2:
			var age := fposmod(_time * 1.3 + i * 0.5, 1.0)
			_ripple(position, 5.0 + 15.0 * age, Color(FOAM, 0.85 * (1.0 - age)))
	for at in eyes: # 폭풍의 눈
		var glow := 0.5 + 0.5 * sin(_time * 6.0)
		_top.draw_circle(at, Balance.CHH_BOSS_EYE, Color(FOAM, 0.1 + 0.08 * glow))
		_top.draw_arc(at, Balance.CHH_BOSS_EYE, 0.0, TAU, 40, Color(FOAM, 0.75 + 0.25 * glow), 2.0)


func _ripple(at: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 25:
		points.append((at + Vector2.from_angle(TAU * i / 24.0) * Vector2(radius, radius * 0.5)).round())
	_top.draw_polyline(points, color, 1.0)


func _stop() -> void:
	super()
	fleet.clear()
	eyes.clear()
	_rest = 0.0
	if is_unseen():
		_hide = 0.0
		_aloft = 0.0
		returned.emit()


## 바다도 함께 빠진다.
func _leave() -> void:
	sea.clear()
	fleet.clear()

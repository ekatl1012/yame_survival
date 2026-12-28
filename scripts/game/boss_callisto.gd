class_name BossCallisto
extends OfficeBoss
## 칼리스토: 조망이 있는 동안은 단단하지만 약하게 때린다. 조망이 0이 되면 전시장을 닫고 거대한 구조물을 세운다.
## 20초마다 자동 인형을 만든다.

signal shaken(power: float)
signal flashed(color: Color, time: float, strength: float)
signal called(thing: Enemy, at: Vector2) ## 구조물을 세운다.
signal made(kinds: Array, spots: Array) ## 자동 인형을 부른다. Game이 dolls를 채운다.

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_callisto.png")
const DISSECT_DRAWN := 50.0 ## 그림 속 반지름
const TINT := Color(0.86, 0.72, 0.78) ## 내 티비아와 헷갈리지 않게 가라앉힌다.
const BONE := Color("f4ecd8")

var view := Balance.CAL_BOSS_VIEW ## 조망
var is_closed := false ## 폐장 시간을 이미 썼는지
var dolls: Array[Enemy] = []
var safe: Array[Vector2] = [] ## 폐장 시간의 안전한 원

var _fade := Balance.CAL_VIEW_EVERY
var _hurt_wait := 0.0
var _make_wait := Balance.CAL_BOSS_MAKE_EVERY * 0.4
var _rest := 0.0
var _fair_speed := BossValentina.FAIR_SPEED
var _floor := Node2D.new()


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	faction = "finger"
	keep = 58.0
	skill_interval = Balance.CAL_BOSS_INTERVAL
	max_hp *= Balance.CAL_BOSS_HP
	hp = max_hp
	if trial:
		view = Balance.CAL_BOSS_VIEW_TRIAL
	_fair_speed += BossValentina.FAIR_SPEED_STEP * maxi(wave - 10, 0)
	_skills = [_dissect, _rib, _bathe, _melody]
	_set_motion(MOVES, BossMotion.ROWS.callisto)
	_floor.top_level = true
	_floor.z_index = 1
	_floor.draw.connect(_draw_floor)
	add_child(_floor)


func status() -> String:
	return "%d" % view + ("  숨 고르기" if _rest > 0.0 else "")


func status_icon() -> String:
	return "cal_view"


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	_floor.queue_redraw()


func _passive_step(delta: float) -> void:
	if trial: # 시련에서도 조망과 인형의 간격은 그대로이다.
		delta /= Trials.boss("hurry")
	_rest = maxf(_rest - delta, 0.0)
	_make_wait = maxf(_make_wait - delta, 0.0)
	_fade -= delta
	if _fade <= 0.0:
		_fade += Balance.CAL_VIEW_EVERY
		_lose_view()


## 흐트러져 있어도 맞아서 줄어드는 간격은 흐른다.
func _tick(delta: float) -> bool:
	_hurt_wait = maxf(_hurt_wait - delta, 0.0)
	return super(delta)


# --- 걸작 티비아 ---

func _lose_view() -> void:
	view = maxi(view - 1, 0)


func reduce(amount: float) -> float:
	return super(amount) * (1.0 - Balance.CAL_VIEW_GUARD if view > 0 else 1.0)


func _against(_fighter: Fighter) -> float:
	return 1.0 - Balance.CAL_VIEW_GUARD if view > 0 else 1.0


## 출혈과 화상은 lose()로 바로 들어와서 세지 않는다.
func hit(amount: float, push: Vector2) -> bool:
	if _hurt_wait <= 0.0:
		_hurt_wait = Balance.CAL_VIEW_HURT
		_lose_view()
	return super(amount, push)


func _on_second() -> void:
	skill_interval *= Balance.CAL_BOSS_SECOND


func _use_gimmick() -> bool:
	if view <= 0 and not is_closed:
		_close()
		return true
	if _make_wait <= 0.0:
		_make_wait = Balance.CAL_BOSS_MAKE_EVERY
		return _make()
	return false


# --- 걸작 생성 ---

## 부를 자리가 없으면 false
func _make() -> bool:
	dolls = dolls.filter(func(mob): return is_instance_valid(mob) and mob.hp > 0.0)
	var room := Balance.CAL_BOSS_DOLLS_MAX - dolls.size()
	if room <= 0:
		return false
	var left := hp / max_hp
	var kinds := (["blade", "legs", "arms"] if left < 0.25 else ["legs"] if left < 0.5 else ["blade", "blade"]).slice(0, room)
	noted.emit("걸작 생성")
	_act("summon", 0.6)
	_after(0.6, func():
		_motion.land()
		var spots := []
		for i in kinds.size():
			spots.append(_inside(position + Vector2(((i + 1) / 2) * (1 if i % 2 else -1) * 34.0 + 22.0, 20.0)))
			_effects.play("cal_cage", spots[i] + CallistoSkills.CAGE, 0.0, 1.0, false, false, TINT)
		made.emit(kinds, spots))
	return true


func _inside(at: Vector2) -> Vector2:
	return at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))


# --- 예고 ---

## 빨간 자리에서 way_out만큼 걸어 나올 시간보다 예고가 짧지 않게 한다. 시련에서는 봐주지 않는다.
func _fair(way_out: float, time: float) -> float:
	return time if trial else maxf(time, (BossValentina.NOTICE + way_out / _fair_speed) / tempo)


func _face(way: Vector2) -> void:
	if absf(way.x) > 0.05:
		_sprite.flip_h = way.x < 0.0


## 준 피해의 일부만큼 피를 흘리게 한다. 그 공격과 합쳐 한 번에 깎는 한도를 넘지 않는다.
func _wound(fighter: Fighter) -> void:
	if fighter is Player:
		fighter.add_bleed(fighter.beside_blow(_rolled * force() * Balance.CAL_BLEED), Balance.CAL_BOSS_BLEED_TIME)


# --- 기술 ---

## 해체: 앞쪽 부채꼴을 크게 휘두른다.
func _dissect() -> void:
	noted.emit("해체")
	_lose_view()
	var at := position
	var way := _aim()
	var radius := Balance.CAL_BOSS_DISSECT.x
	var time := _fair(radius * 0.6, Balance.CAL_BOSS_DISSECT_TIME)
	_face(way)
	_act("dissect", time)
	_warn(DangerShape.arc(at, way, radius, deg_to_rad(Balance.CAL_BOSS_DISSECT.y)), time, Balance.CAL_BOSS_DISSECT_POWER, func():
		_effects.play("cal_dissect", at, way.angle(), radius / DISSECT_DRAWN, false, way.x < 0.0, TINT)
		shaken.emit(2.5), _wound)


## 간이 늑골: 발밑의 작은 원에서 갈비뼈가 솟는다.
func _rib() -> void:
	noted.emit("간이 늑골")
	_lose_view()
	var at := _player.position
	var radius := Balance.CAL_BOSS_RIB_RADIUS
	var time := _fair(radius, Balance.CAL_BOSS_RIB_TIME)
	_face(_aim())
	_act("rib", time, true)
	_warn_circle(at, radius, time, Balance.CAL_BOSS_RIB_POWER, func():
		_effects.play("cal_cage", at + CallistoSkills.CAGE, 0.0, 1.2, false, false, TINT)
		shaken.emit(1.5), func(fighter: Fighter):
			if fighter is Player:
				fighter.cage(Balance.CAL_BOSS_RIB_SLOW)
				if trial: # 재료 고르기
					_set_on(fighter))


## 재료 고르기: 갈비뼈에 갇힌 사람을 인형이 모두 노린다.
func _set_on(who: Player) -> void:
	noted.emit("재료 고르기")
	for mob in dolls:
		if is_instance_valid(mob) and mob.hp > 0.0:
			mob.quarry = who
			mob.quarry_left = Balance.CAL_BOSS_TAUNT


## 피로 목욕하는 오브제: 앞쪽 큰 반원을 베고 곧바로 되돌려 벤다.
func _bathe() -> void:
	noted.emit("피로 목욕하는 오브제")
	_lose_view()
	var at := position
	var way := _aim()
	var time := _fair(Balance.CAL_BOSS_BATHE_RADIUS * 0.6, Balance.CAL_BOSS_BATHE_TIME)
	_face(way)
	_act("bathe", time)
	_bathe_at(at, way, time, false)
	_after(time, func():
		_act("bathe", Balance.CAL_BOSS_BATHE_BACK)
		_bathe_at(at, way, Balance.CAL_BOSS_BATHE_BACK, true))


func _bathe_at(at: Vector2, way: Vector2, time: float, is_back: bool) -> void:
	_warn(DangerShape.arc(at, way, Balance.CAL_BOSS_BATHE_RADIUS, PI / 2.0), time, Balance.CAL_BOSS_BATHE_POWER, func():
		_effects.play("cal_bathe", at, way.angle(), Balance.CAL_BOSS_BATHE_RADIUS / CallistoSkills.BATHE_DRAWN, false, (way.x < 0.0) != is_back, TINT)
		shaken.emit(3.0), _wound)


## 티비아의 멜로디: 긴 직선 세 갈래로 뼈 가시가 솟는다.
func _melody() -> void:
	noted.emit("티비아의 멜로디")
	_lose_view()
	var at := position
	var way := _aim()
	var time := _fair(Balance.CAL_BOSS_MELODY_HALF, Balance.CAL_BOSS_MELODY_TIME)
	_face(way)
	_act("melody3", time)
	for i in 3:
		var side := way.rotated(deg_to_rad((i - 1) * Balance.CAL_BOSS_MELODY_SPREAD))
		var to: Vector2 = _across(at, side)[1]
		_warn(DangerShape.line(at, to, Balance.CAL_BOSS_MELODY_HALF), time, Balance.CAL_BOSS_MELODY_POWER, func():
			var length := at.distance_to(to)
			var count := maxi(roundi(length / CallistoSkills.MELODY_DRAWN), 1)
			for turn in count: # 긴 줄은 그림을 이어 붙인다.
				_effects.play("cal_melody", at.lerp(to, (turn + 0.5) / count), side.angle(), length / count / CallistoSkills.MELODY_DRAWN, false, side.x < 0.0, TINT)
			shaken.emit(4.0), _wound)


# --- 폐장 시간 ---

## 전시장 전체에 뼈 기둥이 쏟아진다. 안전한 원 셋만 비어 있다. 이어서 구조물이 선다.
func _close() -> void:
	noted.emit("폐장 시간")
	is_closed = true
	_dash_speed = 0.0
	safe = _pick_safe()
	var circles := safe.duplicate()
	_act("closing", Balance.CAL_BOSS_CLOSE_TIME)
	_warn(DangerShape.spared(_area, circles, Balance.CAL_BOSS_CLOSE_SAFE), Balance.CAL_BOSS_CLOSE_TIME, Balance.CAL_BOSS_CLOSE_POWER, func():
		safe.clear()
		_rain(circles)
		shaken.emit(9.0)
		flashed.emit(Callisto.LIGHT, 0.35, 0.35)
		_raise(circles), _wound)


## 첫 원은 노리는 사람이 걸어서 닿을 곳에 둔다.
func _pick_safe() -> Array[Vector2]:
	var list: Array[Vector2] = []
	var inner := _area.grow(-Balance.CAL_BOSS_CLOSE_SAFE - 6.0)
	for turn in 80:
		var near := Balance.CAL_BOSS_CLOSE_NEAR
		var at := _player.position + Vector2.from_angle(randf() * TAU) * randf_range(near.x, near.y) if list.is_empty() else Vector2(randf_range(inner.position.x, inner.end.x), randf_range(inner.position.y, inner.end.y))
		if inner.has_point(at) and list.all(func(other): return other.distance_to(at) > Balance.CAL_BOSS_CLOSE_SAFE * 3.0):
			list.append(at.round())
			if list.size() == 3:
				return list
	if list.is_empty():
		list.append(_area.get_center().round())
	return list


func _rain(circles: Array) -> void:
	var gap := Vector2(88, 72)
	for y in int(_area.size.y / gap.y):
		for x in int(_area.size.x / gap.x):
			var at := _area.position + Vector2(x + 0.5 + 0.35 * (y % 2), y + 0.8) * gap + Vector2(randf_range(-14, 14), randf_range(-10, 10))
			if circles.all(func(spot): return spot.distance_to(at) > Balance.CAL_BOSS_CLOSE_SAFE + 14.0):
				_effects.play("cal_closing", at + CallistoSkills.PILLAR, 0.0, 1.0, false, false, TINT)


## 거대한 구조물을 세우고 숨을 고른다. 시련에서는 둘을 세운다.
func _raise(circles: Array) -> void:
	noted.emit("거대한 구조물")
	var middle := _area.get_center()
	var spots := [middle + Vector2(-_area.size.x * 0.22, 0), middle + Vector2(_area.size.x * 0.22, 0)] if trial else [middle]
	for at: Vector2 in spots:
		for circle: Vector2 in circles: # 숨어 있던 사람의 위에 서지 않는다.
			if at.distance_to(circle) < 70.0:
				at = circle + (circle.direction_to(at) if at != circle else Vector2.RIGHT) * 70.0
		called.emit(CalStatue.new(max_hp * Balance.CAL_STATUE_HP, damage), _inside(at).round())
	_rest = Balance.CAL_BOSS_REST
	_busy = maxf(_busy, Balance.CAL_BOSS_REST)


func _draw_floor() -> void:
	for at in safe:
		var glow := 0.5 + 0.5 * sin(_time * 6.0)
		_floor.draw_circle(at, Balance.CAL_BOSS_CLOSE_SAFE, Color(BONE, 0.12 + 0.08 * glow))
		_floor.draw_arc(at, Balance.CAL_BOSS_CLOSE_SAFE, 0.0, TAU, 40, Color(BONE, 0.75 + 0.25 * glow), 2.0)


func _stop() -> void:
	super()
	safe.clear()
	_rest = 0.0


## 인형은 만든 이와 함께 멈춘다.
func _leave() -> void:
	for mob in dolls:
		if is_instance_valid(mob):
			mob.gone = true
	dolls.clear()

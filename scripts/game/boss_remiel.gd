class_name BossRemiel
extends OfficeBoss
## 레밀 레미엘: 공격 직전마다 사라졌다가 공격할 자리에 나타나는 빠른 검. 맞히지 못하고 피가 마르면 무릎을 꿇어 틈이 난다.
## 체력이 절반 아래로 내려가면 달의 울음으로 보호막을 두르고, 바닥나기 직전에 한 번 실존을 쓴다.

signal shaken(power: float)

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_remiel.png")
const DIE := preload("res://assets/effects/remi_die.png")
const DIE_FRAMES := 9
const RING := preload("res://assets/effects/remi_exist.png")
const POOL := preload("res://assets/effects/blood_splat5.png")
const POOL_SIZE := Vector2(56, 34) ## 자리에 남은 피 하나를 그리는 크기
const DARK := Color(0.85, 0.4, 0.45) ## 내 검과 헷갈리지 않게 어둡게 물들인다.
const SHADE := Color(0.5, 0.06, 0.12) ## 떠난 자리의 잔상

var thirst := Balance.REMI_BOSS_THIRST ## 갈증: 남은 피
var walled: Callable ## 그 자리를 구조물이 막고 있는지. Game이 채운다.

var _thirst_wait := Balance.REMI_BOSS_THIRST_TIME
var _kneel := 0.0 ## 무릎을 꿇고 있는 동안. 더 아프게 맞는다.
var _gone := 0.0 ## 모습이 사라져 있는 동안
var _fed_at := -1 ## 마지막으로 피를 채운 프레임
var _hooks := {} ## 작살이 박힌 사람 -> 끌려가기까지 남은 시간
var _pools: Array[Dictionary] = [] ## 2식이 지나간 자리의 피 {from, to, left}
var _pool_waits := {} ## 밟고 있는 우리 편 -> 다음에 피를 흘릴 때까지
var _shield := 0.0 ## 달의 울음
var _shield_most := 1.0
var _moon_wait := 0.0
var _has_existed := false ## 실존은 한 번만 쓴다.
var _ambush_wait := Balance.REMI_BOSS_AMBUSH_EVERY ## 시련: 기습
var _strong := 0 ## 시련: 최강. 짧은 예고로 더 쓸 횟수
var _hurry := 1.0 ## 이번 기술의 예고에 곱하는 값
var _shade: Sprite2D ## 발밑의 그림자
var _die := Sprite2D.new()
var _ring := Sprite2D.new() ## 달의 울음의 보호막
var _floor := Node2D.new()
var _lines := Node2D.new() ## 작살의 줄


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 56.0
	_shade = get_child(0)
	max_hp *= Balance.REMI_BOSS_HP
	hp = max_hp
	_skills = [_cut_twice, _flash_lines, _blood_form, _family_form, _harpoon, _border]
	_set_motion(MOVES, BossMotion.ROWS.remiel)
	_die.texture = DIE
	_die.hframes = DIE_FRAMES
	_die.position = Vector2(0, -66)
	_die.scale = Vector2(1.5, 1.5)
	_die.z_index = 2
	_die.visible = false
	add_child(_die)
	_ring.texture = RING
	_ring.hframes = 10
	_ring.position = Vector2(0, -17)
	_ring.modulate = DARK
	_ring.visible = false
	add_child(_ring)
	for part: Array in [[_floor, -5, _draw_floor], [_lines, 2, _draw_lines]]:
		part[0].top_level = true
		part[0].z_index = part[1]
		part[0].draw.connect(part[2])
		add_child(part[0])


func status() -> String:
	if _kneel > 0.0:
		return "무릎 %d초" % ceili(_kneel)
	return "보호막 %d%%" % ceili(_shield / _shield_most * 100.0) if _shield > 0.0 else ""


func status_icon() -> String:
	return "remi_thirst"


func pips() -> Vector2i:
	return Vector2i(thirst, Balance.REMI_BOSS_THIRST)


func stride() -> float:
	return super() * Balance.REMI_BOSS_SPEED


## 돌진하는 동안에는 걷지 않는다. 함께 걸으면 몸이 붉은 줄에서 옆으로 밀려난다.
func _walk(delta: float) -> bool:
	return super(delta) if _dash_speed <= 0.0 else false


func reduce(amount: float) -> float:
	return super(amount) * (1.0 + (Balance.REMI_BOSS_KNEEL_TAKEN if _kneel > 0.0 else 0.0))


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	_gone = maxf(_gone - delta, 0.0)
	_show_body()
	_die.frame = int(_time * 14.0) % (DIE_FRAMES - 3) # 뒤의 세 장면은 옅어지는 그림이다.
	_ring.visible = _shield > 0.0 and not is_unseen() and stagger_left() <= 0.0
	_ring.self_modulate.a = 0.75 + 0.25 * sin(_time * 5.0)
	_step_hooks(delta)
	_step_pools(delta)
	_floor.queue_redraw()
	_lines.queue_redraw()


func _passive_step(delta: float) -> void:
	_moon_wait -= delta
	if trial: # 시련에서 빨라지는 것은 달의 울음이 돌아오는 때뿐이다.
		delta /= Trials.boss("hurry")
	if _kneel > 0.0:
		_kneel -= delta
		if _kneel <= 0.0:
			_stand_up()
		return
	_ambush_wait -= delta
	if thirst > 0:
		_thirst_wait -= delta
		if _thirst_wait <= 0.0:
			_thirst_wait += Balance.REMI_BOSS_THIRST_TIME
			thirst -= 1
	if thirst <= 0 and not is_casting(): # 하던 기술은 마친다.
		_fall_to_knees()


# --- 갈증 ---

func _fill() -> void:
	thirst = Balance.REMI_BOSS_THIRST
	_thirst_wait = Balance.REMI_BOSS_THIRST_TIME


## 맞은 사람의 피로 갈증을 채운다. 한 번에 여럿을 맞혀도 한 번만 회복한다.
func _drink(fighter: Fighter) -> void:
	if not fighter is Player:
		return
	_fill()
	if _fed_at != Engine.get_process_frames():
		_fed_at = Engine.get_process_frames()
		hp = minf(hp + max_hp * Balance.REMI_BOSS_DRINK, max_hp)


func _fall_to_knees() -> void:
	noted.emit("갈증")
	_kneel = Balance.REMI_BOSS_KNEEL_TRIAL if trial else Balance.REMI_BOSS_KNEEL
	_busy = _kneel
	_strong = 0
	_motion.play("kneel", 0.7)


func _stand_up() -> void:
	_kneel = 0.0
	_busy = 0.0
	_fill()
	_motion.stop()


## 이미 무릎을 꿇었으면 기절해도 무릎이 풀리지 않는다.
func stun(time: float) -> void:
	if _kneel > 0.0:
		_stun = maxf(_stun, time)
	else:
		super(time)


# --- 점멸 ---

## 잠깐 사라졌다가 to()가 돌려주는 자리에 나타난 뒤 then을 부른다. 붉은 자리는 나타난 다음에 뜬다.
func _blink(to: Callable, then: Callable) -> void:
	_vanish(Balance.REMI_BOSS_BLINK)
	_after(Balance.REMI_BOSS_BLINK / tempo, func():
		_appear_at(to.call())
		then.call())


func _vanish(time: float) -> void:
	_show_ghost(position)
	_gone = time
	_show_body()


func _appear_at(at: Vector2) -> void:
	position = at
	_was = at # 건너뛴 자리에 돌진의 잔상을 남기지 않는다.
	_gone = 0.0
	_sprite.flip_h = _player.position.x < position.x
	_motion.flip_h = _sprite.flip_h
	_show_body()


func is_unseen() -> bool:
	return _gone > 0.0


func _show_body() -> void:
	_motion.self_modulate.a = 0.0 if is_unseen() else 1.0
	_shade.visible = not is_unseen()


## 떠난 자리의 검붉은 잔상
func _show_ghost(at: Vector2) -> void:
	shown.emit("_show_ghost", [at])
	var ghost := Sprite2D.new()
	for key in ["texture", "hframes", "vframes", "frame", "offset", "flip_h"]:
		ghost.set(key, _motion.get(key))
	ghost.top_level = true
	ghost.position = at
	ghost.z_index = -1
	ghost.modulate = Color(SHADE, 0.8)
	add_child(ghost)
	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, Balance.REMI_BOSS_GHOST)
	tween.tween_callback(ghost.queue_free)


## 참가자의 화면에서는 자리가 한 번에 바뀐다. 건너뛴 것은 돌진이 아니다.
func _leave_ghost(delta: float) -> void:
	if is_unseen() or _was.is_finite() and position.distance_to(_was) > 40.0:
		_was = position
	else:
		super(delta)


func _ghost_color() -> Color:
	return Color(0.75, 0.2, 0.28)


func figure() -> Array[Sprite2D]:
	return [] if is_unseen() else super()


## at에 가까운, 설 수 있는 자리. 사람과 겹치거나 구조물 속이면 둘레에서 찾는다.
func _spot(at: Vector2) -> Vector2:
	at = _inside(at)
	if _is_free(at):
		return at
	for far: float in [22.0, 44.0, 66.0, 96.0]:
		for i in 12:
			var other := _inside(at + Vector2.from_angle(TAU * i / 12.0) * far)
			if _is_free(other):
				return other
	return position


func _is_free(at: Vector2) -> bool:
	if walled.is_valid() and walled.call(at):
		return false
	return _player.people().all(func(one): return one.dead or ((at - one.position) * Vector2(BODY_WIDTH, 1.0)).length() >= Balance.REMI_BOSS_APART)


func _inside(at: Vector2) -> Vector2:
	return at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))


## 플레이어에게서 레미엘 쪽으로 turn만큼 돌린 방향의 far만큼 떨어진 자리
func _beside(far: float, turn := 0.0) -> Vector2:
	return _spot(_player.position - _aim().rotated(turn) * far)


# --- 기술 ---

## 최강이면 예고가 짧다. 그래도 비켜설 틈은 남긴다.
func _wind(time: float) -> float:
	return maxf(time * _hurry, minf(time, Balance.REMI_BOSS_LEAST / tempo))


func _next_wait() -> float:
	return super() * (Balance.REMI_BOSS_MOON_HASTE if _shield > 0.0 else 1.0)


func _use_skill() -> void:
	_hurry = 1.0
	if _use_gimmick():
		in_gimmick = true
	elif _strong > 0:
		_use_strong()
	else:
		super()


## 시련의 최강: 사의 경계 다음 기술 하나를 짧은 예고로 두 번 이어 쓴다.
func _use_strong() -> void:
	if _strong == Balance.REMI_BOSS_STRONG:
		noted.emit("최강")
		_last = randi() % (_skills.size() - 1) # 마지막은 사의 경계다.
	_strong -= 1
	_hurry = Balance.REMI_BOSS_STRONG_TIME
	_skills[_last].call()
	if _strong > 0:
		_wait = Trials.CHAIN_WAIT


func _use_gimmick() -> bool:
	if not _has_existed and hp <= max_hp * Balance.REMI_BOSS_EXIST_LINE:
		_exist()
	elif second and _moon_wait <= 0.0:
		_moon()
	elif trial and _ambush_wait <= 0.0:
		_ambush()
	else:
		return false
	return true


## 비검: 다가와 짧은 부채꼴을 베고, 옆으로 옮겨 한 번 더 벤다.
func _cut_twice() -> void:
	noted.emit("비검")
	_blink(func(): return _beside(Balance.REMI_BOSS_CUT_NEAR), _cut_in.bind(0))


func _cut_in(turn: int) -> void:
	var time := _wind(Balance.REMI_BOSS_CUT_TIME)
	_act("cut2" if turn == 1 else "cut", time, true)
	var from := position
	var way := _aim()
	_warn(DangerShape.arc(from, way, Balance.REMI_BOSS_CUT.x, deg_to_rad(Balance.REMI_BOSS_CUT.y)), time, Balance.REMI_BOSS_CUT_POWER, func():
		_effects.play("remi_cut", from + CHEST * 0.5, way.angle(), Balance.REMI_BOSS_CUT.x / 44.0, false, turn == 1, DARK)
		if turn == 0:
			var side: float = [-1.0, 1.0].pick_random() * PI * 0.55
			_after(0.12, func(): _blink(func(): return _beside(Balance.REMI_BOSS_CUT_NEAR, side), _cut_in.bind(1))), _drink)


## 섬격: 줄의 시작점마다 나타나 차례로 가로지른다. 세 번째 줄은 플레이어를 다시 겨눈다.
func _flash_lines() -> void:
	noted.emit("섬격")
	_flash_next(0, _player.position, randf() * TAU)


func _flash_next(turn: int, middle: Vector2, angle: float) -> void:
	_blink(func():
		if turn == 2:
			middle = _player.position
		return _spot(middle - Vector2.from_angle(angle) * Balance.REMI_BOSS_FLASH_FAR), func():
		var target := _player.position if turn == 2 else middle
		_flash_line(target, func():
			if turn < 2:
				_after(0.16, _flash_next.bind(turn + 1, middle, angle + PI * 0.62))))


## 지금 자리에서 at을 지나 가로지르며 벤다.
func _flash_line(at: Vector2, then := Callable()) -> void:
	var time := _wind(Balance.REMI_BOSS_FLASH_TIME)
	_act("flash", time, true)
	var from := position
	var way := from.direction_to(at) if from != at else Vector2.DOWN
	var to := from + way * minf(Balance.REMI_BOSS_FLASH.x, from.distance_to(_across(from, way)[1]))
	_warn(DangerShape.line(from, to, Balance.REMI_BOSS_FLASH.y), time, Balance.REMI_BOSS_FLASH_POWER, func():
		_appear_at(from)
		_play_line("remi_flash", from, to, RemielSkills.FLASH_DRAWN)
		_dash(to, 1500.0)
		shaken.emit(1.5)
		if then.is_valid():
			then.call(), _drink)


## 몸 뒤에 그린다. 앞에 그리면 세로로 돌진할 때 몸이 빛줄기에 가려 머리카락과 검만 옆으로 비켜 보인다.
func _play_line(sheet: String, from: Vector2, to: Vector2, drawn: float) -> void:
	_effects.play_behind(sheet, from.lerp(to, 0.5) + CHEST * 0.5, from.distance_to(to) / drawn, false, DARK, from.angle_to_point(to), to.x < from.x)


## 1식 - 고혈: 가까이 나타나 둘레를 크게 벤다. 맞으면 피를 흘린다.
func _blood_form() -> void:
	noted.emit("1식 - 고혈")
	_blink(func(): return _beside(Balance.REMI_BOSS_BLOOD_NEAR), func():
		var time := _wind(Balance.REMI_BOSS_BLOOD_TIME)
		_act("blood", time, true)
		var at := position
		var way := _aim()
		_warn_circle(at, Balance.REMI_BOSS_BLOOD_RADIUS, time, Balance.REMI_BOSS_BLOOD_POWER, func():
			for i in 2:
				_effects.play("remi_blood", at, way.angle() + PI * i, Balance.REMI_BOSS_BLOOD_RADIUS / RemielSkills.BLOOD_DRAWN, false, way.x < 0.0, DARK)
			shaken.emit(3.0), _open_wound))


## 2식 - 가족을 위해: 굵은 줄을 따라 돌진한다. 지나간 자리에 피가 남는다.
func _family_form() -> void:
	noted.emit("2식 - 가족을 위해")
	_blink(func(): return _beside(Balance.REMI_BOSS_FAMILY_FAR), func():
		var time := _wind(Balance.REMI_BOSS_FAMILY_TIME)
		_act("family", time, true)
		var from := position
		var way := _aim()
		var to := from + way * minf(Balance.REMI_BOSS_FAMILY.x, from.distance_to(_across(from, way)[1]))
		_warn(DangerShape.line(from, to, Balance.REMI_BOSS_FAMILY.y), time, Balance.REMI_BOSS_FAMILY_POWER, func():
			_play_line("remi_family", from, to, RemielSkills.FAMILY_DRAWN)
			_dash(to, 1100.0)
			_pools.append({"from": from.round(), "to": to.round(), "left": Balance.REMI_BOSS_POOL_TIME})
			shaken.emit(4.0), _open_wound))


func _open_wound(fighter: Fighter) -> void:
	_drink(fighter)
	if fighter is Player:
		fighter.add_bleed(fighter.beside_blow(damage * Balance.REMI_BOSS_BLEED), Balance.REMI_BOSS_BLEED_TIME)


## 사의 경계: 옆에 나타나 사면체 주사위를 굴려, 나온 수만큼 화면 전체를 네 갈래로 가른다. 십자와 대각선을 번갈아 긋는다.
func _border() -> void:
	noted.emit("사의 경계")
	var side: float = signf(position.x - _player.position.x)
	_blink(func(): return _spot(_player.position + Vector2(Balance.REMI_BOSS_ROLL_FAR * (side if side != 0.0 else 1.0), -8.0)), _roll)


func _roll() -> void:
	var face := randi_range(1, 4)
	_die.visible = true
	_act("border", Balance.REMI_BOSS_ROLL, true)
	_after(Balance.REMI_BOSS_ROLL, func():
		_die.visible = false
		_effects.number(position + Vector2(0, -56), str(face), Remiel.BLOOD if face == 4 else Color.WHITE, 1.0, 48))
	var each := Balance.REMI_BOSS_BORDER_TIME + 0.15
	for i in face:
		_after(Balance.REMI_BOSS_ROLL + i * each, _split.bind(i))
	_after(Balance.REMI_BOSS_ROLL + face * each, func():
		if trial:
			_strong = Balance.REMI_BOSS_STRONG)


func _split(turn: int) -> void:
	_act("border", Balance.REMI_BOSS_BORDER_TIME, true)
	var at := _player.position
	var angle := PI / 4.0 * (turn % 2)
	_warn(DangerShape.traced([_cross(_area, at, angle, Balance.REMI_BOSS_BORDER_HALF)] as Array[PackedVector2Array], at), Balance.REMI_BOSS_BORDER_TIME, Balance.REMI_BOSS_BORDER_POWER, func():
		for i in 2:
			var ends := _across(at, Vector2.from_angle(angle + PI / 2.0 * i))
			_effects.play("remi_border", ends[0].lerp(ends[1], 0.5), angle + PI / 2.0 * i, ends[0].distance_to(ends[1]) / 220.0, false, false, DARK)
		shaken.emit(3.0), _drink)


## at에서 엇갈리는 두 띠를 이은 하나의 윤곽. rect 밖은 자른다.
static func _cross(rect: Rect2, at: Vector2, angle: float, half: float) -> PackedVector2Array:
	var far := rect.size.length() * 1.5
	var points := PackedVector2Array()
	for i in 4:
		var way := Vector2.from_angle(angle + PI / 2.0 * i)
		var side := way.orthogonal() * half
		points.append_array([at + way * far + side, at + way * far - side, at + way * half - side])
	var box := PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])
	var cut := Geometry2D.intersect_polygons(points, box)
	return cut[0] if not cut.is_empty() else points


# --- 작살 회수 ---

## 가는 줄로 찌른다. 맞은 사람에게 작살이 박히고, 2초 뒤 끌려가며 크게 다친다. 그 안에 멀리 떨어지면 줄이 끊긴다.
func _harpoon() -> void:
	noted.emit("작살 회수")
	var time := _wind(Balance.REMI_BOSS_HARPOON_TIME)
	_act("harpoon", time, true)
	var from := position
	var way := _aim()
	var to := from + way * Balance.REMI_BOSS_HARPOON.x
	_warn(DangerShape.line(from, to, Balance.REMI_BOSS_HARPOON.y), time, Balance.REMI_BOSS_HARPOON_POWER, func():
		_effects.play("remi_harpoon", from + CHEST * 0.5, way.angle(), 1.6, false, way.x < 0.0, DARK), func(fighter: Fighter):
			_drink(fighter)
			if fighter is Player:
				_hooks[fighter] = Balance.REMI_BOSS_HOOK_TIME
				_busy = maxf(_busy, Balance.REMI_BOSS_HOOK_TIME)) # 줄을 쥐고 서 있는다.


func _step_hooks(delta: float) -> void:
	if _hooks.is_empty():
		return
	for fighter: Variant in _hooks.keys():
		if not is_instance_valid(fighter) or fighter.dead:
			_hooks.erase(fighter)
			continue
		if fighter.position.distance_to(position) > Balance.REMI_BOSS_HOOK_FAR:
			_hooks.erase(fighter)
			noted.emit("줄이 끊어졌다")
			continue
		_hooks[fighter] -= delta
		if _hooks[fighter] <= 0.0:
			_hooks.erase(fighter)
			_recall(fighter)
	if _hooks.is_empty() and danger.left(self) <= 0.0 and _later.is_empty(): # 모두 끊어졌으면 더 붙들고 있지 않는다.
		_busy = minf(_busy, 0.3)


func _recall(fighter: Player) -> void:
	var gap := position - fighter.position
	_motion.strike("harpoon", true)
	_effects.play("remi_recall", fighter.position + CHEST * 0.5, gap.angle(), 1.0, false, gap.x < 0.0, DARK)
	shaken.emit(3.0)
	if fighter.seep(Piece.dice(1, damage * Balance.REMI_BOSS_RECALL_POWER), self):
		_drink(fighter)
		if not fighter.dead:
			fighter.dash(gap.limit_length(maxf(gap.length() - 30.0, 0.0)), 0.18)


## 박힌 사람까지 이어진 사슬과, 줄이 끊어지는 거리. 끌려갈 때가 다가올수록 밝게 떨린다.
func _draw_lines() -> void:
	if _hooks.is_empty():
		return
	for i in 60:
		_lines.draw_rect(Rect2((position + Vector2.from_angle(TAU * i / 60.0 + _time * 0.15) * Balance.REMI_BOSS_HOOK_FAR).round(), Vector2(3, 2)), Color(RemielSkills.CHAIN_LIGHT, 0.55))
	for fighter: Variant in _hooks:
		if not is_instance_valid(fighter):
			continue
		var part := 1.0 - clampf(_hooks[fighter] / Balance.REMI_BOSS_HOOK_TIME, 0.0, 1.0)
		var from := position + CHEST
		var to: Vector2 = fighter.position + Vector2(0, -12)
		var count := maxi(int(from.distance_to(to) / 5.0), 1)
		for i in range(1, count):
			var at := from.lerp(to, i / float(count)) + Vector2(0, sin(PI * i / float(count)) * 7.0 * (1.0 - part) + sin(_time * 50.0 + i) * part)
			_lines.draw_rect(Rect2(at.round() - Vector2(1, 1), Vector2(5, 4)), Color("1a060a"))
			_lines.draw_rect(Rect2(at.round(), Vector2(3, 2)), RemielSkills.CHAIN.lerp(RemielSkills.CHAIN_LIGHT, part) if i % 2 == 0 else RemielSkills.CHAIN_LIGHT)
		_lines.draw_rect(Rect2(to.round() - Vector2(3, 3), Vector2(6, 6)), Color("1a060a"))
		_lines.draw_rect(Rect2(to.round() - Vector2(2, 2), Vector2(4, 4)), RemielSkills.CHAIN_LIGHT)


# --- 자리에 남은 피 ---

func _step_pools(delta: float) -> void:
	if _pools.is_empty():
		_pool_waits.clear()
		return
	for pool in _pools:
		pool.left -= delta
	_pools = _pools.filter(func(pool): return pool.left > 0.0)
	for fighter: Fighter in _player.people():
		if fighter.dead or not _pools.any(func(pool): return Geometry2D.get_closest_point_to_segment(fighter.position, pool.from, pool.to).distance_to(fighter.position) <= Balance.REMI_BOSS_POOL_HALF):
			_pool_waits.erase(fighter)
			continue
		_pool_waits[fighter] = _pool_waits.get(fighter, Stains.FIRST_TICK) - delta
		if _pool_waits[fighter] <= 0.0:
			_pool_waits[fighter] = 1.0
			fighter.add_bleed(damage * Balance.REMI_BOSS_POOL_BLEED, Balance.REMI_BOSS_BLEED_TIME)


func _draw_floor() -> void:
	for pool in _pools:
		var count := maxi(ceili(pool.from.distance_to(pool.to) / 24.0), 1)
		for i in count + 1:
			var size := POOL_SIZE * (0.85 + 0.3 * absf(sin(i * 2.7)))
			_floor.draw_texture_rect(POOL, Rect2((pool.from.lerp(pool.to, i / float(count)) - size / 2.0).round(), size), false, Color(0.9, 0.7, 0.75, 0.85 * clampf(pool.left, 0.0, 1.0)))


# --- 달의 울음과 실존 ---

func _on_second() -> void:
	_fill()
	_moon_wait = 0.0
	_wait = 0.4


## 때마다 보호막을 두른다. 있는 동안 공격이 잦고, 깨뜨리면 피를 잃는다.
func _moon() -> void:
	noted.emit("달의 울음")
	_moon_wait = Balance.REMI_BOSS_MOON_EVERY
	_shield_most = max_hp * Balance.REMI_BOSS_MOON_SHIELD
	_shield = _shield_most
	_motion.play("moon", Balance.REMI_BOSS_MOON_TIME)
	_after(Balance.REMI_BOSS_MOON_TIME / tempo, _motion.stop)


func _break_shield() -> void:
	_shield = 0.0
	thirst = maxi(thirst - Balance.REMI_BOSS_MOON_LOSS, 0)
	noted.emit("보호막이 깨졌다")
	_effects.play("remi_exist", position + CHEST, 0.0, 0.5, false, false, DARK)
	shaken.emit(3.0)


## 실존: 웅크린 뒤 둘레가 크게 터진다. 맞은 사람이 있으면 체력을 크게 되찾는다.
func _exist() -> void:
	noted.emit("실존")
	_has_existed = true
	_act("exist", Balance.REMI_BOSS_EXIST_TIME)
	var at := position
	var fed: Array[bool] = [false]
	_warn_circle(at, Balance.REMI_BOSS_EXIST_RADIUS, Balance.REMI_BOSS_EXIST_TIME, Balance.REMI_BOSS_EXIST_POWER, func():
		_effects.play("remi_exist", at + CHEST * 0.5, 0.0, Balance.REMI_BOSS_EXIST_RADIUS / RemielSkills.EXIST_DRAWN, false, false, DARK)
		shaken.emit(6.0), func(fighter: Fighter):
			_drink(fighter)
			if fighter is Player and not fed[0]:
				fed[0] = true
				hp = minf(hp + max_hp * Balance.REMI_BOSS_EXIST_HEAL, max_hp)
				_effects.number(at + Vector2(0, -50), "+%d" % ceili(max_hp * Balance.REMI_BOSS_EXIST_HEAL), WernaPair.HEALED))


# --- 가족의 시련 ---

## 기습: 어둠에 숨었다가 등 뒤에서 섬격을 긋는다. 모습은 벨 때에야 드러나지만 붉은 자리는 보인다.
func _ambush() -> void:
	noted.emit("기습")
	_ambush_wait = Balance.REMI_BOSS_AMBUSH_EVERY
	_vanish(Balance.REMI_BOSS_AMBUSH_HIDE + Balance.REMI_BOSS_FLASH_TIME * tempo + 0.1)
	_after(Balance.REMI_BOSS_AMBUSH_HIDE / tempo, func():
		position = _spot(_player.position - _player.facing * Balance.REMI_BOSS_AMBUSH_FAR)
		_was = position
		_flash_line(_player.position))


# --- 맞을 때와 정리 ---

func lose(amount: float) -> bool:
	if _shield > 0.0:
		var blocked := minf(_shield, amount)
		_shield -= blocked
		amount -= blocked
		if _shield <= 0.0:
			_break_shield()
	return super(amount)


func _stop() -> void:
	super()
	_kneel = 0.0
	_gone = 0.0
	_strong = 0
	_hooks.clear()
	_die.visible = false
	_show_body()


func _leave() -> void:
	_pools.clear()
	_pool_waits.clear()
	_shield = 0.0

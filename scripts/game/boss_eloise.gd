class_name BossEloise
extends OfficeBoss
## 엘로이즈 벨리에: 드래고네트를 앞세우고 뒤에서 싸운다. 재합성을 막지 못하면 드레이크가 나온다.

signal shaken(power: float)
signal called(thing: EloiseDragonFoe, at: Vector2)

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_eloise.png")
## 그림에 그려진 크기
const BEAM_DRAWN := 30.0
const BEAM_FOOT := 76.0
const GEM_TAIL := 14.0
const PALE := Color("d8dcff")
const SAFE := Color("ffe9a8") ## 폭음파의 안전지대

## 맞은 뒤에 덧붙는 피해
class Echo extends RefCounted:
	var who: Fighter
	var amount := 0.0
	var left := 0.0


var safe: Array[Vector2] = [] ## 폭음파의 안전지대
var cage := Rect2() ## 보석 날개의 미로가 가두는 자리. 비어 있으면 펼쳐지지 않았다.
var has_drake := false ## 드레이크가 살아 있어 받는 피해가 절반이다.
var dust := 0 ## 시련, 오리지늄 분진이 지금까지 내려앉은 수

var _dust_left := 0
var _dust_wait := Balance.ELBOSS_DUST_EVERY
var _felt := 0 ## 이 화면의 사람이 겪은 분진의 수. 화면마다 따로 센다.
var _key_wait := Balance.ELBOSS_KEY_EVERY
var _hurt := 0.0 ## 시련, 열쇠가 모으는 받은 피해
var _shield := 0.0
var _shield_most := 1.0
var _shield_left := 0.0
var _is_weaving := false
var _rite := 0.0 ## 재합성이 끝날 때까지 남은 시간
var _form_wait := Balance.ELBOSS_FORM_AGAIN
var _has_called := false ## 첫 드래고네트를 부르기 시작했는지
var _rite_wait := Balance.ELBOSS_RITE_FIRST
var _form: EloiseDragonFoe
var _rites: Array[EloiseDragonFoe] = []
var _drake: EloiseDragonFoe
var _echoes: Array[Echo] = []
var _floor := Node2D.new()
var _bubble := Node2D.new()


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 104.0
	max_hp *= Balance.ELBOSS_HP
	hp = max_hp
	_wait = 0.6 # 시작하자마자 드래고네트를 부른다.
	_skills = [_weave, _maze, _fall]
	if trial:
		_dust_left = Balance.ELBOSS_DUST_COUNT
	_set_motion(MOVES, BossMotion.ROWS.eloise)
	_floor.top_level = true
	_floor.z_index = 1
	_floor.draw.connect(_draw_floor)
	add_child(_floor)
	_bubble.draw.connect(_draw_bubble)
	add_child(_bubble)


func status() -> String:
	if _rite > 0.0:
		return "재합성 %d초" % ceili(_rite)
	var words: Array[String] = []
	if _shield > 0.0:
		words.append("%s %d%%" % ["직조" if _is_weaving else "보호막", ceili(_shield / _shield_most * 100.0)])
	if has_drake:
		words.append("수호")
	if _dust_left > 0:
		words.append("분진 %d" % _dust_left)
	return ", ".join(words)


func status_icon() -> String:
	return "el_key"


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	_step_shared(_effects.player, delta)


## 다른 사람의 화면
func hold(me: Player, delta: float) -> void:
	_step_shared(me, delta)


## 저마다 자기 화면에서 하는 일: 가두기, 분진, 바닥 그림
func _step_shared(me: Player, delta: float) -> void:
	_floor.queue_redraw()
	_bubble.queue_redraw()
	if me == null or me.dead:
		_felt = dust
		return
	if cage.has_area() and not cage.has_point(me.position):
		me.position = me.position.move_toward(me.position.clamp(cage.position, cage.end), Balance.ELBOSS_MAZE_PULL * delta)
	while _felt < dust:
		_felt += 1
		var cost := me.stats.max_hp() * Balance.ELBOSS_DUST_COST / 100.0
		me.stats.worn += Balance.ELBOSS_DUST_COST
		me.lose_hp(cost)
		me.hp = minf(me.hp, me.stats.max_hp())
		_effects.play("el_dust", me.position + CHEST)


func _passive_step(delta: float) -> void:
	_rite_wait -= delta
	if trial: # 시련에서 빨라지는 것은 재합성이 돌아오는 때뿐이다.
		delta /= Trials.boss("hurry")
	_step_echoes(delta)
	_shield_left = maxf(_shield_left - delta, 0.0)
	if _shield_left <= 0.0 and not _is_weaving:
		_shield = 0.0
	_step_dragons(delta)
	if trial:
		_step_trial(delta)


## 흐트러져 있는 동안에도 쓰러진 것을 알아채고 안전지대를 거둔다.
func _tick(delta: float) -> bool:
	has_drake = is_up(_drake)
	if not has_drake or not _drake.is_booming():
		safe.clear()
	return super(delta)


static func is_up(thing: Variant) -> bool: # 이미 치워진 것도 들어온다.
	return is_instance_valid(thing) and thing.hp > 0.0 and not thing.gone


func is_maze() -> bool:
	return cage.has_area()


func _step_dragons(delta: float) -> void:
	if _form == null or is_up(_form):
		pass
	else:
		_form = null
		_form_wait = Balance.ELBOSS_FORM_AGAIN
		_on_slain()
	if _form == null:
		_form_wait -= delta
		if _form_wait <= 0.0 and _has_called and _rite <= 0.0 and not is_maze(): # 다시 부르는 것은 다른 기술을 쓰는 중에도 한다.
			noted.emit("형성")
			_form = _call("form", _inside(position + _aim() * 46.0))
	if _rite <= 0.0:
		return
	_rite -= delta
	if not _rites.all(is_up):
		_on_slain()
		_break_rite()
	elif _rite <= 0.0:
		_merge()


## 시련: 드래고네트를 쓰러뜨리면 남은 분진이 하나 줄어든다.
func _on_slain() -> void:
	if _dust_left > 0:
		_dust_left -= 1
		noted.emit("분진 -1")


func _step_trial(delta: float) -> void:
	if _dust_left > 0:
		_dust_wait -= delta
		if _dust_wait <= 0.0:
			_dust_wait += Balance.ELBOSS_DUST_EVERY
			_dust_left -= 1
			dust += 1
			noted.emit("오리지늄 분진")
	_key_wait -= delta
	if _key_wait <= 0.0:
		_key_wait += Balance.ELBOSS_KEY_EVERY
		var amount := minf(_hurt * Balance.ELBOSS_KEY_RATIO, max_hp * Balance.ELBOSS_KEY_CAP)
		_hurt = 0.0
		if amount > 0.0 and not _is_weaving:
			noted.emit("분홍색 열쇠")
			_effects.play("el_guard", position + CHEST, 0.0, 1.3)
			_raise_shield(_shield + amount, Balance.ELBOSS_KEY_EVERY)


# --- 피해와 보호막 ---

func reduce(amount: float) -> float:
	return super(amount) * (Balance.ELBOSS_DRAKE_GUARD if has_drake else 1.0)


func _raise_shield(amount: float, time: float) -> void:
	_shield = amount
	_shield_most = maxf(amount, 1.0)
	_shield_left = time


func lose(amount: float) -> bool:
	_hurt += amount
	if _shield > 0.0:
		var blocked := minf(_shield, amount)
		_shield -= blocked
		amount -= blocked
		if _shield <= 0.0:
			_on_shield_broken()
	return super(amount)


func _on_shield_broken() -> void:
	_effects.play("el_over", position + CHEST, 0.0, 1.5)
	shaken.emit(4.0)
	if _is_weaving:
		noted.emit("직조가 끊겼다")
		_stop()
		_wait = maxf(_wait, 1.2)


func _stop() -> void:
	super()
	_is_weaving = false
	_shield = 0.0
	cage = Rect2()
	_echoes.clear()
	if _rite > 0.0:
		_break_rite()


func _leave() -> void:
	safe.clear()
	for thing in [_form, _drake] + _rites:
		if is_instance_valid(thing):
			thing.gone = true


func _step_echoes(delta: float) -> void:
	for echo in _echoes.duplicate():
		echo.left -= delta
		if echo.left <= 0.0:
			_echoes.erase(echo)
			if is_instance_valid(echo.who) and not echo.who.dead:
				heft(Balance.ELBOSS_MAZE_POWER * 0.5)
				echo.who.seep(echo.amount, self)
				_effects.play("el_maze", echo.who.position + CHEST, 0.0, 0.5)


# --- 기믹 ---

func _inside(at: Vector2) -> Vector2:
	return at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))


func _face(way: Vector2) -> void:
	if absf(way.x) > 0.05:
		_sprite.flip_h = way.x < 0.0


func _use_gimmick() -> bool:
	if not _has_called:
		_call_form()
	elif _rite_wait <= 0.0 and not has_drake:
		_begin_rite()
	else:
		return false
	return true


func _call(kind: String, at: Vector2) -> EloiseDragonFoe:
	var thing := EloiseDragonFoe.new(kind, self)
	called.emit(thing, at)
	_effects.play("el_form", at + Vector2(0, -14), 0.0, 2.0 if kind == "drake" else 1.0)
	return thing


## 형성: 드래고네트 하나를 부른다.
func _call_form() -> void:
	noted.emit("형성")
	_has_called = true
	_act("form", 0.7)
	_after(0.7, func():
		_motion.land()
		_form = _call("form", _inside(position + _aim() * 46.0))
		shaken.emit(2.0))


## 재합성: 한가운데에 둘을 놓고 8초 동안 의식을 치른다.
func _begin_rite() -> void:
	noted.emit("재합성")
	_rite_wait = Balance.ELBOSS_RITE_EVERY
	var middle := _area.get_center()
	_dash(middle + Vector2(0, -52), 300.0)
	_rites.clear()
	for side in [-1, 1]:
		_rites.append(_call("rite", _inside(middle + Vector2(side * Balance.ELBOSS_RITE_FAR, 10))))
	_rite = Balance.ELBOSS_RITE_TIME
	_busy = Balance.ELBOSS_RITE_TIME + 0.3
	_motion.play("merge", 1.6, 4, true)


func _break_rite() -> void:
	_rite = 0.0
	noted.emit("의식이 깨졌다")
	for thing in _rites:
		if is_up(thing):
			_effects.play("el_form", thing.position + Vector2(0, -14))
		if is_instance_valid(thing):
			thing.gone = true
	_rites.clear()
	shaken.emit(4.0)
	_motion.stop()
	_busy = 0.0
	_wait = maxf(_wait, Balance.ELBOSS_RITE_BREAK)


func _merge() -> void:
	_rite = 0.0
	noted.emit("드레이크")
	for thing in _rites:
		if is_instance_valid(thing):
			_effects.play("el_form", thing.position + Vector2(0, -14))
			thing.gone = true
	_rites.clear()
	var at := _area.get_center() + Vector2(0, 14)
	_effects.play("el_again", at + Vector2(0, -46), 0.0, 1.3)
	_drake = _call("drake", at)
	_drake.guard()
	has_drake = true
	shaken.emit(8.0)
	_motion.strike("merge")
	_busy = 0.6


## 폭음파의 안전지대. 사람마다 걸어서 닿을 곳에 하나씩 두고, 혼자여도 둘을 둔다.
func open_safe(target: Fighter) -> Array[Vector2]:
	safe.clear()
	var inner := _area.grow(-Balance.ELBOSS_BOOM_SAFE - 4.0)
	var near := Balance.ELBOSS_BOOM_NEAR
	var people: Array = _people()
	if target not in people:
		people.append(target)
	while people.size() < 2:
		people.append(null)
	for who: Variant in people:
		var middle: Vector2 = who.position.clamp(inner.position, inner.end) if who else Vector2(randf_range(inner.position.x, inner.end.x), randf_range(inner.position.y, inner.end.y))
		for turn in 40:
			var at := (middle + Vector2.from_angle(randf() * TAU) * randf_range(near.x, near.y)).round()
			if inner.has_point(at) and safe.all(func(other): return other.distance_to(at) > Balance.ELBOSS_BOOM_SAFE * 2.0 + 4.0): # 겹치면 안전한 곳이 뒤집힌다.
				safe.append(at)
				break
	if safe.is_empty():
		safe.append(_area.get_center().round())
	return safe.duplicate()


## 안전지대를 뺀 무대에 고르게 흩은 자리
func scattered(spots: Array) -> Array[Vector2]:
	var list: Array[Vector2] = []
	var gap := Vector2(104, 84)
	for y in int(_area.size.y / gap.y):
		for x in int(_area.size.x / gap.x):
			var at := _area.position + Vector2(x + 0.5 + 0.3 * (y % 2), y + 0.6) * gap
			if spots.all(func(spot): return spot.distance_to(at) > Balance.ELBOSS_BOOM_SAFE + 30.0):
				list.append(at)
	return list


## 서 있는 사람들. 다인전이면 모두
func _people() -> Array:
	var list: Array = [_player]
	for mate in _player.mates:
		if mate is Player and not mate.dead and mate not in list:
			list.append(mate)
	return list


# --- 기술 ---

## 직조: 보호막을 두르고 3초를 준비한다. 그동안 깨지면 아무것도 나오지 않는다.
func _weave() -> void:
	noted.emit("직조")
	_is_weaving = true
	_raise_shield(max_hp * Balance.ELBOSS_WEAVE_FIRST, Balance.ELBOSS_WEAVE_TIME + 1.0)
	_effects.play("el_guard", position + CHEST, 0.0, 1.3)
	_motion.play("weave", 1.0, 4, true)
	_after(Balance.ELBOSS_WEAVE_TIME / tempo, func():
		_is_weaving = false
		_raise_shield(max_hp * Balance.ELBOSS_WEAVE_NEXT, Balance.ELBOSS_WEAVE_HOLD)
		_effects.play("el_guard", position + CHEST, 0.0, 1.6)
		var way := _aim()
		var from := position
		_face(way)
		_act("weave", Balance.ELBOSS_WEAVE_SHOT)
		for i in 3:
			var ray := way.rotated(deg_to_rad((i - 1) * Balance.ELBOSS_WEAVE_TURN))
			var to: Vector2 = _across(from, ray)[1]
			_warn(DangerShape.line(from, to, Balance.ELBOSS_WEAVE_HALF), Balance.ELBOSS_WEAVE_SHOT, Balance.ELBOSS_WEAVE_POWER, _shoot.bind("el_shot2", from, to, 1.5)))


func _shoot(sheet: String, from: Vector2, to: Vector2, size := 1.0) -> void:
	var length := maxf(from.distance_to(to) - GEM_TAIL * size, 4.0)
	_effects.fly(sheet, from + CHEST * 0.5, from.direction_to(to), length, clampf(length / 900.0, 0.08, 0.35), Color.WHITE, size)
	shaken.emit(1.5)


## 보석 날개의 미로: 한가운데의 네모에 가두고 아홉 발을 쏜다.
func _maze() -> void:
	noted.emit("보석 날개의 미로")
	var box := Balance.ELBOSS_MAZE_BOX
	var middle := _area.get_center().round()
	cage = Rect2(middle - box / 2.0, box)
	_dash(Vector2(middle.x, cage.position.y - 26.0), 420.0)
	_motion.play("maze", Balance.ELBOSS_MAZE_READY)
	for i in Balance.ELBOSS_MAZE_COUNT:
		_after(Balance.ELBOSS_MAZE_READY + i * Balance.ELBOSS_MAZE_GAP, _maze_shot)
	_after(Balance.ELBOSS_MAZE_READY + (Balance.ELBOSS_MAZE_COUNT - 1) * Balance.ELBOSS_MAZE_GAP + Balance.ELBOSS_MAZE_TIME + 0.15, func(): cage = Rect2())


## 네모의 바깥 테두리 어디선가 한 사람을 지나 건너편까지
func _maze_shot() -> void:
	var goal: Vector2 = _people().pick_random().position.clamp(cage.position, cage.end)
	var way := Vector2.from_angle(randf() * TAU)
	var far := cage.size.length() / 2.0 + 24.0
	var from := goal - way * far
	var to := goal + way * far
	_motion.strike("maze")
	_warn(DangerShape.line(from, to, Balance.ELBOSS_MAZE_HALF), Balance.ELBOSS_MAZE_TIME, Balance.ELBOSS_MAZE_POWER, _shoot.bind("el_gem", from, to, 1.2), func(fighter: Fighter):
		for i in 2:
			var echo := Echo.new()
			echo.who = fighter
			echo.amount = _rolled * 0.5
			echo.left = Balance.ELBOSS_MAZE_ECHO * (i + 1)
			_echoes.append(echo))


## 낙화: 셋까지 골라, 저마다 빛줄기 셋을 차례로 떨어뜨린다.
func _fall() -> void:
	noted.emit("낙화")
	var people := _people()
	people.shuffle()
	for who: Player in people.slice(0, 3):
		for i in 3:
			_after(i * Balance.ELBOSS_FALL_GAP, func():
				if not is_instance_valid(who) or who.dead:
					return
				var at := who.position
				_act("fall", Balance.ELBOSS_FALL_TIME)
				_warn_circle(at, Balance.ELBOSS_FALL_RADIUS, Balance.ELBOSS_FALL_TIME, Balance.ELBOSS_FALL_POWER, func():
					show_beam(_effects, at)
					shaken.emit(2.5)))


## 그림 속의 바닥은 가운데보다 BEAM_FOOT만큼 아래에 있다.
static func show_beam(effects: Effects, at: Vector2) -> void:
	var size := Balance.ELBOSS_FALL_RADIUS / BEAM_DRAWN
	effects.play("el_beam", at - Vector2(0, BEAM_FOOT * size), 0.0, size)


# --- 바닥과 몸의 그림 ---

func _draw_floor() -> void:
	var glow := 0.5 + 0.5 * sin(_time * 6.0)
	for at in safe:
		_floor.draw_circle(at, Balance.ELBOSS_BOOM_SAFE, Color(SAFE, 0.2 + 0.1 * glow))
		_floor.draw_arc(at, Balance.ELBOSS_BOOM_SAFE, 0.0, TAU, 40, Color(SAFE, 0.8 + 0.2 * glow), 2.0)
	if cage.has_area():
		var box := cage.grow(8.0)
		_floor.draw_rect(box, Color(Eloise.LIGHT, 0.10))
		_floor.draw_rect(box, Color(PALE, 0.55 + 0.25 * glow), false, 2.0)
		_floor.draw_rect(box.grow(4.0), Color(Eloise.LIGHT, 0.6), false, 1.0)
		for corner: Vector2 in [box.position, box.end, Vector2(box.end.x, box.position.y), Vector2(box.position.x, box.end.y)]:
			_floor.draw_colored_polygon(PackedVector2Array([corner + Vector2(0, -9), corner + Vector2(6, 0), corner + Vector2(0, 9), corner + Vector2(-6, 0)]), PALE)


func _draw_bubble() -> void:
	if _shield <= 0.0:
		return
	var ratio := clampf(_shield / _shield_most, 0.0, 1.0)
	_bubble.draw_circle(CHEST, 27.0, Color(Eloise.LIGHT, 0.16))
	_bubble.draw_arc(CHEST, 27.0, -PI / 2.0, -PI / 2.0 + TAU * ratio, 40, Color(PALE, 0.9), 1.5)

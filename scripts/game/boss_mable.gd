class_name BossMable
extends OfficeBoss
## 메이블: 망토 자락이 금빛으로 빛나는 동안 다음 공격을 피한다. 수풀에 숨어 발밑으로 다가오고, 난도질을 마치면 숨을 고르느라 틈이 난다.
## 때때로 모습을 감추지만, 숨어도 공격은 맞는다.

signal shaken(power: float)

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_mable.png")
const GRASS := preload("res://assets/effects/mab_grass.png")
const GRASS_FRAMES := 6
const GRASS_FOOT := Vector2(16, 22) ## 수풀 그림에서 땅에 닿는 곳
## 그림에 그려진 크기
const CUT_DRAWN := 50.0
const STAB_DRAWN := 120.0
const RISE_DRAWN := 48.0
const AWE_DRAWN := 58.0
const TUFT_TIME := 0.9 ## 지나간 풀이 흔들리는 시간

var _glow := 0 ## 은둔 생활: 남은 빛의 겹. 시련에서는 두 겹이다.
var _glow_wait := 0.0
var _parry := 0.0 ## 단검을 세우고 있는 동안
var _hide := 0.0 ## 매복: 숨어 있는 동안
var _is_hidden := false
var _is_last_shred := false ## 시련의 끝나지 않는 매복: 매복이 끝난 뒤에야 숨을 고른다.
var _tired := 0.0 ## 숨을 고르는 동안. 피하지 못한다.
var _paths: Array[Dictionary] = [] ## 수풀이 흔들리는 자리 {at, side, trail, real}
var _shine := MableSkills.make_glow()
var _shine2 := MableSkills.make_glow() ## 시련의 두 번째 겹
var _floor := Node2D.new() ## 바닥의 수풀
var _shade: Sprite2D ## 발밑의 그림자
var _veil := 0.0 ## 은신이 풀릴 때까지
var _veil_wait := 0.0 ## 은신이 풀린 뒤로 지난 시간
var _glimpse := 0.0 ## 숨은 채로 맞아 모습이 비치는 동안
var _tufts: Array[Dictionary] = [] ## 은신한 채 지나가 흔들리는 풀 {at, left}
var _tuft_at := Vector2.INF


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 60.0
	_shade = get_child(0)
	max_hp *= Balance.MBOSS_HP
	hp = max_hp
	_glow = _layers()
	_skills = [_split, _let_past, _ambush, _shred]
	_set_motion(MOVES, BossMotion.ROWS.mable)
	add_child(_shine)
	add_child(_shine2)
	_shine2.scale = Vector2(1.3, 1.3)
	_floor.top_level = true
	_floor.z_index = Effects.BEHIND
	_floor.draw.connect(_draw_floor)
	add_child(_floor)


func _layers() -> int:
	return 2 if trial else 1


func status() -> String:
	return "숨 고르기" if _tired > 0.0 else "흘려 넘기기" if _parry > 0.0 else "매복" if _is_hidden else "은신" if _veil > 0.0 else "은둔 %d" % _glow if _glow > 0 else ""


func stride() -> float:
	return super() * Balance.MBOSS_SPEED


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	_step_veil(delta)
	_step_tufts(delta)
	_show_body(delta)
	var is_shining := _glow > 0 and not is_unseen() and _tired <= 0.0 and stagger_left() <= 0.0
	_shine.visible = is_shining
	_shine2.visible = is_shining and _glow > 1
	_shine.frame = int(_time * 10.0) % MableSkills.GLOW_FRAMES
	_shine2.frame = int(_time * 10.0 + 4.0) % MableSkills.GLOW_FRAMES
	_floor.queue_redraw()


func _passive_step(delta: float) -> void:
	if _glow <= 0:
		_glow_wait -= delta
		if _glow_wait <= 0.0:
			_glow = _layers()
	if trial: # 시련에서 빨라지는 것은 기믹이 돌아오는 때뿐이다.
		delta /= Trials.boss("hurry")
	_tired = maxf(_tired - delta, 0.0)
	if _parry > 0.0:
		_parry = maxf(_parry - delta, 0.0)
		if _parry <= 0.0:
			_motion.stop()
	if _is_hidden and _hide > 0.0:
		_creep(delta)


# --- 은둔 생활과 흘려 넘기기 ---

## 숨을 고르거나 흐트러지거나 모습을 감춘 동안에는 피하지 못한다.
func can_dodge() -> bool:
	return is_able() and _tired <= 0.0 and not is_unseen() and (_parry > 0.0 or _glow > 0)


func dodges() -> bool:
	if not can_dodge():
		return false
	if _parry > 0.0:
		_counter()
		return true
	_glow -= 1
	if _glow <= 0:
		_glow_wait = Balance.MBOSS_HIDE_REST
	_effects.play("mab_dodge", position + CHEST)
	return true


## 단검을 세우고 기다린다. 이때 맞으면 피하고 곧바로 찌른다.
## 은신한 동안에는 피하지 못하므로 다른 기술로 바꾼다.
func _let_past() -> void:
	if _veil > 0.0:
		_split()
		return
	_say("흘려 넘기기")
	_parry = Balance.MBOSS_PARRY_TIME
	_busy = maxf(_busy, Balance.MBOSS_PARRY_TIME)
	_motion.wind("parry", 0.3)


func _counter() -> void:
	_parry = 0.0
	_busy = 0.0
	_effects.play("mab_parry", position + CHEST)
	_act("stab", Balance.MBOSS_STAB_TIME)
	var from := position
	var to := from + _aim() * Balance.MBOSS_STAB.x
	_sprite.flip_h = to.x < from.x
	_warn(DangerShape.line(from, to, Balance.MBOSS_STAB.y), Balance.MBOSS_STAB_TIME, Balance.MBOSS_STAB_POWER, func():
		_show_line("mab_stab", from + CHEST * 0.5, to + CHEST * 0.5, STAB_DRAWN, true)
		_dash(from.lerp(to, 0.7), 900.0), _scar)


## 메이블의 공격에 맞으면 흉터가 남는다.
func _scar(fighter: Fighter) -> void:
	if fighter == _player:
		_player.mable.wound(trial)


# --- 기술 ---

## 끊어 가르기: 달려들어 넓게 베기를 두 번
func _split() -> void:
	_say("끊어 가르기")
	for i in 2:
		_after(i * (_cut_time() + 0.12), _cut_in.bind(i))


## 바짝 붙어 베므로 시련에서도 비켜설 틈은 남긴다.
func _cut_time() -> float:
	return Balance.MBOSS_CUT_TIME * (Balance.MBOSS_CUT_EASE if trial else 1.0)


func _cut_in(turn: int) -> void:
	_act("cut2" if turn == 1 else "cut", _cut_time())
	var way := _aim()
	var from := _inside(position + way * clampf(position.distance_to(_player.position) - 28.0, 0.0, Balance.MBOSS_CUT_STEP))
	_dash(from, 300.0)
	_warn(DangerShape.arc(from, way, Balance.MBOSS_CUT.x, deg_to_rad(Balance.MBOSS_CUT.y)), _cut_time(), Balance.MBOSS_CUT_POWER, func():
		_effects.play("mab_cut2" if turn == 1 else "mab_cut", from + CHEST * 0.5, way.angle(), Balance.MBOSS_CUT.x / CUT_DRAWN, false, way.x < 0.0), _scar)


func _inside(at: Vector2) -> Vector2:
	return at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))


## 난도질: 플레이어를 지나는 긴 띠를 차례로 벤다. 마치면 숨을 고르고, 시련에서는 곧바로 매복으로 이어진다.
func _shred() -> void:
	_say("난도질")
	var count := 5 if second else 3
	var turn := randf() * PI
	for i in count:
		_after(i * Balance.MBOSS_SHRED_GAP, _shred_line.bind(i, turn + PI * 0.62 * i))
	_after((count - 1) * Balance.MBOSS_SHRED_GAP + Balance.MBOSS_SHRED_TIME + 0.1, func():
		if trial:
			_is_last_shred = true
			_ambush()
		else:
			_breathe())


func _shred_line(turn: int, angle: float) -> void:
	if turn == 0:
		_act("shred", Balance.MBOSS_SHRED_TIME)
	var way := Vector2.from_angle(angle)
	var from := _player.position - way * Balance.MBOSS_SHRED.x / 2.0
	var to := _player.position + way * Balance.MBOSS_SHRED.x / 2.0
	_warn(DangerShape.line(from, to, Balance.MBOSS_SHRED.y), Balance.MBOSS_SHRED_TIME, Balance.MBOSS_SHRED_POWER, func():
		_motion.strike("shred2" if turn % 2 == 1 else "shred")
		_show_line("mab_shred", from + CHEST * 0.5, to + CHEST * 0.5, MableSkills.SHRED_DRAWN, true)
		position = _inside(from)
		_dash(to, 1500.0)
		shaken.emit(2.0), _scar)


## 모습을 드러내고 숨을 고른다. 그동안 피하지 못한다.
func _breathe() -> void:
	_unveil()
	_say("숨 고르기")
	_tired = Balance.MBOSS_TIRED
	_busy = maxf(_busy, Balance.MBOSS_TIRED)


# --- 매복 ---

## 사라진 뒤 수풀 흔들리는 길이 플레이어의 발밑까지 다가온다. 몸은 진짜 길을 따라가며, 맞는다. 위엄 뒤에는 길이 셋이고, 진짜만 금빛 띠를 두른다.
func _ambush() -> void:
	_say("매복")
	_motion.strike("hide")
	_effects.play("mab_grass", position + Vector2(0, -8), 0.0, 1.6)
	_hide = Balance.MBOSS_AMBUSH_HIDE
	_is_hidden = true
	_busy = maxf(_busy, 0.1)
	var count := 3 if second else 1
	for i in count:
		_paths.append({"at": position, "side": TAU * i / count + randf(), "trail": [] as Array[Vector2], "real": i == 0})


func _creep(delta: float) -> void:
	_busy = maxf(_busy, 0.1)
	_hide -= delta
	for path in _paths:
		var goal := _player.position
		if not path.real:
			goal = _inside(goal + Vector2.from_angle(path.side) * 84.0)
		# 남은 시간에 맞춰 다가가, 숨은 시간이 끝날 때 발밑에 닿는다.
		path.at = path.at.move_toward(goal, path.at.distance_to(goal) * minf(delta / maxf(_hide, delta), 1.0))
		if path.trail.is_empty() or path.trail[0].distance_to(path.at) > 11.0:
			path.trail.push_front(path.at)
			if path.trail.size() > 7:
				path.trail.pop_back()
		if path.real:
			position = path.at
	if _hide <= 0.0:
		_spring()


## 다가온 자리에서 솟아오른다.
func _spring() -> void:
	var at := _inside(_player.position)
	_paths = _paths.filter(func(path): return path.real)
	position = at
	_warn_circle(at, Balance.MBOSS_AMBUSH_RADIUS, Balance.MBOSS_AMBUSH_TIME / tempo, Balance.MBOSS_AMBUSH_POWER, func():
		_appear()
		_motion.strike("rise")
		_effects.play("mab_rise", at + Vector2(0, -6), 0.0, Balance.MBOSS_AMBUSH_RADIUS / RISE_DRAWN)
		shaken.emit(4.0)
		if _is_last_shred:
			_is_last_shred = false
			_breathe(), _scar)


func _appear() -> void:
	_paths.clear()
	_hide = 0.0
	_is_hidden = false
	_show_body(0.0)


func _leave_ghost(delta: float) -> void:
	if is_unseen():
		_was = position
	else:
		super(delta)


## 숨은 몸을 대신해 흔들리는 수풀
func _draw_floor() -> void:
	for i in _tufts.size():
		_draw_tuft(_tufts[i].at, int(_time * 12.0) + i, minf(_tufts[i].left / TUFT_TIME * 1.6, 1.0))
	for path in _paths:
		var frame := int(_time * 12.0)
		for i in path.trail.size():
			_draw_tuft(path.trail[i], frame + i, 1.0 - i * 0.12)
		if path.real and second: # 진짜가 지나는 길에만 감기는 금빛 띠
			for i in range(path.trail.size() - 1, 0, -1):
				var ends: Array[Vector2] = [path.trail[i].round() - Vector2(0, 4), path.trail[i - 1].round() - Vector2(0, 4)]
				_floor.draw_line(ends[0], ends[1], Color(Mable.GOLD, 0.95 - i * 0.1), 6.0)
				_floor.draw_line(ends[0], ends[1], Color(1.0, 1.0, 0.9, 0.95 - i * 0.1), 2.0)


# --- 위엄 ---

## 흐트러짐에서 일어나며 한 번, 둘레를 크게 베어 위엄을 드러낸다.
func _on_second() -> void:
	_unveil()
	_say("위엄")
	_wait = 0.6
	_chain = 0
	_act("awe", Balance.MBOSS_AWE_TIME)
	var at := position
	_warn_circle(at, Balance.MBOSS_AWE_RADIUS, Balance.MBOSS_AWE_TIME, Balance.MBOSS_AWE_POWER, func():
		_effects.play_behind("mab_awe", at + Vector2(0, -4), Balance.MBOSS_AWE_RADIUS / AWE_DRAWN)
		shaken.emit(6.0), _scar)


# --- 은신 ---

## 풀린 때부터 재서 숨는다. 단검을 세우거나 매복하거나 숨을 고르는 동안에는 끝나기를 기다린다.
func _step_veil(delta: float) -> void:
	_glimpse = maxf(_glimpse - delta, 0.0)
	if _veil > 0.0:
		_veil -= delta
		if _veil <= 0.0:
			_unveil()
		return
	_veil_wait += delta
	if _veil_wait >= _veil_rest() and is_able() and _parry <= 0.0 and _tired <= 0.0 and not _is_hidden:
		_say("은신")
		_effects.play("mab_grass", position + Vector2(0, -8), 0.0, 1.6)
		_veil = Balance.MBOSS_VEIL_TIME_TRIAL if trial else Balance.MBOSS_VEIL_TIME


func _veil_rest() -> float:
	return Balance.MBOSS_VEIL_WAIT_TRIAL if trial else Balance.MBOSS_VEIL_WAIT_SECOND if second else Balance.MBOSS_VEIL_WAIT


func _unveil() -> void:
	_veil = 0.0
	_veil_wait = 0.0


func is_unseen() -> bool:
	return _veil > 0.0 or _is_hidden


## 몸과 그림자를 감춘다. 숨은 채로 맞으면 잠깐 비친다.
func _show_body(delta: float) -> void:
	var goal := 1.0 if not is_unseen() else 0.45 + 0.15 * sin(_time * 45.0) if _glimpse > 0.0 else 0.0
	_motion.self_modulate.a = goal if goal > 0.0 else move_toward(_motion.self_modulate.a, 0.0, delta * 4.0)
	_shade.visible = not is_unseen()


func figure() -> Array[Sprite2D]:
	return [] if _motion.visible and _motion.self_modulate.a <= 0.0 else super()


## 지나간 자리의 풀이 잠깐 흔들린다. 가만히 서 있으면 흔들리지 않는다.
func _step_tufts(delta: float) -> void:
	for tuft in _tufts:
		tuft.left -= delta
	_tufts = _tufts.filter(func(tuft): return tuft.left > 0.0)
	if _veil > 0.0 and not _is_hidden and position.distance_to(_tuft_at) > 11.0:
		_tuft_at = position
		_tufts.append({"at": position, "left": TUFT_TIME})


func _draw_tuft(at: Vector2, frame: int, alpha: float) -> void:
	var size := GRASS.get_size() / Vector2(GRASS_FRAMES, 1)
	_floor.draw_texture_rect_region(GRASS, Rect2(at.round() - GRASS_FOOT, size), Rect2(Vector2(frame % GRASS_FRAMES, 0) * size, size), Color(1, 1, 1, alpha))


## 숨은 동안에는 머리 위에 글자를 띄우지 않는다.
func _say(text: String) -> void:
	if not is_unseen():
		noted.emit(text)


# --- 맞을 때와 정리 ---

func hit(amount: float, push: Vector2) -> bool:
	if is_unseen():
		_glimpse = Balance.MBOSS_GLIMPSE
	return super(amount, push)


func fall() -> void:
	super()
	_unveil()
	_show_body(0.0)


## 기절해도 은신은 이어지고, 흐트러지면 풀린다.
func _stop() -> void:
	super()
	_parry = 0.0
	_tired = 0.0
	_is_last_shred = false
	_appear()
	if _stagger > 0.0:
		_unveil()

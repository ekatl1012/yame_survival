class_name BossUnru
extends OfficeBoss
## 공운루: 아주 빠르게 돌아다니고, 빗나간 플레이어의 공격을 베껴서 되돌려 쓴다. 공격한 뒤에만 잠깐 멈춘다.

signal vanished ## 퀴네에: 완전히 사라진다. 다시 나타날 때까지 맞지 않는다.
signal returned

const MOVES := preload("res://assets/sprites/move_unru.png")
const HP := 0.75 ## 사라지고 흘려내는 시간이 길어 다른 보스보다 낮다.
const DAMAGE := 0.6
const JADE := Color("8fe6e0")
const JADE_SHADER := preload("res://scripts/game/jade.gdshader")
const SPEED := 3.2 ## 플레이어의 평소 이동속도의 배수
const TRIAL_SPEED := 4.2
const MIN_SPEED := 5.0 ## 아무리 느려도 들개의 이만큼은 된다.
const TURN := 7.0 ## 방향을 바꾸는 빠르기
const ARRIVE := 24.0 ## 갈 곳에 이만큼 가까워지면 느려진다.
const WALL_WAIT := 0.8
const LUNGE := 780.0
const REST := 1.0 ## 공격한 뒤 멈추는 시간(초)
const REST_BLOOM := 0.6
const TRIAL_REST := 0.7 ## 시련에서 멈추는 시간의 배수
const OPEN_EYE := preload("res://scripts/game/unru_eye.gdshader")
const COPY_CHANCE := 0.55
const COPY_WARNING := 0.75
const COPY_CAP := 0.6 ## 시련에서 베낀 공격 한 방이 깎는 체력의 한도(최대 체력의 비율)
const PARRY_TIME := 1.5
const VANISH_TIME := 5.0
const VANISH_WAIT := 20.0
const VANISH_STRIKE := 1.3 ## 사라진 동안 베는 간격(초)
const MOON_TIME := 5.0
const FULL_MOON_POWER := 1.3
const NEW_MOON_PACE := 1.4
const TRIAL_TEMPO := 1.25 ## 시련의 공운루는 피하기 쉽고 맞히기 어렵다. 예고가 길고 기술을 이어 쓰지 않는다.
const TRIAL_PUNISH := 1.0 ## 시련: 플레이어의 공격이 빗나갈 때 주는 피해(공격력의 배수)
const TRIAL_REFLECT := 0.3 ## 시련: 공격을 피하고 되돌려 줄 확률
const TRIAL_BLOOM := 0.7 ## 시련: 개화하는 체력의 비율
const LAST_WARNING := 2.0
const LAST_RADIUS := 112.0
const LAST_HEAL := 0.1
const STANCE_TIME := 0.35 ## 천이성도의 자세를 잡는 시간(초)
const DANCE: Array[String] = ["galla", "galla2", "galla3"] ## 검무의 세 번 베는 동작

var copies: Array[Dictionary] = []

var _rest := 0.0
var _roam := 0.0 ## 예고를 남겨 두고 계속 뛰어다니는 시간(초)
var _parry := 0.0
var _vanish := 0.0
var _vanish_wait := 9.0
var _vanish_strike := 0.0
var _moon := 0.0 ## 달이 바뀔 때까지. 개화하기 전에는 0
var _is_full := true
var _is_last := false ## 실존으로 버티는 중
var _has_endured := false
var _around := 1.0 ## 플레이어를 도는 방향
var _turn_wait := 0.0
var _wall_wait := 0.0 ## 벽에 막혀 다시 돌아설 수 있을 때까지
var _drift := Vector2.ZERO ## 지금 움직이는 속도
var _sign := Sprite2D.new() ## 머리 위에 뜨는, 베낀 스킬의 그림
var _sign_left := 0.0
var _next_copy := 0
var _own_moves: Array[String] = []
var _sheets := {} ## 불러온 베낀 동작의 그림. 번호 -> Texture2D


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	max_hp *= HP
	hp = max_hp
	damage *= DAMAGE
	faction = "finger"
	keep = 74.0
	if trial:
		second_line = TRIAL_BLOOM
		tempo = TRIAL_TEMPO
	skill_interval = 1.9
	_skills = [_galla, _snail, _heaven]
	_own_moves.assign(BossMotion.ROWS.unru)
	_set_motion(MOVES, _own_moves)
	_sign.scale = Vector2.ONE * 0.75
	_sign.position = Vector2(0, -98)
	_sign.visible = false
	add_child(_sign)


func status() -> String:
	return "%d" % copies.size() if not copies.is_empty() else ""


func status_icon() -> String:
	return "eye"


func is_vanished() -> bool:
	return _vanish > 0.0


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	if is_able() and _strike <= 0.0 and _parry > 0.0:
		_sprite.frame = Pose.READY
	_roam -= delta
	if _roam > 0.0 and is_able() and is_casting() and _dash_speed <= 0.0 and _parry <= 0.0 and not is_vanished() and _walk(delta):
		_sprite.frame = Pose.WALK if fmod(_time, 0.3) < 0.15 else Pose.IDLE
	if _moon > 0.0 or _parry > 0.0:
		queue_redraw()


func _walk_speed() -> float:
	return maxf(_player.stats.move_speed() * (TRIAL_SPEED if trial else SPEED), speed * MIN_SPEED)


## 멈춰 서지 않고 플레이어의 둘레를 돈다. 벽에 막히면 한 번만 돌아서고, 방향은 서서히 바꾼다.
func _walk(delta: float) -> bool:
	if _rest > 0.0:
		_drift = Vector2.ZERO
		return false
	_turn_wait -= delta
	_wall_wait -= delta
	var inner := _area.grow(-30)
	if _turn_wait <= 0.0 or (_wall_wait <= 0.0 and not inner.has_point(_orbit_goal())):
		_turn_wait = randf_range(0.9, 2.0)
		_wall_wait = WALL_WAIT
		_around = -_around
	var goal := _orbit_goal().clamp(inner.position, inner.end)
	var top := _walk_speed() * pace()
	var want := (goal - position).limit_length(ARRIVE) / ARRIVE * top
	_drift = _drift.move_toward(want, top * TURN * delta)
	position = (position + _drift * delta).clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))
	return _drift.length() > 8.0


func _orbit_goal() -> Vector2:
	return _player.position + _player.position.direction_to(position).rotated(_around * 0.9) * keep


func _passive_step(delta: float) -> void:
	_rest = maxf(_rest - delta, 0.0)
	_sign_left -= delta
	_sign.visible = _sign_left > 0.0
	if _moon > 0.0:
		_step_moon(delta)
	if _parry > 0.0:
		_parry = maxf(_parry - delta, 0.0)
		_busy = maxf(_busy, 0.05)
		if _parry <= 0.0: # 흘려내기를 마치며 도를 돌려 내린다.
			_motion.land()
		queue_redraw()
	if _vanish > 0.0:
		_step_vanish(delta)
	else:
		_vanish_wait -= delta


func _use_gimmick() -> bool:
	if _vanish_wait <= 0.0:
		_kynee()
		return true
	return false


func _use_skill() -> void:
	if _vanish_wait > 0.0 and not copies.is_empty() and randf() < COPY_CHANCE:
		var index := _next_copy % copies.size()
		var move: Dictionary = copies[index]
		_replay(move)
		if Techs.SKILLS.get(move.id, {}).get("once", false): # 웨이브마다 한 번인 스킬은 베껴서도 한 번만 쓴다.
			copies.remove_at(index)
			_next_copy = index
		else:
			_next_copy += 1
		return
	super()


func _on_land(_hit_player: bool) -> void:
	if not is_vanished():
		_rest = (REST_BLOOM if _moon > 0.0 else REST) * (TRIAL_REST if trial else 1.0)


func _against(_fighter: Fighter) -> float:
	return FULL_MOON_POWER if _moon > 0.0 and _is_full else 1.0


func pace() -> float:
	return super() * (NEW_MOON_PACE if _moon > 0.0 and not _is_full else 1.0)


# --- 베끼기 ---

func _act(move: String, time: float, is_plain := false) -> void:
	_change_sheet(move)
	super(move, time, is_plain)
	_motion.step(0.0, false)


## 앞의 동작과 상관없이 곧바로 휘두른다.
func _strike_as(move: String) -> void:
	_change_sheet(move)
	_motion.strike(move)
	_motion.step(0.0, false)


## 그 동작이 들어 있는 그림으로 바꾼다. 그림마다 마지막 줄에 걷기와 숨쉬기가 있어 언제 바꾸어도 된다.
func _change_sheet(move: String) -> void:
	var index := UnruCopies.sheet(move)
	var texture := MOVES if index < 0 else _load_sheet(index)
	if _motion.texture == texture:
		return
	var names := _own_moves
	if index >= 0:
		names = []
		names.assign(UnruCopies.SHEETS[index])
	_motion.moves = names
	_motion.frame = 0
	_motion.texture = texture
	_motion.vframes = names.size() + 1


func _load_sheet(index: int) -> Texture2D:
	if _sheets.get(index) == null:
		var path := UnruCopies.path(index)
		_sheets[index] = ResourceLoader.load_threaded_get(path) if _sheets.has(index) else load(path)
	return _sheets[index]


## 싸우는 중에 멈칫하지 않게, 베끼는 순간부터 뒤에서 그림을 불러온다.
func _prepare_sheets(id: String) -> void:
	for move: String in UnruCopies.of(id):
		var index := UnruCopies.sheet(move)
		if index >= 0 and not _sheets.has(index):
			ResourceLoader.load_threaded_request(UnruCopies.path(index))
			_sheets[index] = null


## 빗나간 공격을 베낀다. 눈이 번쩍이고 머리 위에 그 스킬이 뜬다.
func learn(move: Dictionary) -> void:
	copies.append(move)
	_prepare_sheets(move.id)
	_next_copy = copies.size() - 1 # 방금 베낀 것부터 보여 준다.
	if is_vanished():
		return
	_effects.play("glance", position + Vector2(0, -46))
	_show_sign(move)
	noted.emit("복사: " + move.title)


## 빗나간 공격은 그대로 빈틈이 된다(시련). 베낀 공격이어도 다친다.
func punish() -> void:
	if trial and not _player.is_hidden() and _player.take_damage(Piece.dice(1, damage * TRIAL_PUNISH), self):
		noted.emit("빈틈")
		_effects.play("glance", _player.position + Vector2(0, -20))


func _next_wait() -> float:
	return skill_interval


func _show_sign(move: Dictionary) -> void:
	if move.icon != "":
		_sign.texture = load(move.icon)
		_sign_left = 1.4


## 베낀 공격이 닿는 거리까지 파고들어 똑같이 쓴다.
func _replay(move: Dictionary) -> void:
	noted.emit(move.title)
	_show_sign(move)
	_close_in(move.stand, func():
		var from := position
		var turn := _aim().angle()
		_slip(COPY_WARNING)
		_face(_aim())
		var moves := UnruCopies.of(move.id)
		_act(moves[0], COPY_WARNING + move.hits[0].age)
		for i in move.hits.size():
			var hit: Dictionary = move.hits[i]
			var outline: Array[PackedVector2Array] = []
			for points: PackedVector2Array in hit.outline:
				outline.append(Transform2D(turn, from) * points)
			var follow: String = moves[i % moves.size()] if i > 0 and moves.size() > 1 else ""
			_after(hit.age, func(): danger.warn_shape(self, DangerShape.traced(outline, from), COPY_WARNING * tempo, _strike_copied.bind(move.ratio, follow)))
		for look in move.looks:
			_after(COPY_WARNING + look.age, func(): _effects.echo(look, from, turn, JADE_SHADER)))


## follow: 이어지는 동작. 비어 있으면 치켜든 동작을 그대로 내리친다.
func _strike_copied(fighters: Array[Fighter], ratio: float, follow: String) -> void:
	var usual := blow_cap
	if trial:
		blow_cap = _player.stats.max_hp() * COPY_CAP
	_strike_down(fighters, ratio, _strike_as.bind(follow) if follow else Callable(), Callable())
	blow_cap = usual


## 플레이어에게서 gap만큼 떨어진 곳으로 순식간에 다가간 뒤 부른다.
func _close_in(gap: float, action: Callable) -> void:
	var goal := (_player.position - _aim() * gap).clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))
	_dash(goal, LUNGE)
	_after(position.distance_to(goal) / LUNGE + 0.02, action)


# --- 기술 ---

## 시련에서는 벨 자리만 남겨 두고 몸은 계속 움직인다. 공격이 떨어진 뒤에만 멈춘다.
func _slip(time: float) -> void:
	if trial:
		_roam = time * tempo


func _galla() -> void:
	noted.emit("갈라베기")
	_close_in(46.0, _slash.bind(0.55, 2.4))


## 움직이는 방향이 아니라 벨 쪽을 바라본다.
func _face(way: Vector2) -> void:
	if absf(way.x) > 0.05:
		_sprite.flip_h = way.x < 0.0


func _slash(time: float, ratio: float, move := "galla") -> void:
	var from := position
	var way := _aim()
	_face(way)
	_act(move, time)
	_slip(time)
	_warn(DangerShape.arc(from, way, 86.0, deg_to_rad(55)), time, ratio, func(): _effects.play("galla", from + CHEST, way.angle(), 1.75))


func _snail() -> void:
	noted.emit("우렁각시")
	_roam = 0.9 * tempo
	_act("snail", 0.9)
	var at := _player.position
	_warn_circle(at, 36.0, 0.9, 2.0, func(): _effects.play("snail", at + Vector2(0, -8), 0.0, 0.8), func(fighter: Fighter):
		if fighter == _player:
			_player.snared_left = 3.0)


## 천이성도: 검을 비스듬히 세우고 기다린다. 이때 맞은 공격은 흘려내고 베낀다.
func _heaven() -> void:
	noted.emit("천이성도")
	_parry = PARRY_TIME
	_change_sheet("heaven")
	_motion.wind("heaven", STANCE_TIME)


func dodges() -> bool:
	return _parry > 0.0 or _is_last


func reflect_chance() -> float:
	return TRIAL_REFLECT if trial and is_able() else 0.0


# --- 퀴네에 ---

func _kynee() -> void:
	noted.emit("퀴네에")
	_effects.play_behind("kynee", position + Vector2(0, -58), 1.25)
	_vanish = VANISH_TIME
	_vanish_strike = 0.9
	_set_shown(false)
	vanished.emit()


## 사라진 동안에는 플레이어의 곁을 따라다니며 벤다. 예고는 그대로 보인다.
func _step_vanish(delta: float) -> void:
	_vanish -= delta
	_busy = maxf(_busy, 0.05)
	if _vanish <= 0.0:
		_appear()
		_slash(0.6, 2.4)
		return
	_vanish_strike -= delta
	if _vanish_strike <= 0.0 and _vanish > 0.9:
		_vanish_strike = VANISH_STRIKE
		position = _beside()
		_slash(0.8, 2.0)


func _beside() -> Vector2:
	var inner := _area.grow(-24)
	return (_player.position + Vector2.from_angle(randf() * TAU) * 46.0).clamp(inner.position, inner.end)


func _appear() -> void:
	_vanish = 0.0
	_vanish_wait = VANISH_WAIT
	if not visible:
		position = _beside()
		_set_shown(true)
		_effects.play_behind("kynee", position + Vector2(0, -58), 1.25, true)
		returned.emit()


func _set_shown(on: bool) -> void:
	visible = on


# --- 개화와 실존 ---

func _on_second() -> void:
	noted.emit("개화 E.G.O. 삭망")
	# 앞머리에 가려져 있던 오른쪽 눈이 드러난다.
	_motion.material = ShaderMaterial.new()
	_motion.material.shader = OPEN_EYE
	_effects.play("syzygy", position + Vector2(0, -62))
	_is_full = true
	_moon = MOON_TIME
	skill_interval = 1.4
	_strike_as("bloom")


func _step_moon(delta: float) -> void:
	_moon -= delta
	if _moon > 0.0:
		return
	_moon = MOON_TIME
	_is_full = not _is_full
	noted.emit("망월" if _is_full else "삭월")
	if not _is_full:
		_player.dimmed_left = MOON_TIME


func hit(amount: float, push: Vector2) -> bool:
	return false if is_vanished() else super(amount, push)


## 처음 쓰러질 때 체력 1로 버티고, 둘레를 크게 친다. 맞히면 체력을 되찾는다.
func lose(amount: float) -> bool:
	if is_vanished() or _is_last:
		return false
	if amount < hp or _has_endured:
		return super(amount)
	_has_endured = true
	second = true
	hp = 1.0
	_stop()
	_is_last = true
	_stagger = 0.0
	if _moon <= 0.0:
		_on_second()
	noted.emit("시지프 :: 실존")
	var at := position
	_act("exist", LAST_WARNING)
	_warn_circle(at, LAST_RADIUS, LAST_WARNING, 3.0, func():
		_effects.play("existence", at + CHEST, 0.0, LAST_RADIUS / 60.0)
		_is_last = false
		_rest = 2.0
		_wait = 2.0, func(fighter: Fighter):
			if fighter == _player:
				hp = maxf(hp, max_hp * LAST_HEAL))
	return false


## 실존으로 버티는 동안에는 기절하지 않는다. 버티게 만든 그 한 방에 딸린 기절도 마찬가지다.
func stun(time: float) -> void:
	if not _is_last:
		super(time)


func _stop() -> void:
	super()
	_is_last = false # 버티기를 끝낼 공격이 거두어졌으니 무적도 풀린다.
	_parry = 0.0
	if is_vanished():
		_appear()


func _draw() -> void:
	if _parry > 0.0: # 흘려내는 동안 앞에 뜨는 빛의 결
		var side := -1.0 if _sprite.flip_h else 1.0
		for i in 26:
			var t := i / 25.0
			var at := Vector2(side * (16.0 + sin(t * PI) * 5.0), lerpf(-44.0, -2.0, t))
			draw_rect(Rect2(at.round(), Vector2(2, 2)), Color.WHITE if int(i + _time * 30.0) % 7 < 2 else JADE)
	if _moon > 0.0:
		var moon := preload("res://assets/ui/moon_full.png") if _is_full else preload("res://assets/ui/moon_new.png")
		draw_texture(moon, Vector2(-moon.get_width() / 2.0 + 18.0, -78.0).round())


# --- 시련 ---

func _trial_skills() -> Array[Callable]:
	return [_dance, _shells]


## 검무: 세 번 파고들며 잇달아 벤다.
func _dance() -> void:
	noted.emit("검무")
	for i in 3:
		_after(i * 0.85 + 0.01, func(): _close_in(46.0, _slash.bind(0.55, 1.8, DANCE[i])))


## 우렁각시 셋이 플레이어를 둘러싸고, 가운데를 벤다.
func _shells() -> void:
	var middle := _player.position
	var turn := randf() * TAU
	_roam = 1.3 * tempo
	_act("snail", 0.9)
	_after(0.92, _act.bind("galla2", 0.38))
	for i in 3:
		var at := middle + Vector2.from_angle(turn + TAU * i / 3.0) * 44.0
		_warn_circle(at, 30.0, 0.9, 1.5, func(): _effects.play("snail", at + Vector2(0, -8), 0.0, 0.7), func(fighter: Fighter):
			if fighter == _player:
				_player.snared_left = 1.5)
	_after(0.4, func(): _cut(middle, Vector2.from_angle(turn), 11.0, 0.9, 2.2, JADE))

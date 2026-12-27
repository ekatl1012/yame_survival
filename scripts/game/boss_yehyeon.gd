class_name BossYehyeon
extends OfficeBoss
## 이예현: 멀리서 흰 불꽃으로 심판하다가, 궁지에 몰리면 달려들어 도살하고, 끝에는 불의 심판자로 강림한다.

enum Stage { JUDGE, SLAY, ADVENT }

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_yehyeon.png")
static var SLAY_MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_yehyeon_s.png")
const SLAY_SHEET := preload("res://assets/sprites/boss_yehyeon_s.png")
const SWORD_DRAWN := 51.0
const STAB_DRAWN := 113.0
const SAFE := Color("eef2ff")

var stage := Stage.JUDGE

var _judge_wait := 8.0 ## 다음 심판의 시간까지
var _hunt_wait := 6.0 ## 다음 도살의 시간까지
var _hunt_left := 0.0 ## 도살의 시간: 쫓아다니는 동안
var _hunt_strike := 0.0
var _tired_left := 0.0
var _burn_left := 0.0 ## 플레이어에게 붙은 불
var _burn_wait := 0.0
var _burnt: Player ## 그 불이 붙은 사람
var _sins := 0 ## 시련: 죄의 선고
var _sin_left := 0.0
var _safe: Array[Vector2] = [] ## 심판의 시간에 비어 있는 흰 원
var _looks := YehyeonLooks.new()
var _floor := Node2D.new()


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 112.0
	second_line = _lines().x
	_skills = [_sword, _flame, _verdict]
	_set_motion(MOVES, BossMotion.ROWS.yehyeon)
	_looks.z_as_relative = true
	add_child(_looks)
	_floor.top_level = true
	_floor.z_index = Effects.BEHIND
	_floor.draw.connect(_draw_safe)
	add_child(_floor)


## 도살자, 불의 심판자가 되는 체력의 비율
func _lines() -> Vector2:
	return Balance.YBOSS_LINES_TRIAL if trial else Balance.YBOSS_LINES


func status() -> String:
	var state: String = "지침" if _tired_left > 0.0 else "도살의 시간 %d초" % ceili(_hunt_left) if _hunt_left > 0.0 else ["심판자", "도살자", "불의 심판자"][stage]
	return state + ("  죄 %d" % _sins if _sins > 0 else "")


func stride() -> float:
	return super() * (1.0 + Balance.YBOSS_SLAY_SPEED if stage == Stage.SLAY else 1.0)


func reduce(amount: float) -> float:
	return super(amount) * (1.0 - Balance.YBOSS_JUDGE_GUARD if stage == Stage.JUDGE else 1.0)


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	_step_burn(delta)
	_looks.show_state(delta, stage == Stage.JUDGE and not _safe.is_empty(), _hunt_left > 0.0, stage == Stage.ADVENT and stagger_left() <= 0.0)


func _passive_step(delta: float) -> void:
	_judge_wait -= delta
	_hunt_wait -= delta
	_tired_left = maxf(_tired_left - delta, 0.0)
	_sin_left -= delta
	if _sin_left <= 0.0:
		_sins = 0
	if _hunt_left > 0.0:
		_hunt(delta)


# --- 단계 ---

func lose(amount: float) -> bool:
	if super(amount):
		return true
	if stage != Stage.ADVENT and second and hp <= max_hp * _lines().y:
		_descend()
	return false


## 흐트러짐에서 일어나면 도살자가 된다.
func _on_second() -> void:
	if stage != Stage.JUDGE:
		return
	stage = Stage.SLAY
	noted.emit("도살자")
	damage *= 1.0 + Balance.YBOSS_SLAY_POWER
	keep = 44.0
	_skills = [_sword, _rampage, _butcher]
	_last = -1
	_chain = 0
	_redden()


## 눈빛과 칼날이 진홍색으로 바뀐다.
func _redden() -> void:
	_motion.texture = SLAY_MOVES
	_sprite.texture = SLAY_SHEET
	_effects.play_behind("yeh_rage", position + YehyeonSkills.RAGE_FOOT)


## 불의 심판자: 남은 체력이 얼마 없으면 흐트러짐도 떨치고 강림한다.
func _descend() -> void:
	if stage == Stage.JUDGE: # 한 번에 크게 다쳐 도살자를 건너뛰었다.
		_on_second()
	stage = Stage.ADVENT
	_stagger = 0.0
	_stun = 0.0
	_sprite.position.x = 0.0
	_stop()
	noted.emit("\"악마같은 불의 심판자\" 강림")
	keep = 56.0
	_skills = [_sword, _myeol, _sal]
	_last = -1
	_chain = 0
	_judge_wait = 7.0
	_wait = 0.5
	_show_motion(true)
	_act("advent", Balance.YBOSS_ADVENT_TIME)
	var at := position
	_slay_circle(at, Balance.YBOSS_ADVENT_RADIUS, Balance.YBOSS_ADVENT_TIME, Balance.YBOSS_ADVENT_POWER, func():
		var size := Balance.YBOSS_ADVENT_RADIUS / YehyeonSkills.ADVENT_DRAWN
		_effects.play_behind("yeh_advent", at + YehyeonSkills.ADVENT_FOOT * size, size))


# --- 심판과 도살의 공격 ---

## 심판 기술. 시련에서는 맞을 때마다 죄가 쌓인다.
func _judge(shape: DangerShape, time: float, power: float, show: Callable, after := Callable()) -> void:
	_warn(shape, time, power, show, _condemn.bind(after))


func _judge_circle(center: Vector2, radius: float, time: float, power: float, show: Callable) -> void:
	_warn_circle(center, radius, time, power, show, _condemn.bind(Callable()))


func _condemn(fighter: Fighter, after: Callable) -> void:
	if after.is_valid():
		after.call(fighter)
	if trial and fighter == _player:
		_sins = mini(_sins + 1, Balance.YBOSS_SIN_MAX)
		_sin_left = Balance.YBOSS_SIN_TIME
		noted.emit("죄 %d" % _sins)


## 도살 기술. 죄가 다 쌓인 플레이어는 더 아프게 맞고 죄가 사라진다.
func _slay(shape: DangerShape, time: float, power: float, show: Callable) -> void:
	danger.warn_shape(self, shape, time * tempo, _land_slay.bind(power, show))


func _slay_circle(center: Vector2, radius: float, time: float, power: float, show: Callable) -> void:
	danger.warn_circle(self, center, radius, time * tempo, _land_slay.bind(power, show))


func _land_slay(fighters: Array[Fighter], power: float, show: Callable) -> void:
	var is_judged := _sins >= Balance.YBOSS_SIN_MAX and _player in fighters
	if is_judged:
		_sins = 0
		noted.emit("죄의 선고")
	_strike_down(fighters, power * (Balance.YBOSS_SIN_POWER if is_judged else 1.0), show, Callable())


## 흰 불꽃에 맞으면 불이 붙는다.
func _kindle(fighter: Fighter) -> void:
	if fighter == _player and _player.passive("undefined") <= 0.0 and not _player.werna.wards():
		_burn_left = Balance.YBOSS_BURN_TIME
		_burnt = _player


func _step_burn(delta: float) -> void:
	if _burn_left <= 0.0:
		return
	_burn_left -= delta
	_burn_wait -= delta
	if _burn_wait > 0.0:
		return
	_burn_wait = Balance.YBOSS_BURN_TICK
	var burnt := _burnt if is_instance_valid(_burnt) else _player
	_effects.play("yeh_pillar_w", burnt.position + YehyeonSkills.PILLAR_FOOT * 0.35, 0.0, 0.35)
	burnt.seep(Piece.dice(1, damage * Balance.YBOSS_BURN_POWER), self)


# --- 기술 ---

## 때가 되면 심판자는 심판의 시간을, 도살자는 도살의 시간을 쓴다. 시련의 불의 심판자는 심판의 시간도 쓴다.
func _use_gimmick() -> bool:
	if _judge_wait <= 0.0 and (stage == Stage.JUDGE or trial and stage == Stage.ADVENT):
		_judge_time()
		return true
	if _hunt_wait <= 0.0 and stage == Stage.SLAY:
		_slay_time()
		return true
	return false


## 상급검술연마: 앞을 넓게 가르고, 이어서 길게 찌른다.
func _sword() -> void:
	noted.emit("상급검술연마")
	_slash(Balance.YBOSS_SWORD_TIME)
	_after(Balance.YBOSS_SWORD_GAP, _stab.bind(Balance.YBOSS_SWORD_TIME))


func _slash(time: float) -> void:
	_act("cut", time)
	var from := position
	var way := _aim()
	_warn(DangerShape.arc(from, way, Balance.YBOSS_SWORD.x, deg_to_rad(Balance.YBOSS_SWORD.y)), time, Balance.YBOSS_SWORD_POWER, func():
		_effects.play("yeh_sword", from + CHEST * 0.5, way.angle(), Balance.YBOSS_SWORD.x / SWORD_DRAWN, false, way.x < 0.0))


func _stab(time: float) -> void:
	_act("stab", time)
	var from := position
	var to := from + _aim() * Balance.YBOSS_STAB.x
	_warn(DangerShape.line(from, to, Balance.YBOSS_STAB.y), time, Balance.YBOSS_SWORD_POWER, func():
		_show_line("yeh_stab", from + CHEST * 0.5, to + CHEST * 0.5, STAB_DRAWN))


## 멸악의 불꽃: 앞을 흰 불꽃으로 덮는다. 맞으면 불이 붙는다.
func _flame() -> void:
	noted.emit("멸악의 불꽃")
	_act("flame", Balance.YBOSS_FLAME_TIME)
	var from := position
	var way := _aim()
	_judge(DangerShape.arc(from, way, Balance.YBOSS_FLAME.x, deg_to_rad(Balance.YBOSS_FLAME.y)), Balance.YBOSS_FLAME_TIME, Balance.YBOSS_FLAME_POWER, func():
		_effects.play("yeh_flame", from + CHEST * 0.5, way.angle(), Balance.YBOSS_FLAME.x / YehyeonSkills.FLAME_DRAWN, false, way.x < 0.0), _kindle)


## 멸악의 심판: 발밑에 빛의 검이 차례로 떨어진다.
func _verdict() -> void:
	noted.emit("멸악의 심판")
	_act("verdict", Balance.YBOSS_VERDICT_TIME)
	_drop_swords(3)


func _drop_swords(count: int) -> void:
	for i in count:
		_after(i * Balance.YBOSS_VERDICT_GAP, func():
			var at := _player.position
			_judge_circle(at, Balance.YBOSS_VERDICT_RADIUS, Balance.YBOSS_VERDICT_TIME, Balance.YBOSS_VERDICT_POWER, func(): _effects.play("yeh_blade", at + YehyeonSkills.BLADE_FOOT * 1.2, 0.0, 1.2)))


## 심판의 시간: 흰 원 말고는 무대 전체가 심판받는다.
func _judge_time() -> void:
	noted.emit("심판의 시간")
	_judge_wait = Balance.YBOSS_TIME_REST
	_act("time", Balance.YBOSS_TIME_TIME)
	_safe = _pick_safe(2 if stage == Stage.ADVENT else 3)
	_floor.queue_redraw()
	var rect := _area
	var outline: Array[PackedVector2Array] = [PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])]
	for at in _safe:
		outline.append(DangerShape._circle(at, Balance.YBOSS_TIME_RADIUS))
	var is_last := stage == Stage.ADVENT
	_judge(DangerShape.traced(outline, rect.get_center()), Balance.YBOSS_TIME_TIME, Balance.YBOSS_TIME_POWER, func():
		_safe.clear()
		_floor.queue_redraw()
		for i in 12:
			var at := Vector2(randf_range(rect.position.x + 20.0, rect.end.x - 20.0), randf_range(rect.position.y + 60.0, rect.end.y - 10.0))
			_effects.play("yeh_blade", at + YehyeonSkills.BLADE_FOOT))
	if is_last: # 겹치는 시간: 터진 직후 곧바로 멸이 이어진다.
		_after(Balance.YBOSS_TIME_TIME + 0.05, _myeol)


## 흰 원의 자리. 하나는 플레이어가 걸어서 닿을 만한 곳에 둔다.
func _pick_safe(count: int) -> Array[Vector2]:
	var room := _area.grow(-Balance.YBOSS_TIME_RADIUS - 6.0)
	var spots: Array[Vector2] = []
	for tries in 200:
		if spots.size() >= count:
			break
		var at := _player.position + Vector2.from_angle(randf() * TAU) * randf_range(60.0, 105.0) if spots.is_empty() else Vector2(randf_range(room.position.x, room.end.x), randf_range(room.position.y, room.end.y))
		at = at.clamp(room.position, room.end)
		if spots.all(func(spot): return spot.distance_to(at) > Balance.YBOSS_TIME_RADIUS * 2.0 + 16.0):
			spots.append(at)
	return spots


## 광기의 학살: 세 번 달려든다. 달려들 때마다 다시 겨눈다.
func _rampage() -> void:
	noted.emit("광기의 학살")
	for i in 3:
		_after(i * (Balance.YBOSS_RAMPAGE_TIME + 0.15), func():
			_act("rampage2" if i % 2 == 1 else "rampage", Balance.YBOSS_RAMPAGE_TIME)
			var from := position
			var to := _inside(from + _aim() * Balance.YBOSS_RAMPAGE.x)
			_slay(DangerShape.line(from, to, Balance.YBOSS_RAMPAGE.y), Balance.YBOSS_RAMPAGE_TIME, Balance.YBOSS_RAMPAGE_POWER, func():
				_dash(to, 900.0)
				for part in [0.25, 0.6, 0.95]:
					_effects.play("yeh_rampage", from.lerp(to, part) + CHEST * 0.5, from.angle_to_point(to), 0.8, false, part == 0.6)))


## 광기의 도살: 둘레를 크게 벤다.
func _butcher() -> void:
	noted.emit("광기의 도살")
	_act("butcher", Balance.YBOSS_BUTCHER_TIME)
	var at := position
	_slay_circle(at, Balance.YBOSS_BUTCHER_RADIUS, Balance.YBOSS_BUTCHER_TIME, Balance.YBOSS_BUTCHER_POWER, func():
		_effects.play("yeh_spin", at + CHEST * 0.5, 0.0, Balance.YBOSS_BUTCHER_RADIUS / YehyeonSkills.SPIN_DRAWN))


## 도살의 시간: 불길을 두르고 쫓아오며 상급검술연마를 이어 쓴다. 끝나면 지쳐서 멈춘다.
func _slay_time() -> void:
	noted.emit("도살의 시간")
	_hunt_wait = Balance.YBOSS_HUNT_REST
	_hunt_left = Balance.YBOSS_HUNT_TIME
	_hunt_strike = 0.8
	_busy = Balance.YBOSS_HUNT_TIME
	_effects.play_behind("yeh_rage", position + YehyeonSkills.RAGE_FOOT)


func _hunt(delta: float) -> void:
	_hunt_left -= delta
	_busy = maxf(_busy, 0.1)
	if _hunt_left <= 0.0:
		_tire()
		return
	if not _player.is_hidden() and position.distance_to(_player.position) > 30.0:
		position = _inside(position.move_toward(_player.position, Balance.YBOSS_HUNT_SPEED * pace() * delta))
	_hunt_strike -= delta
	if _hunt_strike <= 0.0 and _hunt_left > 0.7:
		_hunt_strike = Balance.YBOSS_HUNT_GAP * tempo
		_slash(0.5)
		_after(0.35, _stab.bind(0.5))


func _tire() -> void:
	_hunt_left = 0.0
	_tired_left = Balance.YBOSS_HUNT_TIRED
	_busy = Balance.YBOSS_HUNT_TIRED
	noted.emit("지침")


## 멸: 긴 띠를 베고 지나가고, 잠시 뒤 그 띠에서 불꽃이 솟는다.
func _myeol() -> void:
	noted.emit("멸(滅)")
	_act("myeol", Balance.YBOSS_MYEOL_TIME)
	var from := position
	var to := _inside(from + _aim() * Balance.YBOSS_MYEOL.x)
	_slay(DangerShape.line(from, to, Balance.YBOSS_MYEOL.y), Balance.YBOSS_MYEOL_TIME, Balance.YBOSS_MYEOL_POWER, func():
		_dash(to, 1100.0)
		_show_line("yeh_dash", from + CHEST * 0.5, to + CHEST * 0.5, YehyeonSkills.DASH_DRAWN, true)
		_judge(DangerShape.line(from, to, Balance.YBOSS_MYEOL.y), Balance.YBOSS_MYEOL_LATE, Balance.YBOSS_MYEOL_POWER, func(): show_fire(_effects, from, to), _kindle))


## 띠를 따라 두 색의 불기둥이 솟는다. 책갈피로 베낀 멸도 함께 쓴다.
static func show_fire(effects: Effects, from: Vector2, to: Vector2) -> void:
	var count := maxi(roundi(from.distance_to(to) / 26.0), 2)
	for i in count:
		effects.play("yeh_pillar" if i % 2 == 0 else "yeh_pillar_w", from.lerp(to, (i + 0.5) / count) + YehyeonSkills.PILLAR_FOOT, 0.0, 1.0)


## 살: 둘레를 크게 벤 뒤 발밑에 빛의 검이 두 번 떨어진다.
func _sal() -> void:
	noted.emit("살(殺)")
	_act("sal", Balance.YBOSS_SAL_TIME)
	var at := position
	_slay_circle(at, Balance.YBOSS_BUTCHER_RADIUS, Balance.YBOSS_SAL_TIME, Balance.YBOSS_SAL_POWER, func():
		_effects.play("yeh_spin2", at + CHEST * 0.5, 0.0, Balance.YBOSS_BUTCHER_RADIUS / YehyeonSkills.SPIN_DRAWN))
	_after(Balance.YBOSS_SAL_TIME, _drop_swords.bind(2))


# --- 정리와 그리기 ---

func _inside(at: Vector2) -> Vector2:
	return at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))


func _stop() -> void:
	super()
	_hunt_left = 0.0
	_tired_left = 0.0
	_safe.clear()
	_floor.queue_redraw()


func _leave() -> void:
	_burn_left = 0.0


func _draw_safe() -> void:
	for at in _safe:
		_floor.draw_circle(at, Balance.YBOSS_TIME_RADIUS, Color(SAFE, 0.22))
		for i in 80:
			_floor.draw_rect(Rect2((at + Vector2.from_angle(TAU * i / 80.0) * Balance.YBOSS_TIME_RADIUS).round() - Vector2.ONE, Vector2(2, 2)), SAFE)

class_name BossVector
extends PaleerPair
## 벡터: 붙어서 물로 베고, 물러나며 쏜다. 체력이 줄면 몹을 부르고 물결을 일으킨다.

signal called(spots: Array[Vector2]) ## 거짓 구원자의 몹을 부른다. Game이 followers를 채운다.

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_vector.png")
const WATER := Color("9cd0ff")
const SHOT := Color("e8eefc")
const WET := Color(0.72, 0.88, 1.3) ## 젖은 몹의 빛깔
## 그림에 그려진 크기
const BLADE_DRAWN := 86.0
const SPEAR_DRAWN := 170.0
const BUBBLE_DRAWN := 32.0
const SLASH_DRAWN := 33.0
const SHADE := Vector2(1.7, 1.8)
const SPEAR_SKIP := 66.0 ## 동작 그림에 이미 그려진 물줄기의 길이. 연출은 그 끝에서 이어진다.
const HAND := Vector2(0, -32) ## 물송곳을 쏘는 손의 높이

var followers: Array[Enemy] = [] ## 거짓 구원자로 부른 몹

var _total := 0.0 ## 둘의 최대 체력을 더한 값
var _has_called := false
var _call_left := 0.0
var _tides := 0 ## 지금까지 일으킨 겁화와 해일
var _flood_wait := Balance.VDPAIR_FLOOD_WAIT
var _hand_wait := 0.0
var _fakes: Array[TrickVector] = []
var _trick_left := 0.0 ## 거짓 속삭임 동안에는 진짜의 그림자가 또렷하게 커진다.
var _drips := Node2D.new() ## 플레이어를 가둔 물방울과, 젖은 플레이어에게서 떨어지는 물


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = Balance.VBOSS_KEEP
	_skills = [_blade, _spear, _shot, _prison, _ripper]
	_wide = ["_spear", "_ripper", "_whisper"]
	_set_motion(MOVES, BossMotion.ROWS.vector)
	_drips.top_level = true
	_drips.z_index = 2
	_drips.draw.connect(_draw_drips)
	add_child(_drips)


func _trial_skills() -> Array[Callable]:
	return [_whisper]


func status() -> String:
	return "거짓 구원자 %d" % ceili(_call_left) if _call_left > 0.0 else ""


func reduce(amount: float) -> float:
	return super(amount) * (Balance.VBOSS_ALONE_HURT if left_alone else 1.0)


## 둘을 더한 체력의 비율
func total_ratio() -> float:
	var other := mate()
	return (maxf(hp, 0.0) + (maxf(other.hp, 0.0) if other else 0.0)) / _total


func step(delta: float, alone: bool) -> void:
	if _total <= 0.0:
		_meet()
	super(delta, alone)
	_drips.queue_redraw()
	_step_call(delta)
	_hand_wait -= delta
	_trick_left = maxf(_trick_left - delta, 0.0)
	get_child(0).scale = SHADE if _trick_left > 0.0 else Vector2.ONE
	if trial and mate():
		_flood_wait -= delta
	if _scene:
		_scene.step(delta)


func _meet() -> void:
	var other := mate() as BossDabi
	_total = max_hp + (other.max_hp if other else 0.0)
	if other:
		_scene = PaleerJoint.new(self, other, _player, _effects, _area)
		other._scene = _scene
		_effects.add_child(_scene)


# --- 기술 ---

func _soak(fighter: Fighter) -> void:
	if fighter == _player:
		_player.drench(Balance.VBOSS_WET)


## 꺼지지 않는 불: 벡터의 물이 지나간 자리의 불길은 꺼진다.
func _wash(is_wet: Callable) -> void:
	var other := mate() as BossDabi
	if trial and other:
		other.fire.douse(is_wet)


## 물의 칼날: 다가와서 넓게 휘두른다.
func _blade() -> void:
	noted.emit("물의 칼날")
	var way := _aim()
	var at := _inside(_player.position - way * Balance.VBOSS_BLADE_NEAR, 20.0)
	_dash(at, 620.0)
	_act("blade", Balance.VBOSS_BLADE_TIME)
	way = at.direction_to(_player.position) if at != _player.position else way
	var shape := DangerShape.arc(at, way, Balance.VBOSS_BLADE.x, deg_to_rad(Balance.VBOSS_BLADE.y))
	_warn(shape, Balance.VBOSS_BLADE_TIME, Balance.VBOSS_BLADE_POWER, func():
		_show_blade(at, way, Balance.VBOSS_BLADE.x)
		_wash(shape.has), _soak)


func _show_blade(at: Vector2, way: Vector2, reach: float) -> void:
	_effects.play("paleer_blade", at + CHEST * 0.5, way.angle(), reach / BLADE_DRAWN, false, way.x < 0.0)


## 물송곳: 부채꼴로 놓인 세 줄기가 한꺼번에 뻗는다.
func _spear() -> void:
	noted.emit("물송곳")
	_act("spear", Balance.VBOSS_SPEAR_TIME)
	var from := position
	var way := _aim()
	for i in 3:
		var ray := way.rotated((i - 1) * Balance.VBOSS_SPEAR_TURN)
		var shape := DangerShape.line(from, from + ray * Balance.VBOSS_SPEAR.x, Balance.VBOSS_SPEAR.y)
		_warn(shape, Balance.VBOSS_SPEAR_TIME, Balance.VBOSS_SPEAR_POWER, func():
			_show_line("paleer_spear", from + ray * SPEAR_SKIP + (HAND if i == 1 else CHEST), from + ray * Balance.VBOSS_SPEAR.x + CHEST * 0.5, SPEAR_DRAWN, true)
			_wash(shape.has))


## 사격: 물러나며 두 발. 둘째 발은 움직이는 쪽을 앞서 노린다.
func _shot() -> void:
	noted.emit("사격")
	_dash(position - _aim() * Balance.VBOSS_SHOT_BACK, 260.0)
	_act("shot", Balance.VBOSS_SHOT_TIME)
	_fire(0.0)
	_after(Balance.VBOSS_SHOT_GAP, _fire.bind(Balance.VBOSS_SHOT_LEAD))


func _fire(lead: float) -> void:
	var from := _dash_to if _dash_speed > 0.0 else position
	var to := _player.position + _player.facing * lead
	var way := from.direction_to(to) if from != to else _aim()
	_warn(DangerShape.line(from, from + way * Balance.VBOSS_SHOT.x, Balance.VBOSS_SHOT.y), Balance.VBOSS_SHOT_TIME, Balance.VBOSS_SHOT_POWER, func():
		_motion.strike("shot")
		_effects.line(from + CHEST + way * 24.0, way, Balance.VBOSS_SHOT.x - 24.0, SHOT))


## 물의 감옥: 맞으면 물방울에 갇힌다.
func _prison() -> void:
	noted.emit("물의 감옥")
	_act("prison", Balance.VBOSS_PRISON_TIME)
	var at := _player.position
	_warn_circle(at, Balance.VBOSS_PRISON_RADIUS, Balance.VBOSS_PRISON_TIME, Balance.VBOSS_PRISON_POWER, func():
		_effects.play("paleer_bubble", at + Vector2(0, -8), 0.0, Balance.VBOSS_PRISON_RADIUS / BUBBLE_DRAWN)
		_wash(func(spot: Vector2): return spot.distance_to(at) <= Balance.VBOSS_PRISON_RADIUS), func(fighter: Fighter):
		if fighter == _player:
			_player.trap(Balance.VBOSS_PRISON_HOLD))


## 잭 더 리퍼: 차례로 뜨는 원을 따라 옮겨 다니며 벤다.
func _ripper() -> void:
	noted.emit("잭 더 리퍼")
	_act("ripper", Balance.VBOSS_RIPPER_TIME)
	var center := _inside(_player.position, 30.0)
	var turn := randf() * TAU
	var spin: float = [-1.0, 1.0].pick_random()
	for i in Balance.VBOSS_RIPPER:
		var at := center + (Vector2.ZERO if i == 0 else Vector2.from_angle(turn + spin * TAU * (i - 1) / (Balance.VBOSS_RIPPER - 1)) * Balance.VBOSS_RIPPER_FAR)
		_after(i * Balance.VBOSS_RIPPER_GAP, _cut_at.bind(at, i, Balance.VBOSS_RIPPER_RADIUS, Balance.VBOSS_RIPPER_TIME, Balance.VBOSS_RIPPER_POWER))


func _cut_at(at: Vector2, turn: int, radius: float, time: float, ratio: float) -> void:
	_warn_circle(at, radius, time, ratio, func():
		var way := position.direction_to(at) if position != at else Vector2.RIGHT
		_sprite.flip_h = way.x < 0.0
		_dash(at - way * 16.0, 1100.0)
		_motion.strike("ripper2" if turn % 2 else "ripper")
		_effects.play("paleer_slash", at + Vector2(0, -8), way.angle(), radius / SLASH_DRAWN, false, turn % 2 == 1)
		_wash(func(spot: Vector2): return spot.distance_to(at) <= radius))


# --- 체력에 따라 ---

func _use_gimmick() -> bool:
	var other := mate() as BossDabi
	if not _has_called and total_ratio() < Balance.VBOSS_CALL_LINE:
		_has_called = true
		_call()
		return true
	if other and other.is_free():
		var lines := Balance.VDPAIR_TIDE_LINES_TRIAL if trial else Balance.VDPAIR_TIDE_LINES
		if _tides < lines.size() and total_ratio() < lines[_tides]:
			_tides += 1
			other.give_up()
			_scene.tide(2 if trial else 1)
			return true
		if trial and _flood_wait <= 0.0:
			_flood_wait = Balance.VDPAIR_FLOOD_WAIT
			other.give_up()
			_scene.flood()
			return true
	if trial and _hand_wait <= 0.0 and _player.hp <= _player.stats.max_hp() * Balance.VBOSS_HAND_LINE:
		_hand_wait = Balance.VBOSS_HAND_WAIT
		_redeem()
		return true
	return false


## 거짓 구원자: 젖은 몹을 부르고, 시간이 지나면 살아 있는 몹마다 더 아프게 때린다.
func _call() -> void:
	noted.emit("거짓 구원자")
	_motion.strike("summon")
	var spots: Array[Vector2] = []
	var turn := randf() * TAU
	for i in Balance.VBOSS_CALL_MOBS:
		spots.append(_inside(_player.position + Vector2.from_angle(turn + TAU * i / Balance.VBOSS_CALL_MOBS) * 96.0, 24.0))
		_effects.play("paleer_splash", spots[i])
	called.emit(spots)
	_call_left = Balance.VBOSS_CALL_TIME
	_busy = maxf(_busy, 0.6)


func follow(mob: Enemy) -> void:
	mob.is_spawn = true
	mob._sprite.self_modulate = WET
	followers.append(mob)


func _step_call(delta: float) -> void:
	if _call_left <= 0.0:
		return
	_call_left -= delta
	if _call_left > 0.0:
		return
	var count := followers.filter(func(mob): return is_instance_valid(mob) and mob.hp > 0.0).size()
	if count > 0:
		damage *= 1.0 + Balance.VBOSS_CALL_POWER * count
		noted.emit("벡터의 피해 +%d%%" % roundi(Balance.VBOSS_CALL_POWER * count * 100.0))


func on_left_alone() -> void:
	super()
	damage *= Balance.VBOSS_ALONE_POWER
	skill_interval *= Balance.VBOSS_ALONE_INTERVAL
	noted.emit("구원을 향한 집념")


# --- 둘이 함께 ---

func has_joint() -> bool:
	var other := mate() as BossDabi
	return _scene != null and other != null and other.is_free()


func joint(_mate: OfficeBoss) -> float:
	return _scene.start()


# --- 구원의 시련 ---

## 구원의 손길: 체력이 적은 상대의 앞길을 빠르게 네 번 벤다. 온 길로 되돌아가면 피한다.
func _redeem() -> void:
	noted.emit("구원의 손길")
	_act("ripper", Balance.VBOSS_HAND_TIME)
	var way := _player.facing # 시작할 때 가던 쪽만 막는다.
	for i in Balance.VBOSS_HANDS:
		_after(i * Balance.VBOSS_HAND_GAP, func():
			var at := _player.position + way * Balance.VBOSS_HAND_LEAD * (0.4 if i == 0 else 1.0)
			_cut_at(at, i, Balance.VBOSS_HAND_RADIUS, Balance.VBOSS_HAND_TIME, Balance.VBOSS_HAND_POWER))


## 거짓 속삭임: 가짜 셋과 함께 둘러싸고 물의 칼날을 휘두른다. 진짜만 그림자가 있고, 진짜의 등 뒤만 비어 있다.
func _whisper() -> void:
	noted.emit("거짓 속삭임")
	var center := _inside(_player.position, Balance.VBOSS_TRICK_FAR + 20.0)
	var turn := randi() % 4 * PI / 2.0 + PI / 4.0
	_dash_speed = 0.0
	_trick_left = Balance.VBOSS_TRICK_TIME * tempo
	for i in 4:
		var way := Vector2.from_angle(turn + i * PI / 2.0)
		var at := center - way * Balance.VBOSS_TRICK_FAR
		_effects.play("paleer_splash", at)
		var shape := DangerShape.arc(at, way, Balance.VBOSS_TRICK.x, deg_to_rad(Balance.VBOSS_TRICK.y))
		if i == 0:
			position = at
			_was = at # 순간이동이라 잔상을 남기지 않는다.
			_sprite.flip_h = way.x < 0.0
			_act("blade", Balance.VBOSS_TRICK_TIME)
			_warn(shape, Balance.VBOSS_TRICK_TIME, Balance.VBOSS_BLADE_POWER, func():
				_show_blade(at, way, Balance.VBOSS_BLADE.x)
				_wash(shape.has), _soak)
			continue
		var fake := TrickVector.new(way, Balance.VBOSS_TRICK_TIME * tempo)
		fake.position = at
		get_parent().add_child(fake)
		_fakes.append(fake)
		danger.warn_shape(self, shape, Balance.VBOSS_TRICK_TIME * tempo, func(_fighters: Array[Fighter]):
			fake.swing())


# --- 정리와 그리기 ---

func _stop() -> void:
	super()
	for fake in _fakes:
		if is_instance_valid(fake):
			fake.vanish()
	_fakes.clear()
	_trick_left = 0.0


func _leave() -> void:
	super()
	for mob in followers:
		if is_instance_valid(mob):
			mob.gone = true
	followers.clear()


func _draw_drips() -> void:
	if _player == null:
		return
	var at := _player.position.round()
	if _player.boss_wet_left > 0.0:
		for i in 4:
			var fall := fmod(_time * 1.6 + i * 0.27, 1.0)
			_drips.draw_rect(Rect2(at + Vector2(-7 + i * 4, roundf(-22.0 + fall * 20.0)), Vector2(1, 2)), Color(WATER, 0.9))
	if _player.boss_trapped_left > 0.0 and _player.boss_trapped_left < Balance.VBOSS_PRISON_HOLD - 0.35: # 그 전에는 터지는 연출이 감싸고 있다.
		var middle := at + Vector2(0, -11)
		for i in 48:
			var spot := middle + Vector2.from_angle(TAU * i / 48.0) * Vector2(19, 21) * (1.0 + 0.05 * sin(_time * 9.0 + i * 0.5))
			_drips.draw_rect(Rect2(spot.round(), Vector2(2, 2)), Color("3f7cf0") if i % 6 else Color.WHITE)
		_drips.draw_circle(middle, 18.0, Color("3f7cf0", 0.22))
		_drips.draw_rect(Rect2(middle + Vector2(-10, -13), Vector2(5, 2)), Color.WHITE)
		_drips.draw_rect(Rect2(middle + Vector2(-12, -10), Vector2(2, 4)), Color.WHITE)

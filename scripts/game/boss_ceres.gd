class_name BossCeres
extends WernaPair
## 세레스: 멀리서 총과 폭탄을 쏜다. 여섯 발을 쓰면 멈춰 서서 재장전하고, 그때 더 아프게 맞는다.

const MOVES := preload("res://assets/sprites/move_ceres.png")
const SILVER := Color("dfe8f6")
const HOLY := Color("ffe28a")
const COSTS := {"_bang": 1, "_pops": 2, "_fireworks": 2, "_rapid": 5} ## 기술마다 쓰는 탄
const POP_DRAWN := 45.0 ## 그림에 그려진 크기
const WORK_DRAWN := 64.0
const BEAM_DRAWN := 300.0

var ammo := Balance.GUN_AMMO
var reloads := 0
var is_holy := false ## 다음 발이 신성탄이다.
var is_down := false ## 시련: 쓰러져서 베르나의 치료를 받는다.

var _reload := 0.0
var _has_fallen := false
var _loss_wait := Balance.GUN_ALONE_TIME
var _lights := Node2D.new() ## 플레이어의 머리 위에 보여줄 광휘


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = Balance.GUN_KEEP
	_skills = [_bang, _pops, _fireworks, _rapid]
	_wide = ["_fireworks", "_rapid"]
	_set_motion(MOVES, ["bang", "pop", "works", "rapid", "rapid2", "holy", "reload", "pull"])
	_lights.top_level = true
	_lights.z_index = 2
	_lights.draw.connect(_draw_lights)
	add_child(_lights)


func status() -> String:
	return "" if is_down else "재장전" if _reload > 0.0 else "%d/%d" % [ammo, Balance.GUN_AMMO]


func reduce(amount: float) -> float:
	return super(amount) * (Balance.GUN_RELOAD_HURT if _reload > 0.0 else 1.0)


func step(delta: float, alone: bool) -> void:
	_lights.queue_redraw()
	if is_down:
		_tick(delta)
		_show_motion(false)
		_sprite.frame = Pose.STAGGER
		_sprite.modulate *= Color(0.6, 0.6, 0.7)
		_over.queue_redraw()
		return
	super(delta, alone)
	if not is_able():
		return
	_step_reload(delta)
	if left_alone:
		_loss_wait -= delta
		if _loss_wait <= 0.0: # 이것으로는 쓰러지지 않는다.
			_loss_wait += Balance.GUN_ALONE_TIME
			hp = maxf(hp - max_hp * Balance.GUN_ALONE_LOSS, minf(hp, 1.0))


# --- 탄환 ---

func _can_use(skill: String) -> bool:
	return COSTS[skill] <= ammo


## 신성탄은 장전되어 있으면 가장 먼저 쏜다.
func _use_skill() -> void:
	if not is_holy or ammo <= 0:
		super()
		return
	var mate := partner()
	if mate and mate._is_wide and mate.is_casting():
		_wait = 0.3
		return
	is_holy = false
	_is_wide = true
	_holy_shot()


## 마지막 탄까지 떨어진 뒤에 재장전한다.
func _step_reload(delta: float) -> void:
	if _reload <= 0.0:
		if ammo > 0 or is_casting():
			return
		_reload = Balance.GUN_RELOAD
		noted.emit("재장전")
		_motion.wind("reload", Balance.GUN_RELOAD)
	_reload -= delta
	_busy = 0.1
	if _reload > 0.0:
		return
	_reload = 0.0
	_motion.land()
	ammo = Balance.GUN_AMMO
	reloads += 1
	is_holy = reloads % (Balance.GUN_HOLY_EVERY_TRIAL if trial else Balance.GUN_HOLY_EVERY) == 0


## 총구의 불꽃과 총알이 지나간 자리
func trace(to: Vector2, is_gold := false) -> void:
	var from := position + CHEST
	var way := from.direction_to(to)
	_effects.play("bang_holy" if is_gold else "bang", from + way * 14.0, way.angle())
	_effects.line(from, way, from.distance_to(to), HOLY if is_gold else SILVER)


## 총에 맞으면 광휘가 쌓인다.
func shine(fighter: Fighter) -> void:
	if fighter == _player:
		_player.add_radiance()


## move는 쏘는 순간의 동작
func _shoot(way: Vector2, time: float, ratio: float, move := "bang") -> void:
	var from := position
	var to := from + way * Balance.GUN_BANG.x
	_warn(DangerShape.line(from, to, Balance.GUN_BANG.y), time, ratio, func():
		_motion.strike(move)
		trace(to + CHEST), shine)


# --- 기술 ---

## 탕!: 멀리서 한 발
func _bang() -> void:
	noted.emit("탕!")
	ammo -= COSTS._bang
	_act("bang", Balance.GUN_BANG_TIME)
	_shoot(_aim(), Balance.GUN_BANG_TIME, Balance.GUN_BANG_POWER)


## 펑!펑!: 내 자리와 움직이는 쪽에 차례로 터진다.
func _pops() -> void:
	noted.emit("펑!펑!")
	ammo -= COSTS._pops
	_act("pop", Balance.GUN_POP_TIME)
	for i in 2:
		_blast("pop_bang", _inside(_player.position + _player.facing * Balance.GUN_POP_AHEAD * i, 8.0), Balance.GUN_POP_RADIUS, POP_DRAWN, Balance.GUN_POP_TIME + i * Balance.GUN_POP_GAP, Balance.GUN_POP_POWER)


## 불꽃놀이!: 큰 원 다섯이 바깥에서 안쪽으로 차례로 터진다.
func _fireworks() -> void:
	noted.emit("불꽃놀이!")
	ammo -= COSTS._fireworks
	_act("works", Balance.GUN_WORK_TIME)
	var center := _inside(_player.position, 40.0)
	var turn := randf() * TAU
	for i in 5:
		var at := center + (Vector2.ZERO if i == 4 else Vector2.from_angle(turn + TAU * i / 4.0) * Balance.GUN_WORK_FAR)
		_blast("firework", at, Balance.GUN_WORK_RADIUS, WORK_DRAWN, Balance.GUN_WORK_TIME + i * Balance.GUN_WORK_GAP, Balance.GUN_WORK_POWER)


func _blast(sheet: String, at: Vector2, radius: float, drawn: float, time: float, ratio: float) -> void:
	_warn_circle(at, radius, time, ratio, func():
		_effects.play(sheet, at, 0.0, radius / drawn)
		shaken.emit(3.0))


## 탕!탕!탕!탕!탕!...+: 부채꼴로 놓인 띠를 한쪽 끝부터 쏜다.
func _rapid() -> void:
	noted.emit("탕!탕!탕!탕!탕!...+")
	ammo -= COSTS._rapid
	_act("rapid", Balance.GUN_RAPID_TIME)
	var way := _aim()
	var side: float = [-1.0, 1.0].pick_random()
	for i in Balance.GUN_RAPID:
		var turn := deg_to_rad(Balance.GUN_RAPID_TURN) * (i - (Balance.GUN_RAPID - 1) / 2.0) * side
		_shoot(way.rotated(turn), Balance.GUN_RAPID_TIME + i * Balance.GUN_RAPID_GAP, Balance.GUN_RAPID_POWER, "rapid2" if i % 2 else "rapid")


## 신성탄: 화면을 가르는 굵은 빛
func _holy_shot() -> void:
	noted.emit("신성탄")
	_act("holy", Balance.GUN_HOLY_TIME)
	ammo -= 1
	var ends := _across(_player.position, _aim())
	_warn(DangerShape.line(ends[0], ends[1], Balance.GUN_HOLY_HALF), Balance.GUN_HOLY_TIME, Balance.GUN_HOLY_POWER, func():
		# 빛줄기가 띠보다 굵어지지 않게 길이만큼 이어 놓는다.
		var count := maxi(roundi(ends[0].distance_to(ends[1]) / BEAM_DRAWN), 1)
		for i in count:
			_show_line("holy_beam", ends[0].lerp(ends[1], i / float(count)), ends[0].lerp(ends[1], (i + 1.0) / count), BEAM_DRAWN, true)
		trace(position + CHEST + _aim() * 40.0, true)
		shaken.emit(6.0), shine)


func _inside(at: Vector2, margin: float) -> Vector2:
	var inner := _area.grow(-margin)
	return at.clamp(inner.position, inner.end)


# --- 쓰러짐과 부활 ---

func is_able() -> bool:
	return super() and not is_down


## 쓰러져 있는 동안에는 맞지 않는다.
func body() -> Array[Vector2]:
	return [] if is_down else super()


func lose(amount: float) -> bool:
	if is_down:
		return false
	if not super(amount):
		return false
	var mate := partner() as BossWerna
	if not trial or _has_fallen or mate == null or mate.hp <= 0.0:
		return true
	_has_fallen = true
	is_down = true
	hp = 0.0
	_stagger = 0.0
	_stun = 0.0
	_stop()
	mate.start_care()
	return false


## 치료가 끝나 다시 일어난다.
func rise() -> void:
	is_down = false
	hp = max_hp * Balance.PAIR_CARE_HP
	_wait = 1.0


## 치료가 끊겨 완전히 쓰러진다.
func give_in() -> void:
	fallen.emit(false)


func on_left_alone() -> void:
	super()
	if is_down:
		give_in()
		return
	damage *= Balance.GUN_ALONE_POWER
	noted.emit("선택의 결과")


func _draw_lights() -> void:
	if _player == null or _player.radiance <= 0:
		return
	var size := Effects.RADIANT.get_size()
	var at := _player.position + Vector2(-size.x * _player.radiance / 2.0, -52)
	for i in _player.radiance:
		_lights.draw_texture(Effects.RADIANT, (at + Vector2(size.x * i, 0)).round())

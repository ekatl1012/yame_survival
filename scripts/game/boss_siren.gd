class_name BossSiren
extends OfficeBoss
## 세이렌::유키노: 물막으로 공격을 흘려낸 뒤 베고, 흑조와 노래로 옭아맨다. 맞을 때마다 내게 [절망]이 쌓인다.
## 체력이 절반 아래로 내려가면 신성 <절망>이 되어 주고받는 피해가 함께 커지고, 끌어당기기와 레퀴엠, 해협이 더해진다.

signal shaken(power: float)

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_siren_yukino.png")
const SWAN := preload("res://assets/effects/srn_swan.png")
const VEIL := preload("res://assets/effects/srn_veil.png")
const FRAMES := 8 ## 흑조와 물막의 장면 수
## 그림에 그려진 크기
const CUT_DRAWN := 50.0
const TIDE_DRAWN := Vector2(120, 48) ## 나아가는 길이와 폭의 절반
const SONG_DRAWN := 100.0
const TELEPORT_DRAWN := 56.0
const SPEAR_DRAWN := 150.0
const RISE_DRAWN := 100.0
const SPIKE_FOOT := Vector2(0, -44) ## 솟는 창날의 밑동에서 그림 가운데까지
const WATER := Color("6fc4ee")
const FOAM := Color("e4f8ff")

var _veil := 0.0 ## 물막으로 공격을 흘려내는 동안
var _swans: Array[Dictionary] = [] ## 쫓아오는 흑조 {at, left, is_left, hand}
var _lanes: Array[Rect2] = [] ## 절망의 해협: 안전한 물길. 예고하는 동안에만 있다.
var _is_drowning := false ## 해협이 덮치는 순간
var _has_deepened := false ## 신성 <절망>의 기술이 더해졌는지
var _has_risen := false ## 회귀를 이미 썼는지
var _rise_left := 0.0 ## 되감기가 끝날 때까지
var _water := Sprite2D.new()
var _floor := Node2D.new() ## 바닥의 물길
var _sky := Node2D.new() ## 흑조


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 70.0
	if trial:
		second_line = Balance.SBOSS_TRIAL_LINE
	_skills = [_sword, _release, _sing, _spears]
	_set_motion(MOVES, BossMotion.ROWS.siren_yukino)
	_water.texture = VEIL
	_water.hframes = FRAMES
	_water.position = Vector2(0, -18)
	_water.visible = false
	add_child(_water)
	_floor.top_level = true
	_floor.z_index = Effects.BEHIND
	_floor.draw.connect(_draw_lanes)
	add_child(_floor)
	_sky.top_level = true
	_sky.z_index = 1
	_sky.draw.connect(_draw_swans)
	add_child(_sky)


func status() -> String:
	return "회귀" if is_rising() else "물막" if _veil > 0.0 else "신성 <절망>" if second else ""


func step(delta: float, alone: bool) -> void:
	_floor.queue_redraw()
	_sky.queue_redraw()
	if is_rising():
		_step_rise(delta)
		return
	_veil = maxf(_veil - delta, 0.0)
	super(delta, alone)
	_water.visible = _veil > 0.0
	_water.frame = int(_time * 14.0) % FRAMES
	_step_swans(delta)


# --- 주고받는 피해 ---

func dodges() -> bool:
	return _veil > 0.0 and is_able()


func reduce(amount: float) -> float:
	return super(amount) * (1.0 + Balance.SBOSS_DEEP_TAKEN if second else 1.0)


func _against(fighter: Fighter) -> float:
	var ratio := 1.0 + Balance.SBOSS_DEEP_POWER if second else 1.0
	if _is_drowning and fighter is Player and fighter.siren.despair >= Balance.SBOSS_STRAIT_DROWN.x:
		ratio *= 1.0 + Balance.SBOSS_STRAIT_DROWN.y
	return ratio


## 유키노의 공격에 맞으면 [절망]이 쌓인다.
func _sadden(fighter: Fighter, count := 1) -> void:
	if fighter is Player:
		fighter.siren.add_despair(count)


# --- 가라앉은 검사 ---

## 마검식: 물막을 두르고, 이어서 앞을 베고, 넓은 파도를 보낸다.
func _sword() -> void:
	noted.emit("마검식")
	_veil = Balance.SBOSS_VEIL_TIME * tempo
	_act("flow", Balance.SBOSS_VEIL_TIME)
	_after(Balance.SBOSS_VEIL_TIME, _sword_cut)
	_after(Balance.SBOSS_VEIL_TIME + Balance.SBOSS_CUT_TIME + 0.1, _sword_tide)


func _sword_cut() -> void:
	var way := _aim()
	var from := _inside(position + way * clampf(position.distance_to(_player.position) - 34.0, 0.0, Balance.SBOSS_CUT_STEP))
	_face(way)
	_act("cut", Balance.SBOSS_CUT_TIME)
	_dash(from, 300.0)
	_warn(DangerShape.arc(from, way, Balance.SBOSS_CUT.x, deg_to_rad(Balance.SBOSS_CUT.y)), Balance.SBOSS_CUT_TIME, Balance.SBOSS_CUT_POWER, func():
		_effects.play("srn_cut", from + CHEST * 0.5, way.angle(), Balance.SBOSS_CUT.x / CUT_DRAWN, false, way.x < 0.0), _sadden)


func _sword_tide() -> void:
	var way := _aim()
	var from := position
	var to := from + way * Balance.SBOSS_TIDE.x
	_face(way)
	_act("tide", Balance.SBOSS_TIDE_TIME)
	_warn(DangerShape.line(from, to, Balance.SBOSS_TIDE.y), Balance.SBOSS_TIDE_TIME, Balance.SBOSS_TIDE_POWER, func():
		show_tide(_effects, from, way, Balance.SBOSS_TIDE)
		shaken.emit(4.0), _sadden)


## 띠의 폭에 맞춘 파도 머리가 from에서 띠의 끝까지 달려간다.
static func show_tide(effects: Effects, from: Vector2, way: Vector2, size: Vector2) -> void:
	var ratio := size.y / TIDE_DRAWN.y
	var head := TIDE_DRAWN.x * ratio
	effects.fly("srn_tide", from + CHEST * 0.4 + way * head / 2.0, way, maxf(size.x - head, 0.0), Balance.SBOSS_TIDE_RUN, Color.WHITE, ratio)


## 흑조: 둘레에 세 마리를 풀어 천천히 쫓게 한다.
func _release() -> void:
	noted.emit("흑조")
	_act("swan", Balance.SBOSS_SWAN_TIME)
	_after(Balance.SBOSS_SWAN_TIME, func():
		_motion.land()
		_free_swans())


func _free_swans() -> void:
	var turn := randf() * TAU
	for i in Balance.SBOSS_SWANS:
		var at := _inside(position + Vector2.from_angle(turn + TAU * i / Balance.SBOSS_SWANS) * Balance.SBOSS_SWAN_AROUND)
		_effects.play("srn_feather", at + Vector2(0, -8))
		var hand := danger.add_moving_circle(at, Balance.SBOSS_SWAN_RADIUS)
		hand.warned = false
		_swans.append({"at": at, "left": Balance.SBOSS_SWAN_LAST, "is_left": false, "hand": hand})


## 닿으면 다치지는 않지만, 한동안 주는 피해가 줄어든다.
func _step_swans(delta: float) -> void:
	if stagger_left() > 0.0:
		_drop_swans()
	for swan in _swans.duplicate():
		swan.left -= delta
		var goal: Player = null
		for person in _player.people():
			if not person.dead and not person.is_hidden() and (goal == null or person.position.distance_to(swan.at) < goal.position.distance_to(swan.at)):
				goal = person
		if goal:
			var way: Vector2 = swan.at.direction_to(goal.position)
			for other in _swans: # 한데 뭉치지 않게 서로 비켜 난다.
				if not is_same(other, swan) and other.at.distance_to(swan.at) < Balance.SBOSS_SWAN_RADIUS * 2.0:
					way += other.at.direction_to(swan.at)
			swan.at += way.limit_length() * Balance.SBOSS_SWAN_SPEED * delta
			swan.hand.center = swan.at
			swan.is_left = goal.position.x < swan.at.x
		if goal and not goal.is_leaping() and goal.position.distance_to(swan.at) <= Balance.SBOSS_SWAN_RADIUS:
			goal.siren.weaken(Balance.SBOSS_SWAN_WEAK)
			_sadden(goal)
			_drop_swan(swan)
		elif swan.left <= 0.0:
			_drop_swan(swan)


func _drop_swan(swan: Dictionary) -> void:
	_effects.play("srn_feather", swan.at + Vector2(0, -8), 0.0, 0.8)
	danger.remove_moving(swan.hand)
	_swans.erase(swan)


func _drop_swans() -> void:
	for swan in _swans.duplicate():
		_drop_swan(swan)


## 잠의 노래: 둘레를 넓게 덮는다. 피해는 작고 느려진다.
func _sing() -> void:
	noted.emit("잠의 노래")
	var at := position
	_act("song", Balance.SBOSS_SONG_TIME)
	_warn_circle(at, Balance.SBOSS_SONG_RADIUS, Balance.SBOSS_SONG_TIME, Balance.SBOSS_SONG_POWER, func():
		_effects.play_behind("srn_song", at, Balance.SBOSS_SONG_RADIUS / SONG_DRAWN), func(fighter: Fighter):
		_sadden(fighter)
		if fighter is Player:
			fighter.siren.lull(Balance.SBOSS_SONG_SLOW))


## 청정투척창: 은빛 창 세 자루를 차례로 던진다. 던질 때마다 다시 겨눈다.
func _spears() -> void:
	noted.emit("청정투척창")
	for i in Balance.SBOSS_SPEARS:
		_after(i * Balance.SBOSS_SPEAR_GAP, _throw.bind(i))


func _throw(turn: int) -> void:
	var from := position
	var way := _aim()
	var to: Vector2 = _across(from, way)[1]
	var move := "spear2" if turn % 2 == 1 else "spear"
	_face(way)
	if turn == 0:
		_act(move, Balance.SBOSS_SPEAR_TIME)
	_warn(DangerShape.line(from, to, Balance.SBOSS_SPEAR_HALF), Balance.SBOSS_SPEAR_TIME, Balance.SBOSS_SPEAR_POWER, func():
		_motion.strike(move)
		_face(way)
		show_spear(_effects, from, to)
		shaken.emit(3.0), _sadden)


static func show_spear(effects: Effects, from: Vector2, to: Vector2) -> void:
	var way := from.direction_to(to)
	effects.fly("srn_spear", from + CHEST * 0.5 + way * SPEAR_DRAWN / 2.0, way, maxf(from.distance_to(to) - SPEAR_DRAWN, 0.0), Balance.SBOSS_SPEAR_RUN)


# --- 신성 <절망> ---

## 흐트러짐에서 일어나며 절망을 드러낸다.
func _on_second() -> void:
	noted.emit("신성 <절망>")
	_deepen()
	_effects.play_behind("srn_rise", position, 0.8)
	shaken.emit(5.0)


func _deepen() -> void:
	if not _has_deepened:
		_has_deepened = true
		_skills.append_array([_pull, _mourn, _strait] as Array[Callable])
		_last = -1


## Teleportation: 발밑의 원 안에 있으면 앞으로 끌려와 지금 체력의 일부를 잃는다.
func _pull() -> void:
	noted.emit("Teleportation")
	var at := _player.position
	_face(position.direction_to(at))
	_act("teleport", Balance.SBOSS_PULL_TIME)
	_warn_circle(at, Balance.SBOSS_PULL_RADIUS, Balance.SBOSS_PULL_TIME, Balance.SBOSS_PULL_POWER, func():
		_effects.play("srn_teleport", at, 0.0, Balance.SBOSS_PULL_RADIUS / TELEPORT_DRAWN), func(fighter: Fighter):
		_sadden(fighter)
		if fighter is Player:
			fighter.take_sure_damage(fighter.hp * Balance.SBOSS_PULL_LOSS)
			if not fighter.dead:
				fighter.position = _inside(position + position.direction_to(at) * Balance.SBOSS_PULL_FRONT)
				_effects.play("srn_teleport", fighter.position, 0.0, 0.5))


## 고통의 레퀴엠: 안쪽 원이 터진 뒤 바깥 고리가 터진다.
func _mourn() -> void:
	noted.emit("고통의 레퀴엠")
	var at := _inside(_player.position)
	_face(position.direction_to(at))
	_act("requiem", Balance.SBOSS_MOURN_TIME)
	requiem(at)


func requiem(at: Vector2) -> void:
	var size := Balance.SBOSS_MOURN
	var grieve := _sadden.bind(Balance.SBOSS_MOURN_DESPAIR)
	_warn_circle(at, size.x, Balance.SBOSS_MOURN_TIME, Balance.SBOSS_MOURN_POWER, func():
		show_requiem(_effects, at, size.x * 0.62, 6)
		_effects.play("srn_requiem", at)
		shaken.emit(3.0)
		_act("requiem", Balance.SBOSS_MOURN_NEXT)
		_warn(DangerShape.ring(at, size.x, size.y), Balance.SBOSS_MOURN_NEXT, Balance.SBOSS_MOURN_POWER, func():
			show_requiem(_effects, at, (size.x + size.y) / 2.0, 12)
			shaken.emit(4.0), grieve), grieve)


## 문양이 고리를 따라 떠오른다.
static func show_requiem(effects: Effects, at: Vector2, radius: float, count: int) -> void:
	for i in count:
		effects.play("srn_requiem", at + Vector2.from_angle(TAU * i / count) * radius)


## 절망의 해협: 안전한 물길만 빼고 무대 전체가 가라앉는다. 시련에서는 물길이 하나이고, 곧바로 흑조가 나온다.
func _strait() -> void:
	noted.emit("절망의 해협")
	_lanes = lanes_near(_area, _player.position.x, 1 if trial else 2)
	var shape := DangerShape.between(_area, _lanes) # 보이는 물길과 맞지 않는 자리가 같은 네모에서 나온다.
	_act("strait", Balance.SBOSS_STRAIT_TIME)
	danger.warn_shape(self, shape, Balance.SBOSS_STRAIT_TIME * tempo, func(fighters: Array[Fighter]):
		_is_drowning = true
		_strike_down(fighters, Balance.SBOSS_STRAIT_POWER, func():
			show_strait(_effects, _area, shape)
			_lanes.clear()
			shaken.emit(8.0), _drown)
		_is_drowning = false
		if trial:
			_free_swans())


func _drown(fighter: Fighter) -> void:
	if fighter is Player:
		if fighter.siren.despair >= Balance.SBOSS_STRAIT_SINK:
			fighter.siren.sink_down(Balance.SBOSS_STRAIT_SLOW)
		_sadden(fighter)


## 물길의 자리. 둘이면 무대의 왼쪽과 오른쪽에 하나씩, 하나면 x에서 뛰어 닿을 만한 곳에 난다.
static func lanes_near(area: Rect2, x: float, count: int) -> Array[Rect2]:
	var lanes: Array[Rect2] = []
	var half := Balance.SBOSS_STRAIT_HALF
	for i in count:
		var middle := area.position.x + area.size.x * (0.27 + 0.46 * i) + randf_range(-24.0, 24.0)
		if count == 1:
			var side := -1.0 if randf() < 0.5 else 1.0
			var far := randf_range(Balance.SBOSS_STRAIT_FAR.x, Balance.SBOSS_STRAIT_FAR.y)
			middle = x + side * far
			if middle < area.position.x + half + 8.0 or middle > area.end.x - half - 8.0: # 무대 밖이면 반대쪽
				middle = x - side * far
		lanes.append(Rect2(roundf(middle - half), area.position.y, half * 2.0, area.size.y))
	return lanes


## 가라앉는 자리마다 검은 창날이 솟는다. 물길을 가리지 않는다.
static func show_strait(effects: Effects, area: Rect2, shape: DangerShape) -> void:
	for row in 6:
		for column in 12:
			var at := area.position + Vector2((column + (0.25 if row % 2 else 0.75)) / 12.0 * area.size.x, (row + 0.8) / 6.0 * area.size.y)
			if shape.has(at) and shape.has(at - Vector2(22, 0)) and shape.has(at + Vector2(22, 0)):
				effects.play("srn_strait", at + SPIKE_FOOT * 0.8, 0.0, 0.8)


# --- 회귀 ---

func is_rising() -> bool:
	return _rise_left > 0.0


func hit(amount: float, push: Vector2) -> bool:
	return false if is_rising() else super(amount, push)


## 시련에서 처음 쓰러지면 시간이 되감긴다.
func lose(amount: float) -> bool:
	if is_rising():
		return false
	var is_down := super(amount)
	if is_down and trial and not _has_risen:
		_rewind()
		return false
	return is_down


func _rewind() -> void:
	noted.emit("회귀")
	_has_risen = true
	second = true
	hp = 1.0
	_stagger = 0.0
	_stun = 0.0
	_stop()
	_drop_swans()
	_deepen()
	_rise_left = Balance.SBOSS_RISE_TIME
	_show_motion(true)
	_motion.play("rise", Balance.SBOSS_RISE_TIME)
	_effects.play_behind("srn_rise", position, Balance.SBOSS_RISE_RADIUS / RISE_DRAWN, true)
	shaken.emit(4.0)


func _step_rise(delta: float) -> void:
	_tick(delta)
	_time += delta
	_show_motion(true)
	_motion.step(delta, false)
	_rise_left = maxf(_rise_left - delta, 0.0)
	hp = maxf(max_hp * Balance.SBOSS_RISE_HP * (1.0 - _rise_left / Balance.SBOSS_RISE_TIME), 1.0)
	if _rise_left <= 0.0:
		_motion.stop()
		_wait = 0.8
		_effects.play_behind("srn_rise", position, Balance.SBOSS_RISE_RADIUS / RISE_DRAWN)
		shaken.emit(5.0)


# --- 몸 ---

func _inside(at: Vector2) -> Vector2:
	return at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))


func _face(way: Vector2) -> void:
	if absf(way.x) > 0.05:
		_sprite.flip_h = way.x < 0.0


func _ghost_color() -> Color:
	return Color("8fb8f0")


## 물길: 푸른 물이 잔물결을 이루며 흐른다. 가장자리가 곧 맞지 않는 자리의 끝이다.
func _draw_lanes() -> void:
	for lane in _lanes:
		_floor.draw_rect(lane, Color(WATER, 0.42))
		for x: float in [lane.position.x, lane.end.x - 2.0]:
			_floor.draw_rect(Rect2(x, lane.position.y, 2.0, lane.size.y), Color(FOAM, 0.9))
		for i in int(lane.size.y / 24.0):
			var y := lane.position.y + fposmod(i * 24.0 + _time * 40.0, lane.size.y - 4.0)
			var wide := lane.size.x * (0.3 + 0.12 * (i % 3))
			var x := lane.position.x + 5.0 + (lane.size.x - wide - 10.0) * fposmod(i * 0.37, 1.0)
			_floor.draw_rect(Rect2(roundf(x), roundf(y), roundf(wide), 2.0), Color(FOAM, 0.55))


func _draw_swans() -> void:
	for i in _swans.size():
		var swan := _swans[i]
		var alpha := clampf(swan.left * 2.0, 0.0, 1.0)
		_sky.draw_set_transform(swan.at.round() + Vector2(0, -8), 0.0, Vector2(-1 if swan.is_left else 1, 1))
		_sky.draw_texture_rect_region(SWAN, Rect2(-12, -12, 24, 24), Rect2(24 * ((int(_time * 12.0) + i * 3) % FRAMES), 0, 24, 24), Color(1, 1, 1, alpha))
	_sky.draw_set_transform(Vector2.ZERO)


## 물막과 물길은 함께 걷힌다.
func _stop() -> void:
	super()
	_veil = 0.0
	_water.visible = false
	_lanes.clear()


func fall() -> void:
	_drop_swans()
	super()

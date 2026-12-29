class_name BossSiren
extends OfficeBoss
## 세이렌::유키노: 패턴 하나를 쓸 때마다 숨을 고르는 3페이즈 보스.
## 1페이즈는 베기, 파도, 함께 옮겨 가기. 체력이 절반이면 신성 <절망>을 열어 모두 회복하고, 그 뒤의 공격은 <절망>을 건다.
## 다시 25%까지 줄면 절반을 회복해 3페이즈가 된다. 쓰러질 때에는 체력 1로 버티며 마지막 오의를 쓴 뒤 오래 흐트러진다.
## 시련에서는 물막, 흑조, 잠의 노래, 절망의 해협이 더해진다.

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
const CLOSE: Array[StringName] = [&"_sword", &"_pull", &"_secret"] ## 가까이 있어야 닿는 기술
const PHASE_NAMES: Array[String] = ["", "신성 <절망>", "소녀의 첫번째 비밀"]

var phase := 1
var _change_left := 0.0 ## 페이즈가 바뀌는 동작이 끝날 때까지. 다치지 않는다.
var _change_from := 1.0
var _change_to := 1.0
var _end_left := 0.0 ## 마지막 오의가 떨어질 때까지. 다치지 않는다.
var _has_ended := false ## 마지막 오의를 이미 썼는지
var _is_unleashing := false ## 오의를 준비하는 중. <절망>이 없는 사람에게 맞으면 흐트러진다.
var _is_resting := false ## 숨을 고르는 중
var _approach := 0.0 ## 다음 기술을 쓰려고 다가온 시간
var _veil := 0.0 ## 물막으로 공격을 흘려내는 동안
var _swans: Array[Dictionary] = [] ## 쫓아오는 흑조 {at, left, is_left, hand}
var _lanes: Array[Rect2] = [] ## 절망의 해협: 안전한 물길. 예고하는 동안에만 있다.
var _is_drowning := false ## 해협이 덮치는 순간
var _water := Sprite2D.new()
var _floor := Node2D.new() ## 바닥의 물길
var _sky := Node2D.new() ## 흑조


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	keep = 70.0
	second_line = -1.0 # 페이즈는 여기서 스스로 센다.
	_skills = _skills_of(phase)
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


func _skills_of(number: int) -> Array[Callable]:
	var list: Array[Callable] = [_sword, _tide]
	match number:
		1: list.append(_pull)
		2: list.append_array([_secret, _spears, _wail] as Array[Callable])
		3: list.append_array([_spears, _wail] as Array[Callable])
	if trial:
		list.append(_release)
		if number > 1:
			list.append_array([_sing, _strait] as Array[Callable])
	return list


func status() -> String:
	if _end_left > 0.0:
		return "<절망> 오의 %.1f" % _end_left
	if _change_left > 0.0 or phase > 1 and not (_is_unleashing or _is_resting or _veil > 0.0):
		return PHASE_NAMES[phase - 1]
	return "오의" if _is_unleashing else "물막" if _veil > 0.0 else "숨 고르기" if _is_resting else ""


func step(delta: float, alone: bool) -> void:
	_floor.queue_redraw()
	_sky.queue_redraw()
	if is_immune():
		_step_immune(delta)
		return
	_veil = maxf(_veil - delta, 0.0)
	super(delta, alone)
	_is_resting = is_able() and not is_casting() and _approach <= 0.0
	_water.visible = _veil > 0.0
	_water.frame = int(_time * 14.0) % FRAMES
	_step_swans(delta)


# --- 숨 고르기 ---

func _next_wait() -> float:
	return Balance.SBOSS_REST[phase - 1] * (Trials.boss("interval") if trial else _quick) # step()이 _quick만큼 빨리 줄인다.


## 멀리 있으면 먼저 다가가고, 끝내 멀면 멀리 닿는 기술만 고른다.
func _use_skill() -> void:
	var is_far := position.distance_to(_player.position) > Balance.SBOSS_NEAR
	if is_far and _approach < Balance.SBOSS_CHASE:
		_approach += 0.1
		_wait = 0.1
		return
	_approach = 0.0
	var open := _skills.filter(func(skill): return not is_locked(skill.get_method()) and not (is_far and skill.get_method() in CLOSE))
	if open.size() > 1 and _last >= 0:
		open.erase(_skills[_last])
	if open.is_empty():
		open = _skills
	var skill: Callable = open.pick_random()
	_last = _skills.find(skill)
	skill.call()


## 숨을 고르는 동안에는 제자리에 서 있는다.
func _walk(delta: float) -> bool:
	return super(delta) if _approach > 0.0 else false


# --- 주고받는 피해 ---

func dodges() -> bool:
	return _veil > 0.0 and is_able()


func reduce(amount: float) -> float:
	return super(amount) * (1.0 + Balance.SBOSS_POWER[phase - 1])


func _against(fighter: Fighter) -> float:
	var ratio := 1.0 + Balance.SBOSS_POWER[phase - 1]
	if _is_drowning and fighter is Player and fighter.siren.despair > 0:
		ratio *= 1.0 + Balance.SBOSS_STRAIT_DROWN
	return ratio


## 2페이즈부터 공격에 맞으면 <절망>에 걸린다.
func _sadden(fighter: Fighter) -> void:
	if phase > 1 and fighter is Player:
		fighter.siren.add_despair(Balance.SBOSS_DESPAIR)


# --- 마검식 ---

## 2식: 앞을 벤다. 3페이즈에는 다시 겨눠 한 번 더 벤다. 시련에서는 물막을 먼저 두른다.
func _sword() -> void:
	noted.emit("아쿠아 소드류 마검식 2식")
	var ready := 0.0
	if trial:
		ready = Balance.SBOSS_VEIL_TIME
		_veil = ready * tempo
		_act("flow", ready)
	for i in 2 if phase == 3 else 1:
		_after(ready + i * (Balance.SBOSS_CUT_TIME + 0.15), _cut_once)


func _cut_once() -> void:
	var way := _aim()
	var from := _inside(position + way * clampf(position.distance_to(_player.position) - 34.0, 0.0, Balance.SBOSS_CUT_STEP))
	_face(way)
	_act("cut", Balance.SBOSS_CUT_TIME)
	_dash(from, 300.0)
	_warn(DangerShape.arc(from, way, Balance.SBOSS_CUT.x, deg_to_rad(Balance.SBOSS_CUT.y)), Balance.SBOSS_CUT_TIME, Balance.SBOSS_CUT_POWER, func():
		_effects.play("srn_cut", from + CHEST * 0.5, way.angle(), Balance.SBOSS_CUT.x / CUT_DRAWN, false, way.x < 0.0), _sadden)


## 3식: 파도를 보낸다. 3페이즈에는 더 넓고, 파도를 타고 함께 나아간다.
func _tide() -> void:
	noted.emit("아쿠아 소드류 마검식 3식")
	var size := Balance.SBOSS_TIDE_WIDE if phase == 3 else Balance.SBOSS_TIDE
	var way := _aim()
	var from := position
	var to := from + way * size.x
	var rides := phase == 3
	_face(way)
	_act("tide", Balance.SBOSS_TIDE_TIME)
	_warn(DangerShape.line(from, to, size.y), Balance.SBOSS_TIDE_TIME, Balance.SBOSS_TIDE_POWER, func():
		show_tide(_effects, from, way, size)
		if rides:
			_dash(to, size.x / Balance.SBOSS_TIDE_RUN)
		shaken.emit(4.0), _sadden)


## 띠의 폭에 맞춘 파도 머리가 from에서 띠의 끝까지 달려간다.
static func show_tide(effects: Effects, from: Vector2, way: Vector2, size: Vector2) -> void:
	var ratio := size.y / TIDE_DRAWN.y
	var head := TIDE_DRAWN.x * ratio
	effects.fly("srn_tide", from + CHEST * 0.4 + way * head / 2.0, way, maxf(size.x - head, 0.0), Balance.SBOSS_TIDE_RUN, Color.WHITE, ratio)


## 오의: 둘레를 크게 벤다. 준비하는 동안 <절망>이 없는 사람에게 맞으면 끊기고 흐트러진다.
func _secret() -> void:
	noted.emit("아쿠아 소드류 마검식 오의")
	_is_unleashing = true
	var at := position
	_act("strait", Balance.SBOSS_SECRET_TIME)
	_warn_circle(at, Balance.SBOSS_SECRET_RADIUS, Balance.SBOSS_SECRET_TIME, Balance.SBOSS_SECRET_POWER, func():
		_is_unleashing = false
		show_secret(_effects, at, Balance.SBOSS_SECRET_RADIUS)
		shaken.emit(6.0), _sadden)


## 칼빛이 둘레를 한 바퀴 돈다.
static func show_secret(effects: Effects, at: Vector2, radius: float) -> void:
	for i in 6:
		effects.play("srn_cut", at + CHEST * 0.5, TAU * i / 6.0, radius / CUT_DRAWN)
	effects.play_behind("srn_rise", at, radius / RISE_DRAWN)


# --- Teleportation ---

## 둘레에 있던 사람을 모두 데리고 옮겨 간다. 따라간 사람은 지금 체력의 일부를 잃는다.
func _pull() -> void:
	noted.emit("Teleportation")
	var at := position
	var ride := _far_spot() - at
	_act("teleport", Balance.SBOSS_PULL_TIME)
	_warn_circle(at, Balance.SBOSS_PULL_RADIUS, Balance.SBOSS_PULL_TIME, Balance.SBOSS_PULL_POWER, func():
		_effects.play("srn_teleport", at, 0.0, Balance.SBOSS_PULL_RADIUS / TELEPORT_DRAWN)
		position = at + ride
		_was = position # 잔상을 남기지 않는다.
		_effects.play("srn_teleport", position, 0.0, Balance.SBOSS_PULL_RADIUS / TELEPORT_DRAWN), func(fighter: Fighter):
		if fighter is Player:
			fighter.take_sure_damage(fighter.hp * Balance.SBOSS_PULL_LOSS)
		if not fighter.dead:
			fighter.position = _inside(fighter.position + ride))


## 무대에서 SBOSS_PULL_FAR보다 먼 아무 곳
func _far_spot() -> Vector2:
	var best := position
	for i in 12:
		var spot := _inside(_area.position + Vector2(randf(), randf()) * _area.size)
		if spot.distance_to(position) >= Balance.SBOSS_PULL_FAR:
			return spot
		if spot.distance_to(position) > best.distance_to(position):
			best = spot
	return best


# --- 청정투척창과 레퀴엠 ---

## 청정투척창: 은빛 창 세 자루를 차례로 던진다. 던질 때마다 다시 겨눈다. 3페이즈에는 맞으면 느려진다.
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
		shaken.emit(3.0), func(fighter: Fighter):
		_sadden(fighter)
		if phase == 3 and fighter is Player:
			fighter.siren.pin(Balance.SBOSS_SPEAR_SLOW))


static func show_spear(effects: Effects, from: Vector2, to: Vector2) -> void:
	var way := from.direction_to(to)
	effects.fly("srn_spear", from + CHEST * 0.5 + way * SPEAR_DRAWN / 2.0, way, maxf(from.distance_to(to) - SPEAR_DRAWN, 0.0), Balance.SBOSS_SPEAR_RUN)


## 고통의 레퀴엠: 둘레를 아주 넓게 덮는다. 피해는 작다.
## 3페이즈의 자신을 위한 레퀴엠은 제 체력을 조금 바치고, 맞은 사람은 최대 체력의 일부를 잃는다.
func _wail() -> void:
	var is_own := phase == 3
	noted.emit("자신을 위한 레퀴엠" if is_own else "고통의 레퀴엠")
	if is_own:
		hp = maxf(hp * (1.0 - Balance.SBOSS_WAIL_COST), 1.0)
	var at := position
	var size := Balance.SBOSS_WAIL_RADIUS
	_act("requiem", Balance.SBOSS_WAIL_TIME)
	_warn_circle(at, size, Balance.SBOSS_WAIL_TIME, 0.0 if is_own else Balance.SBOSS_WAIL_POWER, func():
		show_requiem(_effects, at, size * 0.4, 6)
		show_requiem(_effects, at, size * 0.85, 12)
		shaken.emit(3.0), func(fighter: Fighter):
		_sadden(fighter)
		if is_own and fighter is Player:
			fighter.siren.grieve(Balance.SBOSS_WAIL_SURE, false))


## 문양이 고리를 따라 떠오른다.
static func show_requiem(effects: Effects, at: Vector2, radius: float, count: int) -> void:
	for i in count:
		effects.play("srn_requiem", at + Vector2.from_angle(TAU * i / count) * radius)


# --- 시련에서 더 쓰는 기술 ---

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


## 절망의 해협: 안전한 물길 하나만 빼고 무대 전체가 가라앉고, 곧바로 흑조가 나온다.
func _strait() -> void:
	noted.emit("절망의 해협")
	_lanes = lanes_near(_area, _player.position.x, 1)
	var shape := DangerShape.between(_area, _lanes) # 보이는 물길과 맞지 않는 자리가 같은 네모에서 나온다.
	_act("strait", Balance.SBOSS_STRAIT_TIME)
	danger.warn_shape(self, shape, Balance.SBOSS_STRAIT_TIME * tempo, func(fighters: Array[Fighter]):
		_is_drowning = true
		_strike_down(fighters, Balance.SBOSS_STRAIT_POWER, func():
			show_strait(_effects, _area, shape)
			_lanes.clear()
			shaken.emit(8.0), _drown)
		_is_drowning = false
		_free_swans())


func _drown(fighter: Fighter) -> void:
	if fighter is Player:
		if fighter.siren.despair > 0:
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


# --- 페이즈 ---

## 다치지 않는 동안인지: 페이즈가 바뀔 때와 마지막 오의를 준비할 때
func is_immune() -> bool:
	return _change_left > 0.0 or _end_left > 0.0


func stun(time: float) -> void:
	if not is_immune():
		super(time)


## 오의를 준비하는 동안 <절망>이 없는 사람에게 맞으면 끊긴다.
func hit(amount: float, push: Vector2) -> bool:
	if is_immune():
		return false
	var is_down := super(amount, push)
	if _is_unleashing and not is_down and _player.siren.despair <= 0:
		_break_down(Balance.SBOSS_SECRET_STAGGER)
	return is_down


## 한 번에 크게 다쳐도 페이즈를 건너뛰지 않는다.
func lose(amount: float) -> bool:
	if is_immune():
		return false
	var is_down := super(amount)
	if phase == 1 and hp <= max_hp * Balance.SBOSS_LINES.x:
		_change(2, Balance.SBOSS_REFILL.x)
		return false
	if phase == 2 and hp < max_hp * Balance.SBOSS_LINES.y:
		_change(3, Balance.SBOSS_REFILL.y)
		return false
	if is_down and not _has_ended:
		_end()
		return false
	return is_down


## 하던 것을 멈추고 다음 페이즈를 연다. 동작을 하는 동안 체력이 차오른다.
func _change(next: int, refill: float) -> void:
	phase = next
	noted.emit("신성 - 절망" if next == 2 else "소녀의 첫번째 비밀")
	_clear_all()
	_skills = _skills_of(next)
	_last = -1
	hp = maxf(hp, 1.0)
	_change_from = hp
	_change_to = max_hp * refill
	_change_left = Balance.SBOSS_CHANGE_TIME
	_motion.play("swan" if next == 2 else "rise", Balance.SBOSS_CHANGE_TIME)
	_effects.play_behind("srn_rise", position, 1.0, next == 3)
	shaken.emit(5.0)


## <절망> 오의: 체력 1로 버티며 아주 넓게 터뜨린다. <절망>이 남아 있으면 최대 체력보다 크게 다친다.
func _end() -> void:
	noted.emit("<절망> 아쿠아 소드류 마검식 오의")
	_clear_all()
	_has_ended = true
	hp = 1.0
	_end_left = Balance.SBOSS_END_TIME
	_motion.wind("strait", Balance.SBOSS_END_TIME)
	var at := position
	danger.warn_circle(self, at, Balance.SBOSS_END_RADIUS, Balance.SBOSS_END_TIME, _burst.bind(at))
	if trial:
		_free_swans()


## 방금 다른 것에 맞아 생긴 짧은 무적으로는 피하지 못한다.
func _burst(fighters: Array[Fighter], at: Vector2) -> void:
	_motion.land()
	show_secret(_effects, at, Balance.SBOSS_END_RADIUS)
	show_requiem(_effects, at, Balance.SBOSS_END_RADIUS * 0.8, 12)
	shaken.emit(9.0)
	for fighter in fighters:
		if fighter.seep(Piece.dice(1, damage * heft(Balance.SBOSS_END_POWER) * _against(fighter)), self) and fighter is Player:
			fighter.siren.grieve(Balance.SBOSS_END_DOOM, true)


func _step_immune(delta: float) -> void:
	_tick(delta)
	_time += delta
	_show_motion(true)
	_motion.step(delta, false)
	if _change_left > 0.0:
		_change_left = maxf(_change_left - delta, 0.0)
		hp = lerpf(_change_to, _change_from, _change_left / Balance.SBOSS_CHANGE_TIME)
		if _change_left <= 0.0:
			_motion.stop()
			_wait = 0.8
			_effects.play_behind("srn_rise", position, 1.0)
			_effects.play("srn_requiem", position + CHEST, 0.0, 1.6)
			shaken.emit(5.0)
		return
	_step_swans(delta)
	_end_left = maxf(_end_left - delta, 0.0)
	if _end_left <= 0.0 and danger.left(self) > 0.0: # 떨어진 다음에 흐트러진다.
		_end_left = 0.001
	if _end_left <= 0.0:
		_break_down(Balance.SBOSS_END_STAGGER)


func _break_down(time: float) -> void:
	_clear_all()
	stagger_time = time
	_stagger = time
	noted.emit("흐트러짐")


func _clear_all() -> void:
	_stop()
	_drop_swans()
	_stagger = 0.0
	_stun = 0.0
	_is_resting = false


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
	_is_unleashing = false
	_approach = 0.0


func fall() -> void:
	_drop_swans()
	super()

class_name WernaSkills
extends SkillCaster
## 베르나 메이어의 스킬. 방울과 꽃밭과 양털로 돌보고, 붕대와 금빛 실로 꿰맨다.

const THREAD := Color("f2cf5c")
const THREAD_LIGHT := Color("fff6c8")
const THREAD_DARK := Color("9c7024")
const THREAD_TIME := 0.55
const MUZZLE := 20.0 ## 몸의 가운데에서 총구까지

var _fields: Array[FlowerField] = []
var _threads: Array[Dictionary] = [] ## 금빛 실. {from, to, age}


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if not is_copy:
		_player.werna.noted.connect(func(text): game.note(text, Werna.GOLD))
		_player.struck_back.connect(_counter, CONNECT_DEFERRED)


## [ 검은 양 ]은 실 대신 총을 쏜다. 베낀 스킬은 본래 것이다.
func _is_gun() -> bool:
	return not _is_copy and _player.hero.costume == SkinMoves.SHEEP


## 입은 스킨에 맞는 그림으로 그린다.
func _play(sheet: String, at: Vector2, angle := 0.0, size := 1.0, gray := false, mirrored := false) -> void:
	super(sheet if _is_copy else _player.hero.fx(sheet), at, angle, size, gray, mirrored)


# --- SPACE ---

## SPACE 스킬을 쓸 때마다 부른다. targets는 맞은 적의 수
func on_space(strike: String, targets: int) -> void:
	var werna := _player.werna
	match strike:
		"good_faith":
			if targets > 0:
				var amount := _stats.roll("mag") * Balance.FAITH_HEAL
				for ally in werna.patients():
					werna.mend(ally, amount)
		"face_it":
			_player.raise_shield((_stats.roll("mag") + _stats.roll("mag")) * Balance.FACE_SHIELD, Balance.SHIELD_TIME)


# --- 메딕 ---

## 이지러진 꽃밭: 체력을 조금 잃고 발밑에 꽃밭을 피운다.
func _cast_bloom_field() -> void:
	_player.lose_hp(_player.stats.max_hp() * randi_range(1, Balance.BLOOM_COST_SIDES) / 100.0)
	var field := FlowerField.new(Balance.BLOOM_RADIUS, _time(Balance.BLOOM_TIME), _is_gun())
	field.position = _player.position
	field.is_told = true
	_fields.append(field)
	_game.add_child(field)
	_game.effects.launch("field", field.position, [field.left, field.radius, field.is_black])
	_play("bloom", field.position + Vector2(0, -6))


func _step_fields(delta: float) -> void:
	for field: FlowerField in _fields.duplicate():
		if field.step(delta):
			_game.aimed = 1
			for enemy in _in_circle(field.position, Balance.BLOOM_RADIUS):
				_hit("bloom_field", enemy, _stats.roll_damage("mag") * 0.6, Vector2.ZERO)
			var inside := _player.werna.patients().filter(func(ally): return ally.position.distance_to(field.position) <= Balance.BLOOM_RADIUS)
			var healed: Array[Fighter] = []
			healed.assign(inside)
			_player.werna.mend_all(Balance.BLOOM_HEAL * _ratio(), healed)
		if field.left <= 0.0:
			_fields.erase(field)
			field.wither()


## 따스한 양털: 나와 아군을 감싼다.
func _cast_warm_wool() -> void:
	var werna := _player.werna
	werna.wool_left = _time(Balance.WOOL_TIME + (0.0 if _is_copy else _player.inventory.effect("wool_time")))
	for friend in _player.friends:
		friend.bond.take_wool(werna.wool_left)
	for ally in werna.patients():
		werna.cover(ally, _stats.roll("mag") * _ratio(), werna.wool_left)
		_play("warm_wool", ally.position + Vector2(0, -12))


# --- 바르하이트 ---

## 단단한 붕대: 붕대를 길게 던지고, 나와 아군에게도 감는다.
func _cast_firm_bandage() -> void:
	var length := _range() * Balance.BANDAGE_REACH
	var from := _middle() + (SkinMoves.barrel(_player.facing) if _is_gun() else Vector2.ZERO)
	_play("firm_bandage", from, from.angle_to_point(_middle() + _player.facing * length), length / Balance.BANDAGE_DRAWN, false, _is_gun() and _player.facing.x < 0.0)
	for enemy in _in_front(length, Balance.BANDAGE_HALF_WIDTH):
		_hit("firm_bandage", enemy, _stats.roll_damage("mag") * 1.6, _player.facing * 90.0)
	_player.raise_shield(_stats.roll("mag") * _ratio(), Balance.SHIELD_TIME)
	_player.werna.wrap_bandage(not _is_copy)


## 피와 살을 꿰매낸: 가까운 적부터 차례로 금빛 실에 꿰인다.
func _cast_stitch() -> void:
	var targets := _seen().filter(func(enemy): return not enemy.is_thing)
	targets.sort_custom(func(a, b): return a.position.distance_squared_to(_player.position) < b.position.distance_squared_to(_player.position))
	targets = targets.slice(0, Balance.STITCH_MAX)
	_game.aimed = targets.size()
	var from := _middle()
	for enemy: Enemy in targets:
		var at := enemy.position + Vector2(0, -10)
		_stretch(from, at)
		_play("stitch", at, from.angle_to_point(at))
		if not _is_gun():
			from = at
	if not targets.is_empty():
		if not _is_gun():
			_stretch(from, _middle())
		_game.shake(3.0)
	for enemy: Enemy in targets:
		_hit("stitch", enemy, _stats.roll_damage("mag") * 3.0, Vector2.ZERO)
	var werna := _player.werna
	if not targets.is_empty():
		werna.mend_all(Balance.STITCH_HEAL * _ratio())
	werna.counter_left = _time(Balance.STITCH_COUNTER)
	werna.counter_ratio = _ratio()


## 금빛 실을 한 줄 잇는다.
func _stretch(from: Vector2, to: Vector2) -> void:
	if _is_gun(): # 총구에서 나간다.
		from = (from + SkinMoves.barrel(_player.facing)).move_toward(to, MUZZLE)
	_threads.append({"from": from, "to": to, "age": 0.0, "shot": _is_gun()})
	_game.effects.launch("thread", from, [to, _is_gun()])


## 나를 때린 적을 금빛 바늘로 찌른다.
func _counter(enemy: Enemy) -> void:
	if enemy not in _game.enemies:
		return
	_stretch(_middle(), enemy.position + Vector2(0, -10))
	_play("stitch", enemy.position + Vector2(0, -10), _middle().angle_to_point(enemy.position))
	_game.extra_hit(enemy, _player.stats.roll_damage("mag") * _player.werna.counter_ratio * _player.stats.skill_mult() * _player.power(), THREAD)


## 베낀 스킬이 효과를 내는 비율
func _ratio() -> float:
	return _player.damyeon.copy_ratio() if _is_copy else 1.0


# --- 그리기 ---

func _process(delta: float) -> void:
	super(delta)
	if not _fields.is_empty():
		_step_fields(delta)
	if _threads.is_empty():
		return
	for thread in _threads:
		thread.age += delta
	_threads = _threads.filter(func(thread): return thread.age < THREAD_TIME)
	queue_redraw()


## 실은 팽팽하게 당겨졌다가 가늘어지며 사라진다.
func _draw() -> void:
	super()
	for thread in _threads:
		draw_thread(self, thread)


static func draw_thread(on: CanvasItem, thread: Dictionary) -> void:
	if thread.shot:
		draw_shot(on, thread)
		return
	var t: float = thread.age / THREAD_TIME
	var side: Vector2 = thread.from.direction_to(thread.to).orthogonal()
	var steps := maxi(int(thread.from.distance_to(thread.to) / 2.0), 1)
	var reach := minf(t * 4.0, 1.0)
	for i in int(steps * reach):
		var k := float(i) / steps
		var at: Vector2 = thread.from.lerp(thread.to, k) + side * sin(k * PI) * 9.0 * maxf(1.0 - t * 3.0, 0.0)
		if t > 0.6 and i % 3 == 0:
			continue
		on.draw_rect(Rect2(at.round() + Vector2(0, 1), Vector2(2, 1)), THREAD_DARK)
		on.draw_rect(Rect2(at.round(), Vector2(2, 1)), THREAD_LIGHT if i % 7 < 2 or t < 0.12 else THREAD)


## 총알이 지나간 자국. 곧게 번쩍인 뒤 쏜 쪽부터 연기로 흩어진다.
static func draw_shot(on: CanvasItem, shot: Dictionary) -> void:
	var t: float = shot.age / THREAD_TIME
	var steps := maxi(int(shot.from.distance_to(shot.to) / 2.0), 1)
	for i in range(int(steps * maxf(t * 1.6 - 0.5, 0.0)), int(steps * minf(t * 10.0 + 0.3, 1.0))):
		var at: Vector2 = shot.from.lerp(shot.to, float(i) / steps)
		if t < 0.28:
			on.draw_rect(Rect2(at.round() - Vector2(1, 1), Vector2(3, 3)), Color("f08a30"))
		elif i % 5 < 2:
			on.draw_rect(Rect2((at - Vector2(0, 5.0 * (t - 0.28))).round(), Vector2(2, 2)), Color("74727e", 1.0 - t))
	if t >= 0.28:
		return
	for i in range(int(steps * minf(t * 10.0 + 0.3, 1.0))):
		on.draw_rect(Rect2(shot.from.lerp(shot.to, float(i) / steps).round(), Vector2(2, 1)), Color("fffdf0") if i % 9 < 6 else Color("ffd878"))

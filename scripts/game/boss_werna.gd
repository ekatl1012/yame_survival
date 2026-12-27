class_name BossWerna
extends WernaPair
## 베르나: 붕대와 꽃밭으로 둘을 살린다. 체력이 절반 아래로 내려가거나 혼자 남으면 제복 차림으로 바뀌어 회복을 멈춘다.

signal called(spots: Array[Vector2]) ## 야전 치료의 아야오를 부른다. Game이 patients를 채운다.

const UNIFORM := preload("res://assets/sprites/boss_barheit.png")
static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_werna.png")
static var UNIFORM_MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_barheit.png")
const THREAD := Color("ffe9a0")
const BELL_DRAWN := 66.0 ## 그림에 그려진 크기

var bandage := 0
var patients: Array[Enemy] = [] ## 야전 치료로 부른 아야오

var _bandage_wait := 0.0
var _fields: Array[Dictionary] = [] ## {node, hand}
var _mend_wait := 1.0 ## 꽃밭에서 다시 회복할 때까지
var _stance := 0.0 ## 반격 자세
var _counter_wait := 0.0
var _total := 0.0 ## 둘의 최대 체력을 더한 값
var _has_treated := false
var _treat_left := 0.0
var _has_memory := false
var _care := 0.0 ## 시련: 세레스를 살릴 때까지
var _care_hits := 0
var _song_wait := Balance.PAIR_SONG_TIME
var _has_song := false
var _is_shield_beat := false


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	_skills = [_bell, _wrap, _wool, _bloom, _stitch]
	_wide = ["_bell", "_wool", "_bloom", "_stitch"]
	_set_motion(MOVES, BossMotion.ROWS.werna)


func status() -> String:
	if _care > 0.0:
		return "살리는 손 %d/%d" % [_care_hits, Balance.PAIR_CARE_HITS]
	return "반격 자세" if _stance > 0.0 else "붕대 %d" % bandage if bandage > 0 else ""


## 둘을 더한 체력의 비율
func total_ratio() -> float:
	var mate := partner()
	return (maxf(hp, 0.0) + (maxf(mate.hp, 0.0) if mate else 0.0)) / _total


func step(delta: float, alone: bool) -> void:
	if _total <= 0.0:
		_meet()
	super(delta, alone)
	_step_treat(delta)
	_step_fields(delta)
	if not is_able():
		return
	if _stance > 0.0:
		_stance -= delta
		_counter_wait -= delta
		_busy = maxf(_busy, 0.1)
	_step_bandage(delta)
	_step_care(delta)
	_step_song(delta)
	if _joint:
		_joint.step(delta)


func _meet() -> void:
	var mate := partner() as BossCeres
	_total = max_hp + (mate.max_hp if mate else 0.0)
	if mate:
		_joint = WernaJoint.new(self, mate, _player, _effects, _area)
		mate._joint = _joint
		_effects.add_child(_joint)


# --- 회복 ---

## 둘 가운데 체력 비율이 낮은 쪽
func _weaker() -> WernaPair:
	var mate := partner()
	return mate if mate and mate.hp > 0.0 and mate.hp / mate.max_hp < hp / max_hp else self


func _step_bandage(delta: float) -> void:
	if bandage <= 0:
		return
	_bandage_wait -= delta
	if _bandage_wait <= 0.0:
		_bandage_wait += Balance.MEDIC_BANDAGE_TICK
		bandage -= 1
		_weaker().mend(Balance.MEDIC_BANDAGE_HEAL)


## 꽃밭은 안에 선 우리 편을 1초마다 다치게 하고, 둘 가운데 하나라도 안에 있으면 약한 쪽을 회복시킨다.
func _step_fields(delta: float) -> void:
	_mend_wait -= delta
	for field in _fields.duplicate():
		var node: FlowerField = field.node
		var at := node.position
		if node.step(delta):
			for fighter in _fighters():
				if fighter.position.distance_to(at) <= Balance.MEDIC_FIELD_RADIUS and not (fighter == _player and _player.is_hidden()):
					fighter.seep(Piece.dice(1, damage * Balance.MEDIC_FIELD_TICK), self)
		if _mend_wait <= 0.0 and not second and ([self, partner()] as Array).any(func(person): return person and person.hp > 0.0 and person.position.distance_to(at) <= Balance.MEDIC_FIELD_RADIUS):
			_mend_wait = 1.0
			_weaker().mend(Balance.MEDIC_FIELD_HEAL)
		if node.left <= 0.0:
			_drop_field(field)


func _drop_field(field: Dictionary) -> void:
	danger.remove_moving(field.hand)
	field.node.wither()
	_fields.erase(field)


func clear_fields() -> void:
	for field in _fields.duplicate():
		_drop_field(field)


func _fighters() -> Array[Fighter]:
	var list: Array[Fighter] = _player.company()
	return list


# --- 기술 ---

## 방울 소리: 고리 모양으로 퍼진다. 베르나의 바로 곁은 비어 있다.
func _bell() -> void:
	noted.emit("방울 소리")
	_act("bell", Balance.MEDIC_BELL_TIME)
	var at := position
	_warn(DangerShape.ring(at, Balance.MEDIC_BELL.x, Balance.MEDIC_BELL.y), Balance.MEDIC_BELL_TIME, Balance.MEDIC_BELL_POWER,
			func(): _effects.play("bell_ring", at, 0.0, Balance.MEDIC_BELL.y / BELL_DRAWN))


## 단단한 붕대: 맞으면 느려지고, 베르나에게는 붕대가 감긴다.
func _wrap() -> void:
	noted.emit("단단한 붕대")
	_act("wrap", Balance.MEDIC_WRAP_TIME)
	var from := position
	var way := _aim()
	_warn(DangerShape.line(from, from + way * Balance.MEDIC_WRAP.x, Balance.MEDIC_WRAP.y), Balance.MEDIC_WRAP_TIME, Balance.MEDIC_WRAP_POWER, func():
		_effects.play("firm_bandage", from + CHEST, way.angle(), Balance.MEDIC_WRAP.x / Balance.BANDAGE_DRAWN)
		if not second:
			bandage = Balance.MEDIC_BANDAGE_TRIAL if trial else Balance.MEDIC_BANDAGE
			_bandage_wait = Balance.MEDIC_BANDAGE_TICK, func(fighter: Fighter):
		if fighter == _player:
			_player.tangled_left = Balance.MEDIC_WRAP_SLOW)


## 따스한 양털: 커다란 뭉치 셋이 나란히 굴러간다.
func _wool() -> void:
	noted.emit("따스한 양털")
	_act("wool", Balance.MEDIC_WOOL_TIME)
	var way := _aim()
	for i in 3:
		var from := position + way.orthogonal() * (i - 1) * Balance.MEDIC_WOOL_GAP
		_warn(DangerShape.line(from, from + way * Balance.MEDIC_WOOL.x, Balance.MEDIC_WOOL.y), Balance.MEDIC_WOOL_TIME, Balance.MEDIC_WOOL_POWER, func():
			if _joint:
				_joint.roll(from, from + way * Balance.MEDIC_WOOL.x)
			else:
				_effects.play("wool_burst", from.lerp(_player.position, 0.5)))


## 이지러진 꽃밭: 꽃밭 셋이 피어 한동안 남는다.
func _bloom() -> void:
	noted.emit("이지러진 꽃밭")
	_act("bloom", Balance.MEDIC_FIELD_TIME)
	var turn := randf() * TAU
	for i in 3:
		var at := _player.position + (Vector2.ZERO if i == 0 else Vector2.from_angle(turn + i * TAU / 3.0) * Balance.MEDIC_FIELD_FAR)
		_warn_circle(at, Balance.MEDIC_FIELD_RADIUS, Balance.MEDIC_FIELD_TIME, Balance.MEDIC_FIELD_POWER, func():
			_effects.play("bloom", at + Vector2(0, -6))
			var node := FlowerField.new(Balance.MEDIC_FIELD_RADIUS, Balance.MEDIC_FIELD_LAST)
			node.position = at
			_effects.add_child(node)
			var hand := danger.add_moving_circle(at, Balance.MEDIC_FIELD_RADIUS)
			hand.warned = false
			_fields.append({"node": node, "hand": hand}))


## 피와 살을 꿰매낸: 금빛 실 셋이 엇갈려 무대를 가르고, 잠시 반격 자세를 잡는다.
func _stitch() -> void:
	noted.emit("피와 살을 꿰매낸")
	_act("stitch", Balance.MEDIC_STITCH_TIME)
	var turn := randf() * PI
	for i in 3:
		var ends := _across(_player.position, Vector2.from_angle(turn + PI * i / 3.0))
		_warn(DangerShape.line(ends[0], ends[1], Balance.MEDIC_STITCH_HALF), Balance.MEDIC_STITCH_TIME, Balance.MEDIC_STITCH_POWER, _show_thread.bind(ends[0], ends[1]))
	_after(Balance.MEDIC_STITCH_TIME + 0.05, func():
		_stance = Balance.MEDIC_STANCE
		_counter_wait = 0.0)


func _show_thread(from: Vector2, to: Vector2) -> void:
	_effects.line(from, from.direction_to(to), from.distance_to(to), THREAD)
	for i in 4:
		_effects.play("stitch", from.lerp(to, (i + 1) / 5.0), from.angle_to_point(to), 1.3)


## 반격 자세일 때 맞으면 때린 쪽으로 바늘을 던진다.
func _counter() -> void:
	_counter_wait = Balance.MEDIC_COUNTER_REST
	_act("needle", Balance.MEDIC_COUNTER_TIME)
	var from := position
	var to := from + _aim() * Balance.MEDIC_COUNTER.x
	_warn(DangerShape.line(from, to, Balance.MEDIC_COUNTER.y), Balance.MEDIC_COUNTER_TIME, Balance.MEDIC_COUNTER_POWER, _show_thread.bind(from + CHEST, to + CHEST))


func hit(amount: float, push: Vector2) -> bool:
	if _joint and _joint.blocks(self):
		return super(amount, push)
	bandage = maxi(bandage - 1, 0)
	if _stance > 0.0 and _counter_wait <= 0.0 and is_able():
		_counter()
	var is_dead := super(amount, push)
	if _care > 0.0 and not is_dead:
		_care_hits += 1
		if _care_hits >= Balance.PAIR_CARE_HITS:
			_care = 0.0
			(partner() as BossCeres).give_in()
	return is_dead


# --- 체력에 따라 ---

func _use_gimmick() -> bool:
	var mate := partner()
	if not _has_treated and total_ratio() < Balance.PAIR_TREAT_LINE:
		_has_treated = true
		_treat()
		return true
	if mate and mate.is_able() and _joint and not _has_memory and total_ratio() < Balance.PAIR_MEMORY_LINE:
		_has_memory = true
		clear_fields()
		mate.give_up()
		_joint.remember()
		return true
	return false


## 야전 치료: 아야오를 부르고, 시간이 지나면 살아 있는 아야오마다 둘이 회복한다.
func _treat() -> void:
	noted.emit("야전 치료")
	_motion.strike("bell")
	var spots: Array[Vector2] = []
	var inner := _area.grow(-24.0)
	var turn := randf() * TAU
	for i in Balance.PAIR_TREAT_MOBS:
		spots.append((_player.position + Vector2.from_angle(turn + TAU * i / Balance.PAIR_TREAT_MOBS) * 96.0).clamp(inner.position, inner.end))
	called.emit(spots)
	_treat_left = Balance.PAIR_TREAT_TIME
	_busy = maxf(_busy, 0.6)


func _step_treat(delta: float) -> void:
	if _treat_left <= 0.0:
		return
	_treat_left -= delta
	if _treat_left > 0.0:
		return
	var count := patients.filter(func(mob): return is_instance_valid(mob) and mob.hp > 0.0).size()
	if count == 0:
		return
	for person: WernaPair in [self, partner()]:
		if person and person.hp > 0.0:
			person.mend(Balance.PAIR_TREAT_HEAL * count)
			_effects.play("heal", person.position + CHEST)


## 제복 차림으로 바뀌고 회복을 멈춘다.
func _on_second() -> void:
	_sprite.texture = UNIFORM
	_motion.texture = UNIFORM_MOVES
	bandage = 0
	noted.emit("베르나 디 바르하이트")
	flashed.emit(GOLD, 0.3, 0.3)


func on_left_alone() -> void:
	super()
	_care = 0.0
	skill_interval *= Balance.MEDIC_ALONE_INTERVAL
	if not second:
		second = true
		_on_second()


# --- 둘이 함께 ---

func has_joint() -> bool:
	return _joint != null and _care <= 0.0


func joint(_mate: OfficeBoss) -> float:
	return _joint.start()


# --- 극복의 시련 ---

## 살리는 손: 쓰러진 세레스를 치료한다. 그동안 다른 기술은 쓰지 않는다.
func start_care() -> void:
	_stop()
	clear_fields()
	_care = Balance.PAIR_CARE_TIME
	_care_hits = 0
	noted.emit("살리는 손")


func _step_care(delta: float) -> void:
	if _care <= 0.0:
		return
	var mate := partner() as BossCeres
	_care -= delta
	_busy = 0.1
	position = position.move_toward(mate.position + Vector2(-26 if position.x < mate.position.x else 26, 2), 260.0 * delta)
	if _care <= 0.0:
		_effects.play("heal", mate.position + CHEST, 0.0, 1.4)
		mate.rise()


## 성광소야곡: 별 넷과 둘의 보호막이 번갈아 온다. 마주하기와 살리는 손 동안에는 멈춘다.
func _step_song(delta: float) -> void:
	_has_song = _has_song or trial and total_ratio() < Balance.PAIR_SONG_LINE
	if not _has_song or _care > 0.0 or in_gimmick or _joint and _joint.is_facing():
		return
	_song_wait -= delta
	if _song_wait > 0.0:
		return
	_song_wait += Balance.PAIR_SONG_TIME
	if _is_shield_beat:
		for person: WernaPair in [self, partner()]:
			if person:
				person.raise_shield(Balance.PAIR_SONG_SHIELD, Balance.PAIR_SONG_TIME)
	else:
		noted.emit("성광소야곡")
		_drop_stars()
	_is_shield_beat = not _is_shield_beat


func _drop_stars() -> void:
	var turn := randf() * TAU
	for i in Balance.PAIR_STARS:
		var at := _player.position + (Vector2.ZERO if i == 0 else Vector2.from_angle(turn + TAU * i / (Balance.PAIR_STARS - 1)) * 82.0)
		_warn_circle(at, Balance.PAIR_STAR_RADIUS, Balance.PAIR_STAR_TIME, Balance.PAIR_STAR_POWER, func(): _effects.play("star_fall", at))


# --- 정리와 그리기 ---

func _stop() -> void:
	super()
	_stance = 0.0


func _leave() -> void:
	super()
	clear_fields()
	for mob in patients:
		if is_instance_valid(mob):
			mob.gone = true
	patients.clear()


## 머리 위에 감긴 붕대와, 반격 자세의 금빛 바늘
func _draw_over() -> void:
	super()
	var width := Werna.BANDAGE_ICON.get_width() + 1.0
	for i in bandage:
		_over.draw_texture(Werna.BANDAGE_ICON, (Vector2(-width * bandage / 2.0 + width * i, -78)).round())
	if _stance > 0.0:
		var top := Vector2(0, -88 + roundf(sin(_time * 8.0) * 2.0))
		_over.draw_rect(Rect2(top + Vector2(-2, -13), Vector2(5, 5)), THREAD)
		_over.draw_rect(Rect2(top + Vector2(-1, -12), Vector2(3, 3)), Color("8a5a1c"))
		_over.draw_rect(Rect2(top + Vector2(-1, -8), Vector2(3, 10)), GOLD)
		_over.draw_rect(Rect2(top + Vector2(0, 2), Vector2(1, 5)), THREAD)

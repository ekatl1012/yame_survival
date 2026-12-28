class_name BossRiche
extends OfficeBoss
## 리케 옐바냐: 맞을 때마다 스탯과 아이템을 빼앗아 강해지고, 훔치면 달아나고, 훔친 것을 자랑한다.
## 치기 직전에 방긋 웃으면 가짜 공격이다. 빼앗기, 자물쇠, 칸 바꿔치기, 미끼는 맞은 사람의 화면에서 Riche가 셈한다.

signal shaken(power: float)
signal vanished
signal returned

static var MOVES: Texture2D:
	get: return MoveSheets.take("res://assets/sprites/move_riche.png")
const SMILES := "res://assets/sprites/riche_fake.png"
const SMILE_ROWS: Array[String] = ["smash", "sweep", "pendant", "knowledge"]
const KEYHOLE := preload("res://assets/effects/ric_keyhole.png")
const DARK := Color(0.95, 0.72, 0.62) ## 내 열쇠와 헷갈리지 않게 붉게 물들인다.

var stolen: Array = [] ## 빼앗은 아이템의 id
var taken := 0 ## 빼앗은 스탯의 합
var walled: Callable ## 그 자리를 구조물이 막고 있는지. Game이 채운다.

var _flee := 0.0 ## 훔치고 튀기
var _flee_hits := 0
var _daze := 0.0 ## 멈춰 있는 시간
var _is_foggy := false ## 기억이 흐려져 더 아프게 맞는다.
var _boast := 0.0 ## 자랑하기
var _boast_wait := Balance.RIC_BOSS_BOAST_EVERY
var _shield := 0.0
var _shield_most := 1.0
var _bait_wait := Balance.RIC_BOSS_BAIT_EVERY
var _hide := 0.0 ## 퀴네에
var _hide_wait := Balance.RIC_BOSS_KYNEE_EVERY
var _zone_wait := 0.0
var _must_hide := false
var _was_fake := false
var _smile := -1 ## 웃는 그림의 줄. 웃지 않으면 -1
var _marks: Array = [] ## 열쇠 구멍 무늬가 놓인 자리
var _shade: Sprite2D
var _face := Sprite2D.new()
var _trophy := Sprite2D.new() ## 머리 위에 띄운 아이템
var _ring := Sprite2D.new()
var _top := Node2D.new()


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	_shade = get_child(0)
	_skills = [_smash, _sweep, _pendant, _knowledge]
	_set_motion(MOVES, BossMotion.ROWS.riche)
	_face.texture = load(SMILES)
	_face.hframes = 2
	_face.vframes = SMILE_ROWS.size()
	_face.offset = Vector2(0, BossMotion.FOOT - _face.texture.get_height() / float(_face.vframes) / 2.0)
	_trophy.texture = Items.icon(Items.find("kynee_eye"))
	_trophy.position = Vector2(0, -62)
	_ring.texture = load("res://assets/effects/ric_shield.png")
	_ring.hframes = 4
	_ring.position = Vector2(0, -20)
	for part: Sprite2D in [_face, _trophy, _ring]:
		part.visible = false
		add_child(part)
	_top.top_level = true
	_top.z_index = 2
	_top.draw.connect(_draw_top)
	add_child(_top)


func status() -> String:
	if _shield > 0.0:
		return "보호막 %d%%" % ceili(_shield / _shield_most * 100.0)
	if _flee > 0.0:
		return "도망 %d초" % ceili(_flee)
	return "멈춤 %d초" % ceili(_daze) if _daze > 0.0 else "빼앗은 스탯 %d" % taken if taken > 0 else ""


func status_icon() -> String:
	return "ric_loot"


func pips() -> Vector2i:
	var most: int = Balance.RIC_BOSS_ITEM_MAX.y if trial else Balance.RIC_BOSS_ITEM_MAX.x
	return Vector2i(mini(stolen.size(), most), most)


## 빼앗은 만큼 아프다.
func _against(_fighter: Fighter) -> float:
	return 1.0 + minf(stolen.size() * Balance.RIC_BOSS_MIGHT_ITEM + taken * Balance.RIC_BOSS_MIGHT_STAT, Balance.RIC_BOSS_MIGHT_MAX)


func reduce(amount: float) -> float:
	amount = super(amount)
	if _flee > 0.0:
		amount *= Balance.RIC_BOSS_FLEE_TAKEN
	return amount * (1.0 + Balance.RIC_BOSS_DAZE_TAKEN) if _daze > 0.0 and _is_foggy else amount


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	if _flee > 0.0 and not is_casting() and is_able(): # 달아나는 쪽을 본다.
		_sprite.flip_h = _player.position.x > position.x
		_motion.flip_h = _sprite.flip_h
	_show_body()
	_ring.frame = int(_time * 8.0) % 4
	_trophy.offset.y = roundf(sin(_time * 4.0) * 1.5)
	_top.queue_redraw()


## 다른 사람의 화면
func hold(_me: Player, _delta: float) -> void:
	_top.queue_redraw()


func _show_body() -> void:
	var is_smiling := _smile >= 0 and _motion.visible and not is_unseen()
	_face.visible = is_smiling
	if is_smiling:
		_face.flip_h = _motion.flip_h
		_face.modulate = _motion.modulate
		_face.frame_coords = Vector2i(int(_time * 9.0) % 2, _smile)
	_motion.self_modulate.a = 0.0 if is_smiling or is_unseen() else 1.0
	_shade.visible = not is_unseen()
	_trophy.visible = _boast > 0.0
	_ring.visible = _shield > 0.0


func figure() -> Array[Sprite2D]:
	if is_unseen():
		return []
	return [_face] if _face.visible else super()


func is_unseen() -> bool:
	return _hide > 0.0


func _passive_step(delta: float) -> void:
	if trial: # 시련에서 빨라지는 것은 기믹이 돌아오는 때뿐이다.
		var hurry: float = Trials.boss("hurry")
		_boast_wait -= delta
		_bait_wait -= delta
		_hide_wait -= delta
		delta /= hurry
	else:
		_boast_wait -= delta
		_bait_wait -= delta
		_hide_wait -= delta
	if _hide > 0.0:
		_step_hide(delta)
		return
	if _daze > 0.0:
		_daze -= delta
		_busy = maxf(_busy, 0.05)
		if _daze <= 0.0:
			_is_foggy = false
			_busy = 0.0
			_motion.stop()
		return
	if _boast > 0.0:
		_boast -= delta
		_busy = maxf(_busy, 0.05)
		if _boast <= 0.0:
			hp = minf(hp + max_hp * Balance.RIC_BOSS_BOAST_HEAL, max_hp)
			_end_boast()
		return
	if _flee > 0.0 and not is_casting():
		_flee -= delta
		_wait = maxf(_wait, 0.3)
	if _bait_wait <= 0.0:
		_bait_wait = Balance.RIC_BOSS_BAIT_EVERY
		noted.emit("미끼 아이템")
		for person in _player.people():
			if not person.dead:
				person.riche.drop_bait(_scatter(person.position, 1)[0], trial)


## 체력이 낮을수록 빨라진다.
func stride() -> float:
	var most: float = Balance.RIC_BOSS_HASTE.y if trial else Balance.RIC_BOSS_HASTE.x
	return super() * (1.0 + most * (1.0 - clampf(hp / max_hp, 0.0, 1.0)))


func _walk(delta: float) -> bool:
	if _flee <= 0.0:
		return super(delta)
	var best := position
	var far := -INF
	for i in 16: # 구석에 몰리면 벽을 따라 빠져나간다.
		var way := Vector2.from_angle(TAU * i / 16.0)
		var at := _inside(position + way * 40.0)
		var score := at.distance_to(_player.position) + position.distance_to(at) * 0.6
		if score > far and not _is_walled(at):
			far = score
			best = at
	position = position.move_toward(best, WALK_SPEED * Balance.RIC_BOSS_FLEE_SPEED * stride() * delta)
	return true


func _inside(at: Vector2) -> Vector2:
	return at.clamp(_area.position + Vector2(20, 30), _area.end - Vector2(20, 8))


func _is_walled(at: Vector2) -> bool:
	return walled.is_valid() and walled.call(at)


## around의 둘레에서 서로 떨어진 자리 count곳
func _scatter(around: Vector2, count: int) -> Array:
	var list := []
	for turn in 60:
		var at := _inside(around + Vector2.from_angle(randf() * TAU) * randf_range(46.0, 96.0)).round()
		if at.distance_to(around) > 30.0 and not _is_walled(at) and list.all(func(other): return other.distance_to(at) > 30.0):
			list.append(at)
			if list.size() == count:
				return list
	while list.size() < count:
		list.append(_inside(around + Vector2.from_angle(TAU * list.size() / count) * 60.0).round())
	return list


# --- 빼앗기 ---

func _rob(fighter: Fighter) -> void:
	if fighter is Player:
		fighter.riche.rob(trial)


## 맞은 사람이 무엇을 빼앗겼는지 알려 왔다.
func riche_took(item: String, amount: int) -> void:
	taken += clampi(amount, 0, 6)
	if item == "" or not Items.ICONS.has(item):
		return
	stolen.append(item)
	_trophy.texture = Items.ICONS[item]
	if is_able() and _daze <= 0.0 and _boast <= 0.0 and _hide <= 0.0:
		noted.emit("훔치고 튀기")
		_flee = Balance.RIC_BOSS_FLEE
		_flee_hits = 0


# --- 맞을 때 ---

func hit(amount: float, push: Vector2) -> bool:
	if is_unseen():
		return false
	if _flee > 0.0 and not is_casting():
		_flee_hits += 1
		if _flee_hits >= Balance.RIC_BOSS_FLEE_HITS:
			_stop()
			_stand_still(Balance.RIC_BOSS_DAZE, false)
	return super(amount, push)


func lose(amount: float) -> bool:
	if is_unseen():
		return false
	if _shield > 0.0:
		_shield -= amount
		if _shield > 0.0:
			return false
		amount = -_shield
		_end_boast()
		shaken.emit(2.0)
	return super(amount)


## time초 동안 멈춘다. is_foggy면 기억이 흐려져 더 아프게 맞는다.
func _stand_still(time: float, is_foggy: bool) -> void:
	_daze = time
	_is_foggy = is_foggy
	_busy = time
	_motion.play("daze", 0.8)


func _on_second() -> void:
	_must_hide = true
	_skills.append(_pendant)


func _stop() -> void:
	super()
	_smile = -1
	_marks.clear()
	_flee = 0.0
	_daze = 0.0
	_is_foggy = false
	_boast = 0.0
	_shield = 0.0
	if _hide > 0.0:
		_hide = 0.0
		returned.emit()


# --- 기믹 ---

func _use_gimmick() -> bool:
	if _must_hide or _hide_wait <= 0.0:
		_kynee()
	elif _boast_wait <= 0.0:
		_show_off()
	else:
		return false
	return true


func _show_off() -> void:
	noted.emit("자랑하기")
	_boast_wait = Balance.RIC_BOSS_BOAST_EVERY
	_boast = Balance.RIC_BOSS_BOAST
	_busy = _boast
	_shield = max_hp * Balance.RIC_BOSS_BOAST_SHIELD
	_shield_most = _shield
	_motion.play("boast", 1.0, 6, true)


func _end_boast() -> void:
	_boast = 0.0
	_shield = 0.0
	_busy = 0.0
	_motion.stop()


## 퀴네에: 사라져 있는 동안 붉은 자리가 여럿 뜬다. 열쇠 구멍이 있는 것만 진짜다.
func _kynee() -> void:
	noted.emit("퀴네에")
	_must_hide = false
	_hide_wait = Balance.RIC_BOSS_KYNEE_EVERY
	_effects.play_behind("kynee", position + Vector2(0, -58), 1.25)
	_flee = 0.0
	_hide = Balance.RIC_BOSS_KYNEE
	_zone_wait = 0.4
	_busy = 0.1
	vanished.emit()


func _step_hide(delta: float) -> void:
	_hide -= delta
	_busy = maxf(_busy, 0.05)
	_zone_wait -= delta
	if _hide <= 0.0:
		_marks.clear()
		position = _behind(56.0)
		_was = position
		_effects.play_behind("kynee", position + Vector2(0, -58), 1.25, true)
		_busy = 0.0
		returned.emit()
		if trial:
			_sweep()
		return
	if _zone_wait > 0.0 or _hide < Balance.RIC_BOSS_KYNEE_TIME * tempo + 0.1:
		return
	_zone_wait = Balance.RIC_BOSS_KYNEE_GAP
	var count: int = Balance.RIC_BOSS_KYNEE_ZONES.y if trial else Balance.RIC_BOSS_KYNEE_ZONES.x
	var spots := [_player.position.round()] + _scatter(_player.position, count - 1)
	var real: Vector2 = spots.pick_random()
	_marks.append(real)
	for at: Vector2 in spots:
		if at != real:
			danger.warn_shape(self, DangerShape.circle(at, Balance.RIC_BOSS_KYNEE_RADIUS), Balance.RIC_BOSS_KYNEE_TIME * tempo, func(_fighters): pass)
	_warn(DangerShape.circle(real, Balance.RIC_BOSS_KYNEE_RADIUS), Balance.RIC_BOSS_KYNEE_TIME, Balance.RIC_BOSS_KYNEE_POWER, func():
		_marks.erase(real)
		_effects.play("ric_pendant", real, 0.0, Balance.RIC_BOSS_KYNEE_RADIUS / RicheSkills.PENDANT_DRAWN, false, false, DARK)
		shaken.emit(2.0), _rob)


## 플레이어의 등 뒤로 far만큼 떨어진 자리
func _behind(far: float) -> Vector2:
	var way := _player.facing if _player.facing != Vector2.ZERO else Vector2.DOWN
	for turn: float in [0.0, 0.6, -0.6, 1.2, -1.2, 2.0, -2.0, PI]:
		var at := _inside(_player.position - way.rotated(turn) * far)
		if not _is_walled(at) and at.distance_to(_player.position) > far * 0.6:
			return at
	return position


func _draw_top() -> void:
	for at: Vector2 in _marks:
		_top.draw_texture(KEYHOLE, (at - KEYHOLE.get_size() / 2.0).round())


# --- 기술 ---

## 이번 공격이 가짜인지. 두 번 이어 속이지는 않는다.
func _tricks() -> bool:
	_was_fake = not _was_fake and randf() < (Balance.RIC_BOSS_FAKE.y if trial else Balance.RIC_BOSS_FAKE.x)
	return _was_fake


## time초 뒤에 떨어질 것처럼 보이다가, 웃으며 거두고 then을 부른다.
func _feign(move: String, shape: DangerShape, time: float, then: Callable) -> void:
	danger.warn_shape(self, shape, time * tempo + 1.0, func(_fighters): pass)
	danger.zones[-1].total = time * tempo # 거두기 직전까지 차오른다.
	danger.zones[-1].left = time * tempo + 0.02
	_after(time - Balance.RIC_BOSS_SMILE, func(): _smile = SMILE_ROWS.find(move))
	_after(time - 0.03, func():
		danger.clear(self)
		then.call())


## 바뀐 공격의 예고 시간. 시련에서도 비켜설 틈은 남긴다.
func _late(time: float) -> float:
	return maxf(time, Balance.RIC_BOSS_LEAST / tempo)


## 열쇠 내려치기: 앞을 길게 내려찍는다. 가짜면 든 채로 버티다가 한 박자 늦게 친다.
func _smash() -> void:
	noted.emit("열쇠 내려치기")
	var from := position
	var way := _aim()
	var to := from + way * Balance.RIC_BOSS_SMASH.x
	var shape := DangerShape.line(from, to, Balance.RIC_BOSS_SMASH.y)
	var land := func():
		_smile = -1
		_effects.line(from + CHEST * 0.5, way, Balance.RIC_BOSS_SMASH.x, Riche.LIGHT)
		_effects.play("ric_smash", from.lerp(to, 0.45) + CHEST * 0.5, way.angle(), 1.7, false, way.x < 0.0, DARK)
		shaken.emit(3.0)
	var time := Balance.RIC_BOSS_SMASH_TIME
	if not _tricks():
		_act("smash", time)
		_warn(shape, time, Balance.RIC_BOSS_SMASH_POWER, land, _rob)
		return
	_act("smash", time + _late(Balance.RIC_BOSS_SMASH_HOLD))
	_feign("smash", shape, time, func():
		_warn(shape, _late(Balance.RIC_BOSS_SMASH_HOLD), Balance.RIC_BOSS_SMASH_POWER, land, _rob))


## 열쇠 휩쓸기: 넓은 반원. 맞으면 칸이 잠긴다. 가짜면 반대쪽을 친다.
func _sweep() -> void:
	noted.emit("열쇠 휩쓸기")
	var way := _aim()
	var time := Balance.RIC_BOSS_SWEEP_TIME
	if not _tricks():
		_act("sweep", time)
		_sweep_at(way, time)
		return
	_act("sweep", time + _late(Balance.RIC_BOSS_SWEEP_BACK))
	_feign("sweep", _half(way), time, func():
		_sprite.flip_h = not _sprite.flip_h
		_sweep_at(-way, _late(Balance.RIC_BOSS_SWEEP_BACK)))


func _half(way: Vector2) -> DangerShape:
	return DangerShape.arc(position, way, Balance.RIC_BOSS_SWEEP.x, deg_to_rad(Balance.RIC_BOSS_SWEEP.y))


func _sweep_at(way: Vector2, time: float) -> void:
	var from := position
	_warn(_half(way), time, Balance.RIC_BOSS_SWEEP_POWER, func():
		_smile = -1
		_effects.play("ric_sweep", from + CHEST * 0.5, way.angle(), Balance.RIC_BOSS_SWEEP.x / RicheSkills.SWEEP_DRAWN, false, way.x < 0.0, DARK)
		shaken.emit(2.5), func(fighter: Fighter):
			_rob(fighter)
			if fighter is Player:
				fighter.riche.lock(_scatter(fighter.position, Balance.RIC_BOSS_KEYS.y if trial else Balance.RIC_BOSS_KEYS.x), trial))


## 열쇠파 펜던트: 세 번 이어 내려찍고 기억이 흐려진다. 가짜면 마지막이 휩쓸기로 바뀌고 멈추지 않는다.
func _pendant() -> void:
	noted.emit("열쇠파 펜던트")
	_slam(0, _tricks())


func _slam(turn: int, is_fake: bool) -> void:
	var time := Balance.RIC_BOSS_PENDANT_TIME
	var gap := position.distance_to(_player.position)
	if turn > 0 and gap > Balance.RIC_BOSS_PENDANT.x + 12.0: # 따라붙으며 친다.
		_dash(_player.position - _aim() * Balance.RIC_BOSS_PENDANT.x, 420.0)
	var to := _inside(_player.position - _aim() * Balance.RIC_BOSS_PENDANT.x) if turn > 0 and gap > Balance.RIC_BOSS_PENDANT.x + 12.0 else position
	var at := to + _aim() * Balance.RIC_BOSS_PENDANT.x
	var shape := DangerShape.circle(at, Balance.RIC_BOSS_PENDANT.y)
	if turn == 2 and is_fake:
		_act("pendant", time + _late(Balance.RIC_BOSS_SWEEP_BACK))
		_feign("pendant", shape, time, func():
			_smile = SMILE_ROWS.find("sweep")
			_act("sweep", _late(Balance.RIC_BOSS_SWEEP_BACK))
			_sweep_at(_aim(), _late(Balance.RIC_BOSS_SWEEP_BACK)))
		return
	_act("pendant2" if turn == 1 else "pendant", time)
	_warn(shape, time, Balance.RIC_BOSS_PENDANT_POWER, func():
		_effects.play("ric_pendant", at, 0.0, Balance.RIC_BOSS_PENDANT.y / RicheSkills.PENDANT_DRAWN, false, false, DARK)
		shaken.emit(2.5)
		if turn < 2:
			_after(0.2, _slam.bind(turn + 1, is_fake))
		else:
			_after(0.3, _stand_still.bind(Balance.RIC_BOSS_DAZE, true)), _rob)


## 지식을 담아: 아주 큰 원. 체력이 절반 아래면 칸이 뒤바뀐다. 가짜면 사라졌다가 등 뒤에서 친다.
func _knowledge() -> void:
	noted.emit("지식을 담아")
	var time := Balance.RIC_BOSS_KNOW_TIME
	var at := position + _aim() * Balance.RIC_BOSS_KNOW.x
	_act("knowledge", time)
	if not _tricks():
		_know_at(at, Balance.RIC_BOSS_KNOW.y, time)
		return
	_feign("knowledge", DangerShape.circle(at, Balance.RIC_BOSS_KNOW.y), time, func():
		_smile = -1
		_effects.play_behind("kynee", position + Vector2(0, -58), 1.25)
		position = _behind(46.0)
		_was = position
		_sprite.flip_h = _player.position.x < position.x
		var late := _late(Balance.RIC_BOSS_KNOW_BACK.y)
		_act("knowledge", late)
		_know_at(position + _aim() * 30.0, Balance.RIC_BOSS_KNOW_BACK.x, late))


func _know_at(at: Vector2, radius: float, time: float) -> void:
	_warn(DangerShape.circle(at, radius), time, Balance.RIC_BOSS_KNOW_POWER, func():
		_effects.play("ric_knowledge", at, 0.0, radius / RicheSkills.KNOW_DRAWN, false, false, DARK)
		shaken.emit(6.0), func(fighter: Fighter):
			_rob(fighter)
			if second and fighter is Player:
				fighter.riche.shuffle())

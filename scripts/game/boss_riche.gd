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
enum Cups { NONE, SHOW, MIX, PICK, OPEN } ## 열쇠 구멍 야바위의 차례: 열쇠를 보여 주고, 뒤섞고, 고르게 하고, 답을 보인다.
enum Dodge { NONE, SLIP, HIDE }
const DARK := Color(0.95, 0.72, 0.62) ## 내 열쇠와 헷갈리지 않게 붉게 물들인다.

var stolen: Array = [] ## 빼앗은 아이템의 id
var taken := 0 ## 빼앗은 스탯의 합
var walled: Callable ## 그 자리를 구조물이 막고 있는지. Game이 채운다.

var thefts := 0 ## 스탯을 빼앗은 횟수
var phase := Cups.NONE
var phase_left := 0.0
var phase_total := 1.0
var middle := Vector2.ZERO ## 열쇠 구멍들의 가운데
var holes: Array = [] ## 열쇠 구멍들의 자리
var real := 0 ## 열쇠가 든 구멍

var _swaps := 0 ## 남은 뒤섞기
var _paths: Array = [] ## 지금 자리를 바꾸는 구멍들 [번호, 떠난 자리, 갈 자리]
var _flee := 0.0 ## 훔치고 튀기
var _flee_hits := 0
var _litter_wait := 0.0 ## 가짜 열쇠 흘리기
var _daze := 0.0 ## 멈춰 있는 시간
var _is_foggy := false ## 기억이 흐려져 더 아프게 맞는다.
var _boast := 0.0 ## 자랑하기
var _boast_hit := 0.0 ## 자랑하는 동안 다음에 둘레를 칠 때까지
var _boast_wait := Balance.RIC_BOSS_BOAST_EVERY
var _shield := 0.0
var _shield_most := 1.0
var _finds := {} ## 사람 -> 바닥에 떨어진 그 사람의 아이템 가운데 가장 가까운 자리
var _missed: Array[Vector2] = [] ## 닿지 못해 단념한 자리
var _fetch := Vector2.INF ## 주우러 가는 자리
var _fetch_left := 0.0
var _crow := 0.0 ## 주운 것을 잠깐 자랑한다.
var _bait_wait := Balance.RIC_BOSS_BAIT_EVERY
var _hide := 0.0 ## 퀴네에
var _cups_wait := Balance.RIC_BOSS_CUPS_EVERY ## 열쇠 구멍 야바위
var _must_deal := false
var _must_daze := false ## 모두 열쇠를 찾았다.
var _was_fake := false
var _smile := -1 ## 웃는 그림의 줄. 웃지 않으면 -1
var _shade: Sprite2D
var _face := Sprite2D.new()
var _trophy := Sprite2D.new() ## 머리 위에 띄운 아이템
var _ring := Sprite2D.new()


func _init(kind: String, wave: int) -> void:
	super(kind, wave)
	if Party.is_on():
		max_hp *= Balance.RIC_BOSS_PARTY_HP
		hp = max_hp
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


func status() -> String:
	if _shield > 0.0:
		return "보호막 %d%%" % ceili(_shield / _shield_most * 100.0)
	if _flee > 0.0:
		return "도망 %d초" % ceili(_flee)
	if _daze > 0.0:
		return "멈춤 %d초" % ceili(_daze)
	return "빼앗은 아이템 %d, 스탯 %d" % [stolen.size(), taken] if taken > 0 or not stolen.is_empty() else ""


func status_icon() -> String:
	return "ric_loot"


## 빼앗은 만큼 아프다.
func _against(_fighter: Fighter) -> float:
	return 1.0 + minf(stolen.size() * Balance.RIC_BOSS_MIGHT_ITEM + thefts * Balance.RIC_BOSS_MIGHT_STAT, Balance.RIC_BOSS_MIGHT_MAX)


func reduce(amount: float) -> float:
	amount = super(amount)
	if _flee > 0.0:
		amount *= Balance.RIC_BOSS_FLEE_TAKEN
	return amount * (1.0 + Balance.RIC_BOSS_DAZE_TAKEN) if _daze > 0.0 and _is_foggy else amount


func step(delta: float, alone: bool) -> void:
	super(delta, alone)
	var is_fetching := _fetch != Vector2.INF
	if (is_fetching or _flee > 0.0) and not is_casting() and is_able(): # 주우러 가거나 달아나는 쪽을 본다.
		_sprite.flip_h = _fetch.x < position.x if is_fetching else _player.position.x > position.x
		_motion.flip_h = _sprite.flip_h
	_show_body()
	_ring.frame = int(_time * 8.0) % 4
	_trophy.offset.y = roundf(sin(_time * 4.0) * 1.5)


func _show_body() -> void:
	var is_smiling := _smile >= 0 and _motion.visible and not is_unseen()
	_face.visible = is_smiling
	if is_smiling:
		_face.flip_h = _motion.flip_h
		_face.modulate = _motion.modulate
		_face.frame_coords = Vector2i(int(_time * 9.0) % 2, _smile)
	_motion.self_modulate.a = 0.0 if is_smiling or is_unseen() else 1.0
	_shade.visible = not is_unseen()
	_trophy.visible = _boast > 0.0 or _crow > 0.0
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
		_cups_wait -= delta
		delta /= hurry
	else:
		_boast_wait -= delta
		_bait_wait -= delta
		_cups_wait -= delta
	if phase != Cups.NONE:
		_step_cups(delta)
		return
	if _hide > 0.0:
		_hide -= delta
		_busy = maxf(_busy, 0.05)
		if _hide <= 0.0:
			_ambush()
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
		_step_boast(delta)
		if _boast <= 0.0:
			recover(max_hp * (Balance.RIC_BOSS_PARTY_BOAST_HEAL if Party.is_on() else Balance.RIC_BOSS_BOAST_HEAL))
			_end_boast()
			_knowledge()
		return
	if _crow > 0.0:
		_crow -= delta
		_busy = maxf(_busy, 0.05)
		if _crow <= 0.0:
			_busy = 0.0
			_motion.stop()
		return
	if _step_fetch(delta):
		return
	if _flee > 0.0 and not is_casting():
		_flee -= delta
		_wait = maxf(_wait, 0.3)
		_litter_wait -= delta
		if _litter_wait <= 0.0:
			_litter_wait = Balance.RIC_BOSS_LITTER_GAP
			for person in _player.people():
				if not person.dead:
					person.riche.litter(position.round(), trial)
	if _bait_wait <= 0.0:
		_bait_wait = Balance.RIC_BOSS_BAIT_EVERY
		noted.emit("미끼 아이템")
		for person in _player.people():
			if not person.dead:
				person.riche.drop_bait(scatter(person.position, 1)[0], trial)


## 체력이 낮을수록 빨라진다.
func stride() -> float:
	var most: float = Balance.RIC_BOSS_HASTE.y if trial else Balance.RIC_BOSS_HASTE.x
	return super() * (1.0 + most * (1.0 - clampf(hp / max_hp, 0.0, 1.0)))


func _walk(delta: float) -> bool:
	if _fetch != Vector2.INF:
		position = position.move_toward(_fetch, WALK_SPEED * Balance.RIC_BOSS_FETCH_SPEED * stride() * delta)
		return true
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
func scatter(around: Vector2, count: int) -> Array:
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
	taken += maxi(amount, 0)
	thefts += 1 if amount > 0 else 0
	if item == "" or not Items.ICONS.has(item):
		return
	stolen.append(item)
	_trophy.texture = Items.ICONS[item]
	if is_able() and _daze <= 0.0 and _boast <= 0.0 and _hide <= 0.0:
		noted.emit("훔치고 튀기")
		_flee = Balance.RIC_BOSS_FLEE
		_flee_hits = 0
		_litter_wait = Balance.RIC_BOSS_LITTER_GAP


# --- 줍기 ---

## 그 자리의 아이템을 주우러 갈 수 있는지
func can_reach(at: Vector2) -> bool:
	return _inside(at).distance_to(at) < 12.0 and not _is_walled(at) and at not in _missed


## 그 사람의 화면에서 아이템이 떨어져 있는 자리. 없으면 Vector2.INF
func riche_sees(at: Vector2) -> void:
	if at == Vector2.INF:
		_finds.erase(_player)
	else:
		_finds[_player] = at


## 주웠다. 머리 위에 띄우고 잠깐 자랑한다.
func riche_got(item: String) -> void:
	stolen.append(item)
	if Items.ICONS.has(item):
		_trophy.texture = Items.ICONS[item]
	if is_unseen() or _daze > 0.0 or _boast > 0.0 or not is_able():
		return
	noted.emit("주웠다!")
	_crow = Balance.RIC_BOSS_CROW
	_busy = _crow
	_motion.play("boast", 1.0, 6, true)


## 떨어진 아이템이 보이면 하던 공격을 거두고 주우러 간다. 가는 중이면 true
func _step_fetch(delta: float) -> bool:
	var owner_of: Player = null
	for person: Variant in _finds.keys():
		if not is_instance_valid(person) or not can_reach(_finds[person]):
			_finds.erase(person)
		elif owner_of == null or _finds[person].distance_to(position) < _finds[owner_of].distance_to(position):
			owner_of = person
	if owner_of == null:
		_fetch = Vector2.INF
		return false
	if _fetch == Vector2.INF:
		_stop()
		noted.emit("떨어진 아이템")
	if _fetch != _finds[owner_of]:
		_fetch = _finds[owner_of]
		_fetch_left = Balance.RIC_BOSS_FETCH_TIME
	_busy = 0.0
	_wait = maxf(_wait, 0.3)
	_fetch_left -= delta
	if position.distance_to(_fetch) <= 6.0:
		_finds.erase(owner_of)
		owner_of.riche.pick_up(_fetch)
		_fetch = Vector2.INF
	elif _fetch_left <= 0.0:
		_missed.append(_fetch)
	return true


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
	_must_deal = true
	_skills.append(_pendant)


func _stop() -> void:
	super()
	_smile = -1
	phase = Cups.NONE
	holes.clear()
	_flee = 0.0
	_fetch = Vector2.INF
	_crow = 0.0
	_daze = 0.0
	_is_foggy = false
	_boast = 0.0
	_shield = 0.0
	if _hide > 0.0:
		_hide = 0.0
		returned.emit()


# --- 기믹 ---

func _use_gimmick() -> bool:
	if _must_deal or _cups_wait <= 0.0:
		_deal()
	elif _boast_wait <= 0.0:
		_show_off()
	else:
		return false
	return true


func _show_off() -> void:
	noted.emit("자랑하기")
	_boast_wait = Balance.RIC_BOSS_BOAST_EVERY
	_boast = Balance.RIC_BOSS_BOAST
	_boast_hit = 0.5
	_busy = _boast
	_shield = max_hp * (Balance.RIC_BOSS_PARTY_BOAST_SHIELD if Party.is_on() else Balance.RIC_BOSS_BOAST_SHIELD)
	_shield_most = _shield
	_motion.play("boast", 1.0, 6, true)


## 자랑하는 동안에도 다가온 사람의 것을 노린다.
func _step_boast(delta: float) -> void:
	_boast_hit -= delta
	if _boast_hit > 0.0 or _boast < Balance.RIC_BOSS_BOAST_HIT.y * tempo + 0.1:
		return
	_boast_hit = Balance.RIC_BOSS_BOAST_GAP
	_strike_around(Balance.RIC_BOSS_BOAST_HIT, Balance.RIC_BOSS_BOAST_POWER)


## 둘레의 원을 친다. how는 반지름과 예고 시간
func _strike_around(how: Vector2, power: float) -> void:
	var at := position
	_warn(DangerShape.circle(at, how.x), _late(how.y), power, func():
		_smile = -1
		_effects.play("ric_pendant", at, 0.0, how.x / RicheSkills.PENDANT_DRAWN, false, false, DARK)
		shaken.emit(2.0), _rob)


func _end_boast() -> void:
	danger.clear(self)
	_boast = 0.0
	_shield = 0.0
	_busy = 0.0
	_motion.stop()


## 사라진다. time초 동안은 아무것도 맞지 않는다.
func _vanish(time: float) -> void:
	_stop()
	_effects.play_behind("kynee", position + Vector2(0, -58), 1.25)
	_hide = time
	_busy = 0.1
	vanished.emit()


func _reappear(at: Vector2) -> void:
	_hide = 0.0
	position = at
	_was = position
	_effects.play_behind("kynee", position + Vector2(0, -58), 1.25, true)
	_busy = 0.0
	returned.emit()


## 퀴네에: 사라졌다가 등 뒤에서 기습한다.
func _kynee() -> void:
	noted.emit("퀴네에")
	_vanish(Balance.RIC_BOSS_KYNEE)


func _ambush() -> void:
	_reappear(_behind(Balance.RIC_BOSS_AMBUSH.x))
	_sprite.flip_h = _player.position.x < position.x
	_motion.flip_h = _sprite.flip_h
	var time := _late(Balance.RIC_BOSS_AMBUSH_TIME)
	var at := position + _aim() * Balance.RIC_BOSS_AMBUSH.x
	_act("pendant", time)
	_warn(DangerShape.circle(at, Balance.RIC_BOSS_AMBUSH.y), time, Balance.RIC_BOSS_AMBUSH_POWER, func():
		_effects.play("ric_pendant", at, 0.0, Balance.RIC_BOSS_AMBUSH.y / RicheSkills.PENDANT_DRAWN, false, false, DARK)
		shaken.emit(3.0), _rob)


## 퀴네에: 맞을 때마다 가끔 피하고, 피한 뒤 가끔 사라진다. 멈춰 있을 때는 피하지 못한다.
func dodges() -> bool:
	var way := roll_dodge()
	if way == Dodge.HIDE:
		hide_away()
	return way != Dodge.NONE


## 다른 사람의 화면에서도 저마다 굴린다. 숨는 것은 방장이 한다.
func roll_dodge() -> Dodge:
	if is_unseen() or _daze > 0.0 or not is_able():
		return Dodge.NONE
	if randf() >= Balance.RIC_BOSS_DODGE:
		return Dodge.NONE
	return Dodge.HIDE if _boast <= 0.0 and randf() < Balance.RIC_BOSS_KYNEE_CHANCE else Dodge.SLIP


func hide_away() -> void:
	if not is_unseen() and _daze <= 0.0 and _boast <= 0.0 and is_able():
		_kynee()


## 열쇠 구멍 야바위: 화면이 검어지고 열쇠 구멍들이 뒤섞인다. 열쇠가 든 구멍 안에 선 사람만 무사하다.
func _deal() -> void:
	noted.emit("열쇠 구멍 야바위")
	_must_deal = false
	_cups_wait = Balance.RIC_BOSS_CUPS_EVERY
	_vanish(1.0)
	holes = _lay_holes(Balance.RIC_BOSS_CUPS.y if trial else Balance.RIC_BOSS_CUPS.x)
	real = randi() % holes.size()
	_swaps = Balance.RIC_BOSS_CUP_SWAPS.y if trial else Balance.RIC_BOSS_CUP_SWAPS.x
	_turn_to(Cups.SHOW, Balance.RIC_BOSS_CUP_SHOW)
	_pull_in()


## 노리는 사람의 둘레에 타원으로 늘어놓는다.
func _lay_holes(count: int) -> Array:
	var away := Balance.RIC_BOSS_CUP_AWAY
	var room := Rect2(_area.position + Vector2(20, 30) + away, (_area.size - Vector2(40, 38) - away * 2.0).max(Vector2.ZERO))
	var list := []
	for turn in 16: # 막힌 자리에 놓이면 돌려서 다시 놓는다.
		var tilt := PI / count if turn == 0 else randf() * TAU
		middle = (_player.position if turn < 8 else room.position + room.size * Vector2(randf(), randf())).clamp(room.position, room.end)
		list = range(count).map(func(i): return _inside(middle + Vector2.from_angle(tilt + TAU * i / count) * away).round())
		if not list.any(_is_walled):
			break
	return list


## 다인전: 화면은 구멍들의 가운데를 비추고 고를 시간은 짧으므로, 모두를 가운데의 같은 자리로 순간이동시킨다.
func _pull_in() -> void:
	var people := _player.people()
	if people.size() < 2:
		return
	for person in people:
		if not person.dead:
			person.riche.gather(middle)


func _turn_to(next: Cups, time: float) -> void:
	phase = next
	phase_left = time
	phase_total = time


func _step_cups(delta: float) -> void:
	_busy = maxf(_busy, 0.05)
	phase_left -= delta
	match phase:
		Cups.SHOW:
			if phase_left <= 0.0:
				_swap()
		Cups.MIX:
			_slide()
			if phase_left <= 0.0:
				if _swaps > 0:
					_swap()
				else:
					_ask_key()
		Cups.PICK:
			if phase_left < -0.5: # 예고가 다른 까닭으로 거둬졌다.
				_open([])
		_:
			if phase_left <= 0.0:
				_appear()


## 구멍 둘의 자리를 바꾼다. 체력이 절반 아래면 두 쌍을 한꺼번에 바꾼다.
func _swap() -> void:
	_swaps -= 1
	_paths.clear()
	var order := range(holes.size())
	order.shuffle()
	for i in (2 if second else 1):
		var a: int = order[i * 2]
		var b: int = order[i * 2 + 1]
		_paths.append([a, holes[a], holes[b]])
		_paths.append([b, holes[b], holes[a]])
	_turn_to(Cups.MIX, Balance.RIC_BOSS_CUP_TIME.y if trial else Balance.RIC_BOSS_CUP_TIME.x)


## 서로 비켜 가도록 둥글게 돈다.
func _slide() -> void:
	var share := smoothstep(0.0, 1.0, 1.0 - clampf(phase_left / phase_total, 0.0, 1.0))
	for path: Array in _paths:
		var middle: Vector2 = (path[1] + path[2]) / 2.0
		var arm: Vector2 = path[1] - middle
		holes[path[0]] = path[2] if share >= 1.0 else middle + arm * cos(PI * share) + arm.orthogonal() * 0.45 * sin(PI * share)


## 열쇠가 든 구멍 말고는 무대 전체를 친다.
func _ask_key() -> void:
	var time: float = Balance.RIC_BOSS_CUP_PICK.y if trial else Balance.RIC_BOSS_CUP_PICK.x
	_turn_to(Cups.PICK, time)
	danger.warn_shape(self, DangerShape.circle(_area.get_center().round(), _area.size.length() / 2.0 + 20.0), time, _open)


func _open(fighters: Array) -> void:
	if phase != Cups.PICK:
		return
	var at: Vector2 = holes[real]
	var wrong: Array[Fighter] = []
	wrong.assign(fighters.filter(func(one): return one is Player and one.position.distance_to(at) > Balance.RIC_BOSS_CUP_RADIUS))
	_must_daze = wrong.is_empty()
	_turn_to(Cups.OPEN, Balance.RIC_BOSS_CUP_OPEN)
	shaken.emit(4.0)
	_strike_down(wrong, Balance.RIC_BOSS_CUP_POWER, Callable(), func(fighter: Fighter):
		_rob(fighter)
		if fighter is Player: # 자물쇠
			fighter.riche.lock(scatter(fighter.position, Balance.RIC_BOSS_KEYS.y if trial else Balance.RIC_BOSS_KEYS.x), trial))


## 모두 맞혔으면 들켜서 멈춘 채로 나타난다.
func _appear() -> void:
	phase = Cups.NONE
	holes.clear()
	_reappear(_behind(56.0))
	if _must_daze:
		noted.emit("들켰다!")
		_stand_still(Balance.RIC_BOSS_DAZE, true)
	elif trial:
		_sweep()


## 플레이어의 등 뒤로 far만큼 떨어진 자리
func _behind(far: float) -> Vector2:
	var way := _player.facing if _player.facing != Vector2.ZERO else Vector2.DOWN
	for turn: float in [0.0, 0.6, -0.6, 1.2, -1.2, 2.0, -2.0, PI]:
		var at := _inside(_player.position - way.rotated(turn) * far)
		if not _is_walled(at) and at.distance_to(_player.position) > far * 0.6:
			return at
	return position


# --- 기술 ---

## 이번 공격이 가짜인지. 두 번 이어 속이지는 않는다.
func _tricks() -> bool:
	_was_fake = not _was_fake and randf() < (Balance.RIC_BOSS_FAKE.y if trial else Balance.RIC_BOSS_FAKE.x)
	return _was_fake


## 진짜로 칠 때도 가끔 웃어서 헷갈리게 한다.
func _grin(move: String, time: float) -> void:
	if randf() < Balance.RIC_BOSS_GRIN:
		_after(time - Balance.RIC_BOSS_SMILE, func(): _smile = SMILE_ROWS.find(move))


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
		_grin("smash", time)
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
		_grin("sweep", time)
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
		shaken.emit(2.5), _rob)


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
			_after(0.3, _forget_all), _rob)


## 기억이 흐려져 멈춘다. 가끔은 멈춘 척하다가 다가온 사람을 친다.
func _forget_all() -> void:
	if randf() >= (Balance.RIC_BOSS_SHAM.y if trial else Balance.RIC_BOSS_SHAM.x):
		_stand_still(Balance.RIC_BOSS_DAZE, true)
		return
	_motion.play("daze", 0.8)
	_after(Balance.RIC_BOSS_SHAM_TIME, func():
		_smile = SMILE_ROWS.find("pendant")
		_act("pendant", _late(Balance.RIC_BOSS_SHAM_HIT.y))
		_strike_around(Balance.RIC_BOSS_SHAM_HIT, Balance.RIC_BOSS_SHAM_POWER))


## 지식을 담아: 아주 큰 원. 맞으면 칸이 뒤바뀐다. 가짜면 사라졌다가 등 뒤에서 친다.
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
			if fighter is Player:
				fighter.riche.shuffle())

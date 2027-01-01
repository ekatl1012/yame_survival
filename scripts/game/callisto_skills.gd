class_name CallistoSkills
extends SkillCaster
## 칼리스토의 스킬: 간이 늑골, 피로 목욕하는 오브제, 티비아의 멜로디, 폐장 시간.
## 소환한 자동 인형과 설치 미술 제 1호를 필드에 세우고, 다인전에서는 서로에게 보여 준다.

const RIB_DRAWN := 152.0 ## 그림 속 길이나 반지름
const BATHE_DRAWN := 78.0
const MELODY_DRAWN := 248.0
const PILLAR := Vector2(0, -48) ## 뼈 기둥 그림의 가운데에서 땅까지
const CAGE := Vector2(0, -18)
const ART := preload("res://assets/sprites/cal_install.png")
const ART_FRAMES := 7
const ART_RISE := 3 ## 솟는 장면의 수. 뒤는 되풀이한다.
const ART_FOOT := Vector2(0, -65) ## 그림의 가운데에서 발까지
const TICK := 0.1 ## 다인전에서 인형의 자리를 알리는 간격(초)

var _dolls: Array[CallistoDoll] = []
var _art: Sprite2D
var _art_time := 0.0
var _tell_wait := 0.0
var _was_told := false
var _guests := {} ## 다른 사람의 번호 -> {dolls: [Sprite2D], art: Sprite2D, goals: [Vector2]}


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if not is_copy:
		_player.callisto.noted.connect(func(text): game.note(text, Callisto.LIGHT))
		_player.callisto.called.connect(call_dolls)


# --- 스킬 ---

## 간이 늑골: 앞을 낮게 찌르고, 맞은 적을 갈비뼈로 가둔다.
func _cast_cal_rib() -> void:
	var length := _range() * Balance.CAL_RIB_REACH
	_play("cal_rib", _middle() + _player.facing * length / 2.0, _player.facing.angle(), length / RIB_DRAWN, false, _player.facing.x < 0.0)
	for enemy in _in_front(length, Balance.CAL_RIB_HALF):
		_play("cal_cage", enemy.position + CAGE)
		_hit("cal_rib", enemy, _stats.roll_damage("pro", 2), _player.facing * 40.0)
		enemy.ills.rib = maxf(enemy.ills.rib, _time(Balance.CAL_RIB_TIME))


## 피로 목욕하는 오브제: 앞쪽 큰 반원을 휩쓸고, 둘레의 다른 적에게도 피를 흘리게 한다.
func _cast_cal_bathe() -> void:
	var at := _middle()
	var way := _player.facing
	var radius := _range() * Balance.CAL_BATHE_REACH
	_play("cal_bathe", at, way.angle(), radius / BATHE_DRAWN, false, way.x < 0.0)
	_game.shake(3.0)
	var targets := _game.targets_in(func(spot: Vector2): return spot.distance_to(at) <= radius + Enemy.RADIUS and (spot.distance_to(at) <= 14.0 or absf(way.angle_to(spot - at)) <= PI / 2.0))
	for enemy in targets:
		_hit("cal_bathe", enemy, _stats.roll_damage("pro", 3), at.direction_to(enemy.position) * 110.0)
	var others := _game.enemies.filter(func(enemy): return enemy not in targets and not enemy.is_thing and enemy.position.distance_to(at) <= radius * Balance.CAL_BATHE_NEAR)
	others.sort_custom(func(a, b): return a.position.distance_squared_to(at) < b.position.distance_squared_to(at))
	for enemy: Enemy in others.slice(0, Balance.CAL_BATHE_SPREAD):
		_play("rupture", enemy.position + Vector2(0, -9))
		enemy.ills.add_bleed(_worth(_stats.roll_damage("pro", 3)) * Balance.CAL_BLEED)


## 맞지 않은 적에게 번지는 출혈이 따를 피해
func _worth(dice: float) -> float:
	return (dice * _player.damyeon.copy_ratio() * _player.stats.skill_mult() if _is_copy else _game._skill_damage("cal_bathe", dice)) * _player.power()


## 티비아의 멜로디: 앞쪽 긴 직선에 뼈 가시가 줄지어 솟는다.
func _cast_cal_melody() -> void:
	var length := _range() * Balance.CAL_MELODY_REACH
	_play("cal_melody", _middle() + _player.facing * length / 2.0, _player.facing.angle(), length / MELODY_DRAWN, false, _player.facing.x < 0.0)
	_game.shake(4.0)
	for enemy in _in_front(length, Balance.CAL_MELODY_HALF):
		_hit("cal_melody", enemy, _stats.roll_damage("pro", 5), _player.facing * 90.0)


## 폐장 시간: 화면 안의 모든 적에게 뼈 기둥이 꽂힌다. 별을 열었으면 미술품이 선다.
func _cast_cal_closing() -> void:
	var half := _game.get_viewport_rect().size / _game._camera.zoom / 2.0
	var middle := _player.position
	var targets := _game.targets_in(func(at: Vector2): return absf(at.x - middle.x) <= half.x and absf(at.y - middle.y) <= half.y, false)
	_game.shake(8.0)
	_game.flash(Callisto.LIGHT, 0.35, 0.3)
	for i in targets.size():
		if i < Balance.CAL_CLOSING_SHOWN:
			_play("cal_closing", targets[i].position + PILLAR)
	for enemy in targets:
		_hit("cal_closing", enemy, _stats.roll_damage("pro", 5) * Balance.CAL_CLOSING_MULT, Vector2.ZERO)
	if not _is_copy:
		_player.callisto.raise_art(_game.to_land(_player.position + _player.facing * Balance.CAL_ART_FORWARD))
		_art_time = 0.0


# --- 자동 인형 ---

## 서 있는 인형들. 적의 공격에 맞을 수 있다.
func dolls() -> Array[CallistoDoll]:
	_dolls = _dolls.filter(func(doll): return is_instance_valid(doll) and not doll.dead)
	return _dolls


## 한도를 넘으면 가장 오래된 것부터 사라진다. 미술품이 부른 것은 그 곁에서 나온다.
func call_dolls(kinds: Array) -> void:
	if _player.dead:
		return
	var state := _player.callisto
	var from := state.art_at if state.has_art and kinds.size() == 1 and kinds[0] == "blade" else _player.position
	for kind: String in kinds:
		var turn := randf() * TAU
		var doll := CallistoDoll.new(_player, _game.enemies, kind, _game.to_land(from + Vector2.from_angle(turn) * 26.0))
		doll.home = Vector2(34 if _dolls.size() % 2 else -34, 0).rotated(_dolls.size() * 0.4)
		doll.land = _game.to_land
		doll.struck.connect(_on_struck)
		_dolls.append(doll)
		_game._actors.add_child(doll)
		_play("cal_cage", doll.position + CAGE)
	while dolls().size() > state.crowd():
		_dolls[0].leave()


## 인형이 한 번 벤다. 소환된 아군의 피해에 붙는 것만 받는다.
func _on_struck(doll: CallistoDoll, way: Vector2) -> void:
	var data: Dictionary = Balance.CAL_DOLLS[doll.kind]
	var at := doll.position + WebMob.CHEST
	var is_slash: bool = data.angle > 0.0
	_game.effects.play("web_slash" if is_slash else "web_stab", at, way.angle(), data.reach / (WebMob.SLASH_RADIUS if is_slash else WebMob.STAB_LENGTH))
	var angle := deg_to_rad(data.angle)
	var source := _game.tally.source
	_game.tally.source = CallistoDoll.NAME
	for enemy in _game.targets_in(func(spot: Vector2): return (spot.distance_to(at) <= data.reach + Enemy.RADIUS and (spot.distance_to(at) <= 14.0 or absf(way.angle_to(spot - at)) <= angle)) if is_slash else _game.in_line(spot - at, way, data.reach, 9.0), false):
		if not _game._is_dodged(enemy):
			_game._land_blow(enemy, _player.stats.roll_damage("pro") * data.power * (1.0 + _player.callisto.ally_power()) * (1.0 + _player.sienaid.power()) * (1.0 + _player.eloise.power()), way * 30.0, {}, _game._scatter())
	_game.tally.source = source


func _process(delta: float) -> void:
	super(delta)
	if _is_copy:
		return
	var state := _player.callisto
	if _player.dead or not _game._wave_running:
		for doll in dolls():
			doll.leave()
	if state.has_art and not _player.dead:
		if not is_instance_valid(_art):
			_art = _make_art()
			_art_time = 0.0
		_art.position = state.art_at
		_art_time += delta
		_art.frame = _art_frame(_art_time)
	elif is_instance_valid(_art):
		CallistoDoll.fade(_art)
		_art = null
	if _game.coop:
		_share(delta)


func _make_art() -> Sprite2D:
	var art := Sprite2D.new()
	art.texture = ART
	art.hframes = ART_FRAMES
	art.offset = ART_FOOT
	_game._actors.add_child(art)
	return art


static func _art_frame(time: float) -> int:
	var turn := int(time * 8.0)
	return turn if turn < ART_RISE else ART_RISE + (turn - ART_RISE) % (ART_FRAMES - ART_RISE)


# --- 다인전: 서로의 인형과 미술품을 그린다 ---

func _share(delta: float) -> void:
	_tell_wait -= delta
	if _tell_wait <= 0.0:
		_tell_wait = TICK
		var state := _player.callisto
		var rows := dolls().map(func(doll): return [doll.get_instance_id(), doll.kind, doll.position.round(), doll.sprite.frame, doll.sprite.flip_h])
		var has_any := not rows.is_empty() or is_instance_valid(_art)
		if has_any:
			Party.now.stream("dolls", [rows, state.art_at if is_instance_valid(_art) else null])
		elif _was_told: # 모두 사라진 것은 빠짐없이 알린다.
			Party.now.tell("dolls", [[], null])
		_was_told = has_any
	for id: int in _guests:
		var kept: Dictionary = _guests[id]
		for doll: Sprite2D in kept.dolls.values():
			var goal: Vector2 = doll.get_meta("goal")
			doll.position = doll.position.lerp(goal, minf(delta * 14.0, 1.0))
			Vigil.dress(doll.get_meta("sado"), doll, Vector2.ZERO, doll.position.distance_to(goal) > 1.5, delta)
		if kept.art:
			kept.time += delta
			kept.art.frame = _art_frame(kept.time)


## 그 사람의 인형의 겉모습마다 [사도를 정할 이름, HeroSprite] (Vigil). 주인이 붙인 번호를 써서 모두에게 같게 보인다.
func looks(id: int, is_mine: bool) -> Array:
	if is_mine:
		return dolls().map(func(doll): return ["doll%d" % doll.get_instance_id(), doll.hero])
	var theirs: Dictionary = _guests.get(id, {}).get("dolls", {})
	return theirs.keys().map(func(number): return ["doll%d" % number, theirs[number].get_meta("sado")])


## 다른 사람이 알려 온 인형과 미술품
func on_told(from: int, args: Array) -> void:
	var kept: Dictionary = _guests.get_or_add(from, {"dolls": {}, "art": null, "time": 0.0})
	var here := {}
	for row: Array in args[0].slice(0, Balance.CAL_DOLLS_MAX * 2):
		if not WebMob.SHEETS.has(row[1]):
			continue
		here[row[0]] = true
		var doll: Sprite2D = kept.dolls.get(row[0])
		if doll == null:
			doll = Sprite2D.new()
			CallistoDoll.dress(doll, row[1])
			doll.position = row[2]
			var sado := HeroSprite.new()
			sado.visible = false
			doll.add_child(sado)
			doll.set_meta("sado", sado)
			kept.dolls[row[0]] = doll
			_game._actors.add_child(doll)
		doll.set_meta("goal", row[2])
		var frame := clampi(row[3], 0, doll.hframes - 1)
		if doll.get_meta("sado").lent() and CallistoDoll.is_striking(frame) and not CallistoDoll.is_striking(doll.frame):
			doll.get_meta("sado").strike()
		doll.frame = frame
		doll.flip_h = row[4]
	for id: int in kept.dolls.keys():
		if not here.has(id):
			CallistoDoll.fade(kept.dolls[id])
			kept.dolls.erase(id)
	if args[1] is Vector2:
		if kept.art == null:
			kept.art = _make_art()
			kept.time = 0.0
		kept.art.position = args[1]
	elif kept.art:
		CallistoDoll.fade(kept.art)
		kept.art = null

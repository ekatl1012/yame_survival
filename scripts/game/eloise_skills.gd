class_name EloiseSkills
extends SkillCaster
## 엘로이즈의 스킬: 형성, 재합성, 낙화, 보석 날개의 미로, 직조. 마력탄의 연출과 드래고네트, 드레이크도 맡는다.
## 다인전에서는 드래고네트와 드레이크를 서로에게 보여 준다.

const SHOT_TAIL := 14.0 ## 그림의 가운데에서 머리까지
const CHEST := Vector2(0, -12)
const FALL_DRAWN := 44.0 ## 그림 속 반지름
const MAZE_DRAWN := 44.0
const WEAVE_DRAWN := 60.0
const BOOM_DRAWN := 120.0
const TICK := 0.1 ## 다인전에서 자리를 알리는 간격(초)
const WATCH := 0.5 ## 다른 사람의 체력은 이만큼마다 견준다. 미리 셈한 값이 바로잡힐 틈을 둔다.

var _dragons: Array[EloiseDragon] = []
var _drake: EloiseDragon
var _noted := 0 ## 지난번에 state.pack에 적은 수. 다르면 저장한 판을 이어 하는 것이다.
var _hps := {} ## 지켜보는 나와 아군 -> 지난번의 체력
var _watch_wait := 0.0
var _tell_wait := 0.0
var _was_told := false
var _guests := {} ## 다른 사람의 번호 -> {번호: Sprite2D}


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	_player.eloise.noted.connect(func(text): game.note(text, Eloise.LIGHT))
	_player.eloise.unlocked.connect(_unlock)


# --- SPACE ---

## 마력탄이 닿은 곳까지 날아간다.
func draw_shot(strike: String, origin: Vector2, direction: Vector2, length: float, targets: Array[Enemy], gray: bool) -> void:
	var is_big := strike == "el_over"
	var far := length if targets.is_empty() else maxf((targets[0].position + CHEST - origin).dot(direction), 10.0)
	_fly_to("el_shot2" if is_big else "el_shot", origin + direction * 12.0, direction, maxf(far - 12.0 - SHOT_TAIL, 2.0), gray)
	if not targets.is_empty():
		_game.effects.play(strike, targets[0].position + CHEST, direction.angle(), 1.0, gray)
		if not gray:
			_game.shake(3.0 if is_big else 1.2)


## 날아가는 데 걸리는 시간을 돌려준다.
func _fly_to(sheet: String, from: Vector2, way: Vector2, length: float, gray := false) -> float:
	var time := clampf(length / Balance.EL_FLY, 0.05, 0.3)
	_game.effects.fly(sheet, from, way, length, time, Color(0.7, 0.7, 0.7) if gray else COPY_TINT if _is_copy else Color.WHITE)
	return time


## 과부하 책략 모듈: 준 피해의 일부로, 남은 체력의 비율이 가장 낮은 아군을 회복한다.
func on_hit(blow: Dictionary, dealt: float) -> void:
	if blow.get("from", "") != "el_over" or dealt <= 0.0:
		return
	var lowest: Fighter = _player
	for ally in _company():
		if ally.hp / _most(ally) < lowest.hp / _most(lowest):
			lowest = ally
	_player.terra.give_heal([lowest] as Array[Fighter], minf(dealt * Balance.EL_OVER_HEAL, _most(lowest) * Balance.EL_OVER_CAP))
	_play("el_heal", lowest.position + CHEST)


# --- 아군 ---

static func _most(fighter: Fighter) -> float:
	if "max_hp" in fighter: # 드래고네트와 인형
		return maxf(fighter.get("max_hp"), 1.0)
	return maxf(fighter.stats.max_hp(), 1.0)


## 나를 뺀, 서 있는 우리 편. 드레이크는 다치지 않으므로 넣지 않는다.
func _company() -> Array[Fighter]:
	var list: Array[Fighter] = []
	for ally in _player.terra.company() + _game._helpers():
		if is_instance_valid(ally) and not ally.dead and ally != _drake:
			list.append(ally)
	return list


## 서 있는 드래고네트. 적의 공격에 맞을 수 있다.
func dragons() -> Array[EloiseDragon]:
	_dragons = _dragons.filter(func(dragon): return is_instance_valid(dragon) and not dragon.dead)
	return _dragons


## 나와 아군의 체력이 줄어든 만큼을 알린다.
func _watch(delta: float) -> void:
	_watch_wait -= delta
	var is_due := _watch_wait <= 0.0
	if is_due:
		_watch_wait = WATCH
	var here := _company()
	here.append(_player)
	for fighter: Fighter in here:
		if fighter is RemotePlayer and not is_due:
			continue
		var lost: float = _hps.get(fighter, fighter.hp) - fighter.hp
		if lost > 0.01:
			_player.eloise.on_hurt(lost, fighter == _player)
		_hps[fighter] = fighter.hp
	for fighter: Variant in _hps.keys():
		if not is_instance_valid(fighter) or fighter not in here:
			if is_instance_valid(fighter) and fighter.dead: # 쓰러지며 잃은 체력
				_player.eloise.on_hurt(maxf(_hps[fighter], 0.0), false)
			_hps.erase(fighter)
	_player.eloise.company = here.size() - 1 + (2 if _has_drake() else 0)


## 미래로 나아갈 열쇠
func _unlock() -> void:
	var amount := _player.eloise.stored
	for ally: Fighter in _company() + ([_player] as Array[Fighter]):
		var given := minf(amount, _most(ally) * Balance.EL_KEY_CAP)
		if ally is Summon:
			ally.raise_cover(given, Balance.EL_KEY_TIME)
		elif ally.has_method("raise_shield"):
			ally.call("raise_shield", given, Balance.EL_KEY_TIME)
		else:
			continue
		_play("el_guard", ally.position + CHEST)
	_game.note("미래로 나아갈 열쇠", Eloise.LIGHT)


# --- 형성과 재합성 ---

func _cast_el_form() -> void:
	if _is_copy or dragons().size() >= Balance.EL_PACK:
		return
	_add_dragon(1.0)


func _add_dragon(ratio: float) -> void:
	var used := dragons().map(func(dragon): return dragon.turn)
	var turn := 0
	while turn in used:
		turn += 1
	var dragon := EloiseDragon.new(_player, _game.enemies, "dragonet", _player.position + EloiseDragon.SPOTS[turn % EloiseDragon.SPOTS.size()], ratio)
	dragon.turn = turn
	dragon.struck.connect(_on_struck)
	_dragons.append(dragon)
	_game._actors.add_child(dragon)
	_play("el_form", dragon.position + Vector2(0, -14))


func _cast_el_again() -> void:
	if _is_copy or dragons().size() < Balance.EL_PACK:
		return
	var middle := _player.position + Vector2(-58.0 if _player.facing.x >= 0.0 else 58.0, -8.0)
	for dragon in dragons():
		_play("el_form", dragon.position + Vector2(0, -14))
		dragon.leave()
	_hps.clear() # 합쳐진 것은 다친 것이 아니다.
	_play("el_again", middle + Vector2(0, -46))
	_game.shake(5.0)
	_player.eloise.drake_left = Balance.EL_DRAKE.time
	_call_drake(middle)


func _has_drake() -> bool:
	return is_instance_valid(_drake) and not _drake.dead


func _call_drake(at: Vector2) -> void:
	if _has_drake():
		_drake.leave()
	_drake = EloiseDragon.new(_player, _game.enemies, "drake", at)
	_drake.struck.connect(_on_struck)
	_game._actors.add_child(_drake)


## 소환된 아군의 피해에 붙는 것만 받는다.
func _ally_hit(enemy: Enemy, dice: float, push: Vector2) -> void:
	if enemy in _game.enemies and not _game._is_dodged(enemy):
		_game._land_blow(enemy, dice * (1.0 + _player.callisto.ally_power()) * (1.0 + _player.sienaid.power()) * (1.0 + _player.eloise.power()), push, {"magic": true}, _game._scatter())


func _on_struck(dragon: EloiseDragon, foe: Enemy) -> void:
	if not dragon.is_drake():
		_shoot("el_breath", foe, func(enemy: Enemy, way: Vector2):
			_as("드래고네트", func(): _ally_hit(enemy, _stats.roll_damage("mag") * Balance.EL_DRAGONET.power, way * 20.0)), dragon.mouth())
		return
	var at := dragon.position + Vector2(0, -20)
	_play("el_boom", at, 0.0, Balance.EL_DRAKE.radius / BOOM_DRAWN)
	_game.shake(4.0)
	_as("드레이크", func():
		for enemy in _game.targets_in(func(spot: Vector2): return spot.distance_to(at) <= Balance.EL_DRAKE.radius + Enemy.RADIUS, false):
			_ally_hit(enemy, _stats.roll_damage("mag", Balance.EL_DRAKE.dice), at.direction_to(enemy.position) * 60.0))


func _as(title: String, action: Callable) -> void:
	var source := _game.tally.source
	_game.tally.source = title
	action.call()
	_game.tally.source = source


# --- 낙화, 보석 날개의 미로, 직조 ---

## 세 갈래로 쏜다. 갈래마다 [닿은 곳, 처음 닿은 적 또는 null, 방향]
func _shoot_three(sheet: String, turn: float, reach: float) -> Array:
	var from := _middle()
	var length := _range() * reach
	var hits := []
	for i in 3:
		var way := _player.facing.rotated(deg_to_rad((i - 1) * turn))
		var found := _game._first_hit(_game.targets_in(func(at: Vector2): return at.distance_to(from) <= Enemy.RADIUS or _game.in_line(at - from, way, length)), from, 1)
		var foe: Enemy = found[0] if not found.is_empty() else null
		var far := clampf((foe.position - from).dot(way), 8.0, length) if foe else length
		_fly_to(sheet, from + way * 8.0, way, maxf(far - 8.0, 2.0))
		hits.append([from + way * far, foe, way, clampf(far / Balance.EL_FLY, 0.05, 0.3)])
	return hits


func _first_blow(skill: String, hits: Array, ratio: float) -> void:
	for one: Array in hits:
		var foe: Variant = one[1]
		if is_instance_valid(foe) and foe in _game.enemies:
			one[0] = foe.position + CHEST * 0.5
			_game.aimed = 1
			_hit(skill, foe, (_stats.roll_damage("mag") + _stats.roll_damage("pro")) * ratio, one[2] * 60.0)


func _cast_el_fall() -> void:
	var hits := _shoot_three("el_petal", Balance.EL_FALL_TURN, Balance.EL_FALL_REACH)
	if not await _wait(hits.map(func(one): return one[3]).max()):
		return
	_first_blow("el_fall", hits, 0.7)
	_game.shake(3.0)
	for one: Array in hits:
		_burst("el_fall", one[0], Balance.EL_FALL_RADIUS, FALL_DRAWN)


func _cast_el_maze() -> void:
	var hits := _shoot_three("el_gem", Balance.EL_MAZE_TURN, Balance.EL_MAZE_REACH)
	if not await _wait(hits.map(func(one): return one[3]).max()):
		return
	_first_blow("el_maze", hits, 1.0)
	for i in Balance.EL_MAZE_RADII.size():
		if i > 0 and not await _wait(Balance.EL_MAZE_GAP):
			return
		_game.shake(2.0 + i)
		for one: Array in hits:
			_burst("el_maze", one[0], Balance.EL_MAZE_RADII[i], MAZE_DRAWN)


func _burst(skill: String, at: Vector2, radius: float, drawn: float) -> void:
	_play(skill, at, 0.0, radius / drawn)
	var targets := _in_circle(at, radius)
	for enemy in targets:
		_hit(skill, enemy, _stats.roll_damage("mag"), at.direction_to(enemy.position) * 70.0)


func _cast_el_weave() -> void:
	var at := _middle() + _player.facing * _range() * Balance.EL_WEAVE_REACH
	_play("el_weave", at, 0.0, Balance.EL_WEAVE_RADIUS / WEAVE_DRAWN)
	_game.shake(3.0)
	for enemy in _in_circle(at, Balance.EL_WEAVE_RADIUS):
		_hit("el_weave", enemy, _stats.roll_damage("mag") + _stats.roll_damage("pro"), _player.facing * 110.0)
	_player.raise_shield(_player.stats.max_hp() * Balance.EL_WEAVE_SHIELD * (_player.damyeon.copy_ratio() if _is_copy else 1.0), _time(Balance.EL_WEAVE_TIME))
	_play("el_guard", _player.position + CHEST)


# --- 매 프레임 ---

func _process(delta: float) -> void:
	super(delta)
	if _is_copy:
		return
	var state := _player.eloise
	if _player.dead:
		for dragon in dragons():
			dragon.leave()
		if _has_drake():
			_drake.leave()
		state.drake_left = 0.0
		state.pack.clear()
		_noted = 0
	else:
		if state.pack.size() != _noted: # 저장한 판을 이어 한다.
			var kept := state.pack.duplicate()
			for dragon in dragons():
				dragon.leave()
			_hps.clear()
			dragons()
			for ratio: float in kept.slice(0, Balance.EL_PACK):
				_add_dragon(clampf(ratio, 0.01, 1.0))
		if state.drake_left > 0.0 and not _has_drake():
			_call_drake(_player.position + Vector2(-58, -8))
		elif state.drake_left <= 0.0 and _has_drake():
			_play("el_form", _drake.position + Vector2(0, -40), 0.0, 1.8)
			_drake.leave()
		state.pack = dragons().map(func(dragon): return dragon.hp / dragon.max_hp)
		_noted = state.pack.size()
		_watch(delta)
	if _game.coop:
		_share(delta)


# --- 다인전: 서로의 드래고네트와 드레이크를 그린다 ---

func _share(delta: float) -> void:
	_tell_wait -= delta
	if _tell_wait <= 0.0:
		_tell_wait = TICK
		var here: Array[EloiseDragon] = dragons().duplicate()
		if _has_drake():
			here.append(_drake)
		var rows := here.map(func(dragon): return [dragon.get_instance_id(), dragon.kind, dragon.position.round(), dragon.sprite.frame, dragon.sprite.flip_h, dragon.turn])
		if not rows.is_empty():
			Party.now.stream("dragons", [rows])
		elif _was_told: # 모두 사라진 것은 빠짐없이 알린다.
			Party.now.tell("dragons", [[]])
		_was_told = not rows.is_empty()
	for id: int in _guests.keys():
		if not _game.coop.others.has(id): # 나간 사람
			for dragon: Sprite2D in _guests[id].values():
				CallistoDoll.fade(dragon)
			_guests.erase(id)
			continue
		for dragon: Sprite2D in _guests[id].values():
			var goal: Vector2 = dragon.get_meta("goal")
			dragon.position = dragon.position.lerp(goal, minf(delta * 14.0, 1.0))
			Vigil.dress(dragon.get_meta("sado"), dragon, dragon.get_meta("apart"), dragon.position.distance_to(goal) > 1.5, delta)


## 그 사람의 드래고네트와 드레이크의 겉모습마다 [사도를 정할 이름, HeroSprite] (Vigil)
func looks(id: int, is_mine: bool) -> Array:
	if not is_mine:
		return _guests.get(id, {}).values().map(func(dragon): return [dragon.get_meta("name"), dragon.get_meta("sado")])
	var list := dragons().map(func(dragon): return [_sado_name(dragon.kind, dragon.turn), dragon.hero])
	if _has_drake():
		list.append([_sado_name(_drake.kind, _drake.turn), _drake.hero])
	return list


static func _sado_name(kind: String, turn: int) -> String:
	return "%s%d" % [kind, turn]


func on_told(from: int, args: Array) -> void:
	var kept: Dictionary = _guests.get_or_add(from, {})
	var here := {}
	for row: Array in args[0].slice(0, Balance.EL_PACK + 1):
		if not EloiseDragon.SHEETS.has(row[1]):
			continue
		here[row[0]] = true
		var dragon: Sprite2D = kept.get(row[0])
		if dragon == null:
			dragon = Sprite2D.new()
			EloiseDragon.dress(dragon, row[1])
			dragon.position = row[2]
			kept[row[0]] = dragon
			var sado := HeroSprite.new()
			sado.visible = false
			dragon.add_child(sado)
			dragon.set_meta("sado", sado)
			dragon.set_meta("apart", EloiseDragon.sado_apart(row[1], row[5]))
			dragon.set_meta("name", _sado_name(row[1], row[5]))
			_game._actors.add_child(dragon)
		dragon.set_meta("goal", row[2])
		var frame := clampi(row[3], 0, dragon.hframes * dragon.vframes - 1)
		if dragon.get_meta("sado").lent() and EloiseDragon.has_landed(frame) and not EloiseDragon.has_landed(dragon.frame):
			dragon.get_meta("sado").strike()
		dragon.frame = frame
		EloiseDragon.face(dragon, row[1], -2.0 if row[4] else 2.0)
	for id: int in kept.keys():
		if not here.has(id):
			CallistoDoll.fade(kept[id])
			kept.erase(id)

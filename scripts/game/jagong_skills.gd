class_name JagongSkills
extends SkillCaster
## 자공의 스킬: 빠른 지휘, 전략 이행, 모든 걸 아는 별, 언성을 높이지 말게나, 어머, 자신이 없어 보이는데?, 거기까지도 당연히 예상했지.
## 지휘하는 스킬은 적에게 닿는 범위 안의 팀원에게 함께 걸리고, 범위 안에 팀원이 없으면 나에게 걸린다.

const CHEST := Vector2(0, -12)
const WORD := Vector2(0, -44) ## 적이나 땅에 먹글씨가 뜨는 높이
const SEAL := Vector2(0, -85) ## 낙관이 뜨는 머리 위

## 그림에 그려진 크기
const QUICK_DRAWN := 150.0
const PLAN_DRAWN := 52.0
const HUSH_DRAWN := 74.0
const READ_DRAWN := 160.0

var _look_wait := 0.0

## 먹글씨를 얼굴을 가리지 않게 등 뒤 어깨 너머에 띄울 자리
static func beside(at: Vector2, left: bool, far := 36.0) -> Vector2:
	return at + Vector2(far if left else -far, -62)


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if not is_copy:
		_player.jagong.noted.connect(func(text): game.note(text, Jagong.LIGHT))


func _process(delta: float) -> void:
	super(delta)
	if _is_copy:
		return
	_look_wait -= delta
	if _look_wait <= 0.0:
		_look_wait = Balance.JG_LOOK_EVERY
		var slow := 1.0 if _player.passive("jg_scholar") > 0.0 and not _player.dead else 0.0
		for enemy in _game.enemies:
			enemy.ills.jg_slow = slow


# --- 지휘 ---

## SPACE 지휘를 휘두른 뒤. is_reached는 그 자리에 닿았는지
func on_swing(strike: String, is_reached: Callable) -> void:
	if strike == "jg_command":
		_game.effects.play("jg_w_command", beside(_player.position, _player.facing.x < 0.0))
		_command("jg_command", is_reached)


## kind의 지휘를 내린다.
func _command(kind: String, is_reached: Callable) -> void:
	var people: Array[Player] = []
	for friend in _player.friends:
		if not friend.dead and is_reached.call(friend.position + Vector2(0, -9)):
			people.append(friend)
	if people.is_empty():
		people.append(_player)
	for person in people:
		_game.effects.play("jg_order", person.position + CHEST)
		person.bond.take_command(order(kind, person))


func order(kind: String, person: Player) -> Dictionary:
	var data: Dictionary = Balance.JG_ORDERS[kind]
	var ratio := _player.damyeon.copy_ratio() if _is_copy else 1.0
	var more := 1.0
	var gear := 1.0
	if not _is_copy:
		if person != _player and Crews.person(person.hero.skin()) == Jagong.MATE: # 당연한 것 아닌가?
			more += _player.passive("jg_natural")
		if _player.passive("jg_fan") > 0.0:
			gear += _player.inventory.effect("jg_seongseon")
	return {"kind": kind, "time": data.get("time", 0.0) * ratio, "power": data.get("power", 0.0) * more * gear, "mp": data.get("mp", 0.0) * ratio * more,
			"twice": data.has("twice"), "again": data.get("again", 0.0) * ratio * more,
			"sign": 0.0 if _is_copy else _player.passive("jg_sign") * more, "fan": 0.0 if _is_copy else _player.passive("jg_fan") * more}


## 내 공격이 맞은 뒤: 지휘로 받은 추가타와 한 번 더 들어가는 스킬
func on_hit(enemy: Enemy, dealt: float, blow: Dictionary) -> void:
	var state := _player.jagong
	var from: String = blow.get("from", "")
	if state.has_twice:
		state.has_twice = false
		_play("jg_hit", enemy.position + CHEST)
		if _game.extra_hit(enemy, _stats.roll_damage("str") * _player.power(), Jagong.LIGHT):
			return
	if not Techs.SKILLS.has(from):
		return
	if state.again > 0.0 and state.echoing == "":
		state.echoing = from
		state.echo_ratio = state.again
		state.echo_left = Balance.JG_ECHO_TIME
		state.again = 0.0
	if state.echoing == from:
		_echo(enemy, dealt * state.echo_ratio, from)


func _echo(enemy: Enemy, damage: float, from: String) -> void:
	await _game.get_tree().create_timer(Balance.JG_ECHO_WAIT, false).timeout
	if is_inside_tree() and is_instance_valid(enemy) and enemy in _game.enemies:
		_game.effects.play("jg_hit", enemy.position + CHEST)
		_game.extra_hit_from(from, enemy, damage, Jagong.LIGHT)


## 빠른 지휘: 예비 동작 없이 곧은 바람
func _cast_jg_quick() -> void:
	var length := _range() * Balance.JG_QUICK_REACH
	var from := _middle()
	var way := _player.facing
	_play("jg_quick", from + way * length / 2.0, way.angle(), length / QUICK_DRAWN, false, way.x < 0.0)
	_play("jg_w_quick", beside(_player.position, _player.facing.x < 0.0))
	var targets := _in_front(length, Balance.JG_QUICK_HALF)
	_game.aimed = targets.size()
	for enemy in targets:
		_play("jg_hit", enemy.position + CHEST)
		_hit("jg_quick", enemy, _stats.roll_damage("mag", 2) * Balance.JG_QUICK_POWER, way * 90.0)
	_command("jg_quick", func(at: Vector2): return _game.in_line(at - from, way, length, Balance.JG_QUICK_HALF))


## 전략 이행: 바라보는 곳에 바둑판을 펼쳐 터뜨린다.
func _cast_jg_plan() -> void:
	var spot := _player.position + _player.facing * _range() * Balance.JG_PLAN_FAR
	_game.effects.play_behind("jg_plan", spot, _range() * Balance.JG_PLAN_RADIUS / PLAN_DRAWN, false, COPY_TINT if _is_copy else Color.WHITE)
	if not await _wait(Balance.JG_PLAN_WAIT):
		return
	var radius := _range() * Balance.JG_PLAN_RADIUS
	_play("jg_plan_burst", spot + Vector2(0, -6), 0.0, radius / PLAN_DRAWN)
	_play("jg_w_plan", spot + WORD)
	_game.shake(3.5)
	var targets := _in_circle(spot, radius)
	_game.aimed = targets.size()
	for enemy in targets:
		_hit("jg_plan", enemy, _stats.roll_damage("mag", 2) * Balance.JG_PLAN_POWER, spot.direction_to(enemy.position) * 110.0)
	_command("jg_plan", func(at: Vector2): return at.distance_to(spot) <= radius + Enemy.RADIUS)


## 모든 걸 아는 별: 북두칠성이 이어지고, 시야 안의 모든 적에게 꽂힌다.
func _cast_jg_star() -> void:
	_play("jg_star", _player.position + Vector2(0, -58))
	_game.flash(Color("3a0a10"), 0.35, Balance.JG_STAR_WAIT)
	if not await _wait(Balance.JG_STAR_WAIT):
		return
	_play("jg_w_star", beside(_player.position, _player.facing.x < 0.0, 54.0))
	_game.shake(6.0)
	var targets := _seen()
	_game.aimed = targets.size()
	for enemy in targets:
		_play("jg_beam", enemy.position + Vector2(0, -38))
		_hit("jg_star", enemy, _stats.roll_damage("mag", 2) * Balance.JG_STAR_POWER, _player.position.direction_to(enemy.position) * 60.0)
	_command("jg_star", func(at: Vector2): return at.distance_to(_player.position) <= _player.sight() + Enemy.RADIUS)


# --- 수읽기 ---

## 수읽기에 이기면 피해에 곱할 값을, 지면 1을 돌려준다.
func _read(more := 0.0) -> float:
	if not _player.jagong.reads(more):
		return 1.0
	_play("jg_seal", _player.position + SEAL)
	_game.note("수읽기", Jagong.LIGHT)
	return Balance.JG_READ_POWER


## 언성을 높이지 말게나: 부채로 탁 쳐 둘레에 소리 고리를 퍼뜨린다.
func _cast_jg_hush() -> void:
	var radius := _range() * Balance.JG_HUSH_RADIUS
	var power := _read()
	_game.effects.play_behind("jg_hush", _player.position + Vector2(0, -4), radius / HUSH_DRAWN)
	_play("jg_w_hush", beside(_player.position, _player.facing.x < 0.0))
	_game.shake(3.0)
	var targets := _in_circle(_player.position, radius)
	_game.aimed = targets.size()
	for enemy in targets:
		_play("jg_hit", enemy.position + CHEST)
		_hit("jg_hush", enemy, (_stats.roll_damage("str") * Balance.JG_HUSH_STR + _stats.roll_damage("mag") * Balance.JG_HUSH_MAG) * power, _player.position.direction_to(enemy.position) * 180.0)


## 어머, 자신이 없어 보이는데?: 가장 가까운 적을 훑어보고 바람 두 갈래를 날린다.
func _cast_jg_oh() -> void:
	var foe := _nearest(_seen())
	if foe == null:
		return
	_play("jg_scan", foe.position + Vector2(0, -20))
	_play("jg_w_oh", foe.position + WORD + Vector2(0, -14))
	if not await _wait(Balance.JG_OH_WAIT):
		return
	if not is_instance_valid(foe) or foe not in _game.enemies:
		foe = _nearest(_seen())
	if foe == null:
		return
	var power := _read(Balance.JG_READ_MORE)
	for i in 2:
		if i > 0 and not await _wait(0.1):
			return
		if not is_instance_valid(foe) or foe not in _game.enemies:
			return
		_shoot("jg_wind", foe, func(enemy: Enemy, way: Vector2):
			_play("jg_hit", enemy.position + CHEST)
			_game.shake(1.6)
			_hit("jg_oh", enemy, (_stats.roll_damage("agi") * Balance.JG_OH_AGI if i == 0 else _stats.roll_damage("mag") * Balance.JG_OH_MAG) * power, way * 60.0))


## 거기까지도 당연히 예상했지.: 넓은 바람 세 갈래. 수읽기에 이기면 마지막에 맞은 공격을 되돌려 더한다.
func _cast_jg_read() -> void:
	if not await _wait(Balance.JG_BLOW_WAIT):
		return
	var length := _range() * Balance.JG_BLOW_REACH
	var from := _middle()
	var power := _read(Balance.JG_READ_MORE)
	var back := _player.jagong.last_force * Balance.JG_BACK if power > 1.0 else 0.0
	var ways: Array[Vector2] = []
	for i: int in [0, -1, 1]:
		ways.append(_player.facing.rotated(deg_to_rad(i * Balance.JG_BLOW_TURN)))
	for way in ways:
		_play("jg_read", from + way * length / 2.0, way.angle(), length / READ_DRAWN, false, way.x < 0.0)
	_play("jg_w_read", beside(_player.position, _player.facing.x < 0.0))
	_game.shake(5.0)
	var targets := _game.targets_in(func(at: Vector2): return ways.any(func(way): return _game.in_line(at - from, way, length, Balance.JG_BLOW_HALF)))
	_game.aimed = targets.size()
	for enemy in targets:
		_play("jg_hit", enemy.position + CHEST)
		_hit("jg_read", enemy, (_stats.roll_damage("mag", 2) * Balance.JG_BLOW_MAG + _stats.roll_damage("pro") * Balance.JG_BLOW_PRO + back) * power, from.direction_to(enemy.position) * 150.0)

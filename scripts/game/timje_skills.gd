class_name TimjeSkills
extends SkillCaster
## 팀제의 스킬: 모으며베기, 기써베기, 선혈의 창, 불반의 파편, 팀제ㅡ혈류 전환. 고대 영혼의 목소리와 잔상도 맡는다.

## 그림에 그려진 크기
const CHARGE_DRAWN := 74.0
const GI_DRAWN := 92.0
const LANCE_DRAWN := 64.0
const AURA := preload("res://assets/effects/tj_aura.png")
const AURA_FRAMES := 8
const AURA_FOOT := Vector2(32, 54) ## 기운의 그림에서 발이 놓이는 곳

var _aura: Sprite2D ## 불반의 파편을 켜 둔 동안 몸을 감도는 붉은 기운
var _time_passed := 0.0


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	_player.timje.noted.connect(func(text): game.note(text, Timje.LIGHT))
	_player.timje.shard_ended.connect(func(): game.note("불반의 파편ㅡ꺼짐", Timje.LIGHT))
	_aura = make_aura()
	add_child(_aura)


## 불반의 기운. 보스도 함께 쓴다.
static func make_aura() -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = AURA
	s.hframes = AURA_FRAMES
	s.centered = false
	s.offset = -AURA_FOOT
	s.z_index = Effects.BEHIND
	s.visible = false
	return s


## 스킨이 바꾸는 연출. 베낀 스킬은 본래 그림을 쓴다.
func _fx(sheet: String) -> String:
	return sheet if _is_copy else _player.hero.fx(sheet)


func _play(sheet: String, at: Vector2, angle := 0.0, size := 1.0, gray := false, mirrored := false) -> void:
	super(_fx(sheet), at, angle, size, gray, mirrored)


func _process(delta: float) -> void:
	super(delta)
	if _is_copy:
		return
	_time_passed += delta
	_aura.visible = _player.timje.is_on and not _player.dead
	_aura.position = _player.position
	_aura.texture = load("res://assets/effects/%s.png" % _fx("tj_aura"))
	_aura.frame = int(_time_passed * 10.0) % AURA_FRAMES
	if _player.passive("tj_die") > 0.0:
		_player.timje.watch(_game.danger.zones)
	_player.inventory.is_stilled = _game.boss is BossTimje and (_game.boss as BossTimje).stills()


# --- 고대 영혼의 목소리 ---

## 이번 공격이 피아를 가리지 못하면, 맞는 자리에 있는 아군도 다친다.
func foul(is_hit: Callable, blow: Callable) -> void:
	if _player.timje.foul_left <= 0.0:
		return
	for ally: Fighter in _game.summons + _game._helpers():
		if not ally.dead and is_hit.call(ally.position + Vector2(0, -7)):
			_hurt_ally(ally, blow.call())
	if _game.coop == null:
		return
	for mate: RemotePlayer in _game.coop.standing():
		if Party.now.are_foes(Party.now.me(), mate.id):
			continue
		for one: Fighter in [mate] + mate.allies:
			if not one.dead and is_hit.call(one.position + Vector2(0, -7)):
				var amount := _player.timje.take_foul(one, blow.call())
				if amount > 0.0:
					_mark(one)
					Party.now.tell("tj_foul", [(one as RemoteAlly).id if one is RemoteAlly else 0, amount], mate.id)


func _hurt_ally(ally: Fighter, damage: float) -> void:
	var amount := _player.timje.take_foul(ally, damage)
	if amount > 0.0 and ally.take_damage(amount):
		_mark(ally)


func _mark(ally: Fighter) -> void:
	_game.effects.number(ally.position + Vector2(0, -34), "팀킬", Timje.BLOOD, 0.8, 24)


## 받는 쪽: 같은 팀 사람의 공격에 잘못 맞았다. 보내 온 값을 그대로 믿지 않고 한도를 다시 센다.
func take_foul(from: int, args: Array) -> void:
	if args.size() != 2 or not args[0] is int or not args[1] is float or not is_finite(args[1]):
		return
	if not _game.coop.others.has(from) or Party.now.are_foes(from, Party.now.me()):
		return
	var who: Fighter = _player if args[0] == 0 else _game.coop.ally_link.mine(args[0])
	if who and not who.dead:
		who.take_damage(Timje.capped(args[1], who.stats.max_hp()))


# --- 맞힐 때마다 ---

## 별과 아이템의 추가 피해. 스킬과 기본 공격 모두에 붙는다.
func on_hit(enemy: Enemy, blow: Dictionary) -> void:
	var from: String = blow.get("from", "")
	if from in Timje.SLASHES and blow.get("owner", "") == Timje.ID and _player.passive("tj_many") > 0.0:
		_strike_extra(enemy, _stats.roll_damage("str" if from == "tj_magi" else "mag") * _player.passive("tj_many"))
	var rite := _player.inventory.effect("tj_rite")
	if rite > 0.0 and enemy in _game.enemies and Timje.is_might(from):
		_strike_extra(enemy, _stats.roll_damage("mag") * rite)
	if _player.passive("tj_residue") > 0.0 and enemy in _game.enemies and not enemy.is_thing:
		if not enemy.ills.tj_ghost:
			enemy.ills.tj_ghost = true
		elif randf() < _player.passive("tj_residue"):
			_burst(enemy)


## 오래된 영혼의 잔재: 잔상이 터진다. 이 피해로는 잔상이 남거나 다시 터지지 않는다.
func _burst(enemy: Enemy) -> void:
	enemy.ills.tj_ghost = false
	enemy.ills.tj_frail = Balance.TJ_FRAIL_TIME
	var at := enemy.position
	var damage := _stats.roll_damage("str+mag", 1, 0.5)
	_game.effects.play(_fx("tj_echo"), at + Vector2(0, -12))
	var near := _game.enemies.filter(func(other): return other != enemy and not other.is_thing and other.position.distance_to(at) <= Balance.TJ_ECHO_REACH)
	near.sort_custom(func(a, b): return a.position.distance_squared_to(at) < b.position.distance_squared_to(at))
	_strike_extra(enemy, damage)
	for other: Enemy in near.slice(0, Balance.TJ_ECHO_MORE):
		_strike_extra(other, damage * 0.5)


# --- 스킬 ---

## 마력베기: 가까운 적에게서 비켜나는 쪽으로 짧게 옮긴다.
func slip() -> void:
	if not _player.timje.ready_slip():
		return
	var side := _player.facing.orthogonal()
	var foe := _nearest(_seen())
	if foe and side.dot(foe.position - _player.position) > 0.0:
		side = -side
	_player.dash(side * Balance.TJ_SLIP, 0.12)
	_player.office.untouchable = maxf(_player.office.untouchable, Balance.TJ_SLIP_TIME)


func _in_arc(way: Vector2, radius: float, half_angle: float) -> Array[Enemy]:
	var from := _middle()
	return _game.targets_in(func(at: Vector2):
		var gap := at - from
		return gap.length() <= Enemy.RADIUS or gap.length() <= radius + Enemy.RADIUS and absf(way.angle_to(gap)) <= deg_to_rad(half_angle))


## 모으며베기: 두 번 베고 기를 얻는다.
func _cast_tj_charge() -> void:
	if not _is_copy:
		_player.timje.add_charge()
	var radius := _range() * Balance.TJ_CHARGE_ARC.x
	for i in Balance.TJ_CHARGE.size():
		if i > 0 and not await _wait(Balance.HIT_GAP):
			return
		var way := _player.facing
		_play("tj_charge", _middle(), way.angle(), radius / CHARGE_DRAWN, false, (way.x < 0.0) != (i == 1))
		for enemy in _in_arc(way, radius, Balance.TJ_CHARGE_ARC.y):
			_hit("tj_charge", enemy, _stats.roll_damage("str") * Balance.TJ_CHARGE[i], way * 60.0)


## 기써베기: 기가 있는 만큼 다시 벤다. 베낀 것은 기 없이 두 번 벤다.
func _cast_tj_gi() -> void:
	var count := 1
	if _is_copy:
		count = 2
	else:
		while count < Balance.TJ_GI_MOST and _player.timje.spend_charge():
			count += 1
	var radius := _range() * Balance.TJ_GI_ARC.x
	for i in count:
		if i > 0 and not await _wait(Balance.TJ_GI_GAP):
			return
		var way := _player.facing
		_play("tj_gi", _middle(), way.angle(), radius / GI_DRAWN, false, (way.x < 0.0) != (i % 2 == 1))
		_game.shake(2.0)
		for enemy in _in_arc(way, radius, Balance.TJ_GI_ARC.y):
			_hit("tj_gi", enemy, _stats.roll_damage("str") * Balance.TJ_GI, way * 120.0)


## 선혈의 창: 체력을 써서 창 셋을 던진다. 체력이 낮으면 쓰지 않는 대신 약하다.
func _cast_tj_lance() -> void:
	var power := 1.0
	if _player.timje.is_low():
		power = Balance.TJ_LANCE_LOW
	else:
		_player.timje.harm(Balance.TJ_LANCE_COST)
		_play("tj_flow", _middle())
	var length := _range() * Balance.TJ_LANCE_REACH
	for i in Balance.TJ_LANCE.size():
		if i > 0 and not await _wait(Balance.TJ_LANCE_GAP):
			return
		var way := _player.facing
		_game.effects.fly(_fx("tj_lance"), _middle(), way, length, 0.2)
		for enemy in _in_front(length, Balance.TJ_LANCE_HALF):
			_hit("tj_lance", enemy, _stats.roll_damage("mag") * Balance.TJ_LANCE[i] * power, way * 50.0)


## 불반의 파편: 켜고 끈다. 쿨타임은 끈 뒤에 돈다.
func _cast_tj_shard() -> void:
	var timje := _player.timje
	if timje.is_on:
		timje.turn_off()
		return
	timje.turn_on()
	_player.shorten_cooldown("tj_shard", INF)
	_play("tj_shard", _middle())
	_game.shake(2.0)


## 팀제ㅡ혈류 전환
func _cast_tj_flow() -> void:
	var lost := _player.timje.harm(Balance.TJ_FLOW_COST)
	if lost > 0.0:
		_player.raise_shield(lost * Balance.TJ_FLOW_RATIO, Balance.TJ_FLOW_TIME)
	_player.timje.flow_left = Balance.TJ_FLOW_GUARD_TIME
	_play("tj_flow", _middle())

class_name CeresSkills
extends SkillCaster
## 세레스의 스킬. 두 자루의 총으로 탄창을 비우며 쏘고, 맞은 적에게 광휘를 쌓는다.

const TRACE_TIME := 0.16
const SHOT_TIME := 0.24 ## [ 서부 총잡이 ]의 총알이 지나가고 연기가 걷히는 시간
const GOLD_LIGHT := Color("fff6cf")
const GOLD_DARK := Color("c8902c")
const STEEL := Color("8ea2bd")

var _traces: Array[Dictionary] = [] ## 총알이 지나간 자리. {from, to, age, holy, gray, shot}
var _lit := {} ## 이번 스킬로 광휘를 더 얻은 적
var _cracker_wait := 0.0
var _cracker_frame := -1 ## 폭죽이 나올지 마지막으로 굴린 프레임. 여럿이 함께 맞아도 한 번만 굴린다.
var _jelly_wait := 0.0


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if not is_copy:
		_player.ceres.noted.connect(func(text): game.note(text, Ceres.HOLY))
		_player.ceres.fired.connect(_on_fired)


## 베낀 스킬은 은탄으로 친다.
func _is_holy() -> bool:
	return _player.ceres.is_holy and not _is_copy


# --- 총알 ---

## 총구의 불꽃과 총알이 지나간 자리
func trace(from: Vector2, to: Vector2, holy: bool, gray := false) -> void:
	if _is_gun() and not gray:
		_fire(to, holy)
		return
	var way := from.direction_to(to)
	_traces.append({"from": from + way * 10.0, "to": to, "age": 0.0, "holy": holy, "gray": gray, "shot": false})
	_game.effects.launch("trace", from + way * 10.0, [to, holy, gray])
	_game.effects.play("bang_holy" if holy else "bang", from + way * 12.0, way.angle(), 1.0, gray, false, COPY_TINT if _is_copy else Color.WHITE)
	queue_redraw()


## [ 서부 총잡이 ]의 리볼버. 뻗은 총의 총구에서 불꽃과 총알이 나간다.
func _fire(to: Vector2, holy: bool) -> void:
	var hero := _player.hero
	var chest := _player.position + Vector2(0, -30)
	var is_second := hero.move_name() == "rapid2"
	var way := chest.direction_to(to)
	if hero.move_name().begins_with("rapid") and way.x * hero.side() < -0.35: # 잇따라 쏠 때는 등 뒤의 적 때문에 몸을 돌리지 않는다.
		var front := _player.position + SkinMoves.muzzle(Vector2(hero.side(), 0), hero.side(), is_second)
		_play("bang_holy" if holy else "bang", front, 0.0 if hero.side() > 0.0 else PI, 1.0, false, hero.side() < 0.0)
		_draw_line(chest + way * minf(24.0, chest.distance_to(to) * 0.5), to, holy)
		return
	var tip := _player.position + SkinMoves.muzzle(way, hero.side(), is_second)
	if chest.distance_to(to) < chest.distance_to(tip) + 8.0: # 코앞의 적은 총구가 지나치지 않게 당겨 쏜다.
		tip = chest.lerp(to, 0.5)
	_fire_from(tip, to, holy)


## 불꽃놀이!: 하늘로 든 두 총을 번갈아 쏘아 올린다.
func _fire_up(turn: int, holy: bool) -> void:
	var tip := _player.position + Vector2(_player.hero.side() * (13.0 if turn == 0 else -15.0), -65.0)
	_fire_from(tip, tip + Vector2(0, -150), holy)


func _fire_from(tip: Vector2, to: Vector2, holy: bool) -> void:
	var way := tip.direction_to(to)
	_draw_line(tip, to, holy)
	_play("bang_holy" if holy else "bang", tip, way.angle(), 1.0, false, way.x < 0.0)


func _draw_line(from: Vector2, to: Vector2, holy: bool) -> void:
	_traces.append({"from": from, "to": to, "age": 0.0, "holy": holy, "gray": false, "shot": true})
	_game.effects.launch("trace", from, [to, holy, false, true])
	queue_redraw()


## 베낀 스킬은 본래 것이다.
func _is_gun() -> bool:
	return not _is_copy and _player.hero.costume == SkinMoves.GUNNER


## 입은 스킨에 맞는 그림으로 그린다.
func _play(sheet: String, at: Vector2, angle := 0.0, size := 1.0, gray := false, mirrored := false) -> void:
	super(sheet if _is_copy or gray else _player.hero.fx(sheet), at, angle, size, gray, mirrored)


func spark(at: Vector2, holy: bool, gray := false) -> void:
	_play("bang_hit_holy" if holy else "bang_hit", at, 0.0, 1.0, gray)


## 광휘를 쌓는다. 피해는 쌓을 때의 민첩으로 정해진다.
func shine(enemy: Enemy, count: int) -> void:
	if enemy in _game.enemies and count > 0:
		enemy.ills.add_radiance(count, _player.stats.total("agi") * Balance.RADIANCE_POWER * _ratio())


## Q/E/R이 맞은 적은 광휘를 더 얻는다. 스킬 한 번에 한 번
func _shine_more(enemy: Enemy, count := 0) -> void:
	if not _lit.has(enemy):
		_lit[enemy] = true
		count += Balance.RADIANCE_MORE
	shine(enemy, count)


func _ratio() -> float:
	return _player.damyeon.copy_ratio() if _is_copy else 1.0


## 탕!이 맞았다. 반짝반짝!이 준비되어 있으면 광휘만큼 더 아프다.
func on_bang(enemy: Enemy, holy: bool, primed: bool) -> void:
	if holy:
		shine(enemy, 1)
	if primed:
		shine(enemy, Balance.SPARKLE_RADIANCE)


## 반짝반짝!으로 그 적에게 더하는 피해. 이번에 쌓일 광휘까지 센다.
func sparkle_damage(enemy: Enemy, holy: bool) -> float:
	var count := mini(enemy.ills.radiance + Balance.SPARKLE_RADIANCE + (1 if holy else 0), Balance.RADIANCE_MAX)
	return count * _player.stats.total("agi") * Balance.SPARKLE_POWER


## 스킬에 쓴 탄을 치우고, 이번 스킬에 곱할 값을 돌려준다.
func _open_fire(count: int) -> float:
	_lit = {}
	if _is_copy:
		return 1.0
	var power := _player.ceres.chariot_power() * _player.ceres.holy_power()
	_player.ceres.spend(count)
	_player.ceres.is_primed = _player.passive("sparkle") > 0.0
	return power


# --- 스킬 ---

## 펑!펑!: 가까운 적에게 두 발이 차례로 터진다.
func _cast_bang_bang() -> void:
	var holy := _is_holy()
	var power := _open_fire(Techs.SKILLS.bang_bang.ammo)
	var lit := _lit
	var has_hit := false
	for i in 2:
		if i > 0 and not await _wait(0.24):
			return
		_lit = lit
		_ready_copy()
		var at := _aim_at(_range() * Balance.POP_REACH)
		if not _is_gun(): # [ 서부 총잡이 ]는 쏘지 않고 다이너마이트를 던진다.
			trace(_middle(), at, holy)
		_play("pop_bang", at)
		_game.shake(2.0)
		var struck := _in_circle(at, Balance.POP_RADIUS)
		for enemy in struck:
			var dice := _stats.roll_damage("agi") * (0.9 if i == 0 else 1.1) * power * (1.0 + Balance.POP_MORE if has_hit else 1.0)
			if not _hit("bang_bang", enemy, dice, at.direction_to(enemy.position) * 90.0):
				_shine_more(enemy, 1 if has_hit else 0)
		has_hit = not struck.is_empty()


## 불꽃놀이!: 넓은 불꽃이 두 번 터진다.
func _cast_fireworks() -> void:
	var holy := _is_holy()
	var power := _open_fire(Techs.SKILLS.fireworks.ammo)
	var lit := _lit
	var at := _aim_at(_range() * Balance.POP_REACH)
	for i in 2:
		if i > 0 and not await _wait(0.36):
			return
		_lit = lit
		_ready_copy()
		if _is_gun():
			_fire_up(i, holy)
		else:
			trace(_middle(), at, holy)
		_play("firework", at, i * (PI / 6.0 if _is_gun() else PI / 9.0), Balance.FIREWORK_RADIUS / 64.0)
		_game.shake(3.0)
		for enemy in _in_circle(at, Balance.FIREWORK_RADIUS):
			if not _hit("fireworks", enemy, _stats.roll_damage("agi") * (0.9 if i == 0 else 1.4) * power, at.direction_to(enemy.position) * 70.0):
				_shine_more(enemy)


## 탕!탕!탕!탕!탕!...+: 남은 탄을 모두 쏜다. 처음 쏜 탄의 짝수 번째가 맞으면 한 발씩 더 나간다.
func _cast_bang_rapid() -> void:
	var holy := _is_holy()
	var count: int = Techs.SKILLS.bang_rapid.ammo if _is_copy else _player.ceres.ammo
	var power := _open_fire(count) * (1.0 + (count - 1) * Balance.RAPID_MORE)
	var lit := _lit
	var more := 0
	var shot := 0
	while shot < count + more:
		if shot > 0 and not await _wait(Balance.RAPID_GAP):
			return
		_lit = lit
		_ready_copy()
		var is_first := shot < count
		shot += 1
		var from := _middle() + Vector2(0, -3 if shot % 2 == 0 else 3)
		var targets := _line_up(2 if holy else 1)
		_player.hero.strike()
		_player.hero.act("bang_rapid")
		if targets.is_empty():
			trace(from, from + _player.facing * _range() * 3.0, holy)
			continue
		trace(from, targets[-1].position + Vector2(0, -9), holy)
		_game.aimed = targets.size()
		for enemy in targets:
			spark(enemy.position + Vector2(0, -9), holy)
			if not _hit("bang_rapid", enemy, _stats.roll_damage("agi") * 0.5 * power, from.direction_to(enemy.position) * 40.0):
				_shine_more(enemy, shot % 2)
		if is_first and shot % 2 == 0:
			more += 1


## 가장 가까운 적과, 꿰뚫을 때는 그 뒤에 있는 적까지
func _line_up(count: int) -> Array[Enemy]:
	var seen := _seen()
	var list: Array[Enemy] = []
	var first := _nearest(seen)
	if first == null:
		return list
	list.append(first)
	var from := _middle()
	var way := from.direction_to(first.position + Vector2(0, -9))
	seen.sort_custom(func(a, b): return a.position.distance_squared_to(from) < b.position.distance_squared_to(from))
	for enemy in seen:
		if list.size() < count and enemy != first and _game.in_line(enemy.position + Vector2(0, -9) - from, way, 400.0, 14.0):
			list.append(enemy)
	return list


## 터뜨릴 자리. 닿는 거리의 가장 가까운 적이고, 없으면 바라보는 쪽 앞이다.
func _aim_at(reach: float) -> Vector2:
	var enemy := _nearest(_seen())
	if enemy == null:
		return _middle() + _player.facing * reach * 0.6
	return _middle() + (enemy.position + Vector2(0, -7) - _middle()).limit_length(reach)


## 기다리는 사이 다른 스킬을 베꼈더라도 이 스킬의 비율로 굴린다.
func _ready_copy() -> void:
	if _is_copy:
		(_stats as CopyStats).ratio = _player.damyeon.copy_ratio()


# --- 반짝!펑! ---

func _on_fired() -> void:
	if _player.passive("sparkle_bomb") <= 0.0 or randf() >= Balance.BOMB_CHANCE:
		return
	var target := _nearest(_seen())
	if target == null:
		return
	_player.heal(_player.stats.max_hp() * Balance.BOMB_HEAL)
	_shoot("sparkle", target, func(enemy: Enemy, _way: Vector2):
		var at := enemy.position + Vector2(0, -7)
		_play("sparkle_bomb", at)
		for near in _in_circle(at, Balance.BOMB_RADIUS):
			var sides := int((_player.stats.total("str") + _player.stats.total("agi")) / 2.0)
			_strike_extra(near, _player.stats.throw_damage(1, sides) * _player.stats.skill_mult())
			shine(near, Balance.BOMB_RADIANCE))


# --- 아이템 ---

## 반짝이는 폭죽 상자: 공격이 맞으면 가끔 시야 안의 무작위 적에게 폭죽이 날아간다.
func pop_cracker() -> void:
	var chance := _player.inventory.effect("cracker")
	var frame := Engine.get_process_frames()
	if chance <= 0.0 or _cracker_wait > 0.0 or _cracker_frame == frame:
		return
	_cracker_frame = frame
	if randf() >= chance:
		return
	var far := _player.sight()
	var seen := _game.enemies.filter(func(enemy): return not enemy.is_thing and enemy.hp > 0.0 and enemy.position.distance_to(_player.position) <= far)
	if seen.is_empty():
		return
	_cracker_wait = Balance.CRACKER_WAIT
	_shoot("sparkle", seen.pick_random(), func(enemy: Enemy, _way: Vector2):
		_game.effects.play("sparkle_bomb", enemy.position + Vector2(0, -7))
		var damage := _player.stats.roll_damage("str") * Balance.CRACKER_POWER * _player.power()
		if not _game.extra_hit(enemy, damage, EXTRA_COLOR) and enemy in _game.enemies:
			_game.terra_skills.scorch(enemy, damage, Balance.CRACKER_SCORCH))


## 해파리 우산: SPACE 스킬이 맞으면 가끔 촉수가 나와 맞은 적을 모두 한 번 더 친다. owner는 그 스킬의 주인
func on_space_hit(targets: Array[Enemy], owner_name: String) -> void:
	if _jelly_wait > 0.0 or randf() >= _player.inventory.effect("jelly"):
		return
	_jelly_wait = Balance.JELLY_WAIT
	var pick := randf()
	var kind := "descend" if pick < Balance.JELLY_DESCEND else "proof" if pick < Balance.JELLY_DESCEND + Balance.JELLY_PROOF else "sense"
	var best := PlayerStats.ORDER[0]
	for stat in PlayerStats.ORDER:
		if _player.stats.total(stat) > _player.stats.total(best):
			best = stat
	for enemy in targets:
		_game.effects.play("tentacle_" + kind, enemy.position + Vector2(0, -9))
		_strike_extra(enemy, _player.stats.roll_damage(best) * Balance.JELLY_POWER[kind])
	if kind == "sense":
		_player.heal(_player.stats.max_hp() * Balance.JELLY_HEAL)
	elif kind == "proof" and owner_name == Ceres.ID:
		_player.ceres.add_ammo(1)
	elif kind == "proof":
		_player.gain_mp(Balance.JELLY_MP)


# --- 그리기 ---

func _process(delta: float) -> void:
	super(delta)
	_cracker_wait = maxf(_cracker_wait - delta, 0.0)
	_jelly_wait = maxf(_jelly_wait - delta, 0.0)
	if _traces.is_empty():
		return
	for line in _traces:
		line.age += delta
	_traces = _traces.filter(func(line): return line.age < trace_time(line))
	queue_redraw()


## 은탄은 은색 선, 신성탄은 금색 선이 앞으로 지나가며 가늘어진다.
func _draw() -> void:
	super()
	for line in _traces:
		draw_trace(self, line)


static func trace_time(line: Dictionary) -> float:
	return SHOT_TIME if line.shot else TRACE_TIME


## 놋쇠빛 총알 하나가 달궈진 꼬리를 끌고 곧게 날아가고, 지나간 자리에 옅은 화약 연기가 남는다.
static func _draw_shot(on: CanvasItem, line: Dictionary) -> void:
	var t: float = line.age / SHOT_TIME
	var length: float = line.from.distance_to(line.to)
	var head := minf(length * (0.35 + t * 3.2), length)
	var is_flying := t < 0.24
	on.draw_set_transform(line.from.round(), line.from.angle_to_point(line.to))
	var veil := Color("d8cabc") if not line.holy else Color("f6e2a4")
	for i in int(head / 6.0): # 연기는 띄엄띄엄 부풀었다가 걷힌다.
		var puff := 1.0 + float((i * 7) % 3) * 0.5
		if t > 0.12:
			on.draw_rect(Rect2(i * 6.0, -puff * 0.5 + sin(i * 1.7) * t * 2.0, 5.0, puff), Color(veil, 0.5 * (1.0 - t)))
	if is_flying:
		var tail := minf(head, 46.0)
		var hot := Color("f08228") if not line.holy else Color("f0b830")
		on.draw_rect(Rect2(head - tail, -1.0, tail, 2.0), Color(hot, 0.75))
		on.draw_rect(Rect2(head - tail * 0.5, -1.5, tail * 0.5, 3.0), hot)
		on.draw_rect(Rect2(head - tail * 0.35, -0.5, tail * 0.35, 1.0), Color("fffbe8"))
		on.draw_rect(Rect2(head - 5.0, -2.0, 6.0, 4.0), Color("7c4e1c")) # 총알
		on.draw_rect(Rect2(head - 5.0, -1.0, 7.0, 2.0), Color("ffe08a") if line.holy else Color("e8eef8"))
	on.draw_set_transform(Vector2.ZERO)


static func draw_trace(on: CanvasItem, line: Dictionary) -> void:
	if line.shot:
		_draw_shot(on, line)
		return
	var t: float = line.age / TRACE_TIME
	var length: float = line.from.distance_to(line.to)
	var way: Vector2 = line.from.direction_to(line.to)
	var bright: Color = GOLD_LIGHT if line.holy else Color.WHITE
	var dim: Color = (GOLD_DARK if line.holy else STEEL) if not line.gray else Color("8a8a8a")
	var step := 3.0
	for i in int(length / step):
		var k := i * step / maxf(length, 1.0)
		if k < t * 1.2 - 0.35 or k > t * 4.0 + 0.2:
			continue
		var at: Vector2 = (line.from + way * i * step).round()
		var side := 4.0 if line.holy and t < 0.5 else 3.0 if t < 0.4 else 2.0
		on.draw_rect(Rect2(at - Vector2.ONE * floorf(side / 2.0), Vector2.ONE * side), dim)
		on.draw_rect(Rect2(at - Vector2.ONE * floorf(side / 4.0), Vector2.ONE * maxf(side - 2.0, 1.0)), bright)

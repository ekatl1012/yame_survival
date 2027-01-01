class_name ShinwooSkills
extends SkillCaster
## 한신우의 스킬: 세 발의 총성, 한신우ㅡ연사, 구멍, 상처 입은 자의 걸음, 한신우ㅡ삼검식. 미지의 검술의 연출과 아이템도 맡는다.

const CHEST := Vector2(0, -12)
const THORN := preload("res://assets/effects/sw_thorn_wrap.png")
## 그림에 그려진 크기
const PIERCE_DRAWN := 70.0
const CLEAVE_DRAWN := 156.0
const REND_DRAWN := 74.0
const SPACE_DRAWN := 66.0
const MACE_DRAWN := 62.0
const ONE_DRAWN := Vector2(120, 130)
const TWO_DRAWN := 300.0
const THREE_DRAWN := 170.0
const NUMBER_HEIGHT := 12.0

var _burst_left := 0.0
var _burst_wait := 0.0
var _burst_shots := 0
var _wrapped := {} ## 가시덩굴이 감긴 팀원: 남은 시간
var _told_thorn := false
var _last_thorn := 0.0
var _bracer_wait := 0.0
var _look_wait := 0.0
var _passed := 0.0


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	var state := _player.shinwoo
	state.noted.connect(func(text): game.note(text, Shinwoo.LIGHT))
	state.bloomed.connect(func():
		_play("sw_bloom", _middle())
		_game.flash(Shinwoo.LIGHT, 0.3, 0.3))
	state.dropped.connect(func(): _player.hero.act("sw_daze"))
	state.released.connect(_release)
	state.crowned.connect(_crown)
	state.shared.connect(func():
		for friend in _player.friends:
			if not friend.dead:
				friend.bond.take_together(Balance.SW_TOGETHER_TIME))


# --- SPACE ---

## 미지의 검술과 철퇴의 연출. 아군이 쓰면 흐리다.
func draw_strike(strike: String, origin: Vector2, direction: Vector2, reach: float, targets: Array[Enemy], gray: bool) -> void:
	var data: Dictionary = Techs.STRIKES[strike]
	reach *= data.reach
	var way := direction
	var mirrored := direction.x < 0.0
	match strike:
		"sw_pierce":
			var far := reach * 0.8
			if not targets.is_empty():
				var gap := targets[0].position + CHEST - origin
				way = gap.normalized() if gap.length() > 4.0 else direction
				far = clampf(gap.length() + 12.0, 34.0, reach + 12.0)
			_game.effects.play(strike, origin + way * far / 2.0, way.angle(), far / PIERCE_DRAWN, gray, way.x < 0.0)
		"sw_cleave":
			var length := reach * Balance.THRUST_REACH
			_game.effects.play(strike, origin + way * length / 2.0, way.angle(), length / CLEAVE_DRAWN, gray, mirrored)
		"sw_rend":
			_game.effects.play(strike, origin, way.angle(), reach / REND_DRAWN, gray, mirrored)
		"sw_space":
			_game.effects.play(strike, origin + way * reach * Balance.SLAM_FORWARD, 0.0, reach * Balance.SLAM_RADIUS / SPACE_DRAWN, gray)
			if not gray:
				_game.shake(3.5)
		"sw_mace":
			_game.effects.play_behind(strike, origin + Vector2(0, 9), reach / MACE_DRAWN)
			if not gray:
				_game.shake(3.0)


## SPACE를 휘두른 뒤. struck는 실제로 다친 적
func on_swing(strike: String, struck: Array[Enemy]) -> void:
	var state := _player.shinwoo
	if not struck.is_empty():
		if strike in Shinwoo.SPACES:
			state.on_space_hit(struck.any(func(enemy): return enemy.is_boss))
		_count_up(struck)
	if strike == Shinwoo.MACE:
		for enemy in struck:
			if enemy.hp <= 0.0 or enemy not in _game.enemies:
				state.on_mace_kill()
	if strike in Shinwoo.SPACES:
		state.after_swing(strike)
	else:
		state.swings += 1
	var every := int(_player.passive("sw_missile"))
	if every > 0 and state.swings % every == 0:
		_fire_missile()


func _fire_missile() -> void:
	var foe := _nearest(_seen())
	if foe:
		_shoot("sw_missile", foe, func(enemy: Enemy, _way: Vector2):
			_play("sw_boom", enemy.position + CHEST)
			_strike_extra(enemy, _stats.roll_damage("mag") * _stats.skill_mult()))


# --- 미지수의 검 ---

func _count_up(struck: Array[Enemy]) -> void:
	if not _player.shinwoo.has_number() or not _player.shinwoo.count_up():
		return
	var foe := _nearest(struck.filter(func(enemy): return is_instance_valid(enemy) and enemy in _game.enemies))
	_game.note("미지수: 꼭 맞음", Shinwoo.GOLD)
	if foe == null:
		return
	_play("sw_match", foe.position + CHEST)
	_game.shake(5.0)
	if foe.is_boss:
		_game.extra_hit_from("sw_unknown", foe, _stats.roll_damage("str", Balance.SW_NUMBER_DICE) * _player.power(), Shinwoo.GOLD)
	else:
		_game.extra_hit_from("sw_unknown", foe, foe.hp + 1.0, Shinwoo.GOLD)


func _draw() -> void:
	super()
	for id: int in _wrapped: # 팀원을 감은 가시덩굴
		var mate: Player = _game.coop.others.get(id) if _game.coop else null
		if is_instance_valid(mate) and not mate.dead:
			_draw_thorn(mate.position, _wrapped[id])
	if _is_copy or _player.dead:
		return
	var state := _player.shinwoo
	if state.has_number() and state.goal > 0:
		var foe := _nearest(_seen())
		if foe:
			var at := foe.position + Vector2(0, -foe.height() - NUMBER_HEIGHT)
			write(self, at, "%d/%d" % [state.counted, state.goal])
	if state.thorn_left > 0.0:
		_draw_thorn(_player.position, state.thorn_left)


func _draw_thorn(at: Vector2, left: float) -> void:
	if left <= 1.5 and fmod(left, 0.3) <= 0.12: # 끝나기 전에 깜빡인다.
		return
	var size := Vector2(THORN.get_width() / 6.0, THORN.get_height())
	draw_texture_rect_region(THORN, Rect2((at + Vector2(-size.x / 2.0, -size.y + 8.0)).round(), size), Rect2(Vector2(int(_passed * 8.0) % 6 * size.x, 0), size))


## 다인전: 가시덩굴이 감기고 풀리는 것을 팀원에게 알린다.
func _share_thorn(delta: float) -> void:
	var left := 0.0 if _player.dead else _player.shinwoo.thorn_left
	if (left > 0.0) != _told_thorn or left > _last_thorn:
		_told_thorn = left > 0.0
		Party.now.tell("sw_thorn", [left])
	_last_thorn = left
	for id: int in _wrapped.keys():
		_wrapped[id] -= delta
		if _wrapped[id] <= 0.0:
			_wrapped.erase(id)


func on_thorn(from: int, args: Array) -> void:
	_wrapped[from] = clampf(args[0], 0.0, 60.0)


static func write(on: CanvasItem, at: Vector2, text: String) -> void:
	on.draw_set_transform(at.round(), 0.0, Vector2.ONE / Balance.BASE_ZOOM)
	on.draw_string_outline(UiKit.REGULAR, Vector2(-100, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 200, 24, 10, UiKit.NIGHT)
	on.draw_string(UiKit.REGULAR, Vector2(-100, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 200, 24, Shinwoo.GOLD)
	on.draw_set_transform(Vector2.ZERO)


# --- 세 발의 총성, 연사, 구멍 ---

## 시야 안에서 체력이 가장 많은 적
func _toughest() -> Enemy:
	var best: Enemy = null
	for enemy in _seen():
		if not enemy.is_thing and (best == null or enemy.hp > best.hp):
			best = enemy
	return best


func _cast_sw_shots() -> void:
	if not await _wait(0.1):
		return
	for i in 3:
		if i > 0 and not await _wait(Balance.SW_SHOTS_GAP):
			return
		var foe := _toughest()
		if foe == null:
			continue
		var from := _muzzle(_player.position.direction_to(foe.position))
		_play("sw_flash", from, from.angle_to_point(foe.position + CHEST))
		_shoot("sw_bullet", foe, func(enemy: Enemy, way: Vector2):
			_play("sw_shots", enemy.position + CHEST, way.angle())
			_game.shake(1.6)
			_hit("sw_shots", enemy, _stats.roll_damage("mag") * Balance.SW_SHOTS_POWER, way * 50.0), from)


func _muzzle(way: Vector2) -> Vector2:
	return _player.position + Vector2(0, -24) + way * 22.0


func _cast_sw_burst() -> void:
	_burst_left = _time(Balance.SW_BURST_TIME)
	_burst_wait = 0.0
	_burst_shots = Balance.SW_BURST_COUNT


func _step_burst(delta: float) -> void:
	if _burst_left <= 0.0:
		return
	_burst_left -= delta
	if _player.dead or _player.is_staggered() or _player.stunned > 0.0 or _game.foes_left() <= 0:
		_burst_left = 0.0
		return
	var every := Balance.SW_BURST_TIME / Balance.SW_BURST_COUNT
	_burst_wait -= delta
	if _burst_wait > 0.0 or _burst_shots <= 0:
		return
	_burst_wait += every
	_burst_shots -= 1
	if _player.hero.move_name() in ["", "burst"]: # 다른 공격을 하는 동안에는 그 동작을 끊지 않는다.
		_player.hero.act("sw_burst")
	var way := _player.facing.rotated(deg_to_rad(randf_range(-Balance.SW_BURST_TURN, Balance.SW_BURST_TURN)))
	var from := _middle()
	var length := _range() * Balance.SW_BURST_REACH
	var found := _game._first_hit(_game.targets_in(func(at: Vector2): return at.distance_to(from) <= Enemy.RADIUS or _game.in_line(at - from, way, length, 6.0)), from, 1)
	var muzzle := _muzzle(way)
	var goal := from + way * length if found.is_empty() else found[0].position + CHEST
	_play("sw_flash", muzzle, muzzle.angle_to_point(goal), 0.7)
	_game.effects.span("sw_burst", muzzle, goal)
	if not found.is_empty():
		_game.aimed = 1
		_hit("sw_burst", found[0], _stats.roll_damage("mag") * Balance.SW_BURST_POWER, way * 20.0)


func _cast_sw_hole() -> void:
	_play("sw_charge", _muzzle(_player.facing))
	if not await _wait(Balance.SW_HOLE_CHARGE):
		return
	var way := _player.facing
	var from := _middle()
	_game.effects.span("sw_hole", _muzzle(way), from + way * Balance.SW_HOLE_LENGTH)
	_play("sw_flash", _muzzle(way), way.angle(), 1.8)
	_game.shake(6.0)
	var dice := randi_range(1, 4)
	_game.note("마력 주사위 %d개" % dice, Shinwoo.LIGHT)
	for enemy in _game.targets_in(func(at: Vector2): return at.distance_to(from) <= Enemy.RADIUS or _game.in_line(at - from, way, Balance.SW_HOLE_LENGTH, Balance.SW_HOLE_HALF)):
		_hit("sw_hole", enemy, _stats.roll_damage("mag", dice) * Balance.SW_HOLE_POWER, way * 160.0)
	_play("sw_sun", _player.position + Vector2(0, -46))
	_game.unru_skills.decoy.position = _player.position
	_player.shinwoo.hidden_left = maxf(_player.shinwoo.hidden_left, _time(Balance.SW_HOLE_HIDE))


# --- 상처 입은 자의 걸음 ---

func _cast_sw_thorn() -> void:
	_player.shinwoo.thorn_left = _time(Balance.SW_THORN_TIME)
	_play("sw_thorn", _player.position + Vector2(0, -14))
	_game.shake(3.0)


# --- 삼검식 ---

func _cast_sw_blade() -> void: # 별에 적힌 이름. 실제로는 일검, 이검, 삼검으로 나간다.
	call("_cast_" + Shinwoo.BLADES[_player.shinwoo.blade_at])


func _cast_sw_one() -> void:
	_swing("sw_one", 2, func(way: Vector2):
		var size := _stretch()
		_play("sw_one", _middle() + way * ONE_DRAWN.x * 0.42 * size, way.angle(), size, false, way.x < 0.0)
		_game.shake(5.0)
		return func(at: Vector2): return _in_box(at - _middle(), way, Vector2(-14, Balance.SW_ONE_BOX.x) * size, Balance.SW_ONE_BOX.y * size))


func _cast_sw_two() -> void:
	_swing("sw_two", 3, func(way: Vector2):
		var size := _stretch()
		_play("sw_two", _middle() + way * TWO_DRAWN * 0.5 * size, way.angle(), size, false, way.x < 0.0)
		_game.shake(7.0)
		return func(at: Vector2): return _in_box(at - _middle(), way, Vector2(-14, Balance.SW_TWO_BOX.x) * size, Balance.SW_TWO_BOX.y * size))


func _cast_sw_three() -> void:
	_swing("sw_three", 5, func(_way: Vector2):
		var radius := Balance.SW_THREE_RADIUS * _stretch()
		var from := _middle()
		_play("sw_three", from, 0.0, radius / THREE_DRAWN)
		_game.shake(11.0)
		_game.flash(Shinwoo.GOLD, 0.35, 0.3)
		return func(at: Vector2): return at.distance_to(from) <= radius + Enemy.RADIUS)


func _stretch() -> float:
	return _range() / Balance.ATTACK_RANGE


static func _in_box(offset: Vector2, way: Vector2, along: Vector2, half: float) -> bool:
	var far := offset.dot(way)
	return far >= along.x - Enemy.RADIUS and far <= along.y + Enemy.RADIUS and absf(offset.dot(way.orthogonal())) <= half + Enemy.RADIUS


## 태운 뒤 무겁게 들어 올렸다가 벤다. cut은 연출을 그리고 닿는 자리를 돌려준다.
func _swing(blade: String, dice: int, cut: Callable) -> void:
	var at := Shinwoo.BLADES.find(blade)
	var ratio := _player.shinwoo.burn(blade)
	_play("sw_gather", _middle(), 0.0, 1.0 + at * 0.35)
	if not await _wait(Balance.SW_BLADE_WIND[at] + Balance.SW_BLADE_LAG):
		return
	var power := 1.0 + minf(ratio * Balance.SW_BLADE_MORE[at], Balance.SW_BLADE_MOST[at])
	var extra := {"pierce": true} if _player.passive("sw_cutall") > 0.0 else {}
	var from := _middle()
	for enemy in _game.targets_in(cut.call(_player.facing)):
		_hit(blade, enemy, _stats.roll_damage("str", dice) * power, from.direction_to(enemy.position) * 180.0, extra)
	_player.shinwoo.land(blade, ratio) # 버프는 이 칼이 떨어진 다음부터 붙는다.


# --- 맞을 때 ---

func _release() -> void:
	_play("sw_release", _middle())
	for enemy in _game.targets_in(func(at: Vector2): return at.distance_to(_middle()) <= Balance.SW_RELEASE_RADIUS + Enemy.RADIUS, false):
		_strike_extra(enemy, _stats.roll_damage("vit") * _player.passive("sw_release"))


func _crown() -> void:
	var hurt: Array[Fighter] = []
	for ally in _allies():
		if ally is Player or ally is Summon:
			hurt.append(ally)
	if hurt.is_empty():
		_player.heal(_player.stats.max_hp() * _player.inventory.effect("sw_crown") * 0.5)
		return
	hurt.sort_custom(func(a, b): return a.hp / a.stats.max_hp() < b.hp / b.stats.max_hp())
	var ally := hurt[0]
	_player.terra.give_heal([ally] as Array[Fighter], ally.stats.max_hp() * _player.inventory.effect("sw_crown"))


## 나를 뺀, 서 있는 우리 편
func _allies() -> Array[Fighter]:
	var list: Array[Fighter] = []
	for ally in _player.terra.company() + _game._helpers():
		if is_instance_valid(ally) and not ally.dead:
			list.append(ally)
	return list


# --- 매 프레임 ---

func _process(delta: float) -> void:
	super(delta)
	_step_burst(delta)
	if _is_copy:
		return
	_passed += delta
	var state := _player.shinwoo
	_look_wait -= delta
	if _look_wait <= 0.0:
		_look_wait = Balance.SW_LOOK_EVERY
		state.company = _allies().size()
		_player.stats.fated = _player.passive("sw_fate") if is_instance_valid(_game.boss) else 0.0
		if state.has_number() and state.goal <= 0:
			state._new_goal()
	if state.is_using() and _player.techs.passive("sw_mace") > 0.0:
		var far: float = _player.stats.attack_range() * Techs.STRIKES.sw_mace.reach * state.reach(Shinwoo.MACE) + Enemy.RADIUS
		state.near = _game.enemies.filter(func(enemy): return not enemy.is_thing and not enemy.is_gulped() and enemy.position.distance_to(_player.position) <= far).size()
	else:
		state.near = 0
	if not _player.dead and state.is_safe() and fmod(state.safe_left, 0.3) < 0.15:
		_player.hero.set_tint(Shinwoo.GOLD)
	if _game.coop:
		_share_thorn(delta)
	_step_bracer(delta)
	queue_redraw()


## 전사의 완갑: 15초마다 반반의 확률로 둘레의 적을 느리게 한다.
func _step_bracer(delta: float) -> void:
	if _player.inventory.effect("sw_bracer") <= 0.0 or _player.dead or _game.foes_left() <= 0:
		return
	_bracer_wait -= delta
	if _bracer_wait > 0.0:
		return
	_bracer_wait = Balance.SW_BRACER_EVERY
	if randf() >= Balance.SW_BRACER_CHANCE:
		return
	_game.note("전사의 표효", Shinwoo.LIGHT)
	_game.effects.wave(_middle(), Balance.SW_BRACER_RADIUS, Shinwoo.LIGHT)
	for enemy in _game.targets_in(func(at: Vector2): return at.distance_to(_player.position) <= Balance.SW_BRACER_RADIUS + Enemy.RADIUS, false):
		var slow := Balance.SW_BRACER_BOSS if enemy.is_boss else _player.inventory.effect("sw_bracer")
		enemy.ills.heel_slow = maxf(slow, enemy.ills.heel_slow if enemy.ills.heel > 0.0 else 0.0)
		enemy.ills.heel = maxf(enemy.ills.heel, Balance.SW_BRACER_TIME)

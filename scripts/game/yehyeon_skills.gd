class_name YehyeonSkills
extends SkillCaster
## 이예현의 Q/E/R 스킬. 심판은 마력으로 태우고, 도살은 근력으로 벤다. 합쳐진 멸, 살, 강림은 둘을 함께 쓴다.

enum Blade { JUDGE, SLAY, BOTH }

const WHITE := Color("e6ebff")
const RED := Color("ff6a6a")
const BOTH := "str+mag"
## 그림 속 길이와 반지름(px)
const FLAME_DRAWN := 100.0
const RAMPAGE_DRAWN := 50.0
const SPIN_DRAWN := 84.0
const DASH_DRAWN := 268.0
const ADVENT_DRAWN := 104.0
const BLADE_FOOT := Vector2(0, -40) ## 그림의 한가운데에서 칼끝까지
const PILLAR_FOOT := Vector2(0, -36)
const JUDGE_FOOT := Vector2(0, -28)
const RAGE_FOOT := Vector2(0, -36)
const ADVENT_FOOT := Vector2(0, -30)

var _looks: YehyeonLooks


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	_player.yehyeon.noted.connect(func(text): game.note(text, WHITE))
	_player.yehyeon.faded.connect(func(): game.effects.play_behind("yeh_rage", _player.position + RAGE_FOOT, 0.8))
	_looks = YehyeonLooks.new()
	add_child(_looks)


func _process(delta: float) -> void:
	super(delta)
	if _is_copy:
		return
	var state := _player.yehyeon
	_looks.position = _player.position
	_looks.is_behind = _player.facing != Vector2.UP
	_looks.costume = _player.hero.costume
	_looks.show_state(delta, state.judge_left > 0.0, state.slay_left > 0.0, state.advent_left > 0.0 and not _player.dead)


## 스킨이 바꾸는 연출. 베낀 스킬은 본래 그림을 쓴다.
func _play(sheet: String, at: Vector2, angle := 0.0, size := 1.0, gray := false, mirrored := false) -> void:
	super(sheet if _is_copy else _player.hero.fx(sheet), at, angle, size, gray, mirrored)


# --- 죄를 묻는 검 ---

## 심판은 죄를 새기고, 도살은 쌓인 죄를 터뜨린다. 합쳐진 스킬은 터뜨린 뒤에 새긴다.
func _judge(skill: String, enemy: Enemy, dice: float, push: Vector2, side: Blade, extra := {}) -> bool:
	var worth := 0.0 if _is_copy else _player.passive("sin_blade")
	if worth > 0.0 and side != Blade.JUDGE and enemy.ills.yeh_sin > 0:
		dice *= 1.0 + worth * enemy.ills.yeh_sin
		enemy.ills.yeh_sin = 0
		_play("yeh_execute", enemy.position + Vector2(0, -12), 0.0, 0.6)
	var is_down := _hit(skill, enemy, dice, push, extra)
	if worth > 0.0 and side != Blade.SLAY and not is_down:
		enemy.ills.yeh_sin = mini(enemy.ills.yeh_sin + 1, Balance.YEH_SIN_MAX)
		enemy.ills.yeh_sin_left = Balance.YEH_SIN_TIME
	return is_down


# --- 심판 ---

## 멸악의 불꽃: 앞으로 흰 불꽃을 부채꼴로 뿜는다.
func _cast_yeh_flame() -> void:
	for enemy in _breathe(_range() * Balance.YEH_FLAME_REACH):
		_judge("yeh_flame", enemy, _stats.roll_damage("mag") * 2.0, _player.facing * 60.0, Blade.JUDGE)
	_game.shake(2.0)


## 불꽃을 뿜고, 닿은 적들을 돌려준다.
func _breathe(length: float) -> Array[Enemy]:
	var from := _middle()
	var way := _player.facing
	_play("yeh_flame", from, way.angle(), length / FLAME_DRAWN, false, way.x < 0.0)
	return _game.targets_in(func(at: Vector2):
		var offset := at - from
		return offset.length() <= Enemy.RADIUS or offset.length() <= length + Enemy.RADIUS and absf(way.angle_to(offset)) <= deg_to_rad(Balance.YEH_FLAME_HALF))


## 멸악의 심판: 가까운 적들의 머리 위로 빛의 검을 떨어뜨린다.
func _cast_yeh_verdict() -> void:
	var targets := _closest(_seen(), Balance.YEH_VERDICTS)
	await _drop_swords(targets, func(enemy: Enemy): _judge("yeh_verdict", enemy, _stats.roll_damage("mag") * 1.8, Vector2.ZERO, Blade.JUDGE))


func _closest(list: Array[Enemy], count: int) -> Array[Enemy]:
	list.sort_custom(func(a, b): return a.position.distance_squared_to(_player.position) < b.position.distance_squared_to(_player.position))
	return list.slice(0, count)


## 빛의 검이 땅에 닿는 순간 land를 부른다. 그사이 판이 끝났으면 false.
func _drop_swords(targets: Array[Enemy], land: Callable) -> bool:
	for enemy in targets:
		_play("yeh_blade", enemy.position + BLADE_FOOT)
	if not await _wait(Balance.YEH_SWORD_FALL):
		return false
	_game.shake(2.0)
	for enemy in targets:
		if is_instance_valid(enemy) and enemy in _game.enemies:
			land.call(enemy)
	return true


## 심판의 시간
func _cast_yeh_judge_time() -> void:
	_player.yehyeon.judge_left = Balance.YEH_BUFF_TIME
	_play("yeh_judge", _player.position + JUDGE_FOOT)
	_game.note("심판의 시간", WHITE)


# --- 도살 ---

## 광기의 학살: 달려들며 네 번 벤다.
func _cast_yeh_rampage() -> void:
	var way := _player.facing
	for i in Balance.YEH_RAMPAGE_HITS:
		if i > 0 and not await _wait(Balance.YEH_RAMPAGE_GAP):
			return
		var length := _range() * Balance.YEH_RAMPAGE.x
		var from := _middle()
		_player.dash(way * Balance.YEH_RAMPAGE_STEP, 0.08)
		_play("yeh_rampage", from + way * 14.0, way.angle(), length / RAMPAGE_DRAWN * 0.85, false, i % 2 == 1)
		for enemy in _game.targets_in(func(at: Vector2): return _game.in_line(at - from, way, length, Balance.YEH_RAMPAGE.y)):
			_judge("yeh_rampage", enemy, _stats.roll_damage("str") * 0.6, way * 50.0, Blade.SLAY)
	_game.shake(2.0)


## 광기의 도살: 둘레를 크게 벤다. 다친 적은 더 아프다.
func _cast_yeh_butcher() -> void:
	var radius := _range() * Balance.YEH_BUTCHER_RADIUS
	_play("yeh_spin", _middle(), 0.0, radius / SPIN_DRAWN)
	_game.shake(3.0)
	for enemy in _in_circle(_middle(), radius):
		var power := 2.0 * (Balance.YEH_BUTCHER_LOW if enemy.hp <= enemy.max_hp * 0.5 else 1.0)
		_judge("yeh_butcher", enemy, _stats.roll_damage("str") * power, _player.position.direction_to(enemy.position) * 120.0, Blade.SLAY)


## 치솟는 불길. 얼굴을 가리지 않게 캐릭터의 뒤에 그린다.
func _rise(sheet: String, at: Vector2, size := 1.0) -> void:
	_game.effects.play_behind(sheet if _is_copy else _player.hero.fx(sheet), at, size, false, COPY_TINT if _is_copy else Color.WHITE)


## 도살의 시간
func _cast_yeh_slay_time() -> void:
	_player.yehyeon.slay_left = Balance.YEH_BUFF_TIME
	_rise("yeh_rage", _player.position + RAGE_FOOT)
	_game.note("도살의 시간", RED)


# --- 합쳐진 스킬 ---

## 멸: 돌진하며 베고, 지나간 길에서 곧바로 불꽃이 솟는다.
func _cast_yeh_myeol() -> void:
	var way := _player.facing
	var from := _middle()
	var length := _range() * Balance.YEH_MYEOL.x
	var on_road := func(at: Vector2): return _game.in_line(at - from, way, length, Balance.YEH_MYEOL.y)
	_play("yeh_dash", from + way * length / 2.0, way.angle(), length / DASH_DRAWN, false, way.x < 0.0)
	_player.dash(way * length, 0.14)
	_game.shake(3.0)
	for enemy in _game.targets_in(on_road):
		_judge("yeh_myeol", enemy, _stats.roll_damage(BOTH) * 1.3, Vector2.ZERO, Blade.BOTH)
	if not await _wait(Balance.YEH_MYEOL_LATE):
		return
	for i in 7:
		_play("yeh_pillar" if i % 2 == 0 else "yeh_pillar_w", from + Vector2(0, 9) + way * length * (i + 0.5) / 7.0 + PILLAR_FOOT * 0.8, 0.0, 0.8)
	_game.shake(3.0)
	for enemy in _game.targets_in(on_road):
		_judge("yeh_myeol", enemy, _stats.roll_damage(BOTH) * 1.3, Vector2.ZERO, Blade.BOTH, {"burn": Techs.SKILLS.yeh_flame.burn})


## 살: 둘레를 베고, 맞은 적에게 빛의 검을 떨어뜨린 뒤, 얼마 남지 않은 적을 처형한다.
func _cast_yeh_sal() -> void:
	var radius := _range() * Balance.YEH_SAL_RADIUS
	_play("yeh_spin2", _middle(), 0.0, radius / SPIN_DRAWN)
	_game.shake(3.0)
	var struck := _in_circle(_middle(), radius)
	for enemy in struck:
		_judge("yeh_sal", enemy, _stats.roll_damage(BOTH) * 1.1, _player.position.direction_to(enemy.position) * 60.0, Blade.BOTH)
	struck.assign(struck.filter(func(enemy): return is_instance_valid(enemy) and enemy in _game.enemies))
	if not await _wait(0.16):
		return
	struck.assign(struck.filter(func(enemy): return is_instance_valid(enemy) and enemy in _game.enemies))
	if not await _drop_swords(_closest(struck.duplicate(), Balance.YEH_SAL_SWORDS), func(enemy: Enemy):
			_judge("yeh_sal", enemy, _stats.roll_damage(BOTH) * 1.1 * (Balance.YEH_SAL_BOSS if enemy.is_boss else 1.0), Vector2.ZERO, Blade.BOTH)):
		return
	for enemy in struck:
		if is_instance_valid(enemy) and enemy in _game.enemies and not enemy.is_boss and enemy.hp <= enemy.max_hp * Balance.YEH_SAL_LINE:
			_play("yeh_execute", enemy.position + Vector2(0, -12))
			_game.extra_hit(enemy, enemy.max_hp, RED)


## "악마같은 불의 심판자" 강림
func _cast_yeh_advent() -> void:
	var radius := _range() * Balance.YEH_ADVENT_RADIUS
	_player.yehyeon.advent_left = Balance.YEH_ADVENT_TIME
	_rise("yeh_advent", _player.position + ADVENT_FOOT * radius / ADVENT_DRAWN, radius / ADVENT_DRAWN)
	_game.note("\"악마같은 불의 심판자\" 강림", RED)
	_game.shake(6.0)
	for enemy in _in_circle(_middle(), radius):
		_judge("yeh_advent", enemy, _stats.roll_damage(BOTH) * 2.0, _player.position.direction_to(enemy.position) * 160.0, Blade.BOTH)


## 강림한 동안에는 SPACE 공격이 끝날 때마다 앞으로 불꽃이 번진다.
func on_space() -> void:
	if _player.yehyeon.advent_left <= 0.0:
		return
	for enemy in _breathe(_range() * Balance.YEH_FLAME_REACH):
		_judge("yeh_advent", enemy, _stats.roll_damage(BOTH) * Balance.YEH_ADVENT_FLAME, Vector2.ZERO, Blade.BOTH)

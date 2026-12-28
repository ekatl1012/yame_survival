class_name SeoluiSkills
extends SkillCaster
## 유설의의 매화와 푸른 낙뢰, Q/E/R 스킬, 그리고 당가의 비녀.

const PLUM_COLOR := Color("ffc4dc")
const THUNDER_COLOR := Color("8cc8ff")
const POISON_COLOR := Color("9ad05c")
const ILLUSIONS: Array[String] = ["", "거리의 3류 무공", "", "", "", "", "새 문파의 시조"]

var _needle_wait := 0.0


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	_player.seolui.noted.connect(func(text): game.note(text, PLUM_COLOR))
	_player.seolui.breathed.connect(_on_breath)


func _on_breath(is_done: bool) -> void:
	_game.effects.play("breathe" if is_done else "breathe_in", _middle())


## 검도 도복은 유설의의 스킬을 넓힌다.
func _range() -> float:
	return super() * (1.0 if _is_copy else 1.0 + _player.inventory.effect("reach", Seolui.ID))


## 그 스킨의 그림. 베낀 스킬은 본래 그림으로 나온다.
func _fx(sheet: String) -> String:
	return sheet if _is_copy else _player.hero.fx(sheet)


# --- 매화 ---

## 매화를 새긴다. 빙검매화를 열었으면 3이 되는 순간 얼어붙는다.
func engrave(enemy: Enemy, amount: int) -> void:
	if _is_copy or _player.passive("plum") <= 0.0 or enemy not in _game.enemies or enemy.is_thing:
		return
	var before := enemy.ills.plum
	enemy.ills.plum = mini(before + amount, Balance.PLUM_MAX + int(_player.inventory.effect("more_plum")))
	enemy.ills.plum_left = Balance.PLUM_TIME
	enemy.ills.is_iced = _player.passive("ice_plum") > 0.0
	if before < Balance.PLUM_MAX and enemy.ills.plum >= Balance.PLUM_MAX and _player.passive("ice_plum") > 0.0:
		enemy.stun(Balance.PLUM_FREEZE_BOSS if enemy.is_boss else Balance.PLUM_FREEZE)
		_play("ice_bloom", enemy.position + Vector2(0, -9))


## Q, E, R 스킬이 맞을 때마다 부른다. 새겨진 매화가 모두 터진다.
func burst(enemy: Enemy) -> void:
	var count := enemy.ills.plum
	if count <= 0 or enemy not in _game.enemies:
		return
	enemy.ills.plum = 0
	var at := enemy.position
	_game.effects.play(_fx("plum_burst"), at + Vector2(0, -12), 0.0, 0.8 + count * 0.2)
	var damage := 0.0
	for i in count:
		damage += _player.stats.roll_damage("str") * Balance.PLUM_BURST
	var others := _near(enemy, Balance.THUNDER_JUMPS if count >= Balance.PLUM_MAX else 0)
	_game.extra_hit(enemy, damage * _player.stats.skill_mult() * _player.power(), PLUM_COLOR)
	if _player.passive("plum_thunder") <= 0.0:
		return
	_thunder(enemy, at)
	for other in others:
		_thunder(other, other.position)


func _near(enemy: Enemy, count: int) -> Array[Enemy]:
	var others := _seen().filter(func(other): return other != enemy and not other.is_thing)
	others.sort_custom(func(a, b): return a.position.distance_squared_to(enemy.position) < b.position.distance_squared_to(enemy.position))
	var list: Array[Enemy] = []
	list.assign(others.slice(0, count))
	return list


## 천매낙강기-진: 아직 완성되지 않아서 낙뢰마다 세기가 다르다.
func _thunder(enemy: Enemy, at: Vector2) -> void:
	var face := _player.stats.other_die(Balance.THUNDER.size())
	var size := 0.7 if face == 1 else 1.5 if face == 6 else 1.0
	_game.effects.play("plum_thunder", at + Vector2(0, -34.0 * size + 4.0), 0.0, size)
	if ILLUSIONS[face] != "":
		_game.effects.number(at + Vector2(0, -34), ILLUSIONS[face], THUNDER_COLOR, 0.9, 24)
	if face == 6:
		_game.effects.play(_fx("plum_burst"), at + Vector2(0, -12), 0.0, 1.4)
		_game.shake(3.0)
	_game.extra_hit(enemy, _player.stats.roll_damage("str") * Balance.THUNDER[face - 1] * _player.stats.skill_mult() * _player.power(), THUNDER_COLOR)


# --- 스킬 ---

## 검집치기: 매화를 터뜨린 뒤 새로 새긴다.
func _cast_scabbard() -> void:
	var length := _range() * Balance.SCABBARD_REACH
	_play(_fx("scabbard"), _middle(), _player.facing.angle(), length / 50.0)
	for enemy in _game.targets_in_arc(_middle(), _player.facing, length):
		if not _hit("scabbard", enemy, _stats.roll_damage("str") * 2.0, _player.facing * 120.0) and enemy in _game.enemies:
			enemy.stun(_time(Balance.SCABBARD_STUN_BOSS if enemy.is_boss else Balance.SCABBARD_STUN))
			engrave(enemy, 1)


## 작살: 한 줄의 적을 꿰어 끌어온다. 보스는 무거워서 내가 끌려간다.
func _cast_sakjal() -> void:
	var length := _range() * Balance.SAKJAL_REACH
	var targets := _in_front(length, Balance.SAKJAL_WIDTH)
	targets.sort_custom(func(a, b): return a.position.distance_squared_to(_player.position) < b.position.distance_squared_to(_player.position))
	targets = targets.slice(0, Balance.SAKJAL_HITS)
	_game.aimed = targets.size()
	_play(_fx("sakjal"), _middle(), _player.facing.angle(), length / 120.0)
	for enemy in targets:
		var way := _player.position.direction_to(enemy.position)
		var gap := _player.position.distance_to(enemy.position)
		if _hit("sakjal", enemy, _stats.roll_damage("str") * 1.5, Vector2.ZERO):
			continue
		if enemy.is_boss:
			if gap > Balance.PULL_GAP:
				_player.dash(way * (gap - Balance.PULL_GAP), 0.15)
		else:
			_game.skills.pull(enemy)


func _cast_taesan() -> void:
	_player.seolui.push_mountain()
	_play("taesan", _middle())
	_game.shake(3.0)


## 월녀설의조화검: 춤추는 동안 함께 움직인다.
func _cast_wolnyeo() -> void:
	for i in Balance.WOLNYEO_BEATS:
		if i > 0 and not await _wait(Balance.WOLNYEO_EVERY):
			return
		var radius := _range() * Balance.WOLNYEO_RADIUS
		_play(_fx("wolnyeo"), _middle(), i * 1.3, radius / 56.0, false, i % 2 == 1)
		for enemy in _in_circle(_middle(), radius):
			_hit("wolnyeo", enemy, _stats.roll_damage("str") * 0.6, _player.position.direction_to(enemy.position) * 40.0)


## 뇌전낙하: 뇌전을 모은 뒤 뛰어올라 내리꽂힌다.
func _cast_plunge() -> void:
	_player.seolui.charging = Balance.PLUNGE_CHARGE
	for i in 3:
		_play("charge", _middle(), 0.0, 0.8 + i * 0.25)
		if not await _wait(Balance.PLUNGE_CHARGE / 3.0):
			return
	_player.office.untouchable = maxf(_player.office.untouchable, 0.4)
	_player.dash(_player.facing * Balance.PLUNGE_LEAP, 0.2, true)
	if not await _wait(0.2):
		return
	var radius := _range() * Balance.PLUNGE_RADIUS
	_play(_fx("plunge"), _player.position + Vector2(0, -30.0 * radius / 80.0), 0.0, radius / 80.0)
	_game.flash(THUNDER_COLOR, 0.2, 0.35)
	_game.shake(9.0)
	for enemy in _in_circle(_player.position, radius):
		_hit("plunge", enemy, _stats.roll_damage("str") * 5.0, _player.position.direction_to(enemy.position) * 260.0)


## 유설의ㅡCQC: 멈춘 시간 속에서 가진 스킬을 이어서 쏟아붓는다.
func _cast_seolui_cqc() -> void:
	_game.flash(Color("c8c4d0"), 0.35, 0.6)
	_game.effects.wave(_middle(), _player.sight(), PLUM_COLOR)
	for enemy in _seen():
		enemy.stun(Balance.CQC_STOP_BOSS if enemy.is_boss else Balance.CQC_STOP)
	var seolui := _player.seolui
	seolui.combo = Balance.CQC_POWER
	for key: String in ["skill_e", "skill_q", "attack"]:
		if _player.is_staggered():
			break
		if _game.free_cast(key) and not await _wait(Balance.CQC_GAP):
			break
	await _wait(Balance.CQC_GAP)
	seolui.combo = 1.0


# --- 당가의 비녀 ---

func _process(delta: float) -> void:
	super(delta)
	if _is_copy or _player.dead or _player.inventory.effect("poison_needle") <= 0.0:
		return
	_needle_wait = maxf(_needle_wait - delta, 0.0)
	if _needle_wait > 0.0:
		return
	var target := _nearest(_seen())
	if target == null:
		return
	_needle_wait = Balance.NEEDLE_EVERY
	_shoot("needle", target, func(enemy: Enemy, _way: Vector2):
		var damage := _player.stats.roll_damage("str") * _player.inventory.effect("poison_needle") * _player.power()
		if not _game.extra_hit(enemy, damage, POISON_COLOR):
			enemy.ills.add_poison(damage * Balance.NEEDLE_POISON))

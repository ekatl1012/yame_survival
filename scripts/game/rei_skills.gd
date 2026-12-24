class_name ReiSkills
extends SkillCaster
## 키리사키 레이의 개성 "집도". 칼로 몸을 가르고, 기능을 막고, 개성을 잘라 낸다.

const CUT_NOTES := Rei.CUT_NAMES


## 앞쪽 부채꼴 안의 적들
func _in_arc(radius: float, half_angle: float) -> Array[Enemy]:
	var origin := _middle()
	var facing := _player.facing
	return _game.targets_in(func(at: Vector2):
		var gap := at - origin
		return gap.length() <= Enemy.RADIUS or gap.length() <= radius + Enemy.RADIUS and absf(facing.angle_to(gap)) <= deg_to_rad(half_angle))


## 육체 절단: 앞을 크게 가른다.
func _cast_body_cut() -> void:
	var radius := _range() * Balance.BODY_CUT_REACH
	_play("body_cut", _middle(), _player.facing.angle(), radius / Balance.CUT_DRAWN)
	_game.shake(3.0)
	var is_moving := not _is_copy and _player.passive("incision") > 0.0
	for enemy in _in_arc(radius, Balance.BODY_CUT_ANGLE):
		var was_exposed := enemy.ills.exposed > 0.0
		var power := 1.0 + Balance.BODY_CUT_MORE if was_exposed else 1.0
		if _hit("body_cut", enemy, _stats.roll_damage("str") * 2.2 * power, _player.facing * 160.0) and is_moving:
			_pass_on(enemy.position)


## 절개선: 쓰러진 적 둘레의 적에게 약점 식별이 옮겨 간다.
func _pass_on(from: Vector2) -> void:
	var near := _game.enemies.filter(func(enemy): return not enemy.is_thing and enemy.position.distance_to(from) <= Balance.INCISION_REACH)
	near.sort_custom(func(a, b): return a.position.distance_squared_to(from) < b.position.distance_squared_to(from))
	for enemy: Enemy in near.slice(0, Balance.INCISION_COUNT):
		enemy.ills.exposed = Balance.EXPOSE_TIME
		_play("incision", enemy.position + Vector2(0, -10), from.angle_to_point(enemy.position))


## 기능 차단: 둘레의 적이 한동안 약하고 느려진다.
func _cast_func_block() -> void:
	var radius := _range() * Balance.FUNC_BLOCK_REACH
	_play("func_block", _middle(), 0.0, radius / Balance.BLOCK_DRAWN)
	for enemy in _in_circle(_player.position, radius):
		if not _hit("func_block", enemy, _stats.roll_damage("mag"), Vector2.ZERO):
			enemy.ills.blocked = _time(Balance.FUNC_BLOCK_TIME)


## 개성 절단: 맞은 적마다 네 효과 가운데 하나가 걸린다.
func _cast_quirk_cut() -> void:
	var radius := _range() * Balance.QUIRK_CUT_REACH
	_play("quirk_cut", _middle(), _player.facing.angle(), radius / Balance.CUT_DRAWN)
	_game.shake(5.0)
	for enemy in _in_arc(radius, Balance.QUIRK_CUT_ANGLE):
		if _hit("quirk_cut", enemy, _stats.roll_damage("mag") * 3.0, _player.facing * 60.0) or enemy.is_thing:
			continue
		if not _is_copy and _player.passive("cut_plan") > 0.0:
			enemy.ills.exposed = Balance.EXPOSE_TIME
		var kinds := Rei.CUTS.duplicate()
		kinds.shuffle()
		var count := 2 if not _is_copy and _player.passive("double_cut") > 0.0 and not enemy.is_boss else 1
		for kind: String in kinds.slice(0, count):
			if enemy in _game.enemies:
				_cut(enemy, kind, _time(_player.rei.cut_time()))


func _cut(enemy: Enemy, kind: String, time: float) -> void:
	enemy.noted.emit(CUT_NOTES[kind])
	match kind:
		"make":
			enemy.ills.no_make = time
			if enemy.is_boss:
				if enemy is OfficeBoss:
					(enemy as OfficeBoss).lock_skill()
			else:
				_game.extra_hit(enemy, enemy.max_hp * Balance.CUT_HURT, Rei.PINK)
		"control":
			if enemy.is_boss:
				enemy.stun(Balance.CUT_STUN)
				var mate: Enemy = _game.duo.other(enemy) if _game.duo and enemy is OfficeBoss else null
				_strike_extra(mate if mate and mate in _game.enemies else enemy, _stats.roll_damage("mag") * 1.5 * _player.stats.skill_mult())
			else:
				enemy.danger.clear(enemy)
				enemy.ills.no_control = time
		"boost":
			enemy.ills.no_boost = time * 0.5 if enemy.is_boss else time
		"core":
			if not enemy.is_boss:
				enemy.danger.clear(enemy)
			enemy.ills.no_core = minf(time, Balance.CUT_CORE_BOSS) if enemy.is_boss else time

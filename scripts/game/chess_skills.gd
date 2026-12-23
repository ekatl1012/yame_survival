class_name ChessSkills
extends SkillCaster
## 체스 조각의 Q/E/R 스킬.


## 좌우로 갈라 내려찍기: 앞의 양옆을 내려찍고 적을 뒤로 밀쳐낸다.
func _cast_split() -> void:
	var radius := _range() * Balance.SPLIT_RADIUS
	var centers: Array[Vector2] = []
	for side in [-1.0, 1.0]:
		centers.append(_middle() + _player.facing.rotated(deg_to_rad(Balance.SPLIT_ANGLE) * side) * _range() * Balance.SPLIT_REACH)
		_wave(centers[-1], radius)
	for enemy in _game.targets_in(func(at: Vector2): return centers.any(func(center): return at.distance_to(center) <= radius + Enemy.RADIUS)):
		_hit("split", enemy, _stats.roll_damage("mag") + _stats.roll_damage("agi") * 2, _player.facing * Balance.SPLIT_KNOCKBACK)
	if not _game.split_used:
		_game.split_used = true
		_stats.add_boost("agi", Balance.SPLIT_AGILITY)


## 쳐죽임: 바로 앞을 세게 친다. 쓰러뜨리면 다시 쓸 수 있다.
func _cast_beat() -> void:
	var center := _middle() + _player.facing * _range() * Balance.BEAT_FORWARD
	var radius := _range() * Balance.BEAT_RADIUS
	_wave(center, radius, Color("e2533a"))
	for enemy in _in_circle(center, radius):
		if _hit("beat", enemy, _stats.roll_damage("str") * 3, _player.facing * 240.0) and not _is_copy:
			_player.reset_cooldown("beat")


## 스톤 클러스트 스트라이크: 주변 전체를 내려치고 기절시킨다. 굳음이 가득 차 있으면 굳음을 쓴다.
func _cast_stone() -> void:
	var center := _middle()
	var radius := _range() * Balance.STONE_RADIUS
	_wave(center, radius, Color("c9b79a"))
	_wave(center, radius * 0.6, Color("c9b79a"))
	for enemy in _in_circle(center, radius):
		var dice := _stats.roll_damage("str", 2)
		enemy.stun(_time(Balance.STONE_STUN))
		_hit("stone", enemy, dice * 2, center.direction_to(enemy.position) * 120.0)
	if _player.harden >= Balance.HARDEN_MAX and not _is_copy:
		_player.harden = 0


func _cast_guard() -> void:
	_player.shield = _stats.roll("vit") + _stats.roll("vit")
	_player.shield_left = _time(Balance.SHIELD_TIME)


## 트레블 오브 나이트: 앞으로 돌진한다. 빗나가면 가장 가까운 적을 스피어 바이 스피어로 찌른다.
func _cast_travel() -> void:
	var length := _range() * Balance.TRAVEL_LENGTH
	var color := COPY_TINT if _is_copy else Techs.STRIKES.lance.color as Color
	_game.effects.line(_middle(), _player.facing, length, color)
	_player.dash(_player.facing * length, Balance.TRAVEL_TIME)
	var targets := _in_front(length, Balance.THRUST_HALF_WIDTH)
	for enemy in targets:
		_hit("travel", enemy, _stats.roll_damage("agi") * 2 + _stats.throw_damage(1, maxi(int(_player.speed_ratio() * 100.0), 1)), _player.facing * 170.0)
	if not targets.is_empty():
		return
	var nearest := _nearest(_seen())
	if nearest:
		var toward := _player.position.direction_to(nearest.position)
		_game.effects.line(_middle(), toward, _player.position.distance_to(nearest.position), color)
		_game.miss_lance(nearest, _stats.roll_strike("lance") * (_player.damyeon.copy_ratio() if _is_copy else 1.0), toward * 170.0, _is_copy)


func _wave(center: Vector2, radius: float, color := Color.WHITE) -> void:
	_game.effects.wave(center, radius, color * COPY_TINT if _is_copy else color)

class_name LunaSkills
extends SkillCaster
## 루나의 Q/E/R 스킬과 신성 부여, 거울 파편, 때린 적에게 거는 장신구.

const SHARD := preload("res://assets/effects/luna_shard.png")
## 그림 속 길이와 반지름(px)
const BEAM_DRAWN := 200.0
const CONE_DRAWN := 120.0
const CHAOS_DRAWN := 88.0

var _shards: Array[Dictionary] = [] ## 날아가는 거울 파편 {at, way, left}


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	var luna := _player.luna
	# luna를 붙잡으면 luna가 스스로를 붙잡아 게임이 끝나도 남는다.
	luna.noted.connect(func(text): game.note(text, _player.luna.color()))
	luna.shattered.connect(_on_shattered)
	# 적들이 움직이거나 예고를 살피는 도중에 바뀌지 않게 한 박자 늦게 건다.
	luna.locked.connect(_on_locked, CONNECT_DEFERRED)
	luna.puppeted.connect(_on_puppeted, CONNECT_DEFERRED)


func cast(skill: String) -> void:
	super(skill)
	if not _is_copy:
		_player.luna.strain()


## 베낀 스킬은 늘 봉인된 모습이다.
func _sheet(sheet: String) -> String:
	return sheet if _is_copy else _player.luna.sheet(sheet)


# --- 스킬 ---

## 신성 발현: 긴 빛줄기가 닿은 적을 모두 태운다.
func _cast_luna_beam() -> void:
	var length := _range() * Balance.LUNA_BEAM_REACH
	_play(_sheet("luna_beam"), _middle() + _player.facing * length / 2.0, _player.facing.angle(), length / BEAM_DRAWN)
	_game.shake(2.5)
	for enemy in _in_front(length, Balance.LUNA_BEAM_HALF):
		_hit("luna_beam", enemy, _stats.roll_damage("mag") * 2.5, _player.facing * 60.0)


## 메두사의 눈: 눈이 마주친 적이 굳는다.
func _cast_luna_medusa() -> void:
	var radius := _gaze_length()
	_play(_sheet("luna_medusa"), _middle(), _player.facing.angle(), radius / CONE_DRAWN)
	for enemy in _in_cone(radius):
		_game.mimic.land("luna_medusa")
		enemy.stun(_time(Balance.MEDUSA_STUN_BOSS if enemy.is_boss else Balance.MEDUSA_STUN))


## 봉인 해제: 잠시 자물쇠를 푼다.
func _cast_luna_unseal() -> void:
	_player.luna.unseal()
	_play("luna_unseal", _middle())
	_game.shake(4.0)


## 혼돈 구현: 단검으로 앞을 찌른다. 맞은 적은 약해진다.
func _cast_luna_chaos() -> void:
	var length := _range() * Balance.CHAOS_REACH
	_play("luna_chaos", _middle() + _player.facing * length / 2.0, _player.facing.angle(), length / CHAOS_DRAWN, false, _player.facing.x < 0.0)
	_game.shake(2.0)
	for enemy in _in_front(length, Balance.CHAOS_HALF):
		if not _hit("luna_chaos", enemy, _stats.roll_damage("mag") * 2.5, _player.facing * 90.0):
			enemy.ills.chaos = _time(Balance.CHAOS_TIME)


## 마안: 바라보는 쪽을 노려보는 동안 계속 다친다. 흐트러지면 끊긴다.
func _cast_luna_gaze() -> void:
	for i in roundi(_time(Balance.GAZE_TIME) / Balance.GAZE_EVERY):
		if i > 0 and (not await _wait(Balance.GAZE_EVERY) or _player.is_staggered()):
			return
		var radius := _gaze_length()
		_play(_sheet("luna_gaze"), _middle(), _player.facing.angle(), radius / CONE_DRAWN)
		for enemy in _in_cone(radius):
			_hit("luna_gaze", enemy, _stats.roll_damage("mag", 1, 0.6), Vector2.ZERO)


## 두 눈이 닿는 거리
func _gaze_length() -> float:
	return _range() * Balance.LUNA_GAZE_REACH * (1.0 if _is_copy else _player.luna.gaze_reach())


func _in_cone(radius: float) -> Array[Enemy]:
	var origin := _middle()
	var direction := _player.facing
	return _game.targets_in(func(at: Vector2):
		var offset := at - origin
		return offset.length() <= Enemy.RADIUS or offset.length() <= radius + Enemy.RADIUS and absf(direction.angle_to(offset)) <= deg_to_rad(Balance.LUNA_GAZE_ANGLE))


# --- 신성 부여 ---

## 단검술이 맞은 적들에게 신성 피해를 더한다. MP가 모자라면 보통의 단검술이다.
func bless(struck: Array[Enemy]) -> void:
	if struck.is_empty() or _player.passive("luna_bless") <= 0.0 or _player.mp <= _player.mp_cost(Balance.BLESS_MP):
		return
	_player.use_mp(Balance.BLESS_MP)
	for enemy in struck:
		if enemy in _game.enemies:
			_play(_sheet("luna_bless"), enemy.position + Vector2(0, -9))
			_game.extra_hit(enemy, _stats.roll_damage("mag", 1, _player.passive("luna_bless")) * _player.power(), _player.luna.color())
	_player.luna.strain()


# --- 깨진 거울 ---

## 모인 파편이 바라보는 쪽으로 한꺼번에 날아간다.
func _on_shattered() -> void:
	_player.hero.act("luna_mirror")
	_play("luna_shatter", _middle(), 0.0, 1.3)
	for i in Balance.MIRRORS:
		var turn := (i - (Balance.MIRRORS - 1) / 2.0) * Balance.MIRROR_SPREAD
		_shards.append({"at": _middle(), "way": _player.facing.rotated(turn), "left": _range() * Balance.MIRROR_FLIGHT})


func _step_shards(delta: float) -> void:
	for shard in _shards.duplicate():
		var gone := minf(Balance.MIRROR_SPEED * delta, shard.left)
		shard.at += shard.way * gone
		shard.left -= gone
		var at: Vector2 = shard.at
		for enemy in _game.enemies:
			if enemy.body().any(func(point): return point.distance_to(at) <= Balance.MIRROR_WIDTH + Enemy.RADIUS):
				shard.left = 0.0
				_play("luna_shatter", at, shard.way.angle(), 0.6)
				_game.extra_hit(enemy, _stats.roll_damage("mag", 1, 0.6) * _player.power(), Luna.SILVER)
				break
		if shard.left <= 0.0:
			_shards.erase(shard)


# --- 장신구 ---

## 누군가의 봉인 자물쇠: 이미 시작한 공격은 막지 못한다.
func _on_locked(enemy: Enemy) -> void:
	if enemy in _game.enemies:
		enemy.ills.locked = Balance.LOCK_TIME_BOSS if enemy.is_boss else Balance.LOCK_TIME
		enemy.noted.emit("봉인")


## 꼭두각시 인형: 다른 적을 때리게 한다. 보스는 잠깐 멈추기만 한다.
func _on_puppeted(enemy: Enemy) -> void:
	if enemy not in _game.enemies:
		return
	enemy.noted.emit("꼭두각시")
	if enemy.is_boss:
		enemy.stun(Balance.PUPPET_STUN)
		return
	_game.danger.clear(enemy)
	enemy.ills.puppet = Balance.PUPPET_TIME


func _process(delta: float) -> void:
	super(delta)
	if _shards.is_empty():
		return
	_step_shards(delta)
	queue_redraw()


func _draw() -> void:
	super()
	for shard in _shards:
		draw_set_transform(shard.at.round(), shard.way.angle())
		draw_texture(SHARD, -SHARD.get_size() / 2.0)
	draw_set_transform(Vector2.ZERO)

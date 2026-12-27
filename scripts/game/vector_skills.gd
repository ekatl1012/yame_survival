class_name VectorSkills
extends SkillCaster
## 벡터의 Q/E/R 스킬과, 젖은 적에게 불이 붙어 터지는 증기.

## 그림 속 길이와 반지름(px)
const SPEAR_DRAWN := 180.0
const STEAM_DRAWN := 44.0
const PRISON_SIZE := 26.0 ## 물방울 하나가 감싸는 몹의 키

var _power := 1.0 ## 지금 쓰는 스킬에 곱하는, 쓴 물의 배수


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if not is_copy:
		_player.vector.noted.connect(func(text): game.note(text, Vector.BLUE))


func cast(skill: String) -> void:
	_power = 1.0 if _is_copy else _player.vector.spend(skill)
	super(skill)


## 지금 그 스킬을 쓸 수 없는 까닭
func cast_block(skill: String) -> String:
	if skill == "water_prison" and not _seen().any(_is_wet):
		return "젖은 적이 보이지 않습니다"
	if skill in ["vector_shot", "vector_ripper"] and _seen().is_empty():
		return "맞힐 적이 보이지 않습니다"
	return ""


func _is_wet(enemy: Enemy) -> bool:
	return enemy.ill("wet") > 0.0


## 물송곳: 물줄기가 앞을 길게 꿰뚫는다.
func _cast_water_spear() -> void:
	var length := _range() * Balance.SPOUT_REACH
	_play("water_spear", _middle() + _player.facing * length / 2.0, _player.facing.angle(), length / SPEAR_DRAWN, false, _player.facing.x < 0.0)
	_game.shake(2.5)
	for enemy in _in_front(length, Balance.SPOUT_HALF):
		_hit("water_spear", enemy, _stats.roll_damage("mag") * 2.2 * _power, _player.facing * 130.0)


## 사격술: 가장 가까운 적을 쏜다. 낮은 눈은 끌어올린다.
func _cast_vector_shot() -> void:
	var target := _nearest(_seen())
	if target == null:
		return
	var way := _player.position.direction_to(target.position)
	_play("vector_muzzle", _middle() + way * 13.0, way.angle(), 1.0, false, way.x < 0.0)
	_shoot("bullet", target, func(enemy: Enemy, from: Vector2):
		_play("vector_hit", enemy.position + Vector2(0, -9), from.angle())
		_hit("vector_shot", enemy, _stats.roll_damage("str", 1, 1.0, Balance.SHOT_LOW) * 2.4, from * 120.0), _middle() + way * 13.0)


## 물의 감옥: 젖은 적을 물방울에 가둔다. 베낀 스킬에는 물이 없어서 젖지 않은 적도 가둔다.
func _cast_water_prison() -> void:
	var power := _power
	var caught := _seen().filter(func(enemy): return not enemy.is_thing and (_is_copy or _is_wet(enemy)))
	caught.sort_custom(func(a, b): return a.position.distance_squared_to(_player.position) < b.position.distance_squared_to(_player.position))
	caught = caught.slice(0, Balance.PRISON_MOST)
	var time := _time(Balance.PRISON_TIME)
	for enemy: Enemy in caught:
		_play("water_prison", enemy.position + Vector2(0, -enemy.height() / 2.0), 0.0, clampf(enemy.height() / PRISON_SIZE, 1.0, 2.2))
		if enemy.is_boss:
			enemy.ills.caged = maxf(enemy.ills.caged, time)
		else:
			enemy.stun(time)
	for i in roundi(Balance.PRISON_TIME / Balance.PRISON_EVERY):
		if not await _wait(Balance.PRISON_EVERY):
			return
		caught = caught.filter(func(enemy): return is_instance_valid(enemy) and enemy in _game.enemies)
		_game.aimed = caught.size()
		for enemy: Enemy in caught:
			_hit("water_prison", enemy, _stats.roll_damage("mag") * 0.5 * power, Vector2.ZERO)


## 잭 더 리퍼: 체력이 가장 적게 남은 적부터 옮겨 다니며 벤다. 쓰러뜨리면 한 번 더 벤다.
func _cast_vector_ripper() -> void:
	var power := _power
	var struck := {} # 적 -> 이번에 벤 횟수
	var left := Balance.RIPPER_HITS
	for i in Balance.RIPPER_MOST:
		if left <= 0:
			break
		var target := _next_victim(struck)
		if target == null:
			break
		left -= 1
		struck[target] = struck.get(target, 0) + 1
		_leap_to(target, i)
		if _hit("vector_ripper", target, _stats.roll_damage("str") * power, Vector2.ZERO):
			left += 1
		if left > 0 and not await _wait(Balance.RIPPER_GAP):
			return


## 이번에 덜 벤 적부터, 그 가운데 체력 비율이 가장 낮은 적
func _next_victim(struck: Dictionary) -> Enemy:
	var best: Enemy = null
	for enemy in _seen():
		if enemy.is_thing:
			continue
		var gap: int = struck.get(enemy, 0) - struck.get(best, 0) if best else -1
		if gap < 0 or gap == 0 and enemy.hp / enemy.max_hp < best.hp / best.max_hp:
			best = enemy
	_game.aimed = 1
	return best


## 옮겨 다니는 동안에는 다치지 않는다.
func _leap_to(target: Enemy, turn: int) -> void:
	var from := _player.position
	var way := from.direction_to(target.position) if from != target.position else _player.facing
	var gap := maxf(from.distance_to(target.position) - Balance.RIPPER_STAND, 0.0)
	_player.office.untouchable = maxf(_player.office.untouchable, Balance.RIPPER_GAP + 0.1)
	_player.dash(way * gap, Balance.RIPPER_DASH)
	_player.facing = Vector2.from_angle(snappedf(way.angle(), PI / 4))
	if gap > 12.0:
		_play("vector_dash", from + way * gap / 2.0 + Vector2(0, -9), way.angle(), maxf(gap / 80.0, 0.4))
	_play("vector_ripper", target.position + Vector2(0, -10), way.angle() + (0.5 if turn % 2 == 0 else -0.5), 1.0, false, turn % 2 == 1)
	_game.shake(2.0)


# --- 증기 ---

## 젖은 적에게 불이 붙었다. 둘레가 함께 덴다.
func steam(enemy: Enemy) -> void:
	var at := enemy.position + Vector2(0, -9)
	_play("steam", at, 0.0, Balance.STEAM_RADIUS / STEAM_DRAWN)
	for other in _game.targets_in(func(point: Vector2): return point.distance_to(at) <= Balance.STEAM_RADIUS + Enemy.RADIUS, false):
		_game.extra_hit(other, _stats.roll_damage("mag") * 0.8 * _player.power(), Color("e4f0f8"))

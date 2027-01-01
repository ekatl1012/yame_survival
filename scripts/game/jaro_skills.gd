class_name JaroSkills
extends SkillCaster
## 자로의 스킬: 순보, 표각, 척살, 초속호위, 그 눈으로는 쫓지 못할 거다., 흑수 묘 오의 - 운해현현.

const CHEST := Vector2(0, -12)

## 그림에 그려진 크기
const TRAIL_DRAWN := 156.0
const SUNBO_DRAWN := 48.0
const PYO_DRAWN := 68.0
const CHUK_DRAWN := 196.0
const HOWI_DRAWN := 70.0
const UNHAE_DRAWN := 252.0
const CLOUD_DRAWN := 256.0
const SPARKS := 6 ## 한 번에 그리는 발차기의 수

var _kicked: Array[Enemy] = [] ## 이번 스킬의 추가타를 이미 맞은 적


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if not is_copy:
		_player.jaro.noted.connect(func(text): game.note(text, Jaro.LIGHT))
		_player.jaro.guarded.connect(func(): _counter.call_deferred())


# --- 주살과 각력, 준비는 됐나. ---

## SPACE 스킬을 휘두른 뒤
func on_swing(struck: Array[Enemy]) -> void:
	if not struck.is_empty():
		_player.jaro.on_space_hit()


func on_cast(skill: String) -> void:
	_player.jaro.on_cast(skill)
	_kicked.clear()


## 내 공격이 맞은 뒤: 각력의 추가타와 주살
func on_hit(enemy: Enemy, blow: Dictionary) -> void:
	var state := _player.jaro
	if state.kicking != "" and blow.get("from", "") == state.kicking and enemy not in _kicked:
		_kicked.append(enemy)
		if _kicked.size() <= SPARKS:
			_play("jr_myo", enemy.position + CHEST, 0.0, 1.0, false, _player.position.x > enemy.position.x)
		var ratio := Balance.JR_FORCE_BIG if state.kicking in Jaro.BIG else _player.passive("jr_myo")
		if _game.extra_hit_from(state.kicking, enemy, _stats.roll_damage("agi") * ratio * _player.power(), Jaro.LIGHT):
			return
	state.on_hit(enemy)


## 쌓인 파열 stored가 터졌다. 쓰러뜨렸으면 true
func on_burst(enemy: Enemy, stored: float, is_mine := true) -> bool:
	var ills := enemy.ills
	if Jaro.kinds(enemy) == 0:
		return false
	var spent := 0
	if ills.jr_swift > 0:
		ills.jr_swift -= 1
		ills.rupture += stored * _player.passive("jr_swift")
		if ills.jr_swift == 0:
			ills.jr_swift_wait = Balance.JR_MARK_REST
			spent += 1
	if ills.jr_break > 0:
		ills.jr_break -= 1
		ills.jr_slow = Balance.JR_BREAK_TIME
		if ills.jr_break == 0:
			ills.jr_break_wait = Balance.JR_MARK_REST
			spent += 1
	_player.jaro.draw_map(is_mine)
	for i in spent if stored > 0.0 else 0:
		_play("jr_burst", enemy.position + CHEST, PI / 4.0 * i)
		if _game.extra_hit(enemy, stored, Jaro.LIGHT):
			return true
	return false


## 준비는 됐나.: 공운루나 가여매 스킨의 팀원이 맞힌 적을 뒤쫓아 벤다.
func on_mate_hit(enemy: Enemy, skin: String) -> void:
	var state := _player.jaro
	if state.ready_wait > 0.0 or _player.passive("jr_ready") <= 0.0 or enemy.is_thing or Crews.person(skin) not in Jaro.MATES:
		return
	if _player.strike() == Techs.BASIC or _player.position.distance_to(enemy.position) > Balance.JR_READY_NEAR:
		return
	state.ready_wait = Balance.JR_READY_REST
	var way := _middle().direction_to(enemy.position + CHEST)
	var far := _middle().distance_to(enemy.position + CHEST)
	_play("jr_trail", _middle() + way * far / 2.0, way.angle(), maxf(far / TRAIL_DRAWN, 0.4), false, way.x < 0.0)
	_play("jr_cut", enemy.position + CHEST, way.angle(), 1.0, false, way.x < 0.0)
	_player.hero.assist("jr_sunbo")
	_game.extra_hit_from(_player.strike(), enemy, _stats.roll_strike(_player.strike()) * _player.passive("jr_ready") * _player.space_power() * _player.power(), Jaro.LIGHT)


## 주살이 걸린 적에게 늘어나는 피해
func _marked(enemy: Enemy, more: float) -> float:
	return 1.0 + more if Jaro.kinds(enemy) > 0 else 1.0


## 몰차란: 쓰는 동안 맞지 않는다.
func _dodge(time: float) -> void:
	if not _is_copy and _player.passive("jr_molcha") > 0.0:
		_player.office.untouchable = maxf(_player.office.untouchable, maxf(time, Balance.JR_SAFE))


# --- 스킬 ---

## 휘두른 빛이 나올 자리. 자로 스킨은 키가 커서 검을 든 높이로 올려 그린다. 판정은 그대로다.
func _blade() -> Vector2:
	return _middle() + Vector2(0, -10.0 if Crews.person(_player.hero.costume) == Jaro.ID else 0.0)


## 순보: 가까운 적에게 한달음에 다가가며 지나는 길의 적을 벤다.
func _cast_jr_sunbo() -> void:
	var from := _middle()
	var most := _range() * Balance.JR_SUNBO_FAR
	var foe := _nearest(_seen())
	var way := _player.facing
	var length := most * 0.6
	if foe and foe.position != _player.position:
		way = _player.position.direction_to(foe.position)
		length = minf(maxf(_player.position.distance_to(foe.position) - Balance.JR_SUNBO_STOP, 0.0), most)
		_player.facing = way
	var reach := length + Balance.JR_SUNBO_STOP * 2.0
	var targets := _game.targets_in(func(at: Vector2): return _game.in_line(at - from, way, reach, Balance.JR_SUNBO_HALF))
	_player.dash(way * length, Balance.JR_SUNBO_TIME)
	_dodge(Balance.JR_SUNBO_TIME)
	_play("jr_trail", _blade() + way * reach / 2.0, way.angle(), reach / TRAIL_DRAWN, false, way.x < 0.0)
	_play("jr_sunbo", _blade() + way * length, way.angle(), 1.0, false, way.x < 0.0)
	_game.shake(2.5)
	_game.aimed = targets.size()
	for enemy in targets:
		_play("jr_hit", enemy.position + CHEST)
		_hit("jr_sunbo", enemy, _stats.roll_damage("agi", 2) * 0.6 * _marked(enemy, 0.2), way * 60.0)


## 표각: 몸을 돌려 둘레를 걷어찬다.
func _cast_jr_pyo() -> void:
	var radius := _range() * Balance.JR_PYO_REACH
	_play("jr_pyo", _blade(), 0.0, radius / PYO_DRAWN, false, _player.facing.x < 0.0)
	_game.shake(3.5)
	var targets := _in_circle(_middle(), radius)
	_game.aimed = targets.size()
	for enemy in targets:
		_play("jr_hit", enemy.position + CHEST)
		_hit("jr_pyo", enemy, (_stats.roll_damage("agi", 2) * 0.6 + _stats.roll_damage("str") * 0.3) * _marked(enemy, 0.3), _middle().direction_to(enemy.position) * 190.0)


## 척살: 앞으로 길게 꿰뚫는다.
func _cast_jr_chuk() -> void:
	var way := _player.facing
	var length := _range() * Balance.JR_CHUK_REACH
	var targets := _in_front(length, Balance.JR_CHUK_HALF)
	_play("jr_chuk", _blade() + way * length / 2.0, way.angle(), length / CHUK_DRAWN, false, way.x < 0.0)
	_dodge(Balance.JR_SAFE)
	_game.shake(3.5)
	_game.aimed = targets.size()
	for enemy in targets:
		_play("jr_hit", enemy.position + CHEST)
		_hit("jr_chuk", enemy, (_stats.roll_damage("agi", 2) * 0.8 + _stats.roll_damage("str") * 0.4) * _marked(enemy, 0.3), way * 120.0)


## 초속호위: 자세를 잡고, 나나 가까운 팀원이 맞을 공격 하나를 막는다.
func _cast_jr_howi() -> void:
	_player.jaro.guard_left = Balance.JR_GUARD_TIME
	_play("jr_stance", _blade())
	_cover(Balance.JR_GUARD_TIME)


## 가까운 팀원에게 막아 주겠다고 알린다. 0이면 거둔다.
func _cover(time: float) -> void:
	for friend in _player.friends:
		if time <= 0.0 or friend.position.distance_to(_player.position) <= Balance.JR_GUARD_NEAR:
			friend.bond.take_escort(time, float(Party.now.me()))


## 막은 순간 둘레를 되갚는다.
func _counter() -> void:
	if not is_inside_tree() or _player.dead:
		return
	_cover(0.0)
	_player.hero.act("jr_counter")
	_play("jr_guard", _blade(), 0.0, 1.0, false, _player.facing.x < 0.0)
	var radius := _range() * Balance.JR_GUARD_REACH
	_play("jr_howi", _blade(), 0.0, radius / HOWI_DRAWN, false, _player.facing.x < 0.0)
	_game.note("초속호위", Jaro.LIGHT)
	_game.shake(4.0)
	var targets := _in_circle(_middle(), radius)
	_game.aimed = targets.size()
	for enemy in targets:
		_play("jr_hit", enemy.position + CHEST)
		_hit("jr_howi", enemy, _stats.roll_damage("vit") * 0.5 + _stats.roll_damage("str") * 0.5 + _stats.roll_damage("agi") * 0.3, _middle().direction_to(enemy.position) * 170.0)


## 그 눈으로는 쫓지 못할 거다.: 시야 안의 적들 사이를 오가며 모두 벤다.
func _cast_jr_nun() -> void:
	var targets := _seen()
	targets.sort_custom(func(a, b): return a.position.distance_squared_to(_player.position) < b.position.distance_squared_to(_player.position))
	var cuts := mini(targets.size(), Balance.JR_NUN_CUTS)
	_dodge(cuts * Balance.JR_NUN_GAP + 0.2)
	_play("jr_nun", _blade(), 0.0, 1.0, false, _player.facing.x < 0.0)
	_game.shake(5.0)
	var at := _middle()
	for i in targets.size():
		if i > 0 and i < cuts and not await _wait(Balance.JR_NUN_GAP):
			return
		var enemy: Variant = targets[i] # 그사이 사라졌을 수 있다.
		if not is_instance_valid(enemy) or enemy not in _game.enemies:
			continue
		var spot: Vector2 = enemy.position + CHEST
		if i < cuts:
			var way := at.direction_to(spot)
			_play("jr_trail", (at + spot) / 2.0, way.angle(), maxf(at.distance_to(spot) / TRAIL_DRAWN, 0.25), false, way.x < 0.0)
			_play("jr_cut", spot, way.angle() + PI / 5.0 * (1 if i % 2 else -1), 1.0, false, way.x < 0.0)
			at = spot
		_game.aimed = targets.size()
		_hit("jr_nun", enemy, (_stats.roll_damage("agi", 2) * 1.1 + _stats.roll_damage("str") * 0.6) * (1.0 + 0.15 * Jaro.kinds(enemy)), at.direction_to(spot) * 40.0)


func _cast_jr_unhae() -> void:
	_unhae("jr_unhae")


func _cast_jr_unhae_e() -> void:
	_unhae("jr_unhae_e")


## 흑수 묘 오의 - 운해현현: 감싼 천을 풀고 화면을 가로질러 벤다.
func _unhae(skill: String) -> void:
	var power := 1.0 + (_player.inventory.effect("jr_map_sword") if _player.jaro.is_awake() else 0.0)
	_player.jaro.spend_map()
	_dodge(Balance.JR_UNHAE_WAIT + 0.3)
	var far := _player.sight()
	_game.effects.play_behind("jr_cloud", _player.position, far * 2.0 / CLOUD_DRAWN)
	if not await _wait(Balance.JR_UNHAE_WAIT):
		return
	var way := _player.facing
	var middle := _middle()
	_play("jr_unhae", _blade(), way.angle(), far * 2.0 / UNHAE_DRAWN, false, way.x < 0.0)
	_game.flash(Color("e03a34"), 0.3, 0.3)
	_game.shake(8.0)
	var targets := _game.targets_in(func(at: Vector2): return _game.in_line(at - middle + way * far, way, far * 2.0, Balance.JR_UNHAE_HALF))
	_game.aimed = targets.size()
	for enemy in targets:
		_play("jr_cut", enemy.position + CHEST, way.angle(), 1.2, false, way.x < 0.0)
		if not _hit(skill, enemy, (_stats.roll_damage("agi", 3) + _stats.roll_damage("str")) * (1.0 + 0.2 * Jaro.kinds(enemy)) * power, way * 140.0) and enemy in _game.enemies:
			on_burst(enemy, 0.0)

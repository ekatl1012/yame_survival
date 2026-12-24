class_name RuenSkills
extends SkillCaster
## 뤼엔의 Q/E/R 스킬: 카두세우스의 아홉 무기 가운데 하나가 무작위로 나간다. 거미집 아이템의 추가 피해도 여기서 준다.

const GROUPS := {"wave_grace": ["axe", "stiletto", "bastard"], "castle_grace": ["rapier", "maul", "greatsword"], "castle_fall": ["cone", "chain", "scythe"]}
const BURSTS := 6 ## 한 번 휘두를 때 맞은 섬광을 보여 줄 적의 수
const LINE_COLOR := Color("cfe4f4")
const ECHO_COLOR := Color("9cc4ff")
const DRUNK_COLOR := Color("f0a840")


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if not is_copy:
		_player.ruen.noted.connect(func(text): game.note(text, RuenArms.BLUE))


func _cast_wave_grace() -> void:
	_use("wave_grace")


func _cast_castle_grace() -> void:
	_use("castle_grace")


func _cast_castle_fall() -> void:
	_use("castle_fall")


func _use(skill: String) -> void:
	var arm := RuenArms.find(GROUPS[skill].pick_random())
	_game.note(arm.line, LINE_COLOR)
	_swing(skill, arm, func(): return _stats.roll_damage(arm.stat, arm.count) * arm.mult + arm.flat)


## 아홉 무기를 차례로 모두 휘두른다. 마지막 낫에 정해진 피해가 더 붙는다.
func _cast_replica() -> void:
	_player.ruen.spend_hermes()
	_game.note(RuenArms.QUOTE, RuenArms.BLUE)
	for i in RuenArms.LIST.size():
		if i > 0 and not await _wait(Balance.REPLICA_GAP):
			return
		var arm := RuenArms.LIST[i]
		var flat := Balance.REPLICA_FLAT if i == RuenArms.LIST.size() - 1 else 0.0
		_swing("replica", arm, func(): return _stats.roll_damage("agi+str") * Balance.REPLICA_MULT + flat)


## 무기 하나를 휘두른다. 맞는 적마다 roll로 피해를 따로 굴린다.
func _swing(skill: String, arm: Dictionary, roll: Callable) -> void:
	var from := _middle()
	var way := _player.facing
	var size := _range() / Balance.ATTACK_RANGE * (1.0 if _is_copy else 1.0 + _player.skill_gear("reach", skill))
	var spot := RuenArms.safe_spot(_player.position) if arm.id == "chain" else from
	var is_blue := _player.ruen.is_blue and not _is_copy
	var tint := COPY_TINT if _is_copy else Color.WHITE
	RuenArms.show(_game.effects, arm.id, spot, way, size, is_blue, Vector2.INF, tint)
	if not _player.hero.act(arm.id): # 뤼엔의 모습이면 무기를 직접 쥐고 휘두른다.
		RuenArms.hold(_game.effects, arm.id, spot, way, size, tint)
	_game.shake(arm.hermes * 1.8)
	if arm.id == "cone":
		_charge(way, size)
	var bursts := BURSTS
	for enemy in _reached(arm.id, from, way, size, spot):
		if bursts > 0:
			bursts -= 1
			RuenArms.burst(_game.effects, enemy.position, is_blue, tint)
		_hit(skill, enemy, roll.call(), way * 60.0 * arm.hermes)


## 랜스를 앞세워 끝까지 돌진한다. 돌진하는 동안에는 다치지 않는다.
func _charge(way: Vector2, size: float) -> void:
	_player.office.untouchable = maxf(_player.office.untouchable, Balance.CONE_TIME + 0.1)
	_player.dash(way * RuenArms.LINES.cone[0] * size * Balance.CONE_RIDE, Balance.CONE_TIME)


func _reached(id: String, from: Vector2, way: Vector2, size: float, spot: Vector2) -> Array[Enemy]:
	if RuenArms.CIRCLES.has(id):
		return _in_circle(RuenArms.center(id, from, way, size), RuenArms.CIRCLES[id][1] * size)
	if RuenArms.ARCS.has(id):
		var reach: float = RuenArms.ARCS[id][0] * size + Enemy.RADIUS
		var half := deg_to_rad(RuenArms.ARCS[id][1])
		return _game.targets_in(func(at: Vector2): return at.distance_to(from) <= reach and absf(way.angle_to(at - from)) <= half)
	if id == "chain":
		var sight := _player.sight()
		return _game.targets_in(func(at: Vector2): return at.distance_to(from) <= sight + Enemy.RADIUS and at.distance_to(spot) > RuenArms.SAFE * size)
	var length: float = RuenArms.LINES[id][0] * size
	var half_width: float = RuenArms.LINES[id][1] * size
	if id == "cone": # 끝으로 갈수록 좁아진다.
		return _game.targets_in(func(at: Vector2): return _game.in_line(at - from, way, length, half_width * (1.0 - clampf((at - from).dot(way) / length, 0.0, 1.0))))
	return _in_front(length, half_width)


# --- 거미집 아이템 ---

## 위스키 한 잔: 적이 쓰러진 자리 둘레 3x3칸이 터진다.
func blast(at: Vector2) -> void:
	var cell := Board.cell_of(at)
	_game.effects.play("whiskey", at + Vector2(0, -8))
	for enemy in _game.targets_in(func(point: Vector2): return Board.distance(Board.cell_of(point), cell) <= 1, false):
		_game.extra_hit(enemy, _stats.roll_damage("str") * _player.power(), DRUNK_COLOR)


## 지혜성도: 1초 뒤 준 피해의 일부를 한 번 더 준다.
func echo(enemy: Enemy, damage: float) -> void:
	if await _wait(Balance.ECHO_DELAY) and is_instance_valid(enemy) and enemy in _game.enemies:
		_game.effects.play("star_cut", enemy.position + Vector2(0, -10), randf_range(-0.6, 0.6))
		_game.extra_hit(enemy, damage, ECHO_COLOR)

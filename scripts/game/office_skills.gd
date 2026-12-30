class_name OfficeSkills
extends SkillCaster
## 피스 사무소의 Q/E/R 스킬과, 패시브가 적을 때리는 순간들.


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	_player.office.noted.connect(func(text): game.note(text))
	_player.office.touched.connect(_on_touched, CONNECT_DEFERRED)
	_player.office.finale.connect(_on_finale)
	_player.office.refracted.connect(_on_refracted)
	_player.office.departed.connect(_on_departed)


# --- 야미 ---

## 숨골라 가르기: X자로 두 번 벤다.
func _cast_breath() -> void:
	for tilt in [-0.7, 0.7]:
		_play("breath", _middle(), _player.facing.angle() + tilt, _range() / 46.0)
		for enemy in _game.targets_in_arc(_middle(), _player.facing, _range() * 1.15):
			_hit("breath", enemy, _stats.roll_damage("str") * 1.5, _player.facing * 120.0)
		if not await _wait(Balance.HIT_GAP * 1.8):
			return


## 단지: 앞의 적 하나를 크게 벤다.
func _cast_danji() -> void:
	var target := _nearest(_in_front(_range() * Balance.DANJI_REACH, Balance.THRUST_HALF_WIDTH * 2.0))
	if target == null:
		target = _nearest(_game.targets_in_arc(_middle(), _player.facing, _range() * Balance.DANJI_REACH))
	var at := target.position + Vector2(0, -9) if target else _middle() + _player.facing * _range()
	_play("danji", at)
	if target:
		target.ills.weak = _time(Balance.DANJI_WEAK_TIME)
		_hit("danji", target, _stats.roll_damage("str") * 5, _player.facing * 200.0)


# --- 아르지아 ---

## 진창다지기: 주변을 두 번 내리친다.
func _cast_mud() -> void:
	for i in 2:
		var radius := _range() * Balance.AROUND_RADIUS
		var sheet := "mud" if _is_copy else _player.hero.fx("mud")
		if sheet == "mud":
			_play(sheet, _middle() + Vector2(0, 8), 0.0, radius / 78.0)
		else: # 바닥이 꺼지는 그림이라 몸의 뒤에 그린다.
			_game.effects.play_behind(sheet, _middle() + Vector2(0, 8), radius / 78.0)
		_game.shake(3.0)
		for enemy in _in_circle(_middle(), radius):
			enemy.ills.mud = _time(Balance.MUD_TIME)
			_hit("mud", enemy, _stats.roll_damage("vit") * 1.5, _middle().direction_to(enemy.position) * 60.0)
		if not await _wait(0.3):
			return


# --- 에카 ---

## 알고서도 붙잡는: 길게 뻗어 맞은 적을 앞으로 끌어온다.
func _cast_grasp() -> void:
	var length := _range() * Balance.GRASP_REACH
	_play("grasp", _middle(), _player.facing.angle(), length / 138.0)
	for enemy in _in_front(length, 16.0):
		_hit("grasp", enemy, _stats.roll_damage("best") * 2.5, Vector2.ZERO)
		pull(enemy)


## 인연의 검: 고르게 나오는 큰 피해로 앞을 길게 벤다.
func _cast_bond() -> void:
	var length := _range() * Balance.BOND_REACH
	_play("bond", _middle(), _player.facing.angle(), length / 129.0)
	_game.shake(3.0)
	var stat := _stats.resolve("best")
	for enemy in _in_front(length, Balance.BOND_HALF_WIDTH):
		_hit("bond", enemy, _stats.total(stat) * 1.5 + _stats.roll_damage(stat), _player.facing * 170.0)


## 적을 플레이어 앞으로 끌어온다. 보스와 이미 가까운 적은 끌려오지 않는다.
func pull(enemy: Enemy) -> void:
	if enemy.is_boss or enemy not in _game.enemies:
		return
	var gap := enemy.position - _player.position
	var far := gap.length() - Balance.PULL_GAP
	if far > 0.0:
		enemy.knockback = -gap.normalized() * sqrt(2.0 * Enemy.FRICTION * far) # 마찰로 딱 그만큼 와서 멈추는 속도


# --- 조감 ---

## 땅다지기: 주변 바닥을 내리친다.
func _cast_ground() -> void:
	var radius := _range() * Balance.AROUND_RADIUS
	var sheet := _player.hero.fx("ground")
	if sheet == "ground":
		_play(sheet, _middle() + Vector2(0, 8), 0.0, radius / 78.0)
	else: # 백야상주의 것은 커서 몸을 가리므로 뒤에 그린다.
		_game.effects.play_behind(sheet, _middle() + Vector2(0, 8), radius / 78.0)
	_game.shake(4.0)
	for enemy in _in_circle(_middle(), radius):
		_hit("ground", enemy, _stats.roll_damage("str", 2, 0.5) * 3, _middle().direction_to(enemy.position) * 90.0)


## 작살내기: 시야 안에서 체력이 가장 많은 적에게 뛰어든다.
func _cast_harpoon() -> void:
	var target: Enemy = null
	for enemy in _seen():
		if target == null or enemy.hp > target.hp:
			target = enemy
	if target == null:
		_play(_player.hero.fx("harpoon"), _middle() + _player.facing * _range())
		return
	_play(_player.hero.fx("barrage"), target.position + Vector2(0, -12))
	var gap := target.position - _player.position
	_player.dash(gap - gap.limit_length(Enemy.BODY_GAP + 8.0), Balance.HARPOON_TIME)
	if not await _wait(Balance.HARPOON_TIME):
		return
	if not is_instance_valid(target) or target not in _game.enemies:
		return
	_play(_player.hero.fx("harpoon"), target.position + Vector2(0, -12))
	_game.shake(4.0)
	var dice := _stats.total("str") + _stats.roll_damage("str") * 2
	_hit("harpoon", target, dice * (1.0 + Balance.HARPOON_SINK if target.ill("sink") > 0.0 else 1.0), gap.normalized() * 120.0)


# --- 가여매 ---

## 구름장막: 구름 속에서 주변을 세 번 벤다.
func _cast_curtain() -> void:
	_player.office.untouchable = maxf(_player.office.untouchable, _time(Balance.CURTAIN_TIME))
	var radius := _range() * Balance.AROUND_RADIUS
	_play("curtain", _middle(), 0.0, radius / 78.0)
	for i in 3:
		for enemy in _in_circle(_middle(), radius):
			_hit("curtain", enemy, _stats.roll_damage("agi", 1, 0.8), Vector2.ZERO)
		if not await _wait(Balance.CURTAIN_TIME / 3.0):
			return


## 구름베기: 앞으로 가로지르며 다섯 번 벤다.
func _cast_cloudcut() -> void:
	var length := _range() * Balance.CLOUDCUT_REACH
	var targets := _in_front(length, Balance.CLOUDCUT_HALF_WIDTH)
	_play("cloudcut", _middle(), _player.facing.angle(), length / 120.0)
	_player.dash(_player.facing * length, 0.22)
	for i in 5:
		for enemy in targets:
			if is_instance_valid(enemy) and enemy in _game.enemies: # 기다리는 사이 사라졌을 수 있다.
				_hit("cloudcut", enemy, _stats.roll_damage("agi"), Vector2.ZERO)
		if not await _wait(Balance.HIT_GAP * 0.7):
			return


# --- 이음 ---

## 베어가르기: X자 검기가 앞으로 날아가며 지나는 적을 벤다.
func _cast_crossing() -> void:
	var length := _range() * Balance.CROSSING_REACH
	var direction := _player.facing
	var origin := _middle()
	var speed := Balance.CROSSING_SPEED
	_game.effects.fly("crossing", origin, direction, length, length / speed, COPY_TINT if _is_copy else Color.WHITE)
	_game.mimic.mark(func(at: Vector2): return _game.in_line(at - origin, direction, length, 18.0))
	var hit: Array[Enemy] = []
	var gone := 0.0
	while gone < length:
		await get_tree().physics_frame
		if _player.dead:
			return
		if get_tree().paused:
			continue
		gone += speed * get_physics_process_delta_time()
		for enemy in _game.targets_in(func(at: Vector2): return at.distance_to(origin + direction * gone) <= 18.0 + Enemy.RADIUS):
			if enemy not in hit:
				hit.append(enemy)
				_hit("crossing", enemy, _stats.roll_damage("mag") + _stats.roll_damage("mag") * 2, direction * 170.0)


## 이어감: 검은 불길이 가까운 적부터 하나씩 찾아간다.
func _cast_carry() -> void:
	var targets := _seen()
	targets.sort_custom(func(a, b): return a.position.distance_to(_player.position) < b.position.distance_to(_player.position))
	if targets.is_empty():
		_play("carry_hit", _middle() + _player.facing * _range())
		return
	for i in Balance.CARRY_SHOTS:
		var target := targets[i % targets.size()]
		if not is_instance_valid(target) or target not in _game.enemies:
			target = _nearest(_seen())
		if target:
			_shoot("carry", target, func(enemy: Enemy, way: Vector2):
				_play("carry_hit", enemy.position + Vector2(0, -9))
				_hit("carry", enemy, _stats.roll_damage("mag") * 1.5, way * 120.0))
		if not await _wait(Balance.HIT_GAP):
			return


# --- 패시브 ---

## 마탄의 사수: SPACE 스킬을 쓸 때마다 가장 가까운 적을 쏜다.
func fire_bullet() -> void:
	var bonus := _player.passive("bullet")
	var target := _nearest(_seen())
	if bonus <= 0.0 or target == null:
		return
	var damage := _stats.roll_damage("mag", 1, 0.5) * (1.0 + _player.office.flame * bonus)
	_player.office.flame = mini(_player.office.flame + 1, Balance.FLAME_MAX)
	_shoot("bullet", target, func(enemy: Enemy, _way: Vector2): _strike_extra(enemy, damage))


func _on_finale() -> void:
	_game.note("피날레")
	_play("finale", _middle(), 0.0, 1.0)
	_game.shake(5.0)
	for enemy in _seen():
		_strike_extra(enemy, _stats.roll_damage("mag") * 1.5)


func _on_refracted() -> void:
	var targets := _in_circle(_middle(), Balance.REFRACTION_RADIUS)
	if targets.is_empty():
		return
	_play("refraction", _middle())
	for enemy in targets:
		_strike_extra(enemy, _stats.roll_damage("str", 2, 0.5))


## 철도를 걷는 부츠: 바라보는 방향으로 열차가 달려 길 위의 적을 친다.
func _on_departed(spent: int) -> void:
	_game.effects.fly(_player.hero.fx("train"), _middle(), _player.facing, Balance.RAIL_LENGTH, Balance.RAIL_TIME)
	_game.shake(4.0)
	for enemy in _in_front(Balance.RAIL_LENGTH, Balance.RAIL_WIDTH):
		Feats.ride(_player.hero.skin(), enemy)
		_strike_extra(enemy, _stats.roll_damage("vit") * spent)


func _on_touched(attacker: Enemy) -> void:
	if is_instance_valid(attacker):
		_strike_extra(attacker, _stats.roll_damage("mag"))


## SPACE 스킬에 맞은 적에게 거는 것들
func mark(enemy: Enemy) -> void:
	if _player.passive("slime") > 0.0:
		enemy.ills.slime = Balance.SLIME_TIME
	if _player.passive("yin") > 0.0 or _player.passive("scarecrow") > 0.0:
		enemy.ills.sink = Balance.ILL_TIME
	if _player.passive("charm") <= 0.0:
		return
	enemy.ills.charm += 1
	if enemy.ills.charm >= Balance.CHARM_MAX:
		enemy.ills.charm = 0
		_play("salvation", enemy.position + Vector2(0, -9))
		if not enemy.is_boss:
			enemy.stun(Balance.CHARM_BIND)
		_strike_extra(enemy, _stats.roll_damage("agi") * 2)


## 심판새: 스킬에 맞을 때마다 죄가 쌓이고, 차면 심판한다.
func add_sin(enemy: Enemy) -> void:
	if _player.passive("sin") <= 0.0:
		return
	enemy.ills.sin += 1
	if enemy.ills.sin < (Balance.SIN_MAX_APOCALYPSE if _player.passive("apocalypse") > 0.0 else Balance.SIN_MAX):
		return
	enemy.ills.sin = 0
	_play("judgement", enemy.position + Vector2(0, -14))
	_game.extra_hit(enemy, enemy.max_hp * (Balance.SIN_RATIO_BOSS if enemy.is_boss else Balance.SIN_RATIO), EXTRA_COLOR)

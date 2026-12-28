class_name MatthiasSkills
extends SkillCaster
## 마티아스의 Q/E/R 스킬, 봉인이 풀리며 저절로 나가는 스킬, 원한 갚기.

const PURPLE := Color("a878e8")
## 그림에 그려진 크기
const DRAWN := 78.0
const DASH_DRAWN := 150.0
const SWORD_FOOT := Vector2(0, -26) ## 꽂힌 검의 발밑에서 그림의 한가운데까지
const SWORD_LOOP := 0.5 ## 꽂힌 검의 그림이 한 바퀴 도는 시간
const RELEASE := 0.06 ## 휘두르고 나서 검이 손을 떠날 때까지(초)
const HAND := Vector2(0, -10) ## 몸의 가운데에서 검을 던지는 손까지

var _sword_wait := 0.0


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	_player.matthias.noted.connect(func(text): game.note(text, PURPLE))
	# 맞는 도중에 되때리지 않도록 한 박자 늦게 부른다.
	_player.matthias.avenged.connect(_on_avenged, CONNECT_DEFERRED)


func _process(delta: float) -> void:
	super(delta)
	if _is_copy or _player.dead:
		return
	_step_unwrap()
	_step_sword(delta)


## 스킬을 쓸 수 있는 몸인지
func _is_able() -> bool:
	return not (_player.dead or _player.is_staggered() or _player.stunned > 0.0 or _player.is_held() or _player.is_silenced() or _player.terra.domain_left > 0.0)


# --- Q, E, R ---

## 이 정도로 쓰러지지 말라고!!: 검을 돌려 둘레를 벤다.
func _cast_mat_spin() -> void:
	var way := _player.facing
	var radius := _range() * Balance.MAT_SPIN_REACH
	_play("mat_spin", _middle(), way.angle(), radius / DRAWN, false, way.x < 0.0)
	_game.shake(3.0)
	for enemy in _in_circle(_middle(), radius):
		_hit("mat_spin", enemy, _stats.roll_damage("str", 2) + _stats.roll_damage("vit") + Balance.MAT_SPIN_FLAT, _middle().direction_to(enemy.position) * 140.0)


## 재밌군!!!!: 달아오른 검으로 앞쪽 반원을 크게 휘두른다.
func _cast_mat_fun() -> void:
	var way := _player.facing
	var at := _middle()
	var radius := _range() * Balance.MAT_FUN_REACH
	_play(_player.hero.fx("mat_fun"), at, way.angle(), radius / DRAWN, false, way.x < 0.0)
	_game.shake(4.0)
	var is_near := func(spot: Vector2): return spot.distance_to(at) <= Enemy.RADIUS or spot.distance_to(at) <= radius + Enemy.RADIUS and absf(way.angle_to(spot - at)) <= PI / 2.0
	for enemy in _game.targets_in(is_near):
		_hit("mat_fun", enemy, _stats.roll_damage("vit+str", 2) + Balance.MAT_FUN_FLAT, way * 180.0)


## 원한 스탬핑: 앞으로 뛰어올라 내려선 자리를 크게 찍는다.
func _cast_mat_stamp() -> void:
	var radius := _range() * Balance.MAT_STAMP_REACH
	_player.dash(_player.facing * _range() * Balance.MAT_STAMP_LEAP, Balance.MAT_STAMP_TIME)
	if not await _wait(Balance.MAT_STAMP_TIME):
		return
	var at := _middle()
	_play("mat_stamp", at, 0.0, radius / DRAWN)
	_game.shake(7.0)
	for enemy in _in_circle(at, radius):
		_hit("mat_stamp", enemy, _stats.roll_damage("str", 2) + _stats.roll_damage("vit", 3) + Balance.MAT_STAMP_FLAT, at.direction_to(enemy.position) * 200.0)


## 불스아이군!!!: 검을 크게 휘두른 다음 던져 한 줄을 꿰뚫고, 끝에 꽂는다.
func _cast_mat_bullseye() -> void:
	if not await _wait(Balance.MAT_THROW_WIND + RELEASE):
		return
	var from := _middle()
	var way := _player.facing
	var length := _range() * Balance.MAT_THROW_REACH
	var foot := _player.position + way * minf(length, _player.sight() * Balance.MAT_SWORD_SIGHT)
	_game.effects.fly(_player.hero.fx("mat_throw"), from + HAND, way, length, Balance.MAT_THROW_TIME)
	_game.shake(4.0)
	var struck: Array[Enemy] = []
	for i in Balance.MAT_THROW_STEPS:
		if not await _wait(Balance.MAT_THROW_TIME / Balance.MAT_THROW_STEPS):
			return
		for enemy in _on_line(from, way, length * (i + 1) / Balance.MAT_THROW_STEPS, Balance.MAT_THROW_HALF):
			if enemy not in struck:
				struck.append(enemy)
				_hit("mat_bullseye", enemy, _stats.roll_damage("str", 5) + Balance.MAT_THROW_FLAT, way * 120.0)
	if _player.matthias.seal != 0: # 날아가는 동안 웨이브가 끝났다.
		return
	_player.matthias.sword_at = _game.stand_at(foot)
	_player.matthias.sword_left = Balance.MAT_SWORD_TIME
	_sword_wait = 0.0


## 꽂힌 검으로 돌진할 수 있는지
func can_ride() -> bool:
	return _player.matthias.sword_left > 0.0 and _is_able() and not _game.is_sealed("skill_r")


## 불스아이군!!!을 다시 눌렀다. 검까지 돌진하며 줄 위의 적을 친다. 돌진할 수 없으면 false.
func ride() -> bool:
	if not can_ride():
		return false
	var matthias := _player.matthias
	var from := _middle()
	var road := matthias.sword_at - _player.position
	var way := road.normalized() if road.length() > 1.0 else _player.facing
	var length := maxf(road.length(), 1.0)
	var time := clampf(length / Balance.MAT_DASH_SPEED, 0.1, 0.3)
	matthias.sword_left = 0.0
	_player.facing = way
	_player.ready_leech()
	_player.office.untouchable = maxf(_player.office.untouchable, time + 0.1)
	_player.dash(road, time)
	_stop_at(matthias.sword_at, way, time)
	_player.hero.act("mat_dash")
	_play(_player.hero.fx("mat_dash"), from + way * length / 2.0, way.angle(), maxf(length / DASH_DRAWN, 0.4), false, way.x < 0.0)
	_game.shake(6.0)
	for enemy in _on_line(from, way, length, Balance.MAT_DASH_HALF):
		_hit("mat_bullseye", enemy, _stats.roll_damage("vit", 3) + _stats.roll_damage("str", 3), way * 200.0)
	return true


## 돌진이 한 프레임만큼 검을 지나쳤으면 검이 있던 자리에 멈춰 세운다.
func _stop_at(at: Vector2, way: Vector2, time: float) -> void:
	if not await _wait(time):
		return
	var over := _player.position - at
	if over.length() <= 24.0 and over.dot(way) >= -1.0:
		_player.dash(Vector2.ZERO, 0.01)
		_player.position = at


## 처음 자리에 그대로 남는 직선. 바로 붙은 적도 맞는다.
func _on_line(from: Vector2, way: Vector2, length: float, half_width: float) -> Array[Enemy]:
	return _game.targets_in(func(at: Vector2): return at.distance_to(from) <= Enemy.RADIUS or _game.in_line(at - from, way, length, half_width))


## 꽂힌 검은 짧은 그림을 이어 그려서 함께 싸우는 사람에게도 보인다.
func _step_sword(delta: float) -> void:
	if _player.matthias.sword_left <= 0.0:
		return
	_sword_wait -= delta
	if _sword_wait <= 0.0:
		_sword_wait += SWORD_LOOP
		_play(_player.hero.fx("mat_sword"), _player.matthias.sword_at + SWORD_FOOT)


# --- 저절로 나가는 스킬 ---

## 기다리는 스킬을 차례로 내보낸다. 흐트러졌거나 움직일 수 없으면 풀릴 때까지 미룬다.
func _step_unwrap() -> void:
	var matthias := _player.matthias
	if matthias.waiting.is_empty() or matthias.gap_left > 0.0 or not _is_able():
		return
	var skill := matthias.waiting[0]
	_game.cast_free(skill)
	matthias.gap_left = Balance.MAT_UNWRAP_GAP
	if skill in matthias.waiting: # 이 스킬로 웨이브가 끝났으면 비어 있다.
		matthias.waiting.erase(skill)
		matthias.opened.append(skill)


## 둘레의 큰 원을 때린다. dice는 근력과 체력 주사위의 수
func _burst(skill: String, dice: int, flat: float, reach: float) -> void:
	var at := _middle()
	var radius := _range() * reach
	_play(_player.hero.fx(skill), at, 0.0, radius / DRAWN)
	_game.shake(3.0 + dice * 2.0)
	for enemy in _in_circle(at, radius):
		_hit(skill, enemy, _stats.roll_damage("str", dice) + _stats.roll_damage("vit", dice) + flat, at.direction_to(enemy.position) * 160.0)


func _cast_mat_unwrap1() -> void:
	_burst("mat_unwrap1", 1, 20.0, Balance.MAT_UNWRAP_REACH[0])


func _cast_mat_unwrap2() -> void:
	_burst("mat_unwrap2", 2, 40.0, Balance.MAT_UNWRAP_REACH[1])


func _cast_mat_unwrap3() -> void:
	_burst("mat_unwrap3", 3, 70.0, Balance.MAT_UNWRAP_REACH[2])


# --- 원한 갚기 ---

## 때린 적 쪽으로 돌아 R 스킬로, 쓸 수 없으면 SPACE 스킬로 반격한다. 그동안 다치지 않는다.
func _on_avenged(attacker: Enemy) -> void:
	var matthias := _player.matthias
	if matthias.payback_wait > 0.0 or not _is_able():
		return
	var target := attacker if is_instance_valid(attacker) and attacker in _game.enemies else _nearest(_seen())
	if target == null:
		return
	var star := _player.skill_on("skill_r")
	var is_big: bool = star.has("skill") and star.skill != "tale" and _game.cast_block(star).is_empty() # 괴담은 누르고 있는 시간을 보아서 쓸 수 없다.
	if not is_big and _player.strike() in [Techs.BASIC, Player.FLAME]:
		return
	matthias.payback_wait = Balance.MAT_PAYBACK_WAIT
	_player.office.untouchable = maxf(_player.office.untouchable, Balance.MAT_PAYBACK_SAFE)
	_player.facing = _player.position.direction_to(target.position) if target.position != _player.position else _player.facing
	matthias.noted.emit("원한 갚기")
	if is_big:
		_game.use_skill(star)
	else:
		_game.free_cast("attack")

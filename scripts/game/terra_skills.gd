class_name TerraSkills
extends SkillCaster
## 테라기담 1의 Q/E/R 스킬과, 패시브가 적을 때리는 순간들.

const SURE_COLOR := Color("fff6d0") ## 막을 수 없는 피해 숫자의 색
const FIRE_COLOR := Color("6cc8ff")
const RING_COLOR := Color("9adcff")


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	var terra := _player.terra
	terra.noted.connect(func(text): game.note(text))
	# 맞는 도중에 되때리지 않도록 한 박자 늦게 부른다.
	terra.countered.connect(_on_countered, CONNECT_DEFERRED)
	terra.plate_broken.connect(_on_plate_broken, CONNECT_DEFERRED)
	terra.solo_broken.connect(_on_solo_broken, CONNECT_DEFERRED)
	terra.turned.connect(_on_turned, CONNECT_DEFERRED)
	terra.bled.connect(_on_bled)
	terra.devoted.connect(_on_devoted)
	_player.bond.noted.connect(func(text): _game.note(text))


func _roll(skill: String) -> float:
	var dice: Array = Balance.TANU_DICE[skill]
	return _stats.roll_damage("str", dice[0], 0.5) * dice[1]


func _is_alive(enemy: Variant) -> bool:
	return is_instance_valid(enemy) and enemy in _game.enemies


## 시야 안에서 가까운 순서로 count마리까지
func closest(count: int) -> Array[Enemy]:
	var list := _seen()
	list.sort_custom(func(a, b): return a.position.distance_to(_player.position) < b.position.distance_to(_player.position))
	_game.aimed = mini(count, list.size())
	return list.slice(0, count)


# --- 타누 ---

## 타누의 스킬이 닿는 거리
func _tanu_range() -> float:
	return _range() * (1.0 if _is_copy else _player.terra.blade_reach("tanu"))


## 앞쪽 원 안을 내려찍는다. forward와 radius는 공격 범위의 배수.
func _smash(skill: String, forward: float, radius: float, power: float, dice := 0) -> void:
	var center := _middle() + _player.facing * _tanu_range() * forward
	_play(_flame(skill), center + Vector2(0, 6), 0.0, _tanu_range() * radius / 46.0)
	_spill_dice(center + Vector2(0, 12), TAU, dice)
	_game.shake(power)
	for enemy in _in_circle(center, _tanu_range() * radius):
		_hit(skill, enemy, _roll(skill), _player.facing * 150.0)


## 앞쪽을 크게 벤다. reach는 공격 범위의 배수.
func _slash(skill: String, reach: float, power: float, dice := 0) -> void:
	_play(_flame(skill), _middle(), _player.facing.angle(), _tanu_range() * reach / 46.0)
	_spill_dice(_player.position + _player.facing * _tanu_range() * reach * 0.6, deg_to_rad(130.0), dice)
	_game.shake(power)
	for enemy in _game.targets_in_arc(_middle(), _player.facing, _tanu_range() * reach):
		_hit(skill, enemy, _roll(skill), _player.facing * 170.0)


## [ 2026 TRPG 대상 ]을 입었으면 주사위가 떨어져 구른다. 모습뿐이다.
func _spill_dice(at: Vector2, spread: float, count: int) -> void:
	if count > 0 and not _is_copy and _player.hero.costume == AwardDice.SKIN:
		_game.effects.spill_dice(at, _player.facing, spread, count, Time.get_ticks_usec() % 1000000)


func _cast_tanu_slam() -> void:
	_smash("tanu_slam", 0.6, 0.85, 3.0, 3)


func _cast_tanu_heart() -> void:
	_smash("tanu_heart", 0.75, 1.2, 5.0, 5)


func _cast_unpack1() -> void:
	_slash("unpack1", 1.25, 4.0, 3)


func _cast_unpack2() -> void:
	_slash("unpack2", 1.4, 5.0, 4)


func _cast_unpack3() -> void:
	_smash("unpack3", 0.0, 1.8, 7.0, 8)


func _cast_scent() -> void:
	_slash("scent", 1.5, 5.0)


## 불스아이네요!!!!: 칼날이 앞을 길게 꿰뚫는다.
func _cast_bullseye() -> void:
	var length := _tanu_range() * Balance.BULLSEYE_REACH
	_game.flash(Color("140408"), 0.45, 0.8)
	_play(_flame("bullseye"), _middle(), _player.facing.angle(), length / 156.0)
	_game.shake(8.0)
	for enemy in _in_front(length, Balance.THRUST_HALF_WIDTH):
		_hit("bullseye", enemy, _roll("bullseye"), _player.facing * 260.0)


## 봉인을 푸는 스킬이면 먼저 단계를 올린다. 그 스킬부터 강해진다.
func unseal(skill: String) -> void:
	var terra := _player.terra
	if terra.is_unsealing(skill):
		terra.stage += 1
		_game.note(["1단계 봉인 해제", "2단계 봉인 해제", "마검 - 다인슬레이브"][terra.stage - 1])


## 피로 물들은 마검: 때린 적 쪽으로 돌아 되때린다.
func _on_countered(attacker: Enemy) -> void:
	if not _is_alive(attacker) or _player.dead or _player.is_staggered() or _player.terra.domain_left > 0.0:
		return
	_player.facing = _player.position.direction_to(attacker.position)
	var star := _player.skill_on("skill_r")
	if star.has("skill") and _player.terra.is_unsealing(star.skill) and _game.cast_block(star).is_empty():
		_game.use_skill(star)
		return
	_player.terra.is_countering = true
	_game.swing(_player)
	_player.terra.is_countering = false


# --- 아르가네스 ---

## 입은 스킨에 맞는 불꽃의 그림. 공운루가 따라 한 불꽃은 본래 것이다.
func _flame(sheet: String) -> String:
	return sheet if _is_copy else _player.hero.fx(sheet)


func _burn(sheet: String, at: Vector2, angle := 0.0, size := 1.0) -> void:
	_play(_flame(sheet), at, angle, size)


## 업화 작열: 시야 안의 적마다 발밑에서 불기둥이 솟는다.
func _cast_inferno() -> void:
	_game.shake(4.0)
	for enemy in _seen():
		_burn_pillar(enemy, 1.0)


func _burn_pillar(enemy: Enemy, ratio: float) -> void:
	_burn("inferno", enemy.position + Vector2(0, -22))
	_hit("inferno", enemy, _stats.roll_damage("mag", 2, 0.5) * 2.5 * ratio, Vector2.ZERO)


## 운명의 수레바퀴: 머리 위에서 돌다가 멈춘 숫자로 가장 가까운 적을 친다.
func _cast_wheel() -> void:
	var face := _stats.other_die(4)
	_burn("wheel", _player.position + Vector2(0, -44))
	if not await _wait(0.6):
		return
	_game.effects.number(_player.position + Vector2(0, -40), str(face), FIRE_COLOR, 0.9)
	var target := _nearest(_seen())
	if target == null:
		return
	_burn("deathfire", target.position + Vector2(0, -9), 0.0, 0.6 + face * 0.25)
	var blow := {"scorch": Balance.WHEEL_SCORCH[face - 1]}
	_hit("wheel", target, _stats.total("mag") * Balance.WHEEL_DAMAGE[face - 1], Vector2.ZERO, blow)


## 죽음에서 타오르는 불꽃: 흰 불꽃이 가까운 적부터 하나씩 찾아간다.
func _cast_deathfire() -> void:
	var targets := closest(Balance.DEATHFIRE_SHOTS)
	if targets.is_empty():
		_burn("deathfire", _middle() + _player.facing * _range())
		return
	for i in Balance.DEATHFIRE_SHOTS:
		var target := targets[i % targets.size()]
		if _is_alive(target):
			_shoot(_flame("deathfire"), target, _land_deathfire.bind(0.5 if i >= targets.size() else 1.0))
		if not await _wait(Balance.HIT_GAP):
			return


func _land_deathfire(enemy: Enemy, way: Vector2, ratio: float) -> void:
	_burn("deathfire", enemy.position + Vector2(0, -9))
	var before := enemy.hp
	if _hit("deathfire", enemy, _stats.roll_damage("mag+pro", 2, 0.5) * 1.2 * ratio, way * 120.0) or not _is_alive(enemy):
		return
	enemy.ills.add_burn((before - enemy.hp) * Balance.BURN_RATIO)
	if enemy.hp <= enemy.max_hp * 0.5:
		_burn_pillar(enemy, 0.5)


## 소각 손상을 쌓는다. 소각 폭발 중이면 대신 화상을 건다. 쓰러뜨렸으면 true.
func scorch(enemy: Enemy, dealt: float, amount: int) -> bool:
	var ills := enemy.ills
	var magic := _stats.total("mag")
	if ills.burst <= 0.0:
		ills.scorch = mini(ills.scorch + amount, Balance.SCORCH_MAX)
		if ills.scorch < Balance.SCORCH_MAX:
			return false
		ills.burst = Balance.BURST_TIME
		_burn("burst", enemy.position + Vector2(0, -9))
		_game.shake(4.0)
		if _player.inventory.effect("scorch_more", "arganess") > 0.0:
			for other in _around(enemy.position):
				if other != enemy and _is_alive(other):
					scorch(other, 0.0, Balance.STAFF_SCORCH)
		return _game.extra_hit(enemy, magic * Balance.BURST_DAMAGE, SURE_COLOR)
	var is_deep := _player.passive("deep_burn") > 0.0
	var burn := dealt * Balance.BURN_RATIO * (2.0 if is_deep else 1.0)
	var room := maxf(magic * Balance.BURN_MAX - ills.burn, 0.0)
	ills.add_burn(minf(burn, room))
	return is_deep and burn > room and _game.extra_hit(enemy, burn - room, FIRE_COLOR)


# --- 아이템 ---

## 그 자리의 둘레 3×3칸에 있는 적들
func _around(at: Vector2) -> Array[Enemy]:
	return _game.targets_in(func(spot: Vector2): return Board.in_block(at, spot))


## 고귀한 백색 스태프: 쓰러진 적이 푸른 불꽃으로 터진다. 이 폭발로 쓰러진 적은 다시 터지지 않는다.
func blue_blast(at: Vector2) -> void:
	_burn("deathfire", at + Vector2(0, -9), 0.0, 1.8)
	for enemy in _around(at):
		_game.extra_hit(enemy, _stats.roll_damage("mag"), FIRE_COLOR)


## 공명검: 잠시 뒤 칼이 울려 준 피해의 일부를 한 번 더 준다. 이 울림은 다시 울리지 않는다.
func ring(enemy: Enemy, dealt: float, owner: String) -> void:
	var damage := dealt * _player.inventory.effect("ring", owner)
	var is_wide := owner == "trent" and is_crescendo(enemy)
	var at := enemy.position
	_player.terra.ring_left = Balance.RING_DELAY + 0.2
	if not await _wait(Balance.RING_DELAY):
		return
	if is_instance_valid(enemy):
		at = enemy.position
	_game.effects.wave(at + Vector2(0, -9), Board.SKILL_CELL * 1.5 if is_wide else 14.0, RING_COLOR)
	for target: Variant in _around(at) if is_wide else [enemy]: # 울리기 전에 사라졌을 수 있다.
		if _is_alive(target):
			_game.extra_hit(target, damage, RING_COLOR)


# --- 뤼헨 ---

func _taunt_around() -> void:
	for enemy in _in_circle(_middle(), _range() * Balance.AROUND_RADIUS):
		enemy.ills.taunt = Balance.TAUNT_TIME


func _cast_harden_up() -> void:
	var terra := _player.terra
	var amount := _stats.roll("pro+vit") * (0.5 if terra.plate > 0.0 else 1.0)
	terra.add_plate(amount)
	terra.is_hard = true
	if _flame("harden_up") == "nob_harden": # 커서 몸을 가리므로 뒤에 그린다.
		_game.effects.play_behind("nob_harden", _middle() + Vector2(0, -14))
	else:
		_play(_flame("harden_up"), _middle())
	_taunt_around()


## 부숴지지 않는 방패: 나와 가호를 받은 아군이 함께 방패를 두른다.
func _cast_solid() -> void:
	var terra := _player.terra
	var s := _stats
	terra.bless()
	_play(_flame("solid"), _middle() + Vector2(0, -6))
	_game.shake(4.0)
	_share_solid()
	if terra.blessed == null:
		terra.plate_alone(s.roll("vit") * 2)
		return
	var ally := terra.blessed
	var sides := maxi(int(s.total("vit") + ally.stats.total("vit")), 1)
	terra.add_plate(s.other_die(sides))
	ally.plate = minf(ally.plate + s.other_die(sides), ally.stats.max_hp() * Balance.PLATE_MAX)
	_play(_flame("solid"), ally.position + Vector2(0, -15), 0.0, 0.7)
	_game.effects.line(_middle(), _middle().direction_to(ally.position), _player.position.distance_to(ally.position), Color("f0dcae"))


## 다인전에서는 체력 비율이 가장 낮은 같은 팀 사람에게도 보호막을 준다.
func _share_solid() -> void:
	var weakest: Player = null
	for friend in _player.friends:
		if weakest == null or friend.hp / friend.stats.max_hp() < weakest.hp / weakest.stats.max_hp():
			weakest = friend
	if weakest == null:
		return
	weakest.raise_shield(_stats.other_die(maxi(int(_stats.total("vit") + weakest.stats.total("vit")), 1)), Balance.SHIELD_TIME)
	_play(_flame("solid"), weakest.position + Vector2(0, -15), 0.0, 0.7)


## 아군의 방패를 깬 적에게 방패 조각이 날아가 꽂힌다.
func _on_plate_broken(attacker: Enemy) -> void:
	_throw_shard(attacker, _stats.roll_damage("vit+str") + _player.terra.plate)


func _on_solo_broken(attacker: Enemy) -> void:
	for i in Balance.SOLO_COUNTERS:
		_throw_shard(attacker if _is_alive(attacker) else _nearest(_seen()), _stats.roll_damage("vit+str"))
		if not await _wait(Balance.HIT_GAP):
			return


func _throw_shard(target: Enemy, damage: float) -> void:
	if _is_alive(target):
		_shoot("nob_plate" if not _is_copy and _player.hero.skin() == "ruhen_noble" else "plate", target, func(enemy: Enemy, _way: Vector2):
			_play("shard", enemy.position + Vector2(0, -9))
			_strike_extra(enemy, damage))


# --- 유키노 ---

## 그림자의 권능: 적의 그림자에서 손이 올라와 붙잡는다.
func _cast_grip() -> void:
	for enemy in closest(Balance.GRIP_TARGETS):
		var is_bound := enemy.ill("bind") > 0
		enemy.ills.add_bind(roundi(_time(Balance.BIND)))
		_play(_flame("grip"), enemy.position + Vector2(0, -8))
		for i in 2 if is_bound else 1:
			_hit("grip", enemy, _stats.roll_damage("mag", 2, 0.5) * 1.5, Vector2.ZERO)


func _cast_eclipse() -> void:
	_player.terra.moon -= _player.terra.moon_cost("eclipse")
	for enemy in closest(Balance.ECLIPSE_TARGETS):
		_play(_flame("eclipse"), enemy.position + Vector2(0, -26))
		_hit("eclipse", enemy, _stats.roll_damage("mag") * 2, Vector2.ZERO)


func _cast_total_eclipse() -> void:
	_player.terra.moon -= _player.terra.moon_cost("total_eclipse")
	_game.flash(Color("06040e"), 0.5, 0.8)
	_game.shake(4.0)
	for enemy in closest(Balance.TOTAL_ECLIPSE_TARGETS):
		_play(_flame("total_eclipse"), enemy.position + Vector2(0, -26))
		var sure := _stats.roll_damage("mag") * 1.5
		if not _hit("total_eclipse", enemy, _stats.roll_damage("mag") * 2, Vector2.ZERO):
			_game.extra_hit(enemy, sure, SURE_COLOR)
	_player.terra.gain_souls(1)


## 감춰진 달의 이면: 흐트러지면 바로 끝난다.
func _cast_domain() -> void:
	var terra := _player.terra
	terra.domain_left = Balance.DOMAIN_TIME
	for friend in _player.friends:
		friend.bond.take_domain(Balance.DOMAIN_TIME)
	var moon := MoonFloor.new(_player)
	_game.add_child(moon)
	var first := _nearest(_seen())
	if first:
		_play(_flame("eclipse"), first.position + Vector2(0, -26))
		_hit("domain", first, _stats.roll_damage("mag") * 4, Vector2.ZERO)
	if not await _wait(Balance.DOMAIN_BEAT) or terra.domain_left <= 0.0:
		return
	for mult: float in [2.0, 1.5]:
		_domain_wave(func(): return _stats.roll_damage("mag") * mult)
		if not await _wait(Balance.HIT_GAP):
			return
	terra.gain_souls(2)
	if not await _wait(Balance.DOMAIN_BEAT - Balance.HIT_GAP * 2.0) or terra.domain_left <= 0.0:
		return
	_game.flash(Color("dcd8ff"), 0.35, 0.6)
	_game.shake(6.0)
	_domain_wave(func(): return _stats.roll_damage("mag", 3, terra.moon / 10.0) * 2)


func _domain_wave(roll: Callable) -> void:
	_player.terra.next_hit()
	_play(_flame("domain"), _middle(), 0.0, _player.sight() / 100.0)
	for enemy in _seen():
		_hit("domain", enemy, roll.call(), Vector2.ZERO)


# --- 트렌트 ---

func _cast_sharpen() -> void:
	_player.terra.is_charged = true
	_player.terra.sharpen_wait = Balance.SHARPEN_HITS
	_play("sharpen", _middle() + Vector2(0, -4))


## 아첼레란도: 빨라지는 박자로 다섯 번 벤다. 끝나면 크레센도가 데크레센도로 바뀐다.
func _cast_accel() -> void:
	var target := _nearest(_seen().filter(is_crescendo))
	if target == null:
		return
	for i in 5:
		if not _is_alive(target):
			return
		var is_last := i == 4
		_play("accel_end" if is_last else "accel", target.position + Vector2(0, -9), i * 2.2, 1.0)
		var dice := _stats.roll_damage("str", 1, 1.0 / 3.0)
		_hit("accel", target, dice * 2, Vector2.ZERO)
		_player.heal(dice * _player.care())
		if not is_last and not await _wait(0.2 - i * 0.045):
			return
	if _is_alive(target):
		target.ills.crescendo = 0
		target.ills.decrescendo = Balance.DECRESCENDO


## 대단원: 바닥에 퍼진 푸른 금이 한꺼번에 솟구친다.
func _cast_grand() -> void:
	_play("grand", _middle() + Vector2(0, 6), 0.0, _player.sight() / 100.0)
	_game.shake(7.0)
	var base := _stats.total("pro+str")
	for enemy in _seen():
		var value := _stats.roll_damage("pro+str") + base
		var is_full := is_grand(enemy)
		var is_down := _hit("grand", enemy, value, Vector2.ZERO)
		if is_full and not is_down:
			enemy.ills.crescendo = 0
			enemy.ills.decrescendo = 0
			_game.extra_hit(enemy, value, SURE_COLOR)


func is_crescendo(enemy: Enemy) -> bool:
	return enemy.ills.crescendo >= Balance.CRESCENDO_MAX


func is_grand(enemy: Enemy) -> bool:
	return is_crescendo(enemy) and enemy.ills.decrescendo >= Balance.DECRESCENDO


# --- 오태순 ---

func _cast_aid() -> void:
	var terra := _player.terra
	var target := terra.weakest()
	var amount := _stats.roll("mag") * 2.0
	_play("aid", target.position + Vector2(0, -24))
	if target is Summon:
		target.shield = maxf(target.shield, amount)
		target.aid_left = _time(Balance.AID_TIME)
		terra.aid_left = _time(Balance.AID_TIME)
	elif target != _player:
		var friend: Player = target
		friend.raise_shield(amount, _time(Balance.AID_TIME))
		friend.bond.take_aid(_time(Balance.AID_TIME))
		terra.aid_left = _time(Balance.AID_TIME)
	else:
		_player.raise_shield(amount, _time(Balance.AID_TIME))
	if not _is_copy:
		terra.gain_light()


func _cast_smoke() -> void:
	var has_bomb := not _is_copy and _player.skill_gear("bomb", "smoke") > 0.0
	_player.terra.smoke_left = _time(Balance.BOMB_SMOKE_TIME if has_bomb else Balance.SMOKE_TIME)
	if has_bomb:
		_player.terra.gain_light()
	_play("smoke", _middle() + Vector2(0, 4))


func _cast_holy_form() -> void:
	_player.terra.holy_left = Balance.HOLY_TIME
	_player.terra.is_released = false
	_play("holy_form", _player.position + Vector2(0, -30))
	_game.shake(3.0)


## 성검개방: 거대한 빛의 검이 시야 전체를 가른다.
func _cast_release() -> void:
	var terra := _player.terra
	terra.is_released = true
	_game.flash(Color("fff8e0"), 0.5, 0.7)
	_play("release", _middle(), 0.0, _player.sight() / 100.0)
	_game.shake(8.0)
	var most := 0.0
	for enemy in _seen():
		var before := enemy.hp
		_hit("release", enemy, _stats.total("mag") * terra.light / 10.0 + _stats.roll_damage("mag", 1, 2.0), Vector2.ZERO)
		most = maxf(most, before - maxf(enemy.hp, 0.0))
	terra.give_heal(terra.company(), most * 0.5)


## 내가 돕겠다냥: 성검의 빛을 받은 아군이 때린 적을 내 잔상이 한 번 더 벤다.
func help(enemy: Enemy) -> void:
	if _player.passive("help") <= 0.0:
		return
	var magic := _stats.total("mag")
	_play("help", enemy.position + Vector2(-8, -12))
	_game.effects.number(enemy.position + Vector2(0, -24), "내가 돕겠다냥", Color("a8ecf0"), 0.8, 24)
	_game.extra_hit(enemy, magic * 0.8 + _stats.throw_plain(maxi(int(magic * 0.6), 1)), SURE_COLOR)


## 붉은 빛이 몸에서 빠져나간다.
func _on_bled() -> void:
	_game.effects.wave(_middle(), 22.0, Color("e0403c"))
	_game.note("희생적인 힐")


## 더 큰 금빛으로 돌아온다.
func _on_devoted(targets: Array[Fighter]) -> void:
	_game.effects.wave(_middle(), 40.0, Color("ffe08a"))
	for target in targets:
		if target != _player:
			_shoot("light", target, func(_target, _way): pass)


## 이중인격: 시야 안의 나, 아군, 적 가운데 하나가 맞는다.
func _on_turned(amount: float) -> void:
	var targets: Array[Node2D] = [_player]
	targets.append_array(_player.allies)
	targets.append_array(_seen())
	var target: Node2D = targets.pick_random()
	_play("dark", target.position + Vector2(0, -9))
	if target is Enemy:
		_game.extra_hit(target, amount, EXTRA_COLOR)
	elif target == _player:
		_player.lose_hp(amount)
	else:
		target.take_sure_damage(amount)

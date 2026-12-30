class_name SienaidSkills
extends SkillCaster
## 시에나이드와 도[刀]의 Q/E/R 스킬. 사람으로 나온 도도 여기서 부리고 때린다.

## 그림 속 길이와 반지름(px)
const WAVE_DRAWN := 200.0
const SEAL_DRAWN := 100.0
const SPEAR_DRAWN := 150.0
const BREATH_DRAWN := 120.0
const HEAL_DRAWN := 114.0
const RISE_LIFT := -50.0 ## 소생 연출의 한가운데와 발 사이의 높이

var _do: DoAlly
var _power := 1.0 ## 지금 쓰는 스킬에 곱하는, 남은 신성력의 배수


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	_player.sienaid.noted.connect(func(text): game.note(text, _player.sienaid.glow()))
	_player.sienaid.returned.connect(_on_returned)
	game.danger.landed.connect(_player.sienaid.on_attempt)
	_player.sienaid.risen.connect(func(): game.effects.play("elf_revive", _player.position + Vector2(0, RISE_LIFT)))


## 스킨이 바꿔 끼운 그림이 있으면 그것으로 그린다.
func _play(sheet: String, at: Vector2, angle := 0.0, size := 1.0, gray := false, mirrored := false) -> void:
	if _is_deep() and sheet in ["do_wave", "sie_gungnir", "sie_breath"]:
		at += Effects.RAPIER_LIFT
	super(_player.hero.fx(sheet), at, angle, size, gray, mirrored)


func cast(skill: String) -> void:
	_power = 1.0 if _is_copy else _player.sienaid.spend(skill)
	super(skill)


## 지금 그 스킬을 쓸 수 없는 까닭
func cast_block(skill: String) -> String:
	if skill == "sie_inferno" and not _seen().any(_is_evil):
		return "악이 붙은 적이 보이지 않습니다"
	return _player.sienaid.cast_block(skill)


func _is_evil(enemy: Enemy) -> bool:
	return enemy.ill("evil") > 0


# --- 시에나이드 ---

## 신성 구현 - 봉인: 교단의 문양이 앞의 적을 가둔다.
func _cast_sie_seal() -> void:
	var length := _range() * Balance.SIE_SEAL_REACH
	_play("sie_seal", _middle() + _player.facing * length / 2.0, 0.0, length / SEAL_DRAWN)
	for enemy in _in_front(length, Balance.SIE_SEAL_HALF):
		if not _hit("sie_seal", enemy, _stats.roll_damage("mag") * 1.2 * _power, Vector2.ZERO) and enemy in _game.enemies:
			enemy.ills.locked = maxf(enemy.ills.locked, _time(Balance.SIE_SEAL_BOSS if enemy.is_boss else Balance.SIE_SEAL_TIME))
			enemy.noted.emit("봉인")


## 여신의 가호: 나와 아군을 보호막으로 감싼다.
func _cast_sie_guard() -> void:
	var value := _stats.roll("mag") * Balance.SIE_SHIELD
	for ally in _player.werna.patients():
		_player.werna.cover(ally, value, _time(Balance.SIE_SHIELD_TIME))
		_play("sie_guard", ally.position + Vector2(0, -12))
	if _is_copy:
		return
	_player.sienaid.on_guard(value)
	for friend in _player.friends:
		if _player.sienaid.bless_left > 0.0:
			friend.bond.take_bless(Balance.SIE_BLESS_TIME)


## 신성 구현 - 집중 회복. 같은 팀 사람도 함께 낫는다. 광역 회복을 열었으면 아군도 함께 낫고, 청정까지 열었으면 가까운 마물이 다친다.
func _cast_sie_heal() -> void:
	var value := _stats.roll("mag") * Balance.SIE_HEAL
	_player.terra.give_heal([_player] as Array[Fighter], value)
	_play("sie_heal", _middle())
	for friend in _player.friends: # 다인전에서는 같은 팀 사람도 함께 낫는다.
		friend.heal(value * _player.care())
		_play("sie_heal", friend.position + Vector2(0, -9))
	if _is_copy:
		return
	_player.sienaid.gain_from(value)
	if _player.passive("sie_wide") <= 0.0:
		return
	_play("sie_field", _player.position, 0.0, Balance.SIE_WIDE_RADIUS / HEAL_DRAWN)
	for ally: Summon in _game.summons:
		ally.heal(value * _player.care())
		_play("sie_heal", ally.position + Vector2(0, -9))
	if _player.sienaid.is_out():
		_player.sienaid.heal_do(value * _player.care())
		_play("sie_heal", _do.position + Vector2(0, -9))
	if _player.passive("purity") > 0.0:
		for enemy in _in_circle(_player.position, Balance.SIE_WIDE_RADIUS):
			if Sienaid.is_monster(enemy):
				_game.extra_hit(enemy, value * _player.power() * (1.0 + _player.sienaid.power_against(enemy, Sienaid.ID)), _player.sienaid.glow())


## 궁니르: 거대한 은백색 창이 닿은 적을 모두 꿰뚫는다.
func _cast_sie_gungnir() -> void:
	var length := _range() * Balance.SPEAR_REACH
	_play("sie_gungnir", _middle() + _player.facing * length / 2.0, _player.facing.angle(), length / SPEAR_DRAWN, false, _player.facing.x < 0.0)
	_game.shake(6.0)
	for enemy in _in_front(length, Balance.SPEAR_HALF):
		_hit("sie_gungnir", enemy, _stats.roll_damage("mag") * 4.5 * _power, _player.facing * 220.0)


## 신성 브레스: 앞을 태우고, 붙은 화상을 바로 한 번 터뜨린다.
func _cast_sie_breath() -> void:
	var radius := _range() * Balance.SIE_BREATH_REACH
	var origin := _middle()
	var direction := _player.facing
	_play("sie_breath", origin, direction.angle(), radius / BREATH_DRAWN)
	_game.shake(3.0)
	var targets := _game.targets_in(func(at: Vector2):
		var offset := at - origin
		return offset.length() <= Enemy.RADIUS or offset.length() <= radius + Enemy.RADIUS and absf(direction.angle_to(offset)) <= deg_to_rad(Balance.SIE_BREATH_ANGLE))
	for enemy in targets:
		var before := enemy.hp
		if not _hit("sie_breath", enemy, (_stats.roll_damage("mag") * 2.5 + _stats.roll_damage("pro")) * _power, direction * 60.0) and enemy in _game.enemies:
			enemy.ills.add_burn(maxf(before - enemy.hp, 0.0) * Balance.BURN_RATIO)
			_pop_burn(enemy, 1)


## 지옥 염화: 시야 안에서 악이 붙은 적만 태운다.
func _cast_sie_inferno() -> void:
	var targets := _seen().filter(_is_evil)
	_game.aimed = targets.size()
	_game.shake(5.0)
	_game.flash(_player.sienaid.glow(), 0.4, 0.25)
	for enemy: Enemy in targets:
		var is_full := enemy.ill("evil") >= Balance.KARMA_MAX
		_play("sie_inferno", enemy.position + Vector2(0, -16))
		if not _hit("sie_inferno", enemy, _stats.roll_damage("mag") * 3.0 * (2.0 if is_full else 1.0) * _power, Vector2.ZERO) and is_full:
			_pop_burn(enemy, 2)


## 화상을 터뜨린다: 남아 있는 화상만큼 바로 피해를 준다. 화상은 그대로 이어진다.
func _pop_burn(enemy: Enemy, times: int) -> void:
	for i in times:
		if enemy in _game.enemies and enemy.ills.burn > 0.0:
			_play("sie_burn", enemy.position + Vector2(0, -9))
			_game.extra_hit(enemy, enemy.ills.burn, Sienaid.DEEP if _is_deep() else TerraSkills.FIRE_COLOR)


func _is_deep() -> bool:
	return _player.hero.skin() == SkinMoves.DESPAIR


# --- 도 ---

## 전진패도::도[刀] 검기: 검은 검기가 길게 뻗는다.
func _cast_do_wave() -> void:
	var length := _range() * Balance.DO_WAVE_REACH
	_play("do_wave", _middle() + _player.facing * length / 2.0, _player.facing.angle(), length / WAVE_DRAWN, false, _player.facing.x < 0.0)
	_game.shake(3.0)
	var dealt := 0.0
	for enemy in _in_front(length, Balance.DO_WAVE_HALF):
		var before := enemy.hp
		_hit("do_wave", enemy, (_stats.roll_damage("str") * 0.8 + _stats.roll_damage("mag") * 1.8) * _power, _player.facing * 120.0)
		dealt += maxf(before - maxf(enemy.hp, 0.0), 0.0)
	if not _is_copy:
		_player.sienaid.on_blade(dealt)


## 도[刀]: 검이 사람이 되어 함께 싸운다.
func _cast_do_call() -> void:
	_player.sienaid.call_do()


func _appear() -> void:
	_do = DoAlly.new(_player, _game.enemies)
	_do.struck.connect(_on_do_struck)
	_game._actors.add_child(_do)
	_play("do_appear", _do.position + Vector2(0, -14))


## 적의 공격에 맞을 수 있는, 사람으로 나온 도. 없으면 null
func partner() -> DoAlly:
	return _do if is_instance_valid(_do) and _player.sienaid.is_out() else null


func _on_returned() -> void:
	if is_instance_valid(_do):
		_play("do_appear", _do.position + Vector2(0, -14))
		_do.queue_free()
		_do = null
	if not _player.is_staggered():
		_player.hero.act("do_return")


## 도가 한 번 벤다. 별을 열었으면 축적을 도가 쓴다.
func _on_do_struck(enemy: Enemy, way: Vector2) -> void:
	if enemy not in _game.enemies or _player.dead:
		return
	_player.ready_leech()
	_game.aimed = 1
	_play("dsp_cut" if _is_deep() else "do_slash", _do.position + Vector2(0, -12), way.angle(), Balance.DO_SLASH_SIZE, false, way.x < 0.0)
	var power := _player.sienaid.spend_stacks(true) if _player.passive("do_stack") > 0.0 else 1.0
	_hit("do_call", enemy, _stats.roll_damage("vit+agi", 1, 0.5) * 1.2 * power * (1.0 + _player.callisto.ally_power()), way * 90.0)


func _process(delta: float) -> void:
	super(delta)
	if _is_copy or _player.dead:
		return
	if _player.sienaid.is_out() and not is_instance_valid(_do): # 이어하기로 되살린 때에도 다시 나온다.
		_appear()
	if _player.passive("sie_foe") > 0.0:
		for person in _game.bosses():
			if person.kind_id == Sienaid.FOE:
				person.ills.evil = Balance.EVIL_FOE

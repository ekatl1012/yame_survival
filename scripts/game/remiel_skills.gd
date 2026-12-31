class_name RemielSkills
extends SkillCaster
## 레밀 레미엘의 검: 섬격, 1식 - 고혈, 2식 - 가족을 위해, 사의 경계, 실존과 작살 회수.

const CHAIN := Color("8c1424")
const CHAIN_LIGHT := Color("e8404c")
## 그림에 그려진 크기
const FLASH_DRAWN := 150.0
const BLOOD_DRAWN := 78.0
const FAMILY_DRAWN := 150.0
const EXIST_DRAWN := 60.0
const RECALL_TIME := 0.18
const SPLIT_GAP := 0.13 ## 사의 경계: 선 하나와 다음 선 사이
const ROLL_TIME := 0.42


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if not is_copy:
		_player.remiel.noted.connect(func(text): game.note(text, Remiel.BLOOD))


func _process(delta: float) -> void:
	super(delta)
	if _is_copy:
		return
	_player.remiel.is_fighting = _game.foes_left() > 0
	queue_redraw()


## 민첩 주사위. 마지막 슬롯이면 민첩을 세 배로 친다.
func _slot(skill: String) -> float:
	return 1.0 if _is_copy else _player.remiel.take_slot(skill)


func _gift() -> float:
	return 0.0 if _is_copy else _player.remiel.gift


# --- SPACE ---

## 작살 회수: 박힌 적이 시야 안에 있으면 앞을 찌르는 대신 줄을 당긴다. 당겼으면 true.
func recall() -> bool:
	if not is_instance_valid(_player.remiel.hooked):
		return false
	var enemy := _player.remiel.hooked
	if enemy not in _game.enemies or enemy.is_unseen() or enemy.position.distance_to(_player.position) > _player.sight() + Enemy.RADIUS:
		return false
	var data: Dictionary = Techs.STRIKES.remi_harpoon
	var way := enemy.position.direction_to(_player.position)
	_player.ready_leech()
	_player.terra.on_cast(data.owner, true)
	_player.unru.on_cast()
	_player.damyeon.on_cast()
	_player.taehyeon.ready_drink()
	_game.effects.play("remi_recall", enemy.position + Vector2(0, -12), way.angle(), 1.0, false, way.x < 0.0)
	_game.shake(2.0)
	_game.aimed = 1
	var damage := (_stats.roll_damage("str", 2) + Balance.REMI_RECALL_FLAT + _player.strike_gear("dice_plus")) * _stats.skill_mult() * _player.space_power()
	_game.space_hit("remi_harpoon", enemy, damage)
	if is_instance_valid(enemy) and enemy in _game.enemies:
		_game.skills.pull(enemy)
	return true


# --- Q, E, R ---

## 섬격: 지나간 줄 위의 적을 벤다. 지나가는 동안에는 맞지 않는다.
func _cast_remi_flash() -> void:
	var slot := _slot("remi_flash")
	var way := _player.facing
	var length := _range() * Balance.REMI_FLASH_REACH
	var targets := _in_front(length, Balance.REMI_FLASH_HALF)
	_play("remi_flash", _middle() + way * length / 2.0, way.angle(), length / FLASH_DRAWN, false, way.x < 0.0)
	_player.dash(way * length, Balance.REMI_FLASH_TIME)
	_player.office.untouchable = maxf(_player.office.untouchable, Balance.REMI_FLASH_TIME + 0.1)
	_game.shake(2.0)
	_game.aimed = targets.size()
	for enemy in targets:
		var swift := _stats.roll_damage("agi", 1, slot)
		var power := 1.0 + Balance.REMI_FLASH_POWER if swift >= _stats.mean_damage("agi", slot) else 1.0
		_hit("remi_flash", enemy, (swift + _stats.roll_damage("str") + Balance.REMI_FLASH_FLAT + _gift()) * power, Vector2.ZERO)


## 1식 - 고혈: 피를 두른 검을 넓게 휘두른다.
func _cast_remi_blood() -> void:
	var slot := _slot("remi_blood")
	var way := _player.facing
	var at := _middle()
	var radius := _range() * Balance.REMI_BLOOD_REACH
	_play("remi_blood", at, way.angle(), radius / BLOOD_DRAWN, false, way.x < 0.0)
	_game.shake(3.0)
	var targets := _in_circle(at, radius).filter(func(enemy): return enemy.body().any(func(spot): return spot.distance_to(at) <= 24.0 or absf(way.angle_to(spot - at)) <= deg_to_rad(Balance.REMI_BLOOD_ANGLE)))
	_game.aimed = targets.size()
	for enemy: Enemy in targets:
		_hit("remi_blood", enemy, _stats.roll_damage("agi", 1, slot) + _stats.roll_damage("pro") + Balance.REMI_FORM_FLAT + _gift(), at.direction_to(enemy.position) * 110.0)
		_crumble(enemy)


## 2식 - 가족을 위해: 피를 감고 돌진한다.
func _cast_remi_family() -> void:
	var slot := _slot("remi_family")
	var way := _player.facing
	var length := _range() * Balance.REMI_FAMILY_REACH
	var targets := _in_front(length, Balance.REMI_FAMILY_HALF)
	_play("remi_family", _middle() + way * length / 2.0, way.angle(), length / FAMILY_DRAWN, false, way.x < 0.0)
	_player.dash(way * length, Balance.REMI_FAMILY_TIME)
	_game.shake(4.0)
	_game.aimed = targets.size()
	for enemy in targets:
		_hit("remi_family", enemy, _stats.roll_damage("agi", 1, slot) + _stats.roll_damage("pro") * 1.5 + Balance.REMI_FORM_FLAT + _gift(), way * 160.0)
		_crumble(enemy)


## 파혈식: 1식과 2식이 붕괴를 남긴다.
func _crumble(enemy: Enemy) -> void:
	if _is_copy or _player.passive("remi_rupture") <= 0.0 or not is_instance_valid(enemy) or enemy not in _game.enemies:
		return
	enemy.ills.crumble = mini(enemy.ills.crumble + 1, Balance.REMI_CRUMBLE_MAX)
	enemy.ills.crumble_left = Balance.REMI_CRUMBLE_TIME


## 사의 경계: 주사위 하나를 굴려 시야 안의 모든 적에게 똑같이 준다. 주사위를 바꾸는 효과는 받지 않는다.
func _cast_remi_border() -> void:
	var face := randi_range(1, 4)
	var over := _player.position + Vector2(0, -_player.hero.height() - 18.0)
	_play("remi_die", over)
	if not await _wait(ROLL_TIME):
		return
	_game.effects.number(_player.position + Vector2(0, -_player.hero.height() - 10.0), str(face), Remiel.BLOOD if face == 4 else Color.WHITE, 1.0, 48)
	if face < 4:
		for enemy in _seen():
			_border_hit(enemy, float(face))
		return
	var doom := RemielDoom.new(_player, _game.danger, _game.enemies)
	_game.add_child(doom)
	_game.add_child(doom.sight())
	_game.effects.show_others("remi_doom", over + Vector2(0, -20))
	for i in 4:
		if i > 0 and not await _wait(SPLIT_GAP):
			return
		if is_instance_valid(doom):
			doom.cut()
		_play("remi_border", _middle(), PI / 4.0 * i, _player.sight() / 110.0)
		_game.shake(3.0)
		for enemy in _seen():
			_border_hit(enemy, _border_damage(enemy) / 4.0)


## 4가 나왔을 때 네 번을 합친 피해. 444가 네 번이지만, 적의 최대 체력에서 차지하는 비율에 한도가 있다.
func _border_damage(enemy: Enemy) -> float:
	var damage := Balance.REMI_BORDER * 4.0
	if not enemy.is_boss:
		return maxf(damage, enemy.max_hp * Balance.REMI_BORDER_LEAST)
	var ends: Vector2 = Balance.REMI_BORDER_TRIAL if _game.is_trial() else Balance.REMI_BORDER_BOSS
	return clampf(damage, enemy.max_hp * ends.x, enemy.max_hp * ends.y)


func _border_hit(enemy: Enemy, damage: float) -> void:
	if enemy not in _game.enemies:
		return
	var was_bleeding := enemy.ill("bleed") > 0.0
	var before := enemy.hp
	if not _game.extra_hit(enemy, damage, Color.WHITE):
		_player.remiel.on_hit(enemy, enemy.lost(before), Remiel.ID, "remi_border", was_bleeding)


## 실존: 웅크렸던 피가 둘레로 터진다.
func _cast_remi_exist() -> void:
	var radius := _range() * Balance.EXIST_RADIUS
	_game.flash(Remiel.BLOOD, 0.4, 0.5)
	_play("remi_exist", _middle(), 0.0, radius / EXIST_DRAWN)
	_game.shake(6.0)
	var dealt := 0.0
	for enemy in _in_circle(_middle(), radius):
		var before := enemy.hp
		_hit("remi_exist", enemy, _stats.roll_damage("pro") * 1.5 + _stats.roll_damage("mag") + Balance.EXIST_FLAT, _middle().direction_to(enemy.position) * 200.0)
		dealt += enemy.lost(before)
	_player.heal(minf(dealt, _stats.max_hp() * Balance.EXIST_HEAL) * _player.care())


# --- 표시 ---

## 작살이 박힌 적까지 이어진 가는 사슬
func _draw() -> void:
	super()
	if _is_copy or _player.dead or _player.is_hidden() or not is_instance_valid(_player.remiel.hooked):
		return
	var enemy := _player.remiel.hooked
	if enemy.is_unseen() or enemy.position.distance_to(_player.position) > _player.sight() + Enemy.RADIUS:
		return
	draw_chain(self, _middle(), enemy.position + Vector2(0, -9))


static func draw_chain(on: CanvasItem, from: Vector2, to: Vector2) -> void:
	var count := int(from.distance_to(to) / 6.0)
	for i in range(2, count):
		var at := from.lerp(to, i / float(count)) + Vector2(0, sin(PI * i / float(count)) * 5.0)
		on.draw_rect(Rect2(at.round(), Vector2(3, 2) if i % 2 == 0 else Vector2(2, 1)), CHAIN if i % 2 == 0 else CHAIN_LIGHT)

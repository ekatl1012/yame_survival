class_name SilaSkills
extends SkillCaster
## 실라의 실: 혈화, 혈전, 혈염검, 기염혈상과 135번째 스테이지. 날염 동안 등 뒤에 붉은 기운이 오른다.

const AURA := "res://assets/effects/sila_aura.png"
const AURA_FRAMES := 16
## 그림에 그려진 크기
const HWA_DRAWN := 50.0
const HYEOL_DRAWN := 84.0
const GI_DRAWN := 100.0
const BODY := Vector2(0, -56) ## 몸을 감싸는 그림의 가운데. 발에서 잰다.
const SMALL := 0.6 ## 스킨을 입지 않은 작은 몸에 맞춘 크기

var _aura: Sprite2D


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	_player.sila.noted.connect(func(text): game.note(text, Sila.BLOOD))
	_player.sila.dyed.connect(func(): game.note("날염", Sila.BLOOD))
	_aura = make_aura()
	add_child(_aura)


static func make_aura() -> Sprite2D:
	var s := Sprite2D.new()
	s.hframes = AURA_FRAMES
	s.z_index = Effects.BEHIND
	s.visible = false
	return s


func _process(delta: float) -> void:
	super(delta)
	if _is_copy:
		return
	_player.sila.is_fighting = _game.foes_left() > 0
	_aura.visible = _player.sila.is_dyed() and not _is_worn() and not _player.dead and not _player.is_hidden()
	if _aura.visible:
		wrap_aura(_aura, _player)


## 붉은 기운을 그 사람의 몸에 두른다.
static func wrap_aura(aura: Sprite2D, who: Player) -> void:
	if not aura.texture: # 처음 두를 때 불러온다.
		aura.texture = load(AURA)
	var size := SMALL if who.hero.costume.is_empty() else 1.0
	aura.frame = int(Time.get_ticks_msec() / 90.0) % AURA_FRAMES
	aura.position = (who.position + BODY * size).round()
	aura.scale = Vector2.ONE * size


## 실라의 스킨에는 몸을 감싸는 실이 동작에 이미 그려져 있다.
func _is_worn(who: Player = _player) -> bool:
	return Skins.base(who.hero.costume) == Sila.ID


func _body_size() -> float:
	return SMALL if _player.hero.costume.is_empty() else 1.0


func _wrap(sheet: String) -> void:
	if not _is_worn():
		_play(sheet, _player.position + BODY * _body_size(), 0.0, _body_size())


func _reach() -> float:
	return _range() * (1.0 if _is_copy else _player.sila.reach())


## 베낀 스킬에는 혈흔과 기가 붙지 않지만, 체력을 잃는 것은 같다.
func _pay(ratio: float) -> bool:
	return _player.sila.harm(ratio)


# --- SPACE ---

## 혈화의 연출. 아군이 쓰면 흐리다.
func draw_strike(origin: Vector2, direction: Vector2, reach: float, gray: bool) -> void:
	var radius: float = reach * Techs.STRIKES.sila_hwa.reach * Balance.SLAM_RADIUS
	var size := radius / HWA_DRAWN
	if gray: # 소환수가 쓴 것은 흑백으로 그린다.
		_game.effects.play("sila_hwa", origin, direction.angle(), size, true, direction.x < 0.0)
		return
	# 실이 얼굴을 가리지 않게 몸에 걸치는 쪽은 뒤에 그린다.
	_game.effects.play_behind("sila_hwa", origin, size, false, Color.WHITE, direction.angle(), direction.x < 0.0)
	if direction.y > -0.5:
		_game.effects.play("sila_hwa_front", origin, direction.angle(), size, false, direction.x < 0.0)


# --- Q, E, R ---

## 혈전: 실이 몸을 휘감았다가 둘레로 크게 퍼진다.
func _cast_sila_hyeol() -> void:
	var paid := _pay(Balance.SILA_HYEOL_COST)
	var power := Balance.SILA_HYEOL_POWER
	if not _is_copy:
		power *= _player.sila.spend_charge()
	_player.sila.shelter(_time(Balance.SILA_SHELTER), Balance.SILA_HYEOL_SHELTER)
	var radius := _reach() * Balance.SILA_HYEOL_REACH
	_wrap("sila_mist")
	_play("sila_hyeol", _middle(), 0.0, radius / HYEOL_DRAWN)
	_game.shake(3.0)
	var targets := _in_circle(_middle(), radius)
	_game.aimed = targets.size()
	for enemy in targets:
		_hit("sila_hyeol", enemy, _stats.roll_damage("mag") * power, _middle().direction_to(enemy.position) * 160.0)
	if paid and not _is_copy: # 이번 혈전은 새로 얻은 혈흔으로 세지지 않는다.
		_player.sila.add_blood(Balance.SILA_HYEOL_BLOOD)


## 135번째 스테이지: 함께 싸우는 모두가 회복하고 피해를 덜 받는다. 흐트러져 있어도 쓸 수 있다.
func _cast_sila_135() -> void:
	var shelter := _time(Balance.SILA_SHELTER) * (0.5 if _player.is_staggered() else 1.0)
	var people := _player.people()
	var targets := _player.company()
	for friend in _player.friends: # mates는 방장이 보스와 싸울 때만 차 있다.
		if friend not in people:
			people.append(friend)
			targets.append(friend)
	for person in people:
		person.sila.shelter(shelter, Balance.SILA_STAGE_SHELTER)
	for target in targets:
		if target.dead:
			continue
		_player.terra.give_heal([target] as Array[Fighter], target.stats.max_hp() * _time(Balance.SILA_STAGE_HEAL))
		if target is Player and _is_worn(target):
			continue
		var size: float = 1.0 if target is Player and not target.hero.costume.is_empty() else SMALL
		_play("sila_stage", target.position + BODY * size, 0.0, size)


## 혈염검: 혈흔을 모두 태워 날염에 들어간다.
func _cast_sila_geom() -> void:
	_player.sila.dye()
	_play("sila_geom", _middle())
	_game.flash(Sila.BLOOD, 0.25, 0.25)
	_game.shake(3.0)


## 기염혈상: 앞을 아주 넓게 네 번 가른다.
func _cast_sila_gi() -> void:
	_pay(Balance.SILA_GI_COST)
	var power := Balance.SILA_GI_POWER
	if not _is_copy:
		power *= _player.sila.spend_charge()
	var way := _player.facing
	var is_stained := false
	for i in Balance.SILA_GI_HITS:
		if i > 0 and not await _wait(Balance.SILA_GI_GAP):
			return
		var at := _middle()
		var radius := _reach() * Balance.SILA_GI_REACH
		_play("sila_gi", at, way.angle(), radius / GI_DRAWN, false, i % 2 == 1)
		_game.shake(2.0)
		var targets := _in_circle(at, radius).filter(func(enemy): return enemy.body().any(func(spot): return spot.distance_to(at) <= 24.0 or absf(way.angle_to(spot - at)) <= deg_to_rad(Balance.SILA_GI_ANGLE)))
		_game.aimed = targets.size()
		for enemy: Enemy in targets:
			_hit("sila_gi", enemy, _stats.roll_damage("mag+vit", 1, 0.5) * power, way * 90.0)
		if not targets.is_empty() and not is_stained and not _is_copy:
			is_stained = true
			_player.sila.add_stain(Balance.SILA_GI_STAIN)

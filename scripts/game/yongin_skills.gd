class_name YonginSkills
extends SkillCaster
## 용인::조감의 스킬: 뇌전, 파이어브레스, 절대영도, 형태변환, 충왕, 벽력일섬.


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if not is_copy:
		_player.yongin.noted.connect(func(text): game.note(text, Yongin.LIGHT.lightened(0.35)))
		_player.yongin.braved.connect(func(): game.effects.wave(_player.position, 46.0, Yongin.AMBER))
		_player.yongin.drawn.connect(_draw_iai)


## 스킨이 바꾸는 연출. 베낀 스킬은 본래 그림을 쓴다.
func _play(sheet: String, at: Vector2, angle := 0.0, size := 1.0, gray := false, mirrored := false) -> void:
	super(sheet if _is_copy else _player.hero.fx(sheet), at, angle, size, gray, mirrored)


## 마나를 1 쓴다. 베낀 스킬은 쓰지 않는다.
func _is_fed() -> bool:
	return not _is_copy and _player.yongin.spend()


const HERO_CHEST := Vector2(0, -22) ## [ 역전의 용사 ]가 튀는 빛줄기의 높이
const HERO_LIFT := Vector2(0, -30) ## yh_blink와 yh_leave의 발에서 그림 가운데까지
const HERO_PAST := 30.0 ## 벤 적을 이만큼 지나쳐서 멈춘다.

var _hop := Vector2.ZERO ## 번개가 되어 튀는 [ 역전의 용사 ]가 지금 있는 자리


## 뇌전: 시야 안의 무작위 적에게 번개를 잇달아 내리친다. 한 번마다 적을 다시 고른다.
func _cast_yj_thunder() -> void:
	var is_fed := _is_fed()
	var ratio := Balance.YJ_THUNDER_POWER * (Balance.YJ_THUNDER_MANA if is_fed else 1.0)
	var is_hero := not _is_copy and _player.hero.costume == SkinMoves.HERO
	_hop = _player.position
	for i in Balance.YJ_THUNDER.y if is_fed else Balance.YJ_THUNDER.x:
		if i > 0 and not await _wait(Balance.YJ_THUNDER_GAP):
			return
		var seen := _seen()
		_game.aimed = 1
		if seen.is_empty():
			var spot := _player.position + Vector2.from_angle(randf() * TAU) * randf_range(20.0, 70.0)
			if is_hero:
				_leap(spot, 0.0)
			else:
				_bolt(spot)
			continue
		var enemy: Enemy = seen.pick_random()
		if is_hero:
			_leap(enemy.position, HERO_PAST)
			_play("yj_hit", enemy.position + Vector2(0, -14), randf_range(-0.4, 0.4))
		else:
			_bolt(enemy.position)
		_hit("yj_thunder", enemy, _stats.roll_damage("mag") * ratio, Vector2.ZERO)
	if is_hero and await _wait(Balance.YJ_THUNDER_GAP): # 제자리로 돌아온다.
		_game.effects.span("yh_ray", _hop + HERO_CHEST, _player.position + HERO_CHEST)


## [ 역전의 용사 ]의 뇌전: 적을 베고 지나쳐 멈춘 자리에 잠깐 나타났다가 다음 적에게 꺾어 튄다. 연출일 뿐 몸은 제자리에 있다.
func _leap(at: Vector2, past: float) -> void:
	var way := (at - _hop).normalized() if at.distance_to(_hop) > 1.0 else _player.facing
	var to := at + way.rotated(randf_range(0.3, 0.7) * (1.0 if randf() < 0.5 else -1.0)) * past
	_game.effects.span("yh_ray", _hop + HERO_CHEST, to + HERO_CHEST)
	_pose("yh_blink", to, way.x < 0.0)
	_hop = to
	_game.shake(1.2)
	if _player.hero.is_doing("thunder"):
		_player.hero.act("yj_thunder") # 튀는 동안 흐릿하게 남는다.


## 사람이 그려진 연출. 왼쪽을 보면 좌우로 뒤집는다(반 바퀴 돌리고 위아래를 뒤집는다).
func _pose(sheet: String, at: Vector2, is_left: bool) -> void:
	_play(sheet, at + HERO_LIFT, PI if is_left else 0.0, 1.0, false, is_left)


func _bolt(at: Vector2) -> void:
	var is_left := randf() < 0.5
	_play("yj_thunder", at + Vector2(0, -62), PI if is_left else 0.0, 1.0, false, is_left) # 반 바퀴 돌리고 위아래를 뒤집으면 좌우만 바뀐다.
	_game.shake(1.2)


## 파이어브레스: 앞쪽 넓은 부채꼴. 마나를 쓰면 좌우로 15도씩 넓어진다.
func _cast_yj_breath() -> void:
	var is_fed := _is_fed()
	var from := _middle()
	var way := _player.facing
	var mouth := _player.position + Vector2(0, -24)
	var size := _range() / Balance.ATTACK_RANGE
	var half := deg_to_rad(Balance.YJ_BREATH.y if is_fed else Balance.YJ_BREATH.x)
	var reach := Balance.YJ_BREATH_REACH * size + Enemy.RADIUS
	if is_fed:
		for side: float in [-1.0, 1.0]:
			_play("yj_breath", mouth, way.angle() + side * deg_to_rad(Balance.YJ_BREATH.y - Balance.YJ_BREATH.x), size, false, way.x < 0.0)
	else:
		_play("yj_breath", mouth, way.angle(), size, false, way.x < 0.0)
	_game.shake(3.0)
	var ratio := Balance.YJ_BREATH_POWER * (Balance.YJ_BREATH_MANA if is_fed else 1.0)
	var targets := _game.targets_in(func(at: Vector2): return at.distance_to(from) <= Enemy.RADIUS * 2.0 or at.distance_to(from) <= reach and absf(way.angle_to(at - from)) <= half)
	for enemy in targets:
		_hit("yj_breath", enemy, _stats.roll_damage("mag") * ratio, way * 90.0, {"burn": Balance.BURN_RATIO})


## 절대영도: 화면 안의 모든 적. 마나를 쓰면 얼어붙는다.
func _cast_yj_zero() -> void:
	var is_fed := _is_fed()
	var view := _screen()
	_play("yj_zero", _player.position, 0.0, 1.25)
	_game.shake(4.0)
	var ratio := Balance.YJ_ZERO_POWER * (Balance.YJ_ZERO_MANA if is_fed else 1.0)
	for enemy in _game.targets_in(view.grow(Enemy.RADIUS).has_point):
		_hit("yj_zero", enemy, _stats.roll_damage("mag", 2) * ratio, Vector2.ZERO)
		if enemy not in _game.enemies:
			continue
		var slow := Balance.YJ_ZERO_SLOW_BOSS if enemy.is_boss and not is_fed else Balance.YJ_ZERO_SLOW
		enemy.ills.yj_cold_slow = maxf(slow, enemy.ills.yj_cold_slow if enemy.ills.yj_cold > 0.0 else 0.0)
		enemy.ills.yj_cold = _time(Balance.YJ_ZERO_TIME)
		if is_fed and not enemy.is_boss:
			enemy.stun(Balance.YJ_ZERO_FREEZE)
			_play("yj_ice", enemy.position + Vector2(0, -12))


## 화면에 보이는 자리
func _screen() -> Rect2:
	var view := _game.get_viewport_rect().size / Balance.BASE_ZOOM
	return Rect2(_game.screen_center() - view / 2.0, view)


# --- 형태변환 ---

## 무기 하나를 휘두르는 연출. 뤼엔의 것과 모양은 같고 호박빛이 돈다.
func draw_arm(arm: String, spot: Vector2, way: Vector2, reach: float) -> void:
	var size := reach / Balance.ATTACK_RANGE
	RuenArms.show(_game.effects, arm, spot, way, size, false, Vector2.INF, Yongin.AMBER)
	if SkinMoves.find(_player.hero.costume, arm).is_empty(): # 용인::조감의 모습이면 팔이 바로 무기가 된다.
		RuenArms.hold(_game.effects, arm, spot, way, size, Yongin.AMBER)
	_game.shake(RuenArms.find(arm).hermes * 1.5)
	if arm == "cone":
		_player.yongin.dash_left = maxf(_player.yongin.dash_left, Balance.CONE_TIME + 0.1)
		_player.dash(way * RuenArms.LINES.cone[0] * size * Balance.CONE_RIDE, Balance.CONE_TIME)


func reached(arm: String, from: Vector2, way: Vector2, reach: float, spot: Vector2) -> Array[Enemy]:
	var found := _game.ruen_skills._reached(arm, from, way, reach / Balance.ATTACK_RANGE, spot)
	for enemy in found.slice(0, RuenSkills.BURSTS):
		RuenArms.burst(_game.effects, enemy.position, false, Yongin.AMBER)
	return found


# --- 충왕 ---

func dash() -> void:
	var yongin := _player.yongin
	var every := _player.passive("yj_dash")
	if every <= 0.0 or yongin.dash_wait > 0.0 or yongin.iai_left > 0.0 or _player.stunned > 0.0 or _player.is_held() or _player.boss_trapped_left > 0.0:
		return
	var way := _player._steer().normalized()
	if way == Vector2.ZERO:
		way = _player.facing
	yongin.dash_wait = every
	yongin.dash_left = Balance.YJ_DASH_TIME + 0.05
	_player.hero.act("yj_dash")
	_player.dash(way * Balance.YJ_DASH_LENGTH, Balance.YJ_DASH_TIME)


# --- 벽력일섬 ---

## 바라보는 쪽 화면 끝까지 달리며 길을 벤다. 끝나면 Yongin이 흐트러뜨린다.
func _draw_iai() -> void:
	var way := _player.facing
	var from := _middle()
	var view := _screen()
	var far := FriendsView._to_edge(way, view.size / 2.0) + view.get_center() - _player.position
	var length := maxf(far.dot(way), Balance.YJ_IAI_LEAST)
	_player.hero.act("yj_iai")
	if _player.hero.costume == SkinMoves.HERO:
		_pose("yh_leave", _player.position, way.x < 0.0)
	_player.dash(way * length, Balance.YJ_IAI_TIME, true)
	_play("yj_iai", from + way * length / 2.0, way.angle(), length / Balance.YJ_IAI_LENGTH, false, way.x < 0.0)
	_game.note("벽력일섬", Yongin.AMBER)
	_game.shake(9.0)
	var power := (1.0 + _player.passive("skill_power")) * (1.0 + _player.passive("space_power"))
	for enemy in _in_front(length, Balance.YJ_IAI_HALF):
		_game.effects.play(_player.hero.fx("yj_hit"), enemy.position + Vector2(0, -14), randf_range(-0.4, 0.4))
		_game.space_hit("yj_iai", enemy, _stats.roll_strike("yj_iai") * power)

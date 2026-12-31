class_name TaehyeonSkills
extends SkillCaster
## 이태현의 흡혈과 혈마법, 찐돈 흉내, 그리고 이카로스의 날개.

const BLOOD := Color("c83040")
const FEATHER := Color("f4f0e8")

var _allure_wait := Balance.ALLURE_EVERY


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	var taehyeon := _player.taehyeon
	taehyeon.noted.connect(func(text): game.note(text, BLOOD))
	taehyeon.veiled.connect(_burst_veil)
	taehyeon.charged.connect(_charge)


## 입은 스킨에 맞는 연출. 공운루가 베낀 것은 본래 모습이다.
func _look(sheet: String) -> String:
	return sheet if _is_copy else _player.hero.fx(sheet)


func _play(sheet: String, at: Vector2, angle := 0.0, size := 1.0, gray := false, mirrored := false) -> void:
	super(_look(sheet), at, angle, size, gray, mirrored)


# --- SPACE ---

## SPACE 공격을 할 때마다 부른다.
func on_strike(strike: String) -> void:
	if strike not in Taehyeon.FORMS:
		return
	var taehyeon := _player.taehyeon
	taehyeon.form = (taehyeon.form + 1) % Taehyeon.FORMS.size()
	if strike == "blood_sweep" and taehyeon.ideal() >= 2:
		_dash_through(Balance.IDEAL_DASH, Balance.THRUST_HALF_WIDTH, Balance.IDEAL_DASH_POWER, 0.12)


## 이상을 쫓는 2단계: 휩쓸고 나서 짧게 돌진한다. 스킬이 아니라 SPACE 스킬에 딸린 피해다.
func _dash_through(length: float, half_width: float, ratio: float, time: float) -> void:
	_play("blood_dash", _middle(), _player.facing.angle(), length / 60.0)
	var targets := _in_front(length, half_width)
	_player.dash(_player.facing * length, time)
	for enemy in targets:
		_strike_extra(enemy, _player.stats.roll_damage("str") * ratio * _player.stats.skill_mult() * _player.space_power())


# --- 흡혈 ---

func _cast_blood_bite() -> void:
	var enemy := _nearest(_seen().filter(func(other): return not other.is_thing))
	if enemy == null:
		return
	var way := _player.position.direction_to(enemy.position)
	var gap := maxf(_player.position.distance_to(enemy.position) - Balance.BITE_GAP, 0.0)
	_player.dash(way * gap, 0.12)
	if not await _wait(0.12) or not is_instance_valid(enemy) or enemy not in _game.enemies:
		return
	_play("blood_bite", enemy.position + Vector2(0, -12))
	var before := enemy.hp
	var is_down := _hit("blood_bite", enemy, _stats.roll_damage("str") * 2.0, way * 60.0)
	var dealt := maxf(before, 0.0) if is_down else enemy.lost(before)
	if dealt > 0.0:
		var healed := _player.taehyeon.bite(enemy, dealt, is_down, Balance.dog_stats(_game.wave).hp)
		_game.effects.number(_player.position + Vector2(0, -30), "+" + Tally.short(maxf(healed, 1.0)), BLOOD, 0.8, 24)


# --- 혈마법 ---

## 쓸 체력과, 그만큼 더하는 피해
func _open_vein(skill: String) -> Array[float]:
	var spent := _player.taehyeon.blood_cost(skill)
	return [spent, _player.taehyeon.blood_power(spent)]


## 체력을 치른다. 맞은 적이 있으면 흐르는 피로 되찾는다.
func _pay(spent: float, has_hit: bool) -> void:
	_game.effects.play(_look("blood_spill"), _middle())
	_player.lose_hp(spent)
	if has_hit and not _is_copy:
		_player.taehyeon.flow_back(spent)


func _cast_blood_thorn() -> void:
	var vein := _open_vein("blood_thorn")
	var length := _range() * Balance.THORN_REACH
	_play("blood_thorn", _middle() + Vector2(0, 8), _player.facing.angle(), length / 88.0)
	var targets := _game.targets_in_arc(_middle(), _player.facing, length)
	for enemy in targets:
		_hit("blood_thorn", enemy, _stats.roll_damage("str") * 1.8 + vein[1], _player.facing * 120.0)
	_pay(vein[0], not targets.is_empty())


func _cast_blood_chain() -> void:
	var vein := _open_vein("blood_chain")
	var radius := _range() * Balance.CHAIN_RADIUS
	_play("blood_chain", _middle(), 0.0, radius / 120.0)
	var targets := _in_circle(_middle(), radius)
	for enemy in targets:
		if _hit("blood_chain", enemy, _stats.roll_damage("str") * 1.5 + vein[1], Vector2.ZERO):
			continue
		if enemy.is_boss:
			enemy.ills.heel_slow = maxf(Balance.CHAIN_SLOW, enemy.ills.heel_slow if enemy.ills.heel > 0.0 else 0.0)
			enemy.ills.heel = maxf(enemy.ills.heel, _time(Balance.CHAIN_TIME))
		else:
			_game.skills.pull(enemy)
	_pay(vein[0], not targets.is_empty())


## 창의 비: 떨어질 때마다 시야 안의 적 하나를 새로 노린다.
func _cast_blood_rain() -> void:
	var vein := _open_vein("blood_rain")
	_pay(vein[0], not _seen().is_empty())
	for i in Balance.RAIN_COUNT:
		if i > 0 and not await _wait(Balance.RAIN_GAP):
			return
		var seen := _seen().filter(func(enemy): return not enemy.is_thing)
		var at: Vector2 = seen.pick_random().position if not seen.is_empty() else _player.position + Vector2.from_angle(randf() * TAU) * randf_range(20.0, _player.sight() * 0.7)
		_play("blood_spear", at + Vector2(0, -34))
		for enemy in _in_circle(at + Vector2(0, -7), Balance.RAIN_RADIUS):
			_hit("blood_rain", enemy, _stats.roll_damage("str") * 1.5 + vein[1] / Balance.RAIN_COUNT, Vector2.ZERO)


func _cast_blood_veil() -> void:
	var spent := _player.taehyeon.blood_cost("blood_veil")
	_game.effects.play(_look("blood_spill"), _middle())
	_player.lose_hp(spent)
	_player.raise_shield(spent * Balance.VEIL_SHIELD, Balance.VEIL_TIME)
	_player.taehyeon.veil_left = Balance.VEIL_TIME
	_game.effects.play(_look("blood_veil"), _middle())


func _burst_veil() -> void:
	if _player.dead:
		return
	var radius := _range() * Balance.VEIL_RADIUS
	_play("blood_burst", _middle(), 0.0, radius / 60.0)
	_game.shake(2.5)
	for enemy in _in_circle(_middle(), radius):
		_hit("blood_veil", enemy, _stats.roll_damage("str") * 1.5, _player.position.direction_to(enemy.position) * 160.0)


# --- 찐돈 흉내 ---

func _cast_false_don() -> void:
	var spent := _player.taehyeon.blood_cost("false_don")
	_player.lose_hp(spent)
	if _player.is_staggered():
		return
	_player.taehyeon.start_don()
	_game.flash(Color("0a0206") if _is_dark() else Color("6c0c18"), 0.3, 0.35)
	_play("blood_burst", _middle(), 0.0, 0.9)


## 마지막 돌진
func _charge() -> void:
	var length := Balance.DON_DASH * _player.seolui.reach()
	_play("blood_charge", _middle(), _player.facing.angle(), length / 150.0)
	_game.shake(6.0)
	var targets := _in_front(length, Balance.DON_WIDTH)
	_player.dash(_player.facing * length, 0.18)
	_player.office.untouchable = maxf(_player.office.untouchable, 0.18)
	var power := Balance.DON_POWER_IDEAL if _player.taehyeon.ideal() >= 3 else Balance.DON_POWER
	for enemy in targets:
		_hit("false_don", enemy, _stats.roll_damage("str") * power, _player.facing * 260.0)


## [ 영원불멸의 지옥도(진) ]을 입으면 피가 검다.
func _is_dark() -> bool:
	return not _is_copy and _player.hero.costume == Taehyeon.HELL


# --- 이카로스의 날개 ---

## F: 깃털을 사방에 흩뿌린다. 테크 없이도 쓸 수 있다.
func scatter_feathers() -> void:
	var taehyeon := _player.taehyeon
	if _player.inventory.effect("feathers") <= 0.0 or taehyeon.feather_wait > 0.0 or _player.stunned > 0.0 or _player.is_held():
		return
	taehyeon.feather_wait = Balance.FEATHER_EVERY
	for i in Balance.FEATHERS:
		_game.effects.fly(_look("feather"), _middle(), Vector2.from_angle(TAU * i / Balance.FEATHERS), Balance.FEATHER_REACH, 0.35)
	var best: String = "str"
	for stat: String in ["agi", "mag"]:
		if _player.stats.total(stat) > _player.stats.total(best):
			best = stat
	for enemy in _in_circle(_middle(), Balance.FEATHER_REACH):
		_strike_extra(enemy, _player.stats.roll_damage(best) * Balance.FEATHER_POWER * _player.stats.skill_mult())


# --- 매료와 찐돈 흉내의 피바람 ---

func _process(delta: float) -> void:
	super(delta)
	if _is_copy or _player.dead:
		return
	if _player.taehyeon.don_left > 0.0:
		queue_redraw()
	if _player.passive("allure") <= 0.0:
		return
	_allure_wait = maxf(_allure_wait - delta, 0.0)
	if _allure_wait > 0.0:
		return
	var enemy := _nearest(_seen().filter(func(other): return not other.is_boss and not other.is_thing))
	if enemy:
		_allure_wait = Balance.ALLURE_EVERY
		enemy.stun(Balance.ALLURE_TIME)
		_game.effects.play(_look("allure"), enemy.position + Vector2(0, -enemy.height() - 6.0))


func _draw() -> void:
	super()
	if _is_copy or _player.taehyeon.don_left <= 0.0:
		return
	draw_gale(self, _player.position, _game.elapsed, _is_dark())


## 발밑을 도는 피바람
static func draw_gale(on: CanvasItem, center: Vector2, time: float, is_dark: bool) -> void:
	var dark := Color("050207") if is_dark else Color("7a0c1c")
	var bright := Color("4a0914") if is_dark else BLOOD
	for i in 14:
		var turn := time * 5.0 + TAU * i / 14.0
		var at := center + Vector2.from_angle(turn) * Vector2(15.0 + i % 3 * 3.0, 6.0 + i % 3)
		on.draw_rect(Rect2(at.round(), Vector2(3, 1) if i % 2 == 0 else Vector2(2, 2)), dark if i % 2 == 0 else bright)

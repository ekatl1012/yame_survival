class_name SisyaSkills
extends SkillCaster
## 시샤의 스킬: 서막/광란, 너, 내 점심이니?, 진혼곡. 이담연이 베낀 십자난무와 책사의 표식도 여기서 그린다.

const PRELUDE_DRAWN := 49.0 ## 그림 속 반지름(px)
const CUT_DRAWN := 49.0
const MELODY_DRAWN := 66.0
const SHEETS: Array[String] = ["sis_cut", "sis_cut2", "sis_cross"]

var _hidden: Array[Enemy] = [] ## 삼켜져 보이지 않게 한 적


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	_player.sisya.noted.connect(func(text): game.note(text, Sisya.LIGHT))
	_player.sisya.scouted.connect(_scout)


func _process(delta: float) -> void:
	super(delta)
	if _is_copy:
		return
	for i in range(_hidden.size() - 1, -1, -1):
		if not is_instance_valid(_hidden[i]):
			_hidden.remove_at(i)
		elif not _hidden[i].is_gulped():
			_hidden[i].visible = true
			_hidden.remove_at(i)
	for enemy in _game.enemies:
		if enemy.is_gulped() and enemy not in _hidden:
			enemy.visible = false
			_hidden.append(enemy)


## 지금 그 스킬을 쓸 수 없는 까닭. 쓸 수 있으면 빈 문자열
func cast_block(skill: String) -> String:
	return "삼킬 적이 가까이에 없습니다" if skill == "sis_lunch" and _prey() == null else ""


## 십자난무가 맞은 자리
func on_hit(enemy: Enemy, blow: Dictionary) -> void:
	if blow.get("from", "") in [Sisya.CROSS, "sis_dance"]:
		_game.effects.play("sis_hit", enemy.position + Vector2(0, -12), randf() * TAU, 0.7)


## 책사: 가장 가까운 적에게 표식을 남긴다.
func _scout() -> void:
	var enemy := _nearest(_seen().filter(func(other): return not other.is_thing))
	if enemy == null:
		return
	enemy.ills.sis_mark = Balance.SIS_MARK_TIME
	_player.sisya.rest_scout()


func _cast_sis_prelude() -> void:
	var radius := _range() * Balance.SIS_PRELUDE_REACH
	var targets := _in_circle(_middle(), radius)
	var most := _stats.total("agi") + (_stats.total("pro") * 0.5 if _player.passive("sis_accel") > 0.0 else 0.0)
	_play("sis_prelude", _middle(), 0.0, radius / PRELUDE_DRAWN)
	_game.aimed = targets.size()
	for enemy in targets:
		_hit("sis_prelude", enemy, _stats.throw_damage(1, maxi(int(most), 1)) * Balance.SIS_PRELUDE, _middle().direction_to(enemy.position) * 90.0)
	var melody := _player.sisya.gain_melody(_stats.other_die(3))
	if melody <= 0:
		return
	_play("sis_melody", _middle(), 0.0, radius * 1.3 / MELODY_DRAWN)
	for enemy in _seen():
		_game.extra_hit_from("sis_prelude", enemy, melody * _stats.total("agi") * Balance.SIS_MELODY_HURT, Sisya.LIGHT)


# --- 너, 내 점심이니? ---

func _prey() -> Enemy:
	var reach := _range() * Balance.SIS_FAR
	return _nearest(_seen().filter(func(enemy): return not enemy.is_thing and enemy.position.distance_to(_player.position) <= reach + Enemy.RADIUS))


## 삼킨 적은 3초 뒤 뱉어진다. 보스와 다른 사람은 삼키지 못하고 한입 문다.
func _cast_sis_lunch() -> void:
	var enemy := _prey()
	if enemy == null:
		return
	var is_bite := enemy.is_boss or enemy is Rival
	var time := _time(Balance.SIS_LUNCH_TIME)
	_play("sis_lunch", enemy.position + Vector2(0, -enemy.height() * 0.5), 0.0, clampf(enemy.height() / 46.0, 0.8, 1.6))
	if not is_bite:
		enemy.stun(time)
		enemy.ills.sis_gulp = time + 0.2 # 뱉을 때 스스로 푼다. 내가 쓰러지면 저절로 풀린다.
	if not await _wait(time) or not is_instance_valid(enemy) or enemy not in _game.enemies:
		return
	enemy.ills.sis_gulp = 0.0
	_play("sis_spit", enemy.position + Vector2(0, -12))
	_game.shake(2.0)
	_game.extra_hit_from("sis_lunch", enemy, enemy.reduce(enemy.max_hp * Balance.SIS_LUNCH_BITE) if is_bite else enemy.max_hp * Balance.SIS_LUNCH_HURT, Sisya.LIGHT)


# --- 진혼곡 ---

## fine을 열면 3 + 민첩 10마다 1번(최대 30), 아니면 1 + 민첩 10마다 1번(최대 10)
func _times() -> int:
	var more := floori(_stats.total("agi") / 10.0)
	if not _is_copy and _player.passive("sis_fine") > 0.0:
		return mini(Balance.SIS_FINE.x + more, Balance.SIS_FINE.y)
	return mini(Balance.SIS_REQUIEM_TIMES.x + more, Balance.SIS_REQUIEM_TIMES.y)


func _cast_sis_requiem() -> void:
	var times := _times()
	var gap := minf(Balance.SIS_REQUIEM_GAP, Balance.SIS_REQUIEM_TIME / times)
	var time := Balance.SIS_REQUIEM_WIND + gap * times
	_player.office.untouchable = maxf(_player.office.untouchable, time + 0.1)
	_player.sisya.gone_left = time
	if not await _wait(Balance.SIS_REQUIEM_WIND):
		return
	var turn := randf() * TAU
	for i in times:
		var targets := _in_circle(_middle(), _range() * Balance.SIS_FAR)
		_game.aimed = targets.size()
		turn += TAU * 0.38
		for enemy in targets:
			_play("sis_requiem", enemy.position + Vector2(0, -12), turn + randf_range(-0.3, 0.3), 0.8)
			_hit("sis_requiem", enemy, _stats.roll_damage("agi") * Balance.SIS_REQUIEM, Vector2.ZERO)
		if not targets.is_empty():
			_game.shake(1.0)
		if not await _wait(gap):
			return


# --- 책갈피의 십자난무 ---

func _cast_sis_dance() -> void:
	var data: Dictionary = Techs.STRIKES[Sisya.CROSS]
	var reach: float = _range() * data.reach
	for i in Balance.SIS_DANCE.size():
		if i > 0 and not await _wait(Balance.HIT_GAP):
			return
		var way := _player.facing
		var from := _middle()
		var targets := _game.targets_in(func(at: Vector2): return _game._in_reach(Sisya.CROSS, at - from, way, _range()))
		_game.aimed = targets.size()
		_play(SHEETS[i], from, way.angle(), reach / CUT_DRAWN)
		for enemy in targets:
			_hit("sis_dance", enemy, _stats.roll_damage("agi") * Balance.SIS_DANCE[i], way * 50.0)

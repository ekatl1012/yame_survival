class_name SeonghyeonSkills
extends SkillCaster
## 이성현의 Q/E/R 스킬과 진동.

const STEEL := Color("7fd8d0")

var _guard_left := 0.0
var _guard := 0.0 ## 강화 방어로 얻은 보호막


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	var seonghyeon := _player.seonghyeon
	seonghyeon.noted.connect(func(text): game.note(text, STEEL))
	seonghyeon.shielded.connect(func(): game.effects.play("steel_guard", _middle()))
	seonghyeon.waited.connect(func(): game.effects.play("steel_guard", _middle(), 0.0, 1.3))


# --- 진동 ---

## 진동을 쌓는다. 다 차면 자세가 무너진다.
func shake(enemy: Enemy, amount: int) -> void:
	if amount <= 0 or _player.passive("tremor") <= 0.0 or enemy not in _game.enemies or enemy.is_thing:
		return
	var ills := enemy.ills
	ills.tremor += amount + int(_player.inventory.effect("more_tremor"))
	ills.tremor_left = Balance.TREMOR_TIME
	if ills.tremor < Balance.TREMOR_MAX:
		return
	ills.tremor = 0
	ills.collapse = Balance.COLLAPSE_TIME
	enemy.stun(Balance.TREMOR_STUN_BOSS if enemy.is_boss else Balance.TREMOR_STUN)
	var at := enemy.position
	_game.effects.number(at + Vector2(0, -enemy.height() + 8.0), "자세 붕괴", STEEL, 0.9)
	_game.effects.play("tremor", at + Vector2(0, -6))
	if _player.passive("dragon") <= 0.0:
		return
	_game.effects.play("dragon_claw", at + Vector2(0, -16))
	_game.shake(4.0)
	for other in _in_circle(at + Vector2(0, -7), Balance.DRAGON_RADIUS):
		_game.extra_hit(other, _player.stats.roll_damage("vit") * 1.5 * (1.0 + _player.inventory.effect("dragon_claw")) * _player.stats.skill_mult() * _player.power(), STEEL)


# --- 스킬 ---

## 내려찍기: 잘 나오면 한 번 더 내려찍는다. 타누의 칼날도 닿는 거리를 늘려 준다.
func _cast_seong_slam() -> void:
	for i in Balance.SEONG_SLAMS:
		var size := _range() * (1.0 if _is_copy else _player.terra.blade_reach("tanu"))
		var at := _middle() + _player.facing * size * Balance.SEONG_SLAM_FORWARD
		var radius := size * Balance.SEONG_SLAM_RADIUS
		var dice := _stats.roll_damage("str", 2)
		_play("seong_slam" if _is_copy else _player.hero.fx("seong_slam"), at, 0.0, radius / 46.0 * (1.0 + i * 0.1))
		_game.shake(3.0 + i * 1.5)
		for enemy in _in_circle(at, radius):
			_hit("seong_slam", enemy, dice * 0.8, _player.facing * 120.0)
		if dice < _stats.die("str") + 1 or i == Balance.SEONG_SLAMS - 1:
			return
		if not await _wait(Balance.SEONG_SLAM_GAP):
			return
		_game.note("한 번 더!", STEEL)
		_player.hero.act("seong_slam")


## 강화 방어: 끝날 때 남은 보호막이 터진다.
func _cast_guard_up() -> void:
	_guard = _stats.roll("vit") + _stats.roll("vit")
	_guard_left = Balance.GUARD_UP_TIME
	_player.shield += _guard
	_player.shield_left = maxf(_player.shield_left, Balance.GUARD_UP_TIME + 0.2)
	_play("steel_guard", _middle(), 0.0, 1.2)


func _step_guard(delta: float) -> void:
	if _guard_left <= 0.0:
		return
	_guard_left -= delta
	if _guard_left > 0.0:
		return
	var rest := minf(_player.shield, _guard)
	_player.shield -= rest
	if rest <= 0.0:
		return
	var radius := _range() * Balance.GUARD_UP_RADIUS
	_play("tremor", _middle(), 0.0, radius / 40.0)
	_game.shake(4.0)
	for enemy in _in_circle(_middle(), radius):
		_hit("guard_up", enemy, rest, _player.position.direction_to(enemy.position) * 220.0)


## 메치기: 가까운 적에게 붙어 잡아 메친다.
func _cast_suplex() -> void:
	var target := _nearest(_seen())
	if target == null:
		return
	var gap := _player.position.distance_to(target.position)
	var way := _player.position.direction_to(target.position)
	if gap > Balance.PULL_GAP:
		_player.dash(way * minf(gap - Balance.PULL_GAP, _range() * Balance.SUPLEX_REACH), 0.1)
	if not is_instance_valid(target) or target not in _game.enemies:
		return
	target.stun(_time(0.2))
	if not await _wait(0.12) or not is_instance_valid(target) or target not in _game.enemies:
		return
	var at := target.position
	_play("suplex", at + Vector2(0, -20))
	_game.shake(6.0)
	var others := _in_circle(at + Vector2(0, -7), Balance.SUPLEX_RADIUS)
	var dice := _stats.roll_damage("str") * 1.2 + _stats.roll_damage("vit") * 1.2
	_game.extra_hit(target, _time(target.hp * (Balance.SUPLEX_BITE_BOSS if target.is_boss else Balance.SUPLEX_BITE)), STEEL)
	_game.aimed = others.size()
	for enemy in others:
		_hit("suplex", enemy, dice * (1.0 if enemy == target else 0.5), way * 200.0)


func _cast_seong_cqc() -> void:
	_player.seonghyeon.start_cqc()
	_play("cqc", _middle())
	_game.note("CQC", STEEL)


func _process(delta: float) -> void:
	super(delta)
	if not _is_copy and not _player.dead:
		_step_guard(delta)

class_name DabiSkills
extends SkillCaster
## 다비의 Q/E/R 스킬과, 열기가 가득 차 터지는 불안정. 바닥에 남은 불도 여기서 태운다.

## 그림 속 반지름(px)
const INFERNO_DRAWN := 92.0
const BURST_DRAWN := 60.0

var _fire := DabiFire.new()
var _run_left := 0.0 ## 발밑에 불길을 남기는 시간(초)
var _run_tick := 0.0


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	add_child(_fire)
	if not is_copy:
		_player.dabi.burst.connect(_on_burst)


func cast(skill: String) -> void:
	super(skill)
	if not _is_copy:
		_player.dabi.add_heat(Techs.SKILLS[skill].heat)


## 지금 그 스킬을 쓸 수 없는 까닭
func cast_block(skill: String) -> String:
	return "맞힐 적이 보이지 않습니다" if skill == "dabi_spread" and _seen().is_empty() else ""


## 번지는 불씨: 가장 가까운 적에게 옮겨 붙는 불씨를 날린다.
func _cast_dabi_spread() -> void:
	var target := _nearest(_seen())
	if target == null:
		return
	_shoot("ember", target, func(enemy: Enemy, way: Vector2):
		_play("dabi_spread", enemy.position + Vector2(0, -10))
		if not _hit("dabi_spread", enemy, _stats.roll_damage("mag") * 1.8, way * 60.0) and enemy in _game.enemies and enemy.ills.burn > 0.0:
			enemy.ills.is_catching = true)


## 번지는 불씨가 남은 채 쓰러졌다. 남은 화상이 가까운 적에게 옮겨 간다. 옮겨 간 불씨는 더 번지지 않는다.
func pass_on(enemy: Enemy) -> void:
	if not enemy.ills.is_catching or enemy.ills.burn <= 0.0:
		return
	var from := enemy.position
	var near := _game.enemies.filter(func(other): return not other.is_thing and other != enemy and other.position.distance_to(from) <= Balance.CATCH_REACH)
	near.sort_custom(func(a, b): return a.position.distance_squared_to(from) < b.position.distance_squared_to(from))
	var amount := enemy.ills.burn
	for other: Enemy in near.slice(0, Balance.CATCH_COUNT):
		_shoot("ember", other, func(caught: Enemy, _way: Vector2):
			_play("dabi_catch", caught.position + Vector2(0, -10))
			caught.ills.add_burn(amount), from + Vector2(0, -9))


## 불길 걷기: 지나간 자리에 불길이 남는다.
func _cast_dabi_run() -> void:
	_run_left = _time(Balance.RUN_TIME)
	_run_tick = Balance.RUN_EVERY
	_player.dabi.run_left = maxf(_player.dabi.run_left, _run_left)
	_play("dabi_run", _player.position + Vector2(0, -8))


func _step_run(delta: float) -> void:
	if _run_left > 0.0:
		_run_left -= delta
		if _fire.steps.is_empty() or _fire.steps[-1].at.distance_to(_player.position) >= Balance.RUN_GAP:
			_fire.steps.append({"at": _player.position, "left": _time(Balance.RUN_STAY)})
	if _fire.steps.is_empty():
		return
	_run_tick -= delta
	if _run_tick > 0.0:
		return
	_run_tick += Balance.RUN_EVERY
	for enemy in _game.targets_in(_touches_step): # 불길이 겹친 자리에서도 한 번만 다친다.
		_hit("dabi_run", enemy, _stats.roll_damage("mag") * 0.3, Vector2.ZERO)


func _touches_step(at: Vector2) -> bool:
	return _fire.steps.any(func(fire): return at.distance_to(fire.at + Vector2(0, -7)) <= Balance.RUN_HALF + Enemy.RADIUS)


## 겁화: 그 자리 둘레가 불바다가 된다. 갈수록 뜨거워진다.
func _cast_dabi_inferno() -> void:
	var time := Balance.INFERNO_EVERY * Balance.INFERNO_DICE.size()
	_fire.seas.append({"at": _player.position, "radius": Balance.INFERNO_RADIUS * _player.seolui.reach(), "left": time + 0.3, "whole": time + 0.3, "wait": Balance.INFERNO_EVERY, "count": 0})
	_play("dabi_inferno", _player.position, 0.0, Balance.INFERNO_RADIUS * _player.seolui.reach() / INFERNO_DRAWN)
	_game.shake(5.0)
	_game.flash(Dabi.FIRE, 0.35, 0.25)


func _step_seas(delta: float) -> void:
	if not _is_copy:
		_player.dabi.is_sheltered = _fire.seas.any(func(sea): return sea.at.distance_to(_player.position) <= sea.radius)
	var is_deep := not _is_copy and _player.passive("endless_inferno") > 0.0
	for sea in _fire.seas:
		sea.wait -= delta
		if sea.wait > 0.0 or sea.count >= Balance.INFERNO_DICE.size():
			continue
		sea.wait += Balance.INFERNO_EVERY
		var dice: float = Balance.INFERNO_DICE[sea.count]
		sea.count += 1
		_play("dabi_inferno", sea.at, 0.0, sea.radius / INFERNO_DRAWN)
		_game.shake(1.5 + sea.count * 0.5)
		for enemy in _in_circle(sea.at, sea.radius):
			var more := 1.0 + _player.passive("endless_inferno") if is_deep and enemy.ill("burn") > 0.0 else 1.0
			_hit("dabi_inferno", enemy, _stats.roll_damage("mag") * dice * more, Vector2.ZERO)


## 불안정: 가득 찬 열기가 둘레로 터진다.
func _on_burst() -> void:
	_player.hero.act("dabi_unstable")
	_play("dabi_unstable", _middle(), 0.0, Balance.UNSTABLE_RADIUS / BURST_DRAWN)
	_game.shake(5.0)
	_game.note("불안정", Dabi.FIRE)
	for enemy in _in_circle(_middle(), Balance.UNSTABLE_RADIUS):
		_game.extra_hit(enemy, _stats.roll_damage("mag") * 1.5 * _player.power(), Dabi.FIRE)


func _process(delta: float) -> void:
	super(delta)
	if _player.dead:
		return
	_step_run(delta)
	_step_seas(delta)

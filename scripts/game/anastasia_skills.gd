class_name AnastasiaSkills
extends SkillCaster
## 아냐스타샤 볼코바의 스킬: 집중, 일대일 결투, 심장 노리기, 베낀 관통샷. 관통샷의 연출과 원호 사격술, 겨누는 길도 맡는다.

const BOW := Vector2(26, -56) ## 화살이 나가는 자리. 옆을 볼 때
const CHEST := Vector2(0, -12) ## 화살이 맞는 높이
const TAIL := 40.0 ## 그림의 가운데에서 화살의 꼬리까지
const DUEL_DRAWN := 78.0
const GOLD := Color("ffd98a")
const PIP := Color("e8404c")

var _halved := {} ## 돌아가는 여행길이 이미 알아본 보스
var _news_wait := 0.0


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	_player.anastasia.noted.connect(func(text): game.note(text, Anastasia.LIGHT))
	_player.anastasia.covered.connect(_cover)
	_player.anastasia.reversed.connect(_on_reversed)


func _process(delta: float) -> void:
	super(delta)
	if _is_copy or _player.dead:
		return
	_news_wait = maxf(_news_wait - delta, 0.0)
	_stats.regrets = _game.boss is BossAnastasia and (_game.boss as BossAnastasia).regrets()
	var anastasia := _player.anastasia
	if anastasia.is_aiming():
		queue_redraw()
		if anastasia.heat >= anastasia.limit():
			_fire_heart()
	elif _was_aiming:
		queue_redraw()
	_was_aiming = anastasia.is_aiming()
	if _player.passive("ana_trip") > 0.0:
		_watch_bosses()


var _was_aiming := false


## 돌아가는 여행길: 보스의 체력이 절반 아래로 내려가는 순간
func _watch_bosses() -> void:
	for enemy in _game.enemies:
		if enemy.is_boss and enemy.hp < enemy.max_hp * 0.5 and enemy.hp > 0.0 and not _halved.has(enemy.get_instance_id()):
			_halved[enemy.get_instance_id()] = true
			_player.anastasia.trip_left = Balance.ANA_TRIP_TIME
			_game.note("돌아가는 여행길", Anastasia.LIGHT)


# --- 겨누기 ---

## 아냐스타샤의 스킨을 입었는지. 스킨의 동작 그림에는 놓는 순간의 빛과 휘두른 자국이 이미 들어 있다.
func _is_worn() -> bool:
	return Skins.base(_player.hero.costume) == Anastasia.ID


## 스킨마다 다른 연출이 있으면 그것으로 보여 준다.
func _play(sheet: String, at: Vector2, angle := 0.0, size := 1.0, gray := false, mirrored := false) -> void:
	super(sheet if _is_copy or gray else _player.hero.fx(sheet), at, angle, size, gray, mirrored)


## 화살이 나가는 자리
func muzzle(way: Vector2) -> Vector2:
	var x := 0.0 if absf(way.y) > absf(way.x) + 0.01 else signf(way.x) * BOW.x
	return _player.position + Vector2(x, BOW.y if _is_worn() else CHEST.y)


func _shot_length(held: float) -> float:
	var data: Dictionary = Techs.STRIKES[Anastasia.SHOT]
	return _stats.attack_range() * (1.0 + _player.strike_gear("reach")) * _player.seolui.reach() * _player.office.reach() * _player.terra.blade_reach(data.owner) * Anastasia.stretch(held) * data.reach * Balance.THRUST_REACH


func _heart_length() -> float:
	return _range() * Balance.ANA_HEART_REACH


## 저격수의 눈: 화살이 지나갈 길과 끝. 내 화면에만 그린다.
func _draw() -> void:
	super()
	if _is_copy or _player.dead or not _player.anastasia.is_aiming():
		return
	var anastasia := _player.anastasia
	var is_heart := anastasia.heat >= 0.0
	if is_heart:
		_draw_heat(int(anastasia.heat), int(anastasia.limit()))
	if _player.passive("ana_eye") <= 0.0:
		return
	var way := _player.facing
	var length := _heart_length() if is_heart else _shot_length(anastasia.draw)
	var half := Balance.ANA_HEART_HALF if is_heart else Balance.THRUST_HALF_WIDTH
	var most: int = Balance.ANA_HEART[clampi(int(anastasia.heat), 2, 5)][1] if is_heart else Techs.STRIKES[Anastasia.SHOT].targets
	var hits := _path(way, length, half, most)
	var end := _middle() + way * length + CHEST * 0.5 if hits.size() < most else hits[-1].position + CHEST
	var from := muzzle(way)
	draw_line(from.round(), end.round(), Color(GOLD, 0.75), 1.0)
	for enemy in hits: # 맞을 적마다 작은 꺾쇠
		var at := (enemy.position + CHEST).round()
		for side in [-1.0, 1.0]:
			draw_line(at + Vector2(side * 9.0, -7), at + Vector2(side * 9.0, -3), GOLD, 1.0)
			draw_line(at + Vector2(side * 9.0, -7), at + Vector2(side * 5.0, -7), GOLD, 1.0)
	if hits.size() < most:
		draw_line(end + way.orthogonal() * 5.0, end - way.orthogonal() * 5.0, GOLD, 1.0)


## 길 위에서 먼저 맞을 적부터. 고르기만 하므로 무엇도 때리지 않는다.
func _path(way: Vector2, length: float, half: float, most: int) -> Array[Enemy]:
	var from := _middle()
	var found := _game.targets_in(func(at: Vector2): return at.distance_to(from) <= Enemy.RADIUS or _game.in_line(at - from, way, length, half), false)
	return _game._first_hit(found, from, most)


## 집중 예열: 발밑에 쌓인 만큼 채워지는 칸
func _draw_heat(count: int, most: int) -> void:
	var at := (_player.position + Vector2(-most * 4.0, 7)).round()
	for i in most:
		draw_rect(Rect2(at + Vector2(i * 8, 0), Vector2(7, 5)), UiKit.NIGHT)
		draw_rect(Rect2(at + Vector2(i * 8 + 1, 1), Vector2(5, 3)), PIP if i < count else Color("4a2c30"))


## 예열이 끝까지 차면 저절로 쏜다. 봉인 같은 것에 막혀 있으면 풀릴 때까지 겨눈다.
func _fire_heart() -> void:
	for key: String in ["skill_r", "skill_q", "skill_e"]:
		var star := _player.skill_on(key)
		if star.get("skill", "") == Anastasia.HEART and _game.cast_block(star).is_empty():
			_game._perform(star)
			return


## R을 처음 눌렀다.
func begin_heart(star: Dictionary) -> void:
	var mp := _player.skill_mp(star)
	_player.last_key = star.key
	_player.anastasia.begin_heart()
	_player.use_mp(mp)


# --- 화살 ---

## 화살 한 대의 연출. 맞은 적이 있으면 마지막으로 맞은 적까지 날아간다.
func fly_arrow(from: Vector2, to: Vector2, size := 1.0, gray := false) -> void:
	var way := from.direction_to(to)
	var length := from.distance_to(to)
	_game.effects.line(from, way, length, Color("ffe6b0") if not gray else Color.WHITE, gray)
	_game.effects.fly("ana_bolt", from + way * minf(TAIL * size, length * 0.5), way, maxf(length - (TAIL + 40.0) * size, 8.0), minf(0.05 + length / 5000.0, 0.12), Color(0.7, 0.7, 0.7) if gray else COPY_TINT if _is_copy else Color.WHITE, size)


## 관통샷이 나가는 순간. held는 겨눈 시간
func draw_shot(fighter: Fighter, direction: Vector2, length: float, targets: Array[Enemy], held: float) -> void:
	var gray := fighter != _player
	var from := muzzle(direction) if not gray else fighter.position + CHEST
	var end := fighter.position + CHEST + direction * length if targets.size() < 2 else targets[-1].position + CHEST
	var full := held / Balance.ANA_DRAW_MAX
	fly_arrow(from, end, 0.8 + 0.3 * full, gray)
	if gray or not _is_worn():
		_game.effects.play("ana_loose", from, direction.angle(), 0.7 + 0.45 * full, gray)
	for i in targets.size():
		_game.effects.play("ana_hit", targets[i].position + CHEST, direction.angle(), (0.75 + 0.25 * full) * (1.0 if i == 0 else 0.8), gray)
	if gray:
		return
	_game.shake(1.5 + full)
	if not targets.is_empty():
		_game.shake(3.0 + 3.0 * full)
		_game.hitstop(Balance.ANA_STOP_SHOT * (0.6 + 0.4 * full))


## 기본 공격이 닿는 순간까지의 시간. 술병이나 발이 닿을 때 다친다.
func lag(move: String) -> float:
	return Balance.ANA_BASIC_LAG if move in ["ana_bash", "ana_kick"] else 0.0


## 술병이나 발이 닿았다. [ 전장 사령관 ]은 술병 대신 권총으로 후려치므로 유리 조각 대신 불똥이 튄다(스킨의 fx).
func land_basic(move: String, targets: Array[Enemy], direction: Vector2) -> void:
	if targets.is_empty():
		return
	for enemy in targets.slice(0, 3):
		_game.effects.play("ana_hit", enemy.position + CHEST, direction.angle(), 0.7)
		if move == "ana_bash":
			_game.effects.play(_player.hero.fx("ana_glass"), enemy.position + Vector2(0, -enemy.height() * 0.7))
	_game.shake(4.0)
	_game.hitstop(Balance.ANA_STOP_BASIC)


# --- 원호 사격술 ---

func _has_allies() -> bool:
	return not _game.summons.is_empty() or _game.coop != null and _game.coop.standing().any(func(mate: RemotePlayer): return not Party.now.are_foes(Party.now.me(), mate.id))


func on_hit(enemy: Enemy) -> void:
	_player.anastasia.on_hit(enemy, _has_allies())
	tell_hit(enemy)


## 내 공격이나 내 아군의 공격이 맞은 것을, 원호 사격술을 연 같은 팀에게 알린다.
func tell_hit(enemy: Enemy) -> void:
	if _game.coop == null or _news_wait > 0.0 or enemy.is_thing:
		return
	_news_wait = 0.25
	_game.coop.news.tell_hit(enemy)


func _cover(enemy: Enemy, ratio: float) -> void:
	if enemy not in _game.enemies:
		return
	var from := _player.position + Vector2(0, BOW.y if _is_worn() else CHEST.y)
	if not _player.anastasia.is_aiming():
		_player.hero.assist("ana_cover")
	fly_arrow(from, enemy.position + CHEST, 0.7)
	_game.effects.play("ana_hit", enemy.position + CHEST, from.angle_to_point(enemy.position + CHEST), 0.55)
	_game.shake(1.5)
	_strike_extra(enemy, (_stats.roll_damage("str+agi", 1, 0.25) + 1.0) * ratio)


func _on_reversed() -> void:
	_game.effects.wave(_middle(), 90.0, GOLD)
	_game.shake(7.0)
	_game.flash(GOLD, 0.4, 0.35)


# --- 스킬 ---

## 집중
func _cast_ana_focus() -> void:
	if not _is_copy:
		_player.anastasia.set_focus()
	_play("ana_focus", _player.position + Vector2(0, -20))


## 일대일 결투: 활이 닿는 순간마다 다친다.
func _cast_ana_duel() -> void:
	var radius := _range() * Balance.ANA_DUEL_ARC.x
	for i in Balance.ANA_DUEL.size():
		if not await _wait(Balance.ANA_DUEL_TIMES[i]):
			return
		var way := _player.facing
		var from := _middle()
		if not _is_worn():
			_play("ana_duel", from, way.angle(), radius / DUEL_DRAWN * (1.0 + 0.15 * i), false, (way.x < 0.0) != (i == 1))
		var targets := _game.targets_in(func(at: Vector2):
			var gap := at - from
			return gap.length() <= Enemy.RADIUS or gap.length() <= radius + Enemy.RADIUS and absf(way.angle_to(gap)) <= deg_to_rad(Balance.ANA_DUEL_ARC.y))
		for enemy in targets:
			_play("ana_cut_hit", enemy.position + CHEST, way.angle(), 0.75 + 0.2 * i, false, i == 1)
			_hit("ana_duel", enemy, _stats.roll_damage("str+agi", 1, 0.5) * Balance.ANA_DUEL[i], way * (90.0 + 170.0 * i))
			if is_instance_valid(enemy) and enemy in _game.enemies:
				enemy.ills.ana_frail = _time(Balance.ANA_FRAIL_TIME)
		if not targets.is_empty():
			_game.shake(3.5 + 2.0 * i)
			_game.hitstop(Balance.ANA_STOP_DUEL[i])


## 심장 노리기: 쌓인 예열만큼 세게 꿰뚫는다.
func _cast_ana_heart() -> void:
	var heat := Balance.ANA_HEAT_FREE if _is_copy else _player.anastasia.take_heat()
	var data: Array = Balance.ANA_HEART[heat]
	var way := _player.facing
	var length := _heart_length()
	var from := _middle()
	var targets := _game._first_hit(_game.targets_in(func(at: Vector2): return at.distance_to(from) <= Enemy.RADIUS or _game.in_line(at - from, way, length, Balance.ANA_HEART_HALF)), from, data[1])
	_game.aimed = targets.size()
	var size := 0.9 + 0.12 * heat
	var start := muzzle(way)
	fly_arrow(start, from + way * length + CHEST * 0.5 if targets.size() < data[1] else targets[-1].position + CHEST, size)
	if not _is_worn():
		_play("ana_loose", start, way.angle(), size * 1.2)
	_game.shake(3.0 + heat * 0.6)
	for i in targets.size():
		var enemy := targets[i]
		_play("ana_heart_hit", enemy.position + CHEST, way.angle(), (0.6 + 0.1 * heat) * (1.0 if i == 0 else 0.7))
		_hit("ana_heart", enemy, _stats.roll_damage("str+agi", 1, 0.5) * data[0] * (1.0 if i == 0 else Balance.ANA_HEART_NEXT), way * 320.0)
	if not targets.is_empty():
		_game.shake(4.0 + heat)
		_game.hitstop(Balance.ANA_STOP_HEART * heat / 5.0 + 0.04)


## 이담연이 베낀 관통샷. 겨누지 않고 곧바로 나간다.
func _cast_ana_pierce() -> void:
	var data: Dictionary = Techs.STRIKES[Anastasia.SHOT]
	var way := _player.facing
	var length: float = _range() * data.reach * Balance.THRUST_REACH
	var from := _middle()
	var targets := _game._first_hit(_game.targets_in(func(at: Vector2): return at.distance_to(from) <= Enemy.RADIUS or _game.in_line(at - from, way, length)), from, data.targets)
	_game.aimed = targets.size()
	fly_arrow(from, from + way * length if targets.size() < data.targets else targets[-1].position + CHEST, 0.9)
	_play("ana_loose", from, way.angle(), 0.8)
	for i in targets.size():
		var enemy := targets[i]
		_play("ana_hit", enemy.position + CHEST, way.angle(), 0.8)
		_hit("ana_pierce", enemy, _stats.roll_damage("str+agi", 1, 0.5) * data.mult * (1.0 + data.first if i == 0 else 1.0), way * data.push)
	if not targets.is_empty():
		_game.shake(3.0)

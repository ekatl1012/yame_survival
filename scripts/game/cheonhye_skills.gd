class_name CheonhyeSkills
extends SkillCaster
## 이천혜의 스킬: 칼의 노래, 유령 함대, 순살, 삼검식, 파천검도, 파천살-삼연.
## 바닥의 바다와 유령 함대, 폭풍을 필드에 놓고, 다인전에서는 서로에게 보여 준다.

const SONG_DRAWN := 100.0 ## 그림 속 길이나 반지름
const SUNSAL_DRAWN := 240.0
const THREE_DRAWN := 78.0
const PACHEON_DRAWN := 120.0
const SKY_DRAWN := 120.0
const SPLASH := Vector2(0, -20) ## 바닥에서 터지는 그림의 가운데까지
const BOOM := Vector2(0, -20) ## 포탄이 터지는 그림의 가운데까지
const FORMATION := Vector2(92, 50) ## 배와 배의 간격
const TICK := 0.1 ## 바다 위의 적을 살피고, 다인전에서 새로 생긴 것을 알리는 간격(초)

var sea := SeaFloor.new() ## 내가 만든 바다
var fleet := GhostFleet.new()

var _shots: Array[Dictionary] = [] ## 아직 쏘지 않은 배와 날아가는 포탄 {ship, target} 또는 {at, left}
var _again: Array[Dictionary] = [] ## 순살: 다시 터질 때를 기다리는 것 {enemy, left, damage}
var _storms: Array[Dictionary] = [] ## {at, left, wait}
var _last_step := Vector2.INF
var _news := [] ## 다른 사람에게 아직 알리지 않은 것
var _sea_wait := 0.0
var _news_wait := 0.0
var _guests := {} ## 다른 사람의 번호 -> [SeaFloor, GhostFleet]


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	_player.cheonhye.noted.connect(func(text): game.note(text, Cheonhye.LIGHT))
	add_child(sea)
	add_child(fleet)


## 이담연이 베낀 스킬도 바다와 함대는 한곳에 모은다.
func _home() -> CheonhyeSkills:
	return _game.cheonhye_skills


# --- 스킬 ---

## 칼의 노래: 검이 세 번 울려 물결이 퍼지고, 여운이 SPACE 스킬에 남는다.
func _cast_chh_song() -> void:
	if not _is_copy:
		_player.cheonhye.song_left = Balance.CHH_SONG_TIME
	for i in Balance.CHH_SONG_COUNT:
		if i > 0 and not await _wait(Balance.CHH_SONG_GAP):
			return
		var radius := _range() * Balance.CHH_SONG_RADIUS
		_game.effects.play_behind("chh_song", _player.position, radius / SONG_DRAWN, false, COPY_TINT if _is_copy else Color.WHITE)
		for enemy in _in_circle(_middle(), radius):
			_hit("chh_song", enemy, _stats.roll_damage("str") * Balance.CHH_SONG_POWER, _player.position.direction_to(enemy.position) * 60.0)


## 유령 함대: 앞에 열두 척이 떠올라 한 발씩 쏜다. 대군지휘를 열면 저마다 적을 찾아 움직인다.
func _cast_chh_fleet() -> void:
	var way := _player.facing
	var is_left := way.x < 0.0
	var side := -1.0 if is_left else 1.0
	var middle := _player.position + way * Vector2(24, 90) + Vector2(0, -GhostFleet.MUZZLE.y) # 포구의 높이가 내 앞에 오게 한다.
	var prey: Array[Enemy] = []
	if not _is_copy and _player.passive("chh_command") > 0.0:
		prey = _seen()
		prey.sort_custom(func(a, b): return a.position.distance_squared_to(_player.position) < b.position.distance_squared_to(_player.position))
	var home := _home()
	for i in Balance.CHH_FLEET_SHIPS:
		var row := i / 3
		var from := middle + Vector2((i % 3 * FORMATION.x + 24.0 * (row % 2)) * side, (row - 1.5) * FORMATION.y)
		var target: Enemy = prey[i % prey.size()] if not prey.is_empty() else null
		var to := from
		var faces_left := is_left
		if target:
			faces_left = target.position.x < from.x
			to = target.position - Vector2((96.0 + i % 3 * 14.0) * (-1.0 if faces_left else 1.0), -14.0 + (i / prey.size() % 3 - 1) * 16.0)
		var wait := 0.62 + i * 0.05
		home.fleet.launch(from, to, faces_left, wait)
		var ship: Array = home.fleet.ships[-1]
		home._shots.append({"ship": ship, "way": way, "target": target, "caster": self, "left": wait})
		home._tell(["ship", from, to, faces_left, wait])


## 배가 쏜다. 앞의 줄에서 처음 만난 적이나 겨눈 적에게 포탄이 날아간다.
func _fire(shot: Dictionary) -> void:
	var from := GhostFleet.muzzle(shot.ship)
	var way: Vector2 = shot.way
	var to := from + way * Balance.CHH_FLEET_LENGTH
	if is_instance_valid(shot.target) and shot.target in _game.enemies:
		to = shot.target.position + Vector2(0, -6)
	else:
		var start := from - way * 60.0 # 뱃전 옆에 붙은 적도 놓치지 않는다.
		var reach := Balance.CHH_FLEET_LENGTH + 60.0
		var half := lerpf(Balance.CHH_FLEET_HALF, FORMATION.x / 2.0, absf(way.y)) # 위아래로 쏠 때는 배의 가로 간격만큼 넓다.
		var nearest := reach
		for enemy in _game.targets_in(func(at: Vector2): return _game.in_line(at - start, way, reach, half)):
			var far := (enemy.position - start).dot(way)
			if far < nearest:
				nearest = far
				to = enemy.position + Vector2(0, -6)
	var time := fleet.shoot(from, to)
	_tell(["ball", from, to])
	_shots.append({"at": to, "left": time, "caster": shot.caster})


func _burst(at: Vector2) -> void:
	_play("chh_boom", at + BOOM)
	var power := Balance.CHH_FLEET_POWER * (1.0 if _is_copy else 1.0 + _player.passive("chh_city"))
	for enemy in _in_circle(at, Balance.CHH_FLEET_RADIUS):
		_hit("chh_fleet", enemy, _stats.roll_damage("str") * power, at.direction_to(enemy.position) * 30.0)


## 순살: 곧게 베고 지나간다. 맞은 적은 잠시 뒤 같은 피해를 다시 받는다.
func _cast_chh_sunsal() -> void:
	var from := _middle()
	var way := _player.facing
	var length := _range() * Balance.CHH_SUNSAL_REACH
	_play("chh_sunsal", from + way * length / 2.0, way.angle(), length / SUNSAL_DRAWN, false, way.x < 0.0)
	_player.dash(way * length * 0.8, 0.12)
	_game.shake(2.5)
	for enemy in _game.targets_in(func(at: Vector2): return _game.in_line(at - from, way, length, Balance.CHH_SUNSAL_HALF)):
		var before := enemy.hp
		_hit("chh_sunsal", enemy, _stats.roll_damage("str") * Balance.CHH_SUNSAL_POWER, way * 40.0)
		var dealt := enemy.lost(before)
		if dealt > 0.0 and enemy in _game.enemies:
			_home()._again.append({"enemy": enemy, "left": Balance.CHH_SUNSAL_LATE, "damage": dealt})


## 삼검식: 나아가며 크게 세 번 벤다. 뒤로 갈수록 넓다.
func _cast_chh_samgeom() -> void:
	for i in 3:
		if i > 0 and not await _wait(Balance.CHH_THREE_GAP):
			return
		_slash("chh_samgeom", i)


## 나아가며 한 번 크게 벤다. 벤 자리의 가운데를 돌려준다.
func _slash(skill: String, turn: int) -> Vector2:
	var way := _player.facing
	var from := _middle()
	var radius := _range() * Balance.CHH_THREE_REACH * (1.0 + turn * 0.12)
	_player.dash(way * Balance.CHH_THREE_STEP, 0.1)
	_play("chh_three", from, way.angle(), radius / THREE_DRAWN, false, turn % 2 == 1)
	_game.shake(2.0 + turn)
	for enemy in _game.targets_in(func(at: Vector2): return at.distance_to(from) <= radius + Enemy.RADIUS and (at.distance_to(from) <= 14.0 or absf(way.angle_to(at - from)) <= deg_to_rad(Balance.CHH_THREE_ANGLE))):
		_hit(skill, enemy, _stats.roll_damage("str") * Balance.CHH_THREE_POWER, way * 70.0)
	return _player.position + way * radius * 0.7


## 파천검도: 크게 내려치고, 둘레가 바다가 된다.
func _cast_chh_pacheon() -> void:
	var way := _player.facing
	var length := _range() * Balance.CHH_PACHEON_REACH
	_play("chh_pacheon", _middle() + way * length / 2.0, way.angle(), length / PACHEON_DRAWN, false, way.x < 0.0)
	_game.shake(5.0)
	_home()._flood(_player.position, Balance.CHH_PACHEON_SEA.x, _time(Balance.CHH_PACHEON_SEA.y))
	for enemy in _in_front(length, Balance.CHH_PACHEON_HALF):
		_hit("chh_pacheon", enemy, _stats.roll_damage("str", 2) * Balance.CHH_PACHEON_POWER, way * 120.0)


## 파천살-삼연: 두 번 베어 폭풍을 남기고, 날아올랐다 내려치며 시야 안의 모두를 벤다.
func _cast_chh_samyeon() -> void:
	for i in 2:
		if i > 0 and not await _wait(Balance.CHH_THREE_GAP * 1.4):
			return
		_home()._raise_storm(_slash("chh_samyeon", i), self)
	if not await _wait(Balance.CHH_THREE_GAP * 1.2):
		return
	_player.cheonhye.aloft_left = Balance.CHH_SKY_WAIT + 0.15
	_leap()
	if not await _wait(Balance.CHH_SKY_WAIT):
		return
	_play("chh_sky", _player.position + SPLASH, 0.0, 1.0)
	_game.shake(9.0)
	_game.flash(Cheonhye.LIGHT, 0.3, 0.3)
	_home()._flood(_player.position, Balance.CHH_SKY_SEA.x, _time(Balance.CHH_SKY_SEA.y))
	for enemy in _game.targets_in(func(at: Vector2): return at.distance_to(_player.position) <= _player.sight() + Enemy.RADIUS):
		_hit("chh_samyeon", enemy, _stats.roll_damage("str", 2) * Balance.CHH_SKY_POWER, _player.position.direction_to(enemy.position) * 140.0)


## 이천혜의 스킨은 동작 그림에서 뛰어오르고, 다른 모습은 몸을 들어 올린다.
func _leap() -> void:
	var hero := _player.hero
	if Skins.base(hero.costume) == Cheonhye.ID and not _is_copy:
		return
	rise(hero)
	if _game.coop:
		Party.now.tell("chh_leap")


static func rise(hero: HeroSprite) -> void:
	var tween := hero.create_tween()
	tween.tween_property(hero, "position:y", -74.0, Balance.CHH_SKY_WAIT * 0.55).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(hero, "position:y", 0.0, Balance.CHH_SKY_WAIT * 0.3).set_delay(Balance.CHH_SKY_WAIT * 0.15).set_ease(Tween.EASE_IN)


# --- 폭풍과 바다 ---

func _raise_storm(at: Vector2, caster: CheonhyeSkills) -> void:
	var time := caster._time(Balance.CHH_STORM_TIME) + (0.0 if caster._is_copy else _player.inventory.effect("chh_storm"))
	fleet.raise_storm(at, time)
	_tell(["storm", at, time])
	_storms.append({"at": at, "left": time, "wait": Balance.CHH_STORM_TICK, "caster": caster})


func _flood(at: Vector2, radius: float, time: float) -> void:
	sea.add(at, radius, time)
	_tell(["sea", at.round(), radius, time])


## 바다로 치는 자리인지: 이천혜가 만든 바다, 테라기담 1 테마, 세이렌::유키노의 보스방
func is_sea(at: Vector2) -> bool:
	return _game.is_sea_place() or sea.covers(at) or _guests.values().any(func(kept): return kept[0].covers(at)) or _is_boss_sea(at)


func _is_boss_sea(at: Vector2) -> bool:
	for person in _game.bosses():
		if person is BossCheonhye and person.sea.covers(at):
			return true
	return false


func _process(delta: float) -> void:
	super(delta)
	if _is_copy:
		return
	var state := _player.cheonhye
	state.is_fighting = _game._wave_running and not _player.dead
	sea.step(delta)
	fleet.step(delta)
	if not _player.dead:
		_step_shots(delta)
		_step_again(delta)
		_step_storms(delta)
	state.is_sunk = _is_boss_sea(_player.position)
	state.is_at_sea = _needs_sea() and is_sea(_player.position)
	if state.is_fighting and _player.techs.passive("chh_monarch") > 0.0:
		_step_monarch(delta)
	else:
		_last_step = Vector2.INF
	if _game.coop:
		_share(delta)


## 바다 위인지를 쓰는 별이나 아이템이 있을 때만 셈한다.
func _needs_sea() -> bool:
	return _player.techs.passive("chh_admiral") > 0.0 or _player.techs.passive("chh_monarch") > 0.0 or _player.inventory.effect("chh_hood") > 0.0


## 대해의 군주: 걸은 자리가 바다가 되고, 그 위의 적이 느려지고 더 아프게 맞는다.
func _step_monarch(delta: float) -> void:
	if _last_step == Vector2.INF:
		_last_step = _player.position
	elif _last_step.distance_to(_player.position) >= Balance.CHH_SEA_STEP:
		_last_step = _player.position
		_flood(_last_step, Balance.CHH_SEA_RADIUS, Balance.CHH_SEA_TIME)
	_sea_wait -= delta
	if _sea_wait > 0.0 or _player.passive("chh_monarch") <= 0.0:
		return
	_sea_wait = TICK
	var is_all := _game.is_sea_place()
	for enemy in _game.enemies:
		if not enemy.is_thing and (is_all or sea.covers(enemy.position)):
			enemy.ills.sea = 0.2


func _step_shots(delta: float) -> void:
	for shot in _shots.duplicate():
		shot.left -= delta
		if shot.left > 0.0:
			continue
		_shots.erase(shot)
		if shot.has("ship"):
			_fire(shot)
		else:
			(shot.caster as CheonhyeSkills)._burst(shot.at)


func _step_again(delta: float) -> void:
	for one in _again.duplicate():
		one.left -= delta
		if one.left > 0.0:
			continue
		_again.erase(one)
		if is_instance_valid(one.enemy) and one.enemy in _game.enemies:
			_play("chh_again", one.enemy.position + Vector2(0, -12))
			var source := _game.tally.source
			_game.tally.source = Tally.title_of("chh_sunsal")
			_game.extra_hit(one.enemy, one.damage, Cheonhye.LIGHT)
			_game.tally.source = source


func _step_storms(delta: float) -> void:
	for storm in _storms.duplicate():
		storm.left -= delta
		storm.wait -= delta
		if storm.wait <= 0.0:
			storm.wait += Balance.CHH_STORM_TICK
			var caster: CheonhyeSkills = storm.caster
			for enemy in caster._in_circle(storm.at, Balance.CHH_STORM_RADIUS):
				caster._hit("chh_samyeon", enemy, caster._stats.roll_damage("str") * Balance.CHH_STORM_POWER, Vector2.ZERO)
		if storm.left <= 0.0:
			_storms.erase(storm)


# --- 다인전: 서로의 바다와 함대를 그린다 ---

func _tell(news: Array) -> void:
	if _game.coop:
		_news.append(news)


func _share(delta: float) -> void:
	for kept: Array in _guests.values():
		kept[0].step(delta)
		kept[1].step(delta)
	_news_wait -= delta
	if _news_wait <= 0.0 and not _news.is_empty():
		_news_wait = TICK
		Party.now.tell("chh_news", [_news])
		_news = []


## 다른 사람이 펼친 바다와 함대, 폭풍
func on_told(from: int, args: Array) -> void:
	if from == Party.now.me():
		return
	if not _guests.has(from):
		_guests[from] = [SeaFloor.new(), GhostFleet.new()]
		add_child(_guests[from][0])
		add_child(_guests[from][1])
	var kept: Array = _guests[from]
	for news: Array in args[0]:
		match news[0]:
			"sea": kept[0].add(news[1], news[2], news[3])
			"ship": kept[1].launch(news[1], news[2], news[3], news[4])
			"ball": kept[1].shoot(news[1], news[2])
			"storm": kept[1].raise_storm(news[1], news[2])

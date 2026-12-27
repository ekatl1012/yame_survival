class_name ValentinaSkills
extends SkillCaster
## 발렌치나의 Q/E/R 스킬과 사냥 표식. 피해 주사위는 벨 때마다 나누어 굴리고, 정해진 피해는 마지막 베기에 붙는다.

const GOLD := Color("f2c84c")
const BLOOD := Color("e0483c")
## 그림 속 길이와 반지름(px)
const CONIGLIO_DRAWN := 200.0
const CERVO_DRAWN := 74.0
const ELEFANTE_DRAWN := 82.0
const DISPOSAL_DRAWN := 420.0
const CROSS_TILT := 0.05 ## 처분의 선이 지나갈 때마다 엇갈리는 각도(라디안)

var _prey: Enemy ## 사냥 표식이 붙은 적
var _has_prey := false
var _hunt_wait := 0.0


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if is_copy:
		return
	_player.valentina.noted.connect(func(text): game.note(text, GOLD))
	_player.valentina.foresaw.connect(_on_foresaw)


func _on_foresaw() -> void:
	_play("foresight_block", _middle(), 0.0, 1.0)
	_game.note("예지안 %d" % _player.valentina.foresight, GOLD)


# --- 스킬 ---

## 세치오나투라 디 코닐리오: 스쳐 지나가며 직선을 두 번 벤다.
func _cast_coniglio() -> void:
	var from := _middle()
	var way := _player.facing
	var length := _range() * Balance.CONIGLIO_REACH
	_ride(way * length * Balance.CONIGLIO_RIDE, Balance.CONIGLIO_TIME)
	_play("val_coniglio", from + way * length / 2.0, way.angle(), length / CONIGLIO_DRAWN, false, way.x < 0.0)
	_game.shake(2.5)
	for i in 2:
		if i > 0 and not await _wait(Balance.VALENTINA_GAP):
			return
		for enemy in _on_line(from, way, length, Balance.CONIGLIO_HALF):
			_hit("coniglio", enemy, _stats.roll_damage("str+pro") + (20.0 if i == 1 else 0.0), way * 60.0)


## 세치오나투라 디 체르보: 제자리에서 몸을 돌리며 둘레를 세 번 벤다.
func _cast_cervo() -> void:
	var way := _player.facing
	var radius := _range() * Balance.CERVO_REACH
	_play("val_cervo", _middle(), way.angle(), radius / CERVO_DRAWN, false, way.x < 0.0)
	for i in 3:
		if i > 0 and not await _wait(Balance.VALENTINA_GAP):
			return
		_game.shake(1.5 + i)
		for enemy in _in_circle(_middle(), radius):
			_hit("cervo", enemy, _stats.roll_damage("pro") if i < 2 else _stats.roll_damage("str") + 30.0, _middle().direction_to(enemy.position) * (30.0 if i < 2 else 140.0))


## 세치오나투라 디 엘레판테: 앞으로 나아가며 네 번 벤다. 마지막 베기가 아래로 터진다.
func _cast_elefante() -> void:
	var way := _player.facing
	var radius := _range() * Balance.ELEFANTE_REACH
	var stride := way * _range() * Balance.ELEFANTE_STEP
	_play("val_elefante", _middle() + stride, way.angle(), radius / ELEFANTE_DRAWN, false, way.x < 0.0)
	for i in 4:
		if i > 0 and not await _wait(Balance.VALENTINA_GAP):
			return
		var is_last := i == 3
		_ride(stride, Balance.ELEFANTE_TIME)
		if is_last:
			_play("val_elefante_end", _middle() + stride, PI if way.x < 0.0 else 0.0, radius / ELEFANTE_DRAWN, false, way.x < 0.0) # 늘 아래로 터진다.
			_game.shake(6.0)
		else:
			_game.shake(2.0)
		for enemy in _in_circle(_middle() + stride / 2.0, radius):
			var dice := float(_stats.roll_damage("pro" if i % 2 == 1 else "str"))
			if is_last:
				dice += _stats.roll_damage("str") + 80.0
			_hit("elefante", enemy, dice, way * (180.0 if is_last else 40.0))


## 처분: 긴 직선을 다섯 번 오가며 벤다. 멈춰 서면 베인 자리에서 붉은 십자가 뒤늦게 터진다.
func _cast_disposal() -> void:
	var from := _player.position
	var chest := _middle()
	var way := _player.facing
	var length := _range() * Balance.DISPOSAL_REACH
	var ride := _game.clear_way(from, way * length * Balance.DISPOSAL_RIDE)
	var is_blocked := ride.length() < length * Balance.DISPOSAL_RIDE - 0.1 # 구조물에 막히면 베는 줄은 그대로 두고 몸만 미끄러진다.
	var struck := {} # 적 -> 마지막으로 베인 자리
	_game.flash(Color("2a0a08"), 0.45, 0.5)
	for i in 5:
		if i > 0 and not await _wait(Balance.DISPOSAL_GAP):
			return
		var is_back := i % 2 == 1
		if is_blocked:
			_ride(from - _player.position if is_back else way * length * Balance.DISPOSAL_RIDE, Balance.DISPOSAL_GAP)
		else:
			_player.position = from + ride if is_back else from # 앞의 돌진이 조금 지나쳤더라도 선 위에서 돌아선다.
			_ride(-ride if is_back else ride, Balance.DISPOSAL_GAP)
		_play("val_disposal", chest + way * length / 2.0, way.angle() + (i - 2) * CROSS_TILT, length / DISPOSAL_DRAWN, false, is_back)
		_game.shake(2.0 + i)
		for enemy in _on_line(chest, way, length, Balance.DISPOSAL_HALF):
			struck[enemy] = enemy.position
			_hit("disposal", enemy, _stats.roll_damage("str+pro") * Balance.DISPOSAL_MULT + (Balance.DISPOSAL_FLAT if i == 4 else 0.0), Vector2.ZERO)
	if not await _wait(Balance.DISPOSAL_GAP):
		return
	if not is_blocked:
		_player.position = from + ride
	if not await _wait(Balance.DISPOSAL_CROSS):
		return
	for enemy: Variant in struck:
		var at: Vector2 = enemy.position if is_instance_valid(enemy) else struck[enemy]
		_play("val_cross", at + Vector2(0, -9))
	if not struck.is_empty():
		_game.shake(5.0)


## 달려 나간다. 그동안에는 다치지 않는다.
func _ride(way: Vector2, time: float) -> void:
	_player.office.untouchable = maxf(_player.office.untouchable, time + 0.1)
	_player.dash(way, time)


## 처음 벤 자리에 그대로 남는 직선. 달려 나간 뒤의 베기도 같은 곳을 벤다.
func _on_line(from: Vector2, way: Vector2, length: float, half_width: float) -> Array[Enemy]:
	return _game.targets_in(func(at: Vector2): return at.distance_to(from) <= Enemy.RADIUS or _game.in_line(at - from, way, length, half_width))


# --- 사냥 표식 ---

## 표식이 붙은 적을 발렌치나의 스킬로 쓰러뜨리면 그 자리의 5x5칸이 터진다.
func burst(at: Vector2) -> void:
	_game.effects.play("hunt_blast", Board.center(Board.cell_of(at, Board.SKILL_CELL), Board.SKILL_CELL))
	_game.shake(5.0)
	for enemy in _game.targets_in(func(point: Vector2): return Board.in_block(at, point, Balance.HUNT_CELLS), false):
		_game.extra_hit(enemy, _stats.roll_damage("str+pro") * _player.power(), BLOOD)


func _process(delta: float) -> void:
	super(delta)
	if not _is_copy:
		_hunt(delta)


## 표식은 한 번에 하나. 붙은 적이 사라지면 잠시 뒤 다른 적에게 옮긴다.
func _hunt(delta: float) -> void:
	var is_alive := _has_prey and is_instance_valid(_prey) and _prey in _game.enemies
	if not _player.valentina.is_hunting:
		if is_alive:
			_prey.ills.hunted = 0
		_has_prey = false
		_hunt_wait = 0.0
		return
	if is_alive:
		return
	if _has_prey:
		_has_prey = false
		_hunt_wait = Balance.HUNT_WAIT
	_hunt_wait = maxf(_hunt_wait - delta, 0.0)
	var foes := _game.enemies.filter(func(enemy): return not enemy.is_thing and not enemy.gone)
	if _hunt_wait > 0.0 or foes.is_empty():
		return
	_prey = foes.pick_random()
	_prey.ills.hunted = 1
	_has_prey = true

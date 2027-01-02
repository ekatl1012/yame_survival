class_name YoruSkills
extends SkillCaster
## 시오미 요루의 스킬: 삼연[三連], 무형참[無形斬], 절명[絶命], 공간참-연[空間斬-緣].

const CHEST := Vector2(0, -12)
const BLADE := Vector2(0, -24) ## 요루 스킨이 칼을 휘두르는 높이
const RAY := Vector2(0, -32)
const LIFT := Vector2(0, -30) ## yo_blink의 발에서 그림 가운데까지
const NIGHT := Color8(14, 18, 48)
## 그림에 그려진 크기
const THREE_DRAWN: Array[float] = [79.0, 77.0, 99.0]
const VOID_DRAWN := 82.0
const END_DRAWN := 316.0

var _hop := Vector2.ZERO ## 공간참-연의 빛이 지금 있는 자리


func _init(game: Game, is_copy := false) -> void:
	super(game, is_copy)
	if not is_copy:
		_player.yoru.noted.connect(func(text): game.note(text, Yoru.LIGHT))


## 지금 스킬을 쓸 수 없는 까닭
func cast_block(skill: String) -> String:
	if skill == Yoru.RIFT and not _seen().any(Yoru.is_deep):
		return "잔상이 %d 이상인 적이 없습니다" % Balance.YO_RIFT_NEED
	return ""


func _is_yoru() -> bool:
	return not _is_copy and Crews.person(_player.hero.costume) == Yoru.ID


## 휘두른 빛이 나올 자리. 요루 스킨은 키가 커서 칼을 든 높이로 올려 그린다. 판정은 그대로다.
func _blade() -> Vector2:
	return _player.position + BLADE if _is_yoru() else _middle()


## 지나간 자리에 남는 몸. 시오미 요루의 모습일 때만 나온다.
func _leave(pose: int, at: Vector2, is_left: bool) -> void:
	if not _is_yoru():
		return
	var sheet := "yo_blink" + ("" if pose == 0 else str(pose + 1)) + ("_araya" if _player.hero.costume == "yoru_araya" else "")
	_play(sheet, at + LIFT, PI if is_left else 0.0, 1.0, false, is_left) # 반 바퀴 돌리고 위아래를 뒤집으면 좌우만 바뀐다.


## 삼연[三連]: 앞을 넓게 세 번 잇달아 벤다.
func _cast_yo_three() -> void:
	for i in 3:
		if i > 0 and not await _wait(Balance.HIT_GAP):
			return
		var way := _player.facing
		var from := _middle()
		var reach := _range() * Balance.YO_THREE_REACH
		var half := deg_to_rad(Balance.YO_THREE_ANGLE)
		_play(["yo_three", "yo_three2", "yo_three3"][i], _blade(), way.angle(), reach / THREE_DRAWN[i], false, way.x < 0.0)
		_game.shake(2.0 + i)
		var targets := _game.targets_in(func(at: Vector2): return at.distance_to(from) <= Enemy.RADIUS * 2.0 or at.distance_to(from) <= reach + Enemy.RADIUS and absf(way.angle_to(at - from)) <= half)
		_game.aimed = targets.size()
		for enemy in targets:
			_play("yo_hit", enemy.position + CHEST)
			_hit("yo_three", enemy, _stats.roll_damage("mag") + Balance.YO_THREE_PLUS / 3.0, way * (160.0 if i == 2 else 40.0))


## 무형참[無形斬]: 둘레를 벤다. 맞은 적이 있으면 이어서 한 번 더 벤다.
func _cast_yo_void() -> void:
	for i in Balance.YO_VOID_MORE + 1:
		if i > 0 and not await _wait(Balance.YO_VOID_GAP):
			return
		var radius := _range() * Balance.YO_VOID_REACH
		_play("yo_void" + ("" if i == 0 else str(i + 1)), _blade(), PI if _player.facing.x < 0.0 else 0.0, radius / VOID_DRAWN, false, _player.facing.x < 0.0)
		_game.shake(2.0)
		var targets := _in_circle(_middle(), radius)
		_game.aimed = targets.size()
		var has_hit := false
		for enemy in targets:
			var before := enemy.hp
			_play("yo_hit", enemy.position + CHEST)
			if _hit("yo_void", enemy, _stats.roll_damage("mag"), _middle().direction_to(enemy.position) * 30.0) or enemy.lost(before) > 0.0:
				has_hit = true
		if not has_hit:
			return


## 절명[絶命]: 빛이 되어 직선을 지나간 뒤, 칼을 넣는 순간 그 길이 한꺼번에 베인다.
func _cast_yo_end() -> void:
	var way := _player.facing
	var from := _middle()
	var feet := _player.position
	var length := Balance.YO_END_LENGTH * _range() / Balance.ATTACK_RANGE
	var is_left := way.x < 0.0
	_game.flash(NIGHT, Balance.YO_END_WAIT + 0.5, 0.6)
	_game.effects.span("yo_ray", feet + RAY, feet + way * length + RAY)
	for i in 3:
		_leave(3, feet + way * length * (i + 1) / 3.0, is_left)
	if not await _wait(Balance.YO_END_WAIT):
		return
	_play("yo_sheath", _blade())
	_play("yo_end", from + CHEST + way * length / 2.0, way.angle(), length / END_DRAWN, false, is_left)
	for i in 4:
		var side: Vector2 = way.orthogonal() * [-14.0, 11.0, -5.0, 18.0][i]
		var lean: Vector2 = way.orthogonal() * [9.0, -8.0, 12.0, -6.0][i]
		_game.effects.span("yo_scar2" if i % 2 else "yo_scar", from + CHEST + side - lean, from + CHEST + way * length + side + lean)
	_game.shake(7.0)
	var targets := _game.targets_in(func(at: Vector2): return _game.in_line(at - from, way, length, Balance.YO_END_HALF))
	_game.aimed = targets.size()
	for enemy in targets:
		_play("yo_petal", enemy.position + CHEST)
		_hit("yo_end", enemy, _stats.roll_damage("mag") * Balance.YO_END_POWER + Balance.YO_END_PLUS, way * 90.0)


## 공간참-연[空間斬-緣]: 잔상이 많이 쌓인 적부터 차례로 지나간 뒤, 칼을 넣는 순간 모두 베인다.
func _cast_yo_rift() -> void:
	var targets := _seen().filter(Yoru.is_deep)
	targets.sort_custom(func(a, b): return a.ills.yo_trace > b.ills.yo_trace)
	if targets.is_empty():
		return
	_player.yoru.noted.emit("요루ㅡ공간참-연")
	var hops := mini(targets.size(), Balance.YO_RIFT_HOPS) # 빛이 오가는 적의 수. 피해는 모두에게 준다.
	_game.flash(NIGHT, hops * Balance.YO_RIFT_GAP + Balance.YO_RIFT_WAIT + 0.6, 0.75)
	_hop = _player.position
	for i in hops:
		if i > 0 and not await _wait(Balance.YO_RIFT_GAP):
			return
		var enemy: Variant = targets[i] # 그사이 사라졌을 수 있다.
		if is_instance_valid(enemy) and enemy in _game.enemies:
			_pass(enemy.position, i)
	_game.effects.span("yo_ray", _hop + RAY, _player.position + RAY)
	if not await _wait(Balance.YO_RIFT_WAIT):
		return
	_play("yo_sheath", _blade())
	_game.shake(9.0)
	_game.aimed = targets.size()
	for enemy: Variant in targets:
		if not is_instance_valid(enemy) or enemy not in _game.enemies:
			continue
		var spot: Vector2 = enemy.position + CHEST
		var turn := randf() * PI
		_play("yo_slash", spot, turn)
		_play("yo_slash2", spot, turn + randf_range(0.6, 1.4))
		_play("yo_rift", spot)
		_play("yo_petal", spot)
		_hit("yo_rift", enemy, _stats.roll_damage("mag") * Balance.YO_RIFT_POWER * (1.0 + minf(enemy.ills.yo_trace / 100.0, Balance.YO_RIFT_MORE)), Vector2.ZERO)
		enemy.ills.yo_trace = 0


## 적을 베고 지나쳐 멈춘 자리에 몸과 자국을 남긴다. 연출일 뿐 몸은 제자리에 있다.
func _pass(at: Vector2, turn: int) -> void:
	var way := _hop.direction_to(at) if at.distance_to(_hop) > 1.0 else _player.facing
	var to := at + way * Vector2(26, 14)
	_game.effects.span("yo_ray", _hop + RAY, to + RAY)
	_game.effects.span("yo_scar2" if turn % 2 else "yo_scar", _hop + RAY, to + RAY)
	_leave(turn % 5, to, way.x < 0.0)
	_hop = to
	_game.shake(1.5)

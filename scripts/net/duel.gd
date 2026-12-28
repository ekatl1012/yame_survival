class_name Duel
extends Node
## 경쟁전. 마지막 웨이브 전까지는 한곳에서 같은 몹을 나눠 잡고, 마지막 웨이브에는 정해진 싸움터에서 팀끼리 싸운다.
## 때린 사람은 Rival에게 준 피해를 "wound"로 보내기만 하고, 맞은 사람이 스스로 셈한다. 이긴 팀은 방장이 정한다.

enum { HUNT, READY, FIGHT, DONE }

const NEWS_TICK := 1.0 / 15.0

static var scale_wave := 0 ## 피해의 세기를 맞출 웨이브. 0이면 마지막 웨이브

var stage := HUNT
var is_cut := false ## 방장과 끊어져서 그때의 점수로 승패를 정했다.

var _coop: Coop
var _game: Game
var _rivals := {} ## 번호 -> Rival
var _ally_rivals := {} ## RemoteAlly -> RivalAlly
var _rise_wait := 0.0 ## 마지막 웨이브 전에 쓰러진 뒤 다시 일어날 때까지
var _count := 0.0 ## 싸움이 시작될 때까지
var _spot := Vector2.ZERO
var _news_wait := 0.0
var _fight_time := 0.0
var _owed := {} ## 번호 -> 아직 셈하지 않은, 맞은 피해. 맞은 뒤의 짧은 무적이 끝나면 들어온다.
var _paces := {} ## 번호 -> 그 사람이 느리게 만든 빠르기
var _stun_rest := 0.0
var _weight := 1.0 ## 싸움이 너무 짧거나 길지 않게 모두의 피해에 똑같이 곱하는 값. 방장이 정한다.
var _beat_wait := Balance.DUEL_BEAT
var _is_hurt := false ## 이번에 재는 동안 맞았는지
var _hurt_time := 0.0 ## 맞고 있던 시간
var _lost := 0.0 ## 상대에게 잃은 체력(최대 체력의 비율). _weight가 1일 때의 값으로 적는다.
var _bled := 0.0 ## 상대에게 실제로 잃은 체력(최대 체력의 비율)
var _tolls := {} ## 방장: 번호 -> 그 사람이 1초에 잃은 비율
var _verdict_wait := -1.0 ## 방장: 한 팀만 남은 뒤 결과를 정할 때까지


func _init(coop: Coop, game: Game) -> void:
	_coop = coop
	_game = game
	scale_wave = 0


func _ready() -> void:
	_coop.listen("arena", func(from: int, args: Array):
		if from == 1:
			_enter(args[0], args[1]))
	_coop.listen("back", func(from: int, args: Array):
		if _coop.others.has(from):
			_coop.others[from].rise()
			_coop.others[from].hp = args[0])
	_coop.listen("wound", _on_wound)
	_coop.listen("ally_wound", _on_ally_wound)
	_coop.listen("toll", func(from: int, args: Array):
		if _coop.is_host() and args[0] is float and is_finite(args[0]):
			_tolls[from] = maxf(args[0], 0.0))
	_coop.listen("weight", func(from: int, args: Array):
		if from == 1:
			_weight = args[0])
	_coop.listen("verdict", func(from: int, args: Array):
		if from == 1:
			_finish(args[0]))


## Coop이 매 프레임 부른다.
func step(delta: float) -> void:
	match stage:
		HUNT: _step_rise(delta)
		READY: _step_count(delta)
		FIGHT: _step_fight(delta)
	if _verdict_wait > 0.0:
		_verdict_wait -= delta
		if _verdict_wait <= 0.0:
			_judge()


## 서로 싸우는 웨이브
static func last() -> int:
	return maxi(int(Party.now.rules.get("waves", "10")), 1) if Waves.play != "tag" else 1


func is_last(number: int) -> bool:
	return number >= last()


static func scale() -> int:
	return scale_wave if scale_wave > 0 else last()


## 모두 들어왔다. 정할 것이 있으면 정한 뒤에 go를 부른다. 방장만 부른다.
func prepare(go: Callable) -> void:
	go.call()


## 웨이브가 시작됐다.
func start_wave(_number: int) -> void:
	pass


## 몹을 다 잡아도 끝나지 않는 웨이브인지
func holds(_number: int) -> bool:
	return false


## 쓰러져 있어도 다른 사람을 관전하지 않는지
func stays() -> bool:
	return false


## 보스를 잡았을 때 그 사람이 다시 일어나는지
func may_rise(_id: int) -> bool:
	return true


# --- 마지막 웨이브 전 ---

## 그 웨이브에 나오는 몹을 사람 수만큼 늘린다. 몹이 강해지지는 않는다.
func roster(list: Array[String]) -> Array[String]:
	var all: Array[String] = []
	if is_last(_game.wave):
		return all
	for i in Party.now.size():
		all.append_array(list)
	all.shuffle()
	return all


func fell() -> void:
	_rise_wait = Balance.DUEL_RISE


func _step_rise(delta: float) -> void:
	if not _game.player.dead:
		return
	_rise_wait -= delta
	if _rise_wait <= 0.0:
		_rise()


func _rise() -> void:
	_game.revive()
	Party.now.tell("back", [_game.player.hp])


# --- 마지막 웨이브 ---

## 싸움터를 연다. 자리는 방장이 정한다.
func open() -> void:
	stage = READY
	_count = INF
	_game.hold_wave()
	if _coop.is_host():
		var cell := Board.cell_of(_game.arena_center())
		var spots := _spots(Board.center(cell))
		Party.now.tell("arena", [cell, spots])
		_enter(cell, spots)


## 팀마다 둥글게 떨어져 서고, 같은 팀은 나란히 선다.
func _spots(center: Vector2) -> Dictionary:
	var members := Party.now.members
	var teams := {} ## 팀 -> 번호들
	for id: int in members:
		if not teams.has(members[id].team):
			teams[members[id].team] = []
		teams[members[id].team].append(id)
	var spots := {}
	var order := teams.keys()
	order.sort()
	var gap := _gap()
	for i in order.size():
		var way := Vector2.from_angle(PI + TAU * i / order.size())
		var mates: Array = teams[order[i]]
		for j in mates.size():
			spots[mates[j]] = center + way * gap + way.orthogonal() * (j - (mates.size() - 1) / 2.0) * 34.0
	return spots


func _arena_size() -> Vector2i:
	return Balance.DUEL_ARENA


## 싸움터의 가운데에서 처음 서는 자리까지
func _gap() -> float:
	return Balance.DUEL_GAP


## 시작을 세는 동안 보여 줄 글
func _call_text() -> String:
	return "%s 팀끼리 싸웁니다" % _name(_my_team())


func _enter(cell: Vector2i, spots: Dictionary) -> void:
	stage = READY
	_count = Balance.DUEL_COUNT
	if _game.player.dead:
		_rise()
	_game.enter_arena(Rect2i(cell - _arena_size() / 2, _arena_size()))
	_spot = spots.get(Party.now.me(), Board.center(cell))
	var player := _game.player
	player.position = _spot
	player.facing = Vector2.RIGHT if _spot.x < Board.center(cell).x else Vector2.LEFT
	for ally in _game.summons:
		ally.position = _spot + Techs.SUMMONS[ally.kind].offset
	_refill()


func _refill() -> void:
	var player := _game.player
	player.stagger_left = 0.0
	player.hp = player.stats.max_hp()
	player.mp = player.stats.max_mp()


func _step_count(delta: float) -> void:
	if _count == INF:
		return
	var before := ceili(_count)
	_count -= delta
	_game.player.position = _spot
	if _count > 0.0:
		if ceili(_count) != before or before == ceili(Balance.DUEL_COUNT) and _count + delta >= Balance.DUEL_COUNT:
			_game.show_banner(str(ceili(_count)), _call_text())
		return
	stage = FIGHT
	_start_fight()


## 다 세었다. 싸움을 시작한다.
func _start_fight() -> void:
	_refill()
	_game.player.heal_room = _game.player.stats.max_hp() * Balance.DUEL_HEAL_MAX
	_game.show_banner("시작!", "")
	for id: int in _coop.others:
		if Party.now.are_foes(Party.now.me(), id) and not _coop.others[id].dead:
			_add_rival(id)
	if _coop.is_host():
		check()


## 싸움이 길어져 회복이 막히고 피해가 커지는지
func _is_late() -> bool:
	return _fight_time >= Balance.DUEL_LIMIT


## 맞고 있는 사람이 1초에 잃을 체력의 목표(최대 체력의 비율)
func _loss() -> float:
	return Balance.DUEL_LOSS


func _add_rival(id: int) -> void:
	var rival := Rival.new(_coop.others[id])
	_rivals[id] = rival
	_game.enemies.append(rival)
	_game.add_actor(rival)


func rival_of(id: int) -> Rival:
	return _rivals.get(id)


func _drop_rival(id: int) -> void:
	var rival: Rival = _rivals.get(id)
	_rivals.erase(id)
	_owed.erase(id)
	_paces.erase(id)
	if is_instance_valid(rival):
		_game.enemies.erase(rival)
		rival.queue_free()


func _step_fight(delta: float) -> void:
	_fight_time += delta
	for id: int in _rivals.keys():
		if _coop.others[id].dead:
			_drop_rival(id)
		else:
			_rivals[id].step(delta)
	_step_allies(delta)
	_news_wait -= delta
	if _news_wait <= 0.0:
		_news_wait = maxf(_news_wait + NEWS_TICK, 0.0)
		for id: int in _rivals:
			var news: Array = _rivals[id].take_news()
			if not news.is_empty():
				Party.now.tell("wound", news, id)
		for ally: RemoteAlly in _ally_rivals:
			var blow: Array = _ally_rivals[ally].take_news()
			if not blow.is_empty():
				Party.now.tell("ally_wound", [ally.id, blow[0] + blow[1], blow[2]], ally.owner_id())
	_step_beat(delta)
	_keep_inside()
	_stun_rest = maxf(_stun_rest - delta, 0.0)
	var player := _game.player
	if player.dead:
		return
	if not _is_late(): # 회복으로 끝없이 버티지 못한다.
		var most := player.stats.max_hp()
		player.heal_room = minf(player.heal_room + most * Balance.DUEL_HEAL_RATE * delta, most * Balance.DUEL_HEAL_MAX)
	else:
		player.heal_room = 0.0
	player.rival_pace = 1.0 if player.passive("undefined") > 0.0 else _paces.values().reduce(func(least, pace): return minf(least, pace), 1.0)
	_settle()


## 상대 팀의 아군도 때릴 수 있게 세우고, 떠난 것은 치운다.
func _step_allies(delta: float) -> void:
	for ally: Variant in _ally_rivals.keys():
		if not is_instance_valid(ally) or ally.dead or not _rivals.has(ally.owner_id()):
			_drop_ally(ally)
		else:
			_ally_rivals[ally].step(delta)
	for id: int in _rivals:
		for ally: RemoteAlly in _coop.others[id].allies:
			if is_instance_valid(ally) and not ally.dead and not _ally_rivals.has(ally):
				var rival := RivalAlly.new(ally)
				_ally_rivals[ally] = rival
				_game.enemies.append(rival)
				_game.add_actor(rival)


func _drop_ally(ally: Variant) -> void:
	var rival: Rival = _ally_rivals[ally]
	_ally_rivals.erase(ally)
	_game.enemies.erase(rival)
	rival.queue_free()


## 맞고 있는 사람이 얼마나 빨리 쓰러지는지 재어, 방장이 모두의 피해에 같은 배수를 정한다.
func _step_beat(delta: float) -> void:
	_beat_wait -= delta
	if _beat_wait > 0.0:
		return
	_beat_wait += Balance.DUEL_BEAT
	if _is_hurt:
		_is_hurt = false
		_hurt_time += Balance.DUEL_BEAT
		if _coop.is_host():
			_tolls[1] = _toll()
		else:
			Party.now.tell("toll", [_toll()], 1)
	if not _coop.is_host() or _tolls.is_empty():
		return
	var goal := clampf(_loss() / maxf(_tolls.values().max(), 0.0001), Balance.DUEL_WEIGHT.x, Balance.DUEL_WEIGHT.y)
	var next := clampf(goal, _weight / Balance.DUEL_WEIGHT_STEP, _weight * Balance.DUEL_WEIGHT_STEP)
	if not is_equal_approx(next, _weight):
		_weight = next
		Party.now.tell("weight", [_weight])


## 1초에 잃은 비율. 회복한 만큼은 늦게 쓰러지므로 줄여서 셈한다.
func _toll() -> float:
	var healed := maxf(_bled - 1.0 + _game.player.hp / _game.player.stats.max_hp(), 0.0)
	return _lost / _hurt_time / (1.0 + healed / (_loss() * _hurt_time))


func _keep_inside() -> void:
	var area := _game.board.area().grow(-4)
	for fighter: Fighter in [_game.player] + _game.summons:
		fighter.position = fighter.position.clamp(area.position, area.end)


## 상대가 나에게 준 것 [때린 피해, 스며든 피해, 기절, 빠르기]
func _on_wound(from: int, args: Array) -> void:
	var player := _game.player
	if stage != FIGHT or player.dead or not _rivals.has(from) or args.size() < 4:
		return
	for value: Variant in args:
		if not value is float or not is_finite(value) or value < 0.0:
			return
	_is_hurt = _is_hurt or args[0] + args[1] > 0.0
	_owed[from] = _owed.get(from, 0.0) + args[0]
	if args[1] > 0.0: # 한꺼번에 크게 스며들어 바로 쓰러지지 않게 한다.
		var soaked := minf(args[1], player.stats.max_hp() * Balance.DUEL_SEEP_CAP / _power())
		_owed[from] += args[1] - soaked
		_count_loss(func(): player.seep(soaked * _power(), _rivals[from]))
	_paces[from] = clampf(args[3], Balance.DUEL_PACE_MIN, 1.0)
	if args[2] > 0.0 and _stun_rest <= 0.0 and player.passive("undefined") <= 0.0 and not player.werna.wards():
		player.stunned = maxf(player.stunned, minf(args[2], Balance.DUEL_STUN_MAX))
		_stun_rest = player.stunned + Balance.DUEL_STUN_REST


func _count_loss(blow: Callable) -> void:
	var player := _game.player
	var before := player.hp
	blow.call()
	var share := maxf(before - player.hp, 0.0) / player.stats.max_hp()
	_bled += share
	_lost += share / _power() * Balance.duel_power(scale())


## 상대가 내 아군에게 준 것 [아군의 번호, 피해, 기절]
func _on_ally_wound(from: int, args: Array) -> void:
	if stage != FIGHT or not _rivals.has(from) or args.size() < 3:
		return
	var ally := _coop.ally_link.mine(args[0])
	if ally == null or not args[1] is float or not args[2] is float or not is_finite(args[1]) or args[1] < 0.0:
		return
	if args[1] > 0.0:
		ally.seep(args[1] * _power(), _rivals[from])
	if args[2] > 0.0:
		ally.stunned = maxf(ally.stunned, minf(args[2], Balance.DUEL_STUN_MAX))


## 맞은 피해를 한 사람씩 셈한다. 무적인 동안 들어온 것은 모아 두었다가 한꺼번에 맞는다.
func _settle() -> void:
	for id: int in _owed.keys():
		if _game.player.dead or not _game.player.is_open():
			return
		var amount: float = _owed[id]
		_owed.erase(id)
		if amount > 0.0:
			_count_loss(func(): _game.player.take_damage(amount * _power(), _rivals.get(id)))
			return


## 상대가 준 피해에 곱하는 값. 싸움이 길어지면 점점 커진다.
func _power() -> float:
	return Balance.duel_power(scale()) * _weight * (1.0 + (_fight_time - Balance.DUEL_LIMIT) * Balance.DUEL_LATE if _is_late() else 1.0)


# --- 결과 ---

func _my_team() -> int:
	return Party.now.members[Party.now.me()].team


static func _name(team: int) -> String:
	return PartyScreen.TEAM_NAMES[team]


## 아직 지지 않은 팀들. 마지막 웨이브 전에는 쓰러져도 지지 않는다.
func _teams() -> Array:
	var teams := {}
	for id: int in Party.now.members:
		var one := _coop.person(id)
		if one and not (one.dead and stage == FIGHT):
			teams[Party.now.members[id].team] = true
	return teams.keys()


## 누가 나갔다.
func leave(id: int) -> void:
	_drop_rival(id)
	check()


## 방장: 한 팀만 남았으면 잠깐 뒤에 결과를 정한다. 거의 함께 쓰러졌으면 무승부가 되게 한다.
func check() -> void:
	if _coop.is_host() and stage != DONE and _verdict_wait <= 0.0 and _teams().size() < 2:
		_verdict_wait = Balance.DUEL_TIE


## 방장과 끊어졌다. 점수로 겨루는 놀이면 방장을 빼고 그때의 점수로 승패를 정한다. 정했으면 true
func settle() -> bool:
	return false


func _judge() -> void:
	var teams := _teams()
	if teams.size() > 1: # 그사이에 다시 일어났다.
		return
	var winner: int = -1 if teams.is_empty() else teams[0]
	Party.now.tell("verdict", [winner])
	_finish(winner)


## winner가 -1이면 무승부
func _finish(winner: int) -> void:
	if stage == DONE:
		return
	stage = DONE
	for id: int in _rivals.keys():
		_drop_rival(id)
	for ally: Variant in _ally_rivals.keys():
		_drop_ally(ally)
	_game.player.rival_pace = 1.0
	_game.player.heal_room = INF
	_coop.is_over = true
	_game.end_party("무승부" if winner < 0 else "승리: %s" % _name(winner) if winner == _my_team() else "패배: %s 승리" % _name(winner))

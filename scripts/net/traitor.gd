class_name Traitor
extends Camp
## 모닥불의 배신자. 모닥불 지키기에 배신자가 숨어 있다. 배신자가 장작을 넣으면 조금 뒤에 불이 줄고 모두의 시야가 잠시 좁아진다.
## 웨이브 사이에 투표로 한 명씩 쫓아낸다. 역할은 그 사람에게만 알리고, 끝나거나 쫓겨날 때까지 다른 사람에게 보내지 않는다. 방장의 컴퓨터는 안다.

signal voted ## 누가 투표했거나 결과가 나왔다.

const SKIP := 0 ## 아무도 쫓아내지 않는 표

var is_traitor := false ## 내가 배신자인지
var mates: Array = [] ## 내가 배신자면 다른 배신자의 번호
var outs := {} ## 쫓겨난 번호 -> 배신자였는지
var has_role := false ## 역할을 받았는지
var dim_left := 0.0 ## 시야가 좁아진 남은 시간
var fouls := 0 ## 지난 투표 뒤에 불이 줄어든 횟수
var ballots: Array = [] ## 이미 투표한 번호
var vote_left := 0.0
var result := {} ## 투표의 결과 {tally, out, was_traitor}. 투표하는 중이면 비어 있다.

var _truth := {} ## 방장: 번호 -> 배신자인지. 끝나면 모두 안다.
var _go := Callable()
var _go_left := -1.0
var _brewing: Array = [] ## 방장: 배신자가 넣어 곧 불을 줄일 것 [남은 시간, 비율]
var _asked := 0 ## 방장: 마지막으로 투표한 웨이브
var _picks := {} ## 방장: 번호 -> 고른 번호
var _is_voting := false ## 방장
var _result_left := -1.0 ## 방장: 결과를 보여 준 뒤 다음 웨이브를 열 때까지
var _screen: Control
var _is_done := false


func _ready() -> void:
	super()
	_coop.extra_columns = ["역할", "넣은 장작"]
	_hear("traitor_role", func(args: Array):
		if args.size() == 2 and args[0] is bool and args[1] is Array:
			_take_role(args[0], args[1]))
	_hear("traitor_dim", func(_args: Array): _smother())
	_hear("vote_open", func(_args: Array): _open_vote())
	_hear("vote_seen", func(args: Array):
		if args.size() == 1 and args[0] is Array:
			ballots = args[0]
			voted.emit())
	_hear("vote_end", func(args: Array):
		if args.size() == 3 and args[0] is Dictionary and args[1] is int and args[2] is bool:
			_show_result(args[0], args[1], args[2]))
	_hear("vote_close", func(_args: Array): _close_vote())
	_hear("traitor_end", func(args: Array):
		if args.size() == 4 and args[0] is bool and args[1] is Dictionary and args[2] is Dictionary and args[3] is String:
			_end(args[0], args[1], args[2], args[3]))
	_coop.listen("vote_cast", func(from: int, args: Array):
		if _coop.is_host() and args.size() == 1 and args[0] is int:
			_take_vote(from, args[0]))
	_game.add_under_watch(RoleLine.new(self))


## 방장에게서 온 소식만 듣는다.
func _hear(kind: String, to_do: Callable) -> void:
	_coop.listen(kind, func(from: int, args: Array):
		if from == 1:
			to_do.call(args))


# --- 역할 ---

func prepare(go: Callable) -> void:
	_go = go
	var ids: Array = Party.now.members.keys()
	ids.shuffle()
	var count := 2 if ids.size() >= Balance.TRAITOR_TWO else 1
	for i in ids.size():
		_truth[ids[i]] = i < count
	_go_left = Balance.TRAITOR_ROLE + 0.5
	for id: int in ids:
		Party.now.tell("traitor_role", [_truth[id], ids.slice(0, count).filter(func(other): return other != id) if _truth[id] else []], id)


func _take_role(is_mine: bool, others: Array) -> void:
	is_traitor = is_mine
	mates = others
	has_role = true
	_coop.is_waiting = false
	_game.open_screen(RoleScreen.new(self))


func mate_names() -> String:
	return ", ".join(mates.map(func(id): return Party.now.title(id)))


func is_out(id: int) -> bool:
	return outs.has(id)


## 쫓겨나지 않고 남아 있는 사람들의 번호
func alive() -> Array:
	return Party.now.members.keys().filter(func(id): return not outs.has(id))


# --- 불 ---

func shows_held(id: int) -> bool:
	return id == Party.now.me()


func _wants_wood(id: int) -> bool:
	return super(id) or _truth.get(id, false)


func _put_in(id: int, share: float) -> void:
	if _truth.get(id, false):
		_brewing.append([randf_range(Balance.TRAITOR_LATE.x, Balance.TRAITOR_LATE.y), minf(share, Balance.TRAITOR_FEED)])
	else:
		super(id, share)


func _smother() -> void:
	dim_left = Balance.TRAITOR_DIM_TIME
	fouls += 1
	_game.notice("누군가 불을 꺼뜨리려 합니다")
	_game.effects.wave(fire.position, 40.0, UiKit.MUTED)


func step(delta: float) -> void:
	super(delta)
	dim_left = maxf(dim_left - delta, 0.0)
	_game.player.smothered = Balance.TRAITOR_DIM if dim_left > 0.0 and not _is_done else 1.0
	if dim_left > 0.0: # 불이 잠시 사그라들어 보인다.
		fire.heat = heat * 0.4
	fire.scale = Vector2.ONE * lerpf(0.55, 1.0, fire.heat) # 줄어든 만큼 작게 보인다.
	vote_left = maxf(vote_left - delta, 0.0)
	if not _coop.is_host() or _is_done:
		return
	if _go_left >= 0.0:
		_go_left -= delta
		if _go_left < 0.0:
			_go.call()
	for one: Array in _brewing.duplicate():
		one[0] -= delta
		if one[0] <= 0.0:
			_brewing.erase(one)
			hp = maxf(hp - hp_max * one[1], 0.0) # 0이면 다음 프레임에 꺼진다.
			Party.now.tell("traitor_dim")
			_smother()
	if _is_voting and vote_left <= 0.0:
		_count()
	if _result_left >= 0.0:
		_result_left -= delta
		if _result_left < 0.0:
			_finish_vote()


## 누가 장작을 많이 넣었는지는 판이 끝날 때까지 알리지 않는다.
func _tell_news() -> void:
	Party.now.stream("camp", [hp, hp_max, fire.position, PackedVector2Array(logs), held, {}])


# --- 웨이브 ---

func finish_wave() -> void:
	super()
	if not _coop.is_host() or _is_done:
		return
	if _game.wave >= Balance.TRAITOR_WAVES:
		_conclude(false, "WAVE %d까지 모닥불을 지켰습니다" % Balance.TRAITOR_WAVES)
	else:
		_coop.raise_all()


func rise_hint() -> String:
	return "쫓겨나서 지켜보는 중입니다" if is_out(Party.now.me()) else "이번 웨이브가 끝나면 다시 일어납니다"


# --- 투표 ---

func asks(number: int) -> bool:
	return number > Balance.TRAITOR_VOTE_AFTER and _asked != number and not _is_done


func open(number: int) -> void:
	_asked = number
	_picks.clear()
	_is_voting = true
	Party.now.tell("vote_open")
	_open_vote()


func _open_vote() -> void:
	ballots = []
	result = {}
	vote_left = Balance.TRAITOR_VOTE
	_coop.is_waiting = false
	_screen = VoteScreen.new(self)
	_game.open_screen(_screen)


func can_vote() -> bool:
	return result.is_empty() and not is_out(Party.now.me()) and Party.now.me() not in ballots


func cast(target: int) -> void:
	if can_vote():
		Party.now.tell("vote_cast", [target], 1)


func _take_vote(from: int, target: int) -> void:
	if not _is_voting or from not in alive() or _picks.has(from) or target != SKIP and (target not in alive() or target == from):
		return
	_picks[from] = target
	ballots = _picks.keys()
	Party.now.tell("vote_seen", [ballots])
	voted.emit()
	_check_votes()


func _check_votes() -> void:
	if _is_voting and alive().all(func(id): return _picks.has(id)):
		_count()


## 방장: 가장 많은 표를 혼자 받은 사람을 쫓아낸다. 표가 같거나 넘어가기가 더 많지 않으면 아무도 쫓아내지 않는다.
func _count() -> void:
	_is_voting = false
	var tally := {}
	for target: int in _picks.values():
		tally[target] = tally.get(target, 0) + 1
	var most: int = tally.values().max() if not tally.is_empty() else 0
	var first := tally.keys().filter(func(id): return tally[id] == most)
	var out: int = first[0] if first.size() == 1 and first[0] in alive() else SKIP
	_result_left = Balance.TRAITOR_RESULT
	var args := [tally, out, _truth.get(out, false)]
	Party.now.tell("vote_end", args)
	_show_result(args[0], args[1], args[2])


func _show_result(tally: Dictionary, out: int, was_traitor: bool) -> void:
	result = {"tally": tally, "out": out, "was_traitor": was_traitor}
	voted.emit()
	if out != SKIP:
		_take_out(out, was_traitor)


func _take_out(id: int, was_traitor: bool) -> void:
	if outs.has(id):
		return
	outs[id] = was_traitor
	var person := _coop.person(id)
	if person == null:
		return
	person.visible = false
	if id == Party.now.me(): # 방장은 쫓겨나도 남은 사람의 판을 계속 맡는다.
		_game.player.give_up()
	else:
		(person as RemotePlayer).fall()
	_game.watch(_coop.eye())


func _finish_vote() -> void:
	Party.now.tell("vote_close")
	_close_vote()
	judge()
	if not _is_done:
		_game.open_boss(_asked)


func _close_vote() -> void:
	fouls = 0
	if is_instance_valid(_screen):
		_screen.queue_free()
	_screen = null


# --- 승패 ---

func leave(id: int) -> void:
	if not _coop.is_host():
		return
	_picks.erase(id)
	_check_votes()
	judge()


func judge() -> bool:
	if not _coop.is_host() or _is_done or _truth.is_empty() or _result_left >= 0.0: # 투표의 결과를 다 보여 준 뒤에 끝낸다.
		return true
	var foes := alive().filter(func(id): return _truth.get(id, false))
	var keepers := alive().filter(func(id): return not _truth.get(id, false))
	if foes.is_empty():
		_conclude(false, "배신자를 모두 찾아냈습니다" if outs.values().has(true) else "배신자가 나갔습니다")
	elif keepers.size() <= foes.size():
		_conclude(true, "불을 지킬 사람이 부족합니다")
	elif _game.is_fighting() and keepers.all(func(id): return _coop.person(id) == null or _coop.person(id).dead):
		_conclude(true, "지키는 사람이 모두 쓰러졌습니다")
	return true


func _go_out() -> void:
	hp = 0.0
	fire.heat = 0.0
	if _coop.is_host() and not _is_done:
		_conclude(true, "모닥불이 꺼졌습니다")


func _conclude(is_traitors: bool, why: String) -> void:
	Party.now.tell("traitor_end", [is_traitors, _truth, _fed, why])
	_end(is_traitors, _truth, _fed, why)


func _end(is_traitors: bool, truth: Dictionary, fed: Dictionary, why: String) -> void:
	if _is_done:
		return
	_is_done = true
	_truth = truth
	_fed = fed
	_write_scores()
	_game.player.smothered = 1.0
	_coop.is_over = true
	_game.end_party("%s: %s" % ["승리" if is_traitors == is_traitor else "패배", why])


## 나간 사람도 역할을 적는다. 끝나기 전에는 비워 둔다.
func _write_scores() -> void:
	for id: int in _coop.results:
		_coop.extra_scores[id] = [("배신자" if _truth[id] else "지킴이") if _truth.has(id) else "-", str(_fed.get(id, 0))] if _is_done else ["-", "-"]
	_coop.results_changed.emit()


## 불 막대 아래의 내 역할. 다른 사람의 화면에는 보이지 않는다.
class RoleLine:
	extends Control

	var _traitor: Traitor

	func _init(traitor: Traitor) -> void:
		_traitor = traitor
		position = Vector2(640, 160)
		mouse_filter = MOUSE_FILTER_IGNORE

	func _process(_delta: float) -> void:
		visible = _traitor.has_role and _traitor._game.is_fighting() and not _traitor._coop.is_over and not _traitor._game.has_screen()
		queue_redraw()

	func _draw() -> void:
		var text := "지킴이"
		if _traitor.is_out(Party.now.me()):
			text = "쫓겨남"
		elif _traitor.is_traitor:
			text = "배신자" + ("  동료 " + _traitor.mate_names() if not _traitor.mates.is_empty() else "")
		var wide := UiKit.BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x
		var at := Vector2(roundf(-wide / 2.0), 0)
		draw_string_outline(UiKit.BOLD, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, 8, UiKit.NIGHT)
		draw_string(UiKit.BOLD, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, UiKit.HP if _traitor.is_traitor else UiKit.CREAM)

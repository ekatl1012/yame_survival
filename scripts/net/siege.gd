class_name Siege
extends Duel
## 점령전. 마지막 웨이브에 팀끼리 땅을 뺏는다. 가진 땅마다 점수가 오르고, 먼저 다 모으거나 시간이 다 됐을 때 앞선 팀이 이긴다.
## 싸우는 방식은 결투와 같지만 쓰러져도 제자리에서 다시 일어난다. 땅과 점수는 방장이 정해 알린다.

const TELL_TICK := 0.2
const NONE := -1

var zones: Array[Dictionary] = [] ## {at, owner: 가진 팀, taker: 차지하는 중인 팀, share: 찬 정도(0~1)}
var scores := {} ## 팀 -> 점수
var left := Balance.SIEGE_TIME

var _tell_wait := 0.0
var _tallies := {} ## 번호 -> [쓰러뜨림, 쓰러짐, 땅을 뺏음]
var _hitter := 0 ## 마지막으로 나를 때린 사람
var _safe := 0.0 ## 다시 일어난 뒤 다치지 않는 시간


func _ready() -> void:
	super()
	_coop.extra_columns = ["쓰러뜨림", "쓰러짐", "땅을 뺏음"]
	_coop.listen("siege", func(from: int, args: Array):
		if from == 1 and not _coop.is_host() and stage != DONE:
			_take_news(args))
	_coop.listen("siege_down", func(from: int, args: Array):
		if _coop.is_host() and stage == FIGHT and args.size() == 1 and args[0] is int:
			_count_down(from, args[0]))


func step(delta: float) -> void:
	super(delta)
	if stage != FIGHT:
		return
	left = maxf(left - delta, 0.0)
	_safe = maxf(_safe - delta, 0.0)
	if _game.player.dead:
		_rise_wait -= delta
		if _rise_wait <= 0.0:
			_rise()
	if _coop.is_host():
		_step_zones(delta)
		if stage == FIGHT:
			_judge_score()
		_tell_wait -= delta
		if _tell_wait <= 0.0 and stage == FIGHT:
			_tell_wait = TELL_TICK
			_tell_news()


# --- 시작 ---

func _arena_size() -> Vector2i:
	return Balance.SIEGE_ARENA


func _gap() -> float:
	return Balance.SIEGE_GAP


func _call_text() -> String:
	return "%s 땅에 서서 차지하세요" % _name(_my_team())


func _enter(cell: Vector2i, spots: Dictionary) -> void:
	super(cell, spots)
	_lay_zones(Board.center(cell))
	_game.add_child(Field.new(self, false))
	_game.add_over_dark(Field.new(self, true))
	_game.show_match(Score.new(self), false)


## 가운데에 하나, 나머지는 두 팀의 사이에 놓아 어느 팀에게나 똑같이 멀게 한다.
func _lay_zones(middle: Vector2) -> void:
	var count := _teams().size()
	var around := count if count % 2 == 1 else maxi(count / 2, 2)
	zones.append(_zone(middle))
	for i in around:
		zones.append(_zone(middle + Vector2.from_angle(PI + PI / count + TAU * i / around) * Balance.SIEGE_RING))


## 구조물이나 물에 걸리면 가까운 설 수 있는 자리로 옮긴다.
func _zone(at: Vector2) -> Dictionary:
	return {"at": _game.stand_at(at).round(), "owner": NONE, "taker": NONE, "share": 0.0}


func _start_fight() -> void:
	for team: int in _teams():
		scores[team] = 0.0
	super()


# --- 쓰러지고 일어나기 ---

func fell() -> void:
	if stage != FIGHT:
		super()
		return
	_rise_wait = Balance.SIEGE_RISE
	if _coop.is_host():
		_count_down(Party.now.me(), _hitter)
	else:
		Party.now.tell("siege_down", [_hitter], 1)
	_hitter = 0


## 쓰러진 뒤 다시 일어날 때까지 남은 시간
func rise_left() -> float:
	return _rise_wait if stage == FIGHT and _game.player.dead else 0.0


func _rise() -> void:
	if stage == FIGHT:
		_game.player.position = _spot
		for ally in _game.summons:
			ally.position = _spot + Techs.SUMMONS[ally.kind].offset
	super()
	if stage == FIGHT:
		_owed.clear()
		_refill()
		_safe = Balance.SIEGE_SAFE
		Party.now.tell("back", [_game.player.hp])


func _step_fight(delta: float) -> void:
	super(delta)
	for id: int in _coop.others:
		if not _rivals.has(id) and not _coop.others[id].dead and Party.now.are_foes(Party.now.me(), id):
			_add_rival(id)


func _on_wound(from: int, args: Array) -> void:
	if _safe > 0.0:
		return
	super(from, args)
	if _owed.get(from, 0.0) > 0.0:
		_hitter = from


func _is_late() -> bool:
	return false


func _loss() -> float:
	return Balance.SIEGE_LOSS


## 쓰러져도 다시 일어나므로, 남아 있는 팀을 모두 센다.
func _teams() -> Array:
	var teams := {}
	for member: Dictionary in Party.now.members.values():
		teams[member.team] = true
	return teams.keys()


## 누가 나갔다. 팀이 모두 나갔으면 그 팀의 점수와 땅도 거둔다. 남겨 두면 없는 팀이 계속 점수를 얻어 이길 수 있다.
func leave(id: int) -> void:
	if _coop.is_host():
		var teams := _teams()
		for team: int in scores.keys():
			if team not in teams:
				scores.erase(team)
		for zone in zones:
			if zone.taker != NONE and zone.taker not in teams:
				zone.taker = NONE
				zone.share = 0.0
			if zone.owner != NONE and zone.owner not in teams:
				zone.owner = NONE
	super(id)


# --- 방장: 땅과 점수 ---

func _tally(id: int) -> Array:
	if not _tallies.has(id):
		_tallies[id] = [0, 0, 0]
	return _tallies[id]


func _count_down(who: int, by: int) -> void:
	_tally(who)[1] += 1
	if Party.now.are_foes(who, by):
		_tally(by)[0] += 1


func _step_zones(delta: float) -> void:
	for zone in zones:
		var here := {} ## 팀 -> 서 있는 사람들의 번호
		for id: int in Party.now.members:
			var one := _coop.person(id)
			if one and not one.dead and one.position.distance_to(zone.at) <= Balance.SIEGE_RADIUS:
				here.get_or_add(Party.now.members[id].team, []).append(id)
		if here.size() < 2:
			_take_zone(zone, here, delta / Balance.SIEGE_TAKE)
		if zone.owner != NONE and scores.has(zone.owner):
			scores[zone.owner] = minf(scores[zone.owner] + Balance.SIEGE_SCORE * delta, Balance.SIEGE_GOAL)


## 아무도 없으면 천천히 제자리로 돌아간다.
func _take_zone(zone: Dictionary, here: Dictionary, part: float) -> void:
	if here.is_empty():
		zone.share = move_toward(zone.share, 1.0 if zone.owner != NONE else 0.0, part * 0.5)
		return
	var team: int = here.keys()[0]
	part *= minf(1.0 + Balance.SIEGE_HELP * (here[team].size() - 1), Balance.SIEGE_HELP_MOST)
	if zone.taker == team:
		zone.share = minf(zone.share + part, 1.0)
		if zone.share >= 1.0 and zone.owner != team:
			zone.owner = team
			for id: int in here[team]:
				_tally(id)[2] += 1
		return
	zone.share -= part
	if zone.share <= 0.0:
		zone.share = 0.0
		zone.owner = NONE
		zone.taker = team


func _judge_score() -> void:
	if _verdict_wait > 0.0: # 다른 팀이 모두 나갔다.
		return
	var most: float = scores.values().max()
	if most < Balance.SIEGE_GOAL and left > 0.0:
		return
	var winner := _leader(scores.keys())
	_tell_news()
	Party.now.tell("verdict", [winner])
	_finish(winner)


## 점수가 가장 높은 팀. 둘 이상이면 NONE
func _leader(teams: Array) -> int:
	var most: float = teams.map(func(team): return scores.get(team, 0.0)).max()
	var best := teams.filter(func(team): return is_equal_approx(scores.get(team, 0.0), most))
	return best[0] if best.size() == 1 else NONE


## 점수는 방장이 보낸 것만 쓰므로 남은 사람 모두가 같은 결과를 본다.
func settle() -> bool:
	if stage != FIGHT:
		return false
	var teams := {}
	for id: int in Party.now.members:
		if id != 1:
			teams[Party.now.members[id].team] = true
	is_cut = true
	_finish(_leader(teams.keys()))
	return true


func _tell_news() -> void:
	Party.now.tell("siege", [left, scores, zones.map(func(zone): return [zone.owner, zone.taker, zone.share, zone.at]), _tallies])
	_write_scores()


func _take_news(args: Array) -> void:
	if args.size() != 4 or not args[0] is float or not args[1] is Dictionary or not args[2] is Array or not args[3] is Dictionary or args[2].size() != zones.size() or not args[1].values().all(func(score): return score is float) or not args[3].values().all(func(tally): return tally is Array):
		return
	left = args[0]
	scores = args[1]
	for i in zones.size():
		if args[2][i] is Array and args[2][i].size() == 4 and args[2][i][0] is int and args[2][i][1] is int and args[2][i][2] is float and args[2][i][3] is Vector2:
			zones[i].owner = args[2][i][0]
			zones[i].taker = args[2][i][1]
			zones[i].share = args[2][i][2]
			zones[i].at = args[2][i][3]
	_tallies = args[3]
	_write_scores()


func _write_scores() -> void:
	for id: int in Party.now.members:
		_coop.extra_scores[id] = _tallies.get(id, [0, 0, 0]).map(func(count): return str(count))


static func color_of(team: int) -> Color:
	return UiKit.MUTED if team < 0 or team >= PartyScreen.TEAM_COLORS.size() else PartyScreen.TEAM_COLORS[team]


## 땅. 바닥에는 고른 색을 깔고, 어둠 위에는 어디 있는지 알 수 있게 테두리만 옅게 그린다.
class Field:
	extends Node2D

	var _siege: Siege
	var _is_far := false

	func _init(siege: Siege, is_far: bool) -> void:
		_siege = siege
		_is_far = is_far
		if not is_far:
			z_index = -4

	func _process(_delta: float) -> void:
		visible = _siege.stage != DONE
		queue_redraw()

	func _draw() -> void:
		for zone in _siege.zones:
			var radius := Balance.SIEGE_RADIUS
			if _is_far:
				draw_arc(zone.at, radius, 0.0, TAU, 40, Color(Siege.color_of(zone.owner), 0.55), 2.0)
				continue
			draw_circle(zone.at, radius, Color(Siege.color_of(zone.owner), 0.16))
			if zone.taker != NONE and zone.share > 0.0:
				draw_circle(zone.at, radius * zone.share, Color(Siege.color_of(zone.taker), 0.26))


## 위쪽의 점수판: 남은 시간, 땅마다의 주인, 팀마다의 점수
class Score:
	extends Control

	const BAR := Vector2(84, 10)
	const GAP := 12.0

	var _siege: Siege

	func _init(siege: Siege) -> void:
		_siege = siege
		position = Vector2(640, 14)
		mouse_filter = MOUSE_FILTER_IGNORE

	func _process(_delta: float) -> void:
		visible = _siege.stage != DONE and not _siege._game.has_screen()
		queue_redraw()

	func _draw() -> void:
		var wide := clampi(_siege.scores.size(), 2, 4) * (BAR.x + GAP) + 16.0
		draw_rect(Rect2(-wide / 2.0, -8, wide, 108 + 36 * (maxi(_siege.scores.size() - 1, 0) / 4)), Color(UiKit.NIGHT, 0.55))
		_write(Vector2(0, 26), UiKit.clock(ceili(_siege.left)), 32, UiKit.CREAM)
		var count := _siege.zones.size()
		for i in count:
			var zone := _siege.zones[i]
			var box := Rect2(Vector2((i - count / 2.0) * 26.0 + 4.0, 36), Vector2(18, 18))
			draw_rect(box.grow(2), UiKit.NIGHT)
			draw_rect(box, UiKit.ASH)
			if zone.taker != NONE:
				var high := roundf(box.size.y * zone.share)
				draw_rect(Rect2(box.position + Vector2(0, box.size.y - high), Vector2(box.size.x, high)), Siege.color_of(zone.taker))
		var teams := _siege.scores.keys()
		teams.sort()
		for i in teams.size():
			var row := i / 4
			var here := mini(teams.size() - row * 4, 4)
			var at := Vector2((i % 4 - here / 2.0) * (BAR.x + GAP) + GAP / 2.0, 80 + row * 36)
			var color := Siege.color_of(teams[i])
			_write(at + Vector2(BAR.x / 2.0, 0), "%s %d" % [Duel._name(teams[i]), int(_siege.scores[teams[i]])], 24, color)
			draw_rect(Rect2(at + Vector2(0, 5), BAR).grow(2), UiKit.NIGHT)
			draw_rect(Rect2(at + Vector2(0, 5), Vector2(roundf(BAR.x * _siege.scores[teams[i]] / Balance.SIEGE_GOAL), BAR.y)), color)

		if _siege.rise_left() > 0.0:
			_write(Vector2(0, 124 + teams.size() / 5 * 36), "%d초 뒤 다시 일어납니다" % ceili(_siege.rise_left()), 24, UiKit.GOLD)

	func _write(at: Vector2, text: String, size: int, color: Color) -> void:
		var wide := UiKit.BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		at.x = roundf(at.x - wide / 2.0)
		draw_string_outline(UiKit.BOLD, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 8, UiKit.NIGHT)
		draw_string(UiKit.BOLD, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

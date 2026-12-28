class_name Tail
extends Duel
## 꼬리잡기. 저마다 꼬리에 두 색(제 색과 고른 가짜 색)이 섞여 있고, 다음 색의 사람을 추리해 쓰러뜨린 뒤 꼬리를 자른다. 잘못 자르면 스스로 탈락한다.
## 몹은 웨이브마다 함께 나오고, 모두가 서로 적이다. 색, 기절, 탈락은 방장이 정해 알린다. 다른 사람의 진짜 색은 탈락한 사람에게만 알린다.

## 잡는 순서. 마지막 색은 첫 색을 잡는다.
const NAMES: Array[String] = ["빨강", "주황", "노랑", "초록", "파랑", "남색", "보라", "핑크"]
const COLORS: Array[Color] = [Color("f0484d"), Color("ff9a3c"), Color("ffe14d"), Color("62d05c"), Color("5cc8ff"), Color("5468f0"), Color("b06cf0"), Color("ff9ad6")]
const BOX := preload("res://assets/sprites/tail_box.png")
const FEWEST := 3
const NONE := -1

var mine := NONE ## 내 진짜 색
var ring: Array = [] ## 이번 판에 있는 색들. 잡는 순서로 늘어놓는다.
var gone: Array = [] ## 탈락한 색들
var tails := {} ## 번호 -> 보이는 꼬리의 색 둘
var outs := {} ## 탈락한 사람의 번호 -> 진짜 색
var known := {} ## 번호 -> 진짜 색. 탈락해 관전하는 동안에만 안다.
var box := Vector2.INF ## 상자가 놓인 자리
var hint_id := 0 ## 상자가 가리키는 내 표적
var hint_left := 0.0
var down_left := 0.0 ## 내가 기절에서 깰 때까지
var last_time := 0.0 ## 마지막 웨이브가 시작된 뒤 지난 시간

var _area := Rect2()
var _wide := Rect2() ## 좁아지기 전의 싸움터
var _safe := 0.0 ## 다른 사람에게 다치지 않는 시간
var _picker: TailPicker
## 방장
var _truth := {} ## 번호 -> 진짜 색
var _picks := {} ## 번호 -> 고른 가짜 색
var _pick_left := -1.0 ## 가짜 색을 고르기를 기다리는 시간. 기다리지 않으면 음수
var _go := Callable() ## 모두 고르면 부른다.
var _downs := {} ## 번호 -> 기절에서 깰 때까지
var _cuts := {} ## 번호 -> 자른 꼬리의 수


func _ready() -> void:
	super()
	_coop.extra_columns = ["꼬리", "자른 꼬리"]
	_coop.listen("tail_deal", func(from: int, args: Array):
		if from == 1 and mine == NONE and args.size() == 2 and _is_color(args[0]) and args[1] is Array and args[1].all(_is_color):
			_take_deal(args[0], args[1]))
	_coop.listen("tail_pick", func(from: int, args: Array):
		if _coop.is_host() and args.size() == 1:
			_take_pick(from, args[0]))
	_coop.listen("tail_set", func(from: int, args: Array):
		if from == 1 and args.size() == 1 and args[0] is Dictionary:
			_show_tails(args[0]))
	_coop.listen("tail_wave", func(from: int, args: Array):
		if from == 1 and args.size() == 3 and args[0] is Dictionary and args[1] is Vector2 and args[2] is Vector2:
			_scatter(args[0], args[1], args[2]))
	_coop.listen("tail_cut", func(from: int, args: Array):
		if _coop.is_host() and args.size() == 1 and args[0] is int:
			_judge_cut(from, args[0]))
	_coop.listen("tail_up", func(from: int, _args: Array):
		if from == 1:
			_rise())
	_coop.listen("tail_out", func(from: int, args: Array):
		if from == 1 and args.size() == 2 and args[0] is int and _is_color(args[1]):
			_take_out(args[0], args[1]))
	_coop.listen("tail_truth", func(from: int, args: Array):
		if from == 1 and args.size() == 1 and args[0] is Dictionary:
			known = args[0])
	_coop.listen("tail_box", func(from: int, _args: Array):
		if from == 1:
			box = Vector2.INF)
	_coop.listen("tail_hint", func(from: int, args: Array):
		if from == 1 and args.size() == 1 and args[0] is int:
			hint_id = args[0]
			hint_left = Balance.TAIL_HINT)
	_coop.listen("tail_over", func(from: int, args: Array):
		if from == 1 and args.size() == 3 and args[0] is int and args[1] is Dictionary and args[2] is Dictionary:
			_end(args[0], args[1], args[2]))


static func _is_color(color: Variant) -> bool:
	return color is int and color >= 0 and color < NAMES.size()


# --- 색 정하기 ---

## 방장: 모두 들어왔다. 색을 나눠 주고, 가짜 색을 다 고르면 go를 부른다.
func prepare(go: Callable) -> void:
	_go = go
	var ids: Array = Party.now.members.keys()
	var colors := range(NAMES.size())
	colors.shuffle()
	colors = colors.slice(0, ids.size())
	for i in ids.size():
		_truth[ids[i]] = colors[i]
	colors.sort()
	_pick_left = Balance.TAIL_PICK + 1.0 # 소식이 늦는 만큼 조금 더 기다린다.
	for id: int in ids:
		Party.now.tell("tail_deal", [_truth[id], colors], id)


func _take_deal(color: int, colors: Array) -> void:
	mine = color
	ring = colors
	_coop.is_waiting = false
	_picker = TailPicker.new(self)
	_picker.picked.connect(func(fake: int): Party.now.tell("tail_pick", [fake], 1))
	_game.open_screen(_picker)


func _take_pick(from: int, fake: Variant) -> void:
	if _pick_left >= 0.0 and _truth.has(from) and fake in ring and fake != _truth[from]:
		_picks[from] = fake


## 방장: 모두 골랐거나 시간이 다 됐으면 시작한다. 고르지 않은 사람의 것은 무작위로 정한다.
func _step_picks(delta: float) -> void:
	_pick_left = maxf(_pick_left - delta, 0.0)
	if _pick_left > 0.0 and not _truth.keys().all(func(id): return _picks.has(id) or not Party.now.members.has(id)):
		return
	_pick_left = -1.0
	var shown := {}
	for id: int in _truth:
		var pair := [_truth[id], _picks.get(id, ring.filter(func(color): return color != _truth[id]).pick_random())]
		pair.shuffle() # 어느 쪽이 진짜인지 순서로 드러나지 않게 한다. 이름의 글씨와 테두리도 이 순서를 따른다.
		shown[id] = pair
	Party.now.tell("tail_set", [shown])
	_show_tails(shown)
	for id: int in _truth.keys():
		if not Party.now.members.has(id):
			_put_out(id)
	_go.call()


func _show_tails(shown: Dictionary) -> void:
	for id: Variant in shown:
		if id is int and shown[id] is Array and shown[id].size() == 2 and shown[id].all(_is_color):
			tails[id] = shown[id]
	if is_instance_valid(_picker):
		_picker.queue_free()
	for id: int in tails:
		var person := _coop.person(id)
		if person:
			person.add_child(Ghosts.new(self, person, id) if person.hero.costume else Plume.new(self, person, id))
	_game.add_child(Field.new(self))
	_game.add_over_dark(Marks.new(self))
	_game.add_under_watch(Order.new(self))
	_write_scores()


# --- 순서 ---

func is_out(id: int) -> bool:
	return outs.has(id)


## 그 색이 지금 잡아야 하는 색. 탈락한 색은 건너뛴다.
func target_of(color: int) -> int:
	var at := ring.find(color)
	for i in range(1, ring.size()):
		var next: int = ring[(at + i) % ring.size()]
		if next not in gone:
			return next
	return NONE


## 꼬리와 이름에 보이는 두 색. 순서는 사람마다 무작위이고, 진짜를 아는 사람에게는 둘 다 진짜 색이다. 색을 정하기 전이면 비어 있다.
func look_of(id: int) -> Array:
	return [known[id], known[id]] if known.has(id) else tails.get(id, [])


## 아직 탈락하지 않은 사람들의 번호
func alive() -> Array:
	return tails.keys().filter(func(id): return not outs.has(id) and Party.now.members.has(id))


# --- 웨이브 ---

func roster(list: Array[String]) -> Array[String]:
	if is_last(_game.wave): # 10의 배수여도 보스 대신 몹이 나온다.
		list = Waves.roster(_game.theme_name(), maxi(_game.wave - 1, 1) if Waves.is_boss(_game.wave) else _game.wave, _game._boss_kind)
	var all: Array[String] = []
	for i in maxi(alive().size(), 1):
		all.append_array(list)
	all.shuffle()
	return all


## 마지막 웨이브는 몹이 없어도 끝나지 않는다.
func holds(number: int) -> bool:
	return is_last(number)


func start_wave(number: int) -> void:
	_calm()
	Duel.scale_wave = number
	last_time = 0.0
	hint_left = 0.0
	box = Vector2.INF
	_area = Rect2()
	if Waves.is_boss(number) and not is_last(number): # 보스는 함께 잡는다.
		return
	if _coop.is_host():
		var middle := _game.arena_center()
		var spots := _spots(middle)
		var chest := _game.stand_at(_random_spot(middle)).round() if number % Balance.TAIL_BOX_WAVES == 0 else Vector2.INF
		Party.now.tell("tail_wave", [spots, middle, chest])
		_scatter(spots, middle, chest)


func open() -> void:
	_game.show_banner("마지막 웨이브", "한 사람만 남을 때까지 끝나지 않습니다")


func _random_spot(middle: Vector2) -> Vector2:
	var half := Balance.TAIL_AREA / 2.0 - Vector2.ONE * 30.0
	return middle + Vector2(randf_range(-half.x, half.x), randf_range(-half.y, half.y))


## 무작위로 흩어 놓되, 서로 너무 가깝지 않은 자리를 고른다.
func _spots(center: Vector2) -> Dictionary:
	var spots := {}
	for id: int in alive():
		var best := Vector2.ZERO
		var best_gap := -1.0
		for i in 12:
			var at := _random_spot(center)
			var gap: float = spots.values().reduce(func(least, other): return minf(least, at.distance_to(other)), 10000.0)
			if gap > best_gap:
				best = at
				best_gap = gap
			if gap >= Balance.TAIL_APART:
				break
		spots[id] = best
	return spots


func _scatter(spots: Dictionary, middle: Vector2, chest: Vector2) -> void:
	_wide = Rect2(middle - Balance.TAIL_AREA / 2.0, Balance.TAIL_AREA)
	_area = _wide
	box = chest
	stage = FIGHT
	_safe = Balance.TAIL_SAFE
	var spot: Variant = spots.get(Party.now.me())
	if not spot is Vector2 or is_out(Party.now.me()):
		return
	var player := _game.player
	player.position = _game.stand_at(spot)
	_game.settle_view()
	for ally in _game.summons:
		ally.position = player.position + Techs.SUMMONS[ally.kind].offset
	if box != Vector2.INF:
		_game.show_banner("WAVE %d" % _game.wave, "어딘가에 상자가 생겼습니다")


## 웨이브가 끝났다. 다음 웨이브까지는 서로 싸우지 않는다.
func _calm() -> void:
	if stage == FIGHT:
		stage = HUNT
	_drop_all()


func _drop_all() -> void:
	for id: int in _rivals.keys():
		_drop_rival(id)
	for ally: Variant in _ally_rivals.keys():
		_drop_ally(ally)
	_owed.clear()
	_paces.clear()
	_game.player.rival_pace = 1.0
	_game.player.heal_room = INF


# --- 매 프레임 ---

func step(delta: float) -> void:
	if stage == DONE:
		return
	if _pick_left >= 0.0:
		_step_picks(delta)
	if tails.is_empty():
		return
	if stage == FIGHT and not _game.is_fighting():
		_calm()
	super(delta)
	down_left = maxf(down_left - delta, 0.0)
	hint_left = maxf(hint_left - delta, 0.0)
	_safe = maxf(_safe - delta, 0.0)
	if _coop.is_host() and stage != DONE:
		_step_downs(delta)
		_open_box()


func _step_rise(_delta: float) -> void: # 일어나는 때는 방장이 정한다.
	pass


func _step_fight(delta: float) -> void:
	if is_last(_game.wave):
		last_time += delta
		_shrink()
	for id: int in _coop.others:
		if not _rivals.has(id) and not _coop.others[id].dead and tails.has(id) and not is_out(id) and not is_out(Party.now.me()):
			_add_rival(id)
	super(delta)
	if not is_last(_game.wave): # 몹도 함께 잡으므로 마지막 웨이브 전에는 회복을 막지 않는다.
		_game.player.heal_room = INF


## 마지막 웨이브: 시간이 지나면 싸움터가 가운데로 좁아진다.
func _shrink() -> void:
	var part := clampf((last_time - Balance.TAIL_CALM) / Balance.TAIL_SHRINK, 0.0, 1.0)
	var size := Balance.TAIL_AREA.lerp(Balance.TAIL_LEAST, part)
	_area = Rect2(_wide.get_center() - size / 2.0, size)


func _keep_inside() -> void:
	var area := _area.grow(-4)
	for fighter: Fighter in [_game.player] + _game.summons:
		fighter.position = fighter.position.clamp(area.position, area.end)


func _on_wound(from: int, args: Array) -> void:
	if _safe <= 0.0:
		super(from, args)


## 다 좁아진 뒤에는 회복이 막히고 피해가 점점 커진다.
func _is_late() -> bool:
	return _late_time() > 0.0


func _late_time() -> float:
	return maxf(last_time - Balance.TAIL_CALM - Balance.TAIL_SHRINK, 0.0)


func _power() -> float:
	return Balance.duel_power(Duel.scale()) * _weight * (1.0 + _late_time() * Balance.DUEL_LATE)


func _loss() -> float:
	return Balance.TAIL_LOSS


# --- 기절과 꼬리 자르기 ---

func fell() -> void:
	down_left = Balance.TAIL_DOWN
	_owed.clear()


## 기절한 동안에는 다른 사람을 보지 않고 제자리를 본다.
func stays() -> bool:
	return stage != DONE and not is_out(Party.now.me())


func may_rise(id: int) -> bool:
	return not is_out(id)


## 방장: 쓰러진 사람을 재어, 꼬리를 잘리지 않으면 일으킨다.
func _step_downs(delta: float) -> void:
	for id: int in alive():
		var person := _coop.person(id)
		if person == null or not person.dead:
			_downs.erase(id)
			continue
		_downs[id] = _downs.get(id, Balance.TAIL_DOWN) - delta
		if _downs[id] <= 0.0 or not _game.is_fighting():
			_raise(id)


func _raise(id: int) -> void:
	_downs.erase(id)
	if _coop.others.has(id):
		_coop.others[id].rise()
	Party.now.tell("tail_up", [], id)


func _rise() -> void:
	if not _game.player.dead or is_out(Party.now.me()):
		return
	super()
	down_left = 0.0
	_owed.clear()
	_safe = Balance.TAIL_SAFE


## 지금 꼬리를 자를 수 있는, 가장 가까이 쓰러진 사람의 번호. 없으면 0
func within_reach() -> int:
	var player := _game.player
	if stage != FIGHT or player.dead or player.stunned > 0.0:
		return 0
	var best := 0
	var least := Balance.TAIL_REACH
	for id: int in _coop.others:
		var other: RemotePlayer = _coop.others[id]
		var gap := other.position.distance_to(player.position)
		if other.dead and tails.has(id) and not is_out(id) and gap <= least:
			best = id
			least = gap
	return best


## 꼬리 자르기 키를 눌렀다. 자를 사람이 없으면 false
func press_cut() -> bool:
	var id := within_reach()
	if id == 0:
		return false
	Party.now.tell("tail_cut", [id], 1)
	return true


## 방장: 표적이면 잘린 사람이, 아니면 자른 사람이 탈락한다.
func _judge_cut(from: int, victim: int) -> void:
	var hunter := _coop.person(from)
	var prey := _coop.person(victim)
	if stage != FIGHT or from not in alive() or victim not in alive() or hunter == null or prey == null or from == victim or hunter.dead or not prey.dead:
		return
	if hunter.position.distance_to(prey.position) > Balance.TAIL_REACH * 2.0: # 소식이 늦는 만큼 넉넉하게 본다.
		return
	if target_of(_truth[from]) == _truth[victim]:
		_cuts[from] = _cuts.get(from, 0) + 1
		_put_out(victim)
	else:
		_raise(victim)
		_put_out(from)


func _put_out(id: int) -> void:
	_downs.erase(id)
	Party.now.tell("tail_out", [id, _truth[id]])
	_take_out(id, _truth[id])
	for other: int in outs:
		if Party.now.members.has(other):
			Party.now.tell("tail_truth", [_truth], other)
	check()


func _take_out(id: int, color: int) -> void:
	if outs.has(id) or stage == DONE:
		return
	outs[id] = color
	gone.append(color)
	_drop_rival(id)
	var rest := "이제 일대일입니다. 서로가 표적입니다" if alive().size() == 2 else "남은 사람 %d명" % alive().size()
	_game.show_banner("%s 꼬리 탈락" % NAMES[color], rest)
	var person := _coop.person(id)
	if person:
		_game.effects.wave(person.position, 26.0, COLORS[color])
	if id == Party.now.me(): # 방장은 탈락해도 남은 사람의 판을 계속 맡는다.
		_drop_all()
		if not _game.player.dead:
			_game.player._lose(_game.player.hp)
		_game.player.visible = false
		_game.watch(_coop.eye())
	elif person:
		(person as RemotePlayer).fall()
		person.visible = false
		_game.watch(_coop.eye())
	_write_scores()


# --- 상자 ---

## 방장: 상자에 처음 닿은 사람에게만 표적을 알려 준다.
func _open_box() -> void:
	if box == Vector2.INF or stage != FIGHT:
		return
	for id: int in alive():
		var person := _coop.person(id)
		if person == null or person.dead or person.position.distance_to(box) > Balance.TAIL_BOX_REACH:
			continue
		box = Vector2.INF
		Party.now.tell("tail_box")
		var color := target_of(_truth[id])
		for other: int in alive():
			if _truth[other] == color:
				Party.now.tell("tail_hint", [other], id)
		return


# --- 결과 ---

## 모두가 서로 적이므로 한 사람을 한 팀으로 센다.
func _teams() -> Array:
	return alive()


func leave(id: int) -> void:
	_drop_rival(id)
	_downs.erase(id)
	if _coop.is_host() and tails.has(id) and not is_out(id):
		_put_out(id)


func check() -> void:
	if not _coop.is_host() or stage == DONE or tails.is_empty() or alive().size() > 1:
		return
	var left := alive()
	var winner: int = left[0] if left.size() == 1 else 0
	Party.now.tell("tail_over", [winner, _truth, _cuts])
	_end(winner, _truth, _cuts)


func _end(winner: int, truth: Dictionary, cuts: Dictionary) -> void:
	if stage == DONE:
		return
	_calm()
	stage = DONE
	known = truth
	_cuts = cuts
	_write_scores()
	_coop.is_over = true
	_game.end_party("승리: 마지막까지 살아남았습니다" if winner == Party.now.me() else "이긴 사람: %s" % Party.now.title(winner))


## 진짜 색은 탈락했거나 판이 끝난 뒤에만 적는다.
func _write_scores() -> void:
	for id: int in tails:
		var color: int = known.get(id, NONE) if stage == DONE else outs.get(id, NONE)
		_coop.extra_scores[id] = [NAMES[color] if color != NONE else "?", str(_cuts.get(id, 0)) if stage == DONE else "?"]
	_coop.results_changed.emit()


## 캐릭터의 옆에서 흔들리는 꼬리 하나. 장비의 옷자락에 가려지지 않게 몸의 앞에 그린다. 스킨에는 꼬리 대신 위아래 두 색으로 나뉜 테두리 발광과 잔상(Ghosts)을 둔다. 두 색이 번갈아 섞인 줄무늬이고, 진짜를 아는 사람에게는 진짜 색만 보인다.
class Plume:
	extends Node2D

	const DOTS := 16
	const ROOT := 7.0 ## 몸의 가운데에서 꼬리가 나오는 자리까지
	const BAND := 2 ## 한 색이 이어지는 마디의 수

	var _tail: Tail
	var _person: Player
	var _id := 0
	var _time := randf() * TAU
	var _side := 1.0

	func _init(tail: Tail, person: Player, id: int) -> void:
		_tail = tail
		_person = person
		_id = id

	func _process(delta: float) -> void:
		_time += delta * 4.0
		var facing := _person.facing
		if absf(facing.x) > 0.1:
			_side = -signf(facing.x)
		modulate.a = _person.hero.modulate.a
		queue_redraw()

	## 허리 옆으로 나와 위로 휘어 올라간다. 쓰러져 있으면 바닥에 늘어진다. 테두리를 먼저 깔고 색을 얹는다.
	func _draw() -> void:
		var pair := _tail.look_of(_id)
		for is_line: bool in [true, false]:
			for dot in DOTS:
				var part := float(dot) / (DOTS - 1)
				var at := Vector2(_side * (ROOT + 17.0 * sin(part * 1.9)), -8.0 + 4.0 * sin(part * PI) - 19.0 * part * part + sin(_time + part * 3.0) * 2.0 * part)
				if _person.dead:
					at = Vector2(-4.0 - 20.0 * part, -2.0 + 3.0 * sin(part * TAU))
				var size := 3.0 if dot < 2 or dot == DOTS - 1 else 5.0 if dot < 5 or dot == DOTS - 2 else 7.0
				var spot := Rect2((at - Vector2.ONE * size / 2.0).round(), Vector2.ONE * size)
				if is_line:
					draw_rect(spot.grow(1.0), UiKit.NIGHT)
				else:
					draw_rect(spot, Tail.COLORS[pair[dot / BAND % 2]])


## 스킨을 입은 사람의 테두리 발광과 움직일 때 잠깐 남는 잔상. 위와 아래의 색이 꼬리의 두 색이다.
class Ghosts:
	extends Node2D

	const TICK := 0.05 ## 잔상을 하나 남기는 간격(초)
	const LIFE := 0.25
	const STEP := 3.0 ## 이만큼은 움직여야 새로 남긴다.
	const RINGS := [[5.0, 0.12], [3.0, 1.0]] ## 테두리 발광의 [몸에서 떨어진 거리, 진하기]. 옅은 바깥부터
	const JUMP := 120.0 ## 웨이브마다 자리를 옮길 때는 이어 남기지 않는다.

	var _tail: Tail
	var _person: Player
	var _id := 0
	var _time := 0.0
	var _wait := 0.0
	var _list: Array[Dictionary] = [] ## 남긴 잔상 {at, age, sprites}. sprites는 [그림, 놓을 곳, 그림에서 쓸 곳]들

	func _init(tail: Tail, person: Player, id: int) -> void:
		_tail = tail
		_person = person
		_id = id
		show_behind_parent = true
		material = ShaderMaterial.new()
		(material as ShaderMaterial).shader = preload("res://scripts/net/tail_ghost.gdshader")

	func _process(delta: float) -> void:
		_time += delta
		modulate.a = _person.hero.modulate.a
		for ghost in _list:
			ghost.age += delta
		_list = _list.filter(func(ghost): return ghost.age < LIFE)
		_wait -= delta
		if _wait <= 0.0:
			_wait = TICK
			leave_one()
		queue_redraw()

	func leave_one() -> void:
		var last: Vector2 = _list[-1].at if not _list.is_empty() else Vector2.INF
		var gap := _person.position.distance_to(last)
		if gap > JUMP:
			_list.clear()
		if gap >= STEP and not _person.dead:
			_list.append({"at": _person.position, "age": 0.0, "sprites": _shapes()})

	## 지금 모습을 그리는 데 드는 것들. 자리는 발을 기준으로 한다.
	func _shapes() -> Array:
		var list := []
		for s: Sprite2D in _person.hero.parts():
			var cell := s.texture.get_size() / Vector2(s.hframes, s.vframes)
			var spot := Rect2(s.position + (s.offset - (cell / 2.0 if s.centered else Vector2.ZERO)) * s.scale, cell * s.scale)
			list.append([s.texture, spot, Rect2(Vector2(s.frame_coords) * cell, cell), s.flip_h])
		return list

	func _draw() -> void:
		var pair := _tail.look_of(_id)
		for ghost in _list:
			_draw_one(ghost.sprites, ghost.at - _person.position, 0.0, 0.6 * (1.0 - ghost.age / LIFE), pair)
		var shapes := _shapes()
		for ring: Array in RINGS:
			for i in 8:
				_draw_one(shapes, Vector2.from_angle(TAU * i / 8.0) * ring[0], _person.hero.rotation, ring[1] * (0.85 + 0.15 * sin(_time * 4.0)), pair)

	## 몸의 한가운데에서 위아래로 나눠 칠한다.
	func _draw_one(shapes: Array, at: Vector2, angle: float, alpha: float, pair: Array) -> void:
		var waist := -_person.hero.height() * _person.hero.scale.y / 2.0
		draw_set_transform(at.round(), angle, _person.hero.scale)
		for shape: Array in shapes:
			var spot: Rect2 = shape[1]
			var cell: Rect2 = shape[2]
			var part := clampf((waist - spot.position.y) / spot.size.y, 0.0, 1.0)
			for i in 2:
				var from := 0.0 if i == 0 else part
				var share := part if i == 0 else 1.0 - part
				var to := Rect2(spot.position + Vector2(0, spot.size.y * from), Vector2(-spot.size.x if shape[3] else spot.size.x, spot.size.y * share))
				draw_texture_rect_region(shape[0], to, Rect2(cell.position + Vector2(0, cell.size.y * from), Vector2(cell.size.x, cell.size.y * share)), Color(Tail.COLORS[pair[i]], alpha))
		draw_set_transform(Vector2.ZERO)


## 싸움터의 테두리와 바닥의 상자
class Field:
	extends Node2D

	var _tail: Tail

	func _init(tail: Tail) -> void:
		_tail = tail
		z_index = -4

	func _process(_delta: float) -> void:
		visible = _tail._area.has_area() and _tail.stage != DONE
		queue_redraw()

	func _draw() -> void:
		draw_rect(_tail._area.grow(400), Color(UiKit.NIGHT, 0.6), false, 800.0)
		draw_rect(_tail._area, Color(UiKit.EMBER, 0.8), false, 3.0)
		if _tail.box != Vector2.INF:
			draw_texture(BOX, _tail.box - Vector2(9, 12))


## 어둠 위에 그리는 것: 자를 수 있을 때의 키, 상자가 가리키는 화살표
class Marks:
	extends Node2D

	var _tail: Tail

	func _init(tail: Tail) -> void:
		_tail = tail

	func _process(_delta: float) -> void:
		visible = _tail.stage != DONE
		queue_redraw()

	func _draw() -> void:
		var coop := _tail._coop
		var near := _tail.within_reach()
		if near:
			_draw_key(coop.person(near).position + Vector2(6, 16), SaveData.key_name("item_skill"))
		if _tail.hint_left > 0.0 and coop.person(_tail.hint_id):
			var from := _tail._game.player.position + Vector2(0, -12)
			var way := from.direction_to(coop.person(_tail.hint_id).position + Vector2(0, -12))
			draw_set_transform(from + way * 34.0, way.angle(), Vector2.ONE * 1.6)
			draw_colored_polygon(FriendsView.ARROW_EDGE, UiKit.NIGHT)
			draw_colored_polygon(FriendsView.ARROW, Tail.COLORS[_tail.target_of(_tail.mine)])
			draw_set_transform(Vector2.ZERO)

	func _draw_key(at: Vector2, text: String) -> void:
		var wide := UiKit.BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		draw_set_transform(at.round(), 0.0, Vector2.ONE / Balance.BASE_ZOOM)
		var cap := Rect2(-roundf(wide / 2.0) - 9.0, -24, wide + 18.0, 32)
		draw_rect(cap.grow(3), UiKit.NIGHT)
		draw_rect(cap, UiKit.CREAM)
		draw_string(UiKit.BOLD, Vector2(roundf(-wide / 2.0), 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, UiKit.NIGHT)
		draw_set_transform(Vector2.ZERO)


## 위쪽의 순서표: 이번 판의 색들과 탈락한 색, 내 색(밝은 테두리)과 표적(붉은 테두리)
class Order:
	extends Control

	const CHIP := 28.0
	const GAP := 18.0

	var _tail: Tail

	func _init(tail: Tail) -> void:
		_tail = tail
		position = Vector2(640, 104)
		mouse_filter = MOUSE_FILTER_IGNORE

	func _process(_delta: float) -> void:
		visible = _tail.stage != DONE and not _tail._game.has_screen() and _tail._game.boss == null
		queue_redraw()

	func _draw() -> void:
		var is_out := _tail.is_out(Party.now.me())
		var target := _tail.target_of(_tail.mine) if not is_out else Tail.NONE
		var count := _tail.ring.size()
		var left := -(count * (CHIP + GAP) - GAP) / 2.0
		for i in count:
			var color: int = _tail.ring[i]
			var is_gone := color in _tail.gone
			var chip := Rect2(left + i * (CHIP + GAP), 0, CHIP, CHIP)
			if color == _tail.mine and not is_out:
				draw_rect(chip.grow(5), UiKit.CREAM)
			elif color == target:
				draw_rect(chip.grow(5), UiKit.HP)
			draw_rect(chip.grow(2), UiKit.NIGHT)
			draw_rect(chip, UiKit.ASH if is_gone else Tail.COLORS[color])
			if is_gone:
				draw_line(chip.position, chip.end, UiKit.NIGHT, 4.0)
			if i < count - 1:
				var tip := Vector2(chip.end.x + GAP / 2.0 + 4.0, CHIP / 2.0)
				draw_colored_polygon([tip, tip + Vector2(-7, -6), tip + Vector2(-7, 6)], UiKit.CREAM)
		var line := 60.0
		if _tail._game.player.dead and not is_out: # 기절에서 깰 때까지
			_write(Vector2(0, line), str(ceili(_tail.down_left)), UiKit.HP)
			line += 28.0
		if _tail.stage == FIGHT and _tail.is_last(_tail._game.wave) and _tail.last_time < Balance.TAIL_CALM: # 싸움터가 좁아지기 시작할 때까지
			_write(Vector2(0, line), UiKit.clock(ceili(Balance.TAIL_CALM - _tail.last_time)), UiKit.GOLD)

	func _write(at: Vector2, text: String, color: Color) -> void:
		var wide := UiKit.BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		at.x = roundf(at.x - wide / 2.0)
		draw_string_outline(UiKit.BOLD, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 8, UiKit.NIGHT)
		draw_string(UiKit.BOLD, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, color)

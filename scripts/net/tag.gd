class_name Tag
extends Duel
## 술래잡기. 몹도 공격도 없이, 구조물 사이로 달아난다. 술래에게 닿으면 술래가 되고, 술래였던 시간이 가장 짧은 사람이 이긴다.
## 누가 술래인지와 시간은 방장이 정해 알리고, 자리는 저마다 움직인다.

const TELL_TICK := 0.25

var its := {} ## 술래의 번호 -> 움직일 수 있을 때까지 남은 시간
var safe := {} ## 번호 -> 잡히지 않는 남은 시간
var times := {} ## 번호 -> 술래였던 시간. 새 술래가 멈춰 있는 동안은 세지 않는다.
var left := Balance.TAG_TIME
var dash_wait := 0.0 ## 다시 고속이동할 수 있을 때까지

var _area := Rect2()
var _tell_wait := 0.0
var _told := {} ## 방장이 마지막으로 알린 times. 그 뒤로는 저마다 세므로 조금씩 다를 수 있다.


func _ready() -> void:
	super()
	_game.player.run_pace = 0.0
	_coop.extra_columns = ["술래였던 시간"]
	_coop.listen("tag", func(from: int, args: Array):
		if from == 1 and not _coop.is_host() and stage != DONE:
			_take_news(args))
	_coop.listen("tag_over", func(from: int, args: Array):
		if from == 1 and args.size() == 1 and args[0] is Array:
			_end(args[0]))


func step(delta: float) -> void:
	super(delta)
	if stage in [READY, FIGHT] and _area.has_area():
		_keep_inside()
	for id: int in _coop.others:
		_coop.others[id].hero.modulate = _tint(id)
	_game.player.hero.modulate = _tint(Party.now.me())


func _tint(id: int) -> Color:
	return Color(1.0, 0.55, 0.5) if its.has(id) and stage != DONE else Color.WHITE


# --- 시작 ---

func _gap() -> float:
	return 90.0


func _call_text() -> String:
	return SaveData.key_text("SPACE로 고속이동")


func _spots(center: Vector2) -> Dictionary:
	var spots := {}
	var ids: Array = Party.now.members.keys()
	for i in ids.size():
		spots[ids[i]] = center + Vector2.from_angle(TAU * i / ids.size()) * _gap()
	return spots


## 무대로 막지 않고 거리를 그대로 둔다. 구조물은 거리에만 서 있다.
func _enter(cell: Vector2i, spots: Dictionary) -> void:
	stage = READY
	_count = Balance.DUEL_COUNT
	_game.enter_arena(Rect2i())
	_area = Rect2(Board.center(cell) - Balance.TAG_AREA / 2.0, Balance.TAG_AREA)
	var player := _game.player
	player.position = spots.get(Party.now.me(), Board.center(cell))
	_spot = _game.stand_at(player.position)
	player.position = _spot
	player.facing = Vector2.DOWN
	_game.add_child(Field.new(self))
	_game.add_over_dark(Marks.new(self))
	_game.show_match(Score.new(self), true)


func _start_fight() -> void:
	for id: int in Party.now.members:
		times[id] = 0.0
	_show_times()
	_game.show_banner("시작!", "")
	if _coop.is_host():
		_fill_its()
		_tell_news()
		check()


func _keep_inside() -> void:
	var area := _area.grow(-4)
	_game.player.position = _game.player.position.clamp(area.position, area.end)


# --- 달리기 ---

func _step_fight(delta: float) -> void:
	left = maxf(left - delta, 0.0)
	for list: Dictionary in [its, safe]:
		for id: int in list:
			list[id] = maxf(list[id] - delta, 0.0)
	for id: int in its:
		if its[id] <= 0.0:
			times[id] = times.get(id, 0.0) + delta
	_run(delta)
	if not _coop.is_host() or _verdict_wait > 0.0:
		return
	_catch()
	if left <= 0.0:
		_judge()
		return
	_tell_wait -= delta
	if _tell_wait <= 0.0:
		_tell_news()


func _run(delta: float) -> void:
	var player := _game.player
	var is_it := its.has(Party.now.me())
	var is_frozen: bool = is_it and its[Party.now.me()] > 0.0
	player.run_pace = 0.0 if is_frozen else Balance.TAG_IT_PACE if is_it else Balance.TAG_PACE
	dash_wait = maxf(dash_wait - delta, 0.0)
	if is_frozen:
		player.dash(Vector2.ZERO, 0.01)
	elif dash_wait <= 0.0 and not Fighter.is_busy and Input.is_action_just_pressed("attack"):
		dash_wait = Balance.TAG_DASH_WAIT
		player.dash(player.facing.normalized() * Balance.TAG_DASH, Balance.TAG_DASH_TIME, true)
		_game.effects.wave(player.position, 14.0, UiKit.CREAM)


# --- 방장 ---

## 술래의 수를 맞춘다. 모두가 술래가 되지는 않는다.
func _fill_its() -> void:
	var members: Array = Party.now.members.keys()
	var want := mini(2 if members.size() >= Balance.TAG_TWO else 1, members.size() - 1)
	while its.size() > maxi(want, 0):
		its.erase(its.keys()[-1])
	var free := members.filter(func(id): return not its.has(id))
	free.shuffle()
	while its.size() < want:
		its[free.pop_back()] = Balance.TAG_FREEZE


func _catch() -> void:
	for it: int in its.keys():
		if its[it] > 0.0:
			continue
		var hunter := _coop.person(it)
		for id: int in Party.now.members:
			var prey := _coop.person(id)
			if its.has(id) or safe.get(id, 0.0) > 0.0 or hunter == null or prey == null or hunter.position.distance_to(prey.position) > Balance.TAG_REACH:
				continue
			its.erase(it)
			its[id] = Balance.TAG_FREEZE
			safe[it] = Balance.TAG_SAFE
			_tell_news()
			break


func _tell_news() -> void:
	_tell_wait = TELL_TICK
	Party.now.tell("tag", [left, its, safe, times])
	_show_times()


func _take_news(args: Array) -> void:
	if args.size() != 4 or not args[0] is float or not args.slice(1).all(func(list): return list is Dictionary and list.values().all(func(time): return time is float)):
		return
	left = args[0]
	its = args[1]
	safe = args[2]
	times = args[3]
	_told = times.duplicate()
	_show_times()


func _show_times() -> void:
	for id: int in Party.now.members:
		_coop.extra_scores[id] = ["%.1f초" % times.get(id, 0.0)]
	_coop.results_changed.emit()


## 팀이 없으므로 한 사람을 한 팀으로 센다.
func _teams() -> Array:
	return Party.now.members.keys()


func leave(id: int) -> void:
	for list: Dictionary in [its, safe, times]:
		list.erase(id)
	if _coop.is_host() and stage == FIGHT and Party.now.size() > 1:
		_fill_its()
		_tell_news()
	check()


func _judge() -> void:
	var best := _least(_teams())
	_tell_news()
	Party.now.tell("tag_over", [best])
	_end(best)


## 술래였던 시간이 가장 짧은 사람들
func _least(ids: Array) -> Array:
	var least: float = ids.map(func(id): return times.get(id, 0.0)).min()
	return ids.filter(func(id): return times.get(id, 0.0) - least < 0.05)


## 방장이 마지막으로 알린 시간으로 정하므로 남은 사람 모두가 같은 결과를 본다.
func settle() -> bool:
	if stage != FIGHT or _told.is_empty():
		return false
	times = _told
	_show_times()
	is_cut = true
	_end(_least(_teams().filter(func(id): return id != 1)))
	return true


func _end(best: Array) -> void:
	if stage == DONE:
		return
	stage = DONE
	_game.player.run_pace = 0.0
	_coop.is_over = true
	var names := ", ".join(best.slice(0, 3).map(func(id): return Party.now.title(id))) + (" 외 %d명" % (best.size() - 3) if best.size() > 3 else "")
	_game.end_party(("승리: %s" if Party.now.me() in best else "이긴 사람: %s") % names)


## 뛰어다닐 수 있는 곳의 테두리와, 술래와 잡히지 않는 사람의 발밑
class Field:
	extends Node2D

	var _tag: Tag

	func _init(tag: Tag) -> void:
		_tag = tag
		z_index = -4

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		draw_rect(_tag._area.grow(400), Color(UiKit.NIGHT, 0.6), false, 800.0)
		draw_rect(_tag._area, Color(UiKit.EMBER, 0.8), false, 3.0)
		if _tag.stage == DONE:
			return
		for id: int in Party.now.members:
			var one := _tag._coop.person(id)
			if one == null:
				continue
			if _tag.its.has(id):
				_ring(one.position, 13.0 + 2.0 * sin(Time.get_ticks_msec() * 0.01), UiKit.HP)
			elif _tag.safe.get(id, 0.0) > 0.0:
				_ring(one.position, 12.0, Color(UiKit.CREAM, 0.8))

	func _ring(at: Vector2, radius: float, color: Color) -> void:
		draw_set_transform(at, 0.0, Vector2(1.0, 0.5))
		draw_circle(Vector2.ZERO, radius, Color(color, 0.35))
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, color, 2.0)
		draw_set_transform(Vector2.ZERO)


## 어둠 위에 그리는 술래의 표시와, 내 고속이동이 돌아오는 막대
class Marks:
	extends Node2D

	const BAR := Vector2(22, 3)

	var _tag: Tag

	func _init(tag: Tag) -> void:
		_tag = tag

	func _process(_delta: float) -> void:
		visible = _tag.stage != DONE
		queue_redraw()

	func _draw() -> void:
		var view := _tag._coop.friends_view()
		view.marks.clear()
		for id: int in _tag.its:
			var one := _tag._coop.person(id)
			view.marks[id] = "술래 "
			if one and not view.arrows.has(id):
				_write(one.position + Vector2(0, -26.0 - one.hero.height()), "술래" if _tag.its[id] <= 0.0 else "술래 %d" % ceili(_tag.its[id]))
		if _tag.dash_wait > 0.0:
			var from := (_tag._game.player.position + Vector2(-BAR.x / 2.0, 7)).round()
			draw_rect(Rect2(from, BAR).grow(1), UiKit.NIGHT)
			draw_rect(Rect2(from, Vector2(BAR.x * (1.0 - _tag.dash_wait / Balance.TAG_DASH_WAIT), BAR.y)), UiKit.GOLD)

	func _write(at: Vector2, text: String) -> void:
		var wide := UiKit.BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		draw_set_transform(at, 0.0, Vector2.ONE / Balance.BASE_ZOOM)
		draw_string_outline(UiKit.BOLD, Vector2(roundf(-wide / 2.0), 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 8, UiKit.NIGHT)
		draw_string(UiKit.BOLD, Vector2(roundf(-wide / 2.0), 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, UiKit.HP)
		draw_set_transform(Vector2.ZERO)


## 위쪽의 남은 시간과 내가 술래였던 시간
class Score:
	extends Control

	var _tag: Tag

	func _init(tag: Tag) -> void:
		_tag = tag
		position = Vector2(640, 14)
		mouse_filter = MOUSE_FILTER_IGNORE

	func _process(_delta: float) -> void:
		visible = _tag.stage != DONE and not _tag._game.has_screen()
		queue_redraw()

	func _draw() -> void:
		var me := Party.now.me()
		_write(26.0, UiKit.clock(ceili(_tag.left)), 32, UiKit.CREAM)
		_write(54.0, "내가 술래!" if _tag.its.has(me) else "술래: " + ", ".join(_tag.its.keys().map(func(id): return Party.now.title(id))) if not _tag.its.is_empty() else "", 24, UiKit.HP)
		_write(80.0, "술래였던 시간 %d초" % int(_tag.times.get(me, 0.0)), 24, UiKit.MUTED)

	func _write(y: float, text: String, size: int, color: Color) -> void:
		var wide := UiKit.BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var at := Vector2(roundf(-wide / 2.0), y)
		draw_string_outline(UiKit.BOLD, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 8, UiKit.NIGHT)
		draw_string(UiKit.BOLD, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

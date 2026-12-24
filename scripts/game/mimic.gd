class_name Mimic
extends RefCounted
## 플레이어의 공격을 지켜보다가, 아무도 맞히지 못한 것을 그 모양과 연출 그대로 베껴 둔다. 보스 공운루가 되돌려 쓴다.
## 공격 하나는 begin()과 finish() 사이에 Game.targets_in()으로 찾은 자리와 Effects가 그린 연출로 이루어진다.

signal copied(move: Dictionary) ## {id, title, icon, ratio, stand, hits: [{age, outline}], looks}

signal missed ## 공격이 아무도 맞히지 못했다. 이미 베낀 공격이어도 알린다.

const CELL := 4.0 ## 자리를 이만한 칸으로 나누어 베낀다.
const SPAN := 240.0 ## 플레이어에게서 이만큼까지 베낀다.
const STRIKE_WAIT := 0.6 ## 공격이 빗나갔는지 정할 때까지 기다리는 시간(초)
const SKILL_WAIT := 1.6
const SAME_HIT := 0.08 ## 이 시간 안에 찾은 자리들은 한 번에 때린 것으로 본다.
const MAX_HITS := 4

const STRIKE_QUIET := 0.2 ## 베끼지 않을 때: 마지막으로 닿은 자리에서 이만큼 잠잠하면 끝난 공격으로 보고 곧바로 알린다.
const SKILL_QUIET := 0.55

var is_on := false
var is_copying := true ## 거짓이면 베끼지 않고 빗나간 것만 알린다.

var _known: Array[String] = [] ## 이미 베낀 공격. 같은 것은 한 번만 베낀다.
var _open: Array[Dictionary] = [] ## 빗나갔는지 아직 모르는 공격들
var _now := {} ## 지금 나가고 있는 공격
var _frame := -1 ## _now가 정해진 프레임. 지난 프레임의 것은 끝난 것으로 본다.


func start(copies := true) -> void:
	is_on = true
	is_copying = copies
	_known.clear()
	_open.clear()
	_now = {}


func stop() -> void:
	is_on = false
	_open.clear()
	_now = {}


## 공격이 나가기 직전에 부른다. ratio는 베낀 뒤의 피해(보스 공격력의 배수).
func begin(id: String, title: String, icon: String, ratio: float, is_strike: bool, player: Player) -> void:
	_now = {}
	if not is_on or _open.any(func(move): return move.id == id):
		return
	resume({"id": id, "title": title, "icon": icon, "ratio": ratio, "from": player.position, "turn": player.facing.angle(),
		"age": 0.0, "wait": STRIKE_WAIT if is_strike else SKILL_WAIT, "quiet": STRIKE_QUIET if is_strike else SKILL_QUIET, "landed": false, "paid": false, "marks": [], "looks": []})
	_open.append(_now)


func finish() -> void:
	_now = {}


## 지금 나가고 있는 공격. 잠시 멈췄다 이어지는 스킬은 이것을 들고 있다가 resume()으로 돌려준다.
func current() -> Dictionary:
	return _now if _frame == Engine.get_process_frames() else {}


func resume(move: Dictionary) -> void:
	_now = move
	_frame = Engine.get_process_frames()


## 공격이 닿는 자리. is_hit은 그 위치가 맞는 곳인지 알려준다.
func mark(is_hit: Callable) -> void:
	var move := current()
	if not move.is_empty():
		move.marks.append({"age": move.age, "test": is_hit})


## 공격의 연출
func draw(s: Sprite2D, time: float) -> void:
	var move := current()
	if not move.is_empty():
		move.looks.append({"age": move.age, "time": time, "texture": s.texture, "frames": s.hframes, "offset": s.offset, "scale": s.scale, "flip": s.flip_v,
			"at": (s.position - move.from).rotated(-move.turn), "turn": s.rotation - move.turn if s.rotation != 0.0 else NAN})


## 공격이 맞았다. id를 모르면 나간 것 모두를 맞은 것으로 본다.
func land(id := "") -> void:
	for move in _open:
		if id.is_empty() or move.id == id:
			move.landed = true


## 흘려낸 공격은 곧바로 베낀다. is_paid면 이미 되돌려받았으므로 빗나간 벌을 또 주지 않는다.
func hurry(id: String, is_paid := false) -> void:
	for move in _open:
		if move.id == id:
			move.paid = move.paid or is_paid
			move.wait = minf(move.wait, move.age + SAME_HIT)


func step(delta: float) -> void:
	for move in _open:
		move.age += delta
	for move in _open.filter(func(m): return m.age >= m.wait or (not is_copying and _is_quiet(m))):
		_open.erase(move)
		if not move.landed and not move.marks.is_empty():
			if is_copying and move.id not in _known:
				_copy(move)
			if not move.paid:
				missed.emit()


## 더 닿을 자리가 없는 공격인지
func _is_quiet(move: Dictionary) -> bool:
	return not move.marks.is_empty() and move.age - move.marks[-1].age >= move.quiet


func _copy(move: Dictionary) -> void:
	var hits: Array[Dictionary] = []
	for group in _groups(move.marks):
		var outline := _trace(move, group)
		if not outline.is_empty():
			hits.append({"age": group[0].age, "outline": outline})
	if hits.is_empty():
		return
	_known.append(move.id)
	var stand := _reach(hits[0].outline)
	copied.emit({"id": move.id, "title": move.title, "icon": move.icon, "ratio": move.ratio / sqrt(hits.size()), "stand": stand, "hits": hits, "looks": move.looks})


func _groups(marks: Array) -> Array[Array]:
	var groups: Array[Array] = []
	for item in marks:
		if groups.is_empty() or item.age - groups[-1][0].age > SAME_HIT:
			if groups.size() == MAX_HITS:
				break
			groups.append([])
		groups[-1].append(item)
	return groups


## 맞는 자리의 윤곽선들. 플레이어가 오른쪽을 보고 원점에 섰을 때의 위치로 적는다.
func _trace(move: Dictionary, marks: Array) -> Array[PackedVector2Array]:
	var side := int(SPAN * 2.0 / CELL)
	var cells := BitMap.new()
	cells.create(Vector2i(side, side))
	for y in side:
		for x in side:
			var at := Vector2(x + 0.5, y + 0.5) * CELL - Vector2.ONE * SPAN
			var spot: Vector2 = move.from + Vector2(0, -9) + at.rotated(move.turn)
			for item in marks:
				if item.test.call(spot):
					cells.set_bit(x, y, true)
					break
	var outlines: Array[PackedVector2Array] = []
	for polygon in cells.opaque_to_polygons(Rect2i(0, 0, side, side), 1.4):
		var outline := PackedVector2Array()
		for point in polygon:
			outline.append(point * CELL - Vector2.ONE * SPAN)
		outlines.append(outline)
	return outlines


## 정면으로 맞히려면 상대와 얼마나 떨어져야 하는지
func _reach(outline: Array[PackedVector2Array]) -> float:
	var near := -1.0
	var far := 0.0
	for i in int(SPAN / CELL):
		var at := Vector2(i * CELL, 0)
		if outline.any(func(points): return Geometry2D.is_point_in_polygon(at, points)):
			near = at.x if near < 0.0 else near
			far = at.x
	return clampf(lerpf(maxf(near, 0.0), far, 0.55), 18.0, 110.0)

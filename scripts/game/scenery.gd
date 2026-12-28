class_name Scenery
extends RefCounted
## 테마의 서 있는 구조물들. 캐릭터들 사이에 세워 앞뒤를 가리고, 밑동으로는 지나가지 못하게 한다.
## 몹은 밑동에 막히면 모서리를 돌아서 온다.

const BODY := Vector2(6, 3) ## 밑동을 이만큼 넓혀 몸이 파고들지 않게 한다.
const NARROW := 18.0 ## 이보다 좁은 틈은 막아 버린다. 몹이 끼지 않게 한다.
const JUMP := 48.0 ## 한 번에 이보다 멀리 움직였으면 뛰어넘거나 순간이동한 것이다.
const GRID := 64.0
const STRIDE := 12.0
const EDGE := 4.0 ## 무대의 벽에서 이만큼 떨어져 멈춘다.
const TURNS := 8 ## 구조물마다 이만큼의 프레임에 한 번씩 비쳐 보일지 살핀다.
const SPARE := 100 ## 계속 휘두르는 공격에 매 프레임 다치지 않게 하는 시간(ms)
const SAMPLES: Array[Vector2] = [Vector2(0.5, 0.15), Vector2(0.2, 0.4), Vector2(0.8, 0.4), Vector2(0.5, 0.65), Vector2(0.2, 0.9), Vector2(0.8, 0.9)]

signal struck(name: Vector3i, amount: float, by_iron: bool) ## 참가자: 내 공격이 구조물에 닿았다. 얼마나 다쳤는지는 방장이 정한다.
signal worn(name: Vector3i, total: float) ## 구조물이 다쳤다. total은 지금까지 다친 양
signal crushed(name: Vector3i) ## 때려서 부순 구조물. 함께 떨어지는 줄은 세지 않는다.
signal fell(at: Vector2, wide: float) ## 구조물이 부서졌다.

var broken := {} ## 부서진 구조물의 이름
var is_told := false ## 다인전의 참가자: 부서지고 다친 상태를 방장에게서 듣는다.
var worn_out := {} ## 구조물의 이름 -> 지금까지 다친 양

var _actors: Node2D
var _backdrop: Backdrop
var _blocks := {} ## 구역 -> {props: Standee들, boxes: 밑동들}
var _grid := {} ## GRID 크기의 칸 -> 거기 걸친 밑동들
var _soft_grid := {} ## 철제 구조물을 뺀 _grid. 철을 다루는 사람에게 쓴다.
var _stage := Rect2() ## 보스전의 무대. 이 밖으로는 밀어내지 않는다.
var _looks := {} ## 종류 -> 그림이 차지하는 자리
var _pictures := {} ## 종류 -> 금을 그을 때 보는 그림
var _detours := {} ## 돌아가는 중인 것의 번호 -> [밑동, 향하는 모서리]
var _glides := {} ## 돌진하며 미끄러지는 중인 것의 번호 -> [돌진하는 방향, 정면으로 막혔을 때 고른 쪽]
var _turn := 0
var _spared := {} ## 구조물의 이름 -> 다시 다칠 수 있는 때(ms)


func _init(actors: Node2D) -> void:
	_actors = actors


## 테마의 구조물을 세운다. backdrop이 null이면 모두 치운다. stage는 보스전의 무대
func show(backdrop: Backdrop, stage := Rect2()) -> void:
	_stage = stage
	for block: Vector2i in _blocks:
		_clear(_blocks[block])
	_blocks.clear()
	_grid.clear()
	_soft_grid.clear()
	_looks.clear()
	_pictures.clear()
	_detours.clear()
	_glides.clear()
	_backdrop = backdrop
	if _backdrop:
		_backdrop.broken = broken


func _clear(place: Dictionary) -> void:
	for node: Node2D in place.props + place.rubble:
		node.visible = false # 사라지기 전에 한 번 더 그려지지 않게 한다. 배경은 그림을 이미 놓았다.
		node.queue_free()


## 사람들의 둘레에 구조물을 세우고, 멀어진 것은 치운다.
func follow(centers: Array[Vector2]) -> void:
	if _backdrop == null:
		return
	var wanted := {}
	for center in centers:
		var here := Vector2i((center / Backdrop.BLOCK).floor())
		for y in range(-1, 2):
			for x in range(-1, 2):
				wanted[here + Vector2i(x, y)] = true
	var is_changed := false
	for block: Vector2i in _blocks.keys():
		if not wanted.has(block):
			_clear(_blocks[block])
			_blocks.erase(block)
			is_changed = true
	for block: Vector2i in wanted:
		if not _blocks.has(block):
			_blocks[block] = _raise(block)
			is_changed = true
	if is_changed:
		_lay_grid()


func _raise(block: Vector2i) -> Dictionary:
	var props: Array[Standee] = []
	var rubble: Array[Rubble] = []
	for item in _backdrop.raised(block):
		if not _looks.has(item[0]):
			_looks[item[0]] = _backdrop.look_rect(item[0])
		if _backdrop.is_broken(item[0], item[1]):
			_leave_rubble(rubble, item[0], item[1], true)
			continue
		var prop := Standee.new(_backdrop, item[0], item[1])
		prop.is_solid = item.size() < 3
		prop.look = Rect2(_looks[prop.kind].position + prop.position, _looks[prop.kind].size)
		_actors.add_child(prop)
		props.append(prop)
		var name := Backdrop.key(prop.kind, prop.position)
		if worn_out.has(name):
			prop.hurt(worn_out[name] / _backdrop.toughness[prop.kind], _picture(prop.kind))
	return {"props": props, "rubble": rubble}


## 부서진 자리에 잔해를 남긴다. 줄이나 전선처럼 그림이 따로 없는 것은 사라지기만 한다.
func _leave_rubble(list: Array, kind: int, at: Vector2, is_settled: bool) -> void:
	if not _backdrop.toughness.has(kind):
		return
	var cell := _backdrop.cell
	var rubble := Rubble.new(_backdrop.sheet, Rect2(Vector2(kind * cell.x, 0), cell), -Vector2(cell.x / 2.0, cell.y - 4.0), _looks[kind], at, is_settled)
	list.append(rubble)
	_actors.add_child(rubble)


## 테마가 바뀌면 모두 새로 선다. list는 저장해 둔, 부서진 것들
func mend(list := [], hurts := {}) -> void:
	broken.clear()
	worn_out.clear()
	_spared.clear()
	for name: Vector3i in list:
		broken[name] = true
	worn_out.assign(hurts)


## 공격이 닿은 구조물을 다치게 한다. amount는 이번 공격의 피해를 돌려주는 함수, by_iron이면 철제 구조물은 한 번에 부서진다.
func strike(is_hit: Callable, amount: Callable, by_iron := false) -> void:
	if _backdrop == null:
		return
	var now := Time.get_ticks_msec()
	for block: Vector2i in _blocks:
		for prop: Standee in _blocks[block].props.duplicate():
			var name := Backdrop.key(prop.kind, prop.position)
			if not prop.is_solid or not _backdrop.toughness.has(prop.kind) or _spared.get(name, 0) > now or not _touch_points(prop).any(is_hit):
				continue
			_spared[name] = now + SPARE
			var damage: float = amount.call()
			if is_told:
				prop.shiver()
				struck.emit(name, damage, by_iron)
			else:
				wear(name, damage, by_iron)


## 공격이 닿았는지 볼 자리: 밑동의 가운데와 양옆, 조금 위
func _touch_points(prop: Standee) -> Array[Vector2]:
	var points: Array[Vector2] = [prop.position + Vector2(0, -7)]
	for box: Rect2 in _backdrop.bases.get(prop.kind, []):
		var middle := prop.position + box.get_center()
		points.append_array([middle, middle + Vector2(box.size.x * 0.4, 0), middle - Vector2(box.size.x * 0.4, 0)])
	return points


## 구조물이 amount만큼 다친다. 다인전에서는 방장만 부르고, 참가자가 때린 것도 여기로 온다.
func wear(name: Vector3i, amount: float, by_iron := false) -> void:
	if _backdrop == null or broken.has(name) or not _backdrop.toughness.has(name.z):
		return
	if by_iron and name.z in _backdrop.irons:
		amount = _backdrop.toughness[name.z]
	settle(name, worn_out.get(name, 0.0) + amount)
	worn.emit(name, worn_out[name])


## 지금까지 다친 양을 total로 맞춘다. 참가자는 방장이 알려 준 양으로 맞추므로, 두 번 들어도 같다.
func settle(name: Vector3i, total: float) -> void:
	if _backdrop == null or broken.has(name) or not _backdrop.toughness.has(name.z) or total <= worn_out.get(name, 0.0):
		return
	worn_out[name] = total
	if worn_out[name] < _backdrop.toughness[name.z]:
		var prop := _find(name)
		if prop:
			prop.hurt(worn_out[name] / _backdrop.toughness[name.z], _picture(name.z))
			prop.shiver()
		return
	_break(name)
	crushed.emit(name)
	for other in _backdrop.hangs_on(name.z, Vector2(name.x, name.y)):
		_break(other)
	_lay_grid()


## 금을 그을 때 보는 그림. 처음 다친 종류만 꺼내 둔다.
func _picture(kind: int) -> Image:
	if not _pictures.has(kind):
		var look: Rect2 = _looks[kind]
		var cell := _backdrop.cell
		_pictures[kind] = _backdrop.sheet.get_image().get_region(Rect2i(look.position + Vector2(kind * cell.x + cell.x / 2.0, cell.y - 4.0), look.size))
	return _pictures[kind]


func _break(name: Vector3i) -> void:
	broken[name] = true
	for block: Vector2i in _blocks:
		for prop: Standee in _blocks[block].props:
			if Backdrop.key(prop.kind, prop.position) == name:
				_blocks[block].props.erase(prop)
				_leave_rubble(_blocks[block].rubble, prop.kind, prop.position, false)
				fell.emit(prop.position, prop.look.size.x)
				prop.queue_free()
				return


func _find(name: Vector3i) -> Standee:
	for block: Vector2i in _blocks:
		for prop: Standee in _blocks[block].props:
			if Backdrop.key(prop.kind, prop.position) == name:
				return prop
	return null


func _lay_grid() -> void:
	var boxes: Array[Rect2] = []
	var soft: Array[Rect2] = []
	for block: Vector2i in _blocks:
		for prop: Standee in _blocks[block].props:
			for box: Rect2 in _backdrop.bases.get(prop.kind, []) if prop.is_solid else []:
				var wide := Rect2(box.position + prop.position, box.size).grow_individual(BODY.x, BODY.y, BODY.x, BODY.y)
				boxes.append(wide)
				if prop.kind not in _backdrop.irons:
					soft.append(wide)
	_fill(_grid, _joined(boxes))
	_fill(_soft_grid, _joined(soft))


static func _fill(grid: Dictionary, boxes: Array[Rect2]) -> void:
	grid.clear()
	for box in boxes:
		var from := Vector2i((box.position / GRID).floor())
		var to := Vector2i((box.end / GRID).floor())
		for y in range(from.y, to.y + 1):
			for x in range(from.x, to.x + 1):
				if not grid.has(Vector2i(x, y)):
					grid[Vector2i(x, y)] = []
				grid[Vector2i(x, y)].append(box)


## 사이가 너무 좁은 밑동은 하나로 잇는다.
static func _joined(boxes: Array[Rect2]) -> Array[Rect2]:
	var list := boxes.duplicate()
	var i := 0
	while i < list.size():
		var found := -1
		for j in range(i + 1, list.size()):
			if list[i].grow((NARROW - BODY.x * 2.0) / 2.0).intersects(list[j].grow((NARROW - BODY.x * 2.0) / 2.0)):
				found = j
				break
		if found < 0:
			i += 1
			continue
		list[i] = list[i].merge(list[found])
		list.remove_at(found)
		i = 0
	return list


func _boxes_at(at: Vector2, is_iron := false) -> Array:
	return (_soft_grid if is_iron else _grid).get(Vector2i((at / GRID).floor()), [])


## 밑동 안인지
func covers(at: Vector2) -> bool:
	return _boxes_at(at).any(func(box): return box.has_point(at))


## 밑동 안이면 가장 가까운 바깥으로 옮긴 자리. is_iron이면 철제 구조물은 없는 것으로 친다.
func push_out(at: Vector2, is_iron := false) -> Vector2:
	for box: Rect2 in _boxes_at(at, is_iron):
		if box.has_point(at):
			var gaps: Array[float] = [at.x - box.position.x, box.end.x - at.x, at.y - box.position.y, box.end.y - at.y]
			if _stage.has_area(): # 무대의 벽 쪽으로는 밀어내지 않는다.
				var outside: Array[bool] = [box.position.x <= _stage.position.x, box.end.x >= _stage.end.x, box.position.y <= _stage.position.y, box.end.y >= _stage.end.y]
				for i in 4:
					if outside[i]:
						gaps[i] = INF
			match gaps.find(gaps.min()):
				0: at.x = box.position.x - 0.1
				1: at.x = box.end.x + 0.1
				2: at.y = box.position.y - 0.1
				3: at.y = box.end.y + 0.1
	return at


## before에서 after로 가는 길을 막는 밑동. 없으면 빈 자리
func _wall(before: Vector2, after: Vector2, is_iron := false) -> Rect2:
	for box: Rect2 in _boxes_at(after, is_iron) + _boxes_at(before, is_iron):
		if not box.has_point(before) and (box.has_point(after) or _crosses(box, before, after)):
			return box
	return Rect2()


static func _crosses(box: Rect2, from: Vector2, to: Vector2) -> bool:
	return AABB(Vector3(box.position.x, box.position.y, -1), Vector3(box.size.x, box.size.y, 2)).intersects_segment(Vector3(from.x, from.y, 0), Vector3(to.x, to.y, 0)) != null


## 막히면 밑동을 따라 미끄러진 자리
func slide(before: Vector2, after: Vector2, is_iron := false) -> Vector2:
	if _grid.is_empty():
		return after
	if before.distance_to(after) <= JUMP and _wall(before, after, is_iron).has_area():
		if not _wall(before, Vector2(after.x, before.y), is_iron).has_area():
			after = Vector2(after.x, before.y)
		elif not _wall(before, Vector2(before.x, after.y), is_iron).has_area():
			after = Vector2(before.x, after.y)
		else:
			after = before
	return push_out(after, is_iron)


## 돌진처럼 한 번에 멀리 가도 사이의 밑동을 건너뛰지 않는다.
func march(before: Vector2, after: Vector2, is_iron := false) -> Vector2:
	var count := maxi(ceili(before.distance_to(after) / STRIDE), 1)
	var step := (after - before) / count
	for i in count:
		before = slide(before, before + step, is_iron)
	return before


## 막히면 모서리를 돌아 goal로 가는 자리. who는 돌아가는 길을 기억해 둘 번호
func go_round(who: int, before: Vector2, after: Vector2, goal: Vector2) -> Vector2:
	_glides.erase(who)
	if _grid.is_empty():
		return after
	var length := before.distance_to(after)
	if length < 0.01 or length > JUMP:
		if length > JUMP:
			_detours.erase(who)
		return push_out(after)
	goal = push_out(goal) # 린은 철제 구조물 속에도 서 있을 수 있다.
	var way: Array = _detours.get(who, [])
	if not way.is_empty() and before.distance_to(way[1]) > 0.05: # 모서리에 닿을 때까지는 가던 길을 간다.
		return push_out(before.move_toward(way[1], length))
	var wall: Rect2 = _wall(before, after) if way.is_empty() else way[0]
	if not wall.has_area() or not way.is_empty() and not _crosses(wall, before, goal):
		_detours.erase(who)
		return slide(before, after)
	_detours[who] = [wall, _corner(wall, before, goal, _stage)]
	return push_out(before.move_toward(_detours[who][1], length))


## 모서리를 돌아가는 중인지
func is_rounding(who: int) -> bool:
	return _detours.has(who)


## 돌아가던 길을 잊는다.
func forget(who: int) -> void:
	_detours.erase(who)
	_glides.erase(who)


## way로 돌진하다 막히면 밑동의 면을 타고 미끄러져 돌진을 이어 간 자리. 모서리를 지나면 다시 way로 간다.
## 정면으로 막히면 aim 쪽을 골라, 돌진이 끝날 때까지 바꾸지 않는다. 간 거리는 before에서 after까지보다 길지 않다.
func glide(who: int, before: Vector2, after: Vector2, way: Vector2, aim := Vector2.ZERO, is_iron := false) -> Vector2:
	_detours.erase(who)
	var left := before.distance_to(after)
	if _grid.is_empty() or left < 0.01 or (after - before).dot(way) <= 0.0:
		return march(before, after, is_iron)
	way = way.normalized()
	var kept: Array = _glides.get(who, [])
	if kept.is_empty() or way.dot(kept[0]) < 0.99:
		kept = [way, Vector2.ZERO]
		_glides[who] = kept
	var go := (after - before) / left
	var at := push_out(before, is_iron)
	for i in Balance.GLIDE_TURNS:
		if left < 0.01:
			break
		var met := _meet(at, at + go * left, is_iron)
		if met.is_empty():
			at += go * left
			break
		left -= at.distance_to(met[1])
		at = met[1]
		var wall: Rect2 = met[0]
		var along: int = 1 - met[2] # 미끄러지는 축
		var side := _pick_side(kept, along, wall, at, aim)
		var room := _stage.grow(-EDGE)
		var is_shut := _stage.has_area() and (wall.end[along] >= room.end[along] if side > 0.0 else wall.position[along] <= room.position[along])
		if is_shut and absf(way[along]) < Balance.GLIDE_BACK: # 그쪽은 무대의 벽에 막혀 있다.
			side = -side
			kept[1][along] = side
			is_shut = false
		var rate := maxf(absf(go[along]), Balance.GLIDE_LEAST)
		var to := at
		to[along] = move_toward(at[along], wall.end[along] + 0.1 if side > 0.0 else wall.position[along] - 0.1, left * rate)
		if is_shut:
			to[along] = clampf(to[along], room.position[along], room.end[along])
		var stop := _meet(at, to, is_iron)
		if not stop.is_empty(): # 다른 구조물과의 구석에 몰렸다.
			at = stop[1]
			break
		left -= at.distance_to(to) / rate
		at = to
		if is_shut and (at[along] <= room.position[along] or at[along] >= room.end[along]):
			break
	return push_out(at, is_iron)


## along 축에서 어느 쪽으로 미끄러질지. 비스듬하면 돌진하는 쪽, 정면이면 노리는 쪽, 그것도 정면이면 가까운 모서리 쪽
static func _pick_side(kept: Array, along: int, wall: Rect2, at: Vector2, aim: Vector2) -> float:
	if absf(kept[0][along]) > Balance.GLIDE_FRONT:
		return signf(kept[0][along])
	if kept[1][along] == 0.0:
		kept[1][along] = signf(aim[along]) if absf(aim[along]) > absf(aim[1 - along]) * Balance.GLIDE_FRONT else 1.0 if at[along] > wall.get_center()[along] else -1.0
	return kept[1][along]


## from에서 to로 곧게 갈 때 처음 닿는 밑동. [밑동, 닿기 바로 앞의 자리, 막힌 축]. 없으면 빈 배열
func _meet(from: Vector2, to: Vector2, is_iron := false) -> Array:
	var grid := _soft_grid if is_iron else _grid
	var road := to - from
	var first := Vector2i((from.min(to) / GRID).floor())
	var last := Vector2i((from.max(to) / GRID).floor())
	var soonest := INF
	var met := []
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			for box: Rect2 in grid.get(Vector2i(x, y), []):
				if box.has_point(from):
					continue
				var enter := -INF
				var leave := 1.0
				var axis := 0
				for i in 2:
					if absf(road[i]) < 0.0001:
						if from[i] <= box.position[i] or from[i] >= box.end[i]:
							leave = -INF
						continue
					var near := ((box.position[i] if road[i] > 0.0 else box.end[i]) - from[i]) / road[i]
					if near > enter:
						enter = near
						axis = i
					leave = minf(leave, ((box.end[i] if road[i] > 0.0 else box.position[i]) - from[i]) / road[i])
				if enter < 0.0 or enter >= leave or enter >= soonest:
					continue
				soonest = enter
				var at := from + road * enter
				at[axis] = box.position[axis] - 0.1 if road[axis] > 0.0 else box.end[axis] + 0.1
				met = [box, at, axis]
	return met


## 돌아가는 길이 가장 짧은 모서리
static func _corner(wall: Rect2, from: Vector2, goal: Vector2, stage: Rect2) -> Vector2:
	var room := wall.grow(1.0)
	var corners: Array[Vector2] = [room.position, Vector2(room.end.x, room.position.y), room.end, Vector2(room.position.x, room.end.y)]
	var best := corners[0]
	var shortest := INF
	for i in 4:
		var corner := corners[i]
		if from.distance_to(corner) < 2.0 or stage.has_area() and not stage.has_point(corner) or _crosses(wall, from, corner):
			continue
		var left := corner.distance_to(goal)
		if _crosses(wall, corner, goal):
			left = INF
			for next: Vector2 in [corners[(i + 1) % 4], corners[(i + 3) % 4]]:
				left = minf(left, corner.distance_to(next) + next.distance_to(goal))
		if from.distance_to(corner) + left < shortest:
			shortest = from.distance_to(corner) + left
			best = corner
	return best


## 뒤에 사람이나 몹이 있거나 공격 예고를 가린 구조물은 비쳐 보이게 한다.
func veil(eye: Vector2, bodies: Array[Vector2], danger: Danger) -> void:
	if _backdrop == null:
		return
	_turn = (_turn + 1) % TURNS
	var is_busy := danger.is_busy()
	var i := 0
	for block: Vector2i in _blocks:
		for prop: Standee in _blocks[block].props:
			i += 1
			if i % TURNS != _turn or not prop.look.has_area() or not prop.look.grow(400.0).has_point(eye):
				continue
			var behind := Rect2(prop.look.position + Vector2(0, 8), Vector2(prop.look.size.x, prop.position.y - prop.look.position.y - 8.0))
			prop.is_veiled = bodies.any(behind.has_point) or is_busy and _hides(prop.look, danger)


static func _hides(look: Rect2, danger: Danger) -> bool:
	for part in SAMPLES:
		if danger.threatens(look.position + look.size * part):
			return true
	return false

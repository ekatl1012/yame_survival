class_name TossedItems
extends Node2D
## 다인전에서 던진 아이템. 모두의 바닥에 보이고, 누가 주웠는지는 방장이 먼저 온 순서로 정한다.
## 줍고 싶은 사람은 방장에게 묻기만 하고, 방장이 알려 준 뒤에야 가방에 넣는다. 그래서 두 개가 되거나 사라지지 않는다.

const HAND := Vector2(0, -14) ## 손이 있는 자리
const BODY := Vector2(0, -8) ## 아이템이 딸려 가는 자리

var _coop: Coop
var _game: Game
var _floor := {} ## 번호 -> {item, from, at, time, by, is_away}
var _taken: Array[Dictionary] = [] ## 주운 사람에게 날아가는 그림
var _asked := {} ## 줍겠다고 물은 번호 -> 다시 묻기까지 남은 시간
var _next := 1 ## 방장이 다음에 붙일 번호
var _refusing := false


func _init(coop: Coop, game: Game) -> void:
	_coop = coop
	_game = game
	coop.listen("toss", _on_toss)
	coop.listen("tossed", _on_tossed)
	coop.listen("grab", _on_grab)
	coop.listen("taken", _on_taken)


## 가방의 아이템을 바라보는 쪽 앞에 던진다. 던지지 못하면 false.
func toss(item: Dictionary) -> bool:
	var player := _game.player
	if player.dead or _coop.is_over or not player.inventory.give_away(item):
		return false
	var way := (player.facing if player.facing != Vector2.ZERO else Vector2.DOWN).normalized()
	way = way.rotated(randf_range(-1.0, 1.0) * Balance.TOSS_SPREAD) * Balance.TOSS_REACH * randf_range(0.9, 1.1)
	_send(item, player.position + HAND, _game.to_land(player.position + way))
	return true


## 방장: 바닥에 놓인 것들. 저장할 때 쓴다.
func lying() -> Array:
	return _floor.values().map(func(thing): return {"item": thing.item, "at": thing.at})


## 방장: 저장한 것들을 도로 놓는다. 누가 던진 것도 아니라 아무나 바로 줍는다.
func put_back(list: Array) -> void:
	for thing: Dictionary in list:
		var news := [_next, thing.item, thing.at, thing.at, 0]
		_next += 1
		Party.now.tell("tossed", news)
		_on_tossed(1, news)


## 방장: 새로 들어온 사람에게 바닥에 놓인 것들을 알린다.
func show_to(id: int) -> void:
	for number: int in _floor:
		var thing: Dictionary = _floor[number]
		Party.now.tell("tossed", [number, thing.item, thing.at, thing.at, thing.by], id)


## 방장: 무대로 옮겨 오거나 테마가 바뀌어 멀리 남은 것과 갈 수 없는 자리에 놓인 것을, 가장 가까운 사람의 곁으로 옮긴다.
func wash_in() -> void:
	var spots := _coop.people().map(func(one): return one.position)
	if not _coop.is_host() or spots.is_empty():
		return
	for number: int in _floor.keys():
		var thing: Dictionary = _floor[number]
		var near: Vector2 = spots.reduce(func(best, spot): return spot if spot.distance_to(thing.at) < best.distance_to(thing.at) else best)
		var at := _game.to_land(thing.at)
		if at.distance_to(near) > Balance.TOSS_FAR:
			at = _game.to_land(near + near.direction_to(at).rotated(randf_range(-1.0, 1.0) * Balance.TOSS_SPREAD) * Balance.TOSS_REACH)
		if at.distance_to(thing.at) > 1.0:
			var news := [number, thing.item, at, at, thing.by]
			Party.now.tell("tossed", news)
			_on_tossed(1, news)


func _send(item: Dictionary, from: Vector2, at: Vector2) -> void:
	Party.now.tell("toss", [item, from, at], 1)


# --- 방장 ---

func _on_toss(from: int, args: Array) -> void:
	if not _coop.is_host() or not _is_item(args[0]):
		return
	var news := [_next, args[0], args[1], args[2], from]
	_next += 1
	Party.now.tell("tossed", news)
	_on_tossed(1, news)


## 먼저 물은 한 사람에게만 준다. 늦게 물은 것은 이미 바닥에 없으니 그냥 지나간다.
func _on_grab(from: int, args: Array) -> void:
	var who := _coop.person(from)
	if not _coop.is_host() or not _floor.has(args[0]) or who == null or who.dead:
		return
	Party.now.tell("taken", [args[0], from])
	_on_taken(1, [args[0], from])


## 보스 리케가 볼 수 있는, 땅에 떨어진 것 가운데 at에서 가장 가까운 자리. 없으면 Vector2.INF
func nearest(at: Vector2, is_open: Callable) -> Vector2:
	var best := Vector2.INF
	for thing: Dictionary in _floor.values():
		if thing.time >= Balance.TOSS_FLIGHT and is_open.call(thing.at) and (best == Vector2.INF or thing.at.distance_to(at) < best.distance_to(at)):
			best = thing.at
	return best


## 보스 리케가 그 자리의 것을 줍는다. 주운 아이템을 돌려주고, 이미 없으면 빈 사전
func take(at: Vector2) -> Dictionary:
	for id: int in _floor:
		if _floor[id].at.distance_to(at) < 2.0:
			var item: Dictionary = _floor[id].item
			Party.now.tell("taken", [id, 0])
			_on_taken(1, [id, 0])
			return item
	return {}


static func _is_item(item: Variant) -> bool:
	return item is Dictionary and item.get("slot") in Items.SLOTS and item.get("grade") is int and item.grade >= 0 and item.grade < Items.GRADES.size() \
			and item.get("name") is String and item.get("effects", {}) is Dictionary


# --- 모두 ---

func _on_tossed(from: int, args: Array) -> void:
	if from != 1:
		return
	if args[1].has("id"):
		SaveData.meet("item", args[1].id)
	_floor[args[0]] = {"item": args[1], "from": args[2], "at": args[3], "time": 0.0, "by": args[4], "is_away": false}


func _on_taken(from: int, args: Array) -> void:
	if from != 1 or not _floor.has(args[0]):
		return
	var thing: Dictionary = _floor[args[0]]
	_floor.erase(args[0])
	_asked.erase(args[0])
	if args[1] == 0: # 보스 리케가 주워 갔다. 던진 사람이 빼앗긴 것으로 친다.
		if thing.by == Party.now.me() or _coop.is_host() and not Party.now.members.has(thing.by): # 던진 사람이 나갔거나 저장에서 이어 온 것은 방장이 맡는다.
			_game.player.riche.keep(thing.item)
		return
	if args[1] != Party.now.me():
		_taken.append({"item": thing.item, "at": thing.at, "who": args[1], "pull": Balance.TOSS_PULL})
	elif _game.player.dead or _game.player.inventory.is_full(): # 답을 기다리는 사이에 쓰러졌거나 가방이 찼다. 그 자리에 도로 놓는다.
		_send(thing.item, thing.at, thing.at)
	else:
		_taken.append({"item": thing.item, "at": thing.at, "who": args[1], "pull": Balance.TOSS_PULL})
		_game.drops.collected.emit(thing.item)


func _process(delta: float) -> void:
	for thing: Dictionary in _floor.values():
		thing.time += delta
	for id: int in _asked.keys():
		_asked[id] -= delta
		if _asked[id] <= 0.0:
			_asked.erase(id)
	_step_taken(delta)
	if not _game.player.dead and not _coop.is_over:
		_reach_out()
	queue_redraw()


func _step_taken(delta: float) -> void:
	for i in range(_taken.size() - 1, -1, -1):
		var thing := _taken[i]
		var who := _coop.person(thing.who)
		if not is_instance_valid(who):
			_taken.remove_at(i)
			continue
		thing.pull += Balance.TOSS_PULL * 4.0 * delta
		thing.at = thing.at.move_toward(who.position + BODY, thing.pull * delta)
		if thing.at.distance_to(who.position + BODY) < 6.0:
			_taken.remove_at(i)


## 가까이 있는 것을 줍겠다고 묻는다. 묻고 있는 것까지 들어갈 자리가 있어야 한다.
func _reach_out() -> void:
	var player := _game.player
	var reach := player.stats.pickup_range()
	var is_blocked := false
	for id: int in _floor:
		var thing: Dictionary = _floor[id]
		var gap: float = thing.at.distance_to(player.position + BODY)
		if _asked.has(id) or not _is_mine_to_take(thing, gap, reach) or gap > reach:
			continue
		if player.inventory.items.size() + _asked.size() >= player.inventory.capacity():
			is_blocked = is_blocked or player.inventory.is_full()
			continue
		_asked[id] = Balance.TOSS_ASK_AGAIN
		Party.now.tell("grab", [id], 1)
		if not _floor.has(id): # 방장은 그 자리에서 답을 받아 목록이 바뀌었다. 나머지는 다음 프레임에 본다.
			break
	if is_blocked and not _refusing:
		_game.drops.refused.emit()
	_refusing = is_blocked


## 땅에 떨어진 뒤부터 주울 수 있다. 던진 사람은 잠깐 지나고, 한 번 물러났다가 와야 다시 줍는다.
func _is_mine_to_take(thing: Dictionary, gap: float, reach: float) -> bool:
	if thing.time < Balance.TOSS_FLIGHT:
		return false
	if thing.by != Party.now.me():
		return true
	if gap > reach or thing.time > Balance.TOSS_FORGET:
		thing.is_away = true
	return thing.is_away and thing.time > Balance.TOSS_WAIT


# --- 그리기 ---

func _draw() -> void:
	for thing: Dictionary in _floor.values():
		var flown := minf(thing.time / Balance.TOSS_FLIGHT, 1.0) if thing.from != thing.at else 1.0
		if flown < 1.0:
			var under: Vector2 = thing.from.lerp(thing.at, flown)
			draw_rect(Rect2((under + Vector2(-4, 4)).round(), Vector2(8, 3)), Color(0, 0, 0, 0.35))
			ItemDrops.paint(self, thing.item, (under - Vector2(0, Balance.TOSS_HEIGHT * 4.0 * flown * (1.0 - flown))).round())
		else:
			ItemDrops.paint(self, thing.item, thing.at)
	for thing in _taken:
		ItemDrops.paint(self, thing.item, thing.at)

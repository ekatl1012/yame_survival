class_name BossLink
extends RefCounted
## 협력전의 보스. 방장의 보스를 그대로 움직이고, 다른 사람은 같은 보스를 세워 두고 보내 온 상태를 채워 그리기만 한다.

const FIRST_ID := 65000 ## 보스의 번호. 몹의 번호와 겹치지 않는다.
const TICK := 1.0 / 15.0
const FOLLOW := 16.0
const BODY_TICK := 1.0 / 30.0 ## 자리만 따로 알리는 간격. 늦게 온 소식에 발이 묶이지 않게 놓쳐도 되는 길로 보낸다.
const JUMP := 60.0
## 보내지 않는 변수: 각자 따로 쓰거나 이쪽에서 정하는 것
const SKIPPED: Array[String] = ["ills", "shared", "grips", "quarry", "quarry_left", "net_id", "knockback", "danger", "duo", "stains", "codex", "revealed", "seed_slow", "_stun", "_flash", "_effects", "_skills", "_later", "_was", "_ghost_wait", "hp", "_touch_waits", "_waits", "_sheets", "_fields", "_board", "_call", "_queue", "_history", "_bag", "_flowers", "_pool_waits", "_rolled", "_grudge_at", "_kept_wait", "_kept_chain", "_finds", "_missed", "_felt", "_yo_cuts", "_yo_hunt"]
## 방장의 보스가 부른 신호 가운데 다른 화면에서도 똑같이 부를 것
const SIGNALS: Array[String] = ["noted", "shaken", "flashed", "closing", "opened", "posted", "darkened", "vanished", "returned", "eggs_laid", "charge_broken", "descended", "flipping", "last_warning", "covered", "shown", "splashed"]
const SHOWN: Array[String] = ["_fly_shard", "_show_ghost"] ## shown으로 부를 수 있는 것

var bosses: Array[Boss] = []

var _coop: Coop
var _game: Game
var _things: Array[Object] = [] ## 변수를 맞출 것들: 보스와, 보스가 만든 바닥이나 합동기
var _names: Array = [] ## 그 변수들의 이름
var _items: Array[CanvasItem] = [] ## 모습을 맞출 그림들
var _last: Array[Dictionary] = []
var _looks: Array = []
var _goals := {} ## 차례 -> Glide
var _wait := 0.0
var _body_wait := 0.0
var _body_at := 0 ## 마지막으로 들은 자리의 때(방장의 시계)
var _was_casting := {} ## 보스 -> 지난 프레임에 기술을 쓰고 있었는지
var _sign := 0 ## 같은 것을 같은 차례로 모았는지 견주는 값
var _props := {} ## 번호 -> 바닥에 놓인 것
var _next_prop := 1


func _init(coop: Coop, game: Game, people: Array[Boss]) -> void:
	_coop = coop
	_game = game
	bosses = people
	for i in bosses.size():
		var boss := bosses[i]
		boss.net_id = FIRST_ID + i
		if coop.is_guest():
			boss.danger = Danger.new() # 예고는 방장이 알려 준다.
		# 다른 사람 쪽도 같이 늘려 두어야 첫 소식이 오기 전에 체력 막대가 튀지 않는다.
		var more := coop.scale_for(Balance.PARTY_BOSS_HP)
		boss.max_hp *= more
		boss.hp *= more
		boss.damage *= coop.harm_scale(Balance.PARTY_BOSS_DAMAGE)
	for boss in bosses:
		if boss.has_method("_meet"):
			boss.call("_meet")
	_gather()
	if coop.is_host():
		for i in bosses.size():
			for name in SIGNALS:
				if bosses[i].has_signal(name):
					bosses[i].connect(name, _relay.bind(i, name))
	else:
		for thing in _things:
			if thing is Node and not thing is Boss:
				thing.set_process(false)


## 다른 사람이 때린 것이면 그동안 그 사람을 노린 것으로 친다. 되돌려 주는 피해가 때린 사람에게 간다.
func as_from(person: Player, action: Callable) -> void:
	var before := {}
	for boss in bosses:
		if person and is_instance_valid(boss):
			before[boss] = boss.get("_player")
			boss.set("_player", person)
	action.call()
	for boss: Variant in before:
		if is_instance_valid(boss) and is_instance_valid(before[boss]):
			boss.set("_player", before[boss])


## 다른 사람의 공격이 빗나갔다.
func on_missed(person: Player) -> void:
	for boss: Variant in bosses:
		if is_instance_valid(boss) and boss is BossUnru:
			as_from(person, boss.punish)
		elif is_instance_valid(boss) and boss is BossValentina:
			as_from(person, boss.on_missed)


## 빗나간 다른 사람의 공격을 공운루가 베낀다. 같은 공격은 한 번만 베낀다.
func on_copied(move: Dictionary) -> void:
	for boss: Variant in bosses:
		if is_instance_valid(boss) and boss is BossUnru and not boss.copies.any(func(copy): return copy.id == move.id):
			boss.learn(move)


func _relay(...args: Array) -> void:
	var name: String = args.pop_back()
	var i: int = args.pop_back()
	Party.now.tell("boss_signal", [i, name, Parcel.pack(args)])


func boss_of(id: int) -> Boss:
	var i := id - FIRST_ID
	return bosses[i] if i >= 0 and i < bosses.size() and is_instance_valid(bosses[i]) else null


## 양쪽에서 같은 순서로 모은다. 같은 보스는 같은 차례로 만들어지기 때문이다.
func _gather() -> void:
	for boss in bosses:
		_things.append(boss)
		for property in boss.get_property_list():
			if not property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
				continue
			var value: Variant = boss.get(property.name)
			if value is Node and value.get_script() and value not in _things and not (value is Enemy or value is Fighter or value is Effects or value is Stains or value is BossMotion):
				_things.append(value)
	for thing in _things:
		_sign = hash([_sign, thing.get_script().resource_path])
		_names.append(Parcel.names_of(thing, SKIPPED))
		_last.append({})
		if thing is CanvasItem:
			_add_items(thing)


func _add_items(item: Node) -> void:
	if item is CanvasItem and item not in _items:
		_items.append(item)
		_looks.append([])
		for child in item.get_children():
			_add_items(child)


# --- 방장 ---

## 보스가 움직이기 전에 부른다. 노릴 사람을 정한다. 기술 하나를 마칠 때마다 보스마다 따로 다시 고르고, 합동기를 쓰는 동안에는 바꾸지 않는다.
func aim() -> void:
	_game.effects.tells_numbers = true
	var people: Array[Player] = _coop.people()
	for person in people:
		person.mates.clear()
		for other in people:
			if other != person:
				person.mates.append(other)
				person.mates.append_array(other.allies)
	if people.is_empty():
		return
	for boss: Variant in bosses:
		if is_instance_valid(boss):
			_choose(boss, people)


func _choose(boss: Boss, people: Array[Player]) -> void:
	var person := boss as OfficeBoss # 퀸이면 null
	var is_casting := person.is_casting() if person else boss.is_winding()
	var is_done: bool = _was_casting.get(boss, true) and not is_casting # 처음에도 아무나 고른다.
	_was_casting[boss] = is_casting
	var target := _target(boss)
	if target == null or target.dead or target not in people:
		if person:
			person.let_go()
	elif not is_done or person and (person.is_tied() or person.duo.is_joined()):
		return
	var seen := people.filter(func(one): return not one.is_hidden())
	_aim_at(boss, (seen if not seen.is_empty() else people).pick_random())


func _target(boss: Boss) -> Player:
	var target: Variant = boss.get("_player")
	return target if is_instance_valid(target) else null


## 그 사람이 나갔다. 노리고 있었으면 다른 사람을 노린다.
func forget(person: Player) -> void:
	for other: Player in _coop.everyone():
		other.mates.erase(person)
	for boss: Variant in bosses:
		if is_instance_valid(boss) and _target(boss) in [null, person]:
			_aim_at(boss, _coop.everyone()[0])


func _aim_at(boss: Boss, person: Player) -> void:
	boss.set("_player", person)
	for name in ["_couple", "_joint", "_scene"]:
		var helper: Variant = boss.get(name)
		if is_instance_valid(helper):
			helper.set("_player", person)


## 보스가 움직인 뒤에 부른다. 달라진 것을 알린다.
func send(delta: float) -> void:
	_game.effects.tells_numbers = false
	_body_wait -= delta
	if _body_wait <= 0.0:
		_body_wait = maxf(_body_wait + BODY_TICK, 0.0)
		Party.now.stream("boss_at", [_sign, _spots(), Time.get_ticks_msec()])
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = maxf(_wait + _coop.interval(TICK), 0.0)
	_send_props()
	var changes := []
	for i in _things.size():
		if not is_instance_valid(_things[i]):
			continue
		var changed := {}
		for name: String in _names[i]:
			var value: Variant = Parcel.pack(_things[i].get(name))
			if not _last[i].has(name) or not _is_same(_last[i][name], value):
				# 배열과 사전은 다음에 견줄 수 있게 따로 적어 둔다.
				_last[i][name] = value.duplicate(true) if value is Array or value is Dictionary else value
				changed[name] = value
		if not changed.is_empty():
			changes.append([i, changed])
	var looks := []
	for i in _items.size():
		if is_instance_valid(_items[i]):
			var look := _look_of(_items[i])
			if look != _looks[i]:
				_looks[i] = look
				looks.append([i, look])
	var bodies := bosses.map(func(boss): return [boss.position, boss.hp] if is_instance_valid(boss) else [])
	Party.now.tell("boss", [bodies, changes, looks, _coop.acks(), _sign, Time.get_ticks_msec()])


func _spots() -> Array:
	return bosses.map(func(boss): return boss.position if is_instance_valid(boss) else null)


static func _is_same(a: Variant, b: Variant) -> bool:
	return typeof(a) == typeof(b) and a == b


static func _look_of(item: CanvasItem) -> Array:
	var look := [item.visible, item.modulate, item.self_modulate]
	if item is Node2D and not item is Boss:
		look.append_array([item.position, item.rotation, item.scale])
	if item is Sprite2D:
		look.append_array([item.frame, item.flip_h, item.offset, item.texture.resource_path if item.texture else "", item.hframes, item.vframes])
	return look


# --- 바닥에 놓았다가 사라지는 것들 ---

func _send_props() -> void:
	for root: Node in [_game.effects, _game.actors(), _game]:
		for child in root.get_children():
			if child.has_meta("prop") or not _is_prop(child):
				continue
			child.set_meta("prop", _next_prop)
			_props[_next_prop] = child
			Party.now.tell("prop", [_next_prop, _describe(child)])
			_next_prop += 1
	for id: int in _props.keys():
		var node: Variant = _props[id]
		if not is_instance_valid(node) or node.is_queued_for_deletion() or not node.is_inside_tree():
			_props.erase(id)
			Party.now.tell("unprop", [id])
		elif node is TaleProp:
			Party.now.stream("prop_at", [id, node.position, node.frame, node.flip_h])


func _is_prop(node: Node) -> bool:
	return node is HolyCircle or node is FlowerField and not node.is_told or node is TaleProp or node is TrickVector or node is BloodPool


func _describe(node: Node2D) -> Array:
	if node is HolyCircle:
		return ["circle", node.position, node.radius, node.left, node._is_prayer, node._gold == HolyCircle.GREEN[0]]
	if node is FlowerField:
		return ["field", node.position, node.left, node.radius, node.is_black]
	if node is TaleProp:
		return ["tale", node.position, node._kind]
	if node is TrickVector:
		return ["trick", node.position, node._motion.flip_h, node._motion._wind]
	return ["pool", node.position]


func add_prop(id: int, what: Array) -> void:
	var node: Node2D
	match what[0]:
		"circle": node = HolyCircle.new(what[1], what[2], what[3], what[4], what[5])
		"field": node = FlowerField.new(what[3], what[2], what[4])
		"tale": node = TaleProp.new(what[2], what[1])
		"trick": node = TrickVector.new(Vector2.LEFT if what[2] else Vector2.RIGHT, what[3])
		_: node = BloodPool.new()
	node.position = what[1]
	node.set_meta("prop", id)
	_props[id] = node
	if what[0] in ["tale", "trick"]:
		_game.add_actor(node)
	elif what[0] == "pool":
		_game.add_child(node)
	else:
		_game.effects.add_child(node)


func move_prop(id: int, at: Vector2, frame: int, flip: bool) -> void:
	var prop: TaleProp = _props.get(id) as TaleProp
	if prop:
		prop.is_still = true
		prop.position = at
		prop.frame = frame
		prop.flip_h = flip


func drop_prop(id: int) -> void:
	var node: Variant = _props.get(id)
	_props.erase(id)
	if not is_instance_valid(node):
		return
	if node is TrickVector:
		node.swing()
	elif node is TaleProp:
		node.leave()
	elif node is FlowerField:
		node.wither()
	else:
		node.queue_free()


# --- 다른 사람 ---

## 자리만 온 소식. 다른 보스전의 것이면 버린다.
func take_spots(their_sign: int, spots: Array, sent: int) -> void:
	if their_sign != _sign or sent < _body_at:
		return
	_body_at = sent
	var late := Party.now.lateness(1, sent)
	for i in mini(spots.size(), bosses.size()):
		if spots[i] != null and is_instance_valid(bosses[i]):
			if not _goals.has(i):
				_goals[i] = Glide.new(spots[i])
			_goals[i].hear(spots[i], sent, late, JUMP)


func take(bodies: Array, changes: Array, looks: Array, their_sign: int, sent: int) -> void:
	if their_sign != _sign:
		push_error("보스의 짜임이 방장과 다르다")
		return
	take_spots(their_sign, bodies.map(func(body): return null if body.is_empty() else body[0]), sent)
	for i in mini(bodies.size(), bosses.size()):
		if not bodies[i].is_empty() and is_instance_valid(bosses[i]):
			bosses[i].hp = maxf(bodies[i][1] - _coop.unheard(bosses[i].net_id), 1.0)
	for change: Array in changes:
		var thing: Object = _things[change[0]] if is_instance_valid(_things[change[0]]) else null
		if thing == null:
			continue
		for name: String in change[1]:
			if name in _names[change[0]]:
				Parcel.fill(thing, name, Parcel.unpack(change[1][name], _coop))
	for one: Array in looks:
		if is_instance_valid(_items[one[0]]):
			_wear(_items[one[0]], one[1])


static func _wear(item: CanvasItem, look: Array) -> void:
	item.visible = look[0]
	item.modulate = look[1]
	item.self_modulate = look[2]
	var next := 3
	if item is Node2D and not item is Boss:
		item.position = look[3]
		item.rotation = look[4]
		item.scale = look[5]
		next = 6
	if item is Sprite2D:
		if look[next + 3] != "" and (item.texture == null or item.texture.resource_path != look[next + 3]):
			item.texture = load(look[next + 3])
		item.frame = 0
		item.hframes = look[next + 4]
		item.vframes = look[next + 5]
		item.frame = mini(look[next], item.hframes * item.vframes - 1)
		item.flip_h = look[next + 1]
		item.offset = look[next + 2]


func step_puppets(delta: float) -> void:
	for i in bosses.size():
		if not is_instance_valid(bosses[i]) or not _goals.has(i):
			continue
		var boss := bosses[i]
		var goal: Vector2 = _goals[i].goal
		boss.position = goal if boss.position.distance_to(goal) > JUMP else boss.position.lerp(_goals[i].ahead(FOLLOW), 1.0 - exp(-delta * FOLLOW))
		if boss is OfficeBoss:
			boss._leave_ghost(delta)
			boss.hold(_game.player, delta)
	for item in _items:
		if is_instance_valid(item) and not item is Sprite2D:
			item.queue_redraw()
	for id: int in _props.keys():
		var node: Variant = _props[id]
		if not is_instance_valid(node):
			_props.erase(id)
		elif node is HolyCircle or node is FlowerField:
			if node.step(delta) and node is HolyCircle:
				_rest_in(node)
		elif node is BloodPool:
			node.left -= delta


## 광역 회복: 안에 선 사람은 스스로 낫는다.
func _rest_in(circle: HolyCircle) -> void:
	var player := _game.player
	if circle._is_prayer or player.dead or not circle.covers(player.position):
		return
	var before := player.hp
	player.heal(player.stats.max_hp() * Balance.PRIEST_FIELD_HEAL)
	if player.hp > before:
		_game.effects.number(player.position + Vector2(0, -34), "+" + Tally.short(ceilf(player.hp - before)), WernaPair.HEALED)


func take_signal(i: int, name: String, args: Array) -> void:
	if i >= bosses.size() or not is_instance_valid(bosses[i]) or name not in SIGNALS:
		return
	if name == "covered":
		bosses[i].callv("_cover", args[0])
		return
	if name == "shown":
		if args[0] in SHOWN and bosses[i].has_method(args[0]):
			bosses[i].callv(args[0], args[1])
		return
	if bosses[i] is BossDo and name in ["vanished", "returned"]:
		var duo := (bosses[i] as BossDo).duo
		duo.members.erase(bosses[i])
		if name == "returned":
			duo.members.append(bosses[i])
	if name == "eggs_laid": # 알은 방장이 몹으로 알려 준다.
		_game.enemies.erase(bosses[i])
		return
	bosses[i].callv("emit_signal", [name] + args)


func close() -> void:
	_game.effects.tells_numbers = false
	for id: int in _props.keys():
		if _coop.is_host():
			Party.now.tell("unprop", [id])
		else:
			drop_prop(id)
	for i in bosses.size():
		_coop.forget_enemy(FIRST_ID + i)
		if _coop.is_guest() and is_instance_valid(bosses[i]) and not bosses[i].is_queued_for_deletion():
			_game.enemies.erase(bosses[i])
			bosses[i].queue_free()
	for person: Player in _coop.everyone():
		person.mates.clear()

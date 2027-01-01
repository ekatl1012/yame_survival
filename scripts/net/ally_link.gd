class_name AllyLink
extends RefCounted
## 다인전의 소환수. 내 아군의 모습을 모두에게 알리고, 다른 사람의 아군을 이쪽 필드에 세운다.

const TICK := 1.0 / 20.0
const PASSED: Array[String] = ["take_damage", "seep", "take_sure_damage", "add_nerve", "heal"]
const MOST := 8 ## 한 사람이 세울 수 있는 아군의 수

var _coop: Coop
var _game: Game
var _wait := 0.0
var _serial := 0
var _next_id := 1
var _mine := {} ## 번호 -> 내 아군
var _was := {} ## 번호 -> 지난번에 알린 자리
var _heard := {} ## 사람 -> 마지막으로 받은 순서


func _init(coop: Coop, game: Game) -> void:
	_coop = coop
	_game = game
	coop.listen("allies", _on_allies)
	coop.listen("ally_pose", _on_pose)
	coop.listen("dolls", func(from: int, args: Array): game.callisto_skills.on_told(from, args))
	coop.listen("dragons", func(from: int, args: Array): game.eloise_skills.on_told(from, args))
	coop.listen("sw_thorn", func(from: int, args: Array): game.shinwoo_skills.on_thorn(from, args))
	coop.listen("chh_news", func(from: int, args: Array): game.cheonhye_skills.on_told(from, args))
	coop.listen("ally_suffer", _on_suffer)


func step(delta: float) -> void:
	if _game.player.dead:
		_dismiss()
	for other: RemotePlayer in _coop.others.values():
		if other.dead and not other.allies.is_empty():
			clear(other)
	var is_changed := _list()
	_wait -= delta
	if not is_changed and (_wait > 0.0 or _mine.is_empty()):
		return
	_wait = maxf(_wait + TICK, 0.0)
	_serial += 1
	var rows := []
	for id: int in _mine:
		var ally: Summon = _mine[id]
		var row := RemoteAlly.row_of(ally, id, ally.position != _was.get(id, ally.position))
		_was[id] = ally.position
		rows.append(row)
	if is_changed: # 늘거나 준 것은 빠짐없이 알린다.
		Party.now.tell("allies", [_serial, rows, Time.get_ticks_msec()])
	else:
		Party.now.stream("allies", [_serial, rows, Time.get_ticks_msec()])


## 새로 나왔거나 사라진 내 아군이 있으면 true
func _list() -> bool:
	var is_changed := false
	for id: int in _mine.keys():
		if not is_instance_valid(_mine[id]) or _mine[id] not in _game.summons:
			_mine.erase(id)
			_was.erase(id)
			is_changed = true
	for ally in _game.summons:
		if ally in _mine.values():
			continue
		var id := _next_id
		_next_id += 1
		_mine[id] = ally
		ally.hero.posed.connect(func(skill: String): Party.now.stream("ally_pose", [id, skill]))
		is_changed = true
	return is_changed


func mine(id: Variant) -> Summon:
	var ally: Variant = _mine.get(id)
	return ally if is_instance_valid(ally) and not ally.dead else null


## 내가 쓰러지면 내 아군도 떠난다. 쓰러진 아군으로 세지는 않는다.
func _dismiss() -> void:
	for ally: Summon in _game.summons.duplicate():
		_game.summons.erase(ally)
		ally.dead = true
		ally._fade()
	_game.player.terra.blessed = null


## 그 사람의 아군을 모두 치운다.
func clear(other: RemotePlayer) -> void:
	for ally in other.allies:
		if is_instance_valid(ally):
			(ally as RemoteAlly).leave()
	other.allies.clear()


# --- 다른 사람의 아군 ---

func _on_allies(from: int, args: Array) -> void:
	var other: RemotePlayer = _coop.others.get(from)
	if other == null or args[0] <= _heard.get(from, 0):
		return
	_heard[from] = args[0]
	var rows: Array = args[1] if not other.dead else []
	var late := Party.now.lateness(from, args[2])
	var here := {}
	for row: Array in rows.slice(0, MOST):
		if not Techs.SUMMONS.has(row[1]):
			continue
		here[row[0]] = true
		var ally := _ally_of(other, row[0])
		var is_new := ally == null
		if is_new:
			ally = RemoteAlly.new(other, row[1], row[0], Party.now.members[from].look, self)
			other.allies.append(ally)
			_game.add_actor(ally)
		ally.take_row(row, is_new, args[2], late)
	for ally in other.allies.duplicate():
		if not here.has(ally.id):
			other.allies.erase(ally)
			ally.leave()
			if not other.dead and not Party.now.are_foes(Party.now.me(), from): # 주인이 쓰러지면 함께 떠난 것이라 세지 않는다.
				_game.mark_loss()


static func _ally_of(other: RemotePlayer, id: int) -> RemoteAlly:
	for ally in other.allies:
		if ally.id == id:
			return ally
	return null


func _on_pose(from: int, args: Array) -> void:
	var ally := _ally_of(_coop.others[from], args[0]) if _coop.others.has(from) else null
	if ally:
		_coop._pose(ally.hero, args[1])


# --- 맞은 것 ---

## 방장의 몹이 계산하므로 방장만 주인에게 넘긴다.
func pass_to(ally: RemoteAlly, method: String, args: Array) -> void:
	if _coop.is_host():
		Party.now.tell("ally_suffer", [ally.id, method, Parcel.pack(args)], ally.owner_id())


func _on_suffer(from: int, args: Array) -> void:
	var ally: Variant = _mine.get(args[0])
	if from != 1 or _coop.is_host() or not is_instance_valid(ally) or ally.dead:
		return
	var inner: Array = Parcel.unpack(args[2], _coop)
	match args[1]:
		"shove": ally.position += (inner[0] as Vector2).limit_length(Condition.PUSH_MOST)
		"stun": ally.stunned = maxf(ally.stunned, inner[0])
		_:
			if args[1] in PASSED:
				ally.callv(args[1], inner)

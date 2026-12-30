class_name PartySave
extends RefCounted

signal parted ## 나가기 전에 보낸 내 캐릭터를 방장이 받았다.

## 협력전의 저장. 웨이브를 마칠 때마다 저마다 자기 캐릭터를 방장에게 보내고, 방장이 판의 모습과 함께 한 파일에 남긴다.
## 이어 할 때는 방장이 나눠 준다. 사람은 저마다의 기록에 적힌 고유 번호(SaveData.my_uid)로 알아본다. 인터넷 주소는 쓰지도 남기지도 않는다.

const VERSION := 1
const AUTO := 0 ## 빈 칸이 없을 때 저절로 남기는 자리. 다음 새 판이 덮어쓴다.
const PEOPLE_MOST := 24 ## 한 판에 남겨 두는 캐릭터의 수. 넘으면 오래 오지 않은 사람부터 뺀다.
const SHEET_MOST := 1 << 20 ## 받아들이는 한 사람 몫의 바이트 수
const OPENED_MOST := 1 << 24
const TIDY := 0.3 ## 웨이브 사이에 가방이 바뀌면 이만큼 모아서 다시 남긴다(초).

var slot := AUTO ## 방장: 이 판이 저장되는 칸
var saved_wave := 0 ## 마지막으로 남긴 웨이브. 아직 남기지 않았으면 0

var _coop: Coop
var _game: Game
var _people := {} ## 방장: 고유 번호 -> {name, nick, wave, level, fate, dead, sheet}. 나간 사람의 것도 남긴다.
var _parted := {} ## 방장: 고유 번호 -> 웨이브 도중에 나간 사람이 마지막으로 보낸 캐릭터. 이 판에 다시 올 때만 쓰고 파일에는 남기지 않는다.
var _fallen := {} ## 방장: 고유 번호 -> 나간 사람이 지금 쓰러져 있는 셈인지
var _last_ids := {} ## 방장: 고유 번호 -> 나가기 전의 번호
var _world := {} ## 방장: 웨이브를 마친 때의 판
var _plan := {} ## 방장: 그다음에 연 웨이브에서 정한 테마와 보스, 히든 시련. 이어 할 때 다시 굴리지 않는다.
var _name := "" ## 저장한 판의 이름
var _dirty := -1.0 ## 가방이 바뀐 뒤 다시 보낼 때까지. 바뀌지 않았으면 음수
var _write_wait := -1.0
var _is_dropped := false


func _init(coop: Coop, game: Game) -> void:
	_coop = coop
	_game = game
	coop.listen("kept", func(from: int, args: Array):
		if coop.is_host():
			_take(from, args))
	coop.listen("part", func(from: int, args: Array):
		if coop.is_host():
			_take(from, args, _parted)
			Party.now.tell("parted", [], from))
	coop.listen("parted", func(from: int, _args: Array):
		if from == 1:
			parted.emit())
	coop.listen("deal", func(from: int, args: Array):
		if from == 1 and not coop.is_host():
			_receive(args))
	game.player.inventory.changed.connect(func():
		if _is_between():
			_dirty = TIDY)
	if coop.is_host():
		slot = _free_slot()


# --- 파일 ---

static func _path(at: int) -> String:
	return "user://%sparty_%s.save" % ["dev_" if SaveData.is_dev else "", "auto" if at == AUTO else str(at)]


## 그 칸에 저장한 판. 없거나 읽을 수 없으면 빈 사전
static func peek(at: int) -> Dictionary:
	var data := RunSave.read_at(_path(at))
	if data.get("version") == VERSION and Waves.THEMES.has(data.get("theme")) and data.get("people") is Dictionary and data.get("world") is Dictionary and (data.trial == "" or not Trials.find(data.trial).is_empty()):
		return data
	return {}


## 저장한 판이 있는 칸들
static func slots() -> Array:
	return range(AUTO, SaveData.save_slots + 1).filter(func(at): return not peek(at).is_empty())


static func _free_slot() -> int:
	for at in range(1, SaveData.save_slots + 1):
		if not FileAccess.file_exists(SafeFile.find(_path(at))):
			return at
	return AUTO


static func rename(at: int, name: String) -> void:
	var data := peek(at)
	if not data.is_empty():
		data.name = name.strip_edges().left(RunSave.NAME_LENGTH)
		RunSave._store(data, _path(at))


static func erase(at: int) -> void:
	SafeFile.erase(_path(at))


static func mode_name(data: Dictionary) -> String:
	if data.trial != "":
		return Trials.title(Trials.find(data.trial), int(data.get("tier", 1)))
	return Modes.NAMES.get(data.play, "일반전")


# --- 남기기 ---

## 웨이브를 마쳤거나 그 뒤에 무언가 골랐다. 내 캐릭터를 방장에게 보낸다.
func note() -> void:
	if _is_dropped or _coop.is_over or _game.wave <= 0:
		return
	saved_wave = _game.wave
	_dirty = -1.0
	var data := RunSave.capture(_game, "next" if _game.is_card_taken() else "cards")
	if _coop.is_host():
		_world = _world_of(data)
	Party.now.tell("kept", _sheet_of(data), 1)


## 다음 웨이브를 열기 직전이다. 그사이에 던지고 주운 것을 아직 남기지 않았으면 지금 남긴다.
func settle() -> void:
	if not _is_between():
		return
	if _dirty >= 0.0:
		note()
	elif _coop.is_host() and not _world.is_empty():
		_world.tossed = _coop.tossed.lying()


func _sheet_of(data: Dictionary) -> Array:
	return [data.wave, _game.player.stats.level, _earned(_game.player), _game.player.dead, var_to_bytes(data).compress(FileAccess.COMPRESSION_GZIP)]


## 참가자: 스스로 나가기 전에 지금 캐릭터를 방장에게 맡긴다. 방장이 받으면 parted가 울린다. 맡길 것이 없으면 false
## 보스전은 도중을 남기지 않으므로 마지막으로 마친 웨이브의 것을 쓴다.
func part() -> bool:
	if _coop.is_host() or _is_dropped or _coop.is_over or _game.wave <= 0 or _game.boss:
		return false
	var data := RunSave.capture(_game, "next" if _game.is_fighting() or _game.is_card_taken() else "cards")
	if not _is_between(): # 이 웨이브는 마치지 않았다.
		data.wave = _game.wave - 1
	Party.now.tell("part", _sheet_of(data), 1)
	return true


func step(delta: float) -> void:
	if _dirty >= 0.0:
		_dirty -= delta
		if _dirty < 0.0 and _is_between():
			note()
	if _write_wait >= 0.0:
		_write_wait -= delta
		if _write_wait < 0.0:
			flush()


## 웨이브를 마치고 다음 웨이브를 열기 전인지
func _is_between() -> bool:
	return saved_wave > 0 and saved_wave == _game.wave and not _game.is_fighting()


## 지금까지 얻은 운명점: 가진 것과 별을 여는 데 쓴 것
static func _earned(player: Player) -> int:
	var opened := player.techs.opened()
	if Waves.trial != "": # 시련에 들고 온 스킬은 값을 치르지 않았다.
		opened = opened.slice(1)
	return opened.reduce(func(sum, id):
		var star := player.techs.star(id)
		return sum + (0 if star.has("waits_for") else int(star.get("cost", 0))), player.inventory.fate_points)


func _world_of(data: Dictionary) -> Dictionary:
	var world := {}
	for key: String in ["wave", "theme", "boss_kind", "tree", "felled", "broken", "worn", "place", "vigil_lot", "rush", "elapsed"]:
		world[key] = data[key]
	world.at = _game.player.position
	world.tossed = _coop.tossed.lying()
	world.mode = _game.shared_mode()
	return world


## 방장: 한 사람의 캐릭터가 왔다.
func _take(from: int, args: Array, to := _people) -> void:
	if _is_dropped or args.size() != 5 or not args[0] is int or not args[1] is int or not args[2] is int or not args[3] is bool or not args[4] is PackedByteArray or args[4].size() > SHEET_MOST:
		return
	if to == _people:
		_parted.erase(Party.now.key_of(from))
	to[Party.now.key_of(from)] = {"name": Party.now.title(from), "nick": Party.now.nick_of(from), "wave": args[0], "level": args[1], "fate": args[2], "dead": args[3], "sheet": args[4]}
	if _write_wait < 0.0:
		_write_wait = TIDY


## 방장: 새 웨이브를 열며 정한 것을 남긴다. 주사위를 쓴 뒤에 끊겨도 다시 쓰거나 다시 굴리지 않는다.
func plan(data: Dictionary) -> void:
	_plan = data
	_write_wait = 0.0 if saved_wave > 0 else -1.0


## 방장: 이어 한 판에서, 그 웨이브를 이미 열어 보았으면 그때 정한 것을 한 번만 꺼낸다.
func take_plan(number: int) -> Dictionary:
	var plan := _plan
	_plan = {}
	return plan if plan.get("wave") == number and Waves.THEMES.has(plan.get("theme")) else {}


## 방장: 지금까지 모은 것을 파일에 쓴다. 아직 남길 것이 없거나 쓰지 못했으면 false
func flush() -> bool:
	_write_wait = -1.0
	if _is_dropped or not is_instance_valid(Party.now) or not _coop.is_host() or _world.is_empty() or _people.is_empty():
		return false
	if _is_between(): # 웨이브 사이에 던져 둔 아이템도 잃지 않는다.
		_world.tossed = _coop.tossed.lying()
		if _coop.camp:
			_world.camp = _coop.camp.save()
	var keys := _people.keys()
	keys.sort_custom(func(a, b): return _people[a].wave > _people[b].wave)
	for key: String in keys.slice(PEOPLE_MOST):
		_people.erase(key)
	return RunSave._store({"version": VERSION, "saved_at": int(Time.get_unix_time_from_system()), "name": _name, "wave": _world.wave, "theme": _world.theme,
			"trial": Waves.trial, "tier": Trials.level(), "play": Waves.play, "world": _world, "plan": _plan, "people": _people}, _path(slot))


## 방장: 고른 칸에 남긴다. 한 판은 한 칸에만 두므로 하던 칸은 비운다.
func save_to(at: int) -> bool:
	var before := slot
	slot = at
	if not flush():
		slot = before
		return false
	if before != at:
		erase(before)
	return true


## 방장: 하던 판의 이름을 바꾼다.
func rename_run(name: String) -> void:
	_name = name.strip_edges().left(RunSave.NAME_LENGTH)
	flush()


func can_save() -> bool:
	return _coop.is_host() and saved_wave > 0 and not _is_dropped and not _coop.is_over


## 판이 제대로 끝났다. 저장한 것도 지운다.
func drop() -> void:
	if not _is_dropped and _coop.is_host() and saved_wave > 0:
		erase(slot)
	_is_dropped = true


# --- 하는 중에 들어오고 나가기 ---

## 방장: 웨이브를 마쳤고, 모두의 캐릭터가 이 웨이브의 것으로 모였는지
func is_gathered() -> bool:
	return _is_between() and Party.now.members.keys().all(func(id): return _people.get(Party.now.key_of(id), {}).get("wave", 0) == _game.wave)


## 방장: 누가 나간다. 다시 올 때를 위해 적어 둔다.
func note_leaving(id: int) -> void:
	var key := Party.now.key_of(id)
	_last_ids[key] = id
	_fallen[key] = _coop.others.has(id) and _coop.others[id].dead


## 방장: 보스를 잡아 모두 일어났다. 나간 사람도 일어난 셈이다.
func raise_gone() -> void:
	for key: String in _people.keys() + _parted.keys():
		_fallen[key] = false


## 방장: 방금 들인 사람이 이 판에 있던 사람이면 나가기 전의 번호, 처음이면 0
func last_id(id: int) -> int:
	return _last_ids.get(_old_key(id), 0)


## 방장: 그 사람이 전에 쓰던 캐릭터의 열쇠. 처음 온 사람이면 빈 글
func _old_key(id: int) -> String:
	return match_up(_people.merged(_parted), Party.now).get(id, "")


## 방장: 방금 들인 사람에게 캐릭터를 나눠 준다. 있던 사람은 하던 캐릭터로, 처음 온 사람은 팀 평균으로 시작한다.
func deal_to(id: int) -> void:
	var party := Party.now
	var here := party.members.keys().filter(func(one): return one != id).map(func(one): return _people.get(party.key_of(one), {})).filter(func(one): return one.get("wave", 0) == _game.wave)
	var start := {"level": _mean(here, "level"), "fate": _mean(here, "fate")}
	var old := _old_key(id)
	var one: Dictionary = _parted.get(old, _people.get(old, {}))
	var is_down: bool = _fallen.get(old, one.get("dead", false))
	_world = _world_of(RunSave.capture(_game, "next"))
	if old != "" and old != party.key_of(id): # 기록을 새로 만들어 고유 번호가 바뀌었다.
		_people[party.key_of(id)] = one
		_people.erase(old)
	for list: Dictionary in [_parted, _fallen, _last_ids]:
		list.erase(old)
	party.tell("deal", [_world, one.get("sheet", PackedByteArray()), start, not is_down, is_down], id)


# --- 이어하기 ---

## 방에 있는 사람마다 저장한 캐릭터를 찾는다. 고유 번호로 먼저 찾고, 기록을 새로 만든 사람은 닉네임으로 찾는다. 번호 -> 저장의 열쇠
static func match_up(people: Dictionary, party: Party) -> Dictionary:
	var found := {}
	for id: int in party.members:
		if people.has(party.key_of(id)):
			found[id] = party.key_of(id)
	for id: int in party.members:
		if found.has(id) or party.nick_of(id) == "":
			continue
		var same := people.keys().filter(func(key): return key not in found.values() and people[key].nick == party.nick_of(id))
		if same.size() == 1:
			found[id] = same[0]
	return found


## 방장: 저장한 판을 읽어 모두에게 자기 캐릭터를 나눠 준다. 읽지 못하면 false
func deal(at: int) -> bool:
	var data := peek(at)
	if data.is_empty():
		return false
	slot = at
	_name = data.name
	_world = data.world
	_plan = data.plan
	var party := Party.now
	var found := match_up(data.people, party)
	_people = data.people
	var here := found.values().map(func(key): return _people[key])
	var newest := here.filter(func(one): return one.wave == _world.wave)
	if newest.is_empty():
		newest = _people.values().filter(func(one): return one.wave == _world.wave)
	var start := {"level": _mean(newest, "level"), "fate": _mean(newest, "fate")}
	# 서 있던 사람이 아무도 오지 않았으면 모두 일어난 채로 잇는다.
	var is_raised := found.size() == party.size() and here.all(func(one): return one.dead)
	var orders := {}
	for id: int in party.members:
		var one: Dictionary = _people.get(found.get(id, ""), {})
		orders[id] = [_world, one.get("sheet", PackedByteArray()), start, is_raised]
		if not one.is_empty() and found[id] != party.key_of(id):
			_people.erase(found[id])
			_people[party.key_of(id)] = one
	for id: int in orders:
		if id != party.me():
			party.tell("deal", orders[id], id)
	_receive(orders[party.me()])
	_coop.tossed.put_back(_world.get("tossed", []))
	if _coop.camp:
		_coop.camp.restore(_world.get("camp", {}))
	return true


static func _mean(list: Array, key: String) -> int:
	return roundi(list.reduce(func(sum, one): return sum + one[key], 0.0) / maxi(list.size(), 1))


func _receive(args: Array) -> void:
	var sheet: Variant = bytes_to_var(args[1].decompress_dynamic(OPENED_MOST, FileAccess.COMPRESSION_GZIP)) if not args[1].is_empty() else {}
	saved_wave = args[0].wave
	_game.resume_party(args[0], sheet if sheet is Dictionary else {}, args[2], args[3], args.size() > 4 and args[4])

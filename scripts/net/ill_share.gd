class_name IllShare
extends RefCounted
## 다인전: 내가 적에게 건 상태를 같은 팀 사람에게 알린다. 받은 쪽은 Enemy.shared에 읽기만 하는 값으로 둔다.
## 지속 피해와 쌓아서 터뜨리는 것은 건 사람의 Enemy.ills에만 있다. 여기서는 "그 상태인가"와 쌓인 수만 오가므로 피해가 두 번 들어가지 않는다.
## 여러 사람이 같은 것을 걸었으면 가장 센 것 하나만 남긴다. 경쟁전의 다른 팀에게는 보내지도 받지도 않는다.

const TICK := 0.15 ## 달라진 것을 모아 보내는 간격(초)
const FLAGS: Array[String] = ["bleed", "burn", "burst", "sink", "slime", "wet", "exposed", "scar", "rust", "foretold", "watched", "panic", "collapse", "weak", "hushed", "blocked", "no_boost", "chaos", "swan", "sea", "unheal", "tj_frail", "ana_frail", "sis_mark", "sis_gulp", "jg_slow", "jr_slow"] ## 걸려 있는지만 알린다. 양과 남은 시간은 보내지 않는다.
const COUNTS: Array[String] = ["bind", "fear", "evil", "crescendo", "decrescendo", "scorch", "crumble", "jg_result"] ## 쌓인 수까지 알린다.
const HEAD := 10 ## 몹 하나의 번호(2)와 걸린 것의 표(8, 이름은 모두 63개까지). 뒤에 COUNTS가 표에 있는 만큼 1바이트씩 붙는다.

var _coop: Coop
var _game: Game
var _wait := 0.0
var _told := {} ## 몹의 번호 -> 지난번에 알린 것
var _given := {} ## 보낸 사람 -> {몹의 번호 -> [표, 쌓인 수들]}
var _dirty := {} ## 다시 맞출 몹의 번호


func _init(coop: Coop, game: Game) -> void:
	_coop = coop
	_game = game
	coop.listen("ills", _on_ills)


func step(delta: float) -> void:
	for from: int in _given.keys():
		if not _is_mate(from):
			_forget(from)
	for id: int in _dirty.keys():
		var enemy := _coop.enemy_of(id)
		if enemy: # 아직 나오지 않은 몹이면 나올 때까지 기다린다.
			enemy.shared = _strongest(id)
			_dirty.erase(id)
		elif not _given.values().any(func(list): return list.has(id)):
			_dirty.erase(id)
	_wait -= delta
	if _wait <= 0.0:
		_wait = maxf(_wait + TICK * maxf(float(Party.now.size()) / Balance.PARTY_STEADY, 1.0), 0.0) # 사람이 많으면 덜 자주 보낸다.
		_send()


func _is_mate(id: int) -> bool:
	return _coop.others.has(id) and not Party.now.are_foes(Party.now.me(), id)


func _forget(from: int) -> void:
	for id: int in _given[from]:
		_dirty[id] = true
	_given.erase(from)


# --- 보내기 ---

func _send() -> void:
	var data := PackedByteArray()
	var here := {}
	for enemy in _game.enemies:
		if enemy is Rival or enemy.is_thing or enemy.net_id == 0:
			continue
		here[enemy.net_id] = true
		var now := pack(enemy.net_id, enemy.ills)
		if now != _told.get(enemy.net_id, _none(enemy.net_id)):
			_told[enemy.net_id] = now
			data.append_array(now)
	for id: int in _told.keys(): # 보스의 번호는 다시 쓰이므로, 사라진 몹의 것은 거둔다.
		if not here.has(id):
			if _told[id] != _none(id):
				data.append_array(_none(id))
			_told.erase(id)
	if data.is_empty():
		return
	if _coop.others.keys().all(_is_mate): # 모두 같은 팀이면 한 번만 보내고 방장이 나눠 준다.
		Party.now.tell("ills", [data])
		return
	for id: int in _coop.others:
		if _is_mate(id):
			Party.now.tell("ills", [data], id)


static func _none(id: int) -> PackedByteArray:
	var data := PackedByteArray()
	data.resize(HEAD)
	data.encode_u16(0, id)
	return data


## 내가 건 것만 적는다. 남에게서 받은 shared는 적지 않으므로 서로 되돌려 보내지 않는다.
static func pack(id: int, ills: Ills) -> PackedByteArray:
	var data := _none(id)
	var bits := 0
	for i in FLAGS.size():
		if float(ills.get(FLAGS[i])) > 0.0:
			bits |= 1 << i
	for i in COUNTS.size():
		var count: int = ills.get(COUNTS[i])
		if count > 0:
			bits |= 1 << FLAGS.size() + i
			data.append(mini(count, 255))
	data.encode_s64(2, bits)
	return data


# --- 받기 ---

func _on_ills(from: int, args: Array) -> void:
	if not _is_mate(from) or args.is_empty() or not args[0] is PackedByteArray:
		return
	var data: PackedByteArray = args[0]
	if not _given.has(from):
		_given[from] = {}
	var at := 0
	while at + HEAD <= data.size():
		var id := data.decode_u16(at)
		var bits := data.decode_s64(at + 2)
		at += HEAD
		var counts := {}
		for i in COUNTS.size():
			if bits & 1 << FLAGS.size() + i:
				if at >= data.size():
					return
				counts[COUNTS[i]] = data[at]
				at += 1
		if bits == 0:
			_given[from].erase(id)
		else:
			_given[from][id] = [bits, counts]
		_dirty[id] = true


## 그 몹에 같은 팀 사람들이 건 것 가운데 이름마다 가장 센 것
func _strongest(id: int) -> Ills:
	var best: Ills = null
	for from: int in _given:
		if not _given[from].has(id):
			continue
		if best == null:
			best = Ills.new()
		var one: Array = _given[from][id]
		for i in FLAGS.size():
			if one[0] & 1 << i:
				best.set(FLAGS[i], true if FLAGS[i] == "swan" else 1.0)
		for name: String in one[1]:
			best.set(name, maxi(best.get(name), one[1][name]))
	return best if best else Enemy.CALM

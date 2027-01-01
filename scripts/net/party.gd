class_name Party
extends Node
## 다인전의 연결. 방장이 서버가 되고, 모두가 이 노드 하나로 주고받는다. 메뉴와 게임을 오가도 남아 있도록 루트에 붙인다.

signal changed ## 사람이 들어오거나 나가거나, 방의 규칙이 바뀌었다.
signal failed(reason: String)
signal started
signal held ## 하는 중인 판에 닿아 웨이브가 끝나기를 기다린다. 기다리는 동안 판의 모습이 바뀔 때마다 다시 알린다.
signal missed ## 답장 코드를 넣었는데 시간 안에 아무도 들어오지 않았다.

const MOST := 8
const COLORS: Array[Color] = [Color("ffb347"), Color("6fd0ff"), Color("9be36b"), Color("ff8fc7"), Color("c9a2ff"), Color("ffe66b"), Color("5fe0c0"), Color("ff7a6b")]
const PACKING := ENetConnection.COMPRESS_RANGE_CODER ## 주고받는 것을 줄이는 방법. 방장과 참가자가 같아야 한다.
const SMALL: Array[String] = ["state", "allies", "draw", "pose", "ally_pose", "camp", "dolls", "dragons", "warn", "looks"] ## 묶어서 보내는 소식
const BUNDLE := 1100 ## 한 묶음의 바이트 수. 넘으면 조각나서 더 잘 잃어버린다.
const PASS_GAP := 1.0 / 30.0 ## 사람이 많을 때 방장이 모은 소식을 나눠 주는 간격(초). 적으면 바로 나눠 준다.
const LAST := 1000 ## 게임이 한 프레임을 다 셈한 뒤에 보내도록 맨 나중에 움직인다.
const LATE_MOST := 0.15 ## 길에서 걸린 시간으로 치는 한도(초)
const GAP_BLEND := 0.05 ## 보통의 시계 차이가 새 소식을 따라가는 몫
const GAP_JUMP := 30.0 ## 잃었다가 다시 온 소식이 보통의 값을 흐리지 않게 하는 한도(밀리초)
const PUNCH_TIME := 90.0 ## 답장 코드를 넣은 뒤 두드려 보는 시간(초)
const PUNCH_GAP := 0.3
const KEEP_GAP := 8.0 ## 공유기가 길을 닫지 않게 보내는 간격
const JOIN_TIME := 5.0 ## 찾은 길로 이어 보는 시간
const UID_LENGTH := 24
const HELLO_TIME := 6.0
const QUIET_TIME := 5000 ## 같은 사람이 다시 왔을 때, 이만큼(밀리초) 조용하던 전의 연결은 끊긴 것으로 본다.
const STALL_TIME := 25000 ## 이만큼(밀리초) 소식이 없으면 끊어진 것으로 본다.

static var now: Party ## 다인전이 아니면 null

var is_host := false
var code: InviteCode ## 내가 보낼 코드
var is_detoured := false ## VPN을 쓰거나 공유기가 두 겹인 것으로 보이는지
var members := {} ## 번호 -> {name, look, color, team, away}. 방장은 1. away는 지난 판의 결과를 아직 보고 있는지
var rules := {"kind": "coop", "trial": "", "mode": "plain", "waves": "10", "play": "", "tier": "1", "resume": {}} ## resume: 이어 할 판의 소개. 새 판이면 빈 사전. kind: coop, duel. mode: plain, rp. play: coop이면 빈 글, rush, camp, traitor, dawn, fork이고 duel이면 빈 글, siege, tag, tail. waves: 경쟁전의 마지막 웨이브
var is_playing := false
var resume_slot := 0 ## 방장: 이어 할 판이 저장된 칸(PartySave)
var is_late := false ## 하는 중인 판에 들어온 사람인지
var held_news := {} ## 참가하는 쪽: 기다리는 판의 모습 {wave, mode, names, is_over}. 기다리지 않으면 빈 사전
var coop: Coop ## 게임 쪽에서 받는 곳

var _cards := {} ## 방장: 번호 -> {uid, nick}. 저장한 캐릭터의 주인을 찾는 데만 쓰고, 다른 사람에게는 알리지 않는다.
var _port := 0
var _hosts: Array = []
var _door := PortDoor.new()
var _their: InviteCode
var _knock: Knock ## 참가하는 쪽에서 길을 찾는 중이면
var _join_left := 0.0 ## 찾은 길로 이어 보는 중이면 남은 시간
var _punches: Array[Dictionary] = [] ## {code, addresses, left, side}
var _side_doors: Array[SideDoor] = [] ## 친구가 쓰고 있는 옆문
var _punch_wait := 0.0
var _keep_wait := KEEP_GAP
var _strangers := {} ## 아직 인사하지 않은 번호 -> 남은 시간
var _is_joined := false
var _queue := {} ## 방장: 웨이브가 끝나기를 기다리는 번호 -> 그 사람의 card
var _told_queue := {} ## 방장: 기다리는 사람에게 마지막으로 알린 판의 모습
var _spoke := {} ## 방장: 번호 -> 마지막으로 소식이 온 때(밀리초)
var _early: Array[Array] = [] ## 게임 화면이 열리기 전에 온 소식 [보낸 사람, 종류, 내용]
var _small: Array = [] ## 이번 프레임에 묶어 보낼 소식
var _passing: Array = [] ## 방장: 나눠 줄 묶음 [보낸 사람, 내용]
var _pass_wait := 0.0
var _gaps := {} ## 보낸 사람 -> 보통 때의 시계 차이(밀리초)
var _beats := {} ## [보낸 사람, 종류] -> 마지막으로 받은 소식의 순서
var _is_closed := false
var _my_id := 1 ## 참가한 사람의 번호. 연결이 끊어지면 물어볼 수 없으므로 이어질 때 적어 둔다.


static func open(tree: SceneTree) -> Party:
	close()
	now = Party.new()
	now.name = "Party"
	tree.root.add_child(now)
	return now


static func close() -> void:
	if is_instance_valid(now):
		now._shut()
		now.queue_free()
	now = null


static func is_on() -> bool:
	return is_instance_valid(now) and now.is_playing


## 경쟁전을 하는 중인지. 경쟁전은 최고 웨이브, 도감, 시련 도전 자격에 남지 않는다.
static func is_rival() -> bool:
	return is_instance_valid(now) and now.rules.kind == "duel"


## 메뉴로 돌아왔을 때 방이 그대로 남아 있는지
static func is_gathered() -> bool:
	return is_instance_valid(now) and not now.is_playing and not now._is_closed and not now.members.is_empty()


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	process_priority = LAST
	get_tree().process_frame.connect(_relay)
	multiplayer.peer_connected.connect(_on_peer)
	multiplayer.peer_disconnected.connect(_on_left)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.server_disconnected.connect(func(): _fail("방장이 나갔거나 연결이 끊어졌습니다"))


func me() -> int:
	if _my_id != 1:
		return _my_id
	return multiplayer.get_unique_id() if multiplayer.has_multiplayer_peer() else 1


func size() -> int:
	return members.size()


## 수와 간격을 셈할 때의 늘어난 사람. PARTY_STEADY를 넘은 사람은 세지 않는다.
func extra() -> int:
	return mini(size(), Balance.PARTY_STEADY) - 1


## 적의 피해를 셈할 때의 늘어난 사람
func extra_harm() -> float:
	return extra() + late() * Balance.PARTY_LATE_HARM


## PARTY_STEADY를 넘은 사람의 수
func late() -> int:
	return maxi(size() - Balance.PARTY_STEADY, 0)


func others() -> Array:
	return members.keys().filter(func(id): return id != me())


func my_card() -> Dictionary:
	return {"name": SaveData.nickname, "look": SaveData.look.duplicate(), "uid": SaveData.my_uid(), "honor": SaveData.honor}


# --- 방 만들기 ---

func host() -> bool:
	is_host = true
	await _find_address()
	if _is_closed:
		return false
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(_port, MOST * 4) != OK: # 자리를 더 두어, 길을 찾는 중인 사람과 가득 찼을 때 온 사람도 받는다.
		_fail("방을 만들지 못했습니다. 잠시 뒤에 다시 해 주세요")
		return false
	peer.host.compress(PACKING)
	multiplayer.multiplayer_peer = peer
	code = _make_code(InviteCode.Kind.ROOM, randi())
	_add_member(1, my_card())
	return true


## 친구의 답장 코드를 넣는다. 그쪽으로 길을 연다.
func accept(text: String) -> String:
	var answer := InviteCode.read(text)
	var reason := _misread(text, answer)
	if reason != "":
		return reason
	if answer.kind != InviteCode.Kind.ANSWER:
		return "이것은 초대 코드입니다. 친구가 보내 준 답장 코드를 넣어 주세요"
	if answer.token != code.token:
		return "다른 방의 답장 코드입니다. 친구에게 지금 초대 코드로 다시 해 달라고 하세요"
	if _punches.any(func(punch): return punch.code.public_ip == answer.public_ip and punch.code.local_port == answer.local_port):
		return "이미 넣은 코드입니다. 이어지기를 기다리는 중입니다"
	var side: SideDoor = null
	if code.is_strict and not answer.is_strict and answer.public_ip != "":
		side = SideDoor.new(answer.public_ip, answer.public_port, _port)
	_punches.append({"code": answer, "addresses": answer.addresses(code.public_ip), "left": PUNCH_TIME, "side": side})
	_punch_wait = 0.0
	return ""


## 들어온 사람에게는 더 두드리지 않는다. 주소가 바뀌어 보여서 찾을 수 없으면 먼저 넣은 것으로 본다.
func _forget_punch(id: int) -> void:
	if _punches.is_empty():
		return
	var line := (multiplayer.multiplayer_peer as ENetMultiplayerPeer).get_peer(id)
	var address := [line.get_remote_address(), line.get_remote_port()]
	var found := _punches.find_custom(func(punch): return address in punch.addresses)
	if found < 0:
		found = _punches.find_custom(func(punch): return punch.code.public_ip == address[0] or punch.side and punch.side.is_open())
	var punch: Dictionary = _punches.pop_at(maxi(found, 0))
	if punch.side:
		if punch.side.is_open():
			_side_doors.append(punch.side)
		else:
			punch.side.close()


## 답장 코드를 넣고 이어지기를 기다리는 사람의 수
func waiting() -> int:
	return _punches.size()


## 이어지기를 기다리는 친구들의 코드
func awaited() -> Array:
	return _punches.map(func(punch): return punch.code)


## 참가하는 쪽에서 방장의 코드. 아직 넣지 않았으면 null
func their_code() -> InviteCode:
	return _their


## 참가하는 쪽에서 방장의 신호를 들었는지
func is_heard() -> bool:
	return _join_left > 0.0 or _knock != null and _knock.is_heard


## 코드를 쓸 수 없는 까닭. 쓸 수 있으면 빈 문자열
static func _misread(text: String, read: InviteCode) -> String:
	if text.strip_edges() == "":
		return "코드를 넣어 주세요"
	if read == null:
		return "잘못된 코드입니다. YAME- 부터 끝까지 빠짐없이 복사했는지, 두 사람의 게임이 같은 버전인지 봐 주세요"
	if read.version != Updater.current_version():
		return "게임의 버전이 서로 다릅니다 (상대 v%s, 나 v%s). 둘 다 최신 버전으로 맞춰 주세요" % [read.version, Updater.current_version()]
	return ""


# --- 참가하기 ---

## 방장의 코드를 읽고 답장 코드를 만든다. 잘못된 코드면 까닭을 돌려준다.
func join(text: String) -> String:
	_their = InviteCode.read(text)
	var reason := _misread(text, _their)
	if reason != "":
		return reason
	if _their.kind != InviteCode.Kind.ROOM:
		return "이것은 답장 코드입니다. 방장이 보내 준 초대 코드를 넣어 주세요"
	await _find_address()
	if _is_closed:
		return "닫혔습니다"
	code = _make_code(InviteCode.Kind.ANSWER, _their.token)
	_seek()
	return ""


## 방장에게 가는 길을 처음부터 찾는다.
func _seek() -> void:
	_join_left = 0.0
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	var heard := is_heard()
	_knock = Knock.new(_port, code, _their)
	_knock.is_heard = heard


## 찾은 길로 방에 들어간다. way는 [방장 ip, 방장 포트, 내 포트]
func _enter(way: Array) -> void:
	_knock = null
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(way[0], way[1], 0, 0, 0, way[2]) != OK:
		_seek()
		return
	peer.host.compress(PACKING)
	multiplayer.multiplayer_peer = peer
	_join_left = JOIN_TIME


func _on_connected() -> void:
	_is_joined = true
	_my_id = multiplayer.get_unique_id()
	_hello.rpc_id(1, _their.token, Updater.current_version(), my_card())


# --- 주소 ---

func _find_address() -> void:
	_port = _free_port()
	_door.ask(_port)
	var seen: Dictionary = await Stun.ask(_port, get_tree())
	while not _door.is_done and is_inside_tree():
		await get_tree().process_frame
	_hosts = seen.hosts
	code = InviteCode.new()
	code.is_strict = seen.strict
	# 공유기가 아는 바깥 주소와 실제로 보이는 주소가 다르면, VPN을 쓰거나 공유기가 두 겹이라 연 문이 소용없다.
	code.is_open = _door.is_open and _door.outer_ip == seen.ip
	is_detoured = _door.is_open and _door.outer_ip != seen.ip
	code.public_ip = seen.ip
	code.public_port = seen.port


func _make_code(kind: InviteCode.Kind, token: int) -> InviteCode:
	code.kind = kind
	code.token = token
	code.local_port = _port
	code.local_ips = InviteCode.my_ips()
	return code


static func _free_port() -> int:
	var probe := PacketPeerUDP.new()
	for i in 20:
		var port := randi_range(20000, 48000)
		if probe.bind(port, "0.0.0.0") == OK:
			probe.close()
			return port
	return 0


func _process(delta: float) -> void:
	var peer := multiplayer.multiplayer_peer as ENetMultiplayerPeer
	if is_host and peer and peer.host:
		_punch_wait -= delta
		if _punch_wait <= 0.0:
			_punch_wait = PUNCH_GAP
			for punch in _punches:
				punch.left -= PUNCH_GAP
				for address: Array in punch.addresses:
					_punch(peer.host, address[0], address[1])
			var tried := _punches.size()
			for punch in _punches:
				if punch.left <= 0.0 and punch.side:
					punch.side.close()
			_punches = _punches.filter(func(punch): return punch.left > 0.0)
			if _punches.size() < tried:
				missed.emit()
		for punch in _punches:
			if punch.side:
				punch.side.poll(delta)
			elif punch.code.is_strict and punch.code.public_ip != "": # 친구의 포트를 알 수 없으니 짐작해서 두드린다.
				for i in Knock.GUESSES:
					_punch(peer.host, punch.code.public_ip, randi_range(1024, 65535))
		_keep_wait -= delta
		if _keep_wait <= 0.0 and (not is_playing or takes_late()):
			_keep_wait = KEEP_GAP
			for address: Array in _hosts:
				peer.host.socket_send(address[0], address[1], Stun.request())
		for id: int in _strangers.keys():
			_strangers[id] -= delta
			if _strangers[id] <= 0.0:
				_strangers.erase(id)
				peer.disconnect_peer(id)
		_tell_queue()
	_pass_wait -= delta
	if is_playing and peer and peer.host:
		_send_small()
		if is_host:
			_pass_on()
	for side in _side_doors: # 방이 열려 있는 동안 계속 이어 준다.
		side.poll(delta)
	if _knock:
		var way := _knock.poll(delta)
		if not way.is_empty():
			_enter(way)
	elif _join_left > 0.0 and not _is_joined:
		_join_left -= delta
		if _join_left <= 0.0:
			_seek()


## 방장: 이번 프레임에 막 온 소식을 게임이 셈하기를 기다리지 않고 바로 나눠 준다.
func _relay() -> void:
	var peer := multiplayer.multiplayer_peer as ENetMultiplayerPeer
	if is_host and is_playing and size() > 2 and is_few() and peer and peer.host:
		_pass_on()


func _punch(host: ENetConnection, ip: String, port: int) -> void:
	host.socket_send(ip, port, PackedByteArray([Knock.KNOCK]))


# --- 사람들 ---

func _on_peer(id: int) -> void:
	# 게임이나 인터넷이 잠깐 멈춰도 끊기지 않게 기다린다. 친구끼리는 방장을 거치므로 방장과의 연결만 정한다.
	if is_host or id == 1:
		var line := (multiplayer.multiplayer_peer as ENetMultiplayerPeer).get_peer(id)
		line.set_timeout(0, STALL_TIME, STALL_TIME)
		line.throttle_configure(5000, ENetPacketPeer.PACKET_THROTTLE_SCALE, 0) # 길이 흔들릴 때 자리 소식을 일부러 버리지 않게 한다.
	if is_host:
		_strangers[id] = HELLO_TIME


@rpc("any_peer", "reliable")
func _hello(token: int, version: String, card: Dictionary) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not is_host or not _strangers.has(id):
		return
	_strangers.erase(id)
	var reason := ""
	if token != code.token:
		reason = "다른 방의 코드입니다"
	elif version != Updater.current_version():
		reason = "게임의 버전이 서로 다릅니다 (방장 v%s, 나 v%s). 둘 다 최신 버전으로 맞춰 주세요" % [Updater.current_version(), version.left(12)]
	elif is_playing and not takes_late():
		reason = "이미 시작한 방입니다"
	elif size() + _queue.size() >= MOST and ghost_of(card) == 0:
		reason = "방이 가득 찼습니다 (최대 %d명)" % MOST
	if reason != "":
		_refuse.rpc_id(id, reason)
		(multiplayer.multiplayer_peer as ENetMultiplayerPeer).get_peer(id).peer_disconnect_later()
		return
	_forget_punch(id)
	if is_playing:
		_hold(id, card)
		return
	_add_member(id, card)
	_share()


# --- 하는 중인 판에 들어오기 ---

## 하는 중에도 사람을 받는 판인지. 경쟁전과, 역할을 나눈 모닥불의 배신자는 받지 않는다.
func takes_late() -> bool:
	return rules.kind == "coop" and rules.play != "traitor"


## 방장: 웨이브가 끝날 때까지 기다리게 한다.
func _hold(id: int, card: Dictionary) -> void:
	_queue[id] = card
	_told_queue = {}
	if is_instance_valid(coop):
		coop.hail(_nick(card))
	changed.emit()


## 방장: 기다리는 사람들의 번호
func queued() -> Array:
	return _queue.keys()


func queued_names() -> Array:
	return _queue.values().map(_nick)


static func _nick(card: Dictionary) -> String:
	var nick := str(card.get("name", "")).left(SaveData.NICKNAME_LENGTH).strip_edges()
	return nick if nick else "이름 없는 친구"


## 방장: 기다리는 사람에게 지금 판의 모습을 알린다. 바뀔 때만 보낸다.
func _tell_queue() -> void:
	if _queue.is_empty() or not is_playing or not is_instance_valid(coop):
		return
	var news := coop.lobby_news()
	if news == _told_queue:
		return
	_told_queue = news
	for id: int in _queue:
		_wait_here.rpc_id(id, news)


@rpc("authority", "reliable")
func _wait_here(news: Dictionary) -> void:
	held_news = news
	held.emit()


## 방장: 이 사람의 끊어진 전 연결. 튕겼다가 바로 다시 오면 아직 남아 있을 수 있다. 없으면 0
func ghost_of(card: Dictionary) -> int:
	var uid := str(card.get("uid", "")).left(UID_LENGTH)
	for id: int in members:
		if id != 1 and uid != "" and _cards.get(id, {"uid": ""}).uid == uid and Time.get_ticks_msec() - _spoke.get(id, 0) > QUIET_TIME:
			return id
	return 0


## 방장: 기다리는 사람의 끊어진 전 연결을 끝까지 기다리지 않고 치운다.
func drop_ghosts() -> void:
	for id: int in _queue:
		var ghost := ghost_of(_queue[id])
		if ghost != 0:
			_cut.rpc(ghost)
			(multiplayer.multiplayer_peer as ENetMultiplayerPeer).get_peer(ghost).set_timeout(0, 1000, 1000)
			_on_left(ghost)


## 방장: 기다리던 사람을 판에 넣는다. 부르기 전에 웨이브 사이인지 볼 것. 넣은 뒤에 캐릭터는 Coop이 나눠 준다.
func admit(id: int) -> void:
	var card: Dictionary = _queue[id]
	_queue.erase(id)
	_spoke[id] = Time.get_ticks_msec()
	_add_member(id, card)
	members[id].away = true
	_enter_late.rpc_id(id, members, rules)
	_share()


## 끊어진 것이 확실한 사람을 기다리지 않고 보낸다.
@rpc("authority", "reliable")
func _cut(id: int) -> void:
	if id != me():
		_on_left(id)


@rpc("authority", "reliable")
func _enter_late(new_members: Dictionary, new_rules: Dictionary) -> void:
	members = new_members
	rules = new_rules
	held_news = {}
	_begin()
	is_late = true


@rpc("authority", "reliable")
func _refuse(reason: String) -> void:
	_fail(reason)


func _add_member(id: int, card: Dictionary) -> void:
	var used := members.values().map(func(member): return member.color)
	var free := range(COLORS.size()).filter(func(i): return i not in used)
	var teams := members.values().map(func(member): return member.team)
	var team := 0
	while team in teams:
		team += 1
	var title := str(card.get("name", "")).left(SaveData.NICKNAME_LENGTH).strip_edges()
	members[id] = {"name": title if title else "플레이어 %d" % (size() + 1), "look": card.get("look", {}), "color": free.pick_random(), "team": team, "honor": Feats.honor(str(card.get("honor", "")), title)}
	var uid := str(card.get("uid", "")).left(UID_LENGTH)
	if _cards.values().any(func(other): return other.uid == uid): # 한 컴퓨터에서 게임을 두 개 켰다.
		uid = ""
	_cards[id] = {"uid": uid, "nick": title}
	changed.emit()


## 방장: 저장한 캐릭터를 찾는 열쇠. 고유 번호가 없으면 이름을 쓴다.
func key_of(id: int) -> String:
	var card: Dictionary = _cards.get(id, {"uid": ""})
	return card.uid if card.uid != "" else "~" + title(id)


## 방장: 그 사람이 정한 닉네임. 정하지 않았으면 빈 문자열
func nick_of(id: int) -> String:
	return _cards.get(id, {"nick": ""}).nick


## 방장: 그 칸에 저장한 판을 이어 하기로 한다. 놀이와 시련은 저장한 대로 맞춘다. 읽을 수 없으면 false
func pick_save(at: int) -> bool:
	var data := PartySave.peek(at)
	if data.is_empty():
		return false
	resume_slot = at
	rules.kind = "coop"
	rules.play = data.play
	rules.trial = data.trial
	rules.tier = str(data.get("tier", 1))
	rules.resume = {"wave": data.wave, "theme": Waves.THEMES[data.theme].name, "mode": PartySave.mode_name(data), "people": data.people.values().map(func(one): return "%s Lv.%d" % [one.name, one.level])}
	_share()
	return true


func drop_save_pick() -> void:
	rules.resume = {}
	_share()


## 방장: 이어 할 판에 저장한 캐릭터가 있는 사람에게 그 레벨을 적는다.
func _mark_kept() -> void:
	var people: Dictionary = PartySave.peek(resume_slot).get("people", {}) if not rules.resume.is_empty() else {}
	var found := PartySave.match_up(people, self)
	for id: int in members:
		members[id].kept = people[found[id]].level if found.has(id) else 0


## 방의 모습을 모두에게 알린다.
func _share() -> void:
	if is_host:
		if not is_playing:
			_mark_kept()
		_room.rpc(members, rules)
		changed.emit()


@rpc("authority", "reliable")
func _room(new_members: Dictionary, new_rules: Dictionary) -> void:
	if not held_news.is_empty(): # 웨이브가 끝나기를 기다리는 중이다.
		if new_members.has(me()): # 그사이에 판이 끝나 방으로 들어왔다.
			held_news = {}
		else:
			return
	members = new_members
	rules = new_rules
	changed.emit()


func set_rule(key: String, value: String) -> void:
	rules[key] = value
	rules.resume = {} # 규칙을 바꾸면 새 판이다.
	_share()


## 팀을 바꾼다. 방장은 누구의 것이든, 다른 사람은 자기 것만 바꾼다.
func set_team(id: int, team: int) -> void:
	if is_host:
		members[id].team = posmod(team, MOST)
		_share()
	elif id == me():
		_ask_team.rpc_id(1, team)


@rpc("any_peer", "reliable")
func _ask_team(team: int) -> void:
	var id := multiplayer.get_remote_sender_id()
	if is_host and members.has(id) and not is_playing:
		set_team(id, team)


## 입은 모습이 바뀌었다.
func set_look(look: Dictionary) -> void:
	members[me()].look = look
	_new_look.rpc(look)


@rpc("any_peer", "reliable")
func _new_look(look: Dictionary) -> void:
	var id := multiplayer.get_remote_sender_id()
	if members.has(id):
		members[id].look = look
		if not is_playing:
			changed.emit()
		if is_instance_valid(coop):
			coop.on_look(id, look)


func color(id: int) -> Color:
	return COLORS[members[id].color] if members.has(id) else Color.WHITE


func title(id: int) -> String:
	return members[id].name if members.has(id) else ""


func are_foes(a: int, b: int) -> bool:
	return rules.kind == "duel" and a != b and members.has(a) and members.has(b) and (members[a].team != members[b].team or rules.play == "tail")


func start() -> void:
	if is_host:
		_begin.rpc()


## 판이 끝난 뒤 같은 연결로 방에 돌아온다. 메뉴로 가면 방이 그대로 열린다.
func come_back() -> void:
	is_playing = false
	is_late = false
	_passing.clear()
	coop = null
	if is_host:
		rules.resume = {}
		(multiplayer.multiplayer_peer as ENetMultiplayerPeer).refuse_new_connections = false
		for id: int in _queue: # 웨이브가 끝나기를 기다리던 사람은 방으로 들어온다.
			_add_member(id, _queue[id])
		_queue.clear()
		_mark_back(1)
	else:
		_back.rpc_id(1)


@rpc("any_peer", "reliable")
func _back() -> void:
	if is_host:
		_mark_back(multiplayer.get_remote_sender_id())


func _mark_back(id: int) -> void:
	if members.has(id):
		members[id].away = false
		_share()


## 아직 지난 판의 결과를 보고 있는 사람들의 이름
func away_names() -> Array:
	return members.values().filter(func(member): return member.get("away", false)).map(func(member): return member.name)


@rpc("authority", "reliable", "call_local")
func _begin() -> void:
	is_playing = true
	is_late = false
	Waves.trial = rules.trial if rules.kind == "coop" and rules.play == "" else ""
	Waves.play = rules.play
	Trials.tier = clampi(int(rules.get("tier", "1")), 1, Trials.TIERS)
	for member: Dictionary in members.values():
		member.away = true
	for punch in _punches:
		if punch.side:
			punch.side.close()
	_punches.clear()
	_early.clear()
	_passing.clear()
	_beats.clear()
	_gaps.clear()
	_small.clear()
	if is_host:
		(multiplayer.multiplayer_peer as ENetMultiplayerPeer).refuse_new_connections = not takes_late()
	started.emit()


func _on_left(id: int) -> void:
	_strangers.erase(id)
	if _queue.erase(id):
		changed.emit()
	if not members.has(id):
		return
	var who := title(id)
	if is_host and is_instance_valid(coop) and coop.keeper:
		coop.keeper.note_leaving(id)
	_spoke.erase(id)
	members.erase(id)
	_cards.erase(id)
	if is_instance_valid(coop):
		coop.on_left(id, who)
	if is_host:
		_share()


func _fail(reason: String) -> void:
	if _is_closed:
		return
	_shut()
	if is_instance_valid(coop):
		coop.on_broken(reason)
	failed.emit(reason)


func _shut() -> void:
	_is_closed = true
	is_playing = false
	_door.close()
	if _knock:
		_knock.close()
		_knock = null
	_join_left = 0.0
	for punch in _punches:
		if punch.side:
			punch.side.close()
	_punches.clear()
	for side in _side_doors:
		side.close()
	_side_doors.clear()
	if not is_inside_tree(): # 방을 연 채로 게임을 껐다.
		return
	if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null


# --- 게임 중에 주고받기 ---

## 빠짐없이, 순서대로 닿아야 하는 일. to가 0이면 나를 뺀 모두에게 보낸다.
func tell(kind: String, args: Array = [], to := 0) -> void:
	if _is_closed:
		return
	if to == 0:
		_event.rpc(kind, args)
	elif to == me():
		_take(me(), kind, args)
	else:
		_event.rpc_id(to, kind, args)


## 놓쳐도 다음 것이 곧 오는 일
func stream(kind: String, args: Array, to := 0) -> void:
	if _is_closed:
		return
	if to == 0 and kind in SMALL:
		_small.append([kind, args])
	elif to == 0:
		_flow.rpc(kind, args, _beat())
	else:
		_flow.rpc_id(to, kind, args, _beat())


## 한 프레임에 모인 작은 소식을 한 묶음으로 보낸다. 참가자는 방장에게 한 번만 보내고, 방장이 나머지에게 나눠 준다.
## 저마다 모두에게 보내면 사람이 늘 때마다 올리는 양이 몇 배로 는다.
func _send_small() -> void:
	var list := _small
	_small = []
	if list.is_empty() or _is_closed or not multiplayer.has_multiplayer_peer():
		return
	var bundle := []
	var weight := 0
	for one: Array in list:
		var more := var_to_bytes(one).size()
		if weight + more > BUNDLE and not bundle.is_empty():
			_send_bundle(bundle)
			bundle = []
			weight = 0
		bundle.append(one)
		weight += more
	if not bundle.is_empty():
		_send_bundle(bundle)


func _send_bundle(bundle: Array) -> void:
	var data := var_to_bytes([_beat(), bundle])
	if is_host:
		_passing.append([1, data])
	else:
		_flows_up.rpc_id(1, data)


## 놓쳐도 되는 소식의 순서. 같은 프레임에 보낸 것은 같다.
static func _beat() -> int:
	return Engine.get_process_frames()


## 방장: 내 소식과 다른 사람의 소식을 모아 모두에게 한꺼번에 보낸다. 제 것은 받는 쪽이 건너뛴다.
func _pass_on() -> void:
	if _passing.is_empty() or _pass_wait > 0.0 and not is_few():
		return
	_pass_wait = maxf(_pass_wait + PASS_GAP, 0.0)
	var list := []
	var weight := 0
	for one: Array in _passing:
		if weight + one[1].size() > BUNDLE and not list.is_empty():
			_flows.rpc(list)
			list = []
			weight = 0
		list.append(one)
		weight += one[1].size() + 24
	_flows.rpc(list)
	_passing.clear()


@rpc("any_peer", "unreliable", "call_remote", 1)
func _flows_up(data: PackedByteArray) -> void:
	var from := multiplayer.get_remote_sender_id()
	if not is_host or not members.has(from):
		return
	_spoke[from] = Time.get_ticks_msec()
	_open_bundle(from, data)
	if is_playing and size() > 2: # 둘뿐이면 나눠 줄 사람이 없다.
		_passing.append([from, data])


@rpc("authority", "unreliable", "call_remote", 1)
func _flows(list: Array) -> void:
	for one: Array in list:
		if one[0] != me():
			_open_bundle(one[0], one[1])


func _open_bundle(from: int, data: PackedByteArray) -> void:
	var bundle: Variant = bytes_to_var(data)
	if not bundle is Array or bundle.size() != 2 or not bundle[0] is int or not bundle[1] is Array:
		return
	for one: Variant in bundle[1]:
		if one is Array and one.size() == 2 and one[0] is String and one[1] is Array and _is_fresh(from, one[0], bundle[0]):
			_take(from, one[0], one[1], false)


## 길에서 앞지른 소식이 있으면, 뒤늦게 온 옛 자리는 버린다. 연출은 늦어도 보여 준다.
func _is_fresh(from: int, kind: String, beat: int) -> bool:
	if kind in ["draw", "pose", "ally_pose", "warn"]:
		return true
	var key := [from, kind]
	if beat < _beats.get(key, 0):
		return false
	_beats[key] = beat
	return true


@rpc("any_peer", "reliable")
func _event(kind: String, args: Array) -> void:
	_spoke[multiplayer.get_remote_sender_id()] = Time.get_ticks_msec()
	_take(multiplayer.get_remote_sender_id(), kind, args)


@rpc("any_peer", "unreliable", "call_remote", 1)
func _flow(kind: String, args: Array, beat: int) -> void:
	var from := multiplayer.get_remote_sender_id()
	if _is_fresh(from, kind, beat):
		_take(from, kind, args, false)


func _take(from: int, kind: String, args: Array, is_kept := true) -> void:
	if not members.has(from):
		return
	if is_instance_valid(coop):
		coop.take(from, kind, args)
	elif is_playing and is_kept: # 게임 화면이 아직 열리지 않았다.
		_early.append([from, kind, args])


## 게임 화면이 열리기 전에 온 소식을 뒤늦게 받는다.
func catch_up() -> void:
	var list := _early
	_early = []
	for one: Array in list:
		_take(one[0], one[1], one[2])


## 사람이 적어 자주 보내도 되는지
func is_few() -> bool:
	return size() <= Balance.PARTY_STEADY


## 그 사람이 sent(그쪽 시계, 밀리초)에 보낸 소식이 길에서 걸린 시간(초). 갔다 오는 시간의 반에, 보통 때보다 늦은 만큼을 더한다.
func travel(id: int, sent: int) -> float:
	var gap := float(Time.get_ticks_msec() - sent)
	var usual: float = _gaps.get(id, gap)
	_gaps[id] = usual + minf(gap - usual, GAP_JUMP) * GAP_BLEND
	var way := ping(id) / 2.0 if is_host or id == 1 else ping(1) # 참가자끼리는 방장을 거친다.
	return maxf(way + (gap - usual) / 1000.0, 0.0)


## 자리를 미루어 볼 때 쓰는 travel
func lateness(id: int, sent: int) -> float:
	return minf(travel(id, sent), LATE_MOST)


## 그 사람에게 갔다 오는 데 걸리는 시간(초)
func ping(id: int) -> float:
	var peer := multiplayer.multiplayer_peer as ENetMultiplayerPeer
	if peer == null:
		return 0.0
	var line := peer.get_peer(id if is_host else 1)
	return line.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME) / 1000.0 if line else 0.0

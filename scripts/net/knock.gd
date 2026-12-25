class_name Knock
extends RefCounted
## 참가하는 쪽에서 방장에게 가는 길을 찾는다. 알고 있는 주소를 모두 한꺼번에 두드리고, 먼저 통한 길을 쓴다.
## 듣기와 이어 보기를 함께 한다. 듣기는 방장이 답장 코드를 넣은 뒤에 통하고,
## 이어 보기는 방장의 문이 열려 있거나 같은 망에 있으면 답장 코드 없이도 통한다.

const KNOCK := 89 ## 길을 여는 데 보내는 한 바이트
const GAP := 0.3
const TRY_TIME := 4.0 ## 이어 보기를 처음부터 다시 하는 간격
const FAN := 256 ## 상대마다 포트가 달라지는 공유기일 때 한꺼번에 여는 문의 수
const FAN_GAP := 5.0 ## 연 문이 닫히지 않게 다시 보내는 간격
const GUESSES := 2 ## 한 프레임에 짐작해서 두드리는 포트의 수
const GUESS_TIME := 300.0 ## 이만큼(초) 짐작해도 맞지 않으면 그만둔다.

var is_heard := false ## 방장의 신호를 한 번이라도 들었는지

var _port := 0
var _addresses: Array[Array] = []
var _guess_ip := "" ## 포트를 짐작해 가며 두드릴 곳. 방장의 공유기만 까다로울 때
var _guess_left := GUESS_TIME
var _fan := Fan.new()
var _ear: PacketPeerUDP
var _probes: Array[ENetConnection] = [] ## 주소마다 하나씩
var _try_wait := 0.0
var _wait := 0.0


## 여러 포트를 한꺼번에 열어 두고 그 가운데 하나로 신호가 들어오기를 기다린다.
class Fan:
	var _sockets: Array[PacketPeerUDP] = []
	var _wait := 0.0

	func open(ip: String, port: int) -> void:
		for i in FAN:
			var socket := PacketPeerUDP.new()
			if socket.bind(0, "0.0.0.0") == OK and socket.set_dest_address(ip, port) == OK:
				_sockets.append(socket)

	## 신호가 들어온 문을 돌려준다. 없으면 null
	func poll(delta: float) -> PacketPeerUDP:
		_wait -= delta
		if _wait <= 0.0:
			_wait = FAN_GAP
			for socket in _sockets:
				socket.put_packet(PackedByteArray([KNOCK]))
		for socket in _sockets:
			if socket.get_available_packet_count() > 0 and socket.get_packet() == PackedByteArray([KNOCK]):
				_sockets.erase(socket)
				return socket
		return null

	func close() -> void:
		for socket in _sockets:
			socket.close()
		_sockets.clear()


func _init(port: int, mine: InviteCode, their: InviteCode) -> void:
	_port = port
	_addresses = their.addresses(mine.public_ip)
	if their.is_strict and not mine.is_strict:
		_guess_ip = their.public_ip
	elif mine.is_strict and not their.is_strict and their.public_ip != "":
		_fan.open(their.public_ip, their.public_port)
	_ear = PacketPeerUDP.new()
	_ear.bind(_port, "0.0.0.0")


## 길을 찾으면 [상대 ip, 상대 포트, 내 포트]. 내 포트가 0이면 아무 포트나 써도 된다.
func poll(delta: float) -> Array:
	var way := _poll_ear(delta)
	if way.is_empty():
		way = _poll_fan(delta)
	if way.is_empty():
		way = _poll_probes(delta)
	if not way.is_empty():
		close()
	return way


func close() -> void:
	_ear.close()
	_drop_probes()
	_fan.close()


func _poll_fan(delta: float) -> Array:
	var door := _fan.poll(delta)
	if door == null:
		return []
	is_heard = true
	var way := [door.get_packet_ip(), door.get_packet_port(), door.get_local_port()]
	door.close()
	return way


func _poll_ear(delta: float) -> Array:
	_wait -= delta
	if _wait <= 0.0:
		_wait = GAP
		for address in _addresses:
			_send(address[0], address[1])
	if _guess_ip != "" and _guess_left > 0.0:
		_guess_left -= delta
		for i in GUESSES:
			_send(_guess_ip, randi_range(1024, 65535))
	while _ear.get_available_packet_count() > 0:
		if _ear.get_packet() == PackedByteArray([KNOCK]):
			is_heard = true
			return [_ear.get_packet_ip(), _ear.get_packet_port(), _port]
	return []


func _send(ip: String, port: int) -> void:
	_ear.set_dest_address(ip, port)
	_ear.put_packet(PackedByteArray([KNOCK]))


func _poll_probes(delta: float) -> Array:
	_try_wait -= delta
	if _try_wait <= 0.0:
		_try_wait = TRY_TIME
		_drop_probes()
		for address in _addresses:
			var probe := ENetConnection.new()
			if probe.create_host(1) == OK:
				probe.connect_to_host(address[0], address[1], 0, randi_range(2, 0x7fffffff))
				_probes.append(probe)
	for probe in _probes:
		var event := probe.service()
		if event[0] == ENetConnection.EVENT_CONNECT:
			var line: ENetPacketPeer = event[1]
			var way := [line.get_remote_address(), line.get_remote_port(), 0]
			line.peer_disconnect_now()
			return way
	return []


func _drop_probes() -> void:
	for probe in _probes:
		probe.destroy()
	_probes.clear()

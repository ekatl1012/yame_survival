class_name SideDoor
extends RefCounted
## 방장의 공유기가 상대마다 포트를 바꿀 때 쓰는 옆문. 여러 문을 열어 두고, 친구가 맞힌 문으로 오가는 것을 방에 이어 준다.

var _fan := Knock.Fan.new()
var _out: PacketPeerUDP ## 친구와 통하는 문
var _in: PacketPeerUDP ## 내 방으로 가는 문


func _init(ip: String, port: int, room_port: int) -> void:
	_fan.open(ip, port)
	_in = PacketPeerUDP.new()
	_in.bind(0, "127.0.0.1")
	_in.set_dest_address("127.0.0.1", room_port)


func is_open() -> bool:
	return _out != null


func poll(delta: float) -> void:
	if _out == null:
		_out = _fan.poll(delta)
		if _out:
			_fan.close()
			_out.set_dest_address(_out.get_packet_ip(), _out.get_packet_port())
			_out.put_packet(PackedByteArray([Knock.KNOCK]))
		return
	while _out.get_available_packet_count() > 0:
		var packet := _out.get_packet()
		if packet.size() > 1:
			_in.put_packet(packet)
		else: # 아직 두드리고 있으면 이 문이 맞다고 알려 준다.
			_out.put_packet(PackedByteArray([Knock.KNOCK]))
	while _in.get_available_packet_count() > 0:
		_out.put_packet(_in.get_packet())


func close() -> void:
	_fan.close()
	if _out:
		_out.close()
	_in.close()

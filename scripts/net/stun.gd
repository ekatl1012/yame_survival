class_name Stun
extends RefCounted
## 밖에서 보이는 내 주소를 알아낸다(RFC 5389의 Binding). 내 글이나 이름은 보내지 않는다.

const SERVERS: Array[Array] = [["stun.l.google.com", 19302], ["stun.cloudflare.com", 3478], ["stun1.l.google.com", 19302]]
const COOKIE := 0x2112A442
const WAIT := 3.0
const RESEND := 0.4

static var test_servers: Array[Array] = [] ## 시험할 때 대신 물어볼 곳


static func servers() -> Array[Array]:
	return SERVERS if test_servers.is_empty() else test_servers


static func request() -> PackedByteArray:
	var data := StreamPeerBuffer.new()
	data.big_endian = true
	data.put_u16(0x0001)
	data.put_u16(0)
	data.put_u32(COOKIE)
	for i in 3:
		data.put_u32(randi())
	return data.data_array


## 답에서 [ip, port]를 꺼낸다. 아니면 빈 배열
static func parse(bytes: PackedByteArray) -> Array:
	if bytes.size() < 20:
		return []
	var data := StreamPeerBuffer.new()
	data.big_endian = true
	data.data_array = bytes
	if data.get_u16() != 0x0101:
		return []
	data.seek(20)
	var plain: Array = []
	while data.get_available_bytes() >= 4:
		var type := data.get_u16()
		var length := data.get_u16()
		var next := data.get_position() + length + (4 - length % 4) % 4
		if type in [0x0020, 0x0001] and length >= 8 and data.get_available_bytes() >= 8:
			data.get_u8()
			if data.get_u8() == 1:
				var port := data.get_u16()
				var ip := data.get_u32()
				if type == 0x0020:
					port ^= COOKIE >> 16
					ip ^= COOKIE
				plain = ["%d.%d.%d.%d" % [ip >> 24 & 255, ip >> 16 & 255, ip >> 8 & 255, ip & 255], port]
				if type == 0x0020:
					return plain
		if next >= bytes.size():
			break
		data.seek(next)
	return plain


## 이 포트가 밖에서 어떻게 보이는지 묻는다. {ip, port, strict, hosts}. strict면 상대마다 포트가 달라지는 공유기라서 연결이 어려울 수 있다.
static func ask(local_port: int, tree: SceneTree) -> Dictionary:
	var result := {"ip": "", "port": 0, "strict": false, "hosts": []}
	var socket := PacketPeerUDP.new()
	if socket.bind(local_port, "0.0.0.0") != OK:
		return result
	var lookups := {}
	for server in servers():
		if str(server[0]).is_valid_ip_address():
			result.hosts.append(server)
		else:
			lookups[IP.resolve_hostname_queue_item(server[0], IP.TYPE_IPV4)] = server
	var answers := {}
	var left := WAIT
	var resend := 0.0
	while left > 0.0 and answers.size() < mini(servers().size(), 2):
		for id: int in lookups.keys():
			if IP.get_resolve_item_status(id) == IP.RESOLVER_STATUS_DONE:
				var ip := IP.get_resolve_item_address(id)
				if ip != "":
					result.hosts.append([ip, lookups[id][1]])
				IP.erase_resolve_item(id)
				lookups.erase(id)
				resend = 0.0
			elif IP.get_resolve_item_status(id) == IP.RESOLVER_STATUS_ERROR:
				IP.erase_resolve_item(id)
				lookups.erase(id)
		if resend <= 0.0:
			resend = RESEND
			for host: Array in result.hosts:
				if not answers.has(host[0]):
					socket.set_dest_address(host[0], host[1])
					socket.put_packet(request())
		while socket.get_available_packet_count() > 0:
			var seen := parse(socket.get_packet())
			if not seen.is_empty():
				answers["%s" % socket.get_packet_ip()] = seen
		await tree.process_frame
		var delta := tree.root.get_process_delta_time()
		left -= delta
		resend -= delta
	for id: int in lookups:
		IP.erase_resolve_item(id)
	socket.close()
	for seen: Array in answers.values():
		if result.ip == "":
			result.ip = seen[0]
			result.port = seen[1]
		elif seen[1] != result.port:
			result.strict = true
	return result

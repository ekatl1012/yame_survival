class_name InviteCode
extends RefCounted
## 초대 코드: 서로를 찾아갈 주소를 글자로 적은 것. 주소가 그대로 들어 있으므로 아는 사람에게만 보내야 한다.

const PREFIX := "YAME-"
const FORMAT := 3 ## 코드의 모양이 바뀌면 올린다.
const LOCAL_MOST := 3
const VERSION_PARTS := 3
const LEAST := 15 + VERSION_PARTS ## 안쪽 주소가 없는 코드의 바이트 수

enum Kind { ROOM, ANSWER }

var kind := Kind.ROOM
var version := Updater.current_version() ## 코드를 만든 쪽의 게임 버전
var token := 0 ## 이 방으로 온 사람이 맞는지 확인하는 수
var public_ip := "" ## 밖에서 보이는 주소. 알아내지 못했으면 비어 있다.
var public_port := 0
var local_port := 0
var local_ips: Array[String] = []


func write() -> String:
	var data := StreamPeerBuffer.new()
	data.put_u8(FORMAT)
	data.put_u8(kind)
	var numbers := version.split(".")
	for i in VERSION_PARTS:
		data.put_u8(int(numbers[i]) if i < numbers.size() else 0)
	data.put_u32(token)
	_put_ip(data, public_ip)
	data.put_u16(public_port)
	data.put_u16(local_port)
	for ip in local_ips.slice(0, LOCAL_MOST):
		_put_ip(data, ip)
	var bytes := data.data_array
	bytes.append(_sum(bytes))
	return PREFIX + Marshalls.raw_to_base64(bytes).replace("+", "-").replace("/", "_").replace("=", "")


## 읽을 수 없는 글이면 null
static func read(text: String) -> InviteCode:
	text = "".join(text.split("\n")).replace(" ", "").replace("\r", "").replace("\t", "")
	var start := text.find(PREFIX)
	if start < 0:
		return null
	var body := text.substr(start + PREFIX.length())
	var pattern := RegEx.create_from_string("^[A-Za-z0-9_-]+")
	var found := pattern.search(body)
	if found == null:
		return null
	body = found.get_string().replace("-", "+").replace("_", "/")
	if body.length() % 4 == 1:
		return null
	while body.length() % 4 != 0:
		body += "="
	var bytes := Marshalls.base64_to_raw(body)
	if bytes.size() < LEAST or (bytes.size() - LEAST) % 4 != 0 or bytes[-1] != _sum(bytes.slice(0, -1)):
		return null
	var data := StreamPeerBuffer.new()
	data.data_array = bytes.slice(0, -1)
	if data.get_u8() != FORMAT:
		return null
	var code := InviteCode.new()
	code.kind = Kind.ANSWER if data.get_u8() == Kind.ANSWER else Kind.ROOM
	var numbers: Array[String] = []
	for i in VERSION_PARTS:
		numbers.append(str(data.get_u8()))
	code.version = ".".join(numbers)
	code.token = data.get_u32()
	code.public_ip = _get_ip(data)
	code.public_port = data.get_u16()
	code.local_port = data.get_u16()
	while data.get_available_bytes() >= 4:
		code.local_ips.append(_get_ip(data))
	return code


## 찾아가 볼 주소들 [ip, port]. 같은 공유기에 있으면 안쪽 주소부터, 아니면 바깥 주소부터.
func addresses(my_public_ip: String) -> Array[Array]:
	var inside: Array[Array] = []
	for ip in local_ips:
		inside.append([ip, local_port])
	var outside: Array[Array] = []
	if public_ip != "":
		outside.append([public_ip, public_port])
	return inside + outside if public_ip == my_public_ip else outside + inside


static func _put_ip(data: StreamPeerBuffer, ip: String) -> void:
	var parts := ip.split(".")
	for i in 4:
		data.put_u8(int(parts[i]) if parts.size() == 4 else 0)


static func _get_ip(data: StreamPeerBuffer) -> String:
	var parts: Array[String] = []
	for i in 4:
		parts.append(str(data.get_u8()))
	var ip := ".".join(parts)
	return "" if ip == "0.0.0.0" else ip


static func _sum(bytes: PackedByteArray) -> int:
	var sum := 7
	for b in bytes:
		sum = (sum * 31 + b) % 251
	return sum

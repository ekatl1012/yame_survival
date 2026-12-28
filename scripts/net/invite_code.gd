class_name InviteCode
extends RefCounted
## 초대 코드: 서로를 찾아갈 주소를 암호로 바꿔 글자로 적은 것.
## 열쇠가 게임 안에 있으므로 소스를 읽고 풀 수는 있다. 그래서 여전히 아는 사람에게만 보내야 한다.

const PREFIX := "YAME-"
const FORMAT := 4 ## 코드의 모양이 바뀌면 올린다.
const LOCAL_MOST := 4
const VERSION_PARTS := 3
const STRICT := 2 ## 종류를 적는 바이트에 함께 적는 표시
const OPEN := 4
const SECRET := "YAME_SURVIVAL invite code" ## 바꾸면 예전 코드를 읽지 못한다.
const SEAL := 8 ## 암호문 앞에 붙는 도장의 바이트 수. 코드가 상했는지 확인하는 데에도 쓴다.
const LEAST := 13 + VERSION_PARTS ## 안쪽 주소가 없는 코드의, 암호로 바꾸기 전의 바이트 수

enum Kind { ROOM, ANSWER }

var kind := Kind.ROOM
var version := Updater.current_version() ## 코드를 만든 쪽의 게임 버전
var token := 0 ## 이 방으로 온 사람이 맞는지 확인하는 수
var public_ip := "" ## 밖에서 보이는 주소. 알아내지 못했으면 비어 있다.
var public_port := 0
var local_port := 0
var is_strict := false ## 상대마다 포트가 달라지는 공유기인지
var is_open := false ## 공유기가 문을 열어 주었는지. 그러면 누구든 바로 찾아올 수 있다.
var local_ips: Array[String] = []


func write() -> String:
	var data := StreamPeerBuffer.new()
	data.put_u8(kind | (STRICT if is_strict else 0) | (OPEN if is_open else 0))
	var numbers := version.split(".")
	for i in VERSION_PARTS:
		data.put_u8(int(numbers[i]) if i < numbers.size() else 0)
	data.put_u32(token)
	_put_ip(data, public_ip)
	data.put_u16(public_port)
	data.put_u16(local_port)
	for ip in local_ips.slice(0, LOCAL_MOST):
		_put_ip(data, ip)
	var bytes := PackedByteArray([FORMAT]) + _lock(data.data_array)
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
	var length := bytes.size() - 1 - SEAL
	if length < LEAST or (length - LEAST) % 4 != 0 or bytes[0] != FORMAT:
		return null
	var plain := _unlock(bytes.slice(1))
	if plain.is_empty():
		return null
	var data := StreamPeerBuffer.new()
	data.data_array = plain
	var code := InviteCode.new()
	var marks := data.get_u8()
	code.kind = Kind.ANSWER if marks & 1 else Kind.ROOM
	code.is_strict = marks & STRICT != 0
	code.is_open = marks & OPEN != 0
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
		if local_port != public_port: # 공유기가 문을 열어 주었으면 안쪽과 같은 포트로 들어온다.
			outside.append([public_ip, local_port])
	return inside + outside if public_ip == my_public_ip else outside + inside


## 이 컴퓨터의 안쪽 주소들. 이어지기 쉬운 것부터: Tailscale 같은 가상망, 집 공유기, 그 밖
static func my_ips() -> Array[String]:
	var list: Array[String] = []
	for ip in IP.get_local_addresses():
		if ip.is_valid_ip_address() and "." in ip and not ip.begins_with("127.") and not ip.begins_with("169.254."):
			list.append(ip)
	list.sort_custom(func(a, b): return _rank(a) < _rank(b))
	return list if list else (["127.0.0.1"] as Array[String])


static func _rank(ip: String) -> int:
	if is_mesh(ip):
		return 0
	return 1 if ip.begins_with("192.168.") else 2 if ip.begins_with("10.") else 3


## Tailscale이 주는 주소(100.64.0.0/10)인지
static func is_mesh(ip: String) -> bool:
	var parts := ip.split(".")
	return parts.size() == 4 and parts[0] == "100" and int(parts[1]) >= 64 and int(parts[1]) < 128


func has_mesh() -> bool:
	return local_ips.any(is_mesh)


## 두 사람이 이어질 길이 있을지. 둘 다 까다로운 공유기인데 문도 열리지 않으면 어렵다.
static func can_meet(a: InviteCode, b: InviteCode) -> bool:
	if a.has_mesh() and b.has_mesh() or a.public_ip == b.public_ip:
		return true
	if a.public_ip == "" or b.public_ip == "":
		return false
	return a.is_open or b.is_open or not a.is_strict or not b.is_strict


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


## 암호로 바꾼다. 도장은 내용으로 만들므로, 같은 내용이면 언제나 같은 코드가 나온다.
static func _lock(plain: PackedByteArray) -> PackedByteArray:
	var seal := _seal(plain)
	return seal + _mix(plain, seal)


## 암호를 푼다. 상했거나 우리 코드가 아니면 빈 배열
static func _unlock(bytes: PackedByteArray) -> PackedByteArray:
	var seal := bytes.slice(0, SEAL)
	var plain := _mix(bytes.slice(SEAL), seal)
	return plain if _seal(plain) == seal else PackedByteArray()


static func _seal(plain: PackedByteArray) -> PackedByteArray:
	return Crypto.new().hmac_digest(HashingContext.HASH_SHA256, (SECRET + " seal").sha256_buffer(), plain).slice(0, SEAL)


## 도장마다 달라지는 AES 열쇠줄(CTR)과 섞는다. 한 번 더 섞으면 원래대로 돌아온다.
static func _mix(bytes: PackedByteArray, seal: PackedByteArray) -> PackedByteArray:
	var counters := PackedByteArray()
	for i in ceili(bytes.size() / 16.0):
		var block := seal.duplicate()
		block.resize(16)
		block[15] = i
		counters.append_array(block)
	var aes := AESContext.new()
	aes.start(AESContext.MODE_ECB_ENCRYPT, (SECRET + " lock").sha256_buffer())
	var stream := aes.update(counters)
	aes.finish()
	var mixed := bytes.duplicate()
	for i in mixed.size():
		mixed[i] ^= stream[i]
	return mixed

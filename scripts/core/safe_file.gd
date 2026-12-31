class_name SafeFile
## 저장 파일을 안전하게 쓴다. 옆에 새로 쓴 뒤 이름을 바꾸므로, 쓰는 도중에 꺼져도 전의 기록이 깨지지 않는다.

const FRESH := ".new" ## 다 쓰기 전까지의 이름
const SPARE := ".bak" ## 마지막으로 잘 읽거나 쓴 기록의 사본. 예전 버전의 게임은 건드리지 않는다.
const BROKEN := ".broken" ## 읽을 수 없어 따로 둔 기록
const MENDED := ".mended" ## 지금 기록에 되돌려 넣은 .broken
const READ_TRIES := 20 ## 켜지는 동안 백신이나 다른 프로그램이 파일을 쥐고 있을 수 있어 여러 번 읽어 본다.
const READ_WAIT := 100 ## ms


## 다 썼으면 true
static func write(path: String, bytes: PackedByteArray) -> bool:
	if _put(path + FRESH, bytes) and DirAccess.rename_absolute(path + FRESH, path) == OK:
		return true
	return _put(path, bytes) # 이름을 바꿀 수 없으면(백신이 붙잡고 있는 때 등) 바로 쓴다.


## 읽을 파일. 이름을 바꾸다가 꺼져서 새로 쓴 것만 남았으면 그것을 제자리로 옮긴다.
static func find(path: String) -> String:
	if not FileAccess.file_exists(path) and FileAccess.file_exists(path + FRESH):
		DirAccess.rename_absolute(path + FRESH, path)
	return path


## JSON으로 적은 기록. 읽지 못하면 조금씩 기다리며 tries번까지 읽어 본다. 끝내 못 읽으면 빈 사전
static func read(path: String, tries := 1) -> Dictionary:
	for i in tries:
		if i > 0:
			OS.delay_msec(READ_WAIT)
		var file := FileAccess.open(path, FileAccess.READ)
		var data := parse(file.get_buffer(file.get_length())) if file != null else {}
		if not data.is_empty():
			return data
	return {}


## 파일의 내용에서 읽은 기록. 읽을 수 없으면 빈 사전
static func parse(bytes: PackedByteArray) -> Dictionary:
	var json := JSON.new()
	return json.data if json.parse(bytes.get_string_from_utf8()) == OK and json.data is Dictionary else {}


## 파일이 있는데 열 수 없으면 true. 안에 멀쩡한 기록이 있을 수 있다.
static func is_held(path: String) -> bool:
	return FileAccess.file_exists(path) and FileAccess.open(path, FileAccess.READ) == null


static func keep_spare(path: String, bytes: PackedByteArray) -> void:
	_put(path + SPARE, bytes)


static func erase(path: String) -> void:
	for name: String in [path, path + FRESH]:
		if FileAccess.file_exists(name):
			DirAccess.remove_absolute(name)


static func _put(path: String, bytes: PackedByteArray) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("저장 실패: %s" % error_string(FileAccess.get_open_error()))
		return false
	var is_done := file.store_buffer(bytes)
	file.close()
	return is_done

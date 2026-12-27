class_name SafeFile
## 저장 파일을 안전하게 쓴다. 옆에 새로 쓴 뒤 이름을 바꾸므로, 쓰는 도중에 꺼져도 전의 기록이 깨지지 않는다.

const FRESH := ".new" ## 다 쓰기 전까지의 이름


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

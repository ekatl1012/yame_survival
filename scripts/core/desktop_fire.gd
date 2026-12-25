class_name DesktopFire
extends RefCounted
## 게임을 꺼도 바탕화면에 남는 모닥불(yame_fire.exe). 게임은 켜고 끄기만 하고, 손님이 남긴 YAME DICE 파일을 가져온다.

const PACKED := "res://assets/fire/yame_fire.exe"
const FOLDER := "user://campfire"
const EXE := FOLDER + "/yame_fire.exe"
const GIFTS := FOLDER + "/gifts" ## 손님이 갈 때마다 .dice 파일이 하나씩 생긴다.

const GUESTS := GIFTS + "/guests.txt" ## 모닥불의 오른쪽 클릭 메뉴가 읽는, 부를 수 있는 손님들
const REGISTRY := "HKCU\\Software\\YAME_FIRE"
const SAME_GUEST := {"rin_mask": "rin"} ## 겉모습만 다른 스킨 -> 손님

const MIN_SIZE := 1
const MAX_SIZE := 5


static func is_supported() -> bool:
	return OS.has_feature("windows") and FileAccess.file_exists(PACKED)


static func is_lit() -> bool:
	return _ask(["--is-on"]) == 1


## 모닥불의 크기(도트 하나의 픽셀 수). 켜져 있으면 바로 바뀐다. 바뀐 뒤의 크기를 돌려준다.
static func get_size() -> int:
	return _ask(["--size"])


static func set_size(size: int) -> int:
	return _ask(["--size", str(clampi(size, MIN_SIZE, MAX_SIZE))])


## 컴퓨터를 켤 때 모닥불도 켜지는지
static func is_auto() -> bool:
	return _ask(["--auto"]) == 1


static func set_auto(is_on: bool) -> bool:
	return _ask(["--auto", "1", _native(GIFTS)] if is_on else ["--auto", "0"]) == 1


## 꺼져 있으면 켜고, 켜져 있으면 끈다. 실행하지 못했으면 false
static func toggle() -> bool:
	return prepare() and OS.create_process(_native(EXE), [_native(GIFTS)]) != -1


## 부를 수 있는 손님들: 스킨을 얻은 인물. 체스 기물은 손님으로 오지 않는다.
static func guests() -> Array[String]:
	var list: Array[String] = []
	for id: String in Skins.LIST:
		var guest: String = SAME_GUEST.get(id, id)
		if id in SaveData.skins and Skins.LIST[id].frames == Skins.PEOPLE and guest not in list:
			list.append(guest)
	return list


## 모닥불의 메뉴에도 같은 손님들이 나오게 적어 둔다. 개발자 모드의 스킨은 적지 않는다.
static func write_guests() -> void:
	if SaveData.is_dev or not DirAccess.dir_exists_absolute(GIFTS):
		return
	var file := FileAccess.open(GUESTS, FileAccess.WRITE)
	if file:
		file.store_string("\n".join(guests()))


## 그 손님이 다음에 오게 한다. 모르는 손님이면 false
static func call_guest(id: String) -> bool:
	return _ask(["--call", id]) == 1


static func dismiss() -> void:
	_ask(["--call", "-"])


## 불러 놓고 아직 기다리는 손님. 없으면 빈 문자열. 모닥불의 메뉴에서 불렀을 수도 있어 모닥불이 적어 둔 것을 읽는다.
static func called() -> String:
	if _ask(["--call"]) != 1:
		return ""
	var lines: Array = []
	OS.execute("reg", ["query", REGISTRY, "/v", "call"], lines)
	for word in " ".join(lines).split(" ", false):
		if Skins.LIST.has(word.strip_edges()):
			return word.strip_edges()
	return ""


## 손님이 남긴 YAME DICE를 가져온다. 파일을 지운 것만 세어서 두 번 받는 일이 없다. 받은 수를 돌려준다.
static func collect() -> int:
	if SaveData.is_dev: # 개발자 모드의 기록에 넣으면 원래 기록에서 사라진다.
		return 0
	var count := 0
	for name in DirAccess.get_files_at(GIFTS) if DirAccess.dir_exists_absolute(GIFTS) else PackedStringArray():
		if name.get_extension() == "dice" and DirAccess.remove_absolute(GIFTS.path_join(name)) == OK:
			SaveData.add_dice()
			count += 1
	return count


## 게임에 든 것과 다르면 꺼내 놓는다. 켜져 있는 동안에는 덮어쓸 수 없으므로, 꺼진 뒤에 바꾸고 그때까지는 옛것을 쓴다.
static func prepare() -> bool:
	DirAccess.make_dir_recursive_absolute(GIFTS)
	var packed := FileAccess.get_file_as_bytes(PACKED)
	if FileAccess.file_exists(EXE) and FileAccess.get_file_as_bytes(EXE) == packed:
		return true
	var file := FileAccess.open(EXE, FileAccess.WRITE)
	if file == null:
		return FileAccess.file_exists(EXE)
	return file.store_buffer(packed)


## 이미 쓰던 모닥불이 있으면 게임에 든 새것으로 바꿔 둔다.
static func renew() -> void:
	if FileAccess.file_exists(EXE):
		prepare()


## 모닥불 프로그램에 묻고 답(종료 코드)을 받는다. 아직 꺼내 놓지 않았으면 -1
static func _ask(arguments: PackedStringArray) -> int:
	return OS.execute(_native(EXE), arguments) if FileAccess.file_exists(EXE) else -1


static func _native(path: String) -> String:
	return ProjectSettings.globalize_path(path).replace("/", "\\")

class_name DesktopFire
extends RefCounted
## 게임을 꺼도 바탕화면에 남는 모닥불(yame_fire.exe). 게임은 켜고 끄기만 하고, 손님이 남긴 YAME DICE 파일을 가져온다.
## 백신이 살피느라 프로그램이 늦게 켜질 수 있어, 파일을 꺼내고 부르는 일은 모두 다른 스레드에서 한다.
## 그래서 답이 필요한 함수는 await로 부른다.

const PACKED := "res://assets/fire/yame_fire.exe"
const FOLDER := "user://campfire"
const EXE := FOLDER + "/yame_fire.exe"
const GIFTS := FOLDER + "/gifts" ## 손님이 갈 때마다 .dice 파일이 하나씩 생긴다.

const GUESTS := GIFTS + "/guests.txt" ## 모닥불의 오른쪽 클릭 메뉴가 읽는, 부를 수 있는 손님들
const REGISTRY := "HKCU\\Software\\YAME_FIRE"
const SAME_GUEST := {"rin_mask": "rin", "callisto_nohat": "callisto", "jagong_casual": "jagong", "jaro_casual": "jaro"} ## 겉모습만 다른 스킨 -> 손님.
const OWN_GUEST: Array[String] = ["yoru_araya"] ## 본래 인물과 따로 오는 다른 모습

const MIN_SIZE := 1
const MAX_SIZE := 5

const ANSWER_TIME := 10000 ## 모닥불 프로그램의 답을 기다리는 시간(ms)
const WORK_TIME := 15000 ## 스레드가 끝나기를 기다리는 시간(ms). 넘으면 두고 간다.
## --state의 답(종료 코드)에 담긴 것. 크기는 STATE_SIZE를 곱해 더한다.
const STATE_LIT := 1
const STATE_AUTO := 2
const STATE_CALLED := 4
const STATE_SIZE := 8

static var _is_busy := false ## 한 번에 하나씩 시킨다.
static var _stuck: Array[Thread] = [] ## 제때 끝나지 않은 스레드


static func is_supported() -> bool:
	return OS.has_feature("windows") and FileAccess.file_exists(PACKED)


## 모닥불의 지금 모습: {is_lit, is_auto, size, called}. 답이 없으면 빈 사전
## called는 불러 놓고 아직 기다리는 손님(없으면 빈 문자열)이다. 모닥불의 메뉴에서 불렀을 수도 있다.
static func state() -> Dictionary:
	var now := _or_empty(await _work(_read_state))
	if now.get("called", "") != "": # 모닥불의 메뉴에서 불렀다.
		SaveData.do_deed("guest")
	return now


## 모닥불의 크기(도트 하나의 픽셀 수). 켜져 있으면 바로 바뀐다.
static func set_size(size: int) -> Dictionary:
	return await _tell(["--size", str(clampi(size, MIN_SIZE, MAX_SIZE))])


## 컴퓨터를 켤 때 모닥불도 켜지는지
static func set_auto(is_on: bool) -> Dictionary:
	return await _tell(["--auto", "1", _native(GIFTS)] if is_on else ["--auto", "0"])


## 꺼져 있으면 켜고, 켜져 있으면 끈다.
static func toggle() -> void:
	await _work(func(): return prepare() and OS.create_process(_native(EXE), [_native(GIFTS)]) != -1)


## 부를 수 있는 손님들: 스킨을 얻은 인물. 체스 기물은 손님으로 오지 않는다.
static func guests() -> Array[String]:
	var list: Array[String] = []
	for id: String in Skins.LIST:
		var guest: String = id if id in OWN_GUEST else SAME_GUEST.get(id, Skins.base(id))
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
	var is_known: bool = await _work(_ask.bind(["--call", id])) == 1
	if is_known:
		SaveData.do_deed("guest")
	return is_known


static func dismiss() -> void:
	await _work(_ask.bind(["--call", "-"]))


## 손님이 남긴 YAME DICE를 가져온다. 파일을 지운 것만 세어서 두 번 받는 일이 없다. 받은 수를 돌려준다.
static func collect() -> int:
	if SaveData.is_dev: # 개발자 모드의 기록에 넣으면 원래 기록에서 사라진다.
		return 0
	var count := 0
	for name in DirAccess.get_files_at(GIFTS) if DirAccess.dir_exists_absolute(GIFTS) else PackedStringArray():
		if name.get_extension() == "dice" and DirAccess.remove_absolute(GIFTS.path_join(name)) == OK:
			SaveData.add_dice()
			count += 1
	if count > 0: # 손님이 다녀갔다.
		SaveData.do_deed("guest")
	return count


## 게임에 든 것과 다르면 꺼내 놓는다. 켜져 있는 동안에는 덮어쓸 수 없으므로, 꺼진 뒤에 바꾸고 그때까지는 옛것을 쓴다.
## 파일을 읽고 쓰므로 스레드에서 부른다.
static func prepare() -> bool:
	DirAccess.make_dir_recursive_absolute(GIFTS)
	if _is_newest():
		return true
	var packed := FileAccess.get_file_as_bytes(PACKED)
	var file := FileAccess.open(EXE, FileAccess.WRITE)
	if file == null:
		return FileAccess.file_exists(EXE)
	return file.store_buffer(packed)


## 꺼내 놓은 것이 게임에 든 것과 같은지
static func _is_newest() -> bool:
	return FileAccess.file_exists(EXE) and FileAccess.get_file_as_bytes(EXE) == FileAccess.get_file_as_bytes(PACKED)


## 모닥불을 꺼내 놓는다. 꺼내지 못했으면 false
static func unpack() -> bool:
	return await _work(prepare) == true


## 이미 쓰던 모닥불이 있으면 게임에 든 새것으로 바꿔 둔다.
static func renew() -> void:
	if FileAccess.file_exists(EXE):
		await _work(prepare)


## 시키고 나서 바뀐 모습을 돌려준다.
static func _tell(arguments: PackedStringArray) -> Dictionary:
	return _or_empty(await _work(func():
		_ask(arguments)
		return _read_state()))


static func _or_empty(answer: Variant) -> Dictionary:
	return answer if answer is Dictionary else {}


## 일을 다른 스레드에서 하고, 화면을 멈추지 않은 채 끝나기를 기다린다. 제때 끝나지 않으면 null
static func _work(job: Callable) -> Variant:
	var tree: SceneTree = Engine.get_main_loop()
	while _is_busy:
		await tree.process_frame
	_is_busy = true
	var thread := Thread.new()
	thread.start(job)
	var limit := Time.get_ticks_msec() + WORK_TIME
	while thread.is_alive() and Time.get_ticks_msec() < limit:
		await tree.process_frame
	_is_busy = false
	if thread.is_alive():
		_stuck.append(thread)
		return null
	return thread.wait_to_finish()


## 스레드에서 부른다. 답이 없으면 빈 사전
static func _read_state() -> Dictionary:
	var code := _ask(["--state"]) if _is_newest() else _ask_old()
	if code < STATE_SIZE:
		return {}
	return {
		is_lit = code & STATE_LIT != 0,
		is_auto = code & STATE_AUTO != 0,
		size = clampi(code / STATE_SIZE, MIN_SIZE, MAX_SIZE),
		called = _read_called() if code & STATE_CALLED else "",
	}


## v2.0.3의 모닥불은 --state를 모르고 불을 켜거나 끈다. 켜져 있어 아직 바꾸지 못했으면 하나씩 묻는다.
static func _ask_old() -> int:
	var size := _ask(["--size"])
	if size < MIN_SIZE:
		return -1
	return size * STATE_SIZE + (STATE_LIT if _ask(["--is-on"]) == 1 else 0) + (STATE_AUTO if _ask(["--auto"]) == 1 else 0) + (STATE_CALLED if _ask(["--call"]) == 1 else 0)


static func _read_called() -> String:
	var lines: Array = []
	OS.execute("reg", ["query", REGISTRY, "/v", "call"], lines)
	for word in " ".join(lines).split(" ", false):
		if Skins.LIST.has(word.strip_edges()):
			return word.strip_edges()
	return ""


## 모닥불 프로그램에 묻고 답(종료 코드)을 받는다. 스레드에서 부른다.
## 아직 꺼내 놓지 않았거나 제때 답하지 않으면 -1
static func _ask(arguments: PackedStringArray) -> int:
	if not FileAccess.file_exists(EXE):
		return -1
	var pid := OS.create_process(_native(EXE), arguments)
	if pid == -1:
		return -1
	var limit := Time.get_ticks_msec() + ANSWER_TIME
	while OS.is_process_running(pid):
		if Time.get_ticks_msec() > limit:
			OS.kill(pid)
			return -1
		OS.delay_msec(10)
	return OS.get_process_exit_code(pid)


static func _native(path: String) -> String:
	return ProjectSettings.globalize_path(path).replace("/", "\\")

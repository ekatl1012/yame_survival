class_name Updater
extends Node
## 깃허브 릴리스에서 새 버전을 확인하고 받는다.
## 게임 내용은 실행 파일 옆의 pck 파일에 들어 있으므로, 그 파일만 새것으로 바꾸고 게임을 다시 켠다.

signal progress(ratio: float)
signal replacing ## 다 받았고, 게임 파일을 바꾸기 시작한다.

const UPDATED_ARG := "--yame-updated" ## 업데이트 직후 다시 켜질 때 붙는다. 또 확인하지 않게 한다.
const CHECK_TIMEOUT := 6.0
const CHECK_TRIES := 2
const DOWNLOAD_TIMEOUT := 120.0
const RENAME_TRIES := 50 ## 백신이 새 파일을 살피는 동안(10초쯤) 쥐고 있을 수 있어 여러 번 해 본다.
const RENAME_WAIT := 0.3

static var trouble := "" ## 이번에 업데이트하지 못한 까닭. 메뉴에 보여 준다.
static var is_replaced := false ## 게임 파일을 새것으로 바꿨다. 지금 게임은 옛 파일의 것이므로 더 진행하면 안 된다.


static func current_version() -> String:
	return ProjectSettings.get_setting("application/config/version", "0.0.0")


static func engine_id() -> String:
	var v := Engine.get_version_info()
	return "%d.%d.%d" % [v.major, v.minor, v.patch]


static func is_newer(a: String, b: String) -> bool:
	var x := a.split(".")
	var y := b.split(".")
	for i in maxi(x.size(), y.size()):
		var p := int(x[i]) if i < x.size() else 0
		var q := int(y[i]) if i < y.size() else 0
		if p != q:
			return p > q
	return false


## 새 버전으로 다시 켰으면 true. 이때 지금 게임은 바로 종료해야 한다.
## 인터넷이 없거나 업데이트에 실패하면 false를 돌려주고, 지금 버전으로 그대로 플레이한다.
## 못 한 까닭은 trouble에 남긴다. is_again은 메뉴에서 다시 확인할 때
func run(is_again := false) -> bool:
	trouble = ""
	if OS.has_feature("editor") or (UPDATED_ARG in OS.get_cmdline_user_args() and not is_again):
		return false
	var pck := OS.get_executable_path().get_basename() + ".pck"
	var url: String = ProjectSettings.get_setting("application/config/update_url", "")
	if url == "" or not FileAccess.file_exists(pck):
		return false
	var manifest := await _fetch_manifest(url)
	if manifest.is_empty():
		return _fail("새 버전이 있는지 확인하지 못했습니다")
	# 고도 버전이 다르면 pck만 바꿔서는 켜지지 않으므로 건너뛴다.
	if manifest.get("engine") != engine_id() or not is_newer(str(manifest.get("version", "0")), current_version()):
		return false
	var data := await _get_url(url + "/YAME_SURVIVAL.pck", DOWNLOAD_TIMEOUT, int(manifest.get("size", 0)))
	if data.is_empty():
		return _fail("새 버전을 받지 못했습니다")
	if _sha256(data) != str(manifest.get("sha256")):
		return _fail("받은 업데이트가 손상되었습니다")
	replacing.emit()
	if not await _replace(pck, data):
		return _fail("게임 파일을 바꾸지 못했습니다")
	is_replaced = true
	if await _restart():
		return true
	return _fail("업데이트했지만 게임을 다시 켜지 못했습니다")


func _fail(reason: String) -> bool:
	trouble = reason
	push_warning("업데이트: " + reason)
	return false


## 백신이 살피는 동안 화면이 멈추지 않게 다른 스레드에서 켠다.
func _restart() -> bool:
	var thread := Thread.new()
	thread.start(func(): return OS.create_process(OS.get_executable_path(), ["--", UPDATED_ARG]) != -1)
	while thread.is_alive():
		await get_tree().process_frame
	return thread.wait_to_finish()


func _fetch_manifest(url: String) -> Dictionary:
	var body := PackedByteArray()
	for i in CHECK_TRIES:
		body = await _get_url(url + "/version.json", CHECK_TIMEOUT)
		if not body.is_empty():
			break
	var json := JSON.new()
	if body.is_empty() or json.parse(body.get_string_from_utf8()) != OK or not json.data is Dictionary:
		return {}
	return json.data


func _sha256(data: PackedByteArray) -> String:
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(data)
	return hash.finish().hex_encode()


## 다 받은 뒤에만 파일을 바꾸고, 실패하면 원래 파일로 되돌린다. 이전 버전은 .old로 남긴다.
func _replace(pck: String, data: PackedByteArray) -> bool:
	var fresh := pck + ".new"
	var old := pck + ".old"
	var file := FileAccess.open(fresh, FileAccess.WRITE)
	if file == null:
		return false
	var written := file.store_buffer(data)
	file.close()
	if not written:
		DirAccess.remove_absolute(fresh)
		return false
	if FileAccess.file_exists(old):
		DirAccess.remove_absolute(old)
	var is_moved := await _rename(pck, old)
	if is_moved and await _rename(fresh, pck):
		return true
	if is_moved:
		await _rename(old, pck)
	var is_written := await _overwrite(pck, data)
	DirAccess.remove_absolute(fresh)
	return is_written


## 다른 프로그램이 파일을 열어 두면 윈도우는 이름을 바꾸지 못하게 하지만, 내용을 고쳐 쓰는 것은 되는 때가 많다.
## 쓴 내용이 받은 것과 다르면 원래 내용으로 되돌린다.
func _overwrite(pck: String, data: PackedByteArray) -> bool:
	var before := FileAccess.get_file_as_bytes(pck)
	if before.is_empty():
		return false
	if _write(pck, data):
		return true
	for i in RENAME_TRIES:
		if _write(pck, before):
			break
		await get_tree().create_timer(RENAME_WAIT).timeout
	return false


## 파일에 쓰고, 그대로 쓰였는지 다시 읽어 확인한다.
func _write(path: String, data: PackedByteArray) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_buffer(data)
	file.close()
	return FileAccess.get_sha256(path) == _sha256(data)


func _rename(from: String, to: String) -> bool:
	for i in RENAME_TRIES:
		if DirAccess.rename_absolute(from, to) == OK:
			return true
		await get_tree().create_timer(RENAME_WAIT).timeout
	return false


## 실패하면 빈 배열을 돌려준다.
func _get_url(url: String, timeout: float, size := 0) -> PackedByteArray:
	var http := HTTPRequest.new()
	http.timeout = timeout
	add_child(http)
	if http.request(url) != OK:
		http.queue_free()
		return PackedByteArray()
	var tick := Timer.new()
	tick.timeout.connect(func(): if size > 0: progress.emit(float(http.get_downloaded_bytes()) / size))
	http.add_child(tick)
	tick.start(0.1)
	var result: Array = await http.request_completed
	http.queue_free()
	if result[0] != HTTPRequest.RESULT_SUCCESS or result[1] != 200:
		push_warning("업데이트: 통신 실패 (결과 %d, 답 %d)" % [result[0], result[1]])
		return PackedByteArray()
	return result[3]

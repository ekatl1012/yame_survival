class_name Updater
extends Node
## 깃허브 릴리스에서 새 버전을 확인하고 받는다.
## 게임 내용은 실행 파일 옆의 pck 파일에 들어 있으므로, 그 파일만 새것으로 바꾸고 게임을 다시 켠다.

signal progress(ratio: float)
signal blocked ## 새 버전을 받았지만 게임 파일이 쓰이고 있어 바꾸지 못했다.

const UPDATED_ARG := "--yame-updated" ## 업데이트 직후 다시 켜질 때 붙는다. 또 확인하지 않게 한다.
const CHECK_TIMEOUT := 5.0
const DOWNLOAD_TIMEOUT := 120.0
const RENAME_TRIES := 10 ## 다른 프로그램이 파일을 잠깐 쥐고 있을 수 있어 여러 번 해 본다.
const RENAME_WAIT := 0.3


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
func run() -> bool:
	if OS.has_feature("editor") or UPDATED_ARG in OS.get_cmdline_user_args():
		return false
	var pck := OS.get_executable_path().get_basename() + ".pck"
	var url: String = ProjectSettings.get_setting("application/config/update_url", "")
	if url == "" or not FileAccess.file_exists(pck):
		return false
	var manifest := await _fetch_manifest(url)
	# 고도 버전이 다르면 pck만 바꿔서는 켜지지 않으므로 건너뛴다.
	if manifest.get("engine") != engine_id() or not is_newer(str(manifest.get("version", "0")), current_version()):
		return false
	var data := await _get_url(url + "/YAME_SURVIVAL.pck", DOWNLOAD_TIMEOUT, int(manifest.get("size", 0)))
	if data.is_empty():
		return false
	if _sha256(data) != str(manifest.get("sha256")):
		push_warning("받은 업데이트가 손상되어 사용하지 않습니다.")
		return false
	if not await _replace(pck, data):
		blocked.emit()
		push_warning("업데이트를 저장하지 못했습니다. 게임 폴더에 쓰기 권한이 있는지 확인하세요.")
		return false
	return OS.create_process(OS.get_executable_path(), ["--", UPDATED_ARG]) != -1


func _fetch_manifest(url: String) -> Dictionary:
	var body := await _get_url(url + "/version.json", CHECK_TIMEOUT)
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
	if not await _rename(pck, old):
		DirAccess.remove_absolute(fresh)
		return false
	if not await _rename(fresh, pck):
		await _rename(old, pck)
		return false
	return true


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
		return PackedByteArray()
	return result[3]

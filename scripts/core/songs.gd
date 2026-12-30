class_name Songs
extends Node
## 노래 파일을 게임 내용(pck)과 따로 받는다. SaveData가 하나 만들어 둔다(자동 로드로 두지 않는 까닭은 Sfx와 같다). 노래가 그대로면 업데이트할 때 다시 받지 않는다.
## 배포할 때 tools/songs.sh가 적은 목록(songs.json)이 pck에 들고, 거기 적힌 것 가운데 없는 것만 메뉴가 뜬 뒤에 받는다.
## 못 받은 노래는 조용할 뿐이고, 게임은 그대로 된다. 편집기에서는 목록이 없어 assets/music의 것을 바로 쓴다.

const LIST := "res://songs.json" ## 노래 이름 -> {"file": 올린 이름(내용이 바뀌면 달라진다), "size", "sha256"}
const HOME := "user://songs"
const MENU := "res://scenes/menu.tscn"
const TIMEOUT := 300.0 ## 한 곡에 쓸 시간(초)
const ROUNDS := 5 ## 못 받은 것이 있으면 다시 해 보는 횟수
const REST := 60.0

static var _me: Songs

var _list := {}
var _open := {} ## 경로 -> 불러 둔 노래(약한 참조)
var _first := "" ## 지금 틀려다 없던 노래. 먼저 받는다.


func _ready() -> void:
	_me = self
	process_mode = PROCESS_MODE_ALWAYS
	if not FileAccess.file_exists(LIST):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(LIST))
	if data is Dictionary:
		_list = data
		_receive()


## 틀 수 있는 노래. 아직 없으면 null
static func open(path: String) -> AudioStreamOggVorbis:
	return _me._take(path) if _me else null


func _take(path: String) -> AudioStreamOggVorbis:
	var kept: WeakRef = _open.get(path)
	if kept and kept.get_ref():
		return kept.get_ref()
	var song: AudioStreamOggVorbis
	var saved := _saved(path.get_file())
	if saved:
		song = AudioStreamOggVorbis.load_from_file(saved)
		if song == null and saved.begins_with(HOME): # 디스크에서 망가진 것. 다음에 다시 받는다.
			DirAccess.remove_absolute(saved)
	elif ResourceLoader.exists(path):
		song = load(path)
	else:
		_first = path.get_file()
	if song:
		_open[path] = weakref(song)
	return song


## 받아 둔 파일. zip을 새로 푼 사람은 실행 파일 옆의 songs 폴더에 이미 있다.
func _saved(song: String) -> String:
	var info: Dictionary = _list.get(song, {})
	if info.is_empty():
		return ""
	for home: String in [HOME, OS.get_executable_path().get_base_dir().path_join("songs")]:
		var path := home.path_join(info.file)
		if FileAccess.file_exists(path):
			var file := FileAccess.open(path, FileAccess.READ)
			if file and file.get_length() == int(info.size):
				return path
	return ""


func _missing() -> Array:
	return _list.keys().filter(func(song): return _saved(song) == "")


func _receive() -> void:
	var url: String = ProjectSettings.get_setting("application/config/update_url", "")
	# 켜는 동안에는 게임의 업데이트가 먼저다.
	while get_tree().current_scene == null or get_tree().current_scene.scene_file_path != MENU:
		await get_tree().create_timer(0.5).timeout
	_clean()
	if url == "" or OS.has_feature("editor") and not "--yame-songs" in OS.get_cmdline_user_args():
		return
	for i in ROUNDS:
		var left := _missing()
		while left:
			while _is_party(): # 다인전의 통신을 느리게 하지 않는다.
				await get_tree().create_timer(1.0).timeout
			var song: String = _first if _first in left else left[0]
			left.erase(song)
			await _fetch(url, _list[song])
		if _missing().is_empty():
			return
		await get_tree().create_timer(REST).timeout


func _is_party() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.get("coop") != null


## 다 받아 맞는지 확인한 뒤에만 제 이름을 붙인다.
func _fetch(url: String, info: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(HOME)
	var path := HOME.path_join(info.file)
	var part := "%s.%d.part" % [path, OS.get_process_id()]
	var http := HTTPRequest.new()
	http.timeout = TIMEOUT
	http.download_file = part
	add_child(http)
	var is_received := false
	if http.request(url.path_join(info.file)) == OK:
		var result: Array = await http.request_completed
		is_received = result[0] == HTTPRequest.RESULT_SUCCESS and result[1] == 200
	http.queue_free()
	if is_received and FileAccess.get_sha256(part) == info.sha256:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
		DirAccess.rename_absolute(part, path)
	elif FileAccess.file_exists(part):
		DirAccess.remove_absolute(part)


## 이제 쓰지 않는 노래와 받다 만 것을 치운다.
func _clean() -> void:
	if not DirAccess.dir_exists_absolute(HOME):
		return
	var used := _list.values().map(func(info): return info.file)
	for file in DirAccess.get_files_at(HOME):
		if not file in used:
			DirAccess.remove_absolute(HOME.path_join(file))

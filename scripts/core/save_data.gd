extends Node
## 외형과 저장한 캐릭터 프로필을 파일로 보관하고, 조작 키를 등록한다. (자동 로드)

const PATH := "user://save.json"
const PALETTES := {
	"hair": ["2b2530", "6b3f2a", "a8683a", "e0b060", "f1e3c0", "b8bcc8", "b23a3a", "e07a9a", "7a4fa8", "3f6fc0", "3f9a8a", "6fa04a"],
	"skin": ["fbe3cf", "f2c9a1", "e0ac7e", "c98f62", "a56c45", "7d4e33", "5a3627", "d9c0c8", "b7cbb0", "a9bfe0", "c7b0de", "9a9aa6"],
	"eyes": ["3a2a24", "8a5230", "c98a2a", "e8c840", "4f9a4a", "2f9a90", "3f7fd0", "2f4fa0", "8a55c0", "d0588a", "c83a3a", "8f95a3"],
}
const DEFAULT_LOOK := {"hair": "6b3f2a", "skin": "f2c9a1", "eyes": "3f7fd0"}
const KEYS := {
	"move_up": [KEY_W, KEY_UP],
	"move_down": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"skill_q": [KEY_Q],
	"skill_e": [KEY_E],
	"skill_r": [KEY_R],
	"attack": [KEY_SPACE],
	"stat_panel": [KEY_C, KEY_TAB],
	"bag": [KEY_I],
	"pause": [KEY_ESCAPE],
}

var look: Dictionary = DEFAULT_LOOK.duplicate()
var records: Array = []


func _ready() -> void:
	for action in KEYS:
		InputMap.add_action(action)
		for key in KEYS[action]:
			InputMap.action_add_event(action, _key(key))
	# 공격 키(space)를 연타하다가 메뉴 버튼이 눌리지 않도록 확인 키는 Enter만 쓴다.
	InputMap.action_erase_events("ui_accept")
	InputMap.action_add_event("ui_accept", _key(KEY_ENTER))
	InputMap.action_add_event("ui_accept", _key(KEY_KP_ENTER))
	load_file()


## 물리 키 위치로 등록해서 한글 입력 상태에서도 조작된다.
func _key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	return event


func set_look(part: String, color: String) -> void:
	look[part] = color
	save_file()


## 저장에 성공하면 true. 실패하면 목록에도 남기지 않는다.
func add_record(record: Dictionary) -> bool:
	records.push_front(record)
	if save_file():
		return true
	records.pop_front()
	return false


func save_file() -> bool:
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file == null:
		push_error("저장 실패: %s" % error_string(FileAccess.get_open_error()))
		return false
	return file.store_string(JSON.stringify({"look": look, "records": records}, "\t"))


func load_file() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not data is Dictionary:
		# 손상된 파일을 덮어쓰지 않도록 따로 남겨 둔다.
		DirAccess.rename_absolute(PATH, PATH + ".broken")
		push_error("저장 파일을 읽을 수 없어 save.json.broken으로 옮겼습니다.")
		return
	var saved_look = data.get("look")
	if saved_look is Dictionary:
		for part in DEFAULT_LOOK:
			look[part] = str(saved_look.get(part, DEFAULT_LOOK[part]))
	if data.get("records") is Array:
		records = data.records.filter(func(r): return r is Dictionary)

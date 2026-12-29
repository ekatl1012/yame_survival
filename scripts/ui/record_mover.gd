class_name RecordMover
extends Control
## 기록 옮기기: 스킨, 업적, 시련 같은 기록을 파일 하나로 내보내거나, 내보낸 파일을 불러와 지금 기록과 합친다.

var _done: Callable ## 불러온 뒤에 뒤의 화면을 새로 그린다.
var _note := UiKit.title("", 24, UiKit.GOLD)
var _moved := false
static var _window: FileDialog ## 파일을 고르는 창


func _init(done: Callable) -> void:
	_done = done


func _ready() -> void:
	UiKit.cover(self, 0.92)
	var v := UiKit.centered(self, 16)
	v.add_child(UiKit.title("기록 옮기기", 36))
	v.add_child(UiKit.title("스킨, 업적, 시련, 도감, YAME DICE를 파일 하나로 옮깁니다\n하던 판의 저장은 옮기지 않습니다", 24, UiKit.MUTED))
	v.add_child(UiKit.title("불러오면 지금 기록과 합쳐지고, 줄어드는 것은 없습니다", 24, UiKit.MUTED))
	var save := UiKit.button("내보내기", _ask.bind(true), 300, true)
	var load_one := UiKit.button("불러오기", _ask.bind(false), 300)
	v.add_child(UiKit.row(16, [save, load_one]))
	_note.custom_minimum_size.y = 34
	v.add_child(_note)
	var back := UiKit.button("뒤로", _close, 240)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(back)
	if SaveData.is_dev:
		save.disabled = true
		load_one.disabled = true
		_note.text = "개발자 모드에서는 옮길 수 없습니다"
	save.grab_focus()


func _ask(is_saving: bool) -> void:
	if is_instance_valid(_window): # 이미 고르는 중이다.
		return
	var window := FileDialog.new()
	window.access = FileDialog.ACCESS_FILESYSTEM
	window.use_native_dialog = true
	window.file_mode = FileDialog.FILE_MODE_SAVE_FILE if is_saving else FileDialog.FILE_MODE_OPEN_FILE
	window.title = "기록 내보내기" if is_saving else "기록 불러오기"
	window.filters = PackedStringArray(["*.json;YAME 기록"])
	window.current_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
	if is_saving:
		window.current_file = RecordFile.NAME
	window.file_selected.connect(func(path: String):
		run(is_saving, path)
		window.queue_free())
	window.canceled.connect(window.queue_free)
	_window = window
	add_child(window)
	window.popup_centered(Vector2i(900, 560))


func run(is_saving: bool, path: String) -> void:
	if is_saving and path.get_extension() == "":
		path += ".json"
	var trouble := RecordFile.export_to(path) if is_saving else RecordFile.import_from(path)
	_note.add_theme_color_override("font_color", UiKit.HP if trouble else UiKit.GOLD)
	_note.text = trouble if trouble else "내보냈습니다: " + path.get_file() if is_saving else "불러와 합쳤습니다"
	_moved = _moved or trouble == "" and not is_saving


func _close() -> void:
	queue_free()
	if _moved:
		_done.call()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_close()

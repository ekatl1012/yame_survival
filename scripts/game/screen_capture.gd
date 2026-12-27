class_name ScreenCapture
extends CanvasLayer
## Tab을 누르면 게임 화면만 그림 파일로 남긴다. 창이 떠 있거나 멈춘 동안에도 찍힌다.

const FOLDER := "YAME_SURVIVAL"
const SPARE := "user://captures" ## 사진 폴더에 쓸 수 없을 때
const MARGIN := 16.0

var _worker: Thread ## 저장하는 중이 아니면 null
var _is_busy := false
var _note: Control
var _note_tween: Tween


func _init() -> void:
	layer = 90
	process_mode = PROCESS_MODE_ALWAYS


## 버튼의 포커스가 Tab으로 옮겨 가지 않게 화면의 부품보다 먼저 받는다. 글을 적는 중이면 그대로 둔다.
func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.is_action("capture") or event.alt_pressed or event.ctrl_pressed or event.meta_pressed:
		return
	if get_viewport().gui_get_focus_owner() is LineEdit or KeyScreen.is_waiting:
		return
	get_viewport().set_input_as_handled()
	if event.is_pressed() and not event.is_echo() and not _is_busy:
		_shoot()


func _shoot() -> void:
	_is_busy = true
	if _note: # 앞의 알림이 그림에 들어가지 않게 한다.
		_note_tween.kill()
		_note.queue_free()
		_note = null
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image() if is_inside_tree() else null
	if image == null or image.is_empty():
		_is_busy = false
		return
	var pictures := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	var folders: Array[String] = [ProjectSettings.globalize_path(SPARE)]
	if pictures != "":
		folders.push_front(pictures.path_join(FOLDER))
	_worker = Thread.new()
	_worker.start(_save.bind(image, folders, file_name(Time.get_datetime_dict_from_system())))


static func file_name(now: Dictionary) -> String:
	return "YAME_%02d%02d%02d_%02d%02d%02d" % [now.year % 100, now.month, now.day, now.hour, now.minute, now.second]


## 다른 스레드에서 돈다. 쓸 수 있는 첫 폴더에 저장한다.
func _save(image: Image, folders: Array[String], title: String) -> void:
	image.convert(Image.FORMAT_RGB8)
	var saved := ""
	for folder in folders:
		if DirAccess.make_dir_recursive_absolute(folder) != OK:
			continue
		var path := folder.path_join(title + ".png")
		var count := 2
		while FileAccess.file_exists(path):
			path = folder.path_join("%s_%d.png" % [title, count])
			count += 1
		if image.save_png(path) == OK:
			saved = path
			break
	if saved != "" and OS.get_name() == "Windows":
		OS.create_process("powershell.exe", copy_arguments(saved))
	_on_saved.call_deferred(saved)


## 윈도우의 클립보드에 그림을 넣는 명령. 되지 않아도 파일은 남는다.
static func copy_arguments(path: String) -> PackedStringArray:
	var quoted := path.replace("/", "\\")
	for quote in ["'", "\u2018", "\u2019", "\u201a", "\u201b"]: # 파워셸은 굽은 따옴표도 작은따옴표로 읽는다.
		quoted = quoted.replace(quote, quote + quote)
	return ["-NoProfile", "-NonInteractive", "-WindowStyle", "Hidden", "-STA", "-Command",
			"Add-Type -AssemblyName System.Windows.Forms, System.Drawing; $i = [System.Drawing.Image]::FromFile('%s'); [System.Windows.Forms.Clipboard]::SetImage($i); $i.Dispose()" % quoted]


func _on_saved(path: String) -> void:
	if _worker == null: # 그사이에 화면을 떠났다.
		return
	_worker.wait_to_finish()
	_worker = null
	_is_busy = false
	var folder := path.get_base_dir()
	_tell("캡처하지 못했습니다" if path == "" else "캡처했습니다\n%s/%s" % ["게임 자료 폴더" if folder.get_file() == SPARE.get_file() else "사진 폴더", folder.get_file()])


## 왼쪽 아래에 잠깐 뜨는 알림
func _tell(text: String) -> void:
	var note := PanelContainer.new()
	_note = note
	note.theme = UiKit.theme()
	note.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.add_theme_stylebox_override("panel", UiKit.box(UiKit.COAL, UiKit.GOLD, true, Vector2(16, 12)))
	note.add_child(UiKit.label(text))
	add_child(note)
	note.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	note.grow_vertical = Control.GROW_DIRECTION_BEGIN
	note.offset_left = MARGIN
	note.offset_bottom = -MARGIN
	_note_tween = create_tween().set_ignore_time_scale()
	_note_tween.tween_interval(Balance.CAPTURE_NOTE)
	_note_tween.tween_property(note, "modulate:a", 0.0, 0.3)
	_note_tween.tween_callback(func():
		note.queue_free()
		_note = null)


func _exit_tree() -> void:
	if _worker:
		_worker.wait_to_finish()
		_worker = null

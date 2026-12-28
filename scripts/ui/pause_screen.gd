class_name PauseScreen
extends Control

const FAILED := "저장하지 못했습니다"

var _game: Game
var _page: VBoxContainer ## 다인전에서만 쓴다.
var _note := UiKit.label("", 24, UiKit.MUTED)


func _init(game: Game) -> void:
	_game = game


func _ready() -> void:
	if _game.coop:
		UiKit.cover(self, 0.6) # 멈추지 않으므로 뒤가 보여야 한다.
		_ask_party(false)
		return
	UiKit.cover(self, 0.82)
	var v := UiKit.centered(self)
	v.add_child(UiKit.title("일시정지"))
	var resume := UiKit.button("계속하기", queue_free, 360, true)
	v.add_child(resume)
	v.add_child(UiKit.button("키 바꾸기", _change_keys, 360))
	if _game.can_save():
		v.add_child(UiKit.button("저장하고 나가기", _save_and_leave, 360))
		_note.text = _hint()
		_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(_note)
	else:
		v.add_child(UiKit.button("메뉴로 나가기", _leave, 360))
	for child in v.get_children(): # 아래 안내가 길어도 버튼은 넓어지지 않는다.
		child.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	resume.grab_focus()


## 다인전: 멈추지 않는다. 저장할 수 없고, 나가기 전에 한 번 더 묻는다.
func _ask_party(is_leaving: bool) -> void:
	if _page:
		_page.get_parent().queue_free()
	_page = UiKit.centered(self, 18)
	_page.add_child(UiKit.title("정말 나갈까요?" if is_leaving else "메뉴", 48))
	var text := "다인전은 멈추지 않습니다. 창을 연 동안에도 맞을 수 있습니다"
	if is_leaving:
		text = "방장이 나가면 모두의 판이 끝납니다" if Party.now.is_host and Party.now.size() > 1 else "나가면 이 판에 다시 들어올 수 없습니다"
	_page.add_child(UiKit.outlined(UiKit.title(text, 24, UiKit.EMBER if is_leaving else UiKit.CREAM)))
	var stay := UiKit.button("계속하기", queue_free, 360, true)
	_page.add_child(stay)
	if not is_leaving:
		_page.add_child(UiKit.button("키 바꾸기", _change_keys, 360))
	_page.add_child(UiKit.button("나가기", _leave if is_leaving else _ask_party.bind(true), 360))
	for child in _page.get_children():
		child.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stay.grab_focus()


func _change_keys() -> void:
	add_child(KeyScreen.new())


func _hint() -> String:
	var lines: Array[String] = []
	if Waves.trial == "" and Waves.play == "":
		lines.append("[%s]에 저장합니다" % RunSave.slot_name(RunSave.slot, RunSave.peek(false)))
	if _game.boss:
		lines.append("보스전은 이 웨이브의 처음부터 다시 시작합니다")
	return "\n".join(lines)


func _save_and_leave() -> void:
	if _game.save_run():
		_leave()
	elif _note.text != FAILED:
		_note.text = FAILED
		_note.add_sibling(UiKit.button("그냥 나가기", _leave, 360))


func _leave() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()

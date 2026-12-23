class_name PauseScreen
extends Control

var _game: Game
var _note := UiKit.label("", 24, UiKit.MUTED)


func _init(game: Game) -> void:
	_game = game


func _ready() -> void:
	UiKit.cover(self, 0.82)
	var v := UiKit.centered(self)
	v.add_child(UiKit.title("일시정지"))
	var resume := UiKit.button("계속하기", queue_free, 360, true)
	v.add_child(resume)
	if _game.can_save():
		v.add_child(UiKit.button("저장하고 나가기", _save_and_leave, 360))
		v.add_child(UiKit.button("저장하지 않고 나가기", _leave, 360))
		_note.text = _hint()
		_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(_note)
	else:
		v.add_child(UiKit.button("메뉴로 나가기", _leave, 360))
	for child in v.get_children(): # 아래 안내가 길어도 버튼은 넓어지지 않는다.
		child.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	resume.grab_focus()


func _hint() -> String:
	var lines: Array[String] = []
	if _game.boss:
		lines.append("보스전은 저장하면 이 웨이브의 처음부터 다시 시작합니다")
	if _game.other_save() > 0:
		lines.append("저장하면 전에 저장한 판(WAVE %d)은 사라집니다" % _game.other_save())
	return "\n".join(lines)


func _save_and_leave() -> void:
	if _game.save_run():
		_leave()
	else:
		_note.text = "저장하지 못했습니다"


func _leave() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()

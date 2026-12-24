class_name DevScreen
extends Control
## 메뉴 구석의 자물쇠를 누르면 뜨는 창. 비밀번호를 넣어 개발자 모드를 켜고, 켜져 있으면 끈다.

signal changed

var _field := LineEdit.new()
var _note := UiKit.label("", 24, UiKit.HP)


func _ready() -> void:
	UiKit.cover(self, 0.86)
	var v := UiKit.centered(self, 16)
	if SaveData.is_dev:
		v.add_child(UiKit.title("개발자 모드", 32))
		v.add_child(UiKit.title("켜져 있습니다. 끄면 원래 기록으로 돌아갑니다.", 24, UiKit.MUTED))
		var off := UiKit.button("끄기", _close_dev, 200, true)
		v.add_child(UiKit.row(16, [UiKit.button("닫기", queue_free, 200), off]))
		off.grab_focus()
		return
	v.add_child(UiKit.title("비밀번호", 32))
	_field.secret = true
	_field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_field.custom_minimum_size = Vector2(416, 52)
	_field.text_submitted.connect(func(_text: String): _try())
	v.add_child(_field)
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.custom_minimum_size.y = 32
	v.add_child(_note)
	v.add_child(UiKit.row(16, [UiKit.button("닫기", queue_free, 200), UiKit.button("열기", _try, 200, true)]))
	_field.grab_focus()


func _try() -> void:
	if SaveData.open_dev(_field.text):
		changed.emit()
		queue_free()
		return
	_field.clear()
	_field.grab_focus()
	_note.text = "비밀번호가 다릅니다. 한/영 키를 확인해 보세요."


func _close_dev() -> void:
	SaveData.close_dev()
	changed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()

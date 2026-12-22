class_name PauseScreen
extends Control


func _ready() -> void:
	UiKit.cover(self, 0.82)
	var v := UiKit.centered(self)
	v.add_child(UiKit.title("일시정지"))
	var resume := UiKit.button("계속하기", queue_free, 340, true)
	v.add_child(resume)
	v.add_child(UiKit.button("메뉴로 나가기", func(): get_tree().change_scene_to_file("res://scenes/menu.tscn"), 340))
	v.add_child(UiKit.title("메뉴로 나가면 이번 판은 저장되지 않습니다", 18, UiKit.MUTED))
	resume.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()

class_name DeathScreen
extends Control
## 사망 화면: 이번 판의 최종 프로필과, 프로필 저장 / 다시 하기 / 메뉴

var _record: Dictionary


func _init(record: Dictionary) -> void:
	_record = record


func _ready() -> void:
	UiKit.cover(self, 0.86)
	var v := UiKit.centered(self, 18)
	v.add_child(UiKit.title("쓰러졌습니다", 72, UiKit.EMBER))
	v.add_child(ProfilePanel.new(_record))
	var save := UiKit.button("프로필 저장", Callable(), 240)
	var retry := UiKit.button("다시 하기", func(): get_tree().reload_current_scene(), 240, true)
	var menu := UiKit.button("메뉴", func(): get_tree().change_scene_to_file("res://scenes/menu.tscn"), 240)
	save.pressed.connect(func():
		save.disabled = SaveData.add_record(_record)
		save.text = "저장됨" if save.disabled else "저장 실패"
		retry.grab_focus())
	v.add_child(UiKit.row(24, [save, retry, menu]))
	retry.grab_focus()

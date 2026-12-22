class_name DeathScreen
extends Control
## 사망 화면: 캐릭터 프로필 보기 / 다시 하기 / 메뉴

var _record: Dictionary
var _page: Control
var _saved := false


func _init(record: Dictionary) -> void:
	_record = record


func _ready() -> void:
	UiKit.cover(self, 0.86)
	_show_choices()


func _new_page() -> VBoxContainer:
	if _page:
		_page.queue_free()
	_page = Control.new()
	_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_page)
	return UiKit.centered(_page)


func _show_choices() -> void:
	var v := _new_page()
	v.add_child(UiKit.title("쓰러졌습니다", 72, UiKit.EMBER))
	var summary := UiKit.row(56)
	for item: Array in [["WAVE", _record.wave], ["레벨", _record.level], ["처치", _record.kills]]:
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		cell.add_child(UiKit.title(str(item[1]), 48))
		cell.add_child(UiKit.title(item[0], 24, UiKit.MUTED))
		summary.add_child(cell)
	v.add_child(summary)
	var profile := UiKit.button("캐릭터 프로필 보기", _show_profile, 340)
	var retry := UiKit.button("다시 하기", func(): get_tree().reload_current_scene(), 340, true)
	var menu := UiKit.button("메뉴", func(): get_tree().change_scene_to_file("res://scenes/menu.tscn"), 340)
	for b: Button in [profile, retry, menu]:
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(b)
	retry.grab_focus()


func _show_profile() -> void:
	var v := _new_page()
	v.add_child(UiKit.title("캐릭터 프로필"))
	v.add_child(ProfilePanel.new(_record))
	var save := UiKit.button("저장됨" if _saved else "프로필 저장", Callable(), 240, true)
	save.disabled = _saved
	var back := UiKit.button("뒤로", _show_choices, 240)
	v.add_child(UiKit.row(24, [save, back]))
	save.pressed.connect(func():
		_saved = SaveData.add_record(_record)
		save.disabled = _saved
		save.text = "저장됨" if _saved else "저장 실패, 다시 시도"
		back.grab_focus())
	(back if _saved else save).grab_focus()

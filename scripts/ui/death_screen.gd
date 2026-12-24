class_name DeathScreen
extends Control
## 판이 끝난 화면: 이번 판의 최종 프로필과, 프로필 저장 / 다시 하기 / 메뉴. 시련을 깼으면 얻은 보상도 보여준다.

var _record: Dictionary
var _cleared: Dictionary ## 깬 시련. 쓰러졌으면 비어 있다.


func _init(record: Dictionary, cleared := {}) -> void:
	_record = record
	_cleared = cleared


func _ready() -> void:
	UiKit.cover(self, 0.86)
	var v := UiKit.centered(self, 18)
	if _cleared.is_empty():
		v.add_child(UiKit.title("쓰러졌습니다", 72, UiKit.EMBER))
	else:
		v.add_theme_constant_override("separation", 12)
		v.add_child(UiKit.title(_cleared.name + " 클리어", 48, UiKit.GOLD))
		v.add_child(UiKit.row(12, [UiKit.title(_reward(1), 32), UiKit.icon(UiKit.YAME_DICE, 1), UiKit.title("YAME DICE +1", 32, UiKit.GOLD)]))
		v.add_child(UiKit.title("지금까지 %d번 깨서 %s (적용 횟수 %s)" % [SaveData.trial_clears(_cleared.id), _reward(SaveData.trial_clears(_cleared.id)), Trials.most_text(_cleared)], 24, UiKit.MUTED))
	v.add_child(ProfilePanel.new(_record))
	var save := UiKit.button("프로필 저장", Callable(), 240)
	var retry := UiKit.button("다시 하기" if _cleared.is_empty() else "다시 도전", func(): get_tree().reload_current_scene(), 240, true)
	var menu := UiKit.button("메뉴", func(): get_tree().change_scene_to_file("res://scenes/menu.tscn"), 240)
	save.pressed.connect(func():
		save.disabled = SaveData.add_record(_record)
		save.text = "저장됨" if save.disabled else "저장 실패"
		retry.grab_focus())
	v.add_child(UiKit.row(24, [save, retry, menu]))
	retry.grab_focus()


func _reward(times: int) -> String:
	return Trials.reward_text(_cleared, times).replace("\n", " ")

class_name DeathScreen
extends Control
## 판이 끝난 화면: 이번 판의 최종 프로필과, 프로필 저장 / 다시 하기 / 메뉴. 시련을 깼으면 얻은 보상도 보여준다.

var _record: Dictionary
var _party_end := "" ## 다인전이 끝난 까닭. 다인전이 아니면 빈 문자열
var _is_party := is_instance_valid(Party.now)
var _coop: Coop ## 다인전이 아니면 null
var _cleared: Dictionary ## 깬 시련. 쓰러졌으면 비어 있다.


func _init(record: Dictionary, cleared := {}, party_end := "", coop: Coop = null) -> void:
	_record = record
	_party_end = party_end
	_cleared = cleared
	_coop = coop


func _ready() -> void:
	UiKit.cover(self, 0.86)
	var v := UiKit.centered(self, 18)
	if _cleared.is_empty():
		v.add_child(UiKit.title("쓰러졌습니다" if _party_end.is_empty() else _party_end, 72 if _party_end.is_empty() else 48, UiKit.GOLD if _party_end.begins_with("승리") else UiKit.EMBER))
	else:
		var tier := int(_record.get("tier", 1))
		v.add_theme_constant_override("separation", 4 if _is_party else 12) # 다인전은 안내가 한 줄 더 있다.
		v.add_child(UiKit.title(Trials.title(_cleared, tier) + " 클리어", 48, UiKit.GOLD))
		v.add_child(UiKit.row(12, [UiKit.title(_reward(1) + (" x%d" % tier if tier > 1 else ""), 32), UiKit.icon(UiKit.YAME_DICE, 1), UiKit.title("YAME DICE +%d" % tier, 32, UiKit.GOLD)]))
		v.add_child(UiKit.title("지금까지 %d번 깨서 %s (적용 횟수 %s)" % [SaveData.trial_clears(_cleared.id), _reward(SaveData.trial_clears(_cleared.id)), Trials.most_text(_cleared)], 24, UiKit.MUTED))
	var profile := ProfilePanel.new(_record)
	v.add_child(profile)
	var save := UiKit.button("프로필 저장", Callable(), 240)
	var retry := UiKit.button("다시 하기" if _cleared.is_empty() else "다시 도전", func(): get_tree().reload_current_scene(), 240, true)
	var menu := UiKit.button("메뉴", func(): get_tree().change_scene_to_file("res://scenes/menu.tscn"), 240)
	save.pressed.connect(func():
		save.disabled = SaveData.add_record(_record)
		save.text = "저장됨" if save.disabled else "저장 실패"
		retry.grab_focus())
	save.visible = _record.get("play", "") != Practice.PLAY # 연습은 전적에 남기지 않는다.
	if not _is_party:
		v.add_child(UiKit.row(24, [save, retry, menu]))
		retry.grab_focus()
		return
	var table := ResultTable.new(_coop)
	profile.add_sibling(table)
	profile.visible = false
	var turn := UiKit.button("내 프로필", Callable(), 200)
	turn.pressed.connect(func():
		profile.visible = not profile.visible
		table.visible = not profile.visible
		turn.text = "결과표" if profile.visible else "내 프로필")
	retry.queue_free()
	retry = menu # 저장한 뒤에 초점이 갈 버튼
	if not Party.is_on(): # 연결이 끊어졌다.
		v.add_child(UiKit.row(24, [turn, save, menu]))
		if _coop and _coop.keeper and _coop.keeper.saved_wave > 0:
			v.add_child(UiKit.title("WAVE %d까지 방장에게 저장되어 있습니다. 방장이 이어 하면 내 캐릭터로 다시 들어올 수 있습니다" % _coop.keeper.saved_wave, 24, UiKit.MUTED))
		if _coop and _coop.duel and _coop.duel.is_cut:
			v.add_child(UiKit.title("방장과 연결이 끊어져 그때의 점수로 승패를 정했습니다", 24, UiKit.MUTED))
		menu.grab_focus()
		return
	var room := UiKit.button("방으로", _back_to_room, 240, true)
	retry = room
	v.add_child(UiKit.row(24, [turn, save, room, menu]))
	var note := UiKit.title("메뉴로 가면 방이 닫히고 모두 나가게 됩니다" if Party.now.is_host else "방으로 돌아가면 같은 사람들과 바로 다시 할 수 있습니다", 24, UiKit.MUTED)
	v.add_child(note)
	Party.now.failed.connect(_on_broken.bind(room, menu, note))
	room.grab_focus()


## 결과를 보는 사이에 방이 닫혔다.
func _on_broken(reason: String, room: Button, menu: Button, note: Label) -> void:
	room.disabled = true
	note.text = reason
	menu.grab_focus()


## 연결을 끊지 않고 메뉴로 간다. 메뉴는 방을 바로 연다.
func _back_to_room() -> void:
	Party.now.come_back()
	get_tree().change_scene_to_file("res://scenes/menu.tscn")


func _reward(times: int) -> String:
	return Trials.reward_text(_cleared, times).replace("\n", " ")

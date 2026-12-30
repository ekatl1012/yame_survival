class_name PauseScreen
extends Control

const FAILED := "저장하지 못했습니다"

const PART_TIME := 1.5

var _is_parting := false
var _game: Game
var _page: VBoxContainer ## 다인전에서만 쓴다.
var _note := UiKit.label("", 24, UiKit.MUTED)


func _init(game: Game) -> void:
	_game = game


func _ready() -> void:
	if _game.coop:
		UiKit.cover(self, 0.6) # 멈추지 않으므로 뒤가 보여야 한다.
		_show_embers()
		_ask_party(false)
		return
	UiKit.cover(self, 0.82)
	_show_embers()
	var v := UiKit.centered(self)
	v.add_child(UiKit.title("일시정지"))
	var resume := UiKit.button("계속하기", queue_free, 360, true)
	v.add_child(resume)
	v.add_child(UiKit.button("키 바꾸기", _change_keys, 360))
	v.add_child(_sounds())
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


## 노래와 효과음의 크기를 바꾸는 버튼
func _sounds() -> HBoxContainer:
	return UiKit.row(8, [_game.song.button(176), Sfx.button(176)])


## 지금까지 쌓인 불씨 규칙을 옆에 적어 둔다.
func _show_embers() -> void:
	if not Ember.counts().is_empty():
		var card := EmberCard.new([])
		card.position = Hud.EMBER_AT
		add_child(card)


## 다인전: 멈추지 않는다. 방장은 저장할 칸을 고르고 나가고, 다른 사람은 나가기 전에 한 번 더 묻는다.
func _ask_party(is_leaving: bool) -> void:
	if _page:
		_page.get_parent().queue_free()
	_page = UiKit.centered(self, 18)
	_page.add_child(UiKit.title("정말 나갈까요?" if is_leaving else "메뉴", 48))
	var text := "다인전은 멈추지 않습니다. 창을 연 동안에도 맞을 수 있습니다"
	if is_leaving:
		text = _leaving_text()
	_page.add_child(UiKit.outlined(UiKit.title(text, 24, UiKit.EMBER if is_leaving else UiKit.CREAM)))
	var stay := UiKit.button("계속하기", queue_free, 360, true)
	_page.add_child(stay)
	if not is_leaving:
		_page.add_child(UiKit.button("키 바꾸기", _change_keys, 360))
		_page.add_child(_sounds())
		if Party.now.is_host and Party.now.takes_late():
			_page.add_child(UiKit.button("친구 부르기", func(): add_child(InviteScreen.new()), 360))
	var can_save := _game.coop.keeper != null and _game.coop.keeper.can_save()
	if is_leaving and can_save:
		_page.add_child(UiKit.button("저장하고 나가기", _pick_slot, 360))
	else:
		_page.add_child(UiKit.button("나가기", _leave if is_leaving else _ask_party.bind(true), 360))
	for child in _page.get_children():
		child.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stay.grab_focus()


func _leaving_text() -> String:
	var keeper := _game.coop.keeper
	if not Party.now.is_host:
		if keeper and Party.now.takes_late():
			return "내 캐릭터는 방장에게 맡겨 둡니다\n방장의 초대 코드로 다시 참가하면 웨이브가 끝날 때 이어서 합니다"
		return "나가면 이 판에 다시 들어올 수 없습니다"
	var text := "방장이 나가면 모두의 판이 끝납니다" if Party.now.size() > 1 else "나가면 이 판이 끝납니다"
	if keeper and keeper.can_save():
		text += "\nWAVE %d까지 저장되고, 멀티 플레이의 방에서 이어 할 수 있습니다" % keeper.saved_wave
	return text


## 저장할 칸을 고르게 한다. 고른 칸에 남겼으면 나간다.
func _pick_slot() -> void:
	var saves := SaveScreen.new(_game.coop != null, _game)
	saves.picked.connect(_leave)
	add_child(saves)


func _change_keys() -> void:
	add_child(KeyScreen.new())


func _hint() -> String:
	var lines: Array[String] = []
	if Waves.trial == "" and Waves.play == "":
		lines.append("지금 칸은 [%s]입니다. 저장할 때 다른 칸을 고를 수 있습니다" % RunSave.slot_name(RunSave.slot, RunSave.peek(false)))
	if _game.boss:
		lines.append("보스전은 이 웨이브의 처음부터 다시 시작합니다")
	return "\n".join(lines)


func _save_and_leave() -> void:
	if Waves.trial == "" and Waves.play == "": # 시련과 연속 보스전 같은 놀이는 한 판씩만 남긴다.
		_pick_slot()
	elif _game.save_run():
		_leave()
	elif _note.text != FAILED:
		_note.text = FAILED
		_note.add_sibling(UiKit.button("그냥 나가기", _leave, 360))


## 친구를 부르는 창이 열려 있는지
func is_inviting() -> bool:
	return get_children().any(func(child): return child is InviteScreen)


func _leave() -> void:
	var keeper := _game.coop.keeper if _game.coop else null
	if keeper and keeper.part(): # 방장이 받을 때까지, 오래 걸려도 PART_TIME까지만 기다린다.
		if _is_parting:
			return
		_is_parting = true
		keeper.parted.connect(_go)
		await get_tree().create_timer(PART_TIME).timeout
	_go()


func _go() -> void:
	if not is_inside_tree():
		return
	get_tree().change_scene_to_file("res://scenes/menu.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()

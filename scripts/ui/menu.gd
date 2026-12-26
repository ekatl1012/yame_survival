class_name Menu
extends Node2D
## 메인 메뉴: 캐릭터 전적 보기 / 플레이 / 커스터마이징

const SCENE_ZOOM := 7.0
const HERO_ZOOM := 5.0
const LOGO := preload("res://assets/ui/logo_pixel.png")
const TITLE := preload("res://assets/ui/title_pixel.png")
const LOCK := preload("res://assets/ui/lock.png")
const STYLE_TABS := {"머리": ["hair_style", ["hair"]], "눈": ["eye_style", ["eyes", "eyes2"]], "옷": ["outfit", ["dye"]], "체격": ["body", ["skin"]]} ## 이름 -> [종류의 갈래, 색들]

var _ui := Control.new()
var _page: Control
var _camp := Node2D.new()
var _hero := HeroSprite.new()
var _room: PartyScreen ## 열려 있는 멀티 플레이 화면


func _ready() -> void:
	if not Party.is_gathered():
		Party.close()
	Fighter.is_busy = false
	# 밤의 들판에 모닥불을 피워 두고, 캐릭터가 곁에 서 있는다.
	var ground := Ground.new()
	ground.scale = Vector2.ONE * SCENE_ZOOM
	ground.modulate = Color(0.34, 0.3, 0.32)
	add_child(ground)
	_camp.position = Vector2(960, 590)
	add_child(_camp)
	_camp.add_child(Campfire.new(SCENE_ZOOM))
	_hero.position = Vector2(-190, 6)
	_camp.add_child(_hero)
	var layer := CanvasLayer.new()
	add_child(layer)
	UiKit.cover(_ui)
	layer.add_child(_ui)
	_show_main()
	if Party.is_gathered(): # 다인전이 끝나고 방으로 돌아왔다.
		_open_party()


## 방에서 커스터마이징을 누르면 방을 잠시 가리고, 메인 화면으로 돌아올 때 다시 보인다.
func _open_party() -> void:
	_room = PartyScreen.new()
	_room.dressing.connect(func():
		_room.visible = false
		_show_customize())
	_ui.add_child(_room)


func _process(delta: float) -> void:
	_hero.animate(Vector2.RIGHT, false, delta)


## 하위 화면에서는 배경을 어둡게 해서 내용이 잘 보이게 한다.
func _new_page(dim := 0.86) -> Control:
	if _page:
		_page.queue_free()
	_page = Control.new()
	_ui.add_child(_page)
	UiKit.cover(_page, dim)
	return _page


func _show_main() -> void:
	_hero.set_look(SaveData.look)
	_hero.set_zoom(HERO_ZOOM)
	var page := _new_page(0.0)
	var logo := UiKit.icon(LOGO, 3)
	logo.position = Vector2(84, 62)
	page.add_child(logo)
	var title := UiKit.icon(TITLE, 3)
	title.position = Vector2(284, 104)
	page.add_child(title)

	var v := VBoxContainer.new()
	v.position = Vector2(100, 324)
	v.add_theme_constant_override("separation", 10)
	page.add_child(v)
	var play := UiKit.button("플레이", _show_play, 360, true)
	play.custom_minimum_size.y = 76
	play.add_theme_font_size_override("font_size", 48)
	v.add_child(play)
	v.add_child(UiKit.button("멀티 플레이", _open_party, 360))
	v.add_child(UiKit.row(14, [
		UiKit.button("튜토리얼", func(): _ui.add_child(TutorialScreen.new()), 173),
		UiKit.button("도감", func(): _ui.add_child(CodexScreen.new()), 173),
	]))
	v.add_child(UiKit.button("캐릭터 전적 보기", _show_records, 360))
	v.add_child(UiKit.button("커스터마이징", _show_customize, 360))
	play.grab_focus()
	if is_instance_valid(_room) and not _room.visible:
		_room.move_to_front() # 새로 만든 메인 화면보다 앞에 둔다.
		_room.come_back()

	var version := UiKit.label("v" + Updater.current_version() + ("   개발자 모드" if SaveData.is_dev else ""), 20, UiKit.MUTED)
	version.position = Vector2(480, 668)
	page.add_child(version)
	if not Updater.trouble.is_empty():
		page.add_child(_update_retry())
	page.add_child(_dev_lock())
	if DesktopFire.is_supported():
		var fire := FireButton.new()
		fire.pressed.connect(func(): _ui.add_child(FireScreen.new()))
		page.add_child(fire)


## 켤 때 업데이트하지 못했으면 버전 위에 까닭과 다시 확인하는 버튼을 놓는다.
func _update_retry() -> Control:
	var retry := UiKit.button("업데이트 다시 확인", func(): get_tree().change_scene_to_file("res://scenes/boot.tscn"), 240)
	var line := UiKit.row(14, [retry, UiKit.label(Updater.trouble, 20, UiKit.MUTED)])
	line.position = Vector2(480, 604)
	return line


## 구석에 희미하게 놓인 자물쇠. 비밀번호를 넣으면 개발자 모드가 켜진다.
func _dev_lock() -> Button:
	var b := Button.new()
	b.icon = UiKit.scaled(LOCK, 2)
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.position = Vector2(1230, 670)
	b.modulate = UiKit.GOLD if SaveData.is_dev else Color(1, 1, 1, 0.22)
	b.pressed.connect(func():
		var screen := DevScreen.new()
		screen.changed.connect(_show_main)
		_ui.add_child(screen))
	return b


## 혼자 하는 플레이: 일반전과 시련
func _show_play() -> void:
	var v := UiKit.centered(_new_page(), 16)
	v.add_child(UiKit.title("플레이"))
	var first := UiKit.button("일반전", _open_saves, 420, true)
	v.add_child(first)
	v.add_child(UiKit.button("시련", func(): _ui.add_child(TrialScreen.new()), 420))
	v.add_child(UiKit.button("뒤로", _show_main, 420))
	for child in v.get_children():
		child.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	first.grab_focus()


## 저장한 판이 하나도 없으면 첫 칸으로 바로 시작한다.
func _open_saves() -> void:
	if range(1, SaveData.save_slots + 1).all(func(at): return RunSave.peek(false, at).is_empty()):
		RunSave.slot = 1
		_play()
		return
	var saves := SaveScreen.new()
	saves.picked.connect(_play)
	_ui.add_child(saves)


func _play() -> void:
	Waves.trial = ""
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _show_customize() -> void:
	var v := UiKit.centered(_new_page(), 14)
	v.add_child(UiKit.title("커스터마이징"))
	var panel := PanelContainer.new()
	v.add_child(panel)
	var view := HeroView.new(SaveData.look, 6, 5)
	var turn := UiKit.button("돌려 보기", func():
		view.facing = {Vector2.DOWN: Vector2.RIGHT, Vector2.RIGHT: Vector2.UP, Vector2.UP: Vector2.LEFT, Vector2.LEFT: Vector2.DOWN}[view.facing], 200)
	turn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 16)
	left.add_child(view)
	left.add_child(turn)
	if not is_instance_valid(_room): # 방에 들어온 뒤에는 이름을 바꾸지 않는다.
		left.add_child(nickname_field())
	var tabs := UiKit.row(8)
	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(568, 440)
	right.add_theme_constant_override("separation", 14)
	right.add_child(tabs)
	var pages: Array[Control] = []
	var open_tab := func(index: int):
		for i in pages.size():
			if pages[i] is StylePicker:
				pages[i].leave()
			pages[i].visible = i == index
			tabs.get_child(i).theme_type_variation = "PrimaryButton" if i == index else ""
		view.set_look(SaveData.look)
		pages[index].refresh()
	for title: String in STYLE_TABS:
		var picker := StylePicker.new(STYLE_TABS[title][0], STYLE_TABS[title][1])
		picker.changed.connect(view.set_look)
		pages.append(picker)
		tabs.add_child(UiKit.button(title, open_tab.bind(pages.size() - 1), 106))
	var skins := SkinPicker.new()
	skins.picked.connect(func(): view.set_look(SaveData.look))
	pages.append(skins)
	tabs.add_child(UiKit.button("스킨", open_tab.bind(pages.size() - 1), 106))
	for tab in tabs.get_children():
		tab.custom_minimum_size.y = 44
		tab.add_theme_font_size_override("font_size", 24)
	for page in pages:
		right.add_child(page)
	open_tab.call(0)
	panel.add_child(UiKit.row(40, [left, right]))
	var back := UiKit.button("완료", _show_main, 240, true)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(back)
	back.grab_focus()


static func nickname_field() -> LineEdit:
	var field := LineEdit.new()
	field.text = SaveData.nickname
	field.placeholder_text = "닉네임"
	field.max_length = SaveData.NICKNAME_LENGTH
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.custom_minimum_size = Vector2(230, 52)
	field.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	field.text_changed.connect(SaveData.set_nickname)
	# 한글의 마지막 글자는 조합이 끝나지 않은 채 창을 벗어나면 text_changed가 오지 않는다.
	field.editing_toggled.connect(func(editing: bool):
		if not editing:
			SaveData.set_nickname(field.text))
	return field


func _show_records() -> void:
	var v := UiKit.centered(_new_page())
	v.add_child(UiKit.title("캐릭터 전적"))
	if SaveData.best_wave > 0:
		v.add_child(UiKit.title("최고 웨이브 %d" % SaveData.best_wave, 32, UiKit.GOLD))
	var back := UiKit.button("뒤로", _show_main, 240)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if SaveData.records.is_empty():
		v.add_child(UiKit.title("아직 저장한 프로필이 없습니다", 24, UiKit.CREAM))
		v.add_child(UiKit.title("쓰러진 뒤 캐릭터 프로필에서 저장하면 여기에 모입니다", 24, UiKit.MUTED))
	else:
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(330, 400)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.follow_focus = true
		var margin := MarginContainer.new()
		margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for side in ["left", "right", "top", "bottom"]:
			margin.add_theme_constant_override("margin_" + side, 14)
		scroll.add_child(margin)
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 14)
		margin.add_child(list)
		var holder := VBoxContainer.new()
		holder.custom_minimum_size = Vector2(768, 408)
		v.add_child(UiKit.row(20, [scroll, holder]))
		var show_record := func(index: int):
			for old in holder.get_children():
				old.queue_free()
			holder.add_child(ProfilePanel.new(SaveData.records[index]))
		var group := ButtonGroup.new()
		for i in SaveData.records.size():
			var r: Dictionary = SaveData.records[i]
			var b := UiKit.button("%s %d   레벨 %d\n%s" % [Trials.find(str(r.get("trial", ""))).get("name", "WAVE"), int(r.get("wave", 1)), int(r.get("level", 1)), str(r.get("date", ""))], show_record.bind(i))
			b.add_theme_font_override("font", UiKit.REGULAR)
			b.add_theme_font_size_override("font_size", 24)
			b.toggle_mode = true
			b.button_group = group
			b.button_pressed = i == 0
			list.add_child(b)
		show_record.call(0)
	v.add_child(back)
	back.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_show_main()

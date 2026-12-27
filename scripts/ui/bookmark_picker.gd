class_name BookmarkPicker
extends Control
## 책갈피 세 장에 베낄 스킬을 꽂는 창. 장을 고르고 스킬을 누르면 그 장에 꽂힌다.
## 도감에 적힌(한 번이라도 쓰러뜨린) 보스의 스킬만 밝게 보인다.

const LOCK := preload("res://assets/ui/lock.png")
const PAPER := Color("ffe9a8")
const LEFT := 56.0 ## 장 목록이 시작하는 자리
const LIST_LEFT := 420.0 ## 보스 목록이 시작하는 자리
const TOP := 106.0
const ROW := 48.0
const COLUMN := 440.0 ## 왼쪽 줄에서 오른쪽 줄까지
const LIST_WIDTH := 852.0
const LIST_HEIGHT := 418.0 ## 한 번에 보이는 높이. 더 많으면 휠로 넘긴다.
const CELL := Vector2(48, 46)
const NAME_WIDTH := 160.0
const TEXT_WIDTH := 1160.0
const TEXT_TOP := 528.0 ## 스킬 설명. 네 줄까지 들어간다.

var _player: Player
var _page := 0 ## 지금 고른 장
var _pages: Array[Dictionary] = [] ## 장마다 {button, icon, name}
var _cells := {} ## 스킬 -> 버튼
var _switches := UiKit.label("", 24, UiKit.MUTED)
var _text := UiKit.label("", 24)
var _remove: Button


func _init(player: Player) -> void:
	_player = player


func _ready() -> void:
	UiKit.cover(self, 1.0)
	z_index = 2 # 밑에 깔린 창의 화살표 단추보다 위
	mouse_filter = Control.MOUSE_FILTER_STOP
	_place(UiKit.title("책갈피", 48, PAPER), Rect2(0, 12, 1280, 60))
	_switches.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(_switches, Rect2(0, 70, 1280, 32))
	for i in Damyeon.PAGES:
		_add_page(i)
	_add_bosses()
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(_text, Rect2(0, TEXT_TOP, 1280, 124))
	_remove = UiKit.button("빼기", _pull_out)
	var close := UiKit.button("닫기  Esc", queue_free)
	for b: Button in [_remove, close]:
		b.focus_mode = Control.FOCUS_NONE
	_place(UiKit.row(16, [_remove, close]), Rect2(0, 654, 1280, 56))
	_update()


func _place(c: Control, rect: Rect2) -> void:
	c.position = rect.position
	c.size = rect.size
	add_child(c)


func _add_page(i: int) -> void:
	var b := _button(func():
		_page = i
		_update())
	_place(b, Rect2(LEFT, TOP + 26 + i * 128, 340, 108))
	var number := UiKit.label(str(i + 1), 32, UiKit.GOLD, UiKit.BOLD)
	_put(b, number, Rect2(18, 0, 30, 108))
	var picture := UiKit.icon(LOCK, 3)
	_put(b, picture, Rect2(56, 18, 72, 72))
	var name_label := UiKit.label("", 24)
	_put(b, name_label, Rect2(144, 0, 190, 108))
	for l: Label in [number, name_label]:
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_pages.append({"button": b, "icon": picture, "name": name_label})


## 보스마다 한 줄씩, 베낄 수 있는 스킬을 늘어놓는다.
func _add_bosses() -> void:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_place(scroll, Rect2(LIST_LEFT, TOP, LIST_WIDTH, LIST_HEIGHT))
	var list := Control.new()
	list.mouse_filter = Control.MOUSE_FILTER_PASS # 휠이 스크롤까지 닿게 한다.
	var rows := ceili(Damyeon.BOOK.size() / 2.0)
	list.custom_minimum_size = Vector2(LIST_WIDTH - 24.0, rows * ROW)
	scroll.add_child(list)
	var i := 0
	for boss: String in Damyeon.BOOK:
		var at := Vector2(floorf(i / float(rows)) * COLUMN, (i % rows) * ROW)
		i += 1
		var is_known := SaveData.wins(boss) > 0
		var name_label := UiKit.label(_boss_name(boss) if is_known else "???", 24, UiKit.CREAM if is_known else UiKit.MUTED)
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_put(list, name_label, Rect2(at, Vector2(NAME_WIDTH, CELL.y)))
		for j in Damyeon.BOOK[boss].size():
			var skill: String = Damyeon.BOOK[boss][j]
			var b := _button(_pick.bind(skill))
			b.mouse_entered.connect(_describe.bind(skill))
			b.mouse_exited.connect(_describe.bind(""))
			_put(list, b, Rect2(at + Vector2(NAME_WIDTH + j * 56, 0), CELL))
			b.mouse_filter = Control.MOUSE_FILTER_PASS
			_put(b, UiKit.icon(Techs.icon(Techs.SKILLS[skill].picture), 2, Color.WHITE if is_known else Color(0.24, 0.22, 0.24)), Rect2(Vector2.ZERO, CELL))
			if not is_known:
				_put(b, UiKit.icon(LOCK, 2, UiKit.MUTED), Rect2(Vector2.ZERO, CELL))
			_cells[skill] = b


static func _boss_name(id: String) -> String:
	for boss: Dictionary in Codex.BOSSES:
		if boss.id == id:
			return boss.name
	return ""


func _button(action: Callable) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(action)
	return b


func _put(b: Control, c: Control, rect: Rect2) -> void:
	c.position = rect.position
	c.size = rect.size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(c)


## 고른 장에 꽂고, 비어 있는 다음 장으로 넘어간다.
func _pick(skill: String) -> void:
	if not _player.damyeon.put(_page, skill):
		_describe(skill)
		return
	var empty := _player.damyeon.pages.find("")
	if empty >= 0:
		_page = empty
	_update()


func _pull_out() -> void:
	_player.damyeon.put(_page, "")
	_update()


func _update() -> void:
	var damyeon := _player.damyeon
	_switches.text = "꽂힌 스킬을 바꾸는 것은 웨이브마다 한 번: %s" % ("지금 바꿀 수 있음" if _player.techs.switches > 0 else "다음 웨이브에 바꿀 수 있음")
	for i in _pages.size():
		var skill := damyeon.skill_at(i)
		var part: Dictionary = _pages[i]
		UiKit.style_cell(part.button, UiKit.NIGHT, UiKit.GOLD if i == _page else Color("6b5443"))
		part.icon.texture = UiKit.scaled(Techs.icon(Techs.SKILLS[skill].picture), 3)
		part.name.text = Techs.SKILLS[skill].name + ("" if damyeon.pages[i] != "" else "\n(기초 마법)")
		part.name.add_theme_color_override("font_color", UiKit.CREAM if damyeon.pages[i] != "" else UiKit.MUTED)
	for skill: String in _cells:
		UiKit.style_cell(_cells[skill], UiKit.NIGHT, UiKit.GOLD if skill in damyeon.pages else Color("6b5443"))
	_remove.disabled = damyeon.pages[_page] == "" or _player.techs.switches <= 0
	_describe("")


func _describe(skill: String) -> void:
	if skill == "":
		_text.text = "장을 고르고 스킬을 누르면 꽂힙니다.\n보스를 쓰러뜨려 도감에 적으면 그 보스의 스킬을 베낄 수 있습니다."
		return
	if not Damyeon.is_known(skill):
		_text.text = "아직 도감에 없는 보스의 스킬입니다."
		return
	var info: Dictionary = Techs.SKILLS[skill]
	var state := ""
	if skill in _player.damyeon.pages:
		state = ", %d장에 꽂혀 있음" % (_player.damyeon.pages.find(skill) + 1)
	elif _player.damyeon.pages[_page] != "" and _player.techs.switches <= 0:
		state = ", 다음 웨이브에 바꿀 수 있음"
	_text.text = "%s: MP %d, 쿨타임 %s초%s%s\n%s" % [info.name, roundi(Damyeon.copy_mp(skill)), String.num(info.cooldown / 2.0, 1).trim_suffix(".0"),
		", 최대 체력의 10%를 잃음" if _player.damyeon.has_backlash(skill) else "", state, UiKit.wrap(SaveData.key_text(info.text.replace("\n", " ")), TEXT_WIDTH)]


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("profile"):
		queue_free()
	elif not event is InputEventKey:
		return
	get_viewport().set_input_as_handled()

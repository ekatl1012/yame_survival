class_name VoteScreen
extends Control
## 모닥불의 배신자: 웨이브 사이에 쫓아낼 사람을 고르는 화면. 누가 투표했는지는 바로 보이고, 표는 모두 모인 뒤에 보인다.

const CARD := Vector2(270, 176)
const COLUMNS := 4
const LOCK_TIME := 0.4 ## 앞의 창에서 누르던 손이 바로 정하지 않게 잠깐 기다린다.

var _traitor: Traitor
var _clock := 0.0
var _cards := {} ## 번호 -> 버튼
var _marks := {} ## 번호 -> 이름 아래의 글
var _picked := -1 ## 내가 고른 번호. 고르지 않았으면 음수
var _title := UiKit.title("배신자는 누구일까요?", 48)
var _note := UiKit.title("", 24, UiKit.MUTED)
var _skip := UiKit.button("넘어가기", _pick.bind(Traitor.SKIP), 260)


func _init(traitor: Traitor) -> void:
	_traitor = traitor


func _ready() -> void:
	UiKit.cover(self, 0.92)
	var v := UiKit.centered(self, 18)
	v.add_child(_title)
	v.add_child(UiKit.title("지난 투표 뒤로 불이 %d번 줄었습니다" % _traitor.fouls, 24, UiKit.EMBER))
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	v.add_child(grid)
	for id: int in _traitor.alive():
		_cards[id] = _card(id)
		grid.add_child(_cards[id])
	_skip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_skip.focus_mode = Control.FOCUS_NONE
	v.add_child(_skip)
	v.add_child(_note)
	_traitor.voted.connect(_refresh)
	_refresh()


func _card(id: int) -> Button:
	var b := UiKit.button("", _pick.bind(id))
	b.custom_minimum_size = CARD
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", UiKit.panel_box())
	b.add_theme_stylebox_override("disabled", UiKit.panel_box())
	b.add_theme_stylebox_override("hover", UiKit.box(UiKit.ASH, UiKit.GOLD))
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 4)
	b.add_child(v)
	var view := HeroView.new(Party.now.members[id].look, 2)
	view.enclose(Vector2(8, 6), 180.0)
	view.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(view)
	var name := UiKit.title(Party.now.title(id) + (" (나)" if id == Party.now.me() else ""), 24, Party.now.color(id))
	name.clip_text = true
	v.add_child(name)
	_marks[id] = UiKit.title("", 24, UiKit.MUTED)
	v.add_child(_marks[id])
	return b


func _process(delta: float) -> void:
	_clock += delta
	if not _traitor.result.is_empty():
		return
	var time := "%d초 남음" % ceili(_traitor.vote_left)
	if _traitor.is_out(Party.now.me()):
		_note.text = "쫓겨난 사람은 투표하지 않습니다. " + time
	else:
		_note.text = ("다른 사람을 기다리는 중. " if _picked >= 0 else "쫓아낼 사람을 누르세요. ") + time


func _pick(id: int) -> void:
	if _clock < LOCK_TIME or _picked >= 0 or not _traitor.can_vote():
		return
	_picked = id
	_traitor.cast(id)
	_refresh()


func _refresh() -> void:
	var result := _traitor.result
	var is_open := _picked < 0 and _traitor.can_vote()
	_skip.disabled = not is_open
	for id: int in _cards:
		_cards[id].disabled = not is_open or id == Party.now.me()
		if id == _picked:
			_cards[id].add_theme_stylebox_override("disabled", UiKit.box(UiKit.ASH, UiKit.GOLD))
		_marks[id].text = "%d표" % result.tally.get(id, 0) if not result.is_empty() else "투표함" if id in _traitor.ballots else ""
	if result.is_empty():
		return
	_skip.text = "넘어가기 %d표" % result.tally.get(Traitor.SKIP, 0)
	_note.text = ""
	if result.out == Traitor.SKIP:
		_title.text = "아무도 쫓겨나지 않았습니다"
		return
	_title.text = "%s 님은 %s" % [Party.now.title(result.out), "배신자였습니다" if result.was_traitor else "배신자가 아니었습니다"]
	_title.add_theme_color_override("font_color", UiKit.GOLD if result.was_traitor else UiKit.HP)
	for id: int in _cards:
		_cards[id].modulate.a = 1.0 if id == result.out else 0.4

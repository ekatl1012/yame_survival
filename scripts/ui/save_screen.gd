class_name SaveScreen
extends Control
## 보통 플레이의 저장 칸을 고르는 화면. 저장한 판을 이어 하거나, 빈 칸에서 새로 시작한다. 이름을 바꾸고 지울 수도 있다.
## 칸은 YAME DICE로 하나씩 늘린다.

signal picked ## 고른 칸이 RunSave.slot에 들어 있다.

const VIEW := Vector2(1080, 416) ## 칸이 네 줄까지 한 번에 보인다.
const PAD := Vector2(24, 16)
const NAME_WIDTH := 260
const INFO_WIDTH := 300
const ERASE_WIDTH := 190

var _list := VBoxContainer.new()
var _scroll := ScrollContainer.new()
var _more := UiKit.dice_button("저장 칸 +1", _buy)
var _erasing := 0 ## 지울지 한 번 더 묻는 칸
var _fields := {} ## 칸 -> 이름을 적는 곳


func _ready() -> void:
	UiKit.cover(self, 0.92)
	var v := UiKit.centered(self, 14)
	v.add_child(UiKit.title("일반전", 40))
	v.add_child(UiKit.title("이름을 누르면 바꿀 수 있습니다", 24, UiKit.MUTED))
	_scroll.custom_minimum_size = VIEW
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	v.add_child(_scroll)
	_list.add_theme_constant_override("separation", 8)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_list)
	v.add_child(_more)
	var back := UiKit.button("뒤로", _close, 240)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(back)
	_refresh()


func _refresh() -> void:
	for old in _list.get_children():
		_list.remove_child(old)
		old.queue_free()
	_fields.clear()
	var first: Button
	for at in range(1, SaveData.save_slots + 1):
		var data := RunSave.peek(false, at)
		var start := UiKit.button("새로 시작" if data.is_empty() else "이어하기", _start.bind(at, not data.is_empty()), 170, not data.is_empty())
		_list.add_child(_row(at, data, start))
		if first == null:
			first = start
	first.grab_focus()
	UiKit.count_dice(_more)
	if SaveData.save_slots >= RunSave.SLOTS_MOST:
		_more.text = "저장 칸을 모두 늘렸습니다 (%d칸)" % RunSave.SLOTS_MOST
		_more.disabled = true


func _row(at: int, data: Dictionary, start: Button) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.box(UiKit.COAL, Color("6b5443"), true, PAD))
	var line := UiKit.row(14)
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(line)
	if data.is_empty():
		var empty := UiKit.label("SAVE %d" % at, 24, UiKit.MUTED)
		empty.custom_minimum_size.x = NAME_WIDTH
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.add_child(empty)
		line.add_child(_info("비어 있음"))
		line.add_child(start)
		line.add_child(_gap())
		return panel
	line.add_child(_name_field(at, data))
	line.add_child(_info("WAVE %d  Lv.%d  %s\n%s" % [data.wave, data.player.stats.get("level", 1), Waves.THEMES[data.theme].name, _when(RunSave.saved_at(at, data))]))
	line.add_child(start)
	var erase := UiKit.button("정말 지우기" if _erasing == at else "지우기", _erase.bind(at), ERASE_WIDTH)
	line.add_child(erase)
	return panel


func _info(text: String) -> Label:
	var label := UiKit.label(text, 24, UiKit.CREAM)
	label.custom_minimum_size.x = INFO_WIDTH
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label


## 빈 칸에서 지우기 버튼이 있을 자리
func _gap() -> Control:
	var gap := Control.new()
	gap.custom_minimum_size.x = ERASE_WIDTH
	return gap


func _name_field(at: int, data: Dictionary) -> LineEdit:
	var field := LineEdit.new()
	field.text = data.get("name", "")
	field.placeholder_text = "SAVE %d" % at
	field.max_length = RunSave.NAME_LENGTH
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.custom_minimum_size = Vector2(NAME_WIDTH, 52)
	field.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	field.text_submitted.connect(func(_text): field.release_focus())
	field.editing_toggled.connect(func(editing: bool):
		if not editing:
			_keep_name(at))
	_fields[at] = field
	return field


## 적은 이름이 저장한 것과 다르면 파일에 남긴다.
func _keep_name(at: int) -> void:
	var name: String = _fields[at].text.strip_edges()
	if name != RunSave.peek(false, at).get("name", ""):
		RunSave.rename(at, name)


func _keep_names() -> void:
	for at: int in _fields:
		_keep_name(at)


## 저장한 때를 이 컴퓨터의 시각으로
func _when(unix: int) -> String:
	var time := Time.get_datetime_dict_from_unix_time(unix + Time.get_time_zone_from_system().bias * 60)
	return "%d월 %d일 %02d:%02d 저장" % [time.month, time.day, time.hour, time.minute]


func _start(at: int, is_saved: bool) -> void:
	_keep_names()
	RunSave.slot = at
	RunSave.is_resuming = is_saved
	picked.emit()


func _erase(at: int) -> void:
	_keep_names()
	if _erasing == at:
		RunSave.erase(false, at)
		_erasing = 0
	else:
		_erasing = at
	_refresh()


## 칸을 하나 늘리고, 새 칸이 보이게 내린다.
func _buy() -> void:
	_keep_names()
	if SaveData.buy_slot():
		_refresh()
		await get_tree().process_frame
		_scroll.ensure_control_visible(_list.get_child(-1))


func _close() -> void:
	_keep_names()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_close()

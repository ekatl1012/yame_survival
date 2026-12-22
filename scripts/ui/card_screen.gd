class_name CardScreen
extends Control
## 웨이브가 끝날 때마다 주사위 3개를 굴려 나온 카드 중 1장을 고른다.

signal chosen(card: Dictionary)
signal adventured ## 완벽한 모험으로 전체 목록을 폈다.

const ROLL_TIME := 0.6 ## 굴러가는 동안에는 잘못 누르지 않게 입력을 받지 않는다.

var _cards := Cards.draw(3)
var _can_adventure := false
var _row := UiKit.row(28)
var _title := UiKit.title("능력을 하나 고르세요")
var _adventure: Button
var _ready_to_pick := false


## can_adventure는 완벽한 모험을 아직 쓰지 않았는지
func _init(can_adventure := false) -> void:
	_can_adventure = can_adventure


func _ready() -> void:
	UiKit.cover(self, 0.82)
	var v := UiKit.centered(self, 36)
	v.add_child(_title)
	v.add_child(_row)
	_deal()
	if _can_adventure:
		_adventure = UiKit.button("완벽한 모험: 전체 목록에서 고르기", _show_all)
		_adventure.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_adventure.focus_mode = Control.FOCUS_NONE
		v.add_child(_adventure)
	get_tree().create_timer(ROLL_TIME).timeout.connect(func(): _ready_to_pick = true)


func _deal() -> void:
	for i in _cards.size():
		_row.add_child(_card(i))


## 완벽한 모험: 모든 카드를 펼친다.
func _show_all() -> void:
	if not _ready_to_pick:
		return
	adventured.emit()
	_adventure.queue_free()
	_title.text = "원하는 능력을 고르세요"
	for card in _row.get_children():
		card.queue_free()
	_cards = Cards.LIST.duplicate()
	_row.add_theme_constant_override("separation", 10)
	_deal()


func _card(index: int) -> Button:
	var card := _cards[index]
	var b := UiKit.button("", _pick.bind(index))
	b.custom_minimum_size = Vector2(300 if _cards.size() <= 3 else 168, 350)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", UiKit.panel_box())
	b.add_theme_stylebox_override("hover", UiKit.box(UiKit.ASH, UiKit.GOLD))
	b.add_theme_stylebox_override("pressed", UiKit.box(UiKit.NIGHT, UiKit.EMBER, false))
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 22 if _cards.size() <= 3 else 14)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var die := DieFace.new()
	die.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(die)
	die.roll(index % 6 + 1, index * 0.08)
	var gap := Control.new()
	gap.custom_minimum_size.y = 6
	v.add_child(gap)
	v.add_child(UiKit.title(card.name, 36 if _cards.size() <= 3 else 24))
	var text := UiKit.label(card.text, 24, UiKit.GOLD)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(text)
	var cap := UiKit.keycap(str(index + 1))
	cap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(cap)
	return b


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo():
		for i in _cards.size():
			if event.physical_keycode in [KEY_1 + i, KEY_KP_1 + i]:
				get_viewport().set_input_as_handled()
				_pick(i)
				return


func _pick(index: int) -> void:
	if not _ready_to_pick:
		return
	_ready_to_pick = false
	# 이 화면을 먼저 닫아야 다음 화면의 일시정지가 유지된다.
	get_parent().remove_child(self)
	queue_free()
	chosen.emit(_cards[index])

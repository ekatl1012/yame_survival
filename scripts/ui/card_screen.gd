class_name CardScreen
extends Control
## 웨이브가 끝날 때마다 주사위 3개를 굴려 나온 카드 중 1장을 고른다.

signal chosen(card: Dictionary)

const ROLL_TIME := 0.6 ## 굴러가는 동안에는 잘못 누르지 않게 입력을 받지 않는다.

var _cards := Cards.draw(3)
var _ready_to_pick := false


func _ready() -> void:
	UiKit.cover(self, 0.82)
	var v := UiKit.centered(self, 36)
	v.add_child(UiKit.title("능력을 하나 고르세요"))
	var row := UiKit.row(28)
	v.add_child(row)
	for i in _cards.size():
		row.add_child(_card(i))
	get_tree().create_timer(ROLL_TIME).timeout.connect(func(): _ready_to_pick = true)


func _card(index: int) -> Button:
	var card := _cards[index]
	var b := UiKit.button("", _pick.bind(index))
	b.custom_minimum_size = Vector2(270, 350)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", UiKit.box(UiKit.COAL, 20))
	b.add_theme_stylebox_override("hover", UiKit.box(UiKit.ASH, 20, 0.0, UiKit.GOLD, 4))
	b.add_theme_stylebox_override("pressed", UiKit.box(UiKit.NIGHT, 20, 0.0, UiKit.EMBER, 4))
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 22)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var die := DieFace.new(112, [-10, 6, -5][index])
	die.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(die)
	die.roll(index + 1, index * 0.08)
	var gap := Control.new()
	gap.custom_minimum_size.y = 6
	v.add_child(gap)
	v.add_child(UiKit.title(card.name, 28))
	var text := UiKit.title(card.text, 20, UiKit.GOLD)
	text.add_theme_font_override("font", UiKit.BOLD)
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

class_name FavorPicker
extends Control
## 한 사람의 테크를 모두 열었을 때 여신의 축복 셋 중 하나를 고르는 창. 고르기 전에는 닫히지 않는다.

const CARD := Vector2(300, 330)
const LOCK_TIME := 0.5 ## 별을 누르던 손이 바로 카드를 누르지 않게 잠깐 기다린다.

var _player: Player
var _person: String
var _is_ready := false


func _init(player: Player, person: String) -> void:
	_player = player
	_person = person


func _ready() -> void:
	UiKit.cover(self, 0.88)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var v := UiKit.centered(self, 28)
	v.add_child(UiKit.title("여신의 축복", 48, UiKit.GOLD))
	var sub := UiKit.label("%s의 테크를 모두 열었습니다. 이번 판 동안 이어질 축복을 하나 고르세요." % Skins.LIST[_person].name, 24)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	var row := UiKit.row(28)
	for id: String in Favor.LIST:
		row.add_child(_card(id, row.get_child_count() + 1))
	v.add_child(row)
	get_tree().create_timer(LOCK_TIME).timeout.connect(func(): _is_ready = true)


func _card(id: String, number: int) -> Button:
	var favor := _player.favor
	var info: Dictionary = Favor.LIST[id]
	var b := UiKit.button("", _pick.bind(id))
	b.custom_minimum_size = CARD
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", UiKit.panel_box())
	b.add_theme_stylebox_override("hover", UiKit.box(UiKit.ASH, UiKit.GOLD))
	b.add_theme_stylebox_override("pressed", UiKit.box(UiKit.NIGHT, UiKit.EMBER, false))
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 22)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 12)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	v.add_child(UiKit.icon(info.icon, 5))
	v.add_child(UiKit.title(info.name, 36))
	var now := "" if favor.picks[id] <= 0 else "\n(지금 %s)" % favor.text(id)
	var text := UiKit.label("%s %s%s" % [info.text, favor.text(id, 1), now], 24, UiKit.GOLD)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(text)
	var cap := UiKit.keycap(str(number))
	cap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(cap)
	return b


func _pick(id: String) -> void:
	if not _is_ready:
		return
	_is_ready = false
	_player.favor.pick(id)
	queue_free()


## 창이 떠 있는 동안 뒤의 TABLE이 키를 받지 않게 한다.
func _input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	get_viewport().set_input_as_handled()
	if event.is_pressed() and not event.is_echo():
		for i in Favor.LIST.size():
			if event.physical_keycode in [KEY_1 + i, KEY_KP_1 + i]:
				_pick(Favor.LIST.keys()[i])
				return

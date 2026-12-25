class_name FireScreen
extends Control
## 메뉴의 모닥불 버튼을 누르면 뜨는 창. 바탕화면의 모닥불을 피우고, 크기와 자동 실행을 정하고, 손님을 부른다.

const SETTLE := 0.6 ## 모닥불이 켜지거나 꺼지기를 기다리는 시간(초)
const SIZES: Array[String] = ["아주 작게", "작게", "보통", "크게", "아주 크게"] ## 모닥불을 오른쪽 클릭해 나오는 이름과 같게
const LABEL_WIDTH := 200
const GUIDE := "바탕화면에 장작을 놓았습니다. 장작을 누르면 불이 붙습니다."
const FAILED := "모닥불을 켜지 못했습니다. 백신이 막았는지 확인해 주세요."

var _light := UiKit.button("", _toggle, 400, true)
var _smaller := UiKit.button("-", _resize.bind(-1), 64)
var _bigger := UiKit.button("+", _resize.bind(1), 64)
var _size_label := UiKit.title("", 32)
var _auto := UiKit.button("", _toggle_auto, 314)
var _guest := UiKit.button("", _choose_guest, 314)
var _note := UiKit.title("", 24)
var _size := 0


func _ready() -> void:
	UiKit.cover(self, 0.86)
	var v := UiKit.centered(self, 18)
	v.add_child(UiKit.title("모닥불", 40))
	v.add_child(UiKit.title("게임을 꺼도 바탕화면에 남습니다. 손님이 쉬고 가면 YAME DICE를 받습니다.", 24, UiKit.MUTED))
	_light.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(_light)
	_size_label.custom_minimum_size.x = 170
	v.add_child(_line("크기", UiKit.row(8, [_smaller, _size_label, _bigger])))
	v.add_child(_line("자동 실행", _auto))
	v.add_child(_line("손님 부르기", _guest))
	v.add_child(UiKit.title("자동 실행을 켜면 컴퓨터를 켤 때 모닥불도 켜집니다.", 24, UiKit.MUTED))
	_note.custom_minimum_size.y = 32
	v.add_child(_note)
	var close := UiKit.button("닫기", queue_free, 200)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(close)
	DesktopFire.write_guests()
	if not DesktopFire.prepare():
		_say(FAILED)
	_refresh()
	_light.grab_focus()


func _line(caption: String, control: Control) -> HBoxContainer:
	var label := UiKit.title(caption, 32)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.custom_minimum_size.x = LABEL_WIDTH
	var line := UiKit.row(8, [label, control])
	line.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return line


func _toggle() -> void:
	var was_lit := DesktopFire.is_lit()
	_light.disabled = true
	DesktopFire.toggle()
	await get_tree().create_timer(SETTLE).timeout
	_light.disabled = false
	_refresh()
	if was_lit:
		_say("")
	elif DesktopFire.is_lit():
		_say(GUIDE, UiKit.GOLD)
	else:
		_say(FAILED)


func _say(text: String, color := UiKit.HP) -> void:
	_note.text = text
	_note.add_theme_color_override("font_color", color)


func _resize(step: int) -> void:
	DesktopFire.set_size(_size + step)
	_refresh()


func _toggle_auto() -> void:
	DesktopFire.set_auto(not DesktopFire.is_auto())
	_refresh()


func _choose_guest() -> void:
	var picker := GuestPicker.new()
	picker.tree_exited.connect(_refresh)
	add_child(picker)


func _refresh() -> void:
	if not is_inside_tree(): # 창을 닫는 길이다.
		return
	var called := DesktopFire.called()
	_guest.text = "고르기" if called.is_empty() else Skins.LIST[called].name
	_light.text = "모닥불 끄기" if DesktopFire.is_lit() else "모닥불 피우기"
	_size = clampi(DesktopFire.get_size(), DesktopFire.MIN_SIZE, DesktopFire.MAX_SIZE)
	_size_label.text = SIZES[_size - DesktopFire.MIN_SIZE]
	_smaller.disabled = _size == DesktopFire.MIN_SIZE
	_bigger.disabled = _size == DesktopFire.MAX_SIZE
	_auto.text = "켜짐" if DesktopFire.is_auto() else "꺼짐"


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()

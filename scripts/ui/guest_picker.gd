class_name GuestPicker
extends Control
## 모닥불에 먼저 올 손님을 고르는 창. 스킨을 얻은 인물만 나온다. 부른 손님을 다시 누르면 취소한다.

const COLUMNS := 9
const CELL := 72.0
const GAP := 8
const GUIDE := "부르고 싶은 손님을 누르세요. 한 번 다녀가면 다시 아무나 옵니다."

var _cells := {} ## 손님 id -> 칸
var _hint := UiKit.title(GUIDE, 24, UiKit.MUTED)
var _called := "" ## 불러 놓고 아직 기다리는 손님


func _init(called := "") -> void:
	_called = called


func _ready() -> void:
	UiKit.cover(self, 0.95)
	var v := UiKit.centered(self, 18)
	v.add_child(UiKit.title("손님 부르기", 40))
	var guests := DesktopFire.guests()
	if guests.is_empty():
		_hint.text = "아직 부를 손님이 없습니다. 테크를 끝까지 열어 스킨을 얻으면 부를 수 있습니다."
	else:
		v.add_child(_list(guests))
	v.add_child(_hint)
	var close := UiKit.button("닫기", queue_free, 200)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(close)
	close.grab_focus()
	_refresh()


func _list(guests: Array[String]) -> Control:
	var grid := GridContainer.new()
	grid.columns = mini(COLUMNS, guests.size())
	grid.add_theme_constant_override("h_separation", GAP)
	grid.add_theme_constant_override("v_separation", GAP)
	for id in guests:
		grid.add_child(_cell(id))
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return grid


func _cell(id: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(CELL, CELL)
	UiKit.cell_icon(b, Skins.face(id), Color.WHITE, 2)
	b.pressed.connect(_pick.bind(id))
	b.mouse_entered.connect(func(): _hint.text = Skins.LIST[id].name)
	b.mouse_exited.connect(_refresh)
	_cells[id] = b
	return b


func _pick(id: String) -> void:
	_set_disabled(true)
	var is_known := true
	if id == _called:
		await DesktopFire.dismiss()
		_called = ""
	else:
		is_known = await DesktopFire.call_guest(id)
		if is_known:
			_called = id
	_set_disabled(false)
	_refresh()
	if not is_known:
		_hint.text = "%s: 아직 부를 수 없습니다" % Skins.LIST[id].name


## 모닥불이 답할 때까지 다른 손님을 누를 수 없게 한다.
func _set_disabled(is_disabled: bool) -> void:
	for cell: Button in _cells.values():
		cell.disabled = is_disabled


func _refresh() -> void:
	for id: String in _cells:
		UiKit.style_cell(_cells[id], UiKit.COAL, UiKit.GOLD if id == _called else UiKit.INK)
	if not _cells.is_empty():
		_hint.text = GUIDE if _called.is_empty() else "%s: 불렀습니다. 자리가 비면 옵니다. 다시 누르면 취소합니다." % Skins.LIST[_called].name


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()

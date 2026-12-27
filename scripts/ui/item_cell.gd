class_name ItemCell
extends Button
## 가방의 아이템 한 칸. 마우스를 올리면 설명이 뜨고, 같은 칸에 낀 장비가 있으면 그 설명도 나란히 뜬다.
## 오른쪽 버튼으로 누르면 잠그거나 푼다.

signal lock_pressed

const TEXT_WIDTH := 460.0
const TEXT_WIDEST := 590.0 ## 두 개를 나란히 놓아도 화면을 넘지 않는 폭
const LONG := 20 ## 설명이 이보다 여러 줄이면 넓게 펴고, 그래도 넘치면 자른다.

var _item: Dictionary
var _worn: Dictionary ## 같은 칸에 지금 낀 장비. 없으면 빈 사전


func _init(item: Dictionary, worn: Dictionary, side: int) -> void:
	_item = item
	_worn = worn
	focus_mode = FOCUS_NONE
	custom_minimum_size = Vector2(side, side)
	tooltip_text = UiKit.wrap(SaveData.key_text(Items.describe(item)), TEXT_WIDEST)
	UiKit.cell_icon(self, Items.icon(item), Items.tint(item))
	UiKit.enhance_mark(self, item)
	UiKit.lock_mark(self, item)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		accept_event()
		lock_pressed.emit()


## 낀 장비가 없으면 엔진의 설명 창을 그대로 쓴다.
func _make_custom_tooltip(_text: String) -> Object:
	if _worn.is_empty():
		return null
	return UiKit.row(16, [_side(_item, "가방"), _side(_worn, "장착 중")])


func _side(item: Dictionary, state: String) -> Control:
	var title := UiKit.label(Items.title(item), 24, Items.color(item).lightened(0.5))
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	var band := PanelContainer.new()
	band.add_theme_stylebox_override("panel", UiKit.box(Items.fill(item), UiKit.INK, false, Vector2(8, 1), 2))
	band.add_child(UiKit.row(16, [title, UiKit.label(state, 24, UiKit.GOLD if state == "장착 중" else UiKit.MUTED)]))
	var words := SaveData.key_text(Items.describe(item))
	var text := UiKit.wrap(words, TEXT_WIDTH)
	if text.count("\n") >= LONG:
		text = UiKit.wrap(words, TEXT_WIDEST)
		if text.count("\n") >= LONG:
			text = "\n".join(text.split("\n").slice(0, LONG)) + "\n... (나머지는 가방 책에서)"
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.custom_minimum_size.x = 300
	v.add_child(band)
	v.add_child(UiKit.label(text, 24, UiKit.NIGHT))
	return v

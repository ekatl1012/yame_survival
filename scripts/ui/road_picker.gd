class_name RoadPicker
extends Control
## 갈림길에서 길을 고르는 화면. 길마다 테마, 위험, 보상을 적는다. 다인전에서는 누가 어디를 골랐는지 보이고 방장이 확정한다.

const CARD := Vector2(340, 440)
const VIEW := Vector2(142, 56) ## 카드에 보여줄 바닥 그림의 크기
const CHIP := Vector2(18, 10)
const LOCK_TIME := 0.5 ## 앞의 창에서 누르던 손이 바로 정하지 않게 잠깐 기다린다.

var _road: Node ## Crossroad나 EmberPot
var _number := 1
var _clock := 0.0
var _picked := -1
var _cards: Array[Button] = []
var _chips: Array[HBoxContainer] = []
var _go: Button
var _row := UiKit.row(24)


func _init(road: Node, number: int) -> void:
	_road = road
	_number = number


func _ready() -> void:
	UiKit.cover(self, 0.9)
	var v := UiKit.centered(self, 22)
	_add_head(v)
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(_row)
	_lay_cards()
	_add_foot(v)
	if not _is_party():
		return
	if Party.now.is_host:
		_go = UiKit.button(_confirm_text(), _settle, 300, true)
		_go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_go.focus_mode = Control.FOCUS_NONE
		_go.disabled = true
		v.add_child(_go)
	else:
		v.add_child(UiKit.title("확정은 방장이 합니다", 24, UiKit.MUTED))
	_road.changed.connect(_refresh)


func _add_head(v: VBoxContainer) -> void:
	v.add_child(UiKit.title("어느 길로 갈까요?", 48))
	v.add_child(UiKit.title("WAVE %d ~ %d" % [_number, _number + Waves.BLOCK - 1], 24, UiKit.MUTED))


func _add_foot(_v: VBoxContainer) -> void:
	pass


func _confirm_text() -> String:
	return "이 길로 확정"


func _card_size() -> Vector2:
	return CARD


func _lay_cards() -> void:
	for old in _cards:
		_row.remove_child(old)
		old.queue_free()
	_cards.clear()
	_chips.clear()
	_picked = -1
	if _go:
		_go.disabled = true
	for i in _road.paths.size():
		_cards.append(_card(i))
		_row.add_child(_cards[i])


func _process(delta: float) -> void:
	_clock += delta


func _is_party() -> bool:
	return Party.is_on()


func _card(index: int) -> Button:
	var b := UiKit.button("", _pick.bind(index))
	b.custom_minimum_size = _card_size()
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("hover", UiKit.box(UiKit.ASH, UiKit.GOLD))
	b.add_theme_stylebox_override("pressed", UiKit.box(UiKit.NIGHT, UiKit.EMBER, false))
	b.add_theme_stylebox_override("normal", UiKit.panel_box())
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 18)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 8)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	_fill(v, _road.paths[index])
	var cap := UiKit.keycap(str(index + 1))
	cap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(cap)
	var chips := UiKit.row(4)
	chips.position = Vector2(12, 12)
	chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(chips)
	_chips.append(chips)
	return b


## 카드에 적을 것
func _fill(v: VBoxContainer, one: Variant) -> void:
	var view := AtlasTexture.new()
	view.atlas = load(Waves.THEMES[one.theme].ground)
	view.region = Rect2((view.atlas.get_size() - VIEW) / 2.0, VIEW)
	v.add_child(UiKit.icon(view, 2))
	v.add_child(UiKit.title(Waves.THEMES[one.theme].name, 36))
	v.add_child(UiKit.title("위험", 24, UiKit.HP))
	v.add_child(UiKit.title(Crossroad.risk_text(one.risk), 24))
	v.add_child(UiKit.title("보상", 24, UiKit.GOLD))
	v.add_child(UiKit.title(Crossroad.gift_text(one.gift), 24))


func _pick(index: int) -> void:
	if _clock < LOCK_TIME:
		return
	if not _is_party():
		_road.settle(index)
		return
	_picked = index
	for i in _cards.size():
		_cards[i].add_theme_stylebox_override("normal", UiKit.box(UiKit.ASH, UiKit.GOLD) if i == index else UiKit.panel_box())
	if _go:
		_go.disabled = false
	_road.wish(index)


func _settle() -> void:
	_road.settle(_picked)


## 길마다 고른 사람의 색을 놓는다.
func _refresh() -> void:
	for i in _chips.size():
		for old in _chips[i].get_children():
			_chips[i].remove_child(old)
			old.queue_free()
		for id: int in _road.wishes:
			if _road.wishes[id] == i:
				var chip := ColorRect.new()
				chip.color = Party.now.color(id)
				chip.custom_minimum_size = CHIP
				_chips[i].add_child(chip)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo():
		for i in _cards.size():
			if event.physical_keycode in [KEY_1 + i, KEY_KP_1 + i]:
				get_viewport().set_input_as_handled()
				_pick(i)
				return

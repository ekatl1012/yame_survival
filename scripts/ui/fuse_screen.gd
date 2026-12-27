class_name FuseScreen
extends Control
## 합성 창. 등급이 더 낮은 아이템을 바치면 웨이브 카드 가운데 하나가 약하게 붙는다.

const PAPER := Color("d8b880")
const WIDTH := 640.0
const CELL := 60
const GAP := 6
const COLUMNS := 9
const ROLL_TIME := 0.6 ## 주사위가 멈추기를 기다리는 시간(초)

var _inventory: Inventory
var _item: Dictionary
var _grade := 0 ## 바칠 등급
var _picked: Array[Dictionary] = []
var _panel := PanelContainer.new()
var _body := VBoxContainer.new()
var _scroll: ScrollContainer
var _asking: Control ## 되돌릴 수 없다고 묻거나 결과를 보여주는 창


func _init(inventory: Inventory, item: Dictionary) -> void:
	_inventory = inventory
	_item = item
	for grade in item.grade: # 바로 합성할 수 있는 가장 낮은 등급부터 보여준다.
		if _offers(grade).size() >= Items.fuse_cost(item, grade):
			_grade = grade
			break


func _ready() -> void:
	UiKit.cover(self, 0.6)
	var v := UiKit.centered(self)
	_panel.add_theme_stylebox_override("panel", UiKit.box(PAPER, UiKit.INK, false, Vector2(28, 22)))
	_panel.custom_minimum_size.x = WIDTH
	v.add_child(_panel)
	_body.add_theme_constant_override("separation", 12)
	_panel.add_child(_body)
	_refresh()


## 가방에 있는, 바칠 수 있는 아이템. 잠근 것은 뺀다.
func _offers(grade: int) -> Array[Dictionary]:
	return _inventory.items.filter(func(other): return other.grade == grade and not is_same(other, _item) and not Items.is_locked(other))


func _refresh() -> void:
	var scrolled := _scroll.scroll_vertical if _scroll else 0
	for old in _body.get_children():
		_body.remove_child(old)
		old.queue_free()
	var frame := Button.new()
	frame.disabled = true
	frame.custom_minimum_size = Vector2(66, 66)
	UiKit.style_cell(frame, Items.fill(_item))
	UiKit.cell_icon(frame, Items.icon(_item), Items.tint(_item))
	var title := UiKit.label("%s 합성" % _item.name, 32, UiKit.INK, UiKit.BOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var close := UiKit.paper_button("X", queue_free, Vector2(38, 38))
	close.tooltip_text = "닫기  Esc"
	close.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_body.add_child(UiKit.row(14, [frame, title, close]))
	_add_fused()

	var grades := UiKit.row(8)
	grades.alignment = BoxContainer.ALIGNMENT_BEGIN
	for grade: int in _item.grade:
		grades.add_child(_grade_button(grade))
	_body.add_child(grades)
	_add_offers()
	_scroll.set_deferred("scroll_vertical", scrolled)

	var need := Items.fuse_cost(_item, _grade)
	var count := UiKit.label("%s %d / %d개" % [Items.GRADES[_grade].name, _picked.size(), need], 24, UiKit.INK)
	count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var auto := UiKit.paper_button("자동 선택", _pick_auto, Vector2(124, 44))
	auto.tooltip_text = "강화나 합성을 하지 않은 아이템만 고릅니다"
	var fuse := UiKit.paper_button("합성", _ask, Vector2(124, 44))
	fuse.disabled = _picked.size() != need
	_body.add_child(UiKit.row(8, [count, auto, fuse]))


## 지금까지 붙은 효과
func _add_fused() -> void:
	var lines := Items.fused_lines(_item)
	if lines.is_empty():
		_body.add_child(UiKit.label("바친 수만큼 사라지고, 웨이브 보상 하나가 무작위로 붙습니다", 24, UiKit.INK))
		return
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.y = mini(lines.size(), 3) * 30
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	for line in lines:
		v.add_child(UiKit.label(line, 24, UiKit.INK))
	scroll.add_child(v)
	_body.add_child(scroll)


## 바칠 등급. 필요한 수는 그 등급을 바칠 때마다 두 배가 된다.
func _grade_button(grade: int) -> Control:
	var info := Items.GRADES[grade]
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(108, 44)
	UiKit.style_cell(b, UiKit.NIGHT.lerp(info.color, 0.35), UiKit.GOLD if grade == _grade else UiKit.INK)
	var text := UiKit.label("%s %d개" % [info.name, Items.fuse_cost(_item, grade)], 24, info.color.lightened(0.35))
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(text)
	b.tooltip_text = "바칠 수 있는 %s 아이템 %d개. 한 번 합성하면 다음에는 %d개가 필요합니다" % [info.name, _offers(grade).size(), Items.fuse_cost(_item, grade) * 2]
	b.pressed.connect(func():
		_grade = grade
		_picked.clear()
		_refresh())
	return b


func _add_offers() -> void:
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.custom_minimum_size.y = CELL * 3 + GAP * 2
	var offers := _offers(_grade)
	if offers.is_empty():
		_scroll.add_child(UiKit.label("바칠 수 있는 %s 아이템이 없습니다" % Items.GRADES[_grade].name, 24, UiKit.INK))
	else:
		var grid := GridContainer.new()
		grid.columns = COLUMNS
		grid.add_theme_constant_override("h_separation", GAP)
		grid.add_theme_constant_override("v_separation", GAP)
		for offer in offers:
			var b := Button.new()
			b.focus_mode = Control.FOCUS_NONE
			b.custom_minimum_size = Vector2(CELL, CELL)
			UiKit.style_cell(b, Items.fill(offer), UiKit.GOLD if _picked_index(offer) >= 0 else UiKit.INK)
			UiKit.cell_icon(b, Items.icon(offer), Items.tint(offer))
			UiKit.enhance_mark(b, offer)
			b.tooltip_text = "%s\n%s" % [Items.full_name(offer), SaveData.key_text(Items.describe(offer))]
			b.pressed.connect(_toggle.bind(offer))
			grid.add_child(b)
		_scroll.add_child(grid)
	_body.add_child(_scroll)


func _picked_index(item: Dictionary) -> int:
	for i in _picked.size():
		if is_same(_picked[i], item):
			return i
	return -1


## 고르거나 푼다. 필요한 수를 넘기면 가장 먼저 고른 것이 풀린다.
func _toggle(offer: Dictionary) -> void:
	var index := _picked_index(offer)
	if index >= 0:
		_picked.remove_at(index)
	else:
		_picked.append(offer)
		if _picked.size() > Items.fuse_cost(_item, _grade):
			_picked.remove_at(0)
	_refresh()


func _pick_auto() -> void:
	_picked = _offers(_grade).filter(func(offer): return not Items.is_worked(offer)).slice(0, Items.fuse_cost(_item, _grade))
	_refresh()


# --- 묻고 합성하기 ---

func _popup() -> VBoxContainer:
	_close_popup()
	_asking = Control.new()
	add_child(_asking)
	UiKit.cover(_asking, 0.6)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.box(PAPER, UiKit.INK, false, Vector2(32, 26)))
	panel.custom_minimum_size.x = 460
	UiKit.centered(_asking).add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)
	return v


func _close_popup() -> void:
	if _asking:
		_asking.queue_free()
		_asking = null


func _line(text: String, size := 24, color := UiKit.INK, font: Font = UiKit.REGULAR) -> Label:
	var l := UiKit.label(UiKit.wrap(text, 400.0, size, font), size, color, font)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _ask() -> void:
	var v := _popup()
	v.add_child(_line("합성할까요?", 32, UiKit.INK, UiKit.BOLD))
	v.add_child(_line("%s 아이템 %d개가 사라집니다" % [Items.GRADES[_grade].name, _picked.size()]))
	if _picked.any(Items.is_worked):
		v.add_child(_line("강화하거나 합성한 아이템이 들어 있습니다", 24, UiKit.HP))
	v.add_child(_line("합성은 취소할 수 없습니다", 24, UiKit.HP))
	var buttons := UiKit.row(12, [UiKit.paper_button("합성", _fuse, Vector2(120, 48)), UiKit.paper_button("그만", _close_popup, Vector2(120, 48))])
	v.add_child(buttons)


func _fuse() -> void:
	var card := _inventory.fuse(_item, _picked)
	_picked.clear()
	_refresh()
	if card.is_empty(): # 묻는 사이에 가방이 바뀌었다.
		_close_popup()
		return
	var v := _popup()
	var popup := _asking
	var die := DieFace.new()
	die.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(die)
	die.roll(card.get("face", randi_range(1, 6)))
	var title := _line(" ", 32, UiKit.INK, UiKit.BOLD)
	var text := _line(" ")
	v.add_child(title)
	v.add_child(text)
	await get_tree().create_timer(ROLL_TIME).timeout
	if not is_instance_valid(popup) or popup != _asking:
		return
	title.text = card.name
	var gain := "%s +%.1f" % [PlayerStats.NAMES[card.stat], card.face * Balance.FUSE_RATIO] if card.has("face") else Cards.fuse_text(card.id, 1)
	text.text = UiKit.wrap(gain, 400.0)
	var ok := UiKit.paper_button("확인", _close_popup, Vector2(120, 48))
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(ok)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("profile"):
		get_viewport().set_input_as_handled()
		if _asking:
			_close_popup()
		else:
			queue_free()

class_name BagScreen
extends BookScreen
## 가방: 왼쪽 쪽에 아이템을 넓게 늘어놓고, 오른쪽 쪽에 고른 아이템의 설명을 보여준다.

const COLUMNS := 5
const CELL := 66
const GAP := 6

var _inventory: Inventory
var _picked: Dictionary = {}
var _count := UiKit.label("", 24, UiKit.FADED)
var _sort: Button
var _grid := GridContainer.new()
var _detail := VBoxContainer.new()


func _init(inventory: Inventory) -> void:
	_tab = "bag"
	_inventory = inventory


func _fill() -> void:
	_heading(left, "가방")
	_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sort = UiKit.paper_button("", func():
		_inventory.sort_items()
		_refresh(), Vector2(84, 32))
	_sort.tooltip_text = "누를 때마다 등급순, 부위순, 인물순으로 정렬"
	left.add_child(UiKit.row(8, [_count, _sort]))
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override("h_separation", GAP)
	_grid.add_theme_constant_override("v_separation", GAP)
	_scroll(left, _grid)
	_detail.add_theme_constant_override("separation", 10)
	_detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(_detail)
	if Party.is_on(): # 창을 열어 둔 채로도 아이템을 줍는다.
		_inventory.changed.connect(_refresh, CONNECT_DEFERRED)
	_refresh()


func _refresh() -> void:
	_count.text = "%d / %d칸" % [_inventory.items.size(), _inventory.capacity()]
	_sort.text = _inventory.sorted_by if _inventory.sorted_by else "정렬"
	for old in _grid.get_children():
		_grid.remove_child(old)
		old.queue_free()
	for i in maxi(_inventory.capacity(), _inventory.items.size()): # 칸이 줄어 가진 아이템이 더 많을 수 있다.
		var b: Button
		if i < _inventory.items.size():
			var item := _inventory.items[i]
			b = ItemCell.new(item, _inventory.equipment.get(item.slot, {}), CELL)
			UiKit.style_cell(b, Items.fill(item), UiKit.GOLD if is_same(item, _picked) else UiKit.INK)
			b.lock_pressed.connect(_toggle_lock.bind(item))
			b.pressed.connect(func():
				_picked = item
				_refresh())
		else:
			b = Button.new()
			b.focus_mode = Control.FOCUS_NONE
			b.custom_minimum_size = Vector2(CELL, CELL)
			b.disabled = true
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
			UiKit.style_cell(b, UiKit.PAPER_SLOT)
		_grid.add_child(b)
	_show_picked()


func _toggle_lock(item: Dictionary) -> void:
	_inventory.toggle_lock(item)
	_refresh()


func _show_picked() -> void:
	for old in _detail.get_children():
		_detail.remove_child(old)
		old.queue_free()
	if _picked.is_empty():
		_detail.add_child(_text("비어 있습니다" if _inventory.items.is_empty() else "아이템을 누르면 설명이 나옵니다", UiKit.FADED))
		return
	var frame := Button.new()
	frame.disabled = true
	frame.custom_minimum_size = Vector2(84, 84)
	frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	UiKit.style_cell(frame, Items.fill(_picked))
	UiKit.cell_icon(frame, Items.icon(_picked), Items.tint(_picked), 4)
	var names := VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.add_child(_text(Items.full_name(_picked), UiKit.INK, UiKit.BOLD))
	names.add_child(_text("%s, %s" % [Items.GRADES[_picked.grade].name, Items.SLOT_NAMES[_picked.slot]], UiKit.FADED))
	var gap := Control.new() # 닫기 버튼 자리
	gap.custom_minimum_size.x = 30
	_detail.add_child(UiKit.row(12, [frame, names, gap]))
	_detail.add_child(EnhanceScreen.sockets_row(_picked, 40))
	var text := MarginContainer.new() # 글이 길면 스크롤 막대가 옆에 선다.
	text.add_theme_constant_override("margin_right", 14)
	text.add_child(_text("\n".join([Items.full_text(_picked)] + Items.fused_lines(_picked).map(func(line): return "합성: " + line))))
	_scroll(_detail, text)
	var equip := UiKit.paper_button("장착", func():
		_inventory.equip(_picked)
		_picked = {}
		_refresh(), Vector2(84, 44))
	var enhance := UiKit.paper_button("강화", func():
		var screen := EnhanceScreen.new(_inventory, _picked)
		screen.tree_exited.connect(_refresh)
		add_child(screen), Vector2(84, 44))
	var lock := UiKit.paper_button("풀기" if Items.is_locked(_picked) else "잠금", _toggle_lock.bind(_picked), Vector2(84, 44))
	lock.tooltip_text = "잠그면 추출하거나 바치거나 던질 수 없습니다"
	var buttons := UiKit.row(8, [equip, enhance, lock])
	if Party.is_on():
		var toss := UiKit.paper_button("던지기", func():
			if Party.now.coop.tossed.toss(_picked):
				_picked = {}
				_refresh(), Vector2(92, 44))
		toss.disabled = Items.is_locked(_picked)
		buttons.add_child(toss)
	buttons.alignment = BoxContainer.ALIGNMENT_BEGIN
	_detail.add_child(buttons)

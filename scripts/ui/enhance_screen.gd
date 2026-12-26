class_name EnhanceScreen
extends Control
## 아이템 하나를 강화하는 창. 칸을 고르고 강화 주사위를 누르면 굴려서 스탯이 오른다.

const PAPER := Color("d8b880")
const DIE := preload("res://assets/ui/die_small.png")
const WIDTH := 620.0

var _inventory: Inventory
var _item: Dictionary
var _socket := 0 ## 고른 칸
var _sockets: HBoxContainer
var _body := VBoxContainer.new()


func _init(inventory: Inventory, item: Dictionary) -> void:
	_inventory = inventory
	_item = item
	_pick_empty()


func _ready() -> void:
	UiKit.cover(self, 0.6)
	var v := UiKit.centered(self)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.box(PAPER, UiKit.INK, false, Vector2(28, 22)))
	panel.custom_minimum_size.x = WIDTH
	v.add_child(panel)
	_body.add_theme_constant_override("separation", 14)
	panel.add_child(_body)
	_refresh()


## 비어 있는 첫 칸을 고른다. 모두 찼으면 고른 칸을 그대로 둔다.
func _pick_empty() -> void:
	var empty := Items.sockets(_item).find({})
	if empty >= 0:
		_socket = empty


func _refresh() -> void:
	for old in _body.get_children():
		_body.remove_child(old)
		old.queue_free()
	var frame := Button.new()
	frame.disabled = true
	frame.custom_minimum_size = Vector2(66, 66)
	UiKit.style_cell(frame, Items.fill(_item))
	UiKit.cell_icon(frame, Items.icon(_item), Items.tint(_item))
	UiKit.enhance_mark(frame, _item)
	var title := UiKit.label(Items.title(_item), 32, UiKit.INK, UiKit.BOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var close := UiKit.paper_button("X", queue_free, Vector2(38, 38))
	close.tooltip_text = "닫기  Esc"
	close.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var fuse := UiKit.paper_button("합성", _open_fuse, Vector2(84, 38))
	fuse.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	fuse.disabled = _item.grade == 0
	fuse.tooltip_text = "가장 낮은 등급이라 바칠 아이템이 없습니다" if fuse.disabled else "낮은 등급의 아이템을 바쳐 효과를 붙입니다"
	_body.add_child(UiKit.row(14, [frame, title, fuse, close]))

	_sockets = sockets_row(_item, 84, _socket, func(index: int):
		_socket = index
		_refresh())
	_body.add_child(_sockets)
	var is_filled: bool = not Items.sockets(_item)[_socket].is_empty()
	_body.add_child(UiKit.label("이 칸에 새로 넣으면 전의 강화는 사라집니다" if is_filled else "넣을 강화 주사위를 누르세요", 24, UiKit.INK))

	var dice := UiKit.row(8)
	dice.alignment = BoxContainer.ALIGNMENT_BEGIN
	for grade in Items.GRADES.size():
		dice.add_child(_die_button(grade))
	_body.add_child(dice)


func _open_fuse() -> void:
	var screen := FuseScreen.new(_inventory, _item)
	screen.tree_exited.connect(_refresh)
	add_child(screen)


func _die_button(grade: int) -> Control:
	var count := _inventory.dice[grade]
	var bounds := Items.enhance_range(grade)
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(84, 84)
	b.disabled = count == 0
	b.tooltip_text = "%s 강화 주사위: 무작위 스탯 +%d~%d" % [Items.GRADES[grade].name, bounds[0], bounds[1]]
	b.pressed.connect(_roll.bind(grade))
	UiKit.style_cell(b, UiKit.NIGHT.lerp(Items.GRADES[grade].color, 0.35))
	UiKit.cell_icon(b, DIE, Items.GRADES[grade].color)
	var amount := UiKit.label("%s %d개" % [Items.GRADES[grade].name, count], 24, UiKit.INK)
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.add_child(b)
	v.add_child(amount)
	v.modulate.a = 1.0 if count > 0 else 0.45
	return v


func _roll(grade: int) -> void:
	var gain := _inventory.enhance(_item, _socket, grade)
	var rolls: Array[Dictionary] = [{"item": {"grade": grade}, "points": gain.value, "stat": gain.stat}]
	var dice := ExtractDice.new(rolls, ExtractDice.Mode.ENHANCE)
	dice.landed.connect(func(_total: int):
		_pick_empty()
		_refresh())
	add_child(dice)


## 강화 칸을 늘어놓은 줄. 찬 칸은 넣은 주사위의 등급 색이다. pick이 있으면 누를 수 있다.
static func sockets_row(item: Dictionary, side: int, chosen := -1, pick := Callable()) -> HBoxContainer:
	var row := UiKit.row(8)
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	var sockets := Items.sockets(item)
	for i in sockets.size():
		var socket: Dictionary = sockets[i]
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(side, side)
		UiKit.style_cell(b, UiKit.PAPER_SLOT if socket.is_empty() else UiKit.NIGHT.lerp(Items.GRADES[socket.grade].color, 0.35), UiKit.GOLD if i == chosen else UiKit.INK)
		if pick.is_valid():
			b.pressed.connect(pick.bind(i))
		if socket.is_empty():
			b.tooltip_text = "빈 강화 칸"
		else:
			var gain := "%s +%d" % [PlayerStats.NAMES[socket.stat], socket.value]
			b.tooltip_text = gain
			var text := UiKit.label(gain.replace(" ", "\n") if side >= 60 else "+%d" % socket.value, 24 if side >= 60 else 20, Items.GRADES[socket.grade].color.lightened(0.35))
			text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			text.mouse_filter = Control.MOUSE_FILTER_IGNORE
			text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			b.add_child(text)
		row.add_child(b)
	return row


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("profile"):
		get_viewport().set_input_as_handled()
		queue_free()

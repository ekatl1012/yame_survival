class_name BagScreen
extends Control
## 가방: 아이템을 골라 추출하면 강화 포인트가 된다.

const HAMMER := preload("res://assets/ui/hammer.png")

var _inventory: Inventory
var _picked: Array[Dictionary] = []
var _points := UiKit.title("", 48, UiKit.GOLD)
var _grid := GridContainer.new()
var _empty := UiKit.title("아직 얻은 아이템이 없습니다", 22, UiKit.MUTED)
var _all: Button
var _extract: Button


func _init(inventory: Inventory) -> void:
	_inventory = inventory


func _ready() -> void:
	UiKit.cover(self, 0.86)
	var v := UiKit.centered(self)
	v.add_child(UiKit.row(20, [UiKit.title("가방"), UiKit.icon(HAMMER, 3, UiKit.GOLD), _points, UiKit.label("강화 포인트", 24, UiKit.MUTED)]))
	var panel := PanelContainer.new()
	v.add_child(panel)
	var body := VBoxContainer.new()
	body.custom_minimum_size = Vector2(1026, 330)
	panel.add_child(body)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	_empty.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	body.add_child(_empty)
	_grid.columns = 3
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(_grid)
	_all = UiKit.button("모두 고르기", _pick_all, 200)
	_extract = UiKit.button("", _on_extract, 340, true)
	v.add_child(UiKit.row(24, [_all, _extract, UiKit.button("닫기", queue_free, 180)]))
	_rebuild()


func _rebuild() -> void:
	_picked.clear()
	for old in _grid.get_children():
		_grid.remove_child(old)
		old.queue_free()
	for item in _inventory.items:
		_grid.add_child(_tile(item))
	_empty.visible = _inventory.items.is_empty()
	_grid.get_parent().visible = not _empty.visible
	_refresh()


func _tile(item: Dictionary) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(330, 72)
	b.add_theme_stylebox_override("normal", ItemLabel.background(item))
	b.add_theme_stylebox_override("hover", ItemLabel.background(item, Color(UiKit.CREAM, 0.5)))
	for state in ["pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(state, ItemLabel.background(item, UiKit.GOLD))
	var content := ItemLabel.new(item)
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 14)
	var points := UiKit.label("+%d" % Items.points(item), 20, UiKit.GOLD, UiKit.BOLD)
	points.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	content.add_child(points)
	b.add_child(content)
	b.toggled.connect(func(on: bool):
		if on:
			_picked.append(item)
		else:
			for i in _picked.size():
				if is_same(_picked[i], item):
					_picked.remove_at(i)
					break
		_refresh())
	return b


func _pick_all() -> void:
	for tile: Button in _grid.get_children():
		tile.button_pressed = true


func _on_extract() -> void:
	_inventory.extract(_picked)
	_rebuild()
	_points.pivot_offset = _points.size / 2.0
	var tween := create_tween()
	tween.tween_property(_points, "scale", Vector2.ONE * 1.4, 0.08)
	tween.tween_property(_points, "scale", Vector2.ONE, 0.2)


func _refresh() -> void:
	_points.text = str(_inventory.enhance_points)
	var total := 0
	for item in _picked:
		total += Items.points(item)
	_extract.text = "추출  +%d" % total if total > 0 else "추출할 아이템을 고르세요"
	_extract.disabled = total == 0
	_all.disabled = _inventory.items.is_empty()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("bag") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()

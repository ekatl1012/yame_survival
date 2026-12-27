class_name ResultTable
extends CenterContainer
## 다인전의 결과표: 사람마다 준 피해, 회복, 처치. 많이 준 사람부터 놓고, 늦게 온 소식에 다시 그린다.

const PAPER := preload("res://assets/ui/paper_card.png")
const NAME_WIDTH := 250.0
const CELL_WIDTH := 132.0
const MINE := Color("4f6b1e") ## 내 이름의 색

var _coop: Coop
var _grid := GridContainer.new()


func _init(coop: Coop) -> void:
	_coop = coop
	var paper := UiKit.paper(PAPER, Vector2(42, 34))
	add_child(paper)
	var middle := CenterContainer.new()
	paper.add_child(middle)
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 6)
	middle.add_child(_grid)


func _ready() -> void:
	_coop.results_changed.connect(_fill)
	_fill()


func _fill() -> void:
	for old in _grid.get_children():
		_grid.remove_child(old)
		old.queue_free()
	var columns: Array = _coop.extra_columns + ["준 피해", "회복", "처치"]
	_grid.columns = columns.size() + 2
	_grid.add_child(Control.new())
	_grid.add_child(_cell("", NAME_WIDTH))
	for title: Variant in columns:
		_grid.add_child(_cell(str(title), CELL_WIDTH, UiKit.FADED))
	var ids := _coop.results.keys()
	ids.sort_custom(func(a, b): return _coop.results[a].dealt > _coop.results[b].dealt)
	for id: int in ids:
		var one: Dictionary = _coop.results[id]
		var mark := ColorRect.new()
		mark.color = one.color
		mark.custom_minimum_size = Vector2(14, 14)
		mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_grid.add_child(mark)
		var who := _cell(one.name + (" (나감)" if one.is_gone else ""), NAME_WIDTH, MINE if id == Party.now.me() else UiKit.FADED if one.is_gone else UiKit.INK)
		who.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		who.clip_text = true
		_grid.add_child(who)
		var extra: Array = _coop.extra_scores.get(id, [])
		for i in _coop.extra_columns.size():
			_grid.add_child(_cell(str(extra[i]) if i < extra.size() else "-", CELL_WIDTH))
		for text: String in [Tally.short(one.dealt), Tally.short(one.healed), str(one.kills)]:
			_grid.add_child(_cell(text, CELL_WIDTH))


func _cell(text: String, width: float, color := UiKit.INK) -> Label:
	var l := UiKit.label(text, 24, color)
	l.custom_minimum_size.x = width
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return l

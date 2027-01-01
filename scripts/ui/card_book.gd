class_name CardBook
extends BookScreen
## 카드 모아보기: 책 왼쪽의 책갈피로 보상 카드와 불씨를 넘기고, 왼쪽 쪽에서 누른 것의 효과와 지금까지 쌓인 값을 오른쪽 쪽에 적는다.
## 이번 판에서 쌓인 것이 먼저 오고, 아직 없는 것은 흐리게 뒤에 온다.

const CHAPTERS := {"cards": "보상", "ember": "불씨"}
const CELL := Vector2(184, 42)

var _stats: PlayerStats
var _chapter := "cards"
var _notes: VBoxContainer
var _marks := VBoxContainer.new()


## in_profile이면 프로필 창의 책갈피를 붙인다.
func _init(stats: PlayerStats, in_profile := false) -> void:
	_tab = "cards" if in_profile else ""
	_stats = stats


func _fill() -> void:
	_marks.add_theme_constant_override("separation", 8)
	_marks.position = Vector2(-112, 40)
	_book.add_child(_marks)
	_turn(_chapter)


## 갈래를 펼친다.
func _turn(chapter: String) -> void:
	_chapter = chapter
	for page: Control in [left, right, _marks]:
		for old in page.get_children():
			page.remove_child(old)
			old.queue_free()
	for id: String in CHAPTERS:
		_marks.add_child(mark(CHAPTERS[id], id == chapter, _turn.bind(id)))
	_notes = VBoxContainer.new()
	_notes.add_theme_constant_override("separation", 10)
	_scroll(right, _notes)
	if chapter == "ember":
		_list_embers()
	else:
		_list_cards()


func _list_cards() -> void:
	_heading(left, "보상 카드")
	var ids: Array = Cards.LIST.map(func(card): return card.id)
	left.add_child(UiKit.label("이번 판에서 고른 카드 %d장" % _sum(ids, _count), 24, UiKit.FADED))
	_list(ids, 2, _count, func(id): return Cards.find(id).name, _show_card)


func _list_embers() -> void:
	_heading(left, "불씨")
	var ids := Ember.TEXTS.keys()
	var note := "이번 판에서 쌓인 불씨 %d개" % _sum(ids, Ember.count)
	if not Ember.is_here():
		note = "이 모드에서는 불씨가 쌓이지 않습니다"
	elif Ember.counts().is_empty():
		note = "%d웨이브부터 쌓입니다" % Ember.FIRST
	left.add_child(UiKit.label(note, 24, UiKit.FADED))
	_list(ids, 1, Ember.count, func(id): return Ember.now_text(id) if Ember.count(id) > 0 else _flat(Ember.TEXTS[id]), _show_ember)


func _sum(ids: Array, count: Callable) -> int:
	return ids.reduce(func(sum, id): return sum + count.call(id), 0)


## 쌓인 것부터 늘어놓고 첫 번째 것을 펼친다. count(id)는 쌓인 수, title(id)는 칸에 적을 글이고 open(id)은 오른쪽 쪽을 채운다.
func _list(ids: Array, columns: int, count: Callable, title: Callable, open: Callable) -> void:
	var order := ids.filter(func(id): return count.call(id) > 0) + ids.filter(func(id): return count.call(id) == 0)
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	left.add_child(grid)
	var group := ButtonGroup.new()
	for id: String in order:
		var b := _entry(title.call(id), count.call(id), CELL.x if columns == 2 else PAGE.x)
		b.button_group = group
		b.pressed.connect(_show.bind(id, open))
		grid.add_child(b)
	grid.get_child(0).button_pressed = true
	_show(order[0], open)


func _show(id: String, open: Callable) -> void:
	for old in _notes.get_children():
		_notes.remove_child(old)
		old.queue_free()
	open.call(id)


func _count(id: String) -> int:
	return int(_stats.cards.get(id, 0))


func _entry(text: String, count: int, wide: float) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(wide, CELL.y)
	b.focus_mode = Control.FOCUS_NONE
	b.toggle_mode = true
	UiKit.style_cell(b, UiKit.PAPER_SLOT)
	for state in ["pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(state, UiKit.box(UiKit.PAPER_SLOT, UiKit.GOLD, false, Vector2.ZERO, 4))
	var title := UiKit.label(text, 24, UiKit.INK if count > 0 else UiKit.FADED)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS # 다 들어가지 않는 글은 오른쪽 쪽에서 읽는다.
	var line := UiKit.row(4, [title])
	if count > 0:
		line.add_child(UiKit.label(str(count), 24, UiKit.INK))
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 7)
	b.add_child(line)
	return b


func _show_card(id: String) -> void:
	var card := Cards.find(id)
	var is_fire := Waves.has_fire() and id in ["hp", "rest"] # 나 대신 모닥불에 듣는 카드
	var count := _count(id)
	_notes.add_child(UiKit.label(card.name, 32, UiKit.INK, UiKit.BOLD))
	_notes.add_child(_text("%d번 골랐습니다" % count if count > 0 else "아직 고르지 않았습니다", UiKit.FADED))
	_part("카드 한 장", [_flat(Cards.shown(id, Waves.has_fire()).text)])
	if count > 0 and not is_fire: # 모닥불에 준 값은 고른 웨이브마다 달라 여기서 더하지 않는다.
		_part("지금까지 쌓인 효과", _fate_lines(count) if card.has("roll") else [Cards.total_text(id, count)])


func _show_ember(id: String) -> void:
	var count := Ember.count(id)
	_notes.add_child(UiKit.label("불씨 %d개" % count if count > 0 else "아직 없는 불씨", 32, UiKit.INK, UiKit.BOLD))
	_part("불씨 하나", [_flat(Ember.TEXTS[id])])
	if count > 0:
		_part("지금까지 쌓인 효과", [Ember.now_text(id)])


func _part(title: String, lines: Array) -> void:
	_notes.add_child(_text(title, UiKit.INK, UiKit.BOLD))
	for line: String in lines:
		_notes.add_child(_text(line))


func _flat(text: String) -> String:
	return text.replace("\n", " ")


## 운명 굴리기로 오른 스탯. 나온 눈을 적어 두지 않던 때에 고른 것은 몇 번인지만 적는다.
func _fate_lines(count: int) -> Array[String]:
	var sums := {}
	for one: Array in _stats.fates:
		sums[one[0]] = sums.get(one[0], 0) + int(one[1])
	var lines: Array[String] = []
	for stat: String in PlayerStats.ORDER:
		if sums.has(stat):
			lines.append("%s +%d" % [PlayerStats.NAMES[stat], sums[stat]])
	if count > _stats.fates.size():
		lines.append("전에 고른 %d번은 나온 눈이 남아 있지 않습니다" % (count - _stats.fates.size()))
	return lines

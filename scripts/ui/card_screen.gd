class_name CardScreen
extends Control
## 웨이브가 끝날 때마다 주사위 3개를 굴려 나온 카드 중 1장을 고른다.

signal chosen(card: Dictionary)
signal dealt(ids: Array) ## YAME DICE로 다시 굴렸다. ids는 새로 나온 카드들
signal adventured ## 완벽한 모험으로 전체 목록을 폈다.

const RESULT_TIME := 1.1 ## 운명 굴리기의 결과를 보여주는 시간(초)
const ROLL_TIME := 0.6 ## 굴러가는 동안에는 잘못 누르지 않게 입력을 받지 않는다.

var _cards: Array[Dictionary] = []
var _can_adventure := false
var _wave := 0
var _stats: PlayerStats ## 지금까지 고른 카드를 모아 볼 때 쓴다. 없으면 버튼을 두지 않는다.
var _row := GridContainer.new()
var _is_full := false ## 전체 목록을 편 상태
var _title := UiKit.title("능력을 하나 고르세요")
var _adventure: Button
var _reroll := UiKit.dice_button("다시 굴리기", _on_reroll)
var _past: Button
var _ready_to_pick := false


## ids는 나온 카드들. wave는 방금 끝낸 웨이브. can_adventure는 완벽한 모험을 아직 쓰지 않았는지
func _init(ids: Array, can_adventure := false, wave := 0, stats: PlayerStats = null) -> void:
	_wave = wave
	_stats = stats
	_cards.assign(ids.map(_shown))
	_can_adventure = can_adventure


func _shown(id: String) -> Dictionary:
	return Cards.shown(id, Waves.has_fire(), _wave)


func _ready() -> void:
	UiKit.cover(self, 0.82)
	var v := UiKit.centered(self, 36)
	v.add_child(_title)
	_row.columns = 3
	_row.add_theme_constant_override("h_separation", 28)
	v.add_child(_row)
	_deal()
	var buttons := UiKit.row(16, [_reroll])
	if _stats and not _stats.cards.is_empty():
		_past = UiKit.button("고른 카드 보기", _show_past)
		_past.focus_mode = Control.FOCUS_NONE
		buttons.add_child(_past)
	v.add_child(buttons)
	if _can_adventure:
		_adventure = UiKit.button("완벽한 모험: 전체 목록에서 고르기", _show_all)
		_adventure.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_adventure.focus_mode = Control.FOCUS_NONE
		v.add_child(_adventure)
	_wait_roll()


func _wait_roll() -> void:
	_ready_to_pick = false
	get_tree().create_timer(ROLL_TIME).timeout.connect(func(): _ready_to_pick = true)


## YAME DICE를 하나 쓰고, 지금 카드들을 뺀 나머지에서 새로 뽑는다.
func _on_reroll() -> void:
	if not _ready_to_pick or not SaveData.spend_dice():
		return
	_cards.assign(Cards.draw(_cards.size(), _cards.map(func(card): return card.id)).map(func(card): return _shown(card.id)))
	dealt.emit(_cards.map(func(card): return card.id))
	UiKit.count_dice(_reroll)
	_clear()
	_deal()
	_wait_roll()


func _clear() -> void:
	for card in _row.get_children():
		_row.remove_child(card)
		card.queue_free()


func _deal() -> void:
	for i in _cards.size():
		_row.add_child(_card(i))


## 지금까지 고른 카드를 모아 본다. 보는 동안 숫자 키로 뒤의 카드가 골라지지 않게 한다.
func _show_past() -> void:
	if not _ready_to_pick:
		return
	set_process_unhandled_key_input(false)
	var book := CardBook.new(_stats)
	book.tree_exited.connect(func(): set_process_unhandled_key_input(true))
	add_child(book)


## 완벽한 모험: 모든 카드를 펼친다.
func _show_all() -> void:
	if not _ready_to_pick:
		return
	adventured.emit()
	_adventure.queue_free()
	_reroll.get_parent().queue_free()
	_is_full = true
	_title.text = "원하는 능력을 고르세요"
	_clear()
	_cards.assign(Cards.LIST.map(func(card): return _shown(card.id)))
	_row.columns = 5
	_row.add_theme_constant_override("h_separation", 10)
	_row.add_theme_constant_override("v_separation", 10)
	_deal()


func _card(index: int) -> Button:
	var card := _cards[index]
	var b := UiKit.button("", _pick.bind(index))
	b.custom_minimum_size = Vector2(236, 138) if _is_full else Vector2(300, 350)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", UiKit.panel_box())
	b.add_theme_stylebox_override("hover", UiKit.box(UiKit.ASH, UiKit.GOLD))
	b.add_theme_stylebox_override("pressed", UiKit.box(UiKit.NIGHT, UiKit.EMBER, false))
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 6 if _is_full else 22)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 2 if _is_full else 14)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	if not _is_full:
		_add_die(v).roll(index % 6 + 1, index * 0.08)
		var gap := Control.new()
		gap.custom_minimum_size.y = 6
		v.add_child(gap)
	v.add_child(UiKit.title(card.name, 24 if _is_full else 36))
	var text := UiKit.label(card.text, 24, UiKit.GOLD)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(text)
	if _is_full: # 숫자 키보다 카드가 많아 마우스로만 고른다.
		return b
	var cap := UiKit.keycap(str(index + 1))
	cap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(cap)
	return b


func _add_die(v: VBoxContainer) -> DieFace:
	var die := DieFace.new()
	die.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(die)
	return die


## 운명 굴리기: 고른 카드에서 주사위를 굴려 무엇이 올랐는지 보여준다.
func _roll_fate(index: int, card: Dictionary) -> void:
	for i in _row.get_child_count():
		_row.get_child(i).mouse_filter = Control.MOUSE_FILTER_IGNORE
		if i != index:
			_row.get_child(i).modulate.a = 0.35
	if is_instance_valid(_reroll):
		_reroll.disabled = true
	if is_instance_valid(_past):
		_past.disabled = true
	if is_instance_valid(_adventure):
		_adventure.disabled = true
	var v: VBoxContainer = _row.get_child(index).get_child(0)
	for child in v.get_children():
		v.remove_child(child)
		child.queue_free()
	_add_die(v).roll(card.face)
	var result := UiKit.title(" ", 24 if _is_full else 36, UiKit.GOLD)
	v.add_child(result)
	await get_tree().create_timer(ROLL_TIME).timeout
	result.text = "%s +%d" % [PlayerStats.NAMES[card.stat], card.face]
	await get_tree().create_timer(RESULT_TIME).timeout


func _unhandled_key_input(event: InputEvent) -> void:
	if not _is_full and event.is_pressed() and not event.is_echo():
		for i in _cards.size():
			if event.physical_keycode in [KEY_1 + i, KEY_KP_1 + i]:
				get_viewport().set_input_as_handled()
				_pick(i)
				return


func _pick(index: int) -> void:
	if not _ready_to_pick:
		return
	_ready_to_pick = false
	var card := _cards[index]
	if card.has("roll"):
		card = Cards.roll(card)
		await _roll_fate(index, card)
	# 이 화면을 먼저 닫아야 다음 화면의 일시정지가 유지된다.
	get_parent().remove_child(self)
	queue_free()
	chosen.emit(card)

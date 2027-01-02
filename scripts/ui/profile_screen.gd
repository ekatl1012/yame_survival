class_name ProfileScreen
extends Control
## 캐릭터 프로필: 장착 칸과 캐릭터, 스탯, 추출, 인벤토리, 스킬을 한 장의 종이에 모은 창.
## 멈춘 게임 화면 위에 뜨고, 뒤가 비쳐 보인다.

signal table_requested

const PAPER := preload("res://assets/ui/paper_profile.png")
const BOOK := preload("res://assets/ui/book.png")
const FATE := preload("res://assets/ui/fate_die_small.png")
const WOOD := preload("res://assets/sprites/firewood.png")
const LOCK := preload("res://assets/ui/lock.png")
const DIE := preload("res://assets/ui/die_small.png")
const EYE := preload("res://assets/ui/eye.png")
const EYE_OFF := preload("res://assets/ui/eye_off.png")

const COLUMNS := 9
const ROWS := 3 ## 한 번에 보이는 줄. 칸이 더 많으면 스크롤한다.
const CELL := 60
const GAP := 6
const SLOT := 50
const EDGE_SPEED := 420.0 ## 끌어서 고르며 인벤토리 밖으로 나갔을 때 스크롤되는 빠르기

var _player: Player
var _inventory: Inventory
var _to_fire: Button ## 모닥불 지키기가 아니면 null
var _extracting := false
var _enhancing := false ## 강화할 아이템을 고르는 중
var _locking := false ## 잠그거나 풀 아이템을 고르는 중
var _tossing := false ## 던질 아이템을 고르는 중. 다인전에서만 쓴다.
var _picked: Array[Dictionary] = []
var _dragging := false ## 추출할 아이템을 끌어서 고르는 중
var _drag_adds := true ## 끌어서 지나간 칸을 고르는지, 고른 것을 푸는지. 처음 누른 칸으로 정한다.
var _drag_from := Vector2.ZERO ## 지난번 마우스 위치. 인벤토리 안의 좌표

var _page: Control ## 프로필 종이. 가방이나 도감을 펼치면 숨긴다.
var _book_open: BookScreen
var _view: HeroView
var _slots := {}
var _rows := {}
var _points := UiKit.label("", 20, UiKit.INK)
var _trade: Button ## 남는 스탯 포인트를 운명점으로 바꾼다.
var _auto: Button ## 줍자마자 추출할 등급
var _book: Button
var _cancel: Button
var _table: Button
var _enhance: Button
var _to_dice: Button
var _all: Button
var _toss: Button
var _sort: Button
var _lock: Button
var _fate_row: Control
var _fate := UiKit.label("", 32, UiKit.INK, UiKit.BOLD)
var _note := PanelContainer.new()
var _note_text := UiKit.label("", 20)
var _note_grade := UiKit.label("", 20)
var _grid := GridContainer.new()
var _scroll := ScrollContainer.new()
var _strike: Button
var _skill_row := UiKit.row(GAP)


func _init(player: Player) -> void:
	_player = player
	_inventory = player.inventory


var _mana: Label ## 마나하트를 새겼을 때만 있다.
var _buy_mana: Button


func _ready() -> void:
	UiKit.cover(self, 0.3)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.position.y = 54 # 위쪽 HUD를 가리지 않게 내린다.
	add_child(center)
	var paper := UiKit.paper(PAPER, Vector2(56, 28))
	center.add_child(paper)
	var body := VBoxContainer.new()
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation", 10)
	paper.add_child(body)

	var top := UiKit.row(14, [_build_equipment(), _build_stats(), _build_book()])
	top.alignment = BoxContainer.ALIGNMENT_BEGIN
	body.add_child(top)
	_note.add_child(UiKit.row(8, [_note_text, _note_grade]))
	_note.custom_minimum_size.y = 32
	_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_all = UiKit.paper_button("", _pick_all, Vector2(108, 32))
	_toss = UiKit.paper_button("", _set_tossing, Vector2(84, 32))
	_sort = UiKit.paper_button("", _sort_bag, Vector2(84, 32))
	_sort.tooltip_text = "누를 때마다 등급순, 부위순, 인물순으로 정렬"
	_lock = UiKit.paper_button("", _set_locking, Vector2(36, 32))
	_lock.icon = UiKit.scaled(LOCK, 2)
	_lock.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_auto = UiKit.paper_button("", _turn_auto, Vector2(108, 32))
	_auto.tooltip_text = "고른 등급까지는 줍자마자 추출합니다. 누를 때마다 바뀝니다"
	for b: Button in [_all, _toss, _sort, _lock, _auto]:
		_flatten(b) # 옆의 안내 줄과 높이를 맞춘다.
	body.add_child(UiKit.row(6, [_note, _auto, _all, _toss, _sort, _lock]))
	body.add_child(_build_bag())
	body.add_child(_skill_row)
	_build_skills()

	# 종이 오른쪽 위 모서리의 닫기 버튼
	var close := UiKit.paper_button("X", queue_free, Vector2(38, 38))
	close.position = Vector2(PAPER.get_width() * UiKit.PX - 56, 18)
	close.tooltip_text = "닫기  " + SaveData.key_name("profile")
	var corner := Control.new()
	corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	corner.custom_minimum_size = PAPER.get_size() * UiKit.PX
	corner.add_child(close)
	center.add_child(corner)
	var tabs := BookScreen.bookmarks("profile", _open_book)
	tabs.position = Vector2(PAPER.get_width() * UiKit.PX - 6, 40)
	corner.add_child(tabs)
	_page = center
	if Party.is_on(): # 창을 열어 둔 채로도 아이템을 줍는다.
		_inventory.changed.connect(_refresh, CONNECT_DEFERRED)
	_refresh()


# --- 만들기 ---

func _build_equipment() -> Control:
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 6)
	for slot in ["head", "clothes", "shoes", "weapon"]:
		left.add_child(_equip_slot(slot))
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", UiKit.box(UiKit.COAL, UiKit.INK, false, Vector2(0, 0)))
	frame.custom_minimum_size = Vector2(144, 218)
	_view = HeroView.new(_player.look, 3, 16)
	_view.enclose(Vector2(16, 6))
	var level := UiKit.label("Lv.%d" % _player.stats.level, 32, UiKit.CREAM, UiKit.BOLD)
	level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 2)
	_view.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(_view)
	v.add_child(level)
	frame.add_child(v)
	var accessory := _equip_slot("accessory")
	accessory.size_flags_vertical = Control.SIZE_SHRINK_END
	return UiKit.row(6, [left, frame, accessory])


func _equip_slot(slot: String) -> Button:
	var b := _cell(SLOT)
	b.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT and _inventory.equipment.has(slot):
			_toggle_lock(_inventory.equipment[slot]))
	b.pressed.connect(func():
		if _locking:
			if _inventory.equipment.has(slot):
				_toggle_lock(_inventory.equipment[slot])
			return
		if _tossing:
			_say("장착한 아이템은 빼야 던질 수 있습니다")
			return
		if _enhancing:
			if _inventory.equipment.has(slot):
				_open_enhance(_inventory.equipment[slot])
			return
		if _inventory.equipment.has(slot) and not _inventory.unequip(slot):
			_say("인벤토리가 가득 차서 뺄 수 없습니다")
			return
		_refresh())
	b.mouse_entered.connect(func():
		if _inventory.equipment.has(slot):
			_describe(_inventory.equipment[slot])
		else:
			_say("%s 칸" % Items.SLOT_NAMES[slot]))
	b.mouse_exited.connect(_say_hint)
	var icon := UiKit.cell_icon(b, Items.SLOT_ICONS[slot])
	# 눈 버튼: 장착한 채로 외형만 켜고 끈다.
	var eye := UiKit.paper_button("", func():
		_inventory.set_shown(slot, slot in _inventory.hidden)
		_refresh(), Vector2(30, 22))
	eye.position = Vector2(SLOT - 22, SLOT - 18)
	b.add_child(eye)
	_slots[slot] = {"button": b, "icon": icon, "eye": eye}
	return b


func _build_stats() -> Control:
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 4)
	_trade = UiKit.paper_button("", _trade_points, Vector2(132, 32))
	_flatten(_trade)
	_points.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(UiKit.row(6, [_points, _trade]))
	for stat in PlayerStats.ORDER:
		var name_label := UiKit.label(PlayerStats.NAMES[stat], 24, UiKit.INK)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var value := UiKit.label("", 32, UiKit.INK, UiKit.BOLD)
		var one := UiKit.paper_button("+1", _invest.bind(stat, 1), Vector2(42, 32))
		var five := UiKit.paper_button("+5", _invest.bind(stat, 5), Vector2(42, 32))
		var row := UiKit.row(6, [name_label, value, one, five])
		# 스탯에 마우스를 올리면 효과를 아래 줄에 보여준다.
		for c: Control in [row, one, five]:
			c.mouse_filter = Control.MOUSE_FILTER_STOP
			c.mouse_entered.connect(func(): _say(_effect(stat)))
			c.mouse_exited.connect(_say_hint)
		v.add_child(row)
		_rows[stat] = {"value": value, "buttons": [one, five]}
	if _player.techs.passive("yj_mana") > 0.0:
		v.add_child(_build_mana())
	return v


## 용인::조감의 마나하트: 스탯 포인트로 최대 마나를 찍는다.
func _build_mana() -> Control:
	var name_label := UiKit.label("마나", 24, UiKit.INK)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mana = UiKit.label("", 32, UiKit.INK, UiKit.BOLD)
	_buy_mana = UiKit.paper_button("+1 (%d점)" % Balance.YJ_MANA_COST, func():
		_player.yongin.buy()
		_refresh()
		_say(_mana_effect()), Vector2(90, 32))
	var row := UiKit.row(6, [name_label, _mana, _buy_mana])
	for c: Control in [row, _buy_mana]:
		c.mouse_filter = Control.MOUSE_FILTER_STOP
		c.mouse_entered.connect(func(): _say(_mana_effect()))
		c.mouse_exited.connect(_say_hint)
	return row


func _mana_effect() -> String:
	return "최대 마나 %d/%d, 마력 +%d" % [_player.yongin.most, Balance.YJ_MANA_MOST, _player.yongin.most * Balance.YJ_MANA_MAG]


func _build_book() -> Control:
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_END
	v.add_theme_constant_override("separation", 6)
	var fate := UiKit.row(4, [UiKit.icon(FATE, 2), _fate])
	fate.mouse_filter = Control.MOUSE_FILTER_STOP
	fate.tooltip_text = "운명점"
	v.add_child(fate)
	_fate_row = fate
	_table = UiKit.paper_button("TABLE", table_requested.emit, Vector2(76, 32))
	_enhance = UiKit.paper_button("강화", func():
		_enhancing = true
		_tossing = false
		_locking = false
		_refresh(), Vector2(76, 32))
	_cancel = UiKit.paper_button("취소", _set_extracting.bind(false), Vector2(76, 32))
	_to_dice = UiKit.paper_button("주사위", _extract_to_dice, Vector2(76, 72))
	_put_icon(_to_dice, DIE)
	for b: Button in [_table, _enhance, _cancel, _to_dice]:
		v.add_child(b)
	if _camp():
		_to_fire = UiKit.paper_button("땔감", _extract_to_fire, Vector2(76, 50))
		_put_icon(_to_fire, WOOD)
		_flatten(_to_fire, 3)
		v.add_child(_to_fire)
	_book = UiKit.paper_button("추출", _on_book, Vector2(76, 84))
	v.add_child(_book)
	for b: Button in [_to_dice, _book]: # 추출할 때 종이가 길어지지 않게 한다.
		_flatten(b, 3)
	return v


## 위아래 여백을 줄여 버튼을 낮춘다.
func _flatten(b: Button, top := 0) -> void:
	for state in ["normal", "hover", "pressed", "disabled"]:
		var flat := UiKit.theme().get_stylebox(state, "PaperButton").duplicate()
		flat.content_margin_top = top
		flat.content_margin_bottom = 0
		b.add_theme_stylebox_override(state, flat)


## 글자 위에 그림을 얹는다.
func _put_icon(b: Button, picture: Texture2D, times := 2) -> void:
	b.icon = UiKit.scaled(picture, times)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	b.add_theme_constant_override("h_separation", 0)


func _build_bag() -> Control:
	_scroll.custom_minimum_size = Vector2(0, ROWS * CELL + (ROWS - 1) * GAP)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override("h_separation", GAP)
	_grid.add_theme_constant_override("v_separation", GAP)
	_scroll.add_child(_grid)
	return _scroll


func _build_skills() -> void:
	for old in _skill_row.get_children():
		_skill_row.remove_child(old)
		old.queue_free()
	for key: String in ["skill_q", "skill_e", "skill_r"]:
		var star := _player.skill_on(key)
		var b := _skill_cell(key, LOCK if star.is_empty() else Techs.icon(Techs.skill_info(star).picture))
		b.mouse_entered.connect(_say_skill.bind(key))
		b.pressed.connect(_pick_skill.bind(key))
		_skill_row.add_child(b)
	_strike = _skill_cell("attack", LOCK)
	_strike.mouse_entered.connect(_say_strike)
	_strike.pressed.connect(_pick_skill.bind("attack"))
	_skill_row.add_child(_strike)


## 그 칸에 놓을 스킬을 고르는 창을 띄운다.
func _pick_skill(key: String) -> void:
	var picker := SkillPicker.new(_player, key)
	picker.tree_exited.connect(reload)
	add_child(picker)


func _skill_cell(key: String, icon: Texture2D) -> Button:
	var b := _cell(54)
	b.custom_minimum_size.x = 0
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiKit.style_cell(b, UiKit.PAPER_SLOT)
	var content := UiKit.row(10, [UiKit.action_cap(key), UiKit.icon(icon, 2, UiKit.FADED if icon == LOCK else Color.WHITE)])
	content.name = "Content"
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(content)
	b.mouse_exited.connect(_say_hint)
	return b


func _say_skill(action: String) -> void:
	var star := _player.skill_on(action)
	if star.is_empty():
		_say("%s 스킬: 잠김" % SaveData.key_name(action).to_upper())
		return
	var info := Techs.skill_info(star)
	_say("%s: MP %s" % [info.name, String.num(_player.mp_cost(_player.skill_mp(star)), 1)])


func _say_strike() -> void:
	var strike := _player.jinyeong.form(_player.techs.strike)
	var s := _player.stats
	var power := _player.power() * _player.space_power()
	var bounds := s.strike_range(strike, 1.0 + _player.strike_gear("space_stat"))
	_say("%s: 피해 %s~%s" % [Techs.STRIKES[strike].name, Tally.short(bounds[0] * power), Tally.short(bounds[1] * power)])


func _cell(side: int) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(side, side)
	return b


# --- 동작 ---

## 모든 스탯이 끝까지 올라 남는 포인트를 운명점으로 바꾼다.
func _trade_points() -> void:
	var s := _player.stats
	if s.can_invest() or _inventory.is_fateless:
		return
	var gained := s.points / Balance.FATE_FOR_POINTS
	s.points -= gained * Balance.FATE_FOR_POINTS
	_inventory.fate_points += gained
	_refresh()
	_say("운명점 +%d" % gained)


func _turn_auto() -> void:
	SaveData.auto_extract = SaveData.auto_extract + 1 if SaveData.auto_extract < Inventory.AUTO_MOST else -1
	SaveData.save_file()
	_refresh()
	_say("%s 등급까지 줍자마자 추출합니다" % Items.GRADES[SaveData.auto_extract].name if SaveData.auto_extract >= 0 else "줍자마자 추출하지 않습니다")


func _invest(stat: String, amount: int) -> void:
	_player.change_stats(_player.stats.invest.bind(stat, amount))
	_refresh()
	_say(_effect(stat))


## 책을 한 번 누르면 고르기 시작하고, 고른 뒤 다시 누르면 운명점으로 추출한다.
func _on_book() -> void:
	if _extracting:
		var rolls := _inventory.extract(_picked)
		_set_extracting(false)
		var dice := ExtractDice.new(rolls)
		dice.landed.connect(func(total: int):
			var extra := Trials.extra_fate(rolls.size())
			_inventory.fate_points += total + extra
			_refresh()
			if extra > 0:
				_say("이야기의 시련: 운명점 +%d" % extra))
		add_child(dice)
	else:
		_set_extracting(true)


## 고른 아이템을 강화 주사위로 추출한다.
func _extract_to_dice() -> void:
	var made := _inventory.make_dice(_picked)
	_set_extracting(false)
	add_child(ExtractDice.new(made, ExtractDice.Mode.MAKE))


## 모닥불 지키기인지
func _camp() -> Camp:
	return Camp.now if is_instance_valid(Camp.now) else null


## 고른 아이템을 땔감으로 태운다. 나온 눈만큼 모닥불이 살아난다.
func _extract_to_fire() -> void:
	var rolls := _inventory.extract(_picked)
	_set_extracting(false)
	var dice := ExtractDice.new(rolls, ExtractDice.Mode.FUEL)
	dice.landed.connect(func(total: int): _camp().give("fuel", total))
	add_child(dice)


func _open_enhance(item: Dictionary) -> void:
	_set_extracting(false)
	var screen := EnhanceScreen.new(_inventory, item)
	screen.tree_exited.connect(_refresh)
	add_child(screen)


func _set_extracting(on: bool) -> void:
	_extracting = on
	_enhancing = false
	_tossing = false
	_locking = false
	_dragging = false
	_picked.clear()
	_refresh()


## 던질 아이템을 고르기 시작하거나 그만둔다.
func _set_tossing() -> void:
	_tossing = not _tossing
	_enhancing = false
	_locking = false
	_refresh()


## 잠그거나 풀 아이템을 고르기 시작하거나 그만둔다. 오른쪽 버튼으로 누르면 이것 없이도 된다.
func _set_locking() -> void:
	_locking = not _locking
	_refresh()


func _toggle_lock(item: Dictionary) -> void:
	_inventory.toggle_lock(item)
	if Items.is_locked(item):
		_set_picked(item, false)
	_refresh()
	_describe(item)


## 고르는 중에도 고른 것은 그대로 남는다.
func _sort_bag() -> void:
	_inventory.sort_items()
	_refresh()


func _on_item(item: Dictionary) -> void:
	if _locking:
		_toggle_lock(item)
		return
	if _tossing and Items.is_locked(item):
		_say("잠근 아이템은 던질 수 없습니다")
		return
	if _tossing:
		if Party.now.coop.tossed.toss(item):
			_refresh()
		else:
			_say("지금은 던질 수 없습니다")
		return
	if _enhancing:
		_open_enhance(item)
		return
	if _extracting: # 누르는 순간 _start_drag가 이미 골랐다.
		return
	_inventory.equip(item)
	_refresh()


## 추출할 수 있는 아이템. 잠근 것은 뺀다.
func _loose() -> Array[Dictionary]:
	return _inventory.items.filter(func(item): return not Items.is_locked(item))


## 모두 고른다. 이미 모두 골랐으면 모두 푼다.
func _pick_all() -> void:
	var loose := _loose()
	var is_full := _picked.size() == loose.size()
	_picked.clear()
	if not is_full:
		_picked.append_array(loose)
	_show_picked()


## 누른 칸을 고르거나 풀고, 떼기 전까지 지나가는 칸들도 똑같이 한다.
func _start_drag(item: Dictionary) -> void:
	if not _extracting:
		return
	_dragging = true
	_drag_adds = _picked_index(item) < 0
	_drag_from = _grid.get_local_mouse_position()
	_set_picked(item, _drag_adds)
	_show_picked()
	if Items.is_locked(item):
		_say("잠근 아이템은 추출할 수 없습니다")


func _set_picked(item: Dictionary, on: bool) -> void:
	var index := _picked_index(item)
	if on and index < 0 and not Items.is_locked(item):
		_picked.append(item)
	elif not on and index >= 0:
		_picked.remove_at(index)


## 빠르게 끌어도 빠지는 칸이 없도록 지난 위치부터 이어 본다.
func _drag_to(at: Vector2) -> void:
	var steps := ceili(_drag_from.distance_to(at) / (CELL / 4.0))
	for i in steps:
		var spot := _drag_from.lerp(at, (i + 1.0) / steps)
		var cell := Vector2i((spot / (CELL + GAP)).floor())
		var index := cell.y * COLUMNS + cell.x
		if spot.x >= 0.0 and spot.y >= 0.0 and cell.x < COLUMNS and index < _inventory.items.size():
			_set_picked(_inventory.items[index], _drag_adds)
	_drag_from = at
	if steps > 0:
		_show_picked()


func _process(delta: float) -> void:
	if not _dragging:
		return
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_dragging = false
		return
	var y := _scroll.get_local_mouse_position().y
	if y < 0.0 or y > _scroll.size.y:
		_scroll.scroll_vertical += roundi(EDGE_SPEED * delta) * (-1 if y < 0.0 else 1)
	# 보이는 칸까지만 고른다.
	var at := _grid.get_local_mouse_position()
	at.y = clampf(at.y, _scroll.scroll_vertical + 1.0, _scroll.scroll_vertical + _scroll.size.y - 1.0)
	_drag_to(at)


func _picked_index(item: Dictionary) -> int:
	for i in _picked.size():
		if is_same(_picked[i], item):
			return i
	return -1


## 책갈피를 눌러 가방이나 도감을 펼친다. 책을 닫으면 창도 함께 닫힌다.
func _open_book(tab: String) -> void:
	if _book_open:
		_book_open.queue_free()
		_book_open = null
	_set_extracting(false)
	_page.visible = tab == "profile"
	if tab == "profile":
		return
	var book: BookScreen
	match tab:
		"bag": book = BagScreen.new(_inventory)
		"cards": book = CardBook.new(_player.stats, true)
		_: book = CodexScreen.new(true)
	_book_open = book
	book.tab_picked.connect(_open_book)
	book.tree_exited.connect(func():
		if _book_open == book and is_inside_tree():
			queue_free())
	add_child(book)


# --- 보여주기 ---

## 이 창 위에 띄운 TABLE에서 테크를 열고 돌아왔을 때 새로 그린다.
func reload() -> void:
	_build_skills()
	_refresh()


func _effect(stat: String) -> String:
	var s := _player.stats
	var extra: String = " (강화 +%d)" % s.enhanced[stat] if s.enhanced.has(stat) else ""
	if s.geared(stat) > 0:
		extra += " (등급 +%d%%: +%d)" % [roundi(s.lifted[stat] * 100.0), s.geared(stat)]
	match stat:
		"vit": return "최대 HP %d, 인벤토리 %d칸%s" % [roundi(s.max_hp()), s.bag_size(), extra]
		"str":
			var power := s.total("str") * Balance.STR_SKILL_POWER * 100.0
			return "스킬 피해 +%.1f%%, 기본 공격 피해 %s~%s" % ([power] + s.strike_range(Techs.BASIC).map(func(v): return Tally.short(v))) + extra
		"agi": return "이동속도 +%d%%, 시야 +%.1f%%" % [roundi(s.total("agi")), s.total("agi") * 0.5] + extra
		"mag": return "최대 MP %d, MP 회복 +%d%%" % [roundi(s.max_mp()), roundi((s.mp_gain_mult() - 1.0) * 100.0)] + extra
	var spare := s.spare_pro() * Balance.PRO_SKILL_POWER * 100.0
	return "쿨타임 -%.1f%%" % ((1.0 - s.skill_cooldown_mult()) * 100.0) + (", 스킬 피해 +%.1f%%" % spare if spare > 0.0 else "") + extra


func _refresh() -> void:
	var s := _player.stats
	_view.hero.set_equipment(_inventory.equipment, _inventory.hidden)
	for slot: String in _slots:
		var parts: Dictionary = _slots[slot]
		var worn: bool = _inventory.equipment.has(slot)
		var item: Dictionary = _inventory.equipment.get(slot, {})
		UiKit.style_cell(parts.button, Items.fill(item) if worn else UiKit.PAPER_SLOT)
		parts.icon.texture = UiKit.scaled(Items.icon(item) if worn else Items.SLOT_ICONS[slot], 3)
		parts.icon.modulate = Items.tint(item) if worn else Color(UiKit.FADED, 0.45)
		parts.button.tooltip_text = SaveData.key_text(Items.describe(item)) if worn else ""
		parts.eye.visible = worn
		UiKit.enhance_mark(parts.button, item)
		UiKit.lock_mark(parts.button, item)
		var shown: bool = slot not in _inventory.hidden
		parts.eye.icon = UiKit.scaled(EYE if shown else EYE_OFF, 2)
		parts.eye.tooltip_text = "외형 끄기" if shown else "외형 켜기"

	if _mana:
		_mana.text = str(_player.yongin.most)
		_buy_mana.disabled = not _player.yongin.can_buy()
	_trade.visible = s.points >= Balance.FATE_FOR_POINTS and not s.can_invest() and not _inventory.is_fateless
	_points.text = ("포인트 %d" if _trade.visible else "남은 스탯 포인트 %d") % s.points
	_trade.text = "운명점 %d로" % (s.points / Balance.FATE_FOR_POINTS)
	_trade.tooltip_text = "스탯 포인트 %d점을 운명점 1로 바꿉니다" % Balance.FATE_FOR_POINTS
	for stat in _rows:
		var row: Dictionary = _rows[stat]
		row.value.text = str(roundi(s.raw(stat)))
		for b: Button in row.buttons:
			b.disabled = s.points == 0 or s.values[stat] >= s.cap(stat)

	var strike_icon: TextureRect = _strike.get_node("Content").get_child(1)
	strike_icon.texture = UiKit.scaled(Techs.icon(Techs.STRIKES[_player.jinyeong.form(_player.techs.strike)].picture), 2)
	strike_icon.modulate = Color.WHITE
	_fate.text = str(_inventory.fate_points)
	# 추출하는 동안에는 운명점과 주사위 버튼을 같은 크기로 나란히 보여준다.
	_book.text = "운명점" if _extracting else "추출"
	_book.custom_minimum_size.y = (50 if _to_fire else 72) if _extracting else 84
	_put_icon(_book, FATE if _extracting else BOOK, (1 if _to_fire else 2) if _extracting else 3)
	_table.visible = not _extracting and not _enhancing
	_enhance.visible = _table.visible
	_book.visible = not _enhancing and not (_extracting and _inventory.is_fateless) # RP 모드에서는 주사위로만 바꾼다.
	_to_dice.visible = _extracting
	if _to_fire: # 버튼 세 개가 들어가게 낮춘다.
		_to_fire.visible = _extracting
		_to_dice.custom_minimum_size.y = 50
		_put_icon(_to_dice, DIE, 1)
	_fate_row.visible = not _extracting and not _inventory.is_fateless # 큰 버튼 두 개가 들어갈 자리를 낸다. 운명점은 위쪽 HUD에도 보인다.
	_all.visible = _extracting
	_auto.visible = _extracting and not _inventory.is_fateless
	_auto.text = "자동: %s" % (Items.GRADES[SaveData.auto_extract].name if SaveData.auto_extract >= 0 else "끔")
	_toss.visible = Party.is_on() and not _extracting
	_toss.text = "그만" if _tossing else "던지기"
	_sort.visible = not _extracting and not _enhancing and not _tossing and not _locking
	_sort.text = _inventory.sorted_by if _inventory.sorted_by else "정렬"
	_lock.visible = not _enhancing and not _tossing and not _extracting
	_lock.tooltip_text = "잠금 그만두기" if _locking else "아이템 잠금 (오른쪽 클릭)"
	_lock.modulate = UiKit.GOLD if _locking else Color.WHITE
	_cancel.visible = _extracting or _enhancing
	_fill_bag()
	_show_picked()


## 고른 칸의 테두리와 버튼만 새로 그린다. 칸을 다시 만들지 않아 끄는 도중에도 부를 수 있다.
func _show_picked() -> void:
	for i in _inventory.items.size():
		var item := _inventory.items[i]
		UiKit.style_cell(_grid.get_child(i), Items.fill(item), UiKit.GOLD if _picked_index(item) >= 0 else UiKit.INK)
	# 가방이 비어도 자동 추출은 켜고 끌 수 있게 연다. RP 모드에는 자동 추출이 없다.
	_book.disabled = _inventory.items.is_empty() and _inventory.is_fateless if not _extracting else _picked.is_empty()
	_to_dice.disabled = _picked.is_empty()
	if _to_fire:
		_to_fire.disabled = _picked.is_empty()
	var loose := _loose().size()
	_all.disabled = loose == 0
	_all.text = "모두 해제" if loose > 0 and _picked.size() == loose else "모두 선택"
	_say_hint()


func _fill_bag() -> void:
	var open := _inventory.capacity()
	# 칸이 줄어 가진 아이템이 칸보다 많아져도 모두 보여준다.
	var count := maxi(ROWS * COLUMNS, ceili(maxi(open, _inventory.items.size()) / float(COLUMNS)) * COLUMNS)
	for old in _grid.get_children():
		_grid.remove_child(old)
		old.queue_free()
	for i in count:
		var b: Button
		if i < _inventory.items.size():
			var item := _inventory.items[i]
			b = ItemCell.new(item, _inventory.equipment.get(item.slot, {}), CELL)
			b.lock_pressed.connect(_toggle_lock.bind(item))
			if _extracting and Items.is_locked(item):
				b.modulate = Color(1, 1, 1, 0.55)
			b.button_down.connect(_start_drag.bind(item))
			b.pressed.connect(_on_item.bind(item))
			b.mouse_entered.connect(_describe.bind(item))
			b.mouse_exited.connect(_say_hint)
		else:
			b = _cell(CELL)
			b.disabled = true
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
			UiKit.style_cell(b, UiKit.PAPER_SLOT)
			if i >= open: # 아직 열리지 않은 칸
				b.modulate.a = 0.3
		_grid.add_child(b)


func _say_hint() -> void:
	if _enhancing:
		_say("강화나 합성할 아이템을 누르세요. 가진 강화 주사위 %d개" % _inventory.dice.reduce(func(sum, count): return sum + count))
	elif _locking:
		_say("잠그거나 풀 아이템을 누르세요")
	elif _tossing:
		_say("던질 아이템을 누르세요. 앞에 떨어집니다")
	elif _extracting:
		if _picked.is_empty():
			_say("추출할 아이템이 없습니다" if _inventory.items.is_empty() else "추출할 아이템을 누르거나 끌기")
			return
		var low := 0
		var high := 0
		for item in _picked:
			low += Items.point_range(item)[0]
			high += Items.point_range(item)[1]
		var count := "강화 잃음! %d개" if _picked.any(Items.is_worked) else "주사위 %d"
		_say(count % _picked.size() + ("" if _inventory.is_fateless else (" / 눈 %d~%d" if _to_fire else " / 운명점 %d~%d") % [low, high]))
	else:
		_say("인벤토리 %d / %d" % [_inventory.items.size(), _inventory.capacity()])


func _say(text: String) -> void:
	_note_text.text = text
	_note_grade.text = ""
	_note.add_theme_stylebox_override("panel", UiKit.box(UiKit.COAL, UiKit.INK, false, Vector2(8, 1), 2))


## 이름 옆에 작게 (등급). 배경과 등급 글자는 등급 색을 따른다.
func _describe(item: Dictionary) -> void:
	_say(Items.full_name(item))
	_note_grade.text = "(%s)" % Items.GRADES[item.grade].name
	_note_grade.add_theme_color_override("font_color", Items.color(item))
	var extras: Array[String] = []
	if item.has("sockets"):
		var sockets := Items.sockets(item)
		extras.append("  칸 %d/%d" % [sockets.size() - sockets.count({}), sockets.size()])
	if item.has("fused"):
		extras.append("  합성 %d" % Items.fuse_count(item))
	var room := _note.size.x - _wide(_note_grade.text) - 32.0
	for extra in extras: # 줄에 들어가는 만큼만 적는다.
		if _wide(_note_text.text + extra) <= room:
			_note_text.text += extra
	var short := _note_text.text
	while _wide(_note_text.text) > room and short.length() > 1:
		short = short.left(-1)
		_note_text.text = short + "..."
	_note.add_theme_stylebox_override("panel", UiKit.box(Items.fill(item), UiKit.INK, false, Vector2(8, 1), 2))


static func _wide(text: String) -> float:
	return UiKit.REGULAR.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("profile") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		queue_free()

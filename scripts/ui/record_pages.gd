class_name RecordPages
extends VBoxContainer
## 전적 보기: 저장한 프로필과 업적을 두 탭으로 나눠 본다.

const PAGE := Vector2(1118, 456)
const FEAT_WIDTH := 408.0
const CLAIM_WIDTH := 80
const LINES_WIDTH := 100
const HINT_WIDTH := 204
const HONOR_WIDTH := 204
const FILTERS := ["전체", "깬 것", "안 깬 것"]
const FAVORITE := preload("res://assets/ui/star_big.png")
const FAVORITE_TINT := Color("ff9fc0") ## TABLE의 즐겨찾기와 같은 색
const SORTS := ["최근", "웨이브", "레벨", "이름"]

static var _open := 0 ## 마지막으로 펼친 탭
static var _sort := 0 ## 고른 SORTS의 자리

var _tabs := UiKit.row(8)
var _pages: Array[Control] = []
var _dice := UiKit.title("", 32, UiKit.GOLD) ## 가진 YAME DICE의 수
var _hints: Array[Button] = [] ## 숨은 업적의 조건을 여는 버튼들
var _honors := {} ## 업적 id -> 머리 위에 띄우는 버튼
var _filter := 0 ## 고른 FILTERS의 자리
var _filter_row := UiKit.row(6)
var _search := LineEdit.new()
var _cards := {} ## 업적 id -> 업적 탭의 칸
var _groups := {} ## 소제목 -> 그 아래의 업적들
var _nothing := UiKit.title("맞는 업적이 없습니다", 24, UiKit.MUTED)
var _feat_scroll: ScrollContainer
var _profile_page := _page()
var _picks := {} ## 전적의 자리 -> 저장한 프로필을 고르는 버튼
var _picked := 0 ## 펼친 프로필의 자리
var _holder: VBoxContainer ## 펼친 프로필이 놓이는 곳
var _favor: Button ## 펼친 프로필을 즐겨찾기에 넣고 빼는 버튼
var _name_field: LineEdit ## 펼친 프로필의 이름. 저장한 프로필이 없으면 null


func _init() -> void:
	add_theme_constant_override("separation", 14)
	add_child(UiKit.title("전적 보기"))
	add_child(_tabs)
	_add_page("프로필 전적 보기", _profiles())
	_add_page("업적", _feats())
	_count_gifts()
	_turn(_open)


func _add_page(title: String, page: Control) -> void:
	var tab := UiKit.button(title, _turn.bind(_pages.size()), 260)
	tab.custom_minimum_size.y = 44
	tab.add_theme_font_size_override("font_size", 24)
	_tabs.add_child(tab)
	page.custom_minimum_size = PAGE
	_pages.append(page)
	add_child(page)


func _turn(index: int) -> void:
	_open = index
	for i in _pages.size():
		_pages[i].visible = i == index
		_tabs.get_child(i).theme_type_variation = "PrimaryButton" if i == index else ""


func _page() -> VBoxContainer:
	var page := VBoxContainer.new()
	page.alignment = BoxContainer.ALIGNMENT_CENTER
	page.add_theme_constant_override("separation", 14)
	return page


func _scroll(inside: Control, tall: float) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = tall
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	margin.add_child(inside)
	scroll.add_child(margin)
	return scroll


func _profiles() -> Control:
	_fill_profiles()
	return _profile_page


## 프로필 탭을 새로 채운다. picked번째 프로필을 펼친다.
func _fill_profiles(picked := 0) -> void:
	for old in _profile_page.get_children():
		_profile_page.remove_child(old)
		old.queue_free()
	_name_field = null
	if SaveData.best_wave > 0:
		_profile_page.add_child(UiKit.title("최고 웨이브 %d" % SaveData.best_wave, 32, UiKit.GOLD))
	if SaveData.records.is_empty():
		_profile_page.add_child(UiKit.title("아직 저장한 프로필이 없습니다", 24, UiKit.CREAM))
		_profile_page.add_child(UiKit.title("쓰러진 뒤 캐릭터 프로필에서 저장하면 여기에 모입니다", 24, UiKit.MUTED))
		return
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 14)
	var scroll := _scroll(list, 238)
	_holder = VBoxContainer.new()
	_holder.custom_minimum_size = Vector2(768, 408)
	_make_name_field()
	var side := VBoxContainer.new()
	side.custom_minimum_size.x = 330
	side.add_theme_constant_override("separation", 10)
	for one: Control in [_sort_row(), scroll, _name_field, UiKit.row(10, [_favor_button(picked), _erase_button()])]:
		side.add_child(one)
	_profile_page.add_child(UiKit.row(20, [side, _holder]))
	var group := ButtonGroup.new()
	_picks.clear()
	for i in _order():
		var b := UiKit.button(_pick_text(SaveData.records[i]), _pick.bind(i))
		b.add_theme_font_override("font", UiKit.REGULAR)
		b.add_theme_font_size_override("font_size", 24)
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.toggle_mode = true
		if _is_favorite(SaveData.records[i]):
			b.icon = FAVORITE
			b.expand_icon = true
			b.add_theme_constant_override("icon_max_width", 34)
			for state in ["normal", "hover", "focus"]:
				b.add_theme_color_override("icon_%s_color" % state, FAVORITE_TINT)
		b.button_group = group
		b.button_pressed = i == picked
		list.add_child(b)
		_picks[i] = b
	_pick(picked)
	if is_inside_tree(): # 펼친 프로필이 보이게 내린다.
		await get_tree().process_frame
		if is_instance_valid(scroll) and is_instance_valid(_picks.get(picked)):
			scroll.ensure_control_visible(_picks[picked])


## 목록에 놓는 차례대로 전적의 자리. 즐겨찾기가 먼저이고, 값이 같으면 나중에 저장한 것이 먼저다.
static func _order() -> Array:
	var order := range(SaveData.records.size())
	order.sort_custom(func(a: int, b: int) -> bool:
		var one: Dictionary = SaveData.records[a]
		var two: Dictionary = SaveData.records[b]
		if _is_favorite(one) != _is_favorite(two):
			return _is_favorite(one)
		match SORTS[_sort]:
			"웨이브", "레벨":
				var key := "wave" if SORTS[_sort] == "웨이브" else "level"
				if int(one.get(key, 1)) != int(two.get(key, 1)):
					return int(one.get(key, 1)) > int(two.get(key, 1))
			"이름": # 이름을 붙이지 않은 것은 뒤에 둔다.
				if _name_of(one) != _name_of(two):
					return _name_of(two) == "" or _name_of(one) != "" and _name_of(one).naturalnocasecmp_to(_name_of(two)) < 0
		return a < b)
	return order


static func _is_favorite(record: Dictionary) -> bool:
	return bool(record.get("fav", false))


## 저장한 프로필을 늘어놓는 차례를 고르는 버튼들
func _sort_row() -> HBoxContainer:
	var row := UiKit.row(6)
	for i in SORTS.size():
		var b := _side_button(SORTS[i], func():
			_keep_name()
			_sort = i
			_fill_profiles(_picked))
		b.theme_type_variation = "PrimaryButton" if i == _sort else ""
		row.add_child(b)
	return row


func _favor_button(index: int) -> Button:
	_favor = _side_button("", func():
		_keep_name()
		if SaveData.favor_record(_picked, not _is_favorite(SaveData.records[_picked])):
			_fill_profiles(_picked)
		else:
			_favor.text = "넣지 못했습니다")
	_mark_favor(index)
	return _favor


func _mark_favor(index: int) -> void:
	var on := _is_favorite(SaveData.records[index])
	_favor.text = "즐겨찾기 빼기" if on else "즐겨찾기"
	_favor.theme_type_variation = "PrimaryButton" if on else ""


## 왼쪽 줄에 나란히 놓는 작은 버튼
func _side_button(text: String, action: Callable) -> Button:
	var b := UiKit.button(text, action, 0)
	b.custom_minimum_size.y = 44
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 24)
	b.add_theme_font_override("font", UiKit.REGULAR)
	return b


func _pick(index: int) -> void:
	_keep_name()
	_picked = index
	for old in _holder.get_children():
		old.queue_free()
	_holder.add_child(ProfilePanel.new(SaveData.records[index]))
	_name_field.text = _name_of(SaveData.records[index])
	_mark_favor(index)


func _make_name_field() -> void:
	_name_field = LineEdit.new()
	_name_field.placeholder_text = "이름 붙이기"
	_name_field.max_length = SaveData.RECORD_NAME_LENGTH
	_name_field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_field.custom_minimum_size.y = 52
	_name_field.text = _name_of(SaveData.records[mini(_picked, SaveData.records.size() - 1)])
	_name_field.text_submitted.connect(func(_text): _name_field.release_focus())
	_name_field.editing_toggled.connect(func(editing: bool):
		if not editing:
			_keep_name())


## 적은 이름이 저장한 것과 다르면 남긴다. 남기지 못했으면 원래 이름으로 되돌린다.
func _keep_name() -> void:
	if _name_field == null or _picked >= SaveData.records.size():
		return
	var record: Dictionary = SaveData.records[_picked]
	if _name_field.text.strip_edges() == _name_of(record):
		return
	SaveData.rename_record(_picked, _name_field.text)
	_name_field.text = _name_of(SaveData.records[_picked])
	_picks[_picked].text = _pick_text(SaveData.records[_picked])


## 실수로 지우지 않게 두 번 눌러야 지워지고, 다른 곳을 누르면 처음으로 돌아간다.
func _erase_button() -> Button:
	var erase := _side_button("", Callable())
	var ask := func(is_asking: bool):
		erase.set_meta("asks", is_asking)
		erase.text = "정말 지우기" if is_asking else "지우기"
		erase.theme_type_variation = "PrimaryButton" if is_asking else ""
	ask.call(false)
	erase.focus_exited.connect(ask.bind(false))
	erase.pressed.connect(func():
		var at := _order().find(_picked) # 지우면 목록에서 그 자리에 올라온 것을 펼친다.
		if not erase.get_meta("asks"):
			ask.call(true)
		elif SaveData.erase_record(_picked):
			var order := _order()
			_picked = order[clampi(at, 0, order.size() - 1)] if order else 0
			_fill_profiles(_picked)
		else:
			ask.call(false)
			erase.text = "지우지 못했습니다")
	return erase


func _exit_tree() -> void:
	_keep_name() # 이름을 적다가 바로 나가도 남긴다.


static func _name_of(record: Dictionary) -> String:
	return str(record.get("name", ""))


## 목록에 적는 두 줄. 이름을 붙였으면 날짜 대신 이름이 앞에 온다. 날짜는 오른쪽 프로필에도 있다.
static func _pick_text(record: Dictionary) -> String:
	var where := "%s   레벨 %d" % [_place(record), int(record.get("level", 1))]
	return "%s\n%s" % ([where, str(record.get("date", ""))] if _name_of(record) == "" else [_name_of(record), where])


static func _place(record: Dictionary) -> String:
	var trial := str(record.get("trial", ""))
	return ProfilePanel.place(record) if trial == "" else "%s %d" % [Trials.find(trial).get("name", "WAVE"), int(record.get("wave", 1))]


## 받을 보상이 있으면 업적 탭에 몇 개인지 적는다.
func _count_gifts() -> void:
	var gifts := Feats.gifts()
	_tabs.get_child(1).text = "업적" if gifts == 0 else "업적 (보상 %d)" % gifts


## 범용 업적, 캐릭터 업적 순으로 놓는다.
func _feats() -> Control:
	var page := _page()
	var done := Feats.LIST.filter(func(feat): return SaveData.has_feat(feat.id)).size()
	var top := UiKit.row(10, [UiKit.title("이룬 업적 %d / %d" % [done, Feats.LIST.size()], 32, UiKit.GOLD), UiKit.icon(UiKit.YAME_DICE, 1), _dice])
	top.alignment = BoxContainer.ALIGNMENT_BEGIN
	top.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_build_filters()
	page.add_child(UiKit.row(14, [top, _filter_row, _search]))
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 14)
	_group(list, "범용 업적", Feats.LIST.filter(func(feat): return Feats.people(feat).is_empty()))
	_group(list, "캐릭터 업적", Feats.LIST.filter(func(feat): return not Feats.people(feat).is_empty()))
	_nothing.hide()
	list.add_child(_nothing)
	_feat_scroll = _scroll(list, 398)
	page.add_child(_feat_scroll)
	_count_dice()
	return page


func _build_filters() -> void:
	for i in FILTERS.size():
		var b := _small_button(100)
		b.text = FILTERS[i]
		b.pressed.connect(func():
			_filter = i
			_sift())
		_filter_row.add_child(b)
	_mark_filter()
	_search.placeholder_text = "업적 찾기"
	_search.context_menu_enabled = false
	_search.custom_minimum_size = Vector2(260, 44)
	_search.text_changed.connect(func(_text): _sift())


func _mark_filter() -> void:
	for i in FILTERS.size():
		_filter_row.get_child(i).theme_type_variation = "SmallPrimaryButton" if i == _filter else "SmallButton"


## 한글은 조합 중인 글자까지 넣어 바로 찾는다.
func _notification(what: int) -> void:
	if what == NOTIFICATION_OS_IME_UPDATE and is_node_ready() and _search.has_focus():
		_sift()


## 고른 필터와 찾는 말에 맞는 업적만 보인다. 남은 업적이 없는 소제목은 숨긴다.
## 한 글자도 맞지 않으면 TABLE의 별 찾기처럼 낱자로 풀어 다시 찾는다. "거"만 적어도 "검"이 나온다.
func _sift() -> void:
	_feat_scroll.custom_minimum_size.x = _feat_scroll.size.x # 넓은 칸이 빠져도 화면이 옆으로 밀리지 않는다.
	_mark_filter()
	var composing := DisplayServer.ime_get_text() if _search.has_focus() else ""
	var typed := Array(_search.text.insert(_search.caret_column, composing).to_lower().split(" ", false))
	var kept := Feats.LIST.filter(func(feat): return _filter == 0 or SaveData.has_feat(feat.id) == (_filter == 1))
	var found := kept.filter(func(feat): return typed.all(_words(feat).contains))
	if found.is_empty():
		found = kept.filter(func(feat): return typed.all(func(word): return Hangul.split(_words(feat)).contains(Hangul.split(word))))
	for id: String in _cards:
		_cards[id].visible = found.any(func(feat): return feat.id == id)
	for head: Control in _groups:
		head.visible = _groups[head].any(func(feat): return _cards[feat.id].visible)
	_nothing.visible = found.is_empty()
	_feat_scroll.scroll_vertical = 0


## 업적을 찾을 때 견주는 글: 업적명, 인물, 보상, 조건. 아직 가린 조건으로는 찾아지지 않는다.
static func _words(feat: Dictionary) -> String:
	var words := [Feats.title(feat), Feats.reward_text(feat)]
	words.append_array(Feats.people(feat).filter(func(at): return at >= 0).map(func(at): return Crests.LIST[at].name))
	if SaveData.knows_feat(feat):
		words.append(feat.task)
	return "\n".join(words).to_lower()


## 받을 보상이 있는 업적, 이룬 업적, 아직인 업적(흐리게) 순이고, 그 안에서는 범용은 적힌 순서, 캐릭터는 TABLE의 순서다.
func _group(list: VBoxContainer, title: String, feats: Array) -> void:
	var head := UiKit.label(title, 32, UiKit.CREAM, UiKit.BOLD)
	_groups[head] = feats
	list.add_child(head)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	var places := {}
	for feat: Dictionary in feats:
		var people := Feats.people(feat)
		var turn: int = Feats.LIST.find(feat) if people.is_empty() else people.max() * 2 + people.size()
		places[feat.id] = turn + (0 if SaveData.can_claim(feat) else 1000 if SaveData.has_feat(feat.id) else 2000)
	feats.sort_custom(func(a, b): return places[a.id] < places[b.id])
	for feat: Dictionary in feats:
		var one := _feat(feat)
		one.mouse_filter = Control.MOUSE_FILTER_PASS
		one.size_flags_vertical = Control.SIZE_FILL
		_cards[feat.id] = one
		grid.add_child(one)
	list.add_child(grid)


## 업적 하나에 보상과 [ 받기 ]를 붙인다.
func _feat(feat: Dictionary) -> PanelContainer:
	var done: bool = SaveData.has_feat(feat.id)
	var wide := FEAT_WIDTH - CLAIM_WIDTH - 14
	var one := FeatToast.card(feat, done, wide)
	var line := one.get_child(0)
	line.get_child(1).add_child(UiKit.label(UiKit.wrap("보상: " + Feats.reward_text(feat), wide), 24, UiKit.EMBER if done else UiKit.MUTED))
	if not SaveData.knows_feat(feat):
		_add_hint(line.get_child(1), feat, wide)
	if done:
		_add_honor(line.get_child(1), feat)
	_add_lines(line.get_child(1), Feats.lines(feat), wide)
	var claim := UiKit.button("받기", Callable(), CLAIM_WIDTH, true)
	claim.theme_type_variation = "SmallPrimaryButton"
	claim.custom_minimum_size.y = 44
	claim.add_theme_font_size_override("font_size", 24)
	claim.add_theme_font_override("font", UiKit.REGULAR)
	claim.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	claim.disabled = not SaveData.can_claim(feat)
	if feat.id in SaveData.feat_gifts:
		claim.text = "받음"
	elif not done:
		claim.text = "미해금"
	claim.pressed.connect(func():
		if SaveData.claim_feat(feat):
			claim.text = "받음"
			claim.disabled = true
			_count_gifts()
			_count_dice())
	line.add_child(claim)
	return one


## 숨은 업적의 조건을 YAME DICE로 여는 버튼. 실수로 쓰지 않게 두 번 눌러야 열리고, 다른 곳을 누르면 처음으로 돌아간다.
func _add_hint(words: VBoxContainer, feat: Dictionary, wide: float) -> void:
	var hint := _small_button(HINT_WIDTH)
	hint.icon = UiKit.YAME_DICE
	var ask := func(is_asking: bool):
		hint.set_meta("asks", is_asking)
		hint.text = "%d개를 쓸까요?" % Feats.HINT_PRICE if is_asking else "조건 열기"
		hint.theme_type_variation = "SmallPrimaryButton" if is_asking else "SmallButton"
	ask.call(false)
	hint.focus_exited.connect(ask.bind(false))
	hint.pressed.connect(func():
		if not hint.get_meta("asks"):
			ask.call(true)
		elif SaveData.buy_hint(feat):
			var task: Label = words.get_child(1)
			task.text = UiKit.wrap(feat.task, wide)
			task.add_theme_color_override("font_color", UiKit.CREAM)
			_hints.erase(hint)
			hint.queue_free()
			_count_dice())
	_hints.append(hint)
	words.add_child(hint)
	words.move_child(hint, 2)


## 이룬 업적을 칭호처럼 머리 위에 띄우는 버튼. 하나만 띄우고, 띄운 것을 다시 누르면 내린다.
func _add_honor(words: VBoxContainer, feat: Dictionary) -> void:
	var b := _small_button(HONOR_WIDTH)
	b.pressed.connect(func():
		SaveData.honor = "" if SaveData.honor == feat.id else feat.id
		SaveData.save_file()
		_mark_honors())
	_honors[feat.id] = b
	words.add_child(b)
	_mark_honor(feat.id)


func _mark_honors() -> void:
	for id: String in _honors:
		_mark_honor(id)


func _mark_honor(id: String) -> void:
	var is_on := SaveData.honor == id
	_honors[id].text = "띄우는 중" if is_on else "머리 위에 띄우기"
	_honors[id].theme_type_variation = "SmallPrimaryButton" if is_on else "SmallButton"


## 가진 YAME DICE를 고쳐 적고, 모자라면 조건을 여는 버튼을 잠근다.
func _count_dice() -> void:
	_dice.text = "%d개" % SaveData.yame_dice
	for hint in _hints:
		hint.disabled = SaveData.yame_dice < Feats.HINT_PRICE


## 업적 안에 넣는 작은 버튼
func _small_button(width: int) -> Button:
	var b := UiKit.button("", Callable(), width)
	b.theme_type_variation = "SmallButton"
	b.custom_minimum_size.y = 44
	b.add_theme_font_size_override("font_size", 24)
	b.add_theme_font_override("font", UiKit.REGULAR)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return b


## 딸린 대사를 접었다 펴는 화살표 버튼. 조건을 가린 업적도 대사는 볼 수 있다. 대사가 없으면 아무것도 붙이지 않는다.
func _add_lines(words: VBoxContainer, lines: Array, wide: float) -> void:
	if lines.is_empty():
		return
	var said := SaidText.new()
	said.say(lines, wide)
	said.hide()
	var fold := _small_button(LINES_WIDTH)
	fold.text = "대사 ▼"
	fold.pressed.connect(func():
		said.visible = not said.visible
		fold.text = "대사 ▲" if said.visible else "대사 ▼")
	words.add_child(fold)
	words.add_child(said)

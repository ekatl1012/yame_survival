class_name RecordPages
extends VBoxContainer
## 전적 보기: 저장한 프로필과 업적을 두 탭으로 나눠 본다.

const PAGE := Vector2(1118, 456)
const FEAT_WIDTH := 408.0
const CLAIM_WIDTH := 80
const LINES_WIDTH := 100
const HINT_WIDTH := 204

static var _open := 0 ## 마지막으로 펼친 탭

var _tabs := UiKit.row(8)
var _pages: Array[Control] = []
var _dice := UiKit.title("", 32, UiKit.GOLD) ## 가진 YAME DICE의 수
var _hints: Array[Button] = [] ## 숨은 업적의 조건을 여는 버튼들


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
	var page := _page()
	if SaveData.best_wave > 0:
		page.add_child(UiKit.title("최고 웨이브 %d" % SaveData.best_wave, 32, UiKit.GOLD))
	if SaveData.records.is_empty():
		page.add_child(UiKit.title("아직 저장한 프로필이 없습니다", 24, UiKit.CREAM))
		page.add_child(UiKit.title("쓰러진 뒤 캐릭터 프로필에서 저장하면 여기에 모입니다", 24, UiKit.MUTED))
		return page
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 14)
	var scroll := _scroll(list, 400)
	scroll.custom_minimum_size.x = 330
	var holder := VBoxContainer.new()
	holder.custom_minimum_size = Vector2(768, 408)
	page.add_child(UiKit.row(20, [scroll, holder]))
	var show_record := func(index: int):
		for old in holder.get_children():
			old.queue_free()
		holder.add_child(ProfilePanel.new(SaveData.records[index]))
	var group := ButtonGroup.new()
	for i in SaveData.records.size():
		var r: Dictionary = SaveData.records[i]
		var b := UiKit.button("%s   레벨 %d\n%s" % [_place(r), int(r.get("level", 1)), str(r.get("date", ""))], show_record.bind(i))
		b.add_theme_font_override("font", UiKit.REGULAR)
		b.add_theme_font_size_override("font_size", 24)
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = i == 0
		list.add_child(b)
	show_record.call(0)
	return page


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
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	page.add_child(top)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 14)
	_group(list, "범용 업적", Feats.LIST.filter(func(feat): return Feats.people(feat).is_empty()))
	_group(list, "캐릭터 업적", Feats.LIST.filter(func(feat): return not Feats.people(feat).is_empty()))
	page.add_child(_scroll(list, 408))
	_count_dice()
	return page


## 받을 보상이 있는 업적, 이룬 업적, 아직인 업적(흐리게) 순이고, 그 안에서는 범용은 적힌 순서, 캐릭터는 TABLE의 순서다.
func _group(list: VBoxContainer, title: String, feats: Array) -> void:
	list.add_child(UiKit.label(title, 32, UiKit.CREAM, UiKit.BOLD))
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
	var said := UiKit.label("\n".join(lines.map(func(line): return UiKit.wrap(line, wide))), 24, UiKit.CREAM)
	said.hide()
	var fold := _small_button(LINES_WIDTH)
	fold.text = "대사 ▼"
	fold.pressed.connect(func():
		said.visible = not said.visible
		fold.text = "대사 ▲" if said.visible else "대사 ▼")
	words.add_child(fold)
	words.add_child(said)

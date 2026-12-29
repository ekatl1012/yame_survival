class_name ProfilePanel
extends CenterContainer
## 캐릭터 최종 프로필 한 장. 사망 화면과 전적 화면에서 함께 쓴다.
## 왼쪽에는 캐릭터와 기록, 오른쪽에는 스탯과 적용받은 아이템, 효과가 나온다.

const PAPER := preload("res://assets/ui/paper_card.png")
const NOTE_WIDTH := 396.0 ## 오른쪽 글의 폭. 스크롤 막대 자리를 뺀 값
const RAISED := Color("4f6b1e") ## 투자한 값보다 오른 만큼의 색


func _init(record: Dictionary) -> void:
	var paper := UiKit.paper(PAPER, Vector2(42, 34))
	add_child(paper)
	var row := UiKit.row(24)
	paper.add_child(row)
	row.add_child(_summary(record))
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(right)
	right.add_child(_stats(record))
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(scroll)
	var notes := VBoxContainer.new()
	notes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notes.add_theme_constant_override("separation", 6)
	scroll.add_child(notes)
	_add_last_hit(notes, record)
	_add_dealt(notes, record)
	_add_effects(notes, record)
	_add_gear(notes, record)
	_add_stars(notes, record)


# --- 왼쪽 ---

func _summary(record: Dictionary) -> VBoxContainer:
	var left := VBoxContainer.new()
	left.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_theme_constant_override("separation", 4)
	var frame := PanelContainer.new()
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	frame.add_theme_stylebox_override("panel", UiKit.box(UiKit.COAL, UiKit.INK, false, Vector2(48, 10)))
	frame.clip_contents = true
	var view := HeroView.new(record.get("look", {}), 3, 18)
	view.custom_minimum_size.y += 24 # 무기에 매단 검수가 발밑으로 늘어진다.
	view.enclose(Vector2(46, 8))
	view.hero.set_equipment(_equipment(record), record.get("hidden", []))
	frame.add_child(view)
	left.add_child(frame)
	left.add_child(_middle("%s  Lv.%d" % [place(record), int(record.get("level", 1))], 32, UiKit.INK, UiKit.BOLD))
	var trial := Trials.find(str(record.get("trial", "")))
	if not trial.is_empty():
		left.add_child(_middle(Trials.title(trial, int(record.get("tier", 1))), 24, UiKit.INK, UiKit.BOLD))
	if str(record.get("play", "")) in ["fork", "camp"]:
		left.add_child(_middle(Modes.NAMES[record.play], 24, UiKit.INK, UiKit.BOLD))
	left.add_child(_middle("처치 %d   생존 %s" % [int(record.get("kills", 0)), UiKit.clock(int(record.get("time", 0)))], 24, UiKit.INK))
	left.add_child(_middle(str(record.get("date", "")), 24, UiKit.FADED))
	return left


## 어디까지 갔는지
static func place(record: Dictionary) -> String:
	var wave := int(record.get("wave", 1))
	if str(record.get("play", "")) == "dawn":
		return "%s %s" % [Modes.NAMES.dawn, UiKit.clock(int(record.get("clock", 0)))]
	if str(record.get("play", "")) == "rush":
		return "%d번째 보스" % (Rush.index(wave) + 1)
	return "WAVE %d" % wave


func _middle(text: String, size: int, color: Color, font: Font = UiKit.REGULAR) -> Label:
	var l := UiKit.label(text, size, color, font)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


# --- 오른쪽 ---

## 별, 아이템 강화, 효과까지 모두 더한 스탯과, 그중 투자하지 않고 오른 값
func _stats(record: Dictionary) -> HBoxContainer:
	var base: Dictionary = record.get("stats", {})
	var totals: Dictionary = record.get("totals", base)
	var invested: Dictionary = record.get("invested", totals)
	var list := UiKit.row(0)
	for stat in PlayerStats.ORDER:
		var total := int(totals.get(stat, 0))
		var gain := total - int(invested.get(stat, total))
		var cell := VBoxContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_theme_constant_override("separation", -2)
		cell.add_child(_middle(PlayerStats.NAMES[stat], 24, UiKit.FADED))
		cell.add_child(_middle(str(total), 32, UiKit.INK, UiKit.BOLD))
		cell.add_child(_middle("%+d" % gain if gain != 0 else "", 24, RAISED if gain > 0 else UiKit.HP))
		list.add_child(cell)
	return list


## 마지막에 맞은 공격. 적어 두지 않던 때의 전적이면 넣지 않는다.
func _add_last_hit(notes: VBoxContainer, record: Dictionary) -> void:
	var last: Variant = record.get("last_hit")
	if not last is Dictionary or last.is_empty():
		return
	notes.add_child(_heading("마지막에 맞은 공격"))
	notes.add_child(_note("%s, 피해 %s" % [str(last.get("foe", "")), Tally.short(float(last.get("amount", 0.0)))], UiKit.INK))
	if str(last.get("skill", "")) != "":
		notes.add_child(_note("쓰던 기술: %s" % str(last.skill)))


## 스킬마다 준 피해를 많은 것부터
func _add_dealt(notes: VBoxContainer, record: Dictionary) -> void:
	var dealt: Variant = record.get("dealt")
	if not dealt is Dictionary or dealt.is_empty():
		return
	notes.add_child(_heading("스킬별 준 피해"))
	for one: Array in Tally.ranked(dealt).slice(0, Tally.SHOWN):
		var name := UiKit.label(UiKit.wrap(one[0], NOTE_WIDTH - 190.0), 24, UiKit.INK)
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var share := UiKit.label("%d%%" % roundi(one[2] * 100.0), 24, UiKit.FADED)
		share.custom_minimum_size.x = 60
		share.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var line := UiKit.row(8, [name, UiKit.label(Tally.short(one[1]), 24, UiKit.INK), share])
		line.custom_minimum_size.x = NOTE_WIDTH
		notes.add_child(line)


func _add_gear(notes: VBoxContainer, record: Dictionary) -> void:
	notes.add_child(_heading("장착한 아이템"))
	var worn := _equipment(record)
	var texts: Dictionary = record.get("gear_texts", {})
	if worn.is_empty():
		notes.add_child(_note("없음"))
	for slot in worn:
		var item := _known(worn[slot].id)
		if item.is_empty():
			continue
		item.grade = worn[slot].grade
		item.enhances = worn[slot].get("enhances", 0)
		var cell := PanelContainer.new()
		cell.add_theme_stylebox_override("panel", UiKit.box(Items.fill(item), UiKit.INK, false, Vector2(6, 6), 2))
		cell.add_child(UiKit.icon(Items.icon(item), 2, Items.tint(item)))
		var title := UiKit.label(UiKit.wrap(Items.title(item), NOTE_WIDTH - 60.0), 24, UiKit.INK)
		title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var line := UiKit.row(10, [cell, title])
		line.alignment = BoxContainer.ALIGNMENT_BEGIN
		notes.add_child(line)
		notes.add_child(_note(SaveData.key_text(str(texts.get(slot, item.get("text", ""))))))


func _add_effects(notes: VBoxContainer, record: Dictionary) -> void:
	notes.add_child(_heading("적용된 효과"))
	var before := notes.get_child_count()
	for line in record.get("effects", []):
		notes.add_child(_note(str(line), UiKit.INK))
	var cards: Dictionary = record.get("cards", {})
	for id in cards:
		var card := Cards.shown(id, Waves.has_fire(str(record.get("play", ""))))
		notes.add_child(_note("카드 %s x%d: %s" % [card.get("name", id), int(cards[id]), str(card.get("text", "")).replace("\n", " ")], UiKit.INK))
	if notes.get_child_count() == before:
		notes.add_child(_note("없음"))


func _add_stars(notes: VBoxContainer, record: Dictionary) -> void:
	var stars: Array = record.get("stars", [])
	if stars.is_empty():
		return
	notes.add_child(_heading("연 별 %d개" % stars.size()))
	for tech: Dictionary in Techs.LIST:
		for star: Dictionary in tech.stars:
			if star.id in stars:
				notes.add_child(UiKit.label(UiKit.wrap(SaveData.key_text(star.name), NOTE_WIDTH), 24, UiKit.INK))
				notes.add_child(_note(SaveData.key_text(Techs.describe(star))))


func _heading(text: String) -> Label:
	return UiKit.label(text, 32, UiKit.INK, UiKit.BOLD)


func _note(text: String, color := UiKit.FADED) -> Label:
	return UiKit.label(UiKit.wrap(text, NOTE_WIDTH), 24, color)


func _known(id: String) -> Dictionary:
	for item: Dictionary in Items.every() + [Items.MATCHBOX]:
		if item.id == id:
			return item.duplicate(true)
	return {}


## 파일에서 읽은 등급은 실수라서 정수로 되돌리고, 알 수 없는 것은 뺀다.
func _equipment(record: Dictionary) -> Dictionary:
	var result := {}
	var saved: Dictionary = record.get("equipment", {})
	for slot in Items.SLOTS:
		if saved.get(slot) is Dictionary:
			result[slot] = {"id": str(saved[slot].get("id", "")), "grade": clampi(int(saved[slot].get("grade", 0)), 0, Items.GRADES.size() - 1)}
	return result

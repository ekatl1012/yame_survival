class_name ProfilePanel
extends CenterContainer
## 저장하는 캐릭터 프로필 한 장. 사망 화면과 전적 화면에서 함께 쓴다.

const PAPER := preload("res://assets/ui/paper_card.png")


func _init(record: Dictionary) -> void:
	var paper := UiKit.paper(PAPER, Vector2(48, 36))
	add_child(paper)
	var row := UiKit.row(36)
	paper.add_child(row)
	var frame := PanelContainer.new()
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.add_theme_stylebox_override("panel", UiKit.box(UiKit.COAL, UiKit.INK, false, Vector2(36, 16)))
	var view := HeroView.new(record.get("look", {}), 3, 18)
	view.hero.set_equipment(_equipment(record), record.get("hidden", []))
	frame.add_child(view)
	row.add_child(frame)

	var right := VBoxContainer.new()
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_theme_constant_override("separation", 10)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(right)
	right.add_child(UiKit.label("WAVE %d   Lv.%d" % [int(record.get("wave", 1)), int(record.get("level", 1))], 48, UiKit.INK, UiKit.BOLD))
	right.add_child(UiKit.label("처치 %d마리     생존 %s" % [int(record.get("kills", 0)), UiKit.clock(int(record.get("time", 0)))], 24, UiKit.INK))
	right.add_child(UiKit.label(str(record.get("date", "")), 20, UiKit.FADED))
	var stats: Dictionary = record.get("stats", {})
	var list := UiKit.row(26)
	list.alignment = BoxContainer.ALIGNMENT_BEGIN
	for stat in PlayerStats.ORDER:
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		cell.add_child(UiKit.label(PlayerStats.NAMES[stat], 20, UiKit.FADED))
		cell.add_child(UiKit.label(str(int(stats.get(stat, 0))), 32, UiKit.INK, UiKit.BOLD))
		list.add_child(cell)
	right.add_child(list)
	var names: Array[String] = []
	var cards: Dictionary = record.get("cards", {})
	for id in cards:
		names.append("%s x%d" % [Cards.find(id).get("name", id), int(cards[id])])
	var text := UiKit.label(",  ".join(names) if names else "고른 카드 없음", 20, UiKit.FADED)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(text)


## 파일에서 읽은 등급은 실수라서 정수로 되돌리고, 알 수 없는 것은 뺀다.
func _equipment(record: Dictionary) -> Dictionary:
	var result := {}
	var saved: Dictionary = record.get("equipment", {})
	for slot in Items.SLOTS:
		if saved.get(slot) is Dictionary:
			result[slot] = {"id": str(saved[slot].get("id", "")), "grade": clampi(int(saved[slot].get("grade", 0)), 0, Items.GRADES.size() - 1)}
	return result

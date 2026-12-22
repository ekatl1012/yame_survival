class_name ProfilePanel
extends PanelContainer
## 캐릭터 프로필 한 장. 사망 화면과 전적 화면에서 함께 쓴다.


func _init(record: Dictionary) -> void:
	var row := UiKit.row(40)
	add_child(row)
	var portrait := Control.new()
	portrait.custom_minimum_size = Vector2(196, 240)
	portrait.add_child(HeroView.new(record.get("look", {}), 8))
	var level := DieFace.new(64, -9)
	level.text = str(int(record.get("level", 1)))
	level.position = Vector2(138, 172)
	portrait.add_child(level)
	row.add_child(portrait)

	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	right.custom_minimum_size.x = 400
	row.add_child(right)
	right.add_child(UiKit.label("WAVE %d" % int(record.get("wave", 1)), 40, UiKit.GOLD, UiKit.BLACK))
	right.add_child(UiKit.label("처치 %d마리     생존 %s" % [int(record.get("kills", 0)), UiKit.clock(int(record.get("time", 0)))], 20, UiKit.CREAM, UiKit.BOLD))
	right.add_child(UiKit.label(str(record.get("date", "")), 18, UiKit.MUTED))
	right.add_child(HSeparator.new())
	var stats: Dictionary = record.get("stats", {})
	var list := UiKit.row(26)
	list.alignment = BoxContainer.ALIGNMENT_BEGIN
	for stat in PlayerStats.ORDER:
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		cell.add_child(UiKit.label(PlayerStats.NAMES[stat], 18, UiKit.MUTED))
		cell.add_child(UiKit.label(str(int(stats.get(stat, 0))), 28, UiKit.CREAM, UiKit.BLACK))
		list.add_child(cell)
	right.add_child(list)
	right.add_child(HSeparator.new())
	var names: Array[String] = []
	var cards: Dictionary = record.get("cards", {})
	for id in cards:
		names.append("%s x%d" % [Cards.find(id).get("name", id), int(cards[id])])
	var text := UiKit.label(",  ".join(names) if names else "고른 카드 없음", 18, UiKit.MUTED)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(text)

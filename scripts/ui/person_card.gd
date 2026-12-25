class_name PersonCard
extends Button
## 인물 하나가 서 있는 카드. 위에 이름, 아래에 한 줄. id가 비어 있으면 아직 고르지 않은 사람의 카드다.

var id: String


func _init(new_id: String, title: String, note: String, color: Color) -> void:
	id = new_id
	custom_minimum_size = SkillCard.SIZE
	size = SkillCard.SIZE
	focus_mode = Control.FOCUS_NONE
	for state in ["normal", "hover", "pressed", "disabled"]:
		add_theme_stylebox_override(state, UiKit.box(UiKit.NIGHT, color, false, Vector2.ZERO))
	var wide := SkillCard.SIZE.x
	var band := ColorRect.new()
	band.color = color
	_put(band, Rect2(9, 12, wide - 18, SkillCard.BAND - 6))
	var name_label := UiKit.label(title, 24, UiKit.NIGHT)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.clip_text = true
	_put(name_label, Rect2(12, 12, wide - 24, SkillCard.BAND - 6))
	var middle := Rect2(9, 48, wide - 18, 218)
	if id.is_empty():
		_put(UiKit.title("...", 64, color), middle)
	else:
		var figure := UiKit.icon(RolePlay.stand(id), 3)
		figure.size_flags_vertical = Control.SIZE_SHRINK_END
		_put(figure, middle)
	var note_label := UiKit.label(note, 24, UiKit.CREAM)
	note_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_put(note_label, Rect2(12, 267, wide - 24, 30))


func _put(c: Control, rect: Rect2) -> void:
	c.position = rect.position
	c.custom_minimum_size = rect.size
	c.size = rect.size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)

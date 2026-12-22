class_name ItemLabel
extends HBoxContainer
## 아이템 아이콘과 이름, 그 옆에 작게 (등급). 등급 글자는 등급 색을 따른다.

const TEXTURE := preload("res://assets/sprites/item.png")


func _init(item: Dictionary) -> void:
	var grade: Dictionary = Items.GRADES[item.grade]
	add_theme_constant_override("separation", 10)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(UiKit.icon(TEXTURE, 3, grade.color))
	add_child(UiKit.label(item.name, 20, UiKit.CREAM, UiKit.BOLD))
	add_child(UiKit.label("(%s)" % grade.name, 20, grade.color))


## 등급 색 배경. 등급 글자가 묻히지 않게 어둡게 섞는다.
static func background(item: Dictionary, line := UiKit.NIGHT) -> StyleBoxTexture:
	return UiKit.box(UiKit.NIGHT.lerp(Items.color(item), 0.3), line, true, Vector2(14, 8))

class_name StruckName
extends Control
## 붙은 글자에서 별 이름 "큰형님" 위에 긋는 취소선. 글자 크기와 자리가 바뀌어도 따라간다.

const NAME := "큰형님"
const THICK := {48: 4.0, 32: 3.0, 24: 2.0} ## 글자 크기 -> 선의 굵기


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var label: Label = get_parent()
	var from := label.text.find(NAME)
	if from < 0:
		return
	var first := label.get_character_bounds(from)
	var last := label.get_character_bounds(from + NAME.length() - 1)
	var thick: float = THICK.get(label.get_theme_font_size("font_size"), 1.0 if first.size.y < 24.0 else 2.0)
	draw_rect(Rect2(first.position.x - thick, roundf(first.get_center().y - thick / 2.0), last.end.x - first.position.x + thick * 2.0, thick), label.get_theme_color("font_color"))

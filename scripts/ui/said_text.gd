class_name SaidText
extends VBoxContainer
## 스킨의 이름과 대사처럼 줄마다 글씨가 다를 수 있는 글. *이렇게* 별표로 감싼 줄은 별표를 빼고 기울여 쓴다.

const LINE_GAP := 3


func _init() -> void:
	add_theme_constant_override("separation", LINE_GAP)


func say(lines: Array, width: float) -> void:
	for old in get_children():
		remove_child(old)
		old.queue_free()
	for line: String in lines:
		var is_slanted := line.length() > 2 and line.begins_with("*") and line.ends_with("*")
		var font := UiKit.ITALIC if is_slanted else UiKit.REGULAR
		add_child(UiKit.label(UiKit.wrap(line.trim_prefix("*").trim_suffix("*") if is_slanted else line, width, 24, font), 24, UiKit.CREAM, font))

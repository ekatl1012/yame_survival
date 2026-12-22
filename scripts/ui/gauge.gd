class_name Gauge
extends Control
## 기울어진 막대. show_loss가 true면 줄어들 때 방금 잃은 만큼이 잠깐 밝게 남는다.

var ratio := 0.0
var marks: Array[float] = [] ## 노란 선을 그을 위치(0~1)
var _trail := 0.0
var _show_loss := false
var _fill: StyleBoxFlat
var _back := UiKit.box(Color(UiKit.ASH, 0.9), 5, UiKit.SLANT)
var _lost := UiKit.box(Color("f7c2a0"), 5, UiKit.SLANT)


func _init(bar_size: Vector2, color: Color, show_loss := false) -> void:
	_show_loss = show_loss
	custom_minimum_size = bar_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_fill = UiKit.box(color, 5, UiKit.SLANT)


func set_value(value: float, max_value: float) -> void:
	ratio = clampf(value / maxf(max_value, 0.001), 0.0, 1.0)
	_trail = maxf(_trail, ratio)


func _process(delta: float) -> void:
	_trail = move_toward(_trail, ratio, delta * 0.6) if _show_loss else ratio
	queue_redraw()


func _draw() -> void:
	var full := custom_minimum_size
	draw_style_box(_back, Rect2(Vector2(-3, -3), full + Vector2(6, 6)))
	for part: Array in [[_lost, _trail], [_fill, ratio]]:
		var width: float = full.x * part[1]
		if width >= 2.0:
			draw_style_box(part[0], Rect2(0, 0, width, full.y))
	for mark in marks:
		var lean := full.y * UiKit.SLANT / 2.0
		var x := full.x * mark
		draw_line(Vector2(x + lean, -3), Vector2(x - lean, full.y + 3), UiKit.NIGHT, 7.0, true)
		draw_line(Vector2(x + lean, -3), Vector2(x - lean, full.y + 3), UiKit.GOLD, 3.0, true)

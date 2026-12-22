class_name Gauge
extends Control
## 도트 막대. show_loss가 true면 줄어들 때 방금 잃은 만큼이 잠깐 밝게 남는다.

const PX := float(UiKit.PX)
const LOST := Color("f7c2a0")

var ratio := 0.0
var marks: Array[float] = [] ## 노란 선을 그을 위치(0~1)
var _trail := 0.0
var _show_loss := false
var _color: Color


func _init(bar_size: Vector2, color: Color, show_loss := false) -> void:
	_show_loss = show_loss
	_color = color
	custom_minimum_size = bar_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


func set_value(value: float, max_value: float) -> void:
	ratio = clampf(value / maxf(max_value, 0.001), 0.0, 1.0)
	_trail = maxf(_trail, ratio)


func _process(delta: float) -> void:
	_trail = move_toward(_trail, ratio, delta * 0.6) if _show_loss else ratio
	queue_redraw()


func _draw() -> void:
	var full := custom_minimum_size
	# 모서리를 한 칸 깎은 테두리
	draw_rect(Rect2(-PX, 0, full.x + PX * 2, full.y), UiKit.NIGHT)
	draw_rect(Rect2(0, -PX, full.x, full.y + PX * 2), UiKit.NIGHT)
	draw_rect(Rect2(Vector2.ZERO, full), UiKit.ASH)
	_draw_fill(_trail, LOST)
	_draw_fill(ratio, _color)
	for mark in marks:
		var x := snappedf(full.x * mark, PX)
		draw_rect(Rect2(x - PX, 0, PX * 3, full.y), UiKit.NIGHT)
		draw_rect(Rect2(x, -PX, PX, full.y + PX * 2), UiKit.GOLD)


func _draw_fill(amount: float, color: Color) -> void:
	var width := snappedf(custom_minimum_size.x * amount, PX)
	if amount > 0.0:
		width = maxf(width, PX)
	var height := custom_minimum_size.y
	draw_rect(Rect2(0, 0, width, height), color)
	draw_rect(Rect2(0, 0, width, PX), color.lightened(0.35))
	draw_rect(Rect2(0, height - PX, width, PX), color.darkened(0.3))

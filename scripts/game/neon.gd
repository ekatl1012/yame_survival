class_name Neon
extends Node2D
## 나히아 테마의 밤거리: 전봇대와 늘어진 전선, 자판기, 깨진 네온 간판, 가는 비. 모두 장식이라 길을 막지 않는다.
## 끝없는 거리에서는 BLOCK 크기마다 같은 자리에 되풀이되고, 보스전에서는 무대 위쪽에 상가가 늘어선다.

enum Prop { POLE, VENDING, SIGN_PINK, SIGN_BLUE, BIKE, FENCE, LANTERN, TRASH }

const BLOCK := 384.0
const PROPS := preload("res://assets/sprites/tokyo_props.png")
const CELL := Vector2(96, 96)
const WALL := preload("res://assets/sprites/tokyo_wall.png")
## 한 구역에 놓인 것들. [그림 번호, 발의 위치]. 줄마다 위에서 아래로 적는다.
const LAYOUT := [[Prop.POLE, Vector2(44, 76)], [Prop.VENDING, Vector2(92, 84)], [Prop.SIGN_BLUE, Vector2(318, 96)], [Prop.BIKE, Vector2(256, 132)],
	[Prop.LANTERN, Vector2(182, 206)], [Prop.POLE, Vector2(236, 268)], [Prop.SIGN_PINK, Vector2(66, 292)], [Prop.TRASH, Vector2(112, 300)], [Prop.FENCE, Vector2(330, 330)]]
const POLES: Array[Vector2] = [Vector2(44, 76), Vector2(236, 268), Vector2(428, 76)] ## 전선으로 이어지는 전봇대. 마지막은 옆 구역의 것
const WIRE_HEIGHT := 78.0
const WIRE_SAG := 22.0
const WIRE := Color("0b0a14")
const VIEW := Vector2(330, 260)
const DROPS := 46
const RAIN_AREA := Vector2(480, 320)
const RAIN := Color("8fb4dc", 0.4)
const EDGE: Array[Array] = [[Prop.VENDING, 0.06], [Prop.SIGN_PINK, 0.26], [Prop.BIKE, 0.72], [Prop.SIGN_BLUE, 0.92]]

var _area := Rect2()
var _time := 0.0
var _center := Vector2.ZERO


func _init() -> void:
	z_index = -4
	visible = false


func show_street(on: bool, area: Rect2) -> void:
	visible = on
	_area = area


func follow(center: Vector2, delta: float) -> void:
	if not visible:
		return
	_center = center
	_time += delta
	queue_redraw()


func _draw() -> void:
	if _area.has_area():
		_draw_shops()
	else:
		var first := (_center / BLOCK).floor()
		for y in range(-1, 2):
			for x in range(-1, 2):
				for prop: Array in LAYOUT:
					_draw_prop(prop[0], (first + Vector2(x, y)) * BLOCK + prop[1])
		for y in range(-1, 2):
			for x in range(-2, 2):
				_draw_wires((first + Vector2(x, y)) * BLOCK)
	_draw_rain()


## at은 발의 위치. 네온은 가끔 깜박인다.
func _draw_prop(kind: Prop, at: Vector2) -> void:
	if absf(at.x - _center.x) > VIEW.x or absf(at.y - _center.y) > VIEW.y:
		return
	var is_dim := kind in [Prop.SIGN_PINK, Prop.SIGN_BLUE] and fmod(_time + at.x * 0.37, 5.0) < 0.5 and fmod(_time, 0.14) < 0.07
	draw_texture_rect_region(PROPS, Rect2((at - Vector2(CELL.x / 2.0, CELL.y - 4.0)).round(), CELL), Rect2(Vector2(kind * CELL.x, 0), CELL), Color(0.55, 0.55, 0.65) if is_dim else Color.WHITE)


func _draw_wires(corner: Vector2) -> void:
	for i in POLES.size() - 1:
		for side: float in [-9.0, 9.0]:
			var from := corner + POLES[i] + Vector2(side, -WIRE_HEIGHT)
			var to := corner + POLES[i + 1] + Vector2(side, -WIRE_HEIGHT)
			var line := PackedVector2Array()
			for k in 17:
				var t := k / 16.0
				line.append((from.lerp(to, t) + Vector2(0, 4.0 * t * (1.0 - t) * (WIRE_SAG + side * 0.6))).round())
			draw_polyline(line, WIRE, 1.0)


func _draw_rain() -> void:
	for i in DROPS:
		var spot := Vector2(i * 97.3, i * 53.9) + Vector2(-26.0, 210.0 + i % 5 * 22.0) * _time
		var at := (_center - RAIN_AREA / 2.0 + (spot - _center).posmodv(RAIN_AREA)).round()
		draw_line(at, at + Vector2(-1, 6 + i % 3 * 2), RAIN, 1.0)


func _draw_shops() -> void:
	var size := WALL.get_size()
	var width := _area.size.x + 192.0
	draw_texture_rect_region(WALL, Rect2(_area.position - Vector2(96, size.y), Vector2(width, size.y)), Rect2(Vector2.ZERO, Vector2(width, size.y)))
	for prop: Array in EDGE:
		_draw_prop(prop[0], _area.position + Vector2(_area.size.x * prop[1], 10))

class_name Shore
extends Node2D
## 테라기담 1 테마의 바닷가: 부서진 배, 녹슨 닻, 파란 산호, 옅은 안개. 모두 장식이라 길을 막지 않는다.
## 테마가 시작될 때 네 방향 가운데 하나를 골라, 그쪽으로 계속 가면 바다가 나온다. 물가까지만 들어갈 수 있다.
## 보스전에서는 무대의 그쪽이 바다에 닿아 있다.

const BLOCK := 384.0
const PROPS := preload("res://assets/sprites/shore_props.png") ## 뱃머리, 배의 늑골, 닻, 큰 산호, 작은 산호, 바위
const CELL := Vector2(96, 80)
const SEA := preload("res://assets/sprites/sea.png")
## 바다 쪽 -> 해안선 그림. 앞쪽 SAND만큼은 젖은 모래이고, 바깥으로 갈수록 SEA와 이어진다.
const SHORELINES := {
	Vector2.UP: preload("res://assets/sprites/shoreline_n.png"), Vector2.RIGHT: preload("res://assets/sprites/shoreline_e.png"),
	Vector2.DOWN: preload("res://assets/sprites/shoreline_s.png"), Vector2.LEFT: preload("res://assets/sprites/shoreline_w.png"),
}
const SAND := 40.0
const VIEW := 300.0 ## 화면 가운데에서 화면 밖까지
const LENGTH := BLOCK * 3.0 ## 한 번에 그리는 물가의 길이
const STRIP := 120.0 ## 해안선 그림의 깊이
const WADE := 12.0 ## 물에 들어갈 수 있는 깊이
const NEAREST := 420.0 ## 시작한 곳에서 물가까지의 가장 짧은 거리. 한 구역 안에서 더 멀어질 수 있다.
const FOG := preload("res://assets/sprites/city_fog.png")
## 한 구역에 놓인 것들. [그림 번호, 발의 위치]
const LAYOUT := [[0, Vector2(80, 90)], [5, Vector2(150, 104)], [3, Vector2(300, 70)], [4, Vector2(338, 86)], [1, Vector2(290, 250)], [2, Vector2(70, 270)], [4, Vector2(170, 330)], [5, Vector2(350, 350)]]
## 물가를 따라 놓인 것들. [그림 번호, 물가를 따라간 거리, 물 쪽으로 들어간 거리]
const EDGE := [[4, 16.0, -4.0], [0, 72.0, 4.0], [5, 134.0, 8.0], [3, 214.0, -2.0], [2, 274.0, 6.0], [4, 338.0, 10.0]]
const FOAM := Color("a9b8bd")

var _area := Rect2()
var _time := 0.0
var _center := Vector2.ZERO
var _side := Vector2.UP ## 바다가 있는 쪽
var _line := 0.0 ## _side 쪽으로 잰, 물가의 위치


func _init() -> void:
	z_index = -9 # 명흔과 공격 예고보다 아래
	visible = false
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED


## center는 플레이어가 선 곳. 테마가 새로 시작될 때 바다의 방향과 거리를 정한다.
func show_shore(on: bool, area: Rect2, center: Vector2) -> void:
	if on and not visible:
		_side = SHORELINES.keys().pick_random()
		_line = _snap_line(_side.dot(center) + NEAREST)
	visible = on
	_area = area


## 해안선 그림과 바다가 이음매 없이 이어지는 자리로 민다.
func _snap_line(at_least: float) -> float:
	var is_outward := _side.x + _side.y > 0.0
	var phase := SAND if is_outward else SAND - STRIP
	return ceilf((at_least - phase) / BLOCK) * BLOCK + phase


## 바다에 들어가지 않게 물가로 되돌린 자리
func to_land(at: Vector2) -> Vector2:
	if not visible or _area.has_area():
		return at
	return at - _side * maxf(_side.dot(at) - _line - WADE, 0.0)


func follow(center: Vector2, delta: float) -> void:
	if not visible:
		return
	_center = center
	_time += delta
	queue_redraw()


func _draw() -> void:
	if _area.has_area():
		var edge := _area.end if _side.x + _side.y > 0.0 else _area.position
		_draw_sea(_side.dot(edge))
	else:
		var first := (_center / BLOCK).floor()
		for y in range(-1, 2):
			for x in range(-1, 2):
				for prop: Array in LAYOUT:
					var at: Vector2 = (first + Vector2(x, y)) * BLOCK + prop[1]
					if _side.dot(at) < _line - SAND * 2.0:
						_draw_prop(prop[0], at)
		if _side.dot(_center) > _line - VIEW:
			_draw_sea(_line)
	_draw_fog()


func _draw_prop(kind: int, at: Vector2) -> void:
	if absf(at.x - _center.x) > 300.0 or absf(at.y - _center.y) > 230.0:
		return
	draw_texture_rect_region(PROPS, Rect2(at - Vector2(CELL.x / 2.0, CELL.y - 4.0), CELL), Rect2(Vector2(kind * CELL.x, 0), CELL))


## line부터 바깥쪽은 물결이 드나드는 바다. 보이는 만큼만 그린다.
func _draw_sea(line: float) -> void:
	var along := _side.abs().orthogonal().abs()
	var from := floorf((along.dot(_center) - VIEW) / BLOCK) * BLOCK
	var inner := _side * (line - SAND) + along * from
	var strip := Rect2(inner, Vector2.ZERO).expand(inner + _side * STRIP + along * LENGTH)
	var deep := Rect2(inner + _side * STRIP, Vector2.ZERO).expand(inner + _side * (STRIP + VIEW * 2.0) + along * LENGTH)
	# 바다의 물결이 해안선 그림의 물결과 맞물리게 한다.
	draw_texture_rect_region(SEA, deep, Rect2(deep.position - strip.position, deep.size))
	draw_texture_rect_region(SHORELINES[_side], strip, Rect2(Vector2.ZERO, strip.size))
	for i in 2: # 밀려왔다 물러가는 거품
		var reach := 12.0 + i * 11.0 + sin(_time * 0.9 + i * 1.6) * 4.0
		for step in range(0, int(LENGTH), 3):
			var depth := roundf(line + reach + sin((from + step) * 0.05 + _time * 0.6 + i) * 2.5)
			draw_rect(Rect2(_side * depth + along * (from + step), Vector2.ONE + along * 2.0), Color(FOAM, 0.4 - i * 0.18))
	for block in range(0, int(LENGTH), int(BLOCK)):
		for prop: Array in EDGE:
			_draw_prop(prop[0], _side * (line + prop[2]) + along * (from + block + prop[1]))


## 천천히 흐르는 옅은 안개
func _draw_fog() -> void:
	var size := FOG.get_size()
	var shift := Vector2(fposmod(_time * 5.0, size.x), 0)
	var from := ((_center - Vector2(260, 180) - shift) / size).floor() * size + shift
	for y in 3:
		for x in 4:
			draw_texture(FOG, (from + Vector2(x, y) * size).round(), Color(1, 1, 1, 0.55))

class_name City
extends Node2D
## 피스 사무소 테마의 뒷골목: 가로등, 맨홀의 김, 쓰레기봉투, 안개. 모두 장식이라 길을 막지 않는다.
## 끝없는 거리에서는 BLOCK 크기마다 같은 자리에 되풀이되고, 보스전에서는 무대 둘레를 건물이 막는다.

const BLOCK := 384.0
const PROPS := preload("res://assets/sprites/city_props.png") ## 가로등, 꺼진 가로등, 쓰레기봉투, 벽보, 배관, 맨홀
const CELL := Vector2(48, 80)
const WALL := preload("res://assets/sprites/city_wall.png")
const FOG := preload("res://assets/sprites/city_fog.png")
## 한 구역에 놓인 것들. [그림 번호, 발의 위치]
const LAYOUT := [[0, Vector2(70, 92)], [2, Vector2(96, 98)], [5, Vector2(250, 190)], [0, Vector2(330, 300)], [2, Vector2(300, 296)], [4, Vector2(170, 92)], [5, Vector2(110, 330)]]
const LIGHT := Color("d8b45a")
const EDGE_LAMPS: Array[float] = [0.12, 0.5, 0.88]

var _area := Rect2()
var _time := 0.0
var _center := Vector2.ZERO
var _windows: Array[Vector2] = [] ## 불이 켜진 창. 하나씩 꺼진다.


func _init() -> void:
	z_index = -4
	visible = false


func show_street(on: bool, area: Rect2) -> void:
	visible = on
	_area = area
	_windows.clear()
	for i in 14:
		_windows.append(Vector2(randi_range(0, 60) * 7.0, randi_range(1, 8) * 9.0))


func follow(center: Vector2, delta: float) -> void:
	if not visible:
		return
	_center = center
	_time += delta
	queue_redraw()


func _draw() -> void:
	if _area.has_area():
		_draw_walls()
	else:
		var first := (_center / BLOCK).floor()
		for y in range(-1, 2):
			for x in range(-1, 2):
				for prop: Array in LAYOUT:
					_draw_prop(prop[0], (first + Vector2(x, y)) * BLOCK + prop[1])
	_draw_fog()


func _draw_prop(kind: int, at: Vector2) -> void:
	if absf(at.x - _center.x) > 280.0 or absf(at.y - _center.y) > 220.0:
		return
	if kind == 0: # 깜빡이는 가로등: 자리마다 다른 때에 잠깐 꺼진다.
		var beat := fposmod(_time * 0.9 + at.x * 0.013 + at.y * 0.007, 7.0)
		if beat < 0.12 or (beat > 0.3 and beat < 0.38):
			kind = 1
		else:
			_draw_pool(at + Vector2(12, 4))
	draw_texture_rect_region(PROPS, Rect2(at - Vector2(CELL.x / 2.0, CELL.y - 4.0), CELL), Rect2(Vector2(kind * CELL.x, 0), CELL))
	if kind == 5:
		for i in 5: # 맨홀에서 새는 김
			var t := fposmod(_time * 0.35 + i * 0.2, 1.0)
			var puff := at + Vector2(sin(t * 5.0 + i * 2.0) * 5.0, -10.0 - t * 34.0)
			var size := roundf(4.0 + t * 8.0)
			draw_rect(Rect2((puff - Vector2.ONE * size / 2.0).round(), Vector2(size, size - 2.0)), Color(0.62, 0.68, 0.74, 0.16 * (1.0 - t)))


## 가로등 아래의 탁한 불빛
func _draw_pool(at: Vector2) -> void:
	for ring in [[46.0, 0.06], [32.0, 0.08], [18.0, 0.1]]:
		var radius: float = ring[0]
		for y in range(-int(radius * 0.5), int(radius * 0.5) + 1, 2):
			var half := roundf(sqrt(maxf(radius * radius - y * y * 4.0, 0.0)) / 2.0) * 2.0
			draw_rect(Rect2((at + Vector2(-half, y)).round(), Vector2(half * 2.0, 2)), Color(LIGHT, ring[1]))


## 보스전: 위쪽은 건물의 벽, 나머지 세 면은 어두운 지붕이 막는다.
func _draw_walls() -> void:
	var size := WALL.get_size()
	var from := _area.position - Vector2(96, size.y)
	draw_texture_rect_region(WALL, Rect2(from, Vector2(_area.size.x + 192.0, size.y)), Rect2(Vector2.ZERO, Vector2(_area.size.x + 192.0, size.y)))
	var lit := maxi(_windows.size() - int(_time / 6.0) % (_windows.size() + 1), 2)
	for i in lit: # 멀리 건물의 불빛이 하나씩 꺼진다.
		draw_rect(Rect2(from + _windows[i] + Vector2(8, 0), Vector2(3, 4)), Color(LIGHT, 0.75))
	for x in EDGE_LAMPS:
		_draw_prop(0, Vector2(_area.position.x + _area.size.x * x, _area.position.y + 6.0))
	_draw_prop(2, _area.position + Vector2(110, 10))
	_draw_prop(3, _area.position + Vector2(150, -2))
	_draw_prop(4, _area.position + Vector2(280, 4))


## 바닥을 천천히 흐르는 옅은 안개
func _draw_fog() -> void:
	var size := FOG.get_size()
	var shift := Vector2(fposmod(_time * 7.0, size.x), 0)
	var from := ((_center - Vector2(260, 180) - shift) / size).floor() * size + shift
	for y in 3:
		for x in 4:
			draw_texture(FOG, (from + Vector2(x, y) * size).round(), Color(1, 1, 1, 0.5))

class_name Webs
extends Node2D
## 거미집 테마: 어둠 속에 늘어진 붉은 실, 실에 감긴 것들, 부서진 자동 인형. 모두 장식이라 길을 막지 않는다.
## 끝없는 바닥에서는 BLOCK 크기마다 같은 자리에 되풀이되고, 보스전에서는 무대 위쪽에 커다란 거미집이 걸린다.

enum Prop { CURTAIN, COCOON, WEB, SPOOL, DOLL, NEEDLES, LIMBS, BALL }

const BLOCK := 384.0
const PROPS := preload("res://assets/sprites/web_props.png")
const CELL := Vector2(96, 80)
const WALL := preload("res://assets/sprites/web_wall.png")
## 한 구역에 놓인 것들. [그림 번호, 발의 위치]
const LAYOUT := [[Prop.COCOON, Vector2(60, 96)], [Prop.WEB, Vector2(226, 84)], [Prop.LIMBS, Vector2(338, 130)], [Prop.SPOOL, Vector2(132, 176)],
	[Prop.CURTAIN, Vector2(42, 232)], [Prop.DOLL, Vector2(270, 230)], [Prop.NEEDLES, Vector2(152, 306)], [Prop.BALL, Vector2(350, 292)], [Prop.COCOON, Vector2(244, 368)], [Prop.LIMBS, Vector2(66, 362)]]
const EDGE: Array[Array] = [[Prop.BALL, 0.05], [Prop.DOLL, 0.24], [Prop.SPOOL, 0.76], [Prop.NEEDLES, 0.95]]
const VIEW := Vector2(330, 240)
## 화면에 늘어진 실. [왼쪽 끝, 오른쪽 끝, 처지는 정도]
const THREADS := [[Vector2(-20, 20), Vector2(250, -10), 58.0], [Vector2(150, 150), Vector2(404, 110), 44.0], [Vector2(30, 260), Vector2(220, 300), 36.0], [Vector2(240, 330), Vector2(404, 250), 40.0]]
const THREAD_STEPS := 18
const THREAD_COLOR := Color("a81c2a")
const THREAD_LIGHT := Color("e0484a")

var _area := Rect2()
var _time := 0.0
var _center := Vector2.ZERO


func _init() -> void:
	z_index = -4
	visible = false


func show_web(on: bool, area: Rect2) -> void:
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
		_draw_wall()
		return
	var first := (_center / BLOCK).floor()
	for y in range(-1, 2):
		for x in range(-1, 2):
			var corner := (first + Vector2(x, y)) * BLOCK
			for prop: Array in LAYOUT:
				_draw_prop(prop[0], corner + prop[1])
			for i in THREADS.size():
				_draw_thread(corner, THREADS[i], i)


## at은 발의 위치
func _draw_prop(kind: Prop, at: Vector2) -> void:
	if absf(at.x - _center.x) <= VIEW.x and absf(at.y - _center.y) <= VIEW.y:
		draw_texture_rect_region(PROPS, Rect2((at - Vector2(CELL.x / 2.0, CELL.y - 4.0)).round(), CELL), Rect2(Vector2(kind * CELL.x, 0), CELL))


## 처진 실이 천천히 흔들린다.
func _draw_thread(corner: Vector2, thread: Array, index: int) -> void:
	var from: Vector2 = corner + thread[0]
	var to: Vector2 = corner + thread[1]
	if maxf(from.x, to.x) < _center.x - VIEW.x or minf(from.x, to.x) > _center.x + VIEW.x or absf(from.y - _center.y) > VIEW.y + 60.0:
		return
	var dip: float = thread[2] + sin(_time * 0.9 + index * 2.1 + corner.x) * 5.0
	var before := from
	for i in range(1, THREAD_STEPS + 1):
		var t := float(i) / THREAD_STEPS
		var at := (from.lerp(to, t) + Vector2(sin(_time * 0.7 + index) * 3.0 * sin(t * PI), dip * 4.0 * t * (1.0 - t))).round()
		draw_line(before, at, THREAD_LIGHT if i % 6 == 0 else THREAD_COLOR, 1.0)
		before = at


func _draw_wall() -> void:
	var size := WALL.get_size()
	var width := _area.size.x + 192.0
	draw_texture_rect_region(WALL, Rect2(_area.position - Vector2(96, size.y), Vector2(width, size.y)), Rect2(Vector2.ZERO, Vector2(width, size.y)))
	for prop: Array in EDGE:
		_draw_prop(prop[0], _area.position + Vector2(_area.size.x * prop[1], 10))

class_name Webs
extends Backdrop
## 거미집 테마: 어둠 속에 늘어진 붉은 실, 실에 감긴 것들, 부서진 자동 인형. 서 있는 것의 밑동은 길을 막는다.
## 끝없는 바닥에서는 BLOCK 크기마다 같은 자리에 되풀이되고, 보스전에서는 무대 위쪽에 커다란 거미집이 걸린다.

enum Prop { CURTAIN, COCOON, WEB, SPOOL, DOLL, NEEDLES, LIMBS, BALL }

const PROPS := "res://assets/sprites/web_props.png"
const CELL := Vector2(96, 80)
const WALL := "res://assets/sprites/web_wall.png"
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

var _wall: Texture2D ## 이 테마일 때만 들고 있는 무대의 벽
var _area := Rect2()
var _time := 0.0
var _center := Vector2.ZERO


func _init() -> void:
	z_index = -4
	visible = false
	cell = CELL
	layout = LAYOUT
	irons = [Prop.NEEDLES]
	toughness = {Prop.CURTAIN: 10.0, Prop.COCOON: 30.0, Prop.WEB: 20.0, Prop.SPOOL: 40.0, Prop.DOLL: 80.0, Prop.NEEDLES: 30.0, Prop.LIMBS: 10.0, Prop.BALL: 20.0}
	bases = {
		Prop.CURTAIN: [],
		Prop.COCOON: [base(26, 8)],
		Prop.WEB: [base(78, 6)],
		Prop.SPOOL: [base(42, 12)],
		Prop.DOLL: [base(58, 12)],
		Prop.NEEDLES: [base(68, 6)],
		Prop.LIMBS: [],
		Prop.BALL: [base(34, 10)],
	}


func has_streets() -> bool:
	return visible and not _area.has_area()


func on_stage() -> Array[Array]:
	return along_wall(EDGE, _area)


func show_web(on: bool, area: Rect2) -> void:
	visible = on
	sheet = load(PROPS) if on else null
	_wall = load(WALL) if on else null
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
			for i in THREADS.size():
				_draw_thread(corner, THREADS[i], i)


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
	var size := _wall.get_size()
	var width := _area.size.x + 192.0
	draw_texture_rect_region(_wall, Rect2(_area.position - Vector2(96, size.y), Vector2(width, size.y)), Rect2(Vector2.ZERO, Vector2(width, size.y)))

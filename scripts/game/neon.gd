class_name Neon
extends Backdrop
## 나히아 테마의 밤거리: 전봇대와 늘어진 전선, 자판기, 깨진 네온 간판, 가는 비. 서 있는 것의 밑동은 길을 막는다.
## 끝없는 거리에서는 BLOCK 크기마다 같은 자리에 되풀이되고, 보스전에서는 무대 위쪽에 상가가 늘어선다.

enum Prop { POLE, VENDING, SIGN_PINK, SIGN_BLUE, BIKE, FENCE, LANTERN, TRASH }

const PROPS := "res://assets/sprites/tokyo_props.png"
const CELL := Vector2(96, 96)
const WALL := "res://assets/sprites/tokyo_wall.png"
## 한 구역에 놓인 것들. [그림 번호, 발의 위치]. 줄마다 위에서 아래로 적는다.
const LAYOUT := [[Prop.POLE, Vector2(44, 76)], [Prop.VENDING, Vector2(92, 84)], [Prop.SIGN_BLUE, Vector2(318, 96)], [Prop.BIKE, Vector2(256, 132)],
	[Prop.LANTERN, Vector2(182, 206)], [Prop.POLE, Vector2(236, 268)], [Prop.SIGN_PINK, Vector2(66, 292)], [Prop.TRASH, Vector2(112, 300)], [Prop.FENCE, Vector2(330, 330)]]
const POLES: Array[Vector2] = [Vector2(44, 76), Vector2(236, 268), Vector2(428, 76)] ## 전선으로 이어지는 전봇대. 마지막은 옆 구역의 것
const WIRES := 100 ## 전선의 번호. 두 전봇대 가운데 앞에 선 것과 같은 자리에 세운다.
const WIRE_HEIGHT := 78.0
const WIRE_SAG := 22.0
const WIRE := Color("0b0a14")
const DROPS := 46
const RAIN_AREA := Vector2(480, 320)
const RAIN := Color("8fb4dc", 0.4)
const EDGE: Array[Array] = [[Prop.VENDING, 0.06], [Prop.SIGN_PINK, 0.26], [Prop.BIKE, 0.72], [Prop.SIGN_BLUE, 0.92]]

var _wall: Texture2D ## 이 테마일 때만 들고 있는 무대의 벽
var _area := Rect2()
var _time := 0.0
var _center := Vector2.ZERO


func _init() -> void:
	z_index = -4
	visible = false
	cell = CELL
	layout = LAYOUT
	irons = [Prop.VENDING, Prop.SIGN_PINK, Prop.SIGN_BLUE, Prop.BIKE, Prop.FENCE]
	toughness = {Prop.POLE: 150.0, Prop.VENDING: 140.0, Prop.SIGN_PINK: 50.0, Prop.SIGN_BLUE: 50.0, Prop.BIKE: 40.0, Prop.FENCE: 40.0, Prop.LANTERN: 40.0, Prop.TRASH: 10.0}
	bases = {
		Prop.POLE: [base(12, 7)],
		Prop.VENDING: [base(36, 12)],
		Prop.SIGN_PINK: [base(24, 8)],
		Prop.SIGN_BLUE: [base(24, 8)],
		Prop.BIKE: [base(54, 8)],
		Prop.FENCE: [base(70, 8)],
		Prop.LANTERN: [base(16, 7, -11)],
		Prop.TRASH: [base(56, 12)],
		WIRES: [],
		WIRES + 1: [],
	}
	layout = LAYOUT + [[WIRES, POLES[1]], [WIRES + 1, POLES[1]]]


func has_streets() -> bool:
	return visible and not _area.has_area()


func on_stage() -> Array[Array]:
	return along_wall(EDGE, _area)


func show_street(on: bool, area: Rect2) -> void:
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
		_draw_shops()
	_draw_rain()


## at에 그린다. spot은 깜박이는 때를 정하는, 실제로 선 자리
func _paint_prop(on: CanvasItem, kind: int, at: Vector2, spot: Vector2) -> void:
	var is_dim := kind in [Prop.SIGN_PINK, Prop.SIGN_BLUE] and fmod(_time + spot.x * 0.37, 5.0) < 0.5 and fmod(_time, 0.14) < 0.07
	on.draw_texture_rect_region(sheet, Rect2((at - Vector2(CELL.x / 2.0, CELL.y - 4.0)).round(), CELL), Rect2(Vector2(kind * CELL.x, 0), CELL), Color(0.55, 0.55, 0.65) if is_dim else Color.WHITE)


## 전봇대가 쓰러지면 그 전봇대에 걸린 전선도 끊어진다.
func hangs_on(kind: int, at: Vector2) -> Array[Vector3i]:
	if kind != Prop.POLE:
		return []
	var spot := at.posmod(BLOCK)
	if spot == POLES[1]:
		return [key(WIRES, at), key(WIRES + 1, at)]
	return [key(WIRES, at - POLES[0] + POLES[1]), key(WIRES + 1, at - POLES[2] + POLES[1])]


func is_lively(kind: int) -> bool:
	return kind in [Prop.SIGN_PINK, Prop.SIGN_BLUE]


func paint(on: CanvasItem, kind: int, at: Vector2) -> void:
	if kind >= WIRES:
		_draw_wires(on, kind - WIRES)
	else:
		_paint_prop(on, kind, Vector2.ZERO, at)


## 전선은 가늘어서 뒤에 있는 것을 가리지 않는다.
func look_rect(kind: int) -> Rect2:
	return Rect2() if kind >= WIRES else super(kind)


## i째 전봇대와 다음 전봇대를 잇는 전선. 원점은 가운데 전봇대의 발이다.
func _draw_wires(on: CanvasItem, i: int) -> void:
	for side: float in [-9.0, 9.0]:
		var from := POLES[i] - POLES[1] + Vector2(side, -WIRE_HEIGHT)
		var to := POLES[i + 1] - POLES[1] + Vector2(side, -WIRE_HEIGHT)
		var line := PackedVector2Array()
		for k in 17:
			var t := k / 16.0
			line.append((from.lerp(to, t) + Vector2(0, 4.0 * t * (1.0 - t) * (WIRE_SAG + side * 0.6))).round())
		on.draw_polyline(line, WIRE, 1.0)


func _draw_rain() -> void:
	for i in DROPS:
		var spot := Vector2(i * 97.3, i * 53.9) + Vector2(-26.0, 210.0 + i % 5 * 22.0) * _time
		var at := (_center - RAIN_AREA / 2.0 + (spot - _center).posmodv(RAIN_AREA)).round()
		draw_line(at, at + Vector2(-1, 6 + i % 3 * 2), RAIN, 1.0)


func _draw_shops() -> void:
	var size := _wall.get_size()
	var width := _area.size.x + 192.0
	draw_texture_rect_region(_wall, Rect2(_area.position - Vector2(96, size.y), Vector2(width, size.y)), Rect2(Vector2.ZERO, Vector2(width, size.y)))

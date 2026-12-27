class_name Ruins
extends Backdrop
## 태독시 테마의 멸망한 서울 도심: 버려진 차, 꺼진 신호등, 녹슨 표지판, 지하철 입구, 흩날리는 재. 서 있는 것의 밑동은 길을 막는다.
## 끝없는 거리에서는 BLOCK 크기마다 같은 자리에 되풀이되고, 보스전에서는 무대 위쪽에 무너진 건물들이 늘어선다.

enum Prop { CAR, BURNT_CAR, LIGHT, SIGN, SUBWAY, RUBBLE, STOP, POLE }

const PROPS := "res://assets/sprites/seoul_props.png"
const CELL := Vector2(96, 80)
const WALL := "res://assets/sprites/seoul_wall.png"
## 한 구역에 놓인 것들. [그림 번호, 발의 위치]
const LAYOUT := [[Prop.LIGHT, Vector2(228, 60)], [Prop.POLE, Vector2(26, 118)], [Prop.CAR, Vector2(166, 116)], [Prop.SUBWAY, Vector2(320, 170)],
	[Prop.SIGN, Vector2(60, 296)], [Prop.BURNT_CAR, Vector2(292, 256)], [Prop.RUBBLE, Vector2(176, 250)], [Prop.STOP, Vector2(160, 372)], [Prop.RUBBLE, Vector2(356, 366)]]
const ASHES := 34
const ASH_AREA := Vector2(480, 320)
const ASH_COLORS: Array[Color] = [Color("8c8883"), Color("5f5c59"), Color("b4aea6")]
const EDGE: Array[Array] = [[Prop.RUBBLE, 0.04], [Prop.BURNT_CAR, 0.3], [Prop.LIGHT, 0.72], [Prop.RUBBLE, 0.96]]

var _wall: Texture2D ## 이 테마일 때만 들고 있는 무대의 벽
var _area := Rect2()
var _time := 0.0
var _center := Vector2.ZERO


func _init() -> void:
	z_index = -4
	visible = false
	cell = CELL
	layout = LAYOUT
	irons = [Prop.CAR, Prop.BURNT_CAR, Prop.LIGHT, Prop.SIGN, Prop.STOP]
	toughness = {Prop.CAR: 200.0, Prop.BURNT_CAR: 160.0, Prop.LIGHT: 90.0, Prop.SIGN: 100.0, Prop.SUBWAY: 300.0, Prop.RUBBLE: 180.0, Prop.STOP: 100.0, Prop.POLE: 120.0}
	bases = {
		Prop.CAR: [base(70, 18)],
		Prop.BURNT_CAR: [base(70, 18)],
		Prop.LIGHT: [base(16, 7, -7)],
		Prop.SIGN: [base(50, 7)],
		Prop.SUBWAY: [base(80, 20)],
		Prop.RUBBLE: [base(70, 14)],
		Prop.STOP: [base(68, 12)],
		Prop.POLE: [base(12, 7)],
	}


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
		_draw_buildings()
	_draw_ashes()


## 바람에 비스듬히 날리는 재
func _draw_ashes() -> void:
	for i in ASHES:
		var fall := Vector2(9.0 + i % 5 * 3.0, 13.0 + i % 7 * 2.0) * _time
		var spot := Vector2(i * 97.3, i * 53.9) + fall + Vector2(sin(_time * 1.3 + i) * 7.0, 0)
		var at := _center - ASH_AREA / 2.0 + (spot - _center).posmodv(ASH_AREA)
		draw_rect(Rect2(at.round(), Vector2.ONE * (2.0 if i % 4 == 0 else 1.0)), Color(ASH_COLORS[i % 3], 0.75))


func _draw_buildings() -> void:
	var size := _wall.get_size()
	var width := _area.size.x + 192.0
	draw_texture_rect_region(_wall, Rect2(_area.position - Vector2(96, size.y), Vector2(width, size.y)), Rect2(Vector2.ZERO, Vector2(width, size.y)))

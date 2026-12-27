class_name HolyLand
extends Backdrop
## 성국 테마의 거리: 큰길을 따라 신전이 줄지어 서 있고 사이사이에 평범한 주택이 있다. 기둥 옆의 화로에는 푸른 불이 탄다.
## 서 있는 것의 밑동은 길을 막는다. BLOCK 크기마다 같은 자리에 되풀이된다. 보스전에서는 BossRoom의 신전 안이 대신한다.

enum Prop { TEMPLE, DOME, HOUSE, COTTAGE, PILLAR, BRAZIER, FOUNTAIN, PLANTER }

const PROPS := "res://assets/sprites/holy_land_props.png"
const CELL := Vector2(128, 136)
const FLAME := preload("res://assets/sprites/holy_flame.png")
const FLAME_CELL := Vector2(24, 30)
const FLAME_FRAMES := 4
const FLAME_STEP := 120 ## 불꽃 한 장면의 시간(1/1000초)
const LIGHT := Color("6f9cff")
## 한 구역에 놓인 것들. [그림 번호, 발의 위치]. 줄마다 위에서 아래로 적는다.
const LAYOUT := [[Prop.TEMPLE, Vector2(62, 146)], [Prop.HOUSE, Vector2(183, 146)], [Prop.DOME, Vector2(300, 146)],
	[Prop.BRAZIER, Vector2(110, 154)], [Prop.BRAZIER, Vector2(256, 154)],
	[Prop.BRAZIER, Vector2(74, 270)], [Prop.PILLAR, Vector2(46, 272)], [Prop.PILLAR, Vector2(102, 272)], [Prop.BRAZIER, Vector2(284, 270)], [Prop.PILLAR, Vector2(256, 272)], [Prop.PILLAR, Vector2(312, 272)],
	[Prop.PLANTER, Vector2(352, 318)], [Prop.FOUNTAIN, Vector2(180, 330)], [Prop.COTTAGE, Vector2(66, 376)]]
const VIEW := Vector2(310, 270)

var _center := Vector2.ZERO


func _init() -> void:
	z_index = -7
	visible = false
	cell = CELL
	layout = LAYOUT
	toughness = {Prop.TEMPLE: 300.0, Prop.DOME: 300.0, Prop.HOUSE: 200.0, Prop.COTTAGE: 180.0, Prop.PILLAR: 200.0, Prop.BRAZIER: 90.0, Prop.FOUNTAIN: 220.0, Prop.PLANTER: 40.0}
	bases = {
		Prop.TEMPLE: [base(118, 26)],
		Prop.DOME: [base(110, 26)],
		Prop.HOUSE: [base(60, 20)],
		Prop.COTTAGE: [base(68, 20)],
		Prop.PILLAR: [base(30, 9)],
		Prop.BRAZIER: [base(22, 8)],
		Prop.FOUNTAIN: [base(68, 18)],
		Prop.PLANTER: [base(92, 9)],
	}


func show_land(on: bool) -> void:
	visible = on
	sheet = load(PROPS) if on else null


func follow(center: Vector2, _delta: float) -> void:
	if not visible:
		return
	_center = center
	queue_redraw()


static func flame_beat() -> int:
	return int(Time.get_ticks_msec() / float(FLAME_STEP)) % FLAME_FRAMES


## 화로 위의 불. at은 그릇의 한가운데
static func draw_flame(on: CanvasItem, at: Vector2, beat: int) -> void:
	on.draw_texture_rect_region(FLAME, Rect2((at - Vector2(FLAME_CELL.x / 2.0, FLAME_CELL.y - 3.0)).round(), FLAME_CELL), Rect2(Vector2(beat * FLAME_CELL.x, 0), FLAME_CELL))


func _draw() -> void:
	var first := (_center / BLOCK).floor()
	for y in range(-1, 2):
		for x in range(-1, 2):
			for prop: Array in LAYOUT:
				var at: Vector2 = (first + Vector2(x, y)) * BLOCK + prop[1]
				if prop[0] == Prop.BRAZIER and not is_broken(Prop.BRAZIER, at):
					_draw_pool(at)


func is_lively(kind: int) -> bool:
	return kind == Prop.BRAZIER


func paint(on: CanvasItem, kind: int, at: Vector2) -> void:
	super(on, kind, at)
	if kind == Prop.BRAZIER:
		draw_flame(on, Vector2(0, -34), posmod(flame_beat() + int(at.x), FLAME_FRAMES))


## 화로 아래의 푸른 불빛
func _draw_pool(at: Vector2) -> void:
	if absf(at.x - _center.x) > VIEW.x or absf(at.y - _center.y) > VIEW.y:
		return
	for ring in [[36.0, 0.08], [24.0, 0.1], [13.0, 0.12]]:
		var radius: float = ring[0]
		for y in range(-int(radius * 0.5), int(radius * 0.5) + 1, 2):
			var half := roundf(sqrt(maxf(radius * radius - y * y * 4.0, 0.0)) / 2.0) * 2.0
			draw_rect(Rect2((at + Vector2(-half, y)).round(), Vector2(half * 2.0, 2)), Color(LIGHT, ring[1]))

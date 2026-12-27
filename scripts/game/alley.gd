class_name Alley
extends Backdrop
## 홍원 테마의 비 온 뒤 밤 골목: 등롱을 매단 기둥, 간판, 노점, 돌사자, 물웅덩이의 파문. 서 있는 것의 밑동은 길을 막는다.
## 끝없는 골목에서는 BLOCK 크기마다 같은 자리에 되풀이되고, 보스전에서는 무대 위쪽에 가게들이 늘어선다.

enum Prop { POST, GOLD_LAMP, JADE_LAMP, SIGN, STALL, JARS, LION }

const PROPS := "res://assets/sprites/china_props.png"
const CELL := Vector2(64, 80)
const WALL := "res://assets/sprites/china_wall.png"
## 한 구역에 놓인 것들. [그림 번호, 발의 위치]
const LAYOUT := [[Prop.STALL, Vector2(300, 84)], [Prop.SIGN, Vector2(250, 88)], [Prop.LION, Vector2(48, 250)], [Prop.JARS, Vector2(338, 262)], [Prop.JARS, Vector2(130, 60)], [Prop.SIGN, Vector2(200, 356)]]
## 등롱 줄을 맨 두 기둥의 발
const STRINGS := [[Vector2(40, 140), Vector2(180, 140)], [Vector2(230, 212), Vector2(370, 212)], [Vector2(80, 340), Vector2(170, 340)]]
const ROPES := 100 ## 등롱 줄의 번호
const LAMP_GAP := 28.0
const POST_TOP := 62.0
const SAG := 9.0
const GOLD := Color("e0aa48")
const JADE := Color("58c0ac")
const ROPE := Color("181210")
const VIEW := Vector2(300, 230)
const DROPS := 12 ## 처마에서 떨어진 물방울이 그리는 파문의 수
const EDGE_POSTS: Array[float] = [0.06, 0.3, 0.7, 0.94]

var _wall: Texture2D ## 이 테마일 때만 들고 있는 무대의 벽
var _area := Rect2()
var _time := 0.0
var _center := Vector2.ZERO


func _init() -> void:
	z_index = -4
	visible = false
	cell = CELL
	layout = LAYOUT
	toughness = {Prop.POST: 40.0, Prop.SIGN: 40.0, Prop.STALL: 80.0, Prop.JARS: 20.0, Prop.LION: 250.0}
	bases = {
		Prop.POST: [base(12, 6)],
		Prop.SIGN: [base(24, 8)],
		Prop.STALL: [base(58, 14)],
		Prop.JARS: [base(42, 12)],
		Prop.LION: [base(34, 12)],
	}
	layout = LAYOUT.duplicate()
	for i in STRINGS.size():
		layout.append([Prop.POST, STRINGS[i][0]])
		layout.append([Prop.POST, STRINGS[i][1]])
		layout.append([ROPES + i, STRINGS[i][0] + Vector2(0, 0.1)]) # 기둥 바로 앞에 걸린다.
		bases[ROPES + i] = []


func has_streets() -> bool:
	return visible and not _area.has_area()


func on_stage() -> Array[Array]:
	return along_wall(EDGE_POSTS.map(func(x): return [Prop.LION if x < 0.1 or x > 0.9 else Prop.JARS, x]), _area, 8.0)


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
	_draw_ripples()
	if _area.has_area():
		_draw_shops()
		return
	var first := (_center / BLOCK).floor()
	for y in range(-1, 2):
		for x in range(-1, 2):
			var corner := (first + Vector2(x, y)) * BLOCK
			for prop: Array in LAYOUT:
				if prop[0] == Prop.STALL and not is_broken(Prop.STALL, corner + prop[1]):
					_draw_pool(corner + prop[1] + Vector2(18, 2), GOLD)
			for i in STRINGS.size():
				if not is_broken(ROPES + i, corner + STRINGS[i][0] + Vector2(0, 0.1)):
					_draw_string_light(corner + STRINGS[i][0], corner + STRINGS[i][1])


func _is_far(at: Vector2) -> bool:
	return absf(at.x - _center.x) > VIEW.x or absf(at.y - _center.y) > VIEW.y


## 등롱 줄 아래의 빛
func _draw_string_light(from: Vector2, to: Vector2) -> void:
	if _is_far((from + to) / 2.0):
		return
	var count := int((to.x - from.x) / LAMP_GAP) - 1
	for i in count:
		_draw_pool(from + Vector2((to.x - from.x) * (i + 1) / (count + 1), 4), _lamp_color(i))


## 기둥이 쓰러지면 거기 맨 등롱 줄도 떨어진다.
func hangs_on(kind: int, at: Vector2) -> Array[Vector3i]:
	var list: Array[Vector3i] = []
	var spot := at.posmod(BLOCK)
	for i in STRINGS.size():
		if kind == Prop.POST and spot in STRINGS[i]:
			list.append(key(ROPES + i, at - spot + STRINGS[i][0] + Vector2(0, 0.1)))
	return list


func is_lively(kind: int) -> bool:
	return kind >= ROPES


func paint(on: CanvasItem, kind: int, at: Vector2) -> void:
	if kind >= ROPES:
		_draw_string(on, STRINGS[kind - ROPES][1].x - STRINGS[kind - ROPES][0].x, at)
	else:
		super(on, kind, at)


func look_rect(kind: int) -> Rect2:
	if kind >= ROPES:
		return Rect2(0, -POST_TOP, STRINGS[kind - ROPES][1].x - STRINGS[kind - ROPES][0].x, 40)
	return super(kind)


## 두 기둥 사이에 늘어진 줄과, 거기 매달려 살랑이는 등롱. 원점은 왼쪽 기둥의 발이고 at은 그 자리
func _draw_string(on: CanvasItem, length: float, at: Vector2) -> void:
	var count := int(length / LAMP_GAP) - 1
	var top := Vector2(0, -POST_TOP)
	for x in range(0, int(length), 2):
		on.draw_rect(Rect2((top + Vector2(x, _sag(x / length))).round(), Vector2(2, 1)), ROPE)
	for i in count:
		var t := (i + 1.0) / (count + 1)
		var sway := roundf(sin(_time * 1.3 + i * 1.1 + at.x) * 1.4)
		var hook := top + Vector2(length * t + sway, _sag(t))
		var kind := Prop.GOLD_LAMP if _lamp_color(i) == GOLD else Prop.JADE_LAMP
		on.draw_texture_rect_region(sheet, Rect2((hook - Vector2(CELL.x / 2.0, 2)).round(), Vector2(CELL.x, 34)), Rect2(Vector2(kind * CELL.x, 0), Vector2(CELL.x, 34)))


func _sag(t: float) -> float:
	return SAG * 4.0 * t * (1.0 - t)


func _lamp_color(i: int) -> Color:
	return GOLD if i % 3 != 1 else JADE


## 젖은 바닥에 비친 등롱의 빛
func _draw_pool(at: Vector2, color: Color) -> void:
	var flicker := 1.0 + 0.12 * sin(_time * 2.1 + at.x)
	for ring in [[22.0, 0.07], [14.0, 0.09], [7.0, 0.13]]:
		var radius: float = ring[0]
		for y in range(-int(radius * 0.5), int(radius * 0.5) + 1, 2):
			var half := roundf(sqrt(maxf(radius * radius - y * y * 4.0, 0.0)) / 2.0) * 2.0
			draw_rect(Rect2((at + Vector2(-half, y)).round(), Vector2(half * 2.0, 2)), Color(color, ring[1] * flicker))


## 처마 끝의 물방울이 떨어져 번지는 파문. 자리는 바닥에 붙어 있다.
func _draw_ripples() -> void:
	for i in DROPS:
		var beat := _time * 0.7 + i * 0.37
		var turn := floorf(beat)
		var t := beat - turn
		var spot := Vector2(fposmod(sin(turn * 12.9 + i * 78.2) * 4375.5, 1.0), fposmod(sin(turn * 39.3 + i * 11.1) * 2351.7, 1.0)) * Vector2(420, 260)
		var at := (_center / 60.0).floor() * 60.0 - Vector2(210, 130) + spot
		var wide := roundf(2.0 + t * 9.0)
		var tint := Color(0.62, 0.86, 0.82, 0.4 * (1.0 - t))
		for side in [-1.0, 1.0]:
			draw_rect(Rect2((at + Vector2(side * wide, -1)).round(), Vector2(1, 2)), tint)
			draw_rect(Rect2((at + Vector2(-wide * 0.6, side * roundf(wide * 0.45))).round(), Vector2(roundf(wide * 1.2), 1)), tint)


## 보스전: 위쪽에 가게가 늘어서고, 무대 끝을 따라 등롱 줄이 걸린다.
func _draw_shops() -> void:
	var size := _wall.get_size()
	var width := _area.size.x + 192.0
	draw_texture_rect_region(_wall, Rect2(_area.position - Vector2(96, size.y), Vector2(width, size.y)), Rect2(Vector2.ZERO, Vector2(width, size.y)))
	for x in range(0, int(_area.size.x), 32):
		_draw_pool(_area.position + Vector2(x + 16, 6), _lamp_color(int(x / 32.0)))

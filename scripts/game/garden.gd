class_name Garden
extends Backdrop
## 계원 테마의 정원: 낮은 담장, 둥근 문, 소나무 분재, 작은 연못, 꽃 무더기. 서 있는 것의 밑동은 길을 막는다.
## 바닥에 흩어진 카드는 밟으면 뒤집히기만 한다. 앞면은 빛 무늬, 뒷면은 어둠 무늬다.
## 끝없는 정원에서는 BLOCK 크기마다 같은 자리에 되풀이되고, 보스전에서는 무대 위쪽에 담장이 늘어선다.

enum Prop { BONSAI, LANTERN, POND, WALL, GATE, FLOWERS, ROCK, BUSH }

const PROPS := "res://assets/sprites/garden_props.png"
const CELL := Vector2(96, 96)
const WALL := "res://assets/sprites/garden_wall.png"
const CARDS := preload("res://assets/sprites/garden_cards.png")
const CARD := Vector2(18, 18)
const CARD_LOOKS := 4 ## 한 면에 그려진 기울기의 수
## 한 구역에 놓인 것들. [그림 번호, 발의 위치]. 줄마다 위에서 아래로 적는다.
const LAYOUT := [[Prop.BONSAI, Vector2(58, 84)], [Prop.FLOWERS, Vector2(190, 70)], [Prop.LANTERN, Vector2(322, 104)], [Prop.POND, Vector2(250, 190)], [Prop.BUSH, Vector2(120, 170)],
	[Prop.WALL, Vector2(48, 254)], [Prop.ROCK, Vector2(344, 262)], [Prop.GATE, Vector2(144, 254)], [Prop.FLOWERS, Vector2(300, 330)], [Prop.BUSH, Vector2(220, 344)], [Prop.FLOWERS, Vector2(52, 356)]]
const CARD_SPOTS: Array[Vector2] = [Vector2(96, 40), Vector2(262, 48), Vector2(150, 116), Vector2(210, 132), Vector2(366, 156), Vector2(24, 148), Vector2(72, 196), Vector2(318, 214),
	Vector2(196, 238), Vector2(262, 268), Vector2(92, 300), Vector2(170, 312), Vector2(356, 306), Vector2(258, 366), Vector2(128, 370), Vector2(16, 326)]
const EDGE: Array[Array] = [[Prop.BONSAI, 0.05], [Prop.LANTERN, 0.27], [Prop.BUSH, 0.73], [Prop.ROCK, 0.94]]
const VIEW := Vector2(330, 260)
const STEP_REACH := 10.0
const TURN_TIME := 0.24
const PETALS := 16 ## 바람에 날리는 꽃잎
const PETAL_AREA := Vector2(480, 320)
const PETAL := Color("fbf4e8", 0.75)

var _wall: Texture2D ## 이 테마일 때만 들고 있는 무대의 벽
var _area := Rect2()
var _time := 0.0
var _center := Vector2.ZERO
var _turned := {} ## 뒤집힌 카드의 자리 -> 뒤집힌 횟수
var _turning := {} ## 뒤집히고 있는 카드의 자리 -> 남은 시간
var _under := Vector2i.MAX ## 지금 밟고 있는 카드


func _init() -> void:
	z_index = -7 # 카드는 공격 예고보다 아래에 놓인다.
	visible = false
	cell = CELL
	layout = LAYOUT
	toughness = {Prop.BONSAI: 50.0, Prop.LANTERN: 150.0, Prop.WALL: 220.0, Prop.GATE: 250.0, Prop.ROCK: 280.0, Prop.BUSH: 20.0}
	bases = {
		Prop.BONSAI: [base(50, 14)],
		Prop.LANTERN: [base(28, 10)],
		Prop.WALL: [base(96, 14)],
		Prop.GATE: [base(26, 14, -35), base(26, 14, 35)],
		Prop.ROCK: [base(64, 14)],
		Prop.BUSH: [base(68, 14)],
	}


func has_streets() -> bool:
	return visible and not _area.has_area()


func on_stage() -> Array[Array]:
	return along_wall(EDGE, _area)


func show_garden(on: bool, area: Rect2) -> void:
	visible = on
	sheet = load(PROPS) if on else null
	_wall = load(WALL) if on else null
	_area = area
	_turned.clear()
	_turning.clear()


func follow(center: Vector2, delta: float) -> void:
	if not visible:
		return
	_center = center
	_time += delta
	for key in _turning.keys():
		_turning[key] -= delta
		if _turning[key] <= 0.0:
			_turning.erase(key)
	_step_on(center)
	queue_redraw()


func _step_on(feet: Vector2) -> void:
	var first := (feet / BLOCK).floor()
	for i in CARD_SPOTS.size():
		if (first * BLOCK + CARD_SPOTS[i]).distance_to(feet) <= STEP_REACH:
			var key := Vector2i(first) * CARD_SPOTS.size() + Vector2i(i, 0)
			if key != _under:
				_under = key
				_turned[key] = _turned.get(key, 0) + 1
				_turning[key] = TURN_TIME
			return
	_under = Vector2i.MAX


func _draw() -> void:
	var first := (_center / BLOCK).floor()
	for y in range(-1, 2):
		for x in range(-1, 2):
			var block := first + Vector2(x, y)
			for i in CARD_SPOTS.size():
				_draw_card(block * BLOCK + CARD_SPOTS[i], Vector2i(block) * CARD_SPOTS.size() + Vector2i(i, 0))
	if _area.has_area():
		_draw_edge()
	else:
		for y in range(-1, 2):
			for x in range(-1, 2):
				for prop: Array in LAYOUT.filter(func(item): return not bases.has(item[0])):
					_draw_prop(prop[0], (first + Vector2(x, y)) * BLOCK + prop[1])
	for i in PETALS:
		var spot := Vector2(i * 97.3, i * 53.9) + Vector2(18.0 + i % 4 * 5.0, 12.0 + i % 3 * 4.0) * _time + Vector2(0, sin(_time * 1.3 + i) * 5.0)
		draw_rect(Rect2((_center - PETAL_AREA / 2.0 + (spot - _center).posmodv(PETAL_AREA)).round(), Vector2(2, 1 + i % 2)), PETAL)


## 뒤집히는 동안에는 좁아졌다가 다른 면으로 펴진다.
func _draw_card(at: Vector2, key: Vector2i) -> void:
	if absf(at.x - _center.x) > VIEW.x or absf(at.y - _center.y) > VIEW.y or _area.has_area() and not _area.has_point(at):
		return
	var flips: int = _turned.get(key, 0) + (key.x & 1)
	var wide := 1.0
	if _turning.has(key):
		var t: float = 1.0 - _turning[key] / TURN_TIME
		wide = absf(cos(t * PI))
		if t < 0.5:
			flips -= 1
	var look := posmod(key.x * 7 + key.y * 3, CARD_LOOKS)
	draw_texture_rect_region(CARDS, Rect2((at - Vector2(CARD.x * wide, CARD.y) / 2.0).round(), Vector2(maxf(CARD.x * wide, 2.0), CARD.y)), Rect2(Vector2(look * CARD.x, posmod(flips, 2) * CARD.y), CARD))


## at은 발의 위치
func _draw_prop(kind: Prop, at: Vector2) -> void:
	if absf(at.x - _center.x) <= VIEW.x and absf(at.y - _center.y) <= VIEW.y:
		draw_texture_rect_region(sheet, Rect2((at - Vector2(CELL.x / 2.0, CELL.y - 4.0)).round(), CELL), Rect2(Vector2(kind * CELL.x, 0), CELL))


func _draw_edge() -> void:
	var size := _wall.get_size()
	var width := _area.size.x + 192.0
	draw_texture_rect_region(_wall, Rect2(_area.position - Vector2(96, size.y), Vector2(width, size.y)), Rect2(Vector2.ZERO, Vector2(width, size.y)))

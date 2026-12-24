class_name Elvenheim
extends Node2D
## 엘븐하임 테마의 숲: 한가운데에 거대한 세계수가 서 있고, 둘레의 빈터를 울창한 숲이 에워싼다.
## 세계수의 줄기와 숲으로는 들어갈 수 없다. 보스전에서는 BossRoom의 세계수 밑동이 대신한다.

enum Prop { OAK, PINE, LAMP, FLOWERS, MUSHROOMS, GATE, BUSH, ROOT }

const TRUNK := preload("res://assets/sprites/world_tree_trunk.png")
const CROWN := preload("res://assets/sprites/world_tree_crown.png")
const PROPS := preload("res://assets/sprites/elven_props.png")
const CELL := Vector2(128, 136)
const BLOCK := 384.0
const GLADE := 500.0 ## 빈터의 반지름. 이 밖은 숲이라 나갈 수 없다.
const START := Vector2(0, -130) ## 테마가 시작될 때 플레이어에게서 세계수의 발치까지
const FOOT := 34.0 ## 줄기 그림의 바닥에서 발치까지
const SOLID := Vector2(104, 36) ## 지나갈 수 없는 밑동의 반지름(가로, 세로)
const CROWN_AT := Vector2(0, -336) ## 발치에서 수관 그림의 한가운데까지
const CROWN_SIZE := Vector2(250, 130) ## 수관의 반지름
const VEILED := 0.28 ## 플레이어가 뒤나 아래에 있을 때 비치는 정도
const FADE := 4.0
const BRANCH_FAR := 250.0 ## 엘프가 이보다 먼 곳에서 뛰어내리지는 않는다.
const VIEW := Vector2(310, 270)
const LIGHT := Color("8ff0c4")
## 한 구역에 놓인 것들. [그림 번호, 발의 위치]
const LAYOUT := [[Prop.OAK, Vector2(60, 96)], [Prop.FLOWERS, Vector2(180, 60)], [Prop.LAMP, Vector2(300, 100)], [Prop.BUSH, Vector2(232, 150)], [Prop.MUSHROOMS, Vector2(118, 178)],
	[Prop.GATE, Vector2(330, 236)], [Prop.ROOT, Vector2(60, 250)], [Prop.PINE, Vector2(196, 292)], [Prop.LAMP, Vector2(92, 326)], [Prop.FLOWERS, Vector2(290, 340)]]
## 빈터를 에워싼 숲
const FOREST_ROWS := 9
const FOREST_GAP := Vector2(54, 38) ## 나무 사이의 간격(둘레, 바깥쪽)

var tree := Vector2.INF ## 세계수의 발치. 테마가 새로 시작될 때 정한다.
var trunk := Sprite2D.new() ## 캐릭터들과 앞뒤를 다투므로 Game이 캐릭터들 사이에 넣는다.
var crown := Sprite2D.new()

var _center := Vector2.ZERO
var _forest: Array[Array] = [] ## [그림 번호, 발의 위치]. 위에서 아래로


func _init() -> void:
	z_index = -7 # 나무가 공격 예고를 가리지 않게 한다.
	visible = false
	trunk.texture = TRUNK
	trunk.offset = Vector2(0, FOOT - TRUNK.get_height() / 2.0)
	crown.texture = CROWN
	crown.offset = CROWN_AT
	crown.z_index = 1
	trunk.visible = false
	crown.visible = false


func show_land(on: bool, start: Vector2) -> void:
	visible = on
	trunk.visible = on
	crown.visible = on
	if not on:
		return
	if not tree.is_finite():
		tree = (start + START).round()
	trunk.position = tree
	crown.position = tree
	_plant()


## 다음 테마에서는 세계수의 자리를 새로 정한다.
func forget() -> void:
	tree = Vector2.INF


## 빈터 둘레에 나무를 여러 겹으로 심는다. 같은 자리의 세계수면 늘 같은 숲이다.
func _plant() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(tree)
	_forest.clear()
	for row in FOREST_ROWS:
		var far := GLADE + 26.0 + FOREST_GAP.y * row
		var count := int(TAU * far / FOREST_GAP.x)
		for i in count:
			var at := tree + Vector2.from_angle(TAU * (i + 0.5 * (row % 2)) / count) * far + Vector2(dice.randf_range(-9, 9), dice.randf_range(-7, 7))
			_forest.append([Prop.BUSH if row == 0 and i % 3 == 0 else [Prop.OAK, Prop.PINE][dice.randi() % 2], at])
	_forest.sort_custom(func(a, b): return a[1].y < b[1].y)


## 세계수의 밑동과 숲에서 밀어낸 자리
func to_land(at: Vector2) -> Vector2:
	if not visible:
		return at
	var gap := at - tree
	if gap.length() > GLADE:
		return tree + gap.normalized() * GLADE
	var inside := (gap / SOLID).length()
	if inside >= 1.0:
		return at
	return tree + (gap / SOLID / inside * SOLID if inside > 0.01 else Vector2(0, SOLID.y))


## 엘프가 뛰어내리는 가지의 자리(땅에서 잰 자리)와 높이. 세계수에서 멀면 그쪽의 높은 가지에서 나타난다.
func branch(to: Vector2) -> Vector2:
	var at := tree + CROWN_AT + Vector2(randf_range(-0.8, 0.8), randf_range(-0.1, 0.7)) * CROWN_SIZE
	return to + (at - to).limit_length(BRANCH_FAR)


## 플레이어의 둘레에서 뛰어내릴 자리. 세계수가 있는 쪽을 고를 때가 많다.
func landing(center: Vector2) -> Vector2:
	var to_tree := (tree - center).angle()
	for i in 12:
		var angle := to_tree + randfn(0.0, 0.9) if randf() < 0.6 else randf() * TAU
		var at := center + Vector2.from_angle(angle) * randf_range(Balance.ELF_LAND.x, Balance.ELF_LAND.y)
		if to_land(at) == at:
			return at
	return to_land(center + Vector2.from_angle(to_tree + PI) * Balance.ELF_LAND.x)


func follow(center: Vector2, delta: float) -> void:
	if not visible:
		return
	_center = center
	var behind := center.y < tree.y and absf(center.x - tree.x) < 110.0 and center.y > tree.y - 320.0
	var under := ((center + Vector2(0, -20) - tree - CROWN_AT) / (CROWN_SIZE + Vector2(50, 60))).length() < 1.0
	trunk.modulate.a = move_toward(trunk.modulate.a, 0.45 if behind else 1.0, FADE * delta)
	crown.modulate.a = move_toward(crown.modulate.a, VEILED if under else 1.0, FADE * delta)
	queue_redraw()


func _draw() -> void:
	var first := (_center / BLOCK).floor()
	for y in range(-1, 2):
		for x in range(-1, 2):
			for prop: Array in LAYOUT:
				var at: Vector2 = (first + Vector2(x, y)) * BLOCK + prop[1]
				if at.distance_to(tree) < GLADE - 20.0 and ((at - tree) / (SOLID + Vector2(50, 60))).length() > 1.0:
					_draw_prop(prop[0], at)
	if _center.distance_to(tree) > GLADE - VIEW.length():
		for prop in _forest:
			_draw_prop(prop[0], prop[1])


func _draw_prop(kind: Prop, at: Vector2) -> void:
	if absf(at.x - _center.x) > VIEW.x + 60.0 or absf(at.y - 40.0 - _center.y) > VIEW.y + 40.0:
		return
	if kind == Prop.LAMP:
		_draw_pool(at)
	draw_texture_rect_region(PROPS, Rect2((at - Vector2(CELL.x / 2.0, CELL.y - 4.0)).round(), CELL), Rect2(Vector2(kind * CELL.x, 0), CELL))


## 수정 등불 아래의 빛
func _draw_pool(at: Vector2) -> void:
	for ring in [[34.0, 0.07], [22.0, 0.09], [12.0, 0.11]]:
		var radius: float = ring[0]
		for y in range(-int(radius * 0.5), int(radius * 0.5) + 1, 2):
			var half := roundf(sqrt(maxf(radius * radius - y * y * 4.0, 0.0)))
			draw_rect(Rect2(at.x - half, at.y + y, half * 2.0, 2), Color(LIGHT, ring[1]))

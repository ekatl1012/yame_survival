class_name Elvenheim
extends Backdrop
## 엘븐하임 테마의 숲: 한가운데에 거대한 세계수가 서 있고, 둘레의 빈터를 울창한 숲이 에워싼다.
## 세계수의 줄기와 숲으로는 들어갈 수 없다. 보스전에서는 BossRoom의 세계수 밑동이 대신한다.

enum Prop { OAK, PINE, LAMP, FLOWERS, MUSHROOMS, GATE, BUSH, ROOT }

const TRUNK := "res://assets/sprites/world_tree_trunk.png"
const CROWN := "res://assets/sprites/world_tree_crown.png"
const PROPS := "res://assets/sprites/elven_props.png"
const CELL := Vector2(128, 136)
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
const PIECES := 420 ## 세계수가 부서지며 나뉘는 조각의 수(줄기와 수관 각각)
## 한 구역에 놓인 것들. [그림 번호, 발의 위치]
const LAYOUT := [[Prop.OAK, Vector2(60, 96)], [Prop.FLOWERS, Vector2(180, 60)], [Prop.LAMP, Vector2(300, 100)], [Prop.BUSH, Vector2(232, 150)], [Prop.MUSHROOMS, Vector2(118, 178)],
	[Prop.GATE, Vector2(330, 236)], [Prop.ROOT, Vector2(60, 250)], [Prop.PINE, Vector2(196, 292)], [Prop.LAMP, Vector2(92, 326)], [Prop.FLOWERS, Vector2(290, 340)]]
## 빈터를 에워싼 숲
const FOREST_ROWS := 9
const FOREST_GAP := Vector2(54, 38) ## 나무 사이의 간격(둘레, 바깥쪽)

var tree := Vector2.INF ## 세계수의 발치. 테마가 새로 시작될 때 정한다.
var trunk := Sprite2D.new() ## 캐릭터들과 앞뒤를 다투므로 Game이 캐릭터들 사이에 넣는다.
var crown := Sprite2D.new()

var is_felled := false ## 세계수가 부서졌는지. 다음 테마까지 이어진다.

var _debris: Array[Rubble] = []
var _center := Vector2.ZERO
var _forest: Array[Array] = [] ## [그림 번호, 발의 위치]. 위에서 아래로


func _init() -> void:
	z_index = -7
	visible = false
	cell = CELL
	layout = LAYOUT
	toughness = {Prop.OAK: 120.0, Prop.PINE: 120.0, Prop.LAMP: 70.0, Prop.MUSHROOMS: 15.0, Prop.GATE: 220.0, Prop.BUSH: 20.0, Prop.ROOT: 160.0}
	bases = {
		Prop.OAK: [base(36, 11)],
		Prop.PINE: [base(36, 11)],
		Prop.LAMP: [base(20, 7)],
		Prop.MUSHROOMS: [base(50, 10)],
		Prop.GATE: [base(16, 8, -22), base(16, 8, 22)],
		Prop.BUSH: [base(66, 13)],
		Prop.ROOT: [base(84, 9)],
	}
	crown.offset = CROWN_AT
	crown.z_index = 1
	trunk.visible = false
	crown.visible = false


func show_land(on: bool, start: Vector2) -> void:
	visible = on
	sheet = load(PROPS) if on else null
	trunk.texture = load(TRUNK) if on else null
	crown.texture = load(CROWN) if on else null
	trunk.visible = on and not is_felled
	crown.visible = on and not is_felled
	for part in _debris:
		part.visible = on
	if not on:
		return
	trunk.offset = Vector2(0, FOOT - trunk.texture.get_height() / 2.0)
	if not tree.is_finite():
		tree = (start + START).round()
	trunk.position = tree
	crown.position = tree
	_plant()
	if is_felled and _debris.is_empty(): # 이어서 하는 판
		_scatter(true)


## 다음 테마에서는 세계수의 자리를 새로 정한다.
func forget() -> void:
	tree = Vector2.INF
	is_felled = false
	for part in _debris:
		part.queue_free()
	_debris.clear()


## 세계수가 부서진다.
func fell() -> void:
	is_felled = true
	trunk.visible = false
	crown.visible = false
	_scatter(false)


func _scatter(is_settled: bool) -> void:
	for part: Sprite2D in [trunk, crown]:
		var size := part.texture.get_size()
		var look := Rect2(part.offset - size / 2.0, size)
		var rubble := Rubble.new(part.texture, Rect2(Vector2.ZERO, size), look.position, look, tree, is_settled, PIECES)
		trunk.get_parent().add_child(rubble)
		_debris.append(rubble)


## 공격이 세계수의 밑동에 닿았는지
func is_touched(is_hit: Callable) -> bool:
	if not visible or is_felled:
		return false
	for i in 16:
		var way := Vector2.from_angle(TAU * i / 16.0)
		if is_hit.call(tree + way * SOLID) or is_hit.call(tree + way * SOLID * 0.5) or is_hit.call(tree + way * SOLID * Vector2(0.8, 0.5) + Vector2(0, -30)):
			return true
	return is_hit.call(tree)


static func is_elf(enemy: Enemy) -> bool:
	return enemy is ElfMob or enemy is BossSienaid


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
	if inside >= 1.0 or is_felled:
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
				if (prop[0] == Prop.FLOWERS or prop[0] == Prop.LAMP and not is_broken(Prop.LAMP, at)) and _has_room(at):
					_draw_prop(prop[0], at)


## 세계수의 밑동과 숲에 겹치지 않는 자리인지
func _has_room(at: Vector2) -> bool:
	return at.distance_to(tree) < GLADE - 20.0 and ((at - tree) / (SOLID + Vector2(50, 60))).length() > 1.0


## 빈터의 것에, 빈터를 에워싼 숲의 나무를 더한다. 숲은 to_land가 막는다.
func standing(block: Vector2i) -> Array[Array]:
	var list := super(block).filter(func(prop): return _has_room(prop[1]))
	var ground := Rect2(Vector2(block) * BLOCK, Vector2.ONE * BLOCK)
	list.append_array(_forest.filter(func(prop): return ground.has_point(prop[1])).map(func(prop): return prop + ["숲"]))
	return list


func _draw_prop(kind: Prop, at: Vector2) -> void:
	if absf(at.x - _center.x) > VIEW.x + 60.0 or absf(at.y - 40.0 - _center.y) > VIEW.y + 40.0:
		return
	if kind == Prop.LAMP:
		_draw_pool(at)
		return
	draw_texture_rect_region(sheet, Rect2((at - Vector2(CELL.x / 2.0, CELL.y - 4.0)).round(), CELL), Rect2(Vector2(kind * CELL.x, 0), CELL))


## 수정 등불 아래의 빛
func _draw_pool(at: Vector2) -> void:
	for ring in [[34.0, 0.07], [22.0, 0.09], [12.0, 0.11]]:
		var radius: float = ring[0]
		for y in range(-int(radius * 0.5), int(radius * 0.5) + 1, 2):
			var half := roundf(sqrt(maxf(radius * radius - y * y * 4.0, 0.0)))
			draw_rect(Rect2(at.x - half, at.y + y, half * 2.0, 2), Color(LIGHT, ring[1]))

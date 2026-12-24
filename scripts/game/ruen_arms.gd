class_name RuenArms
## 신탁 단말기 - 카두세우스의 아홉 무기. 테크의 뤼엔과 보스 뤼엔이 같은 모양으로 휘두른다.
## 길이는 모두 공격 범위가 늘지 않았을 때의 도트 수이고, 순서는 [Furioso-Replica]가 쓰는 순서다.

const LIST: Array[Dictionary] = [
	{"id": "axe", "name": "손도끼", "line": "손도끼로 갈비뼈를 찍어 내릴 때는…", "stat": "vit", "count": 1, "mult": 1.0, "flat": 10, "hermes": 1},
	{"id": "stiletto", "name": "스틸레토", "line": "스틸레토로 허파를 꿰뚫을 때는…", "stat": "str", "count": 1, "mult": 1.0, "flat": 10, "hermes": 1},
	{"id": "bastard", "name": "바스타드 소드", "line": "바스타드 소드로 어깨와 머리를 짓이길 때는…", "stat": "agi", "count": 1, "mult": 1.0, "flat": 10, "hermes": 1},
	{"id": "maul", "name": "망치", "line": "망치로 뒤통수를 으깨야 할 때는…", "stat": "vit", "count": 2, "mult": 1.2, "flat": 25, "hermes": 2},
	{"id": "rapier", "name": "레이피어", "line": "레이피어로 몸에 10개 이상의 구멍을 내야할 때는…", "stat": "str", "count": 2, "mult": 1.2, "flat": 25, "hermes": 2},
	{"id": "greatsword", "name": "커다란 검", "line": "커다란 검으로 몸통을 갈라야 할 때는…", "stat": "agi", "count": 2, "mult": 1.2, "flat": 25, "hermes": 2},
	{"id": "chain", "name": "채찍", "line": "채찍으로 살점을 만 갈래 떼어내야 할 때는…", "stat": "vit", "count": 4, "mult": 1.0, "flat": 50, "hermes": 3},
	{"id": "cone", "name": "랜스", "line": "랜스로 20인치의 구멍을 내야 할 때는…", "stat": "str", "count": 4, "mult": 1.0, "flat": 50, "hermes": 3},
	{"id": "scythe", "name": "낫", "line": "낫으로… 누군가처럼 공간을 따라 베어내야 할 때는…", "stat": "agi", "count": 4, "mult": 1.0, "flat": 70, "hermes": 3},
]
const HERMES_MAX := 9
const QUOTE := "격정의 마음을 모방하겠소."
const BLUE := Color("5cc8f4")

const CIRCLES := {"axe": [34.0, 26.0], "bastard": [46.0, 40.0], "maul": [58.0, 52.0]} ## [앞으로 떨어진 거리, 반지름]
const LINES := {"stiletto": [68.0, 8.0], "rapier": [250.0, 8.0], "cone": [230.0, 34.0]} ## [길이, 폭의 절반]. 랜스는 끝으로 갈수록 좁아진다.
const ARCS := {"greatsword": [88.0, 90.0], "scythe": [140.0, 100.0]} ## [반지름, 각도의 절반]
const SAFE := 34.0 ## 채찍이 닿지 않는 원의 반지름
const SAFE_AWAY := Vector2(24.0, 52.0) ## 그 원이 플레이어에게서 떨어진 거리의 범위
const DRAWN := {"stiletto": 76.0, "rapier": 256.0, "cone": 236.0} ## 그림 속 길이

const CHEST := Vector2(0, -14) ## 맞은 연출이 놓일 높이

const SPIRAL_TURNS := 2.25
const SPIRAL_CORE := 5.0
const SPIRAL_BAND := 0.62 ## 감긴 줄과 줄 사이에서 띠가 차지하는 몫
const SPIRAL_STEPS := 72


static func find(id: String) -> Dictionary:
	return LIST[LIST.find_custom(func(arm): return arm.id == id)]


## 앞에 찍는 무기가 떨어지는 자리
static func center(id: String, from: Vector2, way: Vector2, size := 1.0) -> Vector2:
	return from + way * CIRCLES[id][0] * size


## 채찍이 닿지 않는 원이 놓일 자리. 플레이어 가까이의 무작위 자리다.
static func safe_spot(near: Vector2) -> Vector2:
	return near + Vector2.from_angle(randf() * TAU) * randf_range(SAFE_AWAY.x, SAFE_AWAY.y)


## 바스타드 소드가 그리는 나선의 띠
static func spiral(middle: Vector2, way: Vector2, radius: float) -> DangerShape:
	var pitch := (radius - SPIRAL_CORE) / SPIRAL_TURNS
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in SPIRAL_STEPS + 1:
		var t := i / float(SPIRAL_STEPS)
		var ray := way.rotated(t * SPIRAL_TURNS * TAU)
		var far := lerpf(SPIRAL_CORE, radius, t)
		outer.append(middle + ray * far)
		inner.append(middle + ray * maxf(far - pitch * SPIRAL_BAND, 0.0))
	inner.reverse()
	outer.append_array(inner)
	return DangerShape.traced([outer], middle)


## 밑동에서 끝으로 갈수록 좁아지는 뿔
static func horn(from: Vector2, to: Vector2, half_width: float) -> DangerShape:
	var side := from.direction_to(to).orthogonal() * half_width
	return DangerShape.traced([PackedVector2Array([from + side, to, from - side])], from)


## 무기의 연출. to는 찌르는 무기의 끝. is_blue면 레플리카를 쓴 뒤라 푸른빛이 섞인다.
static func show(effects: Effects, id: String, from: Vector2, way: Vector2, size: float, is_blue: bool, to := Vector2.INF, tint := Color.WHITE) -> void:
	_play(effects, "arm_" + id + ("_blue" if is_blue else ""), id, from, way, size, to, tint)


## 휘두르는 사람의 그림에 무기가 없을 때, 검은 무기를 잠깐 보여 준다. 채찍은 자국만으로 보인다.
static func hold(effects: Effects, id: String, from: Vector2, way: Vector2, size: float, tint := Color.WHITE) -> void:
	if id != "chain":
		_play(effects, "arm_hold_" + id, id, from, way, size, Vector2.INF, tint)


## 무기에 맞은 자리의 섬광
static func burst(effects: Effects, at: Vector2, is_blue: bool, tint := Color.WHITE) -> void:
	effects.play("arm_hit" + ("_blue" if is_blue else ""), at + CHEST, randf_range(-0.35, 0.35), 1.0, false, randf() < 0.5, tint)


static func _play(effects: Effects, sheet: String, id: String, from: Vector2, way: Vector2, size: float, to: Vector2, tint: Color) -> void:
	if CIRCLES.has(id):
		effects.play(sheet, center(id, from, way, size), way.angle(), size, false, way.x < 0.0, tint)
	elif LINES.has(id):
		var end: Vector2 = to if to.is_finite() else from + way * LINES[id][0] * size
		effects.play(sheet, from.lerp(end, 0.5), way.angle(), from.distance_to(end) / DRAWN[id], false, way.x < 0.0, tint)
	else:
		effects.play(sheet, from, way.angle(), size, false, way.x < 0.0, tint)

class_name DangerShape
extends RefCounted
## 칸이나 원이 아닌 공격 자리의 모양. 윤곽선 여러 개로 이루어지고, 홀수 번 둘러싸인 곳이 맞는 곳이다.

const STEPS := 12 ## 안쪽이 차오르는 그림을 몇 단계로 끊어 그릴지
const CIRCLE_POINTS := 40

var kind := "other" ## arc, line. 나머지는 other

var _outline: Array[PackedVector2Array] = []
var _seed: Array[PackedVector2Array] = [] ## 차오르기 시작할 때의 윤곽선. _outline과 점의 수가 같다.
var _rim: Array[Rect2] = []
var _bounds: Array[Rect2] = [] ## 윤곽선마다 둘러싼 네모. has()가 먼 자리를 빨리 거른다.
var _rows := {} ## 단계 -> 그 단계를 채우는 가로줄들


## 부채꼴. half_angle은 라디안.
static func arc(center: Vector2, direction: Vector2, radius: float, half_angle: float) -> DangerShape:
	var points := PackedVector2Array([center])
	for i in 17:
		points.append(center + direction.rotated(half_angle * (i / 8.0 - 1.0)) * radius)
	return _make([points], [_repeat(center, points.size())], "arc")


## 두 점을 잇는 띠
static func line(from: Vector2, to: Vector2, half_width: float) -> DangerShape:
	var side := from.direction_to(to).orthogonal() * half_width
	return _make([PackedVector2Array([from + side, to + side, to - side, from - side])], [PackedVector2Array([from, to, to, from])], "line")


static func circle(center: Vector2, radius: float) -> DangerShape:
	return _make([_circle(center, radius)], [_repeat(center, CIRCLE_POINTS)])


static func ring(center: Vector2, inner: float, outer: float) -> DangerShape:
	return _make([_circle(center, outer), _circle(center, inner)], [_circle(center, inner), _circle(center, inner)])


## rect 안에서 원만 빼고 모두
static func outside(rect: Rect2, center: Vector2, radius: float) -> DangerShape:
	var border := PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])
	var far := PackedVector2Array()
	for i in CIRCLE_POINTS:
		far.append((center + Vector2.from_angle(TAU * i / CIRCLE_POINTS) * rect.size.length()).clamp(rect.position, rect.end))
	return _make([border, _circle(center, radius)], [border, far])


## 이미 있는 윤곽선 그대로. center에서부터 차오른다.
static func traced(outline: Array[PackedVector2Array], center: Vector2) -> DangerShape:
	var from: Array[PackedVector2Array] = []
	for points in outline:
		from.append(_repeat(center, points.size()))
	return _make(outline, from)


## 위아래로 뻗은 lanes만 빼고 rect 전체. 가운데 줄에서 위아래로 차올라, 차오르는 동안에도 빈 길이 그대로 보인다.
static func between(rect: Rect2, lanes: Array[Rect2]) -> DangerShape:
	var outline: Array[PackedVector2Array] = []
	var from: Array[PackedVector2Array] = []
	var middle := rect.get_center().y
	for box: Rect2 in [rect] + lanes:
		outline.append(PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]))
		from.append(PackedVector2Array([Vector2(box.position.x, middle), Vector2(box.end.x, middle), Vector2(box.end.x, middle), Vector2(box.position.x, middle)]))
	return _make(outline, from)


## rect에서 원 여럿만 빼고 모두. 가운데 줄에서 위아래로 차오른다.
static func spared(rect: Rect2, centers: Array, radius: float) -> DangerShape:
	var middle := rect.get_center().y
	var outline: Array[PackedVector2Array] = [PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])]
	for center: Vector2 in centers:
		outline.append(_circle(center, radius))
	var from: Array[PackedVector2Array] = []
	for points in outline:
		var flat := PackedVector2Array()
		for point in points:
			flat.append(Vector2(point.x, middle))
		from.append(flat)
	return _make(outline, from)


## 가로로 뻗은 줄 여럿. start쪽 끝에서부터 차오른다.
static func lanes(rects: Array[Rect2], start: float) -> DangerShape:
	var outline: Array[PackedVector2Array] = []
	var from: Array[PackedVector2Array] = []
	for box in rects:
		outline.append(PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]))
		from.append(PackedVector2Array([Vector2(start, box.position.y), Vector2(start, box.position.y), Vector2(start, box.end.y), Vector2(start, box.end.y)]))
	return _make(outline, from)


## 윤곽선 하나와, 그것이 차오르기 시작할 때의 윤곽선. 두 줄의 점의 수가 같아야 한다.
static func formed(points: PackedVector2Array, from: PackedVector2Array) -> DangerShape:
	return _make([points], [from])


static func _make(outline: Array[PackedVector2Array], from: Array[PackedVector2Array], kind := "other") -> DangerShape:
	var shape := DangerShape.new()
	shape.kind = kind
	shape._outline = outline
	shape._seed = from
	return shape


static func _circle(center: Vector2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in CIRCLE_POINTS:
		points.append(center + Vector2.from_angle(TAU * i / CIRCLE_POINTS) * radius)
	return points


static func _repeat(point: Vector2, count: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	points.resize(count)
	points.fill(point)
	return points


## 다인전에서 보낼 수 있게 적는다.
func pack() -> Array:
	return [kind, _outline, _seed]


static func unpack(data: Array) -> DangerShape:
	var outline: Array[PackedVector2Array] = []
	var from: Array[PackedVector2Array] = []
	outline.assign(data[1])
	from.assign(data[2])
	return _make(outline, from, data[0])


func has(at: Vector2) -> bool:
	if _bounds.is_empty():
		for points in _outline:
			_bounds.append(_bound(points))
	var inside := false
	for i in _outline.size():
		if _bounds[i].has_point(at) and Geometry2D.is_point_in_polygon(at, _outline[i]):
			inside = not inside
	return inside


static func _bound(points: PackedVector2Array) -> Rect2:
	if points.is_empty():
		return Rect2()
	var box := Rect2(points[0], Vector2.ZERO)
	for point in points:
		box = box.expand(point)
	return box.grow(1.0)


## progress(0~1)만큼 차오른 모양을 도트 한 줄 높이의 사각형들로 나눈다.
func rows(progress := 1.0) -> Array[Rect2]:
	var step := roundi(clampf(progress, 0.0, 1.0) * STEPS)
	if not _rows.has(step):
		_rows[step] = _scan(step / float(STEPS))
	return _rows[step]


## 다 찬 모양의 가장자리만 도트 한 칸 굵기로 나눈다.
func rim() -> Array[Rect2]:
	if not _rim.is_empty():
		return _rim
	var lines := {} ## y -> 그 줄의 사각형들
	for row in rows():
		lines.get_or_add(int(row.position.y), []).append(row)
	for row in rows():
		_rim.append(Rect2(row.position, Vector2.ONE))
		_rim.append(Rect2(row.end - Vector2.ONE, Vector2.ONE))
		for side: int in [-1, 1]: # 위아래 줄이 덮지 않은 만큼
			var x := row.position.x
			for other: Rect2 in lines.get(int(row.position.y) + side, []):
				if other.end.x <= x or other.position.x >= row.end.x:
					continue
				if other.position.x > x:
					_rim.append(Rect2(x, row.position.y, other.position.x - x, 1))
				x = other.end.x
			if x < row.end.x:
				_rim.append(Rect2(x, row.position.y, row.end.x - x, 1))
	return _rim


func _scan(grown: float) -> Array[Rect2]:
	var crossings := {} ## y -> 그 줄에서 윤곽선과 만나는 x들
	for i in _outline.size():
		var count := _outline[i].size()
		for j in count:
			var a := _seed[i][j].lerp(_outline[i][j], grown)
			var b := _seed[i][(j + 1) % count].lerp(_outline[i][(j + 1) % count], grown)
			if a.y > b.y:
				var swap := a
				a = b
				b = swap
			for y in range(ceili(a.y - 0.5), ceili(b.y - 0.5)):
				var x := a.x + (y + 0.5 - a.y) * (b.x - a.x) / (b.y - a.y)
				if crossings.has(y):
					crossings[y].append(x)
				else:
					crossings[y] = [x]
	var list: Array[Rect2] = []
	for y: int in crossings:
		var xs: Array = crossings[y]
		xs.sort()
		for i in range(0, xs.size() - 1, 2):
			var left := roundf(xs[i])
			var width := roundf(xs[i + 1]) - left
			if width > 0.0:
				list.append(Rect2(left, y, width, 1))
	return list

class_name DiceCube
## 눈이 찍힌 정육면체 주사위를 원하는 각도로 그린다.

## 눈 -> 그 면이 향하는 쪽. 마주 보는 두 면의 합은 7.
const NORMALS := {
	1: Vector3.BACK, 6: Vector3.FORWARD, 2: Vector3.RIGHT, 5: Vector3.LEFT, 3: Vector3.UP, 4: Vector3.DOWN,
}
const PIPS := {
	1: [Vector2(0, 0)],
	2: [Vector2(-1, -1), Vector2(1, 1)],
	3: [Vector2(-1, -1), Vector2(0, 0), Vector2(1, 1)],
	4: [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)],
	5: [Vector2(-1, -1), Vector2(1, -1), Vector2(0, 0), Vector2(-1, 1), Vector2(1, 1)],
	6: [Vector2(-1, -1), Vector2(-1, 0), Vector2(-1, 1), Vector2(1, -1), Vector2(1, 0), Vector2(1, 1)],
}
const TILT := Vector3(0.32, -0.32, 0.0) ## 멈췄을 때 윗면과 옆면이 조금 보이는 각도
const PIP_AT := 0.27 ## 면 가운데에서 눈까지의 거리(한 변이 1일 때)
const PIP_SIZE := 0.1


## value가 앞을 보고 멈춘 자세에서 axis를 축으로 angle만큼 돌린 자세
static func pose(value: int, axis: Vector3, angle: float) -> Basis:
	return Basis.from_euler(TILT) * Basis(axis, angle) * _facing(value)


static func _facing(value: int) -> Basis:
	var normal: Vector3 = NORMALS[value]
	if normal == Vector3.BACK:
		return Basis.IDENTITY
	if normal == Vector3.FORWARD:
		return Basis(Vector3.UP, PI)
	return Basis(normal.cross(Vector3.BACK).normalized(), PI / 2)


static func draw(canvas: CanvasItem, at: Vector2, side: float, basis: Basis, color: Color) -> void:
	for value: int in NORMALS:
		var normal: Vector3 = NORMALS[value]
		var toward := basis * normal
		if toward.z < 0.02:
			continue
		var right := Vector3.RIGHT if absf(normal.x) < 0.5 else Vector3.UP
		var up := normal.cross(right)
		var shade := color.darkened(clampf(0.5 - toward.z * 0.5 - toward.y * 0.12, 0.0, 0.6))
		canvas.draw_colored_polygon(_quad(at, side, basis, normal * 0.5, right * 0.5, up * 0.5), shade)
		var edge := _quad(at, side, basis, normal * 0.5, right * 0.5, up * 0.5)
		edge.append(edge[0])
		canvas.draw_polyline(edge, color.darkened(0.72), 1.0)
		for pip: Vector2 in PIPS[value]:
			var size := PIP_SIZE * (1.6 if value == 1 else 1.0)
			var middle := normal * 0.5 + (right * pip.x + up * pip.y) * PIP_AT
			canvas.draw_colored_polygon(_quad(at, side, basis, middle, right * size, up * size), color.darkened(0.85))


static func _quad(at: Vector2, side: float, basis: Basis, middle: Vector3, u: Vector3, v: Vector3) -> PackedVector2Array:
	var points := PackedVector2Array()
	for corner: Vector3 in [middle - u - v, middle + u - v, middle + u + v, middle - u + v]:
		var p := basis * corner * side
		points.append(at + Vector2(p.x, -p.y))
	return points

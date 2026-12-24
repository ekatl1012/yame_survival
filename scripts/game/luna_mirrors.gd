class_name LunaMirrors
extends Node2D
## 보스 루나가 세우는 거울: 오염된 거울이 떠 있는 자리와, 공허의 시련에서 바닥에 서는 큰 거울 셋.
## 큰 거울 뒤의 그림자에서는 메두사의 눈이 막힌다.

const STAND := preload("res://assets/sprites/luna_mirror.png") ## 보통 때와 눈이 비쳤을 때
const STAND_CELL := Vector2(44, 74)
const SMALL := preload("res://assets/sprites/luna_mirror_small.png") ## 보통 때와 빛나기 직전
const SMALL_CELL := Vector2(22, 30)
const HALF := 19.0 ## 거울이 가리는 폭의 절반
const DEPTH := 64.0 ## 거울 뒤로 가려지는 길이
const RISE := 0.25 ## 솟아나는 시간(초)

var spots: Array[Vector2] = [] ## 큰 거울이 서는 자리
var is_shining := false ## 눈이 비치고 있다.

var _broken: Array[Vector2] = []
var _smalls: Array[Dictionary] = [] ## {at, left, total}
var _age := 0.0


func _init() -> void:
	z_index = -4


func _process(delta: float) -> void:
	_age += delta
	for mirror in _smalls:
		mirror.left -= delta
	_smalls = _smalls.filter(func(mirror): return mirror.left > 0.0)
	queue_redraw()


## 바닥에 거울을 다시 셋으로 채운다.
func fill() -> void:
	_broken.clear()
	_age = 0.0


func standing() -> Array[Vector2]:
	return spots.filter(func(at): return at not in _broken)


func shatter(at: Vector2) -> void:
	_broken.append(at)


func show_small(at: Vector2, time: float) -> void:
	_smalls.append({"at": at, "left": time, "total": time})


func clear_small() -> void:
	_smalls.clear()


## eye에서 볼 때 거울 뒤로 가려지는 자리
func shadow(at: Vector2, eye: Vector2) -> PackedVector2Array:
	var way := eye.direction_to(at)
	var side := way.orthogonal()
	return PackedVector2Array([at + side * HALF, at + way * DEPTH + side * HALF * 1.25, at + way * DEPTH - side * HALF * 1.25, at - side * HALF])


func _draw() -> void:
	var rise := clampf(_age / RISE, 0.0, 1.0)
	for at in standing():
		var seen := roundf(STAND_CELL.y * rise)
		draw_texture_rect_region(STAND, Rect2((at + Vector2(-STAND_CELL.x / 2.0, 4.0 - seen)).round(), Vector2(STAND_CELL.x, seen)), Rect2(STAND_CELL.x if is_shining else 0.0, 0, STAND_CELL.x, seen))
	for mirror in _smalls:
		var part: float = 1.0 - mirror.left / mirror.total
		var grown := minf(part * 5.0, 1.0)
		var size := Vector2(roundf(SMALL_CELL.x * grown), SMALL_CELL.y)
		draw_texture_rect_region(SMALL, Rect2((mirror.at + Vector2(-size.x / 2.0, -SMALL_CELL.y / 2.0 - 8.0)).round(), size), Rect2(SMALL_CELL.x if part > 0.8 else 0.0, 0, SMALL_CELL.x, SMALL_CELL.y))

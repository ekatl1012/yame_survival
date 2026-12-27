class_name Backdrop
extends Node2D
## 테마 배경의 공통 부분. 끝없는 거리에서는 BLOCK 크기마다 같은 자리에 되풀이된다.
## 서 있는 구조물(bases에 적힌 것)은 여기서 그리지 않고, Scenery가 캐릭터들 사이에 세워 앞뒤를 가리고 길을 막는다.
## 납작한 것과 바닥의 빛, 보스전 무대의 벽만 스스로 그린다. 무대의 벽 앞에 놓인 것(on_stage)도 Scenery가 세운다.

const BLOCK := 384.0

var sheet: Texture2D ## 구조물 그림. 한 줄에 종류마다 한 칸
var cell := Vector2.ZERO ## 구조물 그림 한 칸의 크기
var layout: Array = [] ## 한 구역에 놓인 것들. [그림 번호, 발의 위치]
var toughness := {} ## 구조물의 종류 -> 이만큼 다치면 부서진다. 없으면 부서지지 않는다.
var irons: Array[int] = [] ## 철제 구조물의 종류. 시로가네 린은 한 번에 부수고, 그냥 지나다닌다.
var broken := {} ## 부서진 것들의 이름(key). Scenery가 채운다.
var bases := {} ## 서 있는 구조물의 종류 -> 지나갈 수 없는 밑동(발의 위치에서 잰 Rect2)들. 비어 있으면 가리기만 한다.


## 끝없는 거리인지. 거짓이면 보스전의 무대라서 on_stage의 것만 선다.
func has_streets() -> bool:
	return visible


## 그 구역에 서 있는 것들. [종류, 발의 위치]. 셋째로 무엇이든 적으면 가리기만 하고 길은 막지 않는다.
func standing(block: Vector2i) -> Array[Array]:
	var list: Array[Array] = []
	for prop: Array in layout:
		if bases.has(prop[0]):
			list.append([prop[0], Vector2(block) * BLOCK + prop[1]])
	return list


## 보스전의 무대에 서 있는 것들. [종류, 발의 위치]
func on_stage() -> Array[Array]:
	return []


## 그 구역에 지금 세울 것들
func raised(block: Vector2i) -> Array[Array]:
	if has_streets():
		return standing(block)
	return on_stage().filter(func(prop): return Vector2i((prop[1] / BLOCK).floor()) == block)


## 무대 위쪽 벽 앞에 늘어놓는다. edge는 [종류, 가로 자리(비율)]들
static func along_wall(edge: Array, area: Rect2, down := 10.0) -> Array[Array]:
	var list: Array[Array] = []
	for prop: Array in edge:
		list.append([prop[0], (area.position + Vector2(area.size.x * prop[1], down)).round()])
	return list


## 발의 위치가 원점인 [param on]에 구조물을 그린다. at은 그 구조물이 선 자리
func paint(on: CanvasItem, kind: int, _at: Vector2) -> void:
	if sheet == null: # 테마가 바뀌어 그림을 놓았는데, 치워지는 중인 구조물이 한 번 더 그려질 때
		return
	on.draw_texture_rect_region(sheet, Rect2((-Vector2(cell.x / 2.0, cell.y - 4.0)).round(), cell), Rect2(Vector2(kind * cell.x, 0), cell))


## 구조물 하나의 이름. 저장하고 다인전에서 주고받는다.
static func key(kind: int, at: Vector2) -> Vector3i:
	return Vector3i(roundi(at.x), roundi(at.y), kind)


func is_broken(kind: int, at: Vector2) -> bool:
	return broken.has(key(kind, at))


## 그 구조물이 부서질 때 함께 떨어지는 것들의 이름
func hangs_on(_kind: int, _at: Vector2) -> Array[Vector3i]:
	return []


## 매 프레임 다시 그려야 하는지
func is_lively(_kind: int) -> bool:
	return false


## 발의 위치에서 잰, 그림이 차지하는 자리. 뒤에 누가 가려졌는지 볼 때 쓴다.
func look_rect(kind: int) -> Rect2:
	var used := Rect2(sheet.get_image().get_region(Rect2i(Vector2(kind * cell.x, 0), cell)).get_used_rect())
	return Rect2(used.position - Vector2(cell.x / 2.0, cell.y - 4.0), used.size)


## 밑동: 발의 위치에서 가로로 shift만큼 비켜난, 폭 wide와 깊이 deep의 자리
static func base(wide: float, deep: float, shift := 0.0) -> Rect2:
	return Rect2(shift - wide / 2.0, -deep, wide, deep)

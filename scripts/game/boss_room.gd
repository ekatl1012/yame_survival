class_name BossRoom
extends Node2D
## 거미집 테마의 보스전에서 거미집을 대신하는 방. 모두 장식이라 길을 막지 않는다.
## 발렌치나는 붉은 방(무늬가 새겨진 기둥, 술 장식장, 벽에 걸린 무기, 안락의자),
## 뤼엔은 잿빛 홀(안개 낀 도시가 보이는 높은 창, 창살문, 검은 기둥, 먹 가시 더미)에서 싸운다.

const CELL := Vector2(96, 80) ## 가구 그림 한 칸
const SIDE := 96.0 ## 벽이 무대의 양옆으로 더 이어지는 길이
## 보스마다 방 하나. props는 무대 위쪽 가장자리에 놓인 것들이다. [그림 번호, 무대에서의 가로 자리(비율)]
const ROOMS := {
	"valentina": {
		floor = preload("res://assets/sprites/red_room.png"),
		wall = preload("res://assets/sprites/red_room_wall.png"),
		furniture = preload("res://assets/sprites/red_room_props.png"),
		props = [[0, 0.05], [2, 0.2], [3, 0.8], [1, 0.95]],
	},
	"ruen": {
		floor = preload("res://assets/sprites/hall.png"),
		wall = preload("res://assets/sprites/hall_wall.png"),
		furniture = preload("res://assets/sprites/hall_props.png"),
		props = [[0, 0.05], [1, 0.24], [2, 0.76], [3, 0.95]],
	},
}

var _area := Rect2()
var _room := {}


func _init() -> void:
	z_index = -4
	visible = false


## 보스 [param kind]의 방을 무대 [param area]의 뒤에 세운다. 방이 없는 보스면 숨긴다.
func show_room(kind: String, area: Rect2) -> void:
	_room = ROOMS.get(kind, {})
	visible = not _room.is_empty()
	_area = area
	queue_redraw()


func _draw() -> void:
	if _room.is_empty() or not _area.has_area():
		return
	var wall: Texture2D = _room.wall
	var size := wall.get_size()
	var width := _area.size.x + SIDE * 2.0
	draw_texture_rect_region(wall, Rect2(_area.position - Vector2(SIDE, size.y), Vector2(width, size.y)), Rect2(Vector2.ZERO, Vector2(width, size.y)))
	for prop: Array in _room.props:
		var at := _area.position + Vector2(_area.size.x * prop[1], 10)
		draw_texture_rect_region(_room.furniture, Rect2((at - Vector2(CELL.x / 2.0, CELL.y - 4.0)).round(), CELL), Rect2(Vector2(prop[0] * CELL.x, 0), CELL))

class_name BossRoom
extends Backdrop
## 보스전에서 테마의 배경을 대신하는 방. 벽 앞의 가구는 Scenery가 세우고, 부서진다.
## 발렌치나는 붉은 방(무늬가 새겨진 기둥, 술 장식장, 벽에 걸린 무기, 안락의자),
## 뤼엔은 잿빛 홀(안개 낀 도시가 보이는 높은 창, 창살문, 검은 기둥, 먹 가시 더미)에서 싸운다.
## 마티아스는 어두운 서고(양옆의 높은 서류 책장, 안쪽에 매달린 보라색 천의 기계와 그 위의 등)에서 싸운다.
## 칼리스토는 흰 창과 네모 기둥, 살로 만든 조각이 늘어선 잿빛 전시장에서 싸운다.
## 벡터와 다비는 폐창고(한쪽만 그을린 벽, 깨진 천창의 푸른 빛, 낡은 경고판, 새는 물)에서 싸운다.
## 세이렌::유키노는 달이 뜬 해협의 얕은 물에서 싸운다. 앞은 바다로 끊어진 낭떠러지, 나머지는 바위가 막는다.
## 성국의 루나는 둥근 천장이 있는 신전, 시에나이드와 도는 세계수의 밑동 앞 이끼 낀 석단에서 싸운다.
## 시샤는 흐린 첨탑이 보이는 항구의, 물에 잠긴 부두에서 싸운다.
## 레미엘은 붉은 초승달이 뜬 무너진 저택의 홀에서 싸운다.

const CELL := Vector2(96, 80) ## 가구 그림 한 칸
const DEEP := 8.0 ## 가구 밑동의 깊이
const SIDE := 96.0 ## 벽이 무대의 양옆으로 더 이어지는 길이
const RIPPLE_BEAT := 160 ## 물결이 한 칸 흐르는 데 걸리는 시간(ms)
const RIPPLE := Color("7d9acb")
## 성국의 신전. fires는 푸른 불이 타는 가구의 번호
const TEMPLE := {
	floor = "res://assets/sprites/temple.png",
	wall = "res://assets/sprites/temple_wall.png",
	furniture = "res://assets/sprites/temple_props.png",
	props = [[0, 0.04], [1, 0.19], [2, 0.34], [2, 0.66], [1, 0.81], [0, 0.96]],
	fires = [0],
	strong = [90.0, 60.0, 50.0, 200.0],
}
## 보스마다 방 하나. props는 무대 위쪽 가장자리에 놓인 것들이다. [그림 번호, 무대에서의 가로 자리(비율)] corner는 바닥의 오른쪽 위에 얹는 얼룩, ripples는 바닥을 천천히 흐르는 잔물결의 수,
## side는 벽이 양옆으로 더 이어지는 길이, around는 바닥 위에 얹는 그림(무대를 둘러싸는 물이나, 벽에서 드는 옅은 빛)이다. strong은 가구마다 부서지는 피해, irons는 철제 가구의 번호. rimmed면 붉은 바닥에 묻히지 않게 예고에 밝은 테두리를 두른다.
const ROOMS := {
	"valentina": {
		floor = "res://assets/sprites/red_room.png",
		wall = "res://assets/sprites/red_room_wall.png",
		furniture = "res://assets/sprites/red_room_props.png",
		props = [[0, 0.05], [2, 0.2], [3, 0.8], [1, 0.95]],
		strong = [60.0, 60.0, 30.0, 80.0],
	},
	"ruen": {
		floor = "res://assets/sprites/hall.png",
		wall = "res://assets/sprites/hall_wall.png",
		furniture = "res://assets/sprites/hall_props.png",
		props = [[0, 0.05], [1, 0.24], [2, 0.76], [3, 0.95]],
		strong = [40.0, 100.0, 60.0, 40.0],
		irons = [1],
	},
	"matthias": {
		floor = "res://assets/sprites/archive.png",
		wall = "res://assets/sprites/archive_wall.png",
		furniture = "res://assets/sprites/archive_props.png",
		props = [[0, 0.05], [2, 0.19], [1, 0.34], [3, 0.67], [2, 0.82], [0, 0.95]],
		strong = [120.0, 70.0, 20.0, 60.0],
		irons = [0, 3],
		around = "res://assets/sprites/archive_light.png",
	},
	"callisto": {
		floor = "res://assets/sprites/gallery.png",
		wall = "res://assets/sprites/gallery_wall.png",
		furniture = "res://assets/sprites/gallery_props.png",
		props = [[0, 0.06], [1, 0.25], [2, 0.76], [3, 0.93]],
		strong = [80.0, 30.0, 60.0, 120.0],
		irons = [1],
		around = "res://assets/sprites/gallery_light.png",
	},
	"luna": TEMPLE,
	"vector+dabi": {
		floor = "res://assets/sprites/warehouse.png",
		wall = "res://assets/sprites/warehouse_wall.png",
		furniture = "res://assets/sprites/warehouse_props.png",
		props = [[0, 0.06], [1, 0.27], [2, 0.74], [3, 0.94]],
		strong = [60.0, 80.0, 100.0, 30.0],
		irons = [1, 2],
		corner = "res://assets/sprites/warehouse_burn.png",
	},
	"sienaid+do": {
		floor = "res://assets/sprites/elven_floor.png",
		wall = "res://assets/sprites/elven_wall.png",
		felled = "res://assets/sprites/elven_wall_felled.png", ## 세계수가 부서졌을 때의 벽
		furniture = "res://assets/sprites/elven_room_props.png",
		props = [[2, 0.05], [0, 0.2], [1, 0.33], [1, 0.67], [0, 0.8], [3, 0.94]],
		strong = [70.0, 10.0, 15.0, 160.0],
	},
	"siren_yukino": {
		floor = "res://assets/sprites/strait.png",
		wall = "res://assets/sprites/strait_wall.png",
		furniture = "res://assets/sprites/strait_props.png",
		props = [[1, 0.05], [0, 0.19], [1, 0.34], [3, 0.5], [1, 0.67], [2, 0.82], [3, 0.95]],
		strong = [260.0, 220.0, 60.0, 120.0],
		ripples = 26,
		side = 320.0,
		around = "res://assets/sprites/strait_edge.png",
	},
	"riche": {
		floor = "res://assets/sprites/library.png",
		wall = "res://assets/sprites/library_wall.png",
		furniture = "res://assets/sprites/library_props.png",
		props = [[0, 0.08], [1, 0.3], [2, 0.7], [3, 0.92]],
		strong = [70.0, 20.0, 40.0, 80.0],
		corner = "res://assets/sprites/library_light.png",
	},
	"sisya": {
		floor = "res://assets/sprites/harbor.png",
		wall = "res://assets/sprites/harbor_wall.png",
		furniture = "res://assets/sprites/harbor_props.png",
		props = [[0, 0.05], [1, 0.2], [2, 0.35], [2, 0.68], [3, 0.82], [0, 0.95]],
		strong = [90.0, 60.0, 30.0, 70.0],
		irons = [1],
		ripples = 16,
	},
	"remiel": {
		floor = "res://assets/sprites/tsa_floor.png",
		wall = "res://assets/sprites/tsa_wall.png",
		furniture = "res://assets/sprites/tsa_room_props.png",
		props = [[0, 0.05], [1, 0.2], [0, 0.35], [0, 0.65], [2, 0.8], [3, 0.95]],
		strong = [60.0, 160.0, 80.0, 60.0],
		irons = [0, 2],
		rimmed = true,
	},
}

var _area := Rect2()
var _room := {}
var _wall: Texture2D ## 지금 방의 그림. 방을 나가면 놓아준다.
var _corner: Texture2D
var _around: Texture2D
var _beat := 0 ## 불꽃과 물결의 장면


func _init() -> void:
	z_index = -4
	visible = false


## 보스 [param kind]의 방을 무대 [param area]의 뒤에 세운다. 방이 없는 보스면 숨긴다.
func show_room(kind: String, area: Rect2, is_felled := false) -> void:
	_room = ROOMS.get(kind, {})
	visible = not _room.is_empty()
	_area = area
	sheet = _picture("furniture")
	_wall = _picture("felled" if is_felled and _room.has("felled") else "wall")
	_corner = _picture("corner")
	_around = _picture("around")
	queue_redraw()
	if not visible:
		return
	cell = CELL
	irons.assign(_room.get("irons", []))
	toughness.clear()
	bases.clear()
	for kind_of: int in _room.strong.size():
		var look := look_rect(kind_of)
		toughness[kind_of] = _room.strong[kind_of]
		bases[kind_of] = [base(look.size.x * 0.8, DEEP, look.get_center().x)]


## 지금 방의 그림. 그 방에 없는 것이면 null
func _picture(part: String) -> Texture2D:
	return load(_room[part]) if _room.has(part) else null


func has_streets() -> bool:
	return false


func on_stage() -> Array[Array]:
	return along_wall(_room.props, _area)


func is_lively(kind: int) -> bool:
	return kind in _room.get("fires", [])


func paint(on: CanvasItem, kind: int, at: Vector2) -> void:
	super(on, kind, at)
	if is_lively(kind):
		HolyLand.draw_flame(on, Vector2(0, -41), _beat)


func _process(_delta: float) -> void:
	if visible and _room.has("fires"):
		var beat := HolyLand.flame_beat()
		if beat != _beat:
			_beat = beat
			queue_redraw()
	if visible and _room.has("ripples"):
		var beat := int(Time.get_ticks_msec() / RIPPLE_BEAT)
		if beat != _beat:
			_beat = beat
			queue_redraw()


func _draw() -> void:
	if _room.is_empty() or not _area.has_area():
		return
	var size := _wall.get_size()
	var side: float = _room.get("side", SIDE)
	var width := _area.size.x + side * 2.0
	draw_texture_rect_region(_wall, Rect2(_area.position - Vector2(side, size.y), Vector2(width, size.y)), Rect2(Vector2.ZERO, Vector2(width, size.y)))
	if _corner:
		draw_texture(_corner, Vector2(_area.end.x - _corner.get_width(), _area.position.y))
	if _around:
		draw_texture(_around, _area.position - Vector2(side, 0))
	_draw_ripples(_room.get("ripples", 0))


## 잔물결: 옆으로 흐르면서 길어졌다가 사라진다. 예고가 묻히지 않도록 가늘고 옅게 그린다.
func _draw_ripples(count: int) -> void:
	for i in count:
		var beat := _beat + i * 11
		var age := beat % 40 / 40.0
		var seed_at := Vector2i(i * 7 + int(beat / 40.0) * 5, i * 13 + int(beat / 40.0) * 3)
		var width := roundf(4.0 + 18.0 * sin(age * PI))
		var at := (_area.position + Vector2(fposmod(seed_at.x * 0.618, 1.0) * (_area.size.x - 44.0) + age * 20.0, 12.0 + fposmod(seed_at.y * 0.755, 1.0) * (_area.size.y - 20.0))).round()
		var color := Color(RIPPLE, 0.45 * sin(age * PI))
		draw_rect(Rect2(at + Vector2(2, 0), Vector2(width - 4.0, 1)), color)
		draw_rect(Rect2(at + Vector2(0, 1), Vector2(2, 1)), color)
		draw_rect(Rect2(at + Vector2(width - 2.0, 1), Vector2(2, 1)), color)

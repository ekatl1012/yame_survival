class_name IronFloor
extends Node2D
## 린이 바닥에 남긴 철: 쇳조각, 철조망, 거미줄, 쇳가루 구름, 떨어진 철골. 플레이어의 린과 보스 린이 하나씩 가진다.

const LOOKS := 4
const SHARDS := preload("res://assets/sprites/iron_shard.png") ## 가로로 모양 넷, 아랫줄은 붉은 테두리를 두른 보스의 것
const SHARD_SIZE := Vector2(18, 18)
const GIRDER := preload("res://assets/sprites/iron_girder_fallen.png")
const RIM := Color("10121c")
const WIRE := Color("aab4c8")
const LIGHT := Color("f0f4ff")
const BAND := Color("8e98b0")
const DUST: Array[Color] = [Color("2c3040"), Color("596074"), Color("9aa4b8"), Color("e8ecf8")]

var is_foe := false
var shards: Array[Dictionary] = [] ## {at, look}
var wires: Array[PackedVector2Array] = [] ## 두 점씩
var webs: Array[Dictionary] = [] ## {at, turn, rings, spokes, left}
var clouds: Array[Dictionary] = [] ## {at, radius, left}
var girders: Array[Dictionary] = [] ## {from, to, left}

var _time := 0.0
var _drawn := false


func _init(foe := false) -> void:
	is_foe = foe
	top_level = true
	z_as_relative = false
	z_index = -4


func _process(delta: float) -> void:
	_time += delta
	for web in webs:
		web.left -= delta
	webs = webs.filter(func(web): return web.left > 0.0)
	var busy := not (shards.is_empty() and wires.is_empty() and webs.is_empty() and clouds.is_empty() and girders.is_empty())
	if busy or _drawn:
		queue_redraw()
	_drawn = busy


func _draw() -> void:
	for cloud in clouds:
		_draw_cloud(cloud)
	for web in webs:
		_draw_web(web)
	for wire in wires:
		draw_wire(self, wire[0], wire[1])
	for i in shards.size():
		var shard := shards[i]
		var spot: Vector2 = shard.at.round()
		if shard.get("left", 9.0) < 2.0 and fmod(_time, 0.3) < 0.12: # 곧 사라진다.
			continue
		draw_texture_rect_region(SHARDS, Rect2(spot - Vector2(9, 12), SHARD_SIZE), Rect2(Vector2(shard.look, int(is_foe)) * SHARD_SIZE, SHARD_SIZE))
		if fmod(_time + i * 0.37, 1.1) < 0.18: # 어두운 바닥에서도 보이게 반짝인다.
			draw_rect(Rect2(spot + Vector2(-2, -7), Vector2(5, 1)), LIGHT)
			draw_rect(Rect2(spot + Vector2(0, -9), Vector2(1, 5)), LIGHT)
	for girder in girders:
		_draw_girder(girder)


## 가시가 돋은 철사
static func draw_wire(on: CanvasItem, from: Vector2, to: Vector2) -> void:
	on.draw_line(from.round(), to.round(), RIM, 3.0)
	on.draw_line(from.round(), to.round(), WIRE, 1.0)
	var way := from.direction_to(to)
	var side := way.orthogonal()
	for i in range(1, int(from.distance_to(to) / 9.0)):
		var at := from + way * i * 9.0
		var thorn := (side * (1.0 if i % 2 == 0 else -1.0) + way * 0.5) * 3.0
		on.draw_line((at - thorn).round(), (at + thorn).round(), LIGHT if i % 3 == 0 else WIRE, 1.0)


## 고리를 이은 사슬
static func draw_chain(on: CanvasItem, from: Vector2, to: Vector2, is_band := false) -> void:
	var way := from.direction_to(to)
	if is_band:
		_draw_band(on, from, to)
		return
	for i in range(0, int(from.distance_to(to) / 5.0)):
		var at := (from + way * i * 5.0).round()
		if i % 2 == 0:
			on.draw_rect(Rect2(at - Vector2(3, 3), Vector2(6, 6)), RIM)
			on.draw_rect(Rect2(at - Vector2(2, 2), Vector2(4, 4)), WIRE)
			on.draw_rect(Rect2(at - Vector2(1, 1), Vector2(2, 2)), RIM)
		else:
			on.draw_line((at - way * 3.0).round(), (at + way * 3.0).round(), RIM, 3.0)
			on.draw_line((at - way * 3.0).round(), (at + way * 3.0).round(), LIGHT, 1.0)


## 쇠실로 짠 납작한 포박대. 가운데가 살짝 물결친다.
static func _draw_band(on: CanvasItem, from: Vector2, to: Vector2) -> void:
	var side := from.direction_to(to).orthogonal()
	var steps := maxi(int(from.distance_to(to) / 4.0), 2)
	var line := PackedVector2Array()
	for i in steps + 1:
		var part := float(i) / steps
		line.append((from.lerp(to, part) + side * sin(part * TAU * 1.5) * 4.0 * sin(part * PI)).round())
	on.draw_polyline(line, RIM, 7.0)
	on.draw_polyline(line, BAND, 5.0)
	for i in range(1, steps, 2): # 짜인 결
		on.draw_line(line[i] - side * 2.0, line[i + 1] + side * 2.0, DUST[1], 1.0)
	on.draw_polyline(line, LIGHT, 1.0)


func _draw_cloud(cloud: Dictionary) -> void:
	var fade := clampf(cloud.left, 0.0, 1.0)
	for i in 90:
		var turn := i * 2.399 + _time * (0.5 + i % 3 * 0.25)
		var reach: float = sqrt((i + 0.5) / 90.0) * cloud.radius
		var spot: Vector2 = cloud.at + Vector2.from_angle(turn) * reach * Vector2(1, 0.9) + Vector2(0, -3.0 * sin(_time * 3.0 + i))
		var color := DUST[(i + int(_time * 6.0)) % 4]
		draw_rect(Rect2(spot.round(), Vector2.ONE * (3.0 if i % 4 == 0 else 2.0)), Color(color, fade))


func _draw_web(web: Dictionary) -> void:
	for i in int(web.spokes):
		var way := Vector2.from_angle(web.turn + TAU * i / web.spokes)
		draw_wire(self, web.at + way * web.rings[0], web.at + way * web.rings[-1])
		var next := Vector2.from_angle(web.turn + TAU * (i + 1) / web.spokes)
		for ring: float in web.rings:
			var middle: Vector2 = web.at + (way + next).normalized() * ring * 0.97
			draw_wire(self, web.at + way * ring, middle)
			draw_wire(self, middle, web.at + next * ring)


func _draw_girder(girder: Dictionary) -> void:
	var way: Vector2 = girder.from.direction_to(girder.to)
	var length: float = girder.from.distance_to(girder.to)
	draw_set_transform(girder.from.lerp(girder.to, 0.5).round(), way.angle())
	var size := GIRDER.get_size()
	draw_texture_rect_region(GIRDER, Rect2(-length / 2.0, -size.y / 2.0, length, size.y), Rect2((size.x - length) / 2.0, 0, length, size.y), Color(1, 1, 1, clampf(girder.left * 3.0, 0.0, 1.0)))
	draw_set_transform(Vector2.ZERO)

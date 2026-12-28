class_name SeaFloor
extends Node2D
## 이천혜가 바닥에 펼친 바다. 겹친 자리는 하나로 이어지고, 아무도 막지 않는다. 플레이어와 보스가 하나씩 가진다.

const DEEP := Color("1a3364") ## 내 바다
const EDGE := Color("a8ccf4")
const FOE_DEEP := Color("101c3c") ## 보스의 바다
const FOE_EDGE := Color("7088c0")
const RIPPLE := Color("5c8cd0")
const FOE_RIPPLE := Color("3c5490")
const GROW := 0.25 ## 번지는 시간(초)
const FADE := 0.9 ## 마르는 시간(초)
const FOREVER := 1.0e6

static var _discs := {} ## 반지름 -> 물의 모양

var is_foe := false
var patches: Array = [] ## [자리, 반지름, 생긴 때, 마르는 때]
var clock := 0.0 ## 이 바다의 시계. 다인전에서는 방장의 것이 온다.

var _was_drawn := false


func _init(foe := false) -> void:
	is_foe = foe
	top_level = true
	z_as_relative = false
	z_index = -6 # 예고와 몸보다 아래


func add(at: Vector2, radius: float, time: float) -> void:
	patches.append([at.round(), radius, clock, clock + time])


func step(delta: float) -> void:
	clock += delta
	if patches.any(func(patch): return patch[3] <= clock):
		patches = patches.filter(func(patch): return patch[3] > clock)
	refresh()


func refresh() -> void:
	if not patches.is_empty() or _was_drawn:
		queue_redraw()
	_was_drawn = not patches.is_empty()


func covers(at: Vector2) -> bool:
	for patch: Array in patches:
		if at.distance_squared_to(patch[0]) <= patch[1] * patch[1]:
			return true
	return false


## at이 이미 물의 한가운데에 가까운지
func is_deep(at: Vector2, near: float) -> bool:
	return patches.any(func(patch): return at.distance_squared_to(patch[0]) <= near * near and patch[1] >= near)


## 모든 물이 곧 빠진다.
func drain() -> void:
	for patch in patches:
		patch[3] = minf(patch[3], clock + FADE)
	patches = patches.duplicate()


func clear() -> void:
	patches = []
	queue_redraw()


func _size(patch: Array) -> int:
	return roundi(patch[1] * clampf((clock - patch[2]) / GROW, 0.35, 1.0) * clampf((patch[3] - clock) / FADE, 0.0, 1.0))


## 거품 테두리를 모두 그린 뒤 물을 모두 그려서, 겹친 자리에는 테두리가 남지 않는다.
func _draw() -> void:
	var sizes := patches.map(_size)
	for layer: Array in [[2, FOE_EDGE if is_foe else EDGE], [0, FOE_DEEP if is_foe else DEEP]]:
		for i in patches.size():
			if sizes[i] > 3:
				var disc := _disc(sizes[i] + layer[0])
				draw_texture(disc, patches[i][0] - disc.get_size() / 2.0, layer[1])
	var color := FOE_RIPPLE if is_foe else RIPPLE
	for i in patches.size(): # 물마다 잔물결 하나. 제자리에서 길어졌다 짧아진다.
		var radius: int = sizes[i]
		if radius < 12:
			continue
		for turn in maxi(radius * radius / 700, 1):
			var seat := hash([patches[i][0], turn])
			var age := fposmod(clock * 0.45 + (seat % 97) / 97.0, 1.0)
			var long := roundf(minf(radius * 0.6, 14.0) * sin(age * PI))
			var at: Vector2 = (patches[i][0] + Vector2.from_angle(seat % 628 / 100.0) * radius * 0.62 * sqrt((seat / 7) % 100 / 100.0)).round()
			if long >= 3.0:
				draw_rect(Rect2(at + Vector2(-long / 2.0, 0).round(), Vector2(long, 1)), color)
				draw_rect(Rect2(at + Vector2(-long / 2.0 - 2.0, 1).round(), Vector2(2, 1)), color)
				draw_rect(Rect2(at + Vector2(long / 2.0, 1).round(), Vector2(2, 1)), color)


## 가장자리가 살짝 울퉁불퉁한 원. 흰색으로 만들어 두고 물들여 쓴다.
static func _disc(radius: int) -> ImageTexture:
	if not _discs.has(radius):
		var side := radius * 2 + 4
		var image := Image.create_empty(side, side, false, Image.FORMAT_RGBA8)
		var middle := Vector2.ONE * (side - 1) / 2.0
		for y in side:
			for x in side:
				var off := Vector2(x, y) - middle
				var turn := off.angle()
				if off.length() <= radius * (0.97 + 0.03 * sin(turn * 5.0 + 1.0) + 0.02 * sin(turn * 9.0)):
					image.set_pixel(x, y, Color.WHITE)
		_discs[radius] = ImageTexture.create_from_image(image)
	return _discs[radius]

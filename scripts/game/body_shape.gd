class_name BodyShape
extends RefCounted
## 체격에 맞춰 캐릭터의 겹 그림을 다시 만든다. 목 아래의 줄과 칸을 모든 겹에서 똑같이 빼거나 겹쳐서, 어떤 장비를 입어도 어긋나지 않는다.

enum Kind { BODY, HEAD, HAND } ## 몸을 따라 줄고 느는 것 / 머리와 함께 통째로 움직이는 것 / 손을 따라 움직이는 것

const CELL := Vector2i(36, 42)
const COLUMNS := 4
const ROWS := 3
const PAD := 8 ## 커진 몸이 들어가도록 칸의 둘레에 더하는 여백
const NECK := 21
const FOOT := 39
const HAND := 29 ## 손의 높이
const HANDS := [9, 26] ## 앞과 뒤에서 본 두 손의 자리
const HAND_SIDE := 17
## 줄(rows)과 칸(cols은 앞과 뒤, side는 옆)을 몇 번 그릴지. 적지 않은 것은 한 번
const SHAPES := {
	"child": {"rows": {24: 0, 27: 0, 31: 0, 32: 0, 34: 0, 35: 0}, "cols": {12: 0, 23: 0}, "side": {14: 0}},
	"slim": {"rows": {34: 2}, "cols": {12: 0, 14: 0, 21: 0, 23: 0}, "side": {14: 0, 18: 0}},
	"big": {"rows": {25: 2, 31: 2, 34: 2}, "cols": {13: 2, 15: 2, 20: 2, 22: 2}, "side": {14: 2, 17: 2}},
}

static var _made := {} ## [그림, 체격, 갈래] -> 다시 만든 그림


## 기본 체격보다 머리가 얼마나 높은지(도트)
static func grow(body: String) -> int:
	if not SHAPES.has(body):
		return 0
	var tall := 0
	for times: int in SHAPES[body].rows.values():
		tall += times - 1
	return tall


static func fit(texture: Texture2D, body: String, kind: Kind) -> Texture2D:
	if texture == null or not SHAPES.has(body):
		return texture
	var key := [texture, body, kind]
	if not _made.has(key):
		_made[key] = ImageTexture.create_from_image(_shape(texture.get_image(), body, kind))
	return _made[key]


static func _shape(from: Image, body: String, kind: Kind) -> Image:
	if from.is_compressed():
		from.decompress()
	from.convert(Image.FORMAT_RGBA8)
	var cell := Vector2i(from.get_width() / COLUMNS, from.get_height() / ROWS)
	var room := cell + Vector2i.ONE * PAD * 2
	var corner := (cell - CELL) / 2 ## 칸 안에서 본래의 칸이 시작하는 자리
	var to := Image.create_empty(room.x * COLUMNS, room.y * ROWS, false, Image.FORMAT_RGBA8)
	var up := grow(body)
	for row in ROWS:
		var columns: Dictionary = SHAPES[body].side if row == HeroSprite.ROW_SIDE else SHAPES[body].cols
		var xs := _spread(columns, -corner.x, cell.x - corner.x)
		var shift := floori((xs.size() - cell.x) / 2.0)
		for column in COLUMNS:
			var spot := Vector2i(column, row)
			var at := spot * cell
			var out := spot * room + Vector2i.ONE * PAD
			match kind:
				Kind.HEAD:
					to.blit_rect(from, Rect2i(at, cell), out + Vector2i(0, -up))
				Kind.HAND:
					_move_hand(from, to, Rect2i(at, cell), out + Vector2i(0, _hand_drop(body)), corner.x, xs, shift, row == HeroSprite.ROW_SIDE)
				Kind.BODY:
					var neck := corner.y + NECK
					to.blit_rect(from, Rect2i(at, Vector2i(cell.x, neck)), out + Vector2i(0, -up))
					var belt := Image.create_empty(xs.size(), cell.y - neck, false, Image.FORMAT_RGBA8) ## 칸만 바꾼 몸
					for i in xs.size():
						belt.blit_rect(from, Rect2i(at + Vector2i(xs[i] + corner.x, neck), Vector2i(1, cell.y - neck)), Vector2i(i, 0))
					var ys := _spread(SHAPES[body].rows, NECK, cell.y - corner.y)
					for i in ys.size():
						to.blit_rect(belt, Rect2i(0, ys[i] - NECK, xs.size(), 1), out + Vector2i(-shift, neck - up + i))
	return to


static func _spread(times: Dictionary, from: int, to: int) -> Array[int]:
	var list: Array[int] = []
	for i in range(from, to):
		for time in times.get(i, 1):
			list.append(i)
	return list


## 손이 내려온 만큼(도트). 올라갔으면 음수
static func _hand_drop(body: String) -> int:
	var drop := -grow(body)
	for y: int in SHAPES[body].rows:
		if y <= HAND:
			drop += SHAPES[body].rows[y] - 1
	return drop


## 무기는 든 손을 따라 통째로 옮긴다. 양손에 하나씩 들었으면 따로 옮긴다.
static func _move_hand(from: Image, to: Image, cell: Rect2i, out: Vector2i, corner: int, xs: Array[int], shift: int, is_side: bool) -> void:
	var moved := func(x: int) -> int: return xs.find(x) - corner - shift - x
	if is_side:
		to.blit_rect(from, cell, out + Vector2i(moved.call(HAND_SIDE), 0))
		return
	var half := cell.size.x / 2
	var left := Rect2i(cell.position, Vector2i(half, cell.size.y))
	var right := Rect2i(cell.position + Vector2i(half, 0), left.size)
	var middle := from.get_region(Rect2i(cell.position + Vector2i(half - 1, 0), Vector2i(2, cell.size.y)))
	if middle.is_invisible():
		to.blit_rect(from, left, out + Vector2i(moved.call(HANDS[0]), 0))
		to.blit_rect(from, right, out + Vector2i(half + moved.call(HANDS[1]), 0))
		return
	var weight := func(part: Rect2i) -> int: return from.get_region(part).get_used_rect().size.x
	var hand: int = HANDS[0] if weight.call(left) > weight.call(right) else HANDS[1]
	to.blit_rect(from, cell, out + Vector2i(moved.call(hand), 0))

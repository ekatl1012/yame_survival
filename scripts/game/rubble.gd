class_name Rubble
extends Node2D
## 부서진 구조물. 구조물의 그림을 조각내어, 위에서부터 무너져 내린 뒤 납작한 잔해로 바닥에 남긴다.
## 새 그림을 쓰지 않으므로 재질과 색이 저절로 맞고 메모리도 늘지 않는다.

const PIECES := 40 ## 조각의 수는 이쯤이 되게 크기를 정한다.
const SMALLEST := 4.0
const GRAVITY := 620.0
const TIME := 1.1 ## 모두 가라앉기까지의 시간(초)
const LEFT_OVER := 0.55 ## 바닥에 남는 조각의 비율
const DUST := 9
const DUST_COLOR := Color("b8aea0")
const DIM := Color(0.72, 0.7, 0.72) ## 바닥에 깔린 조각은 조금 어둡다.
const FLAT := 0.6 ## 바닥에 누운 조각의 높이 비율
const ON_FLOOR := -6 ## 공격 예고보다 아래

var _sheet: Texture2D
var _bits: Array[Dictionary] = [] ## {part: 그림에서의 자리, at: 가운데, speed, ground: 멈출 높이, turn, spin, wait, stays}
var _age := 0.0
var _wide := 0.0
var _time := TIME


## look은 발의 위치에서 잰 그림의 자리, corner는 그림 한 칸의 왼쪽 위가 발의 위치에서 떨어진 정도
func _init(sheet: Texture2D, region: Rect2, corner: Vector2, look: Rect2, at: Vector2, is_settled := false, pieces := PIECES) -> void:
	_sheet = sheet
	position = at
	_wide = look.size.x
	_time = maxf(TIME, sqrt(maxf(-look.position.y, 0.0) * 2.0 / GRAVITY) + 0.5) # 아주 높은 것은 떨어지는 데 더 걸린다.
	var deep := maxf(8.0, _wide * 0.07)
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(at) # 다시 와도 잔해의 모양이 같다.
	var side := maxf(roundf(sqrt(look.get_area() / pieces)), SMALLEST)
	for y in ceili(look.size.y / side):
		for x in ceili(look.size.x / side):
			var spot := Rect2(look.position + Vector2(x, y) * side, Vector2(side, side)).intersection(look)
			if not spot.has_area():
				continue
			var middle := spot.get_center()
			var high := -middle.y / maxf(look.size.y, 1.0) # 0은 발밑, 1은 꼭대기
			_bits.append({"part": Rect2(region.position + spot.position - corner, spot.size), "at": middle, "wait": high * 0.18 + dice.randf() * 0.06,
				"speed": Vector2(middle.x / maxf(_wide, 1.0) * dice.randf_range(40, 150) + dice.randf_range(-24, 24), dice.randf_range(-110, -10) * (1.0 - high * 0.6)),
				"ground": dice.randf_range(-deep + 1.0, deep + 1.0), "turn": 0.0, "spin": dice.randf_range(-7, 7), "stays": dice.randf() < LEFT_OVER})
	if is_settled:
		while _age < _time:
			_step(1.0 / 30.0)
		_settle()


func _process(delta: float) -> void:
	_step(delta)
	if _age >= _time:
		_settle()
	queue_redraw()


func _step(delta: float) -> void:
	_age += delta
	for bit in _bits:
		if _age < bit.wait or bit.speed == Vector2.ZERO:
			continue
		bit.speed.y += GRAVITY * delta
		bit.at += bit.speed * delta
		bit.turn += bit.spin * delta
		if bit.at.y >= bit.ground and bit.speed.y > 0.0:
			bit.at.y = bit.ground
			bit.speed = Vector2(bit.speed.x * 0.4, -bit.speed.y * 0.28) if bit.speed.y > 90.0 else Vector2.ZERO # 한두 번 튄다.


## 가라앉은 뒤에는 바닥의 그림이 되어 더 움직이지 않는다.
func _settle() -> void:
	_bits = _bits.filter(func(bit): return bit.stays)
	for bit in _bits:
		bit.at.y = bit.ground
		bit.turn = snappedf(bit.turn, PI / 2.0)
	z_index = ON_FLOOR
	set_process(false)
	queue_redraw()


func _draw() -> void:
	var is_moving := is_processing() and _age < _time
	var fade := clampf((_time - _age) / 0.35, 0.0, 1.0)
	for bit in _bits:
		var lies: bool = not is_moving or bit.speed == Vector2.ZERO
		draw_set_transform(bit.at.round(), snappedf(bit.turn, PI / 8.0) if not lies else snappedf(bit.turn, PI / 2.0), Vector2.ONE)
		var size: Vector2 = bit.part.size * (Vector2(1.0, FLAT) if lies else Vector2.ONE)
		var tint := DIM if lies else Color.WHITE
		draw_texture_rect_region(_sheet, Rect2(-size / 2.0, size), bit.part, Color(tint, 1.0 if bit.stays else fade))
	draw_set_transform(Vector2.ZERO)
	if not is_moving:
		return
	for i in DUST: # 바닥에서 피어오르는 먼지
		var t := clampf(_age / 0.8 - i % 3 * 0.12, 0.0, 1.0)
		if t <= 0.0 or t >= 1.0:
			continue
		var puff := Vector2((i / (DUST - 1.0) - 0.5) * (_wide + 26.0 * t), -3.0 - sin(i * 2.3) * 4.0 - t * 12.0)
		var size := roundf(5.0 + t * 9.0)
		draw_rect(Rect2((puff - Vector2.ONE * size / 2.0).round(), Vector2(size, size - 2.0)), Color(DUST_COLOR, 0.42 * (1.0 - t)))

class_name DangerView
extends Node2D
## 공격 예고를 바닥에 붉게 그린다. 어둠 위에도 같은 것을 하나 더 그려서 시야 밖에서도 보이게 한다.

const RED := Color("e0332a")
const FLASH := Color("ffd9c2")
const RIM := Color("ffc4b4")
const BLUE := Color("58b4ff") ## 보스 시오미 요루의 잔상이 벨 자리의 테두리
const SAFE := Color("6fd46a")

var _danger: Danger
var _drawn := false ## 지난 프레임에 그린 것이 있다. 마지막에 한 번 지워야 한다.


func _init(danger: Danger) -> void:
	_danger = danger


func _process(_delta: float) -> void:
	var busy := _danger.is_busy()
	if busy or _drawn:
		queue_redraw()
	_drawn = busy


func _draw() -> void:
	for hand in _danger.moving:
		if hand.shape:
			_draw_rows(hand.shape.rows(), Color(RED, 0.35 if hand.warned else 0.7))
			if _is_rimmed():
				_draw_rows(hand.shape.rim(), Color(RIM, 0.8))
		else:
			if _is_rimmed():
				_draw_rows(DangerShape.circle(hand.center, hand.radius).rim(), Color(RIM, 0.8))
			_draw_disc(hand.center, hand.radius, Color(RED, 0.22))
			_draw_disc(hand.center, hand.radius - 2.0, Color(RED, 0.2))
	for zone in _danger.zones:
		_draw_zone(zone, 1.0 - zone.left / zone.total)
	for flash in _danger.flashes:
		for cell: Vector2i in flash.cells:
			draw_rect(Board.rect(cell), Color(FLASH, 0.75))
		if flash.shape:
			_draw_rows(flash.shape.rows(), Color(FLASH, 0.75))
		if flash.radius > 0.0:
			_draw_disc(flash.center, flash.radius, Color(FLASH, 0.75))


## 안쪽의 진한 부분이 자리를 다 채우면 공격이 떨어진다.
func _draw_zone(zone: Dictionary, progress: float) -> void:
	for cell: Vector2i in zone.cells:
		var rect := Board.rect(cell).grow(-1)
		draw_rect(rect, Color(RED, 0.3))
		var half := (rect.size / 2.0 * progress).round()
		draw_rect(Rect2(rect.get_center() - half, half * 2.0), Color(RED, 0.35))
		_draw_frame(rect, RIM if _is_rimmed() else RED)
	if zone.shape:
		var depth := 0.4 if zone.get("faint", false) else 1.0
		_draw_rows(zone.shape.rows(), Color(RED, 0.38 * depth))
		_draw_rows(zone.shape.rows(progress), Color(RED, 0.45 * depth))
		if zone.get("blue", false):
			_draw_rows(zone.shape.rim(), BLUE)
		elif _is_rimmed():
			_draw_rows(zone.shape.rim(), Color(RIM, 0.8 * depth))
	if zone.radius > 0.0:
		_draw_disc(zone.center, zone.radius + 1.0, RED)
		_draw_disc(zone.center, zone.radius, Color("5c1a18"))
		_draw_disc(zone.center, zone.radius * progress, Color(RED, 0.8))
		if _is_rimmed():
			_draw_rows(zone.get_or_add("rim", DangerShape.circle(zone.center.round(), zone.radius + 1.0).rim()), Color(RIM, 0.8))
	for cell: Vector2i in zone.safe:
		_draw_frame(Board.rect(cell).grow(-1), SAFE)
		_draw_frame(Board.rect(cell).grow(-3), SAFE)


func _is_rimmed() -> bool:
	return _danger.is_rimmed or _danger.is_crowded


func _draw_rows(rows: Array[Rect2], color: Color) -> void:
	for row in rows:
		draw_rect(row, color)


func _draw_frame(rect: Rect2, color: Color) -> void:
	draw_rect(Rect2(rect.position, Vector2(rect.size.x, 1)), color)
	draw_rect(Rect2(rect.position + Vector2(0, rect.size.y - 1), Vector2(rect.size.x, 1)), color)
	draw_rect(Rect2(rect.position + Vector2(0, 1), Vector2(1, rect.size.y - 2)), color)
	draw_rect(Rect2(rect.position + Vector2(rect.size.x - 1, 1), Vector2(1, rect.size.y - 2)), color)


## 도트로 끊어 그린 원
func _draw_disc(center: Vector2, radius: float, color: Color) -> void:
	var middle := center.round()
	for y in range(-int(radius), int(radius) + 1):
		var half := floorf(sqrt(maxf(radius * radius - y * y, 0.0)))
		draw_rect(Rect2(middle + Vector2(-half, y), Vector2(half * 2.0 + 1.0, 1)), color)

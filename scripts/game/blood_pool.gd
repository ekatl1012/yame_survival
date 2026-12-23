class_name BloodPool
extends Node2D
## 꿈의 시련에서 이태현이 혈마법을 쓰면 남는 피 웅덩이. 예고처럼 보이지 않게 검붉고 어둡다.

const RADIUS := 17.0

var left := BossTaehyeon.POOL_TIME

var _seed := randf() * TAU


func _init() -> void:
	z_index = -5


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var size := minf((BossTaehyeon.POOL_TIME - left) * 4.0, 1.0) * clampf(left, 0.3, 1.0)
	for ring: Array in [[1.0, Color("0c0408")], [0.86, Color("3c0a14")], [0.55, Color("5c0e1a")]]:
		for y in range(-9, 10):
			var u := y / 9.0
			if absf(u) >= 1.0:
				continue
			var wide := roundf(RADIUS * size * ring[0] * sqrt(1.0 - u * u) * (1.0 + 0.16 * sin(u * 5.0 + _seed)))
			draw_rect(Rect2(-wide, roundf(y * size * ring[0]), wide * 2.0, 1), ring[1])
	draw_rect(Rect2(-6, -4, 5, 1), Color("b83848"))
	draw_rect(Rect2(3, 2, 3, 1), Color("b83848"))

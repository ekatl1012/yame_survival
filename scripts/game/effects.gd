class_name Effects
extends Node2D
## 베기 궤적과 피해량 숫자.

const SLASH := preload("res://assets/sprites/slash.png")
const FONT := preload("res://assets/fonts/Pretendard-Black.otf")
const SLASH_TIME := 0.18
const SLASH_RADIUS := 34.0 ## 그림 속 궤적의 반지름(px)
const NUMBER_TIME := 0.6

var _numbers: Array[Dictionary] = []


func slash(origin: Vector2, direction: Vector2, reach: float) -> void:
	var s := Sprite2D.new()
	s.texture = SLASH
	s.show_behind_parent = true # 피해량 숫자가 항상 궤적 위에 보이게 한다.
	s.hframes = 4
	s.position = origin
	s.rotation = direction.angle()
	s.scale = Vector2.ONE * reach / SLASH_RADIUS
	add_child(s)
	var tween := s.create_tween()
	tween.tween_property(s, "frame", 3, SLASH_TIME)
	tween.tween_callback(s.queue_free)


func number(at: Vector2, text: String, color: Color) -> void:
	_numbers.append({"pos": at, "text": text, "color": color, "age": 0.0})


func _process(delta: float) -> void:
	if _numbers.is_empty():
		return
	for n in _numbers:
		n.age += delta
	_numbers = _numbers.filter(func(n): return n.age < NUMBER_TIME)
	queue_redraw()


func _draw() -> void:
	for n in _numbers:
		# 카메라가 확대하므로 글자는 크게 그린 뒤 줄여서 선명하게 한다.
		var t: float = n.age / NUMBER_TIME
		var pop := 1.0 + 0.5 * maxf(1.0 - t * 6.0, 0.0)
		draw_set_transform(n.pos + Vector2(0, -18.0 - 14.0 * t), 0.0, Vector2.ONE * pop / Balance.BASE_ZOOM)
		draw_string_outline(FONT, Vector2(-200, 0), n.text, HORIZONTAL_ALIGNMENT_CENTER, 400, 32, 10, UiKit.NIGHT)
		draw_string(FONT, Vector2(-200, 0), n.text, HORIZONTAL_ALIGNMENT_CENTER, 400, 32, n.color)

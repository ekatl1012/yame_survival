class_name Effects
extends Node2D
## 베기 궤적과 피해량 숫자.

const SLASH := preload("res://assets/sprites/slash.png")
const FONT := preload("res://assets/fonts/Pretendard-Black.otf")
const SLASH_TIME := 0.18
const SLASH_RADIUS := 34.0 ## 그림 속 궤적의 반지름(px)
const NUMBER_TIME := 0.6

var player: Player ## 흐트러짐 남은 시간을 발밑에 보여줄 대상

var _numbers: Array[Dictionary] = []
var _counting := false


func _init() -> void:
	z_index = 2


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
	var counting := player.is_staggered() and not player.dead
	if _numbers.is_empty() and not counting and not _counting:
		return
	_counting = counting
	for n in _numbers:
		n.age += delta
	_numbers = _numbers.filter(func(n): return n.age < NUMBER_TIME)
	queue_redraw()


func _draw() -> void:
	for n in _numbers:
		var t: float = n.age / NUMBER_TIME
		var pop := 1.0 + 0.5 * maxf(1.0 - t * 6.0, 0.0)
		_draw_text(n.pos + Vector2(0, -18.0 - 14.0 * t), n.text, 32, n.color, pop)
	if _counting:
		_draw_text(player.position + Vector2(0, 13), "%.1f" % player.stagger_left, 26, UiKit.GOLD)


## 카메라가 확대하므로 글자는 크게 그린 뒤 줄여서 선명하게 한다.
func _draw_text(at: Vector2, text: String, font_size: int, color: Color, pop := 1.0) -> void:
	draw_set_transform(at, 0.0, Vector2.ONE * pop / Balance.BASE_ZOOM)
	draw_string_outline(FONT, Vector2(-200, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 400, font_size, 10, UiKit.NIGHT)
	draw_string(FONT, Vector2(-200, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 400, font_size, color)

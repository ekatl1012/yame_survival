class_name ModeArt
extends Control
## 놀이마다의 작은 그림. 있는 도트로 꾸민다. 아직 못 만난 보스가 드러나지 않게 보스는 그림자로만 나온다.

const FIRE := ["res://assets/sprites/campfire.png", 8]
const DOG := ["res://assets/sprites/dog.png", 4]
const SWORD := ["res://assets/sprites/pawn_sword.png", 3]
const SPEAR := ["res://assets/sprites/pawn_spear.png", 3]
const LUNA := ["res://assets/sprites/boss_luna.png", 5]
const YAMI := ["res://assets/sprites/boss_yami.png", 5]
const PILHYEON := ["res://assets/sprites/boss_pilhyeon.png", 5]
const DOLL := ["res://assets/sprites/scarecrow.png", 1]
const BOX := ["res://assets/sprites/tail_box.png", 1]
const SHADE := Color(0.03, 0.02, 0.05, 0.92)
const RED := Color("ff8f6b")
const BLUE := Color("6fb8ff")
const FRAME_TIME := 0.12
## 놀이 -> {ground 바닥, tint 바닥의 색, cast [그림, 가운데에서의 자리(도트), 색, 뒤집기]}
const LIST := {
	"plain": {"ground": "ground", "tint": Color(0.8, 0.8, 0.8), "cast": [[DOG, Vector2(-34, 8), Color.WHITE], [DOG, Vector2(2, -6), Color.WHITE], [DOG, Vector2(34, 12), Color.WHITE]]},
	"trial": {"ground": "red_room", "tint": Color(3.0, 2.4, 2.4), "cast": [[LUNA, Vector2(0, -2), SHADE]]},
	"dawn": {"ground": "ground", "tint": Color(1.3, 0.85, 0.6), "cast": [[DOG, Vector2(-44, -10), SHADE], [DOG, Vector2(-14, 12), SHADE], [DOG, Vector2(18, -8), SHADE], [DOG, Vector2(46, 10), SHADE]]},
	"fork": {"ground": "", "tint": Color(0.8, 0.8, 0.8), "cast": []},
	"rush": {"ground": "hall", "tint": Color(2.4, 2.4, 2.6), "cast": [[YAMI, Vector2(-36, 0), SHADE], [PILHYEON, Vector2(36, 0), SHADE], [LUNA, Vector2(0, 4), SHADE]]},
	"camp": {"ground": "ground", "tint": Color(0.6, 0.55, 0.5), "cast": [[DOG, Vector2(-44, 6), Color(0.7, 0.7, 0.7)], [DOG, Vector2(44, 6), Color(0.7, 0.7, 0.7), true], [FIRE, Vector2(0, 0), Color.WHITE]]},
	"traitor": {"ground": "ground", "tint": Color(0.45, 0.35, 0.4), "cast": [[SWORD, Vector2(-38, 2), Color(0.8, 0.75, 0.7)], [SPEAR, Vector2(40, 2), SHADE], [FIRE, Vector2(0, 0), Color(0.8, 0.6, 0.6)]]},
	"practice": {"ground": "garden", "tint": Color(0.75, 0.75, 0.75), "cast": [[DOLL, Vector2(0, 0), Color.WHITE]]},
	"duel": {"ground": "chessboard", "tint": Color(0.8, 0.8, 0.8), "cast": [[SWORD, Vector2(-22, 0), RED, true], [SPEAR, Vector2(22, 0), BLUE]]},
	"siege": {"ground": "ground", "tint": Color(0.7, 0.7, 0.7), "cast": [[SWORD, Vector2(-30, 0), RED], [SWORD, Vector2(30, 0), BLUE]]},
	"tag": {"ground": "garden", "tint": Color(0.8, 0.8, 0.8), "cast": [[SWORD, Vector2(-30, 0), RED, true], [SPEAR, Vector2(26, 0), Color.WHITE, true]]},
	"tail": {"ground": "garden", "tint": Color(0.6, 0.6, 0.7), "cast": [[SWORD, Vector2(-24, 0), Color.WHITE], [BOX, Vector2(26, 8), Color.WHITE]]},
}
const ROADS := ["china", "elven", "tokyo"]

var _id: String
var _times: int
var _time := 0.0
var _held := {} ## 쓰는 그림. 그린 뒤에도 들고 있어야 화면에 남는다.


func _init(id: String, dots: Vector2, times := 2) -> void:
	_id = id
	_times = times
	custom_minimum_size = dots * times
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(delta: float) -> void:
	var before := int(_time / FRAME_TIME)
	_time += delta
	if int(_time / FRAME_TIME) != before:
		queue_redraw()


func _draw() -> void:
	var one: Dictionary = LIST[_id]
	var dots := size / _times
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * _times)
	if one.ground:
		_lay(one.ground, Rect2(Vector2.ZERO, dots), one.tint)
	else:
		for i in ROADS.size():
			var from := floorf(dots.x * i / ROADS.size())
			_lay(ROADS[i], Rect2(from, 0, floorf(dots.x * (i + 1) / ROADS.size()) - from, dots.y), one.tint)
			if i > 0:
				draw_rect(Rect2(from - 1, 0, 2, dots.y), UiKit.NIGHT)
	if _id == "siege":
		for at: Array in [[-30, RED], [30, BLUE]]:
			draw_rect(Rect2((dots / 2.0 + Vector2(at[0] - 26, 2)).floor(), Vector2(52, 24)), Color(at[1], 0.35))
	for who: Array in one.cast:
		var sheet := _take(who[0][0])
		var cell := Vector2(sheet.get_width() / float(who[0][1]), sheet.get_height())
		var frame := int(_time / FRAME_TIME) % 8 if who[0] == FIRE else int(_time / FRAME_TIME / 2.0) % 4 if who[0] == DOG else 0
		var at: Vector2 = (dots / 2.0 + who[1]).floor()
		draw_set_transform(at * _times, 0.0, Vector2(-_times if who.size() > 3 and who[3] else _times, _times))
		draw_texture_rect_region(sheet, Rect2(-(cell / 2.0).floor(), cell), Rect2(Vector2(cell.x * frame, 0), cell), who[2])
	if _id == "tail":
		for i in 2:
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * _times)
			draw_rect(Rect2((dots / 2.0 + Vector2(18 + i * 10, -12)).floor(), Vector2(6, 6)), [RED, BLUE][i])


func _lay(ground: String, rect: Rect2, tint: Color) -> void:
	var texture := _take("res://assets/sprites/%s.png" % ground)
	draw_texture_rect_region(texture, rect, Rect2(((texture.get_size() - rect.size) / 2.0).floor(), rect.size), tint)


func _take(path: String) -> Texture2D:
	if not _held.has(path):
		_held[path] = load(path)
	return _held[path]

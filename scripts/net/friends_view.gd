class_name FriendsView
extends Node2D
## 다인전에서 다른 사람의 이름과 체력, 그리고 화면 밖에 있을 때 그쪽을 가리키는 화살표. 어둠 위에 그린다.

const EDGE := 26.0 ## 화면 가장자리에서 화살표까지
const BAR := Vector2(28, 3)
const LINE := 13.0 ## 이름표 한 줄의 높이
## 화살촉과 그 테두리. 뒤가 파여 있어 비스듬해도 어디를 가리키는지 보인다.
const ARROW: PackedVector2Array = [Vector2(9, 0), Vector2(-7, -6), Vector2(-3, 0), Vector2(-7, 6)]
const ARROW_EDGE: PackedVector2Array = [Vector2(12, 0), Vector2(-9, -8), Vector2(-4.5, 0), Vector2(-9, 8)]

var arrows := {} ## 번호 -> 지금 화살표로만 보이는 사람의 이름표 자리. 이모지가 그 곁에 뜬다.

var marks := {} ## 번호 -> 화살표의 이름 앞에 붙일 말. 술래잡기의 술래에게 쓴다.

var _labels: Array[Rect2] = [] ## 이번에 쓴 화살표의 이름표들
var _coop: Coop
var _game: Game


func _init(coop: Coop, game: Game) -> void:
	_coop = coop
	_game = game


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	arrows.clear()
	_labels.clear()
	if not _coop.shares():
		return
	var eye := _coop.eye()
	var center := _game.screen_center()
	var half := get_viewport_rect().size / 2.0 / Balance.BASE_ZOOM - Vector2.ONE * EDGE
	for other: RemotePlayer in _coop.others.values():
		if not other.visible: # 꼬리잡기에서 탈락한 사람
			continue
		var color := _name_color(other.id)
		var head := other.position + Vector2(0, -8.0 - other.hero.height())
		var gap := other.position + Vector2(0, -12) - center
		if absf(gap.x) > half.x + 12.0 or absf(gap.y) > half.y + 12.0:
			if Waves.play != "tail":
				_draw_arrow(center + _to_edge(gap, half), gap.angle(), color, other)
				continue
			if absf(gap.x) > half.x + EDGE + 12.0 or absf(gap.y) > half.y + EDGE + 24.0: # 꼬리잡기에서는 화면 밖의 어디에 있는지 알려 주지 않는다.
				continue
		if other.position.distance_to(eye.position) > eye.sight() and not other.dead: # 어둠 속에서도 옅게 보인다.
			for s: Sprite2D in other.hero.parts():
				if s.is_visible_in_tree():
					FarFigures.draw_sprite(self, s, s.modulate * s.self_modulate * Color(1, 1, 1, 0.75 * other.hero.modulate.a))
		_draw_name(head, color, other)
	if _coop.is_watching(): # 화면을 보여주는 사람의 이름은 위에서 이미 그렸다.
		return
	_draw_text(_game.player.position + Vector2(0, -8.0 - _game.player.hero.height()), Party.now.title(Party.now.me()), _name_color(Party.now.me()), _edge_of(Party.now.me()))


## 화면 가장자리로 옮긴 자리
static func _to_edge(gap: Vector2, half: Vector2) -> Vector2:
	return gap * minf(half.x / maxf(absf(gap.x), 0.01), half.y / maxf(absf(gap.y), 0.01))


func _draw_name(head: Vector2, color: Color, other: RemotePlayer) -> void:
	_draw_text(head + Vector2(0, -5), Party.now.title(other.id) + (" (쓰러짐)" if other.dead else ""), color, _edge_of(other.id))
	if other.dead or Waves.play == "tag":
		return
	var from := (head + Vector2(-BAR.x / 2.0, -3)).round()
	draw_rect(Rect2(from - Vector2.ONE, BAR + Vector2.ONE * 2.0), UiKit.NIGHT)
	draw_rect(Rect2(from, Vector2(roundf(BAR.x * clampf(other.hp / other.stats.max_hp(), 0.0, 1.0)), BAR.y)), UiKit.HP)


func _draw_arrow(at: Vector2, angle: float, color: Color, other: RemotePlayer) -> void:
	at = at.round()
	draw_set_transform(at, angle)
	draw_colored_polygon(ARROW_EDGE, UiKit.NIGHT)
	draw_colored_polygon(ARROW, Color(color, 0.5 if other.dead else 1.0))
	draw_set_transform(Vector2.ZERO)
	var far := roundi(other.position.distance_to(_coop.eye().position) / Board.SKILL_CELL)
	var mark: String = marks.get(other.id, "")
	var text := "%s%s %d칸" % [mark, Party.now.title(other.id), far]
	var half := UiKit.REGULAR.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x / Balance.BASE_ZOOM / 2.0
	arrows[other.id] = _make_room(at - Vector2.from_angle(angle) * Vector2(half + 11.0, 15.0) + Vector2(0, 4), half)
	_draw_text(arrows[other.id], text, UiKit.HP if mark else color) # 화살표에 닿지 않게 안쪽으로


## 여럿이 같은 쪽에 있으면 이름표가 겹치지 않게 화면 안쪽으로 한 줄씩 비킨다.
func _make_room(at: Vector2, half: float) -> Vector2:
	var way := 1.0 if at.y < _game.screen_center().y else -1.0
	var box := Rect2(at - Vector2(half, 10), Vector2(half * 2.0, LINE - 1.0))
	for i in Party.MOST * 2:
		if not _labels.any(box.intersects):
			break
		box.position.y += LINE / 2.0 * way
	_labels.append(box)
	return box.position + Vector2(half, 10)


## 꼬리잡기에서는 이름의 글씨와 테두리가 그 사람의 꼬리에 섞인 두 색이다.
func _name_color(id: int) -> Color:
	var pair := (_coop.duel as Tail).look_of(id) if _coop.duel is Tail else []
	return Party.now.color(id) if pair.is_empty() else Tail.COLORS[pair[0]]


func _edge_of(id: int) -> Color:
	var pair := (_coop.duel as Tail).look_of(id) if _coop.duel is Tail else []
	return UiKit.NIGHT if pair.is_empty() or pair[0] == pair[1] else Tail.COLORS[pair[1]]


func _draw_text(at: Vector2, text: String, color: Color, edge := UiKit.NIGHT) -> void:
	var size := 24
	var part := 1.0 / Balance.BASE_ZOOM
	var wide := UiKit.REGULAR.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_set_transform(at, 0.0, Vector2.ONE * part)
	var from := Vector2(roundf(-wide / 2.0), 0)
	if edge != UiKit.NIGHT: # 색 테두리의 바깥을 어둡게 둘러 바닥과 구분한다.
		draw_string_outline(UiKit.REGULAR, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 14, UiKit.NIGHT)
	draw_string_outline(UiKit.REGULAR, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 8, edge)
	draw_string(UiKit.REGULAR, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
	draw_set_transform(Vector2.ZERO)

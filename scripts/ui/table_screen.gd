class_name TableScreen
extends Control
## TABLE: 스킬 테크 화면. 첫 화면에는 영혼 둘레에 테크들이 떠 있고, 누를 때마다 한 단계씩 안쪽 갈래로 들어간다(TableBranches).
## 갈래를 고르는 화면은 입체로 빙글 돌고, 인물의 화면은 평평하게 놓인다. 별을 누르면 설명 창(StarWindow)이 떠서 운명점으로 새긴다.

const SKY := "res://assets/ui/sky.png"
const GLOW := preload("res://assets/ui/glow.png")
const STAR_BIG := preload("res://assets/ui/star_big.png")
const STAR_SMALL := preload("res://assets/ui/star_small.png")
const FATE := preload("res://assets/ui/fate_die.png")
const SOUL := preload("res://scripts/ui/soul.gdshader")

const PX := float(UiKit.PX)
const SCREEN := Rect2(0, 0, 1280, 720)
const CENTER := Vector2(640, 372)
const MIDDLE := {"all": Vector2(640, 345), "ring": Vector2(640, 330), "flat": Vector2(640, 374)} ## 화면의 가운데가 놓이는 자리
const ORBIT := {"all": 420.0, "ring": 430.0} ## 둘러선 별들의 궤도
const ROOM := Rect2(26, 118, 1228, 514) ## 평평한 화면에서 별과 이름이 놓이는 범위
const BARS := [Rect2(0, 0, 1280, 108), Rect2(0, 640, 1280, 80)] ## 글자 뒤를 가려 주는 위아래 띠
## 배율은 0.1배를 한 칸으로 센다.
const ZOOM_ONE := 10
const ZOOM_LOW := 5
const ZOOM_HIGH := 20
const ZOOM_KEYS := {KEY_EQUAL: 1, KEY_PLUS: 1, KEY_KP_ADD: 1, KEY_MINUS: -1, KEY_KP_SUBTRACT: -1}
const ZOOM_RESET: Array[int] = [KEY_0, KEY_KP_0]
const PAN_SPEED := 720.0
const PAN_ROOM := Vector2(560, 260) ## 별자리를 옮길 수 있는 거리
const WHEEL_STEP := 90.0
const WHEEL := {
	MOUSE_BUTTON_WHEEL_UP: Vector2(0, 1), MOUSE_BUTTON_WHEEL_DOWN: Vector2(0, -1),
	MOUSE_BUTTON_WHEEL_LEFT: Vector2(1, 0), MOUSE_BUTTON_WHEEL_RIGHT: Vector2(-1, 0),
}
const NOTCH := 0.5 ## 휠 한 칸이 이보다 작으면 터치패드로 보고 온 만큼만 움직인다.
const PINCH := 0.12 ## 터치패드에서 이만큼 벌리거나 오므리면 배율이 한 칸 바뀐다.
## 입체로 돌리기
const FAR := 2600.0 ## 보는 곳까지의 거리. 멀수록 앞뒤의 크기 차이가 작다.
const TILT := 0.38 ## 궤도를 내려다보는 기울기와, 끌어서 바꿀 수 있는 범위
const TILTS := [0.12, 0.95]
const DRAG_TURN := 950.0 ## 한 라디안을 돌리려고 끄는 거리
const PAD_TURN := 0.22 ## 터치패드로 휠 한 칸만큼 쓸 때 도는 각
const WHEEL_SPIN := 0.55
const SPIN_MOST := 1.6
const SPIN_STOP := 3.2
const DRAG_FROM := 8.0 ## 이만큼 끌기 전에는 누른 것으로 본다.
const ENTER_TIME := 0.26

const LIGHT := Color("dfe6ff")
const DIM := Color("8f97d8")
const SOFT := Color("aab1e0")
const EDGE := Color("0b0e28")
const FAVORITE := Color("ff9fc0")
const GOAL := Color("ff8a5c")
const SHADE := Color(0.016, 0.024, 0.078, 0.45) ## 창이 떠 있는 동안 별자리에 덮는 어둠
const DARK := 0.09 ## 이보다 어두운 상징 색은 별빛을 더 밝힌다.
const FOOT := Rect2(404, 640, 758, 80) ## 목표가 떠 있을 때 아래 글이 놓이는 자리
const TWINKLES := 70
const WISPS := 26
const DUST := 90
const MAP_SIZE := Vector2(150, 78) ## 첫 화면에서 테크 옆에 그리는 작은 별자리의 크기
const FOUND_WIDTH := 560.0 ## 별 목록의 폭과 한 줄의 높이, 한 번에 보이는 줄
const FOUND_ROW := 40.0
const FOUND_ROWS := 9
const FOUND_MOST := 30 ## 한 번에 늘어놓는 줄. 더 많으면 몇 개 남았는지만 적는다.
const NAMED_MOST := 6 ## 함께 새길 별의 이름을 이만큼만 적는다.
const TYPING_KEYS: Array[String] = ["move_up", "move_down", "move_left", "move_right", "attack", "skill_q", "skill_e", "skill_r"]
const BURST_TIME := 0.7 ## 별을 새길 때 빛이 퍼지는 시간
const BURST_GAP := 0.12 ## 한 번에 여러 별을 새길 때 빛이 이어지는 간격

var _sky: Texture2D = load(SKY)
var _player: Player
var _trees: Array[TableBranches] = [] ## 테크마다 나눈 갈래
var _tree: TableBranches ## 지금 들어와 있는 테크. 첫 화면이면 null
var _open_tech := -1 ## 지금 들어와 있는 테크. 없으면 -1
var _page := "" ## 지금 화면의 들어가는 별
## 화면에 놓인 별. {star, tech, text, big, door, on_ring, links(이어진 별의 차례, 영혼은 -1), spot(입체의 자리), at(보이는 자리), k(가까운 만큼 커지는 배수), phase, count, done, ready}
var _nodes: Array[Dictionary] = []
var _is_ring := false ## 별들이 가운데를 둘러싸고 도는 화면인지
var _yaw := 0.0
var _pitch := 0.0
var _spin := 0.0 ## 돌던 빠르기
var _turns := {} ## 화면 -> 돌려 놓은 각
var _hovered := -1
var _time := 0.0
var _entered := 0.0 ## 화면에 들어온 뒤 지난 시간
var _way := 1 ## 안으로 들어왔으면 1, 밖으로 나왔으면 -1
var _pan := Vector2.ZERO ## 화면의 가운데가 놓인 자리
var _home := Vector2.ZERO ## 옮기기 전의 자리
var _step := ZOOM_ONE ## 지금 배율의 칸 수
var _zoom := 1.0
var _pinch := 0.0
var _grab := {} ## 끄는 중이면 {from, pan, last, time, flip, moved, turns}
var _bursts: Array[Dictionary] = [] ## 새기는 빛 {id, color, time}
var _dust: Array[Vector3] = []
var _twinkles: Array[Vector3] = [] ## 위치와 깜박이는 때
var _wisps: Array[Vector3] = []

# 뒤쪽 별, 영혼, 앞쪽 별의 순서로 겹쳐 그린다.
var _field := Node2D.new()
var _behind := Node2D.new()
var _soul := Node2D.new()
var _front := Node2D.new()
var _mark := Sprite2D.new() ## 테크를 가리키면 영혼의 가슴에 새겨지는 별
var _veil := Control.new() ## 창이 떠 있는 동안의 어둠과 누른 별
var _bars: Array[ColorRect] = []
var _title := UiKit.title("TABLE", 48, LIGHT)
var _crumbs := UiKit.row(0)
var _head := UiKit.label("", 24, LIGHT) ## 가리킨 별의 이름과 상태
var _note := UiKit.label("", 24, DIM)
var _points: Label
var _points_shown := -1
var _back: Button
var _percent: Button ## 지금 배율. 누르면 원래 크기로 돌아온다.
var _goal := Button.new() ## 목표 별과 남은 운명점
var _goal_head := UiKit.label("", 24, LIGHT)
var _goal_note := UiKit.label("", 24, SOFT)
var _window: StarWindow ## 별 설명 창. 닫혀 있으면 null
var _picked := -1 ## 창에 띄운 별
var _search := LineEdit.new()
var _found := PanelContainer.new() ## 찾은 별 목록. 글을 적는 동안에만 보인다.
var _results: Array[Dictionary] = [] ## {tech, star}. 위에서부터 적은 차례
var _favorites := PanelContainer.new()


func _init(player: Player) -> void:
	_player = player
	for tech in Techs.LIST:
		var stars := RolePlay.shown_stars(tech)
		var ids := stars.map(func(star): return star.id)
		_trees.append(TableBranches.new(stars + tech.get("blends", []).filter(func(star): return star.of.all(func(id): return id in ids))))


func _ready() -> void:
	UiKit.cover(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_exited.connect(_hover.bind(-1))
	for i in TWINKLES:
		_twinkles.append(Vector3(randf() * 1280.0, randf() * 720.0, randf() * TAU))
	for i in WISPS:
		_wisps.append(Vector3(randf_range(-150.0, 150.0), randf(), randf() * TAU))
	for i in DUST:
		var high := randf_range(-1.0, 1.0)
		var far := randf_range(300.0, 660.0)
		var flat := Vector2.from_angle(randf() * TAU) * far * sqrt(1.0 - high * high)
		_dust.append(Vector3(flat.x * 1.5, far * high, flat.y))

	var hero := HeroSprite.new()
	hero.set_look(_player.look)
	hero.set_zoom(4.0)
	hero.position = Vector2(0, 78)
	hero.set_shader(SOUL)
	_soul.add_child(hero)
	_mark.texture = STAR_SMALL
	_mark.scale = Vector2.ONE * PX
	_mark.position = Vector2(0, 21)
	_mark.modulate = Color(UiKit.GOLD, 0.0)
	_soul.add_child(_mark)
	add_child(_field)
	for layer: Node2D in [_behind, _soul, _front]:
		_field.add_child(layer)
	_behind.draw.connect(_draw_behind)
	_front.draw.connect(_draw_front)

	for rect: Rect2 in BARS:
		var bar := ColorRect.new()
		bar.color = Color(EDGE, 0.82)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_place(bar, rect)
		_bars.append(bar)
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(_title, Rect2(0, 12, 1280, 60))
	_crumbs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(_crumbs, Rect2(0, 68, 1280, 36))
	for l: Label in [_head, _note]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_child(StruckName.new())
	_place(_head, Rect2(0, 648, 1280, 30))
	_place(_note, Rect2(0, 680, 1280, 30))
	_points = UiKit.label("", 32, LIGHT, UiKit.BOLD)
	var points := UiKit.row(8, [UiKit.icon(FATE, 2), _points])
	points.alignment = BoxContainer.ALIGNMENT_BEGIN
	points.mouse_filter = Control.MOUSE_FILTER_STOP
	points.tooltip_text = "운명점"
	points.visible = not _player.inventory.is_fateless
	_place(points, Rect2(36, 26, 90, 40))
	_back = _sky_button("뒤로", _go_back, Vector2(100, 44))
	_place(_back, Rect2(1144, 26, 100, 44))
	_percent = _sky_button("", _reset_zoom, Vector2(84, 40))
	_percent.tooltip_text = "원래 크기로"
	_place(_percent, Rect2(1172, 656, 84, 40))
	_build_goal()
	_build_favorites()
	_build_search()
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(_veil, SCREEN)
	_veil.draw.connect(_draw_picked)
	_show_seen()
	_entered = ENTER_TIME
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.35)


## 보던 자리는 다음에 열 때와 다음 판에도 남는다.
func _exit_tree() -> void:
	if SaveData.star_seen != _page:
		SaveData.star_seen = _page
		SaveData.save_file()


func _place(c: Control, rect: Rect2) -> void:
	c.position = rect.position
	c.size = rect.size
	add_child(c)


func _sky_button(text: String, action: Callable, min_size: Vector2) -> Button:
	var b := UiKit.button(text, action)
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = min_size
	b.add_theme_font_override("font", UiKit.REGULAR)
	b.add_theme_font_size_override("font_size", 24)
	b.add_theme_color_override("font_color", LIGHT)
	b.add_theme_color_override("font_hover_color", UiKit.CREAM)
	b.add_theme_stylebox_override("normal", UiKit.box(Color("1c1c4c"), DIM, false, Vector2(8, 4), 2))
	for state in ["hover", "pressed"]:
		b.add_theme_stylebox_override(state, UiKit.box(Color("41327d"), LIGHT, false, Vector2(8, 4), 2))
	return b



# --- 화면 옮겨 다니기 ---

## 마지막에 보던 화면을 편다. 그 별이 없으면 첫 화면을 편다.
func _show_seen() -> void:
	var tech := _tech_of(SaveData.star_seen)
	if tech >= 0 and _trees[tech].is_door(SaveData.star_seen):
		_show_page(tech, SaveData.star_seen)
	else:
		_show_all()


## 그 별이 있는 테크. 없으면 -1
func _tech_of(id: String) -> int:
	return _trees.find_custom(func(tree): return tree.stars.has(id))


func _clear(way: int) -> void:
	_end_search()
	_favorites.hide()
	if _window != null:
		_window.queue_free()
		_window = null
	_picked = -1
	_nodes.clear()
	_grab = {}
	_spin = 0.0
	_way = way
	_entered = 0.0
	_step = ZOOM_ONE
	_zoom = 1.0


## 영혼 둘레에 모든 테크를 별로 띄운다.
func _show_all(way := 1) -> void:
	_clear(way)
	_open_tech = -1
	_tree = null
	_page = ""
	_title.text = "TABLE"
	var count := Techs.LIST.size()
	for i in count:
		_add_node({}, Techs.LIST[i].name, Vector2.ZERO, true, false, i)
		_put_on_ring(_nodes[-1], -PI / 2 + TAU * (i + 0.5) / count, ORBIT.all)
		_nodes[-1].links = [-1]
	_settle_view(MIDDLE.all)


## 고른 테크의 첫 화면을 편다.
func _show_tech(index: int) -> void:
	_show_page(index, _trees[index].root)


## 들어가는 별 door의 화면을 편다.
func _show_page(tech: int, door: String, way := 1) -> void:
	_clear(way)
	_open_tech = tech
	_tree = _trees[tech]
	_page = door
	if door == "": # 아직 별이 없는 테크
		_title.text = Techs.LIST[tech].name
		_add_node({}, Techs.LIST[tech].name, Vector2.ZERO, true, false)
		_settle_view(MIDDLE.flat)
		return
	var line := _tree.chain(door)
	var host := line[-1]
	_title.text = SaveData.key_text(_tree.stars[host].name)
	var kids := _tree.own(host) + _tree.doors(host)
	if _tree.doors(host).size() > 1:
		_add_star(host, Vector2.ZERO)
		var order := _tree.doors(host) if _tree.own(host).is_empty() else _around(host, kids)
		var from := 0.0 if order.size() == 2 else -PI / 2 + (PI / order.size() if _tree.own(host).is_empty() and order.size() % 2 == 0 else 0.0)
		for i in order.size():
			_add_star(order[i], Vector2.ZERO)
			_put_on_ring(_nodes[-1], from + TAU * i / order.size(), ORBIT.ring)
	else:
		_add_line(line)
		for id: String in kids:
			_add_star(id, _tree.stars[id].pos)
		_spread()
	for node in _nodes:
		node.links = _tree.links(node.star.id).map(_find_node).filter(func(at): return at >= 0)
	_settle_view(MIDDLE.ring if _is_on_ring() else MIDDLE.flat)


## 둘러설 차례. 다른 별에 딸린 별은 그 별의 양옆에 놓는다.
func _around(host: String, kids: Array) -> Array:
	var order := []
	for id: String in kids.filter(func(kid): return _tree.parent(kid) == host):
		var next := kids.filter(func(kid): return _tree.parent(kid) == id)
		order.append_array(next.slice(0, next.size() / 2) + [id] + next.slice(next.size() / 2))
	return order + kids.filter(func(kid): return kid not in order)


## 이어서 보여 주는 줄기. 멀리 떨어진 앞의 별은 가까이 당긴다.
func _add_line(line: Array[String]) -> void:
	var spots := line.map(func(id): return _tree.stars[id].pos)
	for i in range(line.size() - 2, -1, -1):
		var way: Vector2 = _tree.stars[line[i]].pos - _tree.stars[line[i + 1]].pos
		spots[i] = spots[i + 1] + way.limit_length(150.0)
	for i in line.size():
		_add_star(line[i], spots[i])


func _add_star(id: String, at: Vector2) -> void:
	var star: Dictionary = _tree.stars[id]
	var is_door := _tree.is_door(id) and id not in _tree.chain(_page)
	var text := SaveData.key_text(star.name)
	if not is_door and star.has("cost"):
		text += " (%d)" % Player.tech_cost(star)
	_add_node(star, text, at, star.get("big", false) or is_door, is_door)


func _add_node(star: Dictionary, text: String, at: Vector2, big: bool, door: bool, tech := -1) -> void:
	_nodes.append({"star": star, "tech": tech, "text": text, "big": big, "door": door, "on_ring": false, "links": [], "spot": Vector3.ZERO, "at": at, "k": 1.0, "phase": randf() * TAU, "count": 0, "done": 0, "ready": 0})


func _put_on_ring(node: Dictionary, angle: float, orbit: float) -> void:
	node.on_ring = true
	node.spot = Vector3(cos(angle), 0, sin(angle)) * orbit


func _is_on_ring() -> bool:
	return _nodes.any(func(node): return node.on_ring)


func _find_node(id: String) -> int:
	return _nodes.find_custom(func(node): return node.star.get("id", "") == id)


## 새로 편 화면의 자리와 글을 정한다.
func _settle_view(middle: Vector2) -> void:
	_is_ring = _is_on_ring()
	_yaw = _turns.get(_turn_key(), 0.0)
	_pitch = TILT
	_home = middle
	if not _is_ring:
		var whole := _box(_nodes[0])
		for node in _nodes:
			whole = whole.merge(_box(node))
		_home = (middle - whole.get_center()).round()
	_pan = _home
	_soul.visible = _open_tech < 0
	for bar in _bars:
		bar.visible = _open_tech >= 0
	_turn_nodes()
	_fill_crumbs()
	_refresh()
	_hovered = -1
	_describe()


func _turn_key() -> String:
	return _page if _open_tech >= 0 else "all"


## 별마다 놓이는 범위. 자리에서 왼쪽, 위, 오른쪽, 아래로 뻗은 길이
func _reach(node: Dictionary) -> Vector4:
	var half := _text_width(node.text, _text_size(node)) / 2.0
	return Vector4(half, 52.0 if node.door else 30.0 if node.big else 20.0, half, 108.0 if node.door else (28.0 if node.big else 16.0) + _text_size(node) + 8.0)


func _box(node: Dictionary) -> Rect2:
	var reach := _reach(node)
	return Rect2(node.at - Vector2(reach.x, reach.y), Vector2(reach.x + reach.z, reach.y + reach.w))


## 별자리를 화면에 맞게 늘이거나 줄이고, 이름이 겹치는 별은 서로 밀어낸다.
func _spread() -> void:
	var reaches: Array[Vector4] = []
	var spots := Rect2(_nodes[0].at, Vector2.ZERO)
	var whole := _box(_nodes[0])
	for node in _nodes:
		reaches.append(_reach(node) + Vector4(7, 0, 7, 0))
		spots = spots.expand(node.at)
		whole = whole.merge(_box(node).grow_individual(7, 0, 7, 0))
	var size_ := spots.size.max(Vector2.ONE)
	var stretch := ((ROOM.size - (whole.size - spots.size)) / size_).min(Vector2(1.5, 1.3))
	var fitted := Rect2()
	for i in _nodes.size():
		_nodes[i].at *= stretch
		var box := _box(_nodes[i]).grow_individual(7, 0, 7, 0)
		fitted = box if i == 0 else fitted.merge(box)
	for node in _nodes:
		node.at += ROOM.get_center() - fitted.get_center()
	for turn in 600:
		var is_apart := true
		for i in _nodes.size():
			for j in range(i + 1, _nodes.size()):
				is_apart = _push_apart(_nodes[i], reaches[i], _nodes[j], reaches[j]) and is_apart
		for i in _nodes.size():
			var r := reaches[i]
			_nodes[i].at = _nodes[i].at.min(ROOM.end - Vector2(r.z, r.w)).max(ROOM.position + Vector2(r.x, r.y))
		if is_apart:
			break
	for node in _nodes:
		node.at = (node.at - CENTER).round()


## 겹쳐 있으면 조금 겹친 쪽으로 밀어내고 false
func _push_apart(a: Dictionary, a_reach: Vector4, b: Dictionary, b_reach: Vector4) -> bool:
	var right: bool = b.at.x >= a.at.x
	var below: bool = b.at.y >= a.at.y
	var wide: float = a.at.x + a_reach.z - b.at.x + b_reach.x if right else b.at.x + b_reach.z - a.at.x + a_reach.x
	var high: float = a.at.y + a_reach.w - b.at.y + b_reach.y if below else b.at.y + b_reach.w - a.at.y + a_reach.y
	if wide <= 0.0 or high <= 0.0:
		return true
	var push := Vector2(0, (high / 2.0 + 0.3) * (1.0 if below else -1.0)) if high < wide * 0.8 else Vector2((wide / 2.0 + 0.3) * (1.0 if right else -1.0), 0)
	a.at -= push
	b.at += push
	return false


## 제목 아래에 지금까지 들어온 길을 적는다. 누르면 그 단계로 돌아간다.
func _fill_crumbs() -> void:
	for old in _crumbs.get_children():
		_crumbs.remove_child(old)
		old.queue_free()
	if _page == "":
		return
	var pages: Array[String] = []
	var page := _page
	while page != "":
		pages.push_front(page)
		page = _tree.up(page)
	_add_crumb("TABLE", _show_all.bind(-1))
	for each in pages:
		_crumbs.add_child(UiKit.label(">", 24, DIM))
		var text := SaveData.key_text(_tree.stars[each].name)
		if each != _page:
			_add_crumb(text, _show_page.bind(_open_tech, each, -1))
			continue
		var host := _tree.chain(each)[-1]
		if host != each:
			text += " > " + SaveData.key_text(_tree.stars[host].name)
		var here := UiKit.label(text, 24, UiKit.GOLD)
		here.add_theme_stylebox_override("normal", _crumb_room())
		_crumbs.add_child(here)


func _add_crumb(text: String, action: Callable) -> void:
	var b := _sky_button(text, action, Vector2(0, 36))
	b.add_theme_color_override("font_color", SOFT)
	for state in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(state, _crumb_room())
	_crumbs.add_child(b)


func _crumb_room() -> StyleBoxEmpty:
	var room := StyleBoxEmpty.new()
	room.content_margin_left = 10.0
	room.content_margin_right = 10.0
	return room


## 새긴 별과 새길 수 있는 별을 다시 센다.
func _refresh() -> void:
	_points_shown = _player.inventory.fate_points
	_points.text = str(_points_shown)
	for node in _nodes:
		var tree: TableBranches = _trees[node.tech] if node.tech >= 0 else _tree
		var ids: Array = tree.stars.keys() if node.tech >= 0 else tree.inside(node.star.id) if node.door else []
		var stars: Array = ids.map(func(id): return tree.stars[id]).filter(func(star): return not star.has("of"))
		node.count = stars.size()
		node.done = stars.filter(_player.techs.is_open).size()
		node.ready = 0 if _player.inventory.is_fateless else stars.filter(_can_engrave).size()
		if node.tech >= 0:
			node.map = _small_map(stars.filter(_player.techs.is_open))
	_show_goal()


func _can_engrave(star: Dictionary) -> bool:
	return _player.techs.is_reachable(star) and _player.inventory.fate_points >= Player.tech_cost(star)


## 이미 새긴 별만 모아 만든 작은 별자리. 가운데에서 떨어진 자리로 적는다. {dots: 별들의 자리, threads: [자리, 자리]}
func _small_map(engraved: Array) -> Dictionary:
	var map := {"dots": [], "threads": []}
	if engraved.is_empty():
		return map
	var whole := Rect2(engraved[0].pos, Vector2.ZERO)
	for star: Dictionary in engraved:
		whole = whole.expand(star.pos)
	var zoom := minf(minf(MAP_SIZE.x / maxf(whole.size.x, 1.0), MAP_SIZE.y / maxf(whole.size.y, 1.0)), 0.3)
	var places := {}
	for star: Dictionary in engraved:
		places[star.id] = (star.pos - whole.get_center()) * zoom
	map.dots = places.values()
	for star: Dictionary in engraved:
		for id: String in star.needs:
			if places.has(id):
				map.threads.append([places[star.id], places[id]])
	return map


# --- 돌리기, 옮기기, 확대 ---

## 입체의 자리를 화면의 자리로 옮긴다. z는 가까운 만큼 커지는 배수
func _cast(spot: Vector3) -> Vector3:
	var turned := spot.rotated(Vector3.UP, -_yaw)
	var deep := turned.z * cos(_pitch) - turned.y * sin(_pitch)
	var k := FAR / (FAR - deep)
	return Vector3(turned.x * k, (turned.y * cos(_pitch) + turned.z * sin(_pitch)) * k, k)


func _turn_nodes() -> void:
	if not _is_ring:
		return
	for node in _nodes:
		var seen := _cast(node.spot)
		node.at = Vector2(seen.x, seen.y)
		node.k = seen.z


func _turn_on(delta: float) -> void:
	if not _is_ring:
		return
	if not _grab.get("moved", false):
		if _window == null:
			_yaw += _spin * delta
			_spin *= exp(-delta * SPIN_STOP)
			if absf(_spin) < 0.03:
				_spin = 0.0
		_pitch += (TILT - _pitch) * (1.0 - exp(-delta * 4.0))
	_turns[_turn_key()] = _yaw
	_turn_nodes()


## 확대하지 않은 갈래 화면은 끌면 돌고, 나머지는 끌면 움직인다.
func _can_turn() -> bool:
	return _is_ring and _step <= ZOOM_ONE


## 별자리를 옮긴다. 별들이 화면 밖으로 다 나가지는 않게 한다.
func _move_to(pan: Vector2) -> void:
	_pan = pan.clamp(SCREEN.get_center() - PAN_ROOM * _zoom, SCREEN.get_center() + PAN_ROOM * _zoom)


## 한 칸 키우거나(1) 줄인다(-1). at에 있던 별은 그 자리에 남는다.
func _zoom_by(step: int, at: Vector2) -> void:
	var before := _zoom
	_step = clampi(_step + step, ZOOM_LOW, ZOOM_HIGH)
	_zoom = float(_step) / ZOOM_ONE
	if _step <= ZOOM_ONE:
		_pan = _home
	elif _zoom != before:
		_move_to(at - (at - _pan) * _zoom / before)


func _reset_zoom() -> void:
	_step = ZOOM_ONE
	_zoom = 1.0
	_pan = _home


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if not _grab.is_empty():
			_drag(event)
		_hover(_node_at(event.position) if not _favorites.visible else -1)
	elif event is InputEventMouseButton and event.button_index in WHEEL:
		if event.pressed:
			_roll(WHEEL[event.button_index] * (event.factor if event.factor > 0.0 else 1.0), event)
	elif event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		if event.pressed:
			var is_busy := _favorites.visible
			_end_search()
			_favorites.hide()
			_spin = 0.0
			_grab = {} if is_busy else {"button": event.button_index, "from": event.position, "pan": _pan, "moved": false, "turns": _can_turn() and event.button_index == MOUSE_BUTTON_LEFT and not event.shift_pressed}
		elif _grab.get("button", 0) == event.button_index:
			_let_go(event.position)
	elif event is InputEventPanGesture: # 맥의 터치패드
		_roll(-event.delta * 0.1, event)
	elif event is InputEventMagnifyGesture:
		_squeeze(event.factor - 1.0, event.position)


func _drag(event: InputEventMouseMotion) -> void:
	var now := Time.get_ticks_msec()
	if not _grab.moved:
		if event.position.distance_to(_grab.from) <= DRAG_FROM:
			return
		_grab.moved = true
		_grab.last = event.position
		_grab.time = now
		_grab.flip = 1.0 if _grab.from.y < _pan.y - 20.0 else -1.0 # 뒤쪽을 잡으면 잡은 별이 손을 따라오게 거꾸로 돈다.
	if not _grab.turns:
		_move_to(_grab.pan + event.position - _grab.from)
		return
	var way: Vector2 = event.position - _grab.last
	var turn: float = way.x * _grab.flip / DRAG_TURN
	_yaw += turn
	_pitch = clampf(_pitch + way.y / DRAG_TURN, TILTS[0], TILTS[1])
	_spin = _spin * 0.6 + 0.4 * clampf(turn / maxf(now - _grab.time, 8.0) * 1000.0, -SPIN_MOST, SPIN_MOST)
	_grab.last = event.position
	_grab.time = now


func _let_go(at: Vector2) -> void:
	var grab := _grab
	_grab = {}
	if grab.moved:
		if Time.get_ticks_msec() - grab.time > 80: # 멈췄다가 놓으면 더 돌지 않는다.
			_spin = 0.0
	elif grab.button == MOUSE_BUTTON_LEFT:
		_press_node(_node_at(at))


## 휠이나 터치패드. way는 휠 한 칸을 1로 센 만큼, 오른쪽이나 아래로 굴리면 음수다.
func _roll(way: Vector2, event: InputEventWithModifiers) -> void:
	if event.ctrl_pressed or event.meta_pressed:
		if absf(way.y) >= NOTCH:
			_zoom_by(int(signf(way.y)), event.position)
		else:
			_squeeze(way.y, event.position)
		return
	if _favorites.visible:
		return
	if event.shift_pressed and way.x == 0.0:
		way = Vector2(way.y, 0)
	if not _can_turn():
		_move_to(_pan + way * WHEEL_STEP)
		return
	var turn := -way.x if absf(way.x) >= absf(way.y) else -way.y
	if way.x != 0.0 or absf(turn) < NOTCH:
		_spin = 0.0
		_yaw += clampf(turn, -1.2, 1.2) * PAD_TURN
	else:
		_spin = clampf(_spin + signf(turn) * WHEEL_SPIN, -SPIN_MOST, SPIN_MOST)


func _squeeze(amount: float, at: Vector2) -> void:
	_pinch += amount
	if absf(_pinch) >= PINCH:
		_zoom_by(int(signf(_pinch)), at)
		_pinch = 0.0


func _spot(node: Dictionary) -> Vector2:
	return node.at * _zoom + _pan


## 그 자리에서 가장 가까운 별. 없으면 -1
func _node_at(at: Vector2) -> int:
	if _open_tech >= 0 and BARS.any(func(bar): return bar.has_point(at)):
		return -1
	var best := -1
	var least := INF
	for i in _nodes.size():
		var is_wide: bool = _nodes[i].door or _nodes[i].tech >= 0
		var way := at - _spot(_nodes[i]) - Vector2(0, 24.0 * _zoom if is_wide else 12.0)
		var room := Vector2(100, 78) * maxf(_zoom, 0.6) if is_wide else (Vector2(56, 42) * _zoom).max(Vector2(40, 30))
		if absf(way.x) < room.x and absf(way.y) < room.y and way.length() < least:
			least = way.length()
			best = i
	return best


func _hover(index: int) -> void:
	if _hovered != index:
		_hovered = index
		_describe()


func _press_node(index: int) -> void:
	if index < 0:
		return
	var node := _nodes[index]
	if node.tech >= 0:
		_show_tech(node.tech)
	elif node.door:
		_show_page(_open_tech, node.star.id)
	elif not node.star.is_empty():
		_press_star(node.star)


# --- 찾기, 즐겨찾기, 목표 ---

func _build_search() -> void:
	_search.placeholder_text = "별 찾기"
	_search.context_menu_enabled = false
	_search.add_theme_stylebox_override("normal", UiKit.box(Color("1c1c4c"), DIM, false, Vector2(10, 4), 2))
	_search.add_theme_stylebox_override("focus", UiKit.box(Color.TRANSPARENT, LIGHT, false, Vector2(10, 4), 2))
	_search.add_theme_color_override("font_color", LIGHT)
	_search.add_theme_color_override("font_placeholder_color", DIM)
	_search.add_theme_color_override("caret_color", LIGHT)
	_search.focus_mode = FOCUS_CLICK
	_search.text_changed.connect(func(_text): _find())
	_search.focus_entered.connect(_find)
	_search.focus_exited.connect(_found.hide)
	_search.text_submitted.connect(func(_text): _open_found(0))
	_place(_search, Rect2(904, 26, 228, 44))
	_found.visible = false
	_found.focus_mode = FOCUS_NONE
	_found.add_theme_stylebox_override("panel", UiKit.box(Color("10143a"), DIM, false, Vector2(8, 8), 2))
	_place(_found, Rect2(1244 - FOUND_WIDTH, 78, FOUND_WIDTH, 0))


## 찾기를 그만둔다. 적은 글은 남겨 두어 다시 누르면 이어서 볼 수 있다.
func _end_search() -> void:
	if _search.has_focus():
		_search.release_focus()


## 조합하는 중인 한글까지 넣어 찾는다. 조합하는 동안에는 text_changed가 오지 않는다.
func _notification(what: int) -> void:
	if what == NOTIFICATION_OS_IME_UPDATE and is_node_ready() and _search.has_focus():
		_find()


## 적은 글을 띄어쓰기로 나눠, 모두 이름이나 주인이나 효과에 들어 있는 별을 찾는다. 이름에 있는 것을 앞에 놓는다.
## 한 글자도 맞지 않으면 낱자로 풀어 이름에서 다시 찾는다. "거"만 적어도 "검"이 나온다.
func _find() -> void:
	var typed := _search.text.insert(_search.caret_column, DisplayServer.ime_get_text())
	var words := Array(typed.to_lower().split(" ", false))
	var in_name: Array[Dictionary] = []
	var in_owner: Array[Dictionary] = []
	var in_text: Array[Dictionary] = []
	var in_parts: Array[Dictionary] = []
	for i in _trees.size() if not words.is_empty() else 0:
		for star: Dictionary in _trees[i].stars.values():
			var found := {"tech": i, "star": star}
			var name_text := SaveData.key_text(star.name).to_lower()
			var with_owner := "\n".join([name_text, _owner_name(star, i), Techs.LIST[i].name]).to_lower()
			var whole := with_owner + "\n" + SaveData.key_text(Techs.describe(star)).to_lower()
			if words.all(func(word): return name_text.contains(word)):
				in_name.append(found)
			elif words.all(func(word): return with_owner.contains(word)):
				in_owner.append(found)
			elif words.all(func(word): return whole.contains(word)):
				in_text.append(found)
			elif in_name.is_empty() and in_owner.is_empty() and in_text.is_empty():
				var parts := Hangul.split(name_text)
				if words.all(func(word): return parts.contains(Hangul.split(word))):
					in_parts.append(found)
	_results = in_name + in_owner + in_text
	if _results.is_empty():
		_results = in_parts
	_favorites.hide()
	_found.visible = typed.strip_edges() != ""
	if _found.visible:
		_list_stars(_found, _results, "찾은 별이 없습니다")


## 별의 주인. 함께 쓰는 별이면 테크의 이름
func _owner_name(star: Dictionary, tech: int) -> String:
	var person := Crests.of(star)
	return Crests.LIST[person].name if person >= 0 else Techs.LIST[tech].name


## 별들을 한 줄씩 늘어놓는다. 누르면 그 별로 간다.
func _list_stars(panel: PanelContainer, list: Array[Dictionary], empty: String) -> void:
	for old in panel.get_children():
		panel.remove_child(old)
		old.queue_free()
	if list.is_empty():
		panel.add_child(UiKit.label(empty, 24, DIM))
	else:
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.custom_minimum_size.y = mini(list.size(), FOUND_ROWS) * FOUND_ROW
		var rows := VBoxContainer.new()
		rows.size_flags_horizontal = SIZE_EXPAND_FILL
		rows.add_theme_constant_override("separation", 0)
		for found: Dictionary in list.slice(0, FOUND_MOST):
			rows.add_child(_star_row(found.star, found.tech))
		if list.size() > FOUND_MOST:
			rows.add_child(UiKit.label("%d개 더 있습니다. 더 적으면 줄어듭니다" % (list.size() - FOUND_MOST), 24, DIM))
		scroll.add_child(rows)
		panel.add_child(scroll)
	panel.size = Vector2(FOUND_WIDTH, 0) # 줄 수에 맞춰 줄어든다.


## 한 줄: 새긴 별이면 금빛 별, 이름, 주인
func _star_row(star: Dictionary, tech: int) -> Button:
	var is_engraved: bool = star.of.all(_player.techs.has) if star.has("of") else _player.techs.is_open(star)
	var b := _sky_button("", _jump.bind(star.id), Vector2(0, FOUND_ROW))
	b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	b.mouse_filter = MOUSE_FILTER_PASS # 휠이 스크롤까지 닿게 한다.
	var mark := UiKit.icon(STAR_SMALL, 2, UiKit.GOLD if is_engraved else Color(DIM, 0.5))
	mark.custom_minimum_size.x = 26
	var name_label := UiKit.label(SaveData.key_text(star.name), 24, UiKit.GOLD if is_engraved else LIGHT)
	name_label.size_flags_horizontal = SIZE_EXPAND_FILL
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if star.id == "mat_bro":
		name_label.add_child(StruckName.new())
	var row := UiKit.row(8, [mark, name_label])
	if is_engraved:
		row.add_child(UiKit.label("각인됨", 24, UiKit.GOLD))
	row.add_child(UiKit.label(_owner_name(star, tech), 24, DIM))
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 8)
	b.add_child(row)
	return b


func _open_found(index: int) -> void:
	if index < _results.size():
		_jump(_results[index].star.id)


## 그 별이 있는 화면으로 가서 설명 창까지 띄운다.
func _jump(id: String) -> void:
	var tech := _tech_of(id)
	if tech < 0:
		return
	_show_page(tech, _trees[tech].page_of(id))
	_press_star(_tree.stars[id])


func _build_favorites() -> void:
	var b := _sky_button("즐겨찾기", _toggle_favorites, Vector2(150, 44))
	b.icon = UiKit.scaled(STAR_SMALL, 2)
	for state in ["icon_normal_color", "icon_hover_color", "icon_pressed_color"]:
		b.add_theme_color_override(state, FAVORITE)
	_place(b, Rect2(160, 26, 150, 44))
	_favorites.visible = false
	_favorites.add_theme_stylebox_override("panel", UiKit.box(Color("10143a"), DIM, false, Vector2(8, 8), 2))
	_place(_favorites, Rect2(160, 78, FOUND_WIDTH, 0))


func _toggle_favorites() -> void:
	_end_search()
	_favorites.visible = not _favorites.visible
	if not _favorites.visible:
		return
	var list: Array[Dictionary] = []
	for id in SaveData.star_favs: # 나중에 넣은 것을 위에 적는다. 이 버전에 없는 별은 뺀다.
		var tech := _tech_of(id)
		if tech >= 0:
			list.push_front({"tech": tech, "star": _trees[tech].stars[id]})
	_list_stars(_favorites, list, "즐겨찾기한 별이 없습니다\n별의 창에서 [ 즐겨찾기 ]를 누르세요")


func _build_goal() -> void:
	_goal.focus_mode = FOCUS_NONE
	_goal.clip_contents = true
	_goal.pressed.connect(func(): _jump(SaveData.star_goal))
	_goal.add_theme_stylebox_override("normal", UiKit.box(Color("10143a"), GOAL, false, Vector2(8, 4), 2))
	for state in ["hover", "pressed"]:
		_goal.add_theme_stylebox_override(state, UiKit.box(Color("41327d"), GOAL, false, Vector2(8, 4), 2))
	_place(_goal, Rect2(24, 646, 370, 68))
	for l: Label in [_goal_head, _goal_note]:
		l.mouse_filter = MOUSE_FILTER_IGNORE
		l.position = Vector2(14, 5 if l == _goal_head else 35)
		_goal.add_child(l)
	_goal_head.clip_text = true
	_goal_head.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_goal_head.size = Vector2(342, 28)


## 목표 별까지 남은 별과 운명점. 다 새겼거나 갈 수 없으면 감춘다.
func _show_goal() -> void:
	var tech := _tech_of(SaveData.star_goal)
	var steps: Array[Dictionary] = _trees[tech].path(SaveData.star_goal, _player.techs) if tech >= 0 and not _player.inventory.is_fateless else ([] as Array[Dictionary])
	_goal.visible = not steps.is_empty()
	if steps.is_empty():
		return
	var cost := _cost(steps)
	var less := cost - _player.inventory.fate_points
	_goal_head.text = "목표: " + SaveData.key_text(_trees[tech].stars[SaveData.star_goal].name)
	_goal_note.text = "별 %d개, 운명점 %d%s" % [steps.size(), cost, " (%d 모자람)" % less if less > 0 else " (새길 수 있음)"]
	_goal_note.add_theme_color_override("font_color", SOFT if less > 0 else UiKit.GOLD)


static func _cost(stars: Array[Dictionary]) -> int:
	var sum := 0
	for star in stars:
		sum += Player.tech_cost(star)
	return sum


## 목표 별이 그 별이거나 그 안에 있는지
func _leads_to_goal(node: Dictionary) -> bool:
	if not _goal.visible:
		return false
	if node.tech >= 0:
		return _trees[node.tech].stars.has(SaveData.star_goal)
	if node.star.is_empty() or not _tree.stars.has(SaveData.star_goal):
		return false
	return SaveData.star_goal in _tree.inside(node.star.id) if node.door else node.star.id == SaveData.star_goal


## 글을 적는 동안 다인전의 내 캐릭터가 따라 움직이거나 공격하지 않게, 눌린 조작을 바로 뗀다.
func _input(event: InputEvent) -> void:
	if event is InputEventKey and _search.has_focus():
		for action in TYPING_KEYS:
			Input.action_release(action)
		if event.is_action_pressed("pause"):
			get_viewport().set_input_as_handled()
			_end_search()


# --- 테크 열기 ---

## 별의 설명 창을 띄운다. is_again이면 이미 떠 있던 창을 고쳐 띄운다.
func _press_star(star: Dictionary, is_again := false) -> void:
	if is_again:
		_window.queue_free()
		_window = null
	var at := _find_node(star.id)
	if at < 0 or _window != null:
		return
	_end_search()
	_picked = at
	var is_engraved := _is_engraved(_nodes[at])
	var steps := _tree.path(star.id, _player.techs) if not _player.inventory.is_fateless else ([] as Array[Dictionary])
	var action := ""
	var status := _status(star)
	var is_ready := false
	if is_engraved and (star.has("space") or star.has("key")) and not star.has("of"):
		var is_book: bool = star.get("skill", "") == "bookmark"
		var is_chosen := _player.techs.is_chosen(star)
		action = "스킬 꽂기" if is_book and is_chosen else "사용 중" if is_chosen else "사용하기"
		is_ready = is_book if is_chosen else _player.techs.can_switch(star)
	elif steps.size() > 1:
		var now := _affordable(steps)
		is_ready = not now.is_empty()
		action = "%s %d" % ["한 번에 새기기" if now.size() == steps.size() or now.is_empty() else "되는 데까지 새기기", _cost(steps if now.is_empty() else now)]
		var before := steps.slice(0, -1).map(func(step): return SaveData.key_text(step.name))
		status = "함께 새길 별: " + ", ".join(before.slice(0, NAMED_MOST)) + (" 외 %d개" % (before.size() - NAMED_MOST) if before.size() > NAMED_MOST else "")
		if now.size() < steps.size():
			status += "\n모두 새기려면 운명점 %d, 지금 %d" % [_cost(steps), _player.inventory.fate_points]
	elif not steps.is_empty():
		action = "새기기 %d" % Player.tech_cost(star)
		is_ready = _can_engrave(star)
	elif is_engraved and star.id == "king":
		action = "체력 숫자 켜기" if SaveData.hides_hp else "체력 숫자 끄기"
		is_ready = true
	elif is_engraved:
		action = "각인됨"
		status = ""
	var is_favorite: bool = star.id in SaveData.star_favs
	var is_goal: bool = star.id == SaveData.star_goal
	var tags := [["즐겨찾기 빼기" if is_favorite else "즐겨찾기", is_favorite, FAVORITE, _toggle_favorite.bind(star)]]
	if not steps.is_empty():
		tags.append(["목표 풀기" if is_goal else "목표로 삼기", is_goal, GOAL, _toggle_goal.bind(star)])
	_window = StarWindow.new(_player, star, _spot(_nodes[at]).x < SCREEN.get_center().x, status, action, is_ready, is_engraved, tags)
	_window.engraved.connect(_engrave.bind(star))
	_window.used.connect(_use.bind(star))
	_window.closed.connect(_close_window)
	add_child(_window)
	if not is_again:
		_window.modulate.a = 0.0
		_window.create_tween().tween_property(_window, "modulate:a", 1.0, 0.12)
	_hovered = -1
	_describe()


func _close_window() -> void:
	if _window == null:
		return
	_window.queue_free()
	_window = null
	_picked = -1
	_describe()


func _toggle_favorite(star: Dictionary) -> void:
	if star.id in SaveData.star_favs:
		SaveData.star_favs.erase(star.id)
	else:
		SaveData.star_favs.append(star.id)
	SaveData.save_file()
	_press_star(star, true)


func _toggle_goal(star: Dictionary) -> void:
	SaveData.star_goal = "" if star.id == SaveData.star_goal else star.id
	SaveData.save_file()
	_show_goal()
	_press_star(star, true)


## 앞에서부터 지금 운명점으로 새길 수 있는 데까지
func _affordable(steps: Array[Dictionary]) -> Array[Dictionary]:
	var left := _player.inventory.fate_points
	var list: Array[Dictionary] = []
	for step in steps:
		left -= Player.tech_cost(step)
		if left < 0:
			break
		list.append(step)
	return list


## 운명점을 써서 별을 새긴다. 앞의 별이 남아 있으면 앞에서부터 되는 데까지 함께 새긴다.
func _engrave(star: Dictionary) -> void:
	var steps := _affordable(_tree.path(star.id, _player.techs))
	_close_window()
	for i in steps.size():
		var step := steps[i]
		if not _player.open_tech(step):
			break
		_bursts.append({"id": step.id, "color": Crests.colors(Crests.of(step))[0], "time": -i * BURST_GAP})
		for id in Skins.finished_by(step, _player.techs):
			if Waves.is_counted() and SaveData.add_skin(id):
				add_child(SkinCard.new(id))
				DesktopFire.write_guests()
		for person in _player.favor.finish(step, _player.techs):
			add_child(FavorPicker.new(_player, person))
	if _player.techs.has(SaveData.star_goal):
		SaveData.star_goal = ""
		SaveData.save_file()
	_refresh()


## 이미 새긴 스킬을 그 키에 놓는다.
func _use(star: Dictionary) -> void:
	if star.id == "king":
		SaveData.hides_hp = not SaveData.hides_hp
		SaveData.save_file()
		_press_star(star, true) # 버튼의 글을 바꿔 다시 띄운다.
		return
	_player.techs.switch(star)
	_close_window()
	if star.get("skill", "") == "bookmark":
		add_child(BookmarkPicker.new(_player))


## 가리킨 별의 이름과 상태를 아래에 보여준다. 설명은 별을 누르면 뜨는 창에 있다.
func _describe() -> void:
	_head.text = ""
	_note.text = ""
	_note.position.y = 680.0
	if _window != null or _open_tech < 0:
		return
	if _page == "":
		_head.text = "아직 별자리가 그려지지 않았습니다"
	elif _hovered < 0:
		_note.text = "들어갈 갈래를 고르세요. 끌면 돌아갑니다" if _is_ring else "별을 누르면 설명이 나옵니다. 끌면 움직입니다"
		_note.position.y = 664.0
	elif _nodes[_hovered].door:
		var node := _nodes[_hovered]
		_head.text = "%s: 별 %d개 가운데 %d개 각인" % [node.text, node.count, node.done]
		_note.text = "눌러서 들어가기"
	else:
		var star: Dictionary = _nodes[_hovered].star
		_head.text = "%s: %s" % [SaveData.key_text(star.name), _status(star)]
		_note.text = "눌러서 설명 보기"


func _status(star: Dictionary) -> String:
	if star.has("of"):
		return "합쳐짐, 자동으로 사용" if star.of.all(_player.techs.has) else star.get("hint", "양옆의 두 스킬을 모두 새기면 합쳐집니다")
	if not star.has("cost"):
		return "아직 정해지지 않았습니다"
	if star.has("waits_for"):
		return "%s를 기다리는 별입니다" % star.waits_for
	if _player.techs.is_open(star):
		if not star.has("space") and not star.has("key"):
			return "각인됨"
		if _player.techs.is_chosen(star):
			return "사용 중"
		return "각인됨, 사용할 수 있음" if _player.techs.can_switch(star) else "각인됨, 다음 웨이브에 바꿀 수 있음"
	if _player.inventory.is_fateless:
		return "RP 모드에서는 새로 새기지 않습니다"
	if not _player.techs.is_reachable(star):
		return "먼저 새길 별: " + ", ".join(star.needs.filter(func(id): return not _player.techs.has(id)).map(func(id): return _tree.stars[id].name).map(SaveData.key_text))
	if _player.inventory.fate_points < Player.tech_cost(star):
		return "운명점이 모자랍니다"
	return "새길 수 있음"


# --- 그리기 ---

func _process(delta: float) -> void:
	_time += delta
	_entered += delta
	if _points_shown != _player.inventory.fate_points: # 다인전에서는 보는 동안에도 받는다.
		_refresh()
	_turn_on(delta)
	if _window == null and not _search.has_focus() and _grab.is_empty():
		var way := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		if way != Vector2.ZERO:
			_move_to(_pan - way * PAN_SPEED * delta)
	for burst in _bursts:
		burst.time += delta
	_bursts = _bursts.filter(func(burst): return burst.time < BURST_TIME)

	_mark.modulate.a = move_toward(_mark.modulate.a, 1.0 if _hovered >= 0 else 0.0, delta * 2.0)
	_soul.scale = Vector2.ONE * snappedf(_zoom, 0.25) # 영혼의 도트도 고른 크기로만 커진다.
	_soul.position = (_pan + Vector2(0, snappedf(sin(_time * 1.3) * 7.0, PX)) * _zoom).round()
	# 들어갈 때는 작게, 나올 때는 크게 시작해 제 크기가 된다.
	var part := 1.0 - (1.0 - minf(_entered / ENTER_TIME, 1.0)) ** 2
	_field.scale = Vector2.ONE * lerpf(0.72 if _way > 0 else 1.25, 1.0, part)
	_field.position = CENTER * (Vector2.ONE - _field.scale)
	_field.modulate.a = part
	_percent.visible = _step != ZOOM_ONE
	_percent.text = "%d%%" % (_step * 10)
	# 아래 글은 목표와 겹치지 않게 비키고, 비켜도 모자라면 목표를 잠깐 감춘다.
	var is_long := _text_width(_head.text, 24) > FOOT.size.x
	_goal.modulate.a = 0.0 if is_long else 1.0
	for l: Label in [_head, _note]:
		l.position.x = FOOT.position.x if _goal.visible and not is_long else 0.0
		l.size.x = FOOT.size.x if _goal.visible and not is_long else SCREEN.size.x
	for layer: CanvasItem in [self, _behind, _front, _veil]:
		layer.queue_redraw()


func _draw() -> void:
	draw_texture_rect(_sky, Rect2(Vector2.ZERO, _sky.get_size() * PX), false)
	for t in _twinkles:
		var shine := sin(_time * 1.7 + t.z)
		if shine > 0.35:
			_dot(Vector2(t.x, t.y), Color(LIGHT, shine * 0.8))
			if shine > 0.93:
				for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
					_dot(Vector2(t.x, t.y) + side * PX, Color(LIGHT, 0.4))
	_draw_shooting_star()


func _dot(at: Vector2, color: Color) -> void:
	draw_rect(Rect2(at.snappedf(PX), Vector2.ONE * PX), color)


func _draw_shooting_star() -> void:
	var t := fmod(_time, 6.0) / 0.7
	if t < 1.0:
		var turn := floorf(_time / 6.0)
		var head := Vector2(fmod(turn * 397.0, 900.0) + 200.0 + 340.0 * t, 60.0 + fmod(turn * 131.0, 180.0) + 150.0 * t)
		for i in 16:
			_dot(head - Vector2(9.0, 4.0) * i * 0.8, Color(LIGHT, (1.0 - i / 16.0) * (1.0 - t)))


func _spark(layer: CanvasItem, at: Vector2, color: Color, side := PX) -> void:
	layer.draw_rect(Rect2(at.snappedf(side), Vector2.ONE * side), color)


func _glow(layer: CanvasItem, at: Vector2, wide: float, color: Color) -> void:
	layer.draw_texture_rect(GLOW, Rect2(at - Vector2.ONE * wide / 2.0, Vector2.ONE * wide), false, color)


## 가운데보다 멀리 있는 별들과 궤도, 영혼 뒤의 빛
func _draw_behind() -> void:
	if _is_ring:
		for i in _dust.size():
			var seen := _cast(_dust[i])
			_spark(_behind, _pan + Vector2(seen.x, seen.y) * _zoom, Color(LIGHT, maxf(0.08, (seen.z - 0.8) * 1.6) * (0.75 + 0.25 * sin(_time * 1.3 + i))), 3.0 if seen.z > 1.05 else 2.0)
		var orbit: float = ORBIT.all if _open_tech < 0 else ORBIT.ring
		for i in 120:
			var seen := _cast(Vector3(cos(i * PI / 60.0), 0, sin(i * PI / 60.0)) * orbit)
			_spark(_behind, _pan + Vector2(seen.x, seen.y) * _zoom, Color(DIM, clampf(0.55 + (seen.z - 1.0) * 2.0, 0.25, 1.0)), 3.0 if seen.z > 1.0 else 2.0)
	_draw_nodes(_behind, func(node): return node.k < 1.0)
	if _open_tech < 0:
		_draw_soul_light()


func _draw_front() -> void:
	_draw_nodes(_front, func(node): return node.k >= 1.0)
	for node in _nodes:
		if node.tech >= 0:
			_draw_map(node)
		_draw_marks(node)
	for burst in _bursts:
		_draw_burst(burst)


func _draw_nodes(layer: CanvasItem, is_here: Callable) -> void:
	var order := range(_nodes.size()).filter(func(i): return is_here.call(_nodes[i]))
	if _is_ring:
		order.sort_custom(func(a, b): return _nodes[a].k < _nodes[b].k)
	for i: int in order:
		for link: int in _nodes[i].links:
			_draw_thread(layer, _nodes[i], Vector2.ZERO if link < 0 else _nodes[link].at, 1.0 if link < 0 else _nodes[link].k, i == _hovered)
	for i: int in order:
		_draw_node(layer, _nodes[i], i == _hovered)


## 영혼 뒤의 빛과, 영혼에서 피어오르는 빛 알갱이
func _draw_soul_light() -> void:
	_glow(_behind, _pan, (400.0 + 20.0 * sin(_time * 1.3)) * _zoom, Color(0.5, 0.52, 1.0, 0.5))
	for w in _wisps:
		var rise := fmod(w.y + _time * 0.11, 1.0)
		var at := Vector2(w.x * (1.0 - rise * 0.5) + sin(_time + w.z) * 9.0, 110.0 - rise * 260.0)
		_spark(_behind, _pan + at * _zoom, Color(LIGHT, sin(rise * PI) * 0.75))


## 별에서 앞의 별(첫 화면에서는 영혼)까지 이어지는 빛줄기
func _draw_thread(layer: CanvasItem, node: Dictionary, to: Vector2, to_k: float, is_hovered: bool) -> void:
	var from := _spot(node)
	var way := to * _zoom + _pan - from
	var length := way.length()
	var is_first: bool = node.tech >= 0
	var is_lit := is_hovered or _is_engraved(node)
	var is_near: bool = is_first or _is_near(node)
	var colors: Array = [UiKit.GOLD if is_lit else LIGHT] if is_first else Crests.colors(Crests.of(node.star))
	var far := clampf(1.0 + (node.k + to_k - 2.0) * 2.0, 0.35, 1.0)
	var unit := maxf(2.0, roundf(PX * _zoom))
	# 별과 영혼, 이름을 가리지 않게 비운다.
	var half := _text_width(node.text, _text_size(node)) / 2.0 + 4.0
	var under: float = 54.0 * node.k * _zoom + 52.0 if node.door else 60.0 * _zoom
	var end := length - (72.0 if is_first else 28.0) * _zoom
	var at: float = 62.0 * node.k * _zoom if node.door else 24.0 * _zoom + 4.0
	var count := 0
	while at < end:
		var spot: Vector2 = from + way * at / length
		var color: Color = colors[count / (8 if is_lit else 4) % colors.size()] # 색이 여럿이면 번갈아 나온다.
		count += 1
		if absf(spot.x - from.x) >= half or spot.y <= from.y + 10.0 or spot.y >= from.y + under:
			var power := 0.85 if is_lit else (0.55 if is_near else 0.4) + 0.1 * sin(_time * 2.0 + at * 0.03)
			_spark(layer, spot, Color(color, far * (0.95 if color.get_luminance() < DARK * 2.0 else power)), unit)
		at += unit * (1.0 if is_lit else 2.0)


## 새긴 별인지. 첫 화면에서는 별을 하나라도 새긴 테크인지
func _is_engraved(node: Dictionary) -> bool:
	if node.tech >= 0:
		return node.done > 0
	if node.star.has("of"):
		return node.star.of.all(_player.techs.has)
	return not node.star.is_empty() and _player.techs.is_open(node.star)


## 바로 앞까지 새긴 별인지
func _is_near(node: Dictionary) -> bool:
	return node.star.is_empty() or node.star.has("of") or _player.techs.is_open(node.star) or _player.techs.is_reachable(node.star)


## 별 둘레의 은은한 별빛. 주인의 상징 색이고, 색이 여럿이면 조금씩 비껴 겹친다.
func _draw_halo(layer: CanvasItem, at: Vector2, radius: float, colors: Array, power: float) -> void:
	for i in colors.size():
		var off := Vector2.from_angle(-2.4 + TAU * i / colors.size()) * radius * 0.3 if colors.size() > 1 else Vector2.ZERO
		_glow(layer, at + off, radius * (1.7 if colors.size() > 1 else 2.0), Color(colors[i], power * (1.5 if colors[i].get_luminance() < DARK else 1.0)))


func _draw_node(layer: CanvasItem, node: Dictionary, is_hovered: bool) -> void:
	var at := _spot(node)
	var k: float = node.k
	var is_open := _is_engraved(node)
	var is_near := _is_near(node)
	var is_first: bool = node.tech >= 0
	var shine := 0.5 + 0.5 * sin(_time * 1.6 + node.phase)
	var fade := clampf(1.0 + (k - 1.0) * 2.6, 0.6, 1.0) # 뒤로 갈수록 흐리다.
	if is_first:
		_glow(layer, at, (180.0 if is_hovered else 144.0) * k * _zoom, Color(UiKit.GOLD if is_open or is_hovered else LIGHT, (0.4 + 0.12 * shine) * fade))
	else:
		var radius := (78.0 if is_hovered else 64.0) if node.door else (46.0 if node.big else 34.0 if is_open else 25.0) * (1.25 if is_hovered else 1.0)
		_draw_halo(layer, at, radius * k * _zoom, Crests.colors(Crests.of(node.star)), ((0.6 if is_open or is_hovered else 0.46 if is_near else 0.3) + 0.08 * shine) * fade)
	_draw_star(layer, node.big, at, maxf(1.0, roundf(PX * _zoom * k * k)), Color(UiKit.GOLD if is_open or is_hovered else LIGHT if is_near else DIM, fade))
	var size_ := _text_size(node)
	var color := LIGHT if is_open or is_near else SOFT
	if node.door:
		_draw_beads(layer, node, at, is_hovered, fade)
		_write(layer, node.text, at + Vector2(0, 54.0 * k * _zoom), size_, Color(color, fade))
		_draw_count(layer, node, at + Vector2(0, 54.0 * k * _zoom + size_), fade)
		return
	var under := at + Vector2(0, (28.0 if node.big else 16.0) * maxf(_zoom, 0.6))
	_write(layer, node.text, under, size_, Color(color, fade))
	if is_first:
		_draw_count(layer, node, under + Vector2(0, size_), fade)
	elif node.star.get("id", "") == "mat_bro":
		_strike(layer, node.text, under, size_, Color(color, fade))


func _draw_star(layer: CanvasItem, is_big: bool, at: Vector2, unit: float, color: Color) -> void:
	var texture: Texture2D = STAR_BIG if is_big else STAR_SMALL
	var side := texture.get_size() * unit
	layer.draw_texture_rect(texture, Rect2((at - side / 2.0).round(), side), false, color)


## 들어가는 별의 둘레를 도는 점. 하나가 그 안의 별 하나이고, 새긴 만큼 금빛이다.
func _draw_beads(layer: CanvasItem, node: Dictionary, at: Vector2, is_hovered: bool, fade: float) -> void:
	var side := maxf(2.0, roundf((3.0 if node.count > 30 else 6.0) * _zoom))
	for i: int in node.count:
		var spot: Vector2 = at + Vector2.from_angle(-PI / 2 + TAU * i / node.count + _time * 0.05) * 46.0 * node.k * _zoom
		layer.draw_rect(Rect2((spot - Vector2.ONE * side / 2.0).round(), Vector2.ONE * side), Color(UiKit.GOLD, fade) if i < node.done else Color(LIGHT, (0.7 if is_hovered else 0.4) * fade))


## 새긴 별의 수와, 운명점 그림 옆에 지금 새길 수 있는 별의 수
func _draw_count(layer: CanvasItem, node: Dictionary, at: Vector2, fade: float) -> void:
	if node.count == 0:
		return
	var size_ := 16 if _is_small() else 24
	var text := "모두 새김" if node.done == node.count else "%d/%d" % [node.done, node.count]
	var wide := _text_width(text, size_)
	var more := _text_width(str(node.ready), size_) + 32.0 if node.ready > 0 else 0.0
	var left := at.x - (wide + more) / 2.0
	_write(layer, text, Vector2(left + wide / 2.0, at.y), size_, Color(UiKit.GOLD if node.done > 0 else SOFT, fade))
	if node.ready > 0:
		layer.draw_texture_rect(FATE, Rect2(Vector2(left + wide + 12.0, at.y + 5.0).round(), FATE.get_size()), false, Color(1, 1, 1, fade))
		_write(layer, str(node.ready), Vector2(left + wide + more - (more - 32.0) / 2.0, at.y), size_, Color(LIGHT, fade))


func _is_small() -> bool:
	return _zoom < 0.8


## 글꼴의 도트가 뭉개지지 않는 크기만 쓴다.
func _text_size(node: Dictionary) -> int:
	var grow := 1.5 if _zoom >= 1.5 else 1.0
	if node.door or node.tech >= 0:
		if _is_small():
			return 16 if node.k < 0.93 else 24
		return int((24 if node.k < 0.93 else 32) * grow)
	if _is_small():
		return 16
	return int((32 if node.big else 24) * grow)


static func _font(size_: int) -> Font:
	return UiKit.BOLD if size_ % 16 == 0 else UiKit.REGULAR


static func _text_width(text: String, size_: int) -> float:
	return _font(size_).get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_).x


## at은 글의 윗변 가운데
func _write(layer: CanvasItem, text: String, at: Vector2, size_: int, color: Color) -> void:
	var font := _font(size_)
	var from := Vector2(at.x - _text_width(text, size_) / 2.0, at.y + font.get_ascent(size_)).round()
	layer.draw_string_outline(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, 8, Color(EDGE, color.a))
	layer.draw_string(font, from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, color)


## 별 이름 "큰형님" 위의 취소선
func _strike(layer: CanvasItem, text: String, at: Vector2, size_: int, color: Color) -> void:
	var from := text.find(StruckName.NAME)
	if from < 0:
		return
	var thick: float = StruckName.THICK.get(size_, 2.0)
	var left := at.x - _text_width(text, size_) / 2.0 + _text_width(text.left(from), size_)
	layer.draw_rect(Rect2(roundf(left - thick), roundf(at.y + _font(size_).get_height(size_) / 2.0 - thick / 2.0), _text_width(StruckName.NAME, size_) + thick * 2.0, thick), color)


## 테크 옆의 작은 별자리. 영혼에서 먼 쪽에 놓고, 돌면 위아래와 옆을 부드럽게 오간다.
func _draw_map(node: Dictionary) -> void:
	if node.map.dots.is_empty():
		return
	var side := smoothstep(45.0, 95.0, absf(node.at.y))
	var middle := _spot(node) + Vector2(signf(node.at.x) * 118.0 * (1.0 - side), (-82.0 if node.at.y < 0.0 else 128.0) * side) * _zoom
	for ends: Array in node.map.threads:
		var length: float = ends[0].distance_to(ends[1])
		for far in range(0, int(length), 5):
			_spark(_front, middle + ends[0].lerp(ends[1], far / length) * _zoom, Color(UiKit.GOLD, 0.45))
	for i in node.map.dots.size():
		var at: Vector2 = middle + node.map.dots[i] * _zoom
		_glow(_front, at, 30.0, Color(UiKit.GOLD, 0.35 + 0.1 * sin(_time * 1.6 + i * 1.7)))
		_spark(_front, at, UiKit.CREAM)
		for way: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			_spark(_front, at + way * PX, UiKit.GOLD)


## 목표로 가는 별 위의 화살표와, 즐겨찾기한 별의 표시
func _draw_marks(node: Dictionary) -> void:
	var at := _spot(node)
	if _leads_to_goal(node):
		var top := at.y - (66.0 if node.tech >= 0 or node.door else 40.0 if node.big else 30.0) - roundf(1.5 + 1.5 * sin(_time * 3.0))
		for i in 3:
			var wide := 15.0 - 6.0 * i
			_front.draw_rect(Rect2(roundf(at.x - wide / 2.0), roundf(top) + i * PX, wide, PX), GOAL)
	if not node.door and node.star.get("id", "") in SaveData.star_favs:
		_draw_star(_front, false, at + (Vector2(30, -22) if node.big else Vector2(20, -16)), 1.0, FAVORITE)


## 별을 새기는 순간 사방으로 퍼지는 빛
func _draw_burst(burst: Dictionary) -> void:
	var at := _find_node(burst.id)
	if burst.time < 0.0 or at < 0:
		return
	var middle := _spot(_nodes[at])
	var part: float = burst.time / BURST_TIME
	_glow(_front, middle, 120.0 + 260.0 * part, Color(burst.color, (1.0 - part) * 0.8))
	for i in 24:
		var far := (150.0 if i % 2 == 0 else 95.0) * sqrt(part)
		_spark(_front, middle + Vector2.from_angle(TAU * i / 24.0) * far, Color(UiKit.CREAM, 1.0 - part))


## 창에 띄운 별. 나머지는 어둡게 하고, 별에서 창까지 빛줄기를 잇는다.
func _draw_picked() -> void:
	if _window == null:
		return
	_veil.draw_rect(SCREEN, SHADE)
	var node := _nodes[_picked]
	var at := _spot(node)
	_draw_halo(_veil, at, 60.0, Crests.colors(Crests.of(node.star)), 0.6)
	_draw_star(_veil, node.big, at, PX, UiKit.GOLD)
	var edge := _window.panel.position.x if at.x < _window.panel.position.x else _window.panel.end.x
	var count := 0
	for far in range(40, int(absf(edge - at.x)) - 4, 9) if not _window.panel.has_point(at) else []:
		_spark(_veil, Vector2(at.x + signf(edge - at.x) * far, at.y), Color(_window.colors[count / 4 % _window.colors.size()], 0.9))
		count += 1


# --- 닫기 ---

func _go_back() -> void:
	if _favorites.visible:
		_favorites.hide()
	elif _window != null:
		_close_window()
	elif _open_tech < 0:
		queue_free()
	else:
		var before := _tree.up(_page) if _page != "" else ""
		if before == "":
			_show_all(-1)
		else:
			_show_page(_open_tech, before, -1)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_go_back()
	elif event.is_action_pressed("table"):
		get_viewport().set_input_as_handled()
		queue_free()
	elif event is InputEventKey:
		if event.pressed and event.ctrl_pressed and _window == null:
			if event.keycode in ZOOM_KEYS:
				_zoom_by(ZOOM_KEYS[event.keycode], SCREEN.get_center())
			elif event.keycode in ZOOM_RESET:
				_reset_zoom()
		get_viewport().set_input_as_handled() # 뒤에 열려 있는 프로필 창이 반응하지 않게 한다.

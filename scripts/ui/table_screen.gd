class_name TableScreen
extends Control
## TABLE: 스킬 테크 화면. 은하수 한가운데 떠 있는 영혼에 별(테크)들이 빛으로 이어진다.
## 테크를 누르면 갈래가 별자리로 펼쳐지고, 그 별을 누르면 설명 창(StarWindow)이 떠서 운명점으로 영혼에 새길 수 있다.

const SKY := "res://assets/ui/sky.png"
const GLOW := preload("res://assets/ui/glow.png")
const STAR_BIG := preload("res://assets/ui/star_big.png")
const STAR_SMALL := preload("res://assets/ui/star_small.png")
const FATE := preload("res://assets/ui/fate_die.png")
const SOUL := preload("res://scripts/ui/soul.gdshader")

const PX := float(UiKit.PX)
const CENTER := Vector2(640, 372)
const ORBIT := Vector2(420, 208)
const ROOT_AT := Vector2(640, 345) ## 별자리의 뿌리가 처음에 놓이는 화면 위치
const VIEW := Rect2(24, 114, 1232, 488) ## 끌어도 별과 이름이 이 안에는 걸쳐 있게 한다.
const SCREEN := Rect2(0, 0, 1280, 720)
## 배율은 0.1배를 한 칸으로 센다.
const ZOOM_ONE := 10
const ZOOM_LOW := 5
const ZOOM_LOWEST := 3 ## 큰 별자리는 한눈에 들어올 때까지 이만큼 더 줄일 수 있다.
const ZOOM_HIGH := 20
## 글자가 커지고 작아지는 배율(칸)과 그때의 글자 크기. 어중간한 배율에서도 글꼴의 도트가 뭉개지지 않는 크기만 쓴다.
const TEXT_STEPS := [[20, 2.0], [15, 1.5], [8, 1.0], [0, 0.5]]
const NAMES_FROM := 4 ## 이보다 멀리서 보면 큰 별의 이름만 적는다.
const TEXT_ROOM := 1.25 ## 별보다 글자가 덜 작아질 때 이름이 차지하는 폭의 배수
const ZOOM_KEYS := {KEY_EQUAL: 1, KEY_PLUS: 1, KEY_KP_ADD: 1, KEY_MINUS: -1, KEY_KP_SUBTRACT: -1}
const PAN_SPEED := 720.0
const LIGHT := Color("dfe6ff")
const DIM := Color("8f97d8")
const WHEEL_STEP := 90.0
const WINDOW_SIDES := [140.0, 1140.0] ## 창을 띄울 때 누른 별이 비켜나는 자리(왼쪽, 오른쪽)
const PAN_TIME := 0.22
const SHADE := Color(0.016, 0.024, 0.078, 0.38) ## 창이 떠 있는 동안 별자리에 덮는 어둠
const DARK := 0.09 ## 이보다 어두운 상징 색은 별빛을 더 밝힌다.
const WHEEL := {
	MOUSE_BUTTON_WHEEL_UP: Vector2(0, 1), MOUSE_BUTTON_WHEEL_DOWN: Vector2(0, -1),
	MOUSE_BUTTON_WHEEL_LEFT: Vector2(1, 0), MOUSE_BUTTON_WHEEL_RIGHT: Vector2(-1, 0),
}
const TWINKLES := 70
const WISPS := 26
const MAP_SIZE := Vector2(150, 78) ## 첫 화면에서 테크 옆에 그리는 작은 별자리의 크기
const MAP_GAP := Vector2(118, 82) ## 테크의 별에서 작은 별자리 가운데까지
const FOUND_WIDTH := 560.0 ## 찾은 별 목록의 폭과 한 줄의 높이, 한 번에 보이는 줄
const FOUND_ROW := 40.0
const FOUND_ROWS := 9
const FOUND_MOST := 30 ## 한 번에 늘어놓는 줄. 더 많으면 몇 개 남았는지만 적는다.
const TYPING_KEYS: Array[String] = ["move_up", "move_down", "move_left", "move_right", "attack", "skill_q", "skill_e", "skill_r"]
const BURST_TIME := 0.7 ## 별을 새길 때 빛이 퍼지는 시간

var _sky: Texture2D = load(SKY)
var _player: Player
var _soul := Node2D.new()
var _stars: Array[Dictionary] = [] ## {pos, links, big, phase, star, button, label}
var _mark := Sprite2D.new() ## 빛이 닿으면 영혼의 가슴에 새겨지는 별
var _maps: Array[Dictionary] = [] ## 첫 화면의 작은 별자리들
var _hovered := -1
var _thread := 0.0 ## 가리킨 별에서 빛이 흘러간 정도(0~1)
var _time := 0.0
var _pan := Vector2.ZERO ## 별자리를 옮겨 놓은 거리
var _step := ZOOM_ONE ## 지금 배율의 칸 수
var _zoom := 1.0
var _unit := PX ## 지금 배율에서 도트 한 칸의 크기. 화면의 점에 맞아떨어지게 정수로만 쓴다.
var _names := {} ## 별의 자리: 이름이 놓인 범위. 빛줄기는 이름 뒤에서 흐려진다.
var _view := SCREEN ## 별자리가 걸쳐 있어야 하는 화면 범위
var _reach := SCREEN ## 지금 별자리의 별과 이름이 놓인 범위
var _bars: Array[ColorRect] = [] ## 글자 뒤를 가려 주는 위아래 띠
var _open_tech := -1 ## 펼쳐 놓은 테크. 없으면 -1
var _nodes := Control.new()
var _title := UiKit.title("TABLE", 48, LIGHT)
var _head := UiKit.label("", 24, LIGHT) ## 가리킨 별의 이름과 상태
var _note := UiKit.label("", 24, DIM)
var _points: Label
var _burst_at := Vector2.ZERO
var _burst := 1.0 ## 새기는 빛이 퍼진 정도(0~1)
var _burst_color := UiKit.GOLD
var _back: Button
var _window: StarWindow ## 별 설명 창. 닫혀 있으면 null
var _picked := {} ## 창에 띄운 별(_stars의 하나)
var _slider: Tween ## 별자리를 옮기는 중인 움직임
var _pan_before := Vector2.ZERO ## 창을 띄우기 전에 보던 자리
var _search := LineEdit.new()
var _found := PanelContainer.new() ## 찾은 별 목록. 글을 적는 동안에만 보인다.
var _results: Array[Dictionary] = [] ## {tech, star}. 위에서부터 적은 차례
var _twinkles: Array[Vector3] = [] ## 위치와 깜박이는 때
var _wisps: Array[Vector3] = []


func _init(player: Player) -> void:
	_player = player


func _ready() -> void:
	UiKit.cover(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	for i in TWINKLES:
		_twinkles.append(Vector3(randf() * 1280.0, randf() * 720.0, randf() * TAU))
	for i in WISPS:
		_wisps.append(Vector3(randf_range(-150.0, 150.0), randf(), randf() * TAU))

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
	add_child(_soul)
	add_child(_nodes)
	_nodes.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_nodes.mouse_filter = Control.MOUSE_FILTER_IGNORE

	for rect: Rect2 in [Rect2(0, 0, 1280, 84), Rect2(0, 612, 1280, 108)]:
		var bar := ColorRect.new()
		bar.color = Color("0b0e28", 0.82)
		_place(bar, rect)
		_bars.append(bar)
	_place(_title, Rect2(0, 20, 1280, 60))
	for l: Label in [_head, _note]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_child(StruckName.new())
	_place(_head, Rect2(0, 620, 1280, 30))
	_place(_note, Rect2(0, 652, 1280, 60))
	_points = UiKit.label("", 32, LIGHT, UiKit.BOLD)
	var points := UiKit.row(8, [UiKit.icon(FATE, 2), _points])
	points.alignment = BoxContainer.ALIGNMENT_BEGIN
	points.mouse_filter = Control.MOUSE_FILTER_STOP
	points.tooltip_text = "운명점"
	points.visible = not _player.inventory.is_fateless
	_place(points, Rect2(36, 26, 90, 40))
	_back = _sky_button("뒤로", _go_back, Vector2(100, 44))
	_place(_back, Rect2(1144, 26, 100, 44))
	_build_search()
	_show_all()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.35)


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


# --- 별 배치 ---

func _clear() -> void:
	_stop_slide()
	_end_search()
	if _window != null:
		_window.queue_free()
		_window = null
	for old in _nodes.get_children():
		_nodes.remove_child(old)
		old.queue_free()
	_stars.clear()
	_maps.clear()
	_names.clear()
	_hovered = -1
	_set_step(ZOOM_ONE)
	_view = SCREEN
	_reach = SCREEN
	_move_to(Vector2.ZERO)
	_describe()


## 영혼 둘레에 모든 테크를 별로 띄운다.
func _show_all() -> void:
	_clear()
	_open_tech = -1
	_points.text = str(_player.inventory.fate_points)
	_title.text = "TABLE"
	_soul.visible = true
	for bar in _bars:
		bar.visible = false
	var count := Techs.LIST.size()
	for i in count:
		var angle := -PI / 2 + TAU * (i + 0.5) / count
		_add_star(CENTER + Vector2.from_angle(angle) * ORBIT, [CENTER], Techs.LIST[i].name, true, _show_tech.bind(i))
		_maps.append(_small_map(Techs.LIST[i], _stars[i].pos))


## 이미 새긴 별만 모아 만든 작은 별자리. {dots: 별들의 자리, threads: [자리, 자리]}
func _small_map(tech: Dictionary, at: Vector2) -> Dictionary:
	var map := {"dots": [], "threads": []}
	var engraved: Array = tech.stars.filter(_player.techs.is_open)
	if engraved.is_empty():
		return map
	var whole := Rect2(engraved[0].pos, Vector2.ZERO)
	for star: Dictionary in engraved:
		whole = whole.expand(star.pos)
	var zoom := minf(minf(MAP_SIZE.x / maxf(whole.size.x, 1.0), MAP_SIZE.y / maxf(whole.size.y, 1.0)), 0.3)
	# 영혼에서 먼 쪽에 놓는다. 위아래의 별은 위나 아래로, 양옆의 별은 옆으로 비켜난다.
	var out := at - CENTER
	var middle := at + (Vector2(signf(out.x) * MAP_GAP.x, 0) if absf(out.y) < 60.0 else Vector2(0, -MAP_GAP.y if out.y < 0.0 else MAP_GAP.y + 24.0))
	var places := {}
	for star: Dictionary in engraved:
		places[star.id] = middle + (star.pos - whole.get_center()) * zoom
	map.dots = places.values()
	for star: Dictionary in engraved:
		for id: String in star.needs:
			if places.has(id):
				map.threads.append([places[star.id], places[id]])
	return map


## 고른 테크의 갈래를 별자리로 펼친다.
func _show_tech(index: int) -> void:
	var tech := Techs.LIST[index]
	_open_tech = index
	_clear()
	_title.text = tech.name
	_soul.visible = false
	if tech.stars.is_empty():
		_add_star(CENTER, [], tech.name, true)
		_describe()
		return
	for bar in _bars:
		bar.visible = true
	_view = VIEW
	_reach = Rect2()
	var stars := RolePlay.shown_stars(tech)
	var places := {}
	for star: Dictionary in stars:
		places[star.id] = star.pos
	for star: Dictionary in stars + tech.get("blends", []):
		var text: String = SaveData.key_text(star.name) + (" (%d)" % star.cost if star.has("cost") else "")
		_add_star(star.pos, star.get("near", star.get("needs", [])).filter(func(id): return places.has(id)).map(func(id): return places[id]), text, star.get("big", false), _press_star.bind(star), star)
		var half := UiKit.BOLD.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x / 2.0 if star.get("big", false) \
				else UiKit.REGULAR.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x / 2.0
		var around := Rect2(star.pos - Vector2(half, 36), Vector2(half * 2.0, 98)) # 별과 그 아래 이름
		around = around.grow_individual(half * (TEXT_ROOM - 1.0), 0, half * (TEXT_ROOM - 1.0), 0)
		_reach = around if _reach == Rect2() else _reach.merge(around)
	_move_to(ROOT_AT)


## 별자리를 옮긴다. 별들이 화면 밖으로 다 나가지는 않게 한다.
func _move_to(pan: Vector2) -> void:
	var low := _view.end - _reach.end * _zoom
	var high := _view.position - _reach.position * _zoom
	pan.x = clampf(pan.x, low.x, high.x) if low.x <= high.x else (low.x + high.x) / 2.0 # 다 보이면 가운데에 둔다.
	pan.y = clampf(pan.y, low.y, high.y) if low.y <= high.y else (low.y + high.y) / 2.0
	_pan = pan.round()
	_nodes.position = _pan


## 한 단계 키우거나(1) 줄인다(-1). at에 있던 별은 그 자리에 남는다.
func _zoom_by(step: int, at: Vector2) -> void:
	_stop_slide()
	var before := _zoom
	_set_step(clampi(_step + step, _lowest_step(), ZOOM_HIGH))
	var pan := at - (at - _pan) * _zoom / before
	if _open_tech < 0:
		_bars[0].visible = _step > ZOOM_ONE # 커진 별이 제목과 겹치지 않게 한다.
	_move_to(pan)


## 가장 멀리서 보는 배율의 칸 수. 첫 화면은 이미 다 들어와 있으니 줄이지 않는다.
func _lowest_step() -> int:
	if _view == SCREEN:
		return ZOOM_ONE
	var low := ZOOM_LOW
	while low > ZOOM_LOWEST and (_reach.size.x * low > _view.size.x * ZOOM_ONE or _reach.size.y * low > _view.size.y * ZOOM_ONE):
		low -= 1
	return low


## 배율을 정하고 별과 이름을 그에 맞춰 놓는다.
func _set_step(step: int) -> void:
	_step = step
	_zoom = float(step) / ZOOM_ONE
	_unit = maxf(1.0, roundf(PX * _zoom))
	for star in _stars:
		_fit_star(star)


## 자리는 배율대로 옮기고, 글자는 또렷한 크기 가운데 하나로 적는다.
func _fit_star(star: Dictionary) -> void:
	var at: Vector2 = (star.pos * _zoom).round()
	var b: Button = star.button
	b.size = (Vector2(190, 98) if star.big else Vector2(108, 82)) * _zoom
	b.position = at - Vector2(b.size.x / 2.0, (40 if star.big else 34) * _zoom)
	var text: float = TEXT_STEPS.filter(func(t): return _step >= t[0])[0][1]
	var font_size := int((32 if star.big else 24) * text)
	var l: Label = star.label
	l.visible = star.big or _step >= NAMES_FROM
	l.add_theme_font_size_override("font_size", font_size)
	# 라벨의 크기는 글자를 줄인 뒤 늦게 바뀌므로, 가운데 자리를 글꼴의 폭으로 직접 잡는다.
	var font := l.get_theme_font("font")
	var wide := font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var high := font.get_height(font_size)
	l.position = (at + Vector2(-wide / 2.0, (26 if star.big else 14) * _zoom + (36 * text - high) / 2.0)).round()
	_names[star.pos] = Rect2(l.position, Vector2(wide, high)) if l.visible else Rect2()


## 빈 하늘을 끌거나 휠을 굴려 별자리를 옮긴다. Shift를 누르고 굴리면 옆으로 가고, Ctrl을 누르고 굴리면 커지거나 작아진다.
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index not in WHEEL:
		_end_search()
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_move_to(_pan + event.relative)
	elif event is InputEventMouseButton and event.pressed and event.button_index in WHEEL:
		var way: Vector2 = WHEEL[event.button_index]
		if event.ctrl_pressed:
			_zoom_by(int(way.y), event.position)
			return
		var before := _pan
		_move_to(_pan + (Vector2(way.y, 0) if event.shift_pressed else way) * WHEEL_STEP)
		if _pan == before and not event.shift_pressed: # 위아래로 더 갈 곳이 없으면 옆으로 넘긴다.
			_move_to(_pan + Vector2(way.y, 0) * WHEEL_STEP)


func _add_star(at: Vector2, links: Array, text: String, big: bool, action := Callable(), star := {}) -> void:
	var index := _stars.size()
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	for state in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	b.mouse_entered.connect(func():
		_hovered = index
		_thread = 0.0
		_describe())
	b.mouse_exited.connect(func():
		if _hovered == index:
			_hovered = -1
			_describe())
	if action.is_valid():
		b.pressed.connect(action)
	_nodes.add_child(b)
	var l := UiKit.outlined(UiKit.title(text, 32 if big else 24, LIGHT))
	if not big:
		l.add_theme_font_override("font", UiKit.REGULAR)
		l.add_theme_font_size_override("font_size", 24)
	l.add_theme_color_override("font_outline_color", Color("0b0e28"))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nodes.add_child(l)
	if star.get("id", "") == "mat_bro":
		l.add_child(StruckName.new())
	_stars.append({"pos": at, "links": links, "big": big, "phase": randf() * TAU, "star": star, "button": b, "label": l})
	_fit_star(_stars[index])


# --- 찾기 ---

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


## 적은 글을 띄어쓰기로 나눠, 모두 이름이나 효과에 들어 있는 별을 찾는다. 이름에 있는 것을 앞에 놓는다.
## 한 글자도 맞지 않으면 낱자로 풀어 이름에서 다시 찾는다. "거"만 적어도 "검"이 나온다.
func _find() -> void:
	var typed := _search.text.insert(_search.caret_column, DisplayServer.ime_get_text())
	var words := Array(typed.to_lower().split(" ", false))
	var in_name: Array[Dictionary] = []
	var in_text: Array[Dictionary] = []
	var in_parts: Array[Dictionary] = []
	for i in Techs.LIST.size() if not words.is_empty() else 0:
		for star: Dictionary in RolePlay.shown_stars(Techs.LIST[i]) + Techs.LIST[i].get("blends", []):
			var found := {"tech": i, "star": star}
			var name_text := SaveData.key_text(star.name).to_lower()
			var whole := name_text + "\n" + SaveData.key_text(Techs.describe(star)).to_lower()
			if words.all(func(word): return name_text.contains(word)):
				in_name.append(found)
			elif words.all(func(word): return whole.contains(word)):
				in_text.append(found)
			elif in_name.is_empty() and in_text.is_empty():
				var parts := Hangul.split(name_text)
				if words.all(func(word): return parts.contains(Hangul.split(word))):
					in_parts.append(found)
	_results = in_name + in_text
	if _results.is_empty():
		_results = in_parts
	_show_found(typed.strip_edges() != "")


func _show_found(is_typed: bool) -> void:
	for old in _found.get_children():
		_found.remove_child(old)
		old.queue_free()
	_found.visible = is_typed
	if not is_typed:
		return
	if _results.is_empty():
		_found.add_child(UiKit.label("찾은 별이 없습니다", 24, DIM))
	else:
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.custom_minimum_size.y = mini(_results.size(), FOUND_ROWS) * FOUND_ROW
		var list := VBoxContainer.new()
		list.size_flags_horizontal = SIZE_EXPAND_FILL
		list.add_theme_constant_override("separation", 0)
		for i in mini(_results.size(), FOUND_MOST):
			list.add_child(_found_row(i))
		if _results.size() > FOUND_MOST:
			list.add_child(UiKit.label("%d개 더 있습니다. 더 적으면 줄어듭니다" % (_results.size() - FOUND_MOST), 24, DIM))
		scroll.add_child(list)
		_found.add_child(scroll)
	_found.size = Vector2(FOUND_WIDTH, 0) # 줄 수에 맞춰 줄어든다.


## 한 줄: 새긴 별이면 금빛 별, 이름, 테크
func _found_row(index: int) -> Button:
	var star: Dictionary = _results[index].star
	var is_engraved: bool = star.of.all(_player.techs.has) if star.has("of") else _player.techs.is_open(star)
	var b := _sky_button("", _open_found.bind(index), Vector2(0, FOUND_ROW))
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
	row.add_child(UiKit.label(Techs.LIST[_results[index].tech].name, 24, DIM))
	row.mouse_filter = MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 8)
	b.add_child(row)
	return b


## 찾은 별의 테크를 펼치고 설명 창까지 띄운다.
func _open_found(index: int) -> void:
	if index >= _results.size():
		return
	var found := _results[index]
	_show_tech(found.tech)
	_press_star(found.star)


## 글을 적는 동안 다인전의 내 캐릭터가 따라 움직이거나 공격하지 않게, 눌린 조작을 바로 뗀다.
func _input(event: InputEvent) -> void:
	if event is InputEventKey and _search.has_focus():
		for action in TYPING_KEYS:
			Input.action_release(action)
		if event.is_action_pressed("pause"):
			get_viewport().set_input_as_handled()
			_end_search()


# --- 테크 열기 ---

## 별을 옆으로 밀어 놓고 그 곁에 설명 창을 띄운다.
func _press_star(star: Dictionary) -> void:
	var picked := _stars.filter(func(each): return each.star == star)
	if picked.is_empty() or _window != null:
		return
	_end_search()
	_picked = picked[0]
	_pan_before = _pan
	var on_right: bool = _picked.pos.x * _zoom + _pan.x < SCREEN.get_center().x
	var is_engraved := _is_engraved(_picked)
	var action := ""
	var is_ready := false
	if is_engraved and (star.has("space") or star.has("key")) and not star.has("of"):
		var is_book: bool = star.get("skill", "") == "bookmark"
		var is_chosen := _player.techs.is_chosen(star)
		action = "스킬 꽂기" if is_book and is_chosen else "사용 중" if is_chosen else "사용하기"
		is_ready = is_book if is_chosen else _player.techs.can_switch(star)
	elif not is_engraved and star.has("cost") and not star.has("of") and not star.has("waits_for") and not _player.inventory.is_fateless:
		action = "새기기 %d" % star.cost
		is_ready = _player.techs.is_reachable(star) and _player.inventory.fate_points >= star.cost
	elif is_engraved and star.id == "king":
		action = "체력 숫자 켜기" if SaveData.hides_hp else "체력 숫자 끄기"
		is_ready = true
	elif is_engraved:
		action = "각인됨"
	_window = StarWindow.new(_player, star, on_right, "" if action == "각인됨" else _status(star), action, is_ready, is_engraved)
	_window.engraved.connect(_engrave.bind(star))
	_window.used.connect(_use.bind(star))
	_window.closed.connect(_close_window)
	add_child(_window)
	_window.modulate.a = 0.0
	_window.create_tween().tween_property(_window, "modulate:a", 1.0, 0.12)
	_hovered = -1
	_dim_names(true)
	_describe()
	_slide(Vector2(WINDOW_SIDES[0 if on_right else 1], StarWindow.ROOM.get_center().y) - _picked.pos * _zoom)


## 창이 뜨고 닫힐 때 별자리를 부드럽게 옮긴다.
func _slide(to: Vector2) -> void:
	_stop_slide()
	_slider = create_tween()
	_slider.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD).tween_method(func(pan: Vector2):
		_pan = pan.round()
		_nodes.position = _pan, _pan, to, PAN_TIME)


func _stop_slide() -> void:
	if _slider != null:
		_slider.kill()


## 창이 떠 있는 동안 나머지 별의 이름을 어둡게 한다.
func _dim_names(is_dim: bool) -> void:
	for star in _stars:
		star.label.modulate = Color(0.55, 0.56, 0.68) if is_dim and star != _picked else Color.WHITE


func _close_window() -> void:
	if _window == null:
		return
	_window.queue_free()
	_window = null
	_picked = {}
	_dim_names(false)
	_slide(_pan_before)
	_describe()


## 운명점을 써서 별을 새긴다.
func _engrave(star: Dictionary) -> void:
	if not _player.open_tech(star):
		return
	_points.text = str(_player.inventory.fate_points)
	_burst_at = star.pos
	_burst = 0.0
	_burst_color = Crests.colors(Crests.of(star))[0]
	_close_window()
	for id in Skins.finished_by(star, _player.techs):
		if SaveData.add_skin(id):
			add_child(SkinCard.new(id))
			DesktopFire.write_guests()
	for person in _player.favor.finish(star, _player.techs):
		add_child(FavorPicker.new(_player, person))


## 이미 새긴 스킬을 그 키에 놓는다.
func _use(star: Dictionary) -> void:
	if star.id == "king":
		SaveData.hides_hp = not SaveData.hides_hp
		SaveData.save_file()
		_window.queue_free()
		_window = null
		var kept := _pan_before
		_press_star(star) # 버튼의 글을 바꿔 다시 띄운다.
		_pan_before = kept
		return
	_player.techs.switch(star)
	_close_window()
	if star.get("skill", "") == "bookmark":
		add_child(BookmarkPicker.new(_player))


## 가리킨 별의 이름과 상태를 아래에 보여준다. 설명은 별을 누르면 뜨는 창에 있다.
func _describe() -> void:
	_head.text = ""
	_note.text = ""
	_head.position.y = 620.0
	_note.position.y = 652.0
	if _window != null:
		return
	if _open_tech < 0:
		if _hovered >= 0:
			var count: int = _maps[_hovered].dots.size()
			_head.text = "눌러서 펼치기" if count == 0 else "각인한 별 %d개" % count
			_note.text = "" if count == 0 else "눌러서 펼치기"
			_head.position.y = 88.0 # 아래에 놓인 작은 별자리를 가리지 않게 제목 밑에 적는다.
			_note.position.y = 118.0
		return
	if Techs.LIST[_open_tech].stars.is_empty():
		_head.text = "아직 별자리가 그려지지 않았습니다"
		return
	if _hovered < 0:
		_note.text = "하늘을 끌거나 이동 키를 누르면 별자리가 움직입니다\nCtrl을 누르고 휠이나 +, -를 쓰면 커지고 작아집니다"
		return
	var star: Dictionary = _stars[_hovered].star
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
		return "먼저 새길 별: " + ", ".join(star.needs.filter(func(id): return not _player.techs.has(id)).map(func(id): return Techs.LIST[_open_tech].stars.filter(func(each): return each.id == id)[0].name).map(SaveData.key_text))
	if _player.inventory.fate_points < star.cost:
		return "운명점이 모자랍니다"
	return "새길 수 있음"


# --- 그리기 ---

func _process(delta: float) -> void:
	_time += delta
	_thread = minf(_thread + delta * 1.8, 1.0)
	_burst = minf(_burst + delta / BURST_TIME, 1.0)
	var engraved := _hovered >= 0 and _thread >= 1.0
	_mark.modulate.a = move_toward(_mark.modulate.a, 1.0 if engraved else 0.0, delta * 3.0)
	if _window == null and _nodes.position == _pan and not _search.has_focus(): # 창이 떠 있거나 별자리가 미끄러지는 동안에는 옮기지 않는다.
		_move_to(_pan - Input.get_vector("move_left", "move_right", "move_up", "move_down") * PAN_SPEED * delta)
	_soul.scale = Vector2.ONE * snappedf(_zoom, 0.25) # 영혼의 도트도 고른 크기로만 커진다.
	_soul.position = _pan + (CENTER + Vector2(0, snappedf(sin(_time * 1.3) * 7.0, PX))) * _zoom
	queue_redraw()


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
	draw_set_transform(_pan)
	if _open_tech < 0:
		_draw_soul_light()
	for i in _stars.size():
		for link: Vector2 in _stars[i].links:
			_draw_thread(_stars[i], link, i == _hovered)
	for i in _stars.size():
		_draw_star(_stars[i], i == _hovered)
	for map in _maps:
		_draw_map(map)
	if _burst < 1.0:
		_draw_burst()
	if _window != null:
		_draw_picked()


func _dot(at: Vector2, color: Color) -> void:
	draw_rect(Rect2(at.snappedf(PX), Vector2.ONE * PX), color)


## 별자리 위의 자리에 지금 배율의 도트 한 칸을 찍는다. shift는 옆으로 비켜난 칸 수
func _spark(at: Vector2, color: Color, shift := Vector2.ZERO) -> void:
	draw_rect(Rect2((at * _zoom).snappedf(_unit) + shift * _unit, Vector2.ONE * _unit), color)


## 별자리 위의 자리에 둥근 빛을 그린다.
func _glow(at: Vector2, glow: Vector2, color: Color) -> void:
	draw_texture_rect(GLOW, Rect2((at - glow / 2.0) * _zoom, glow * _zoom), false, color)


func _draw_shooting_star() -> void:
	var t := fmod(_time, 6.0) / 0.7
	if t < 1.0:
		var turn := floorf(_time / 6.0)
		var head := Vector2(fmod(turn * 397.0, 900.0) + 200.0 + 340.0 * t, 60.0 + fmod(turn * 131.0, 180.0) + 150.0 * t)
		for i in 16:
			_dot(head - Vector2(9.0, 4.0) * i * 0.8, Color(LIGHT, (1.0 - i / 16.0) * (1.0 - t)))


## 영혼 뒤의 빛과, 영혼에서 피어오르는 빛 알갱이
func _draw_soul_light() -> void:
	var pulse := 1.0 + 0.05 * sin(_time * 1.3)
	var glow := Vector2(384, 432) * pulse
	_glow(CENTER, glow, Color(0.5, 0.52, 1.0, 0.5))
	for w in _wisps:
		var rise := fmod(w.y + _time * 0.11, 1.0)
		var at := CENTER + Vector2(w.x * (1.0 - rise * 0.5) + sin(_time + w.z) * 9.0, 110.0 - rise * 260.0)
		_spark(at, Color(LIGHT, sin(rise * PI) * 0.75))


## 별과 이어진 곳 사이의 빛줄기. 가리키면 별에서 빛이 흘러 새겨진다.
func _draw_thread(star: Dictionary, to: Vector2, hovered: bool) -> void:
	var from: Vector2 = star.pos * _zoom
	var way := to * _zoom - from
	var length := way.length()
	var engraved := _is_engraved(star)
	# 별과 영혼, 글자를 가리지 않게 양 끝을 비운다.
	var end := length - (72.0 if _open_tech < 0 else 24.0) * _zoom
	var name_box: Rect2 = _names.get(star.pos, Rect2())
	var next_box: Rect2 = _names.get(to, Rect2())
	var colors := Crests.colors(Crests.of(star.star)) if _open_tech >= 0 else [LIGHT]
	var is_near := _open_tech < 0 or _player.techs.is_reachable(star.star)
	var count := 0
	var bright := 0.55 if _step >= ZOOM_ONE else 0.75 # 멀리서 보면 점이 작아지는 만큼 밝힌다.
	var at := (28.0 if _open_tech < 0 else 24.0) * _zoom
	while at < end:
		var part := at / end
		var lit := engraved or hovered and part <= _thread
		# 색이 여럿이면 번갈아 나온다. 새긴 별의 빛줄기는 꽉 찬다.
		var tint: Color = colors[count / (8 if lit else 4) % colors.size()]
		count += 1
		var color := Color(tint, bright + 0.2 * sin(_time * 2.0 - part * 9.0) if is_near else bright * 0.75)
		if lit:
			color = Color(tint if _open_tech >= 0 else UiKit.GOLD, 0.95)
		elif tint.get_luminance() < DARK * 2.0:
			color.a = 0.95
		var spot := (from + way * at / length).snappedf(_unit)
		if name_box.has_point(spot) or next_box.has_point(spot):
			color.a *= 0.4
		draw_rect(Rect2(spot, Vector2.ONE * _unit), color)
		at += _unit * (1.0 if lit else 2.0)


func _draw_map(map: Dictionary) -> void:
	for ends: Array in map.threads:
		var length: float = ends[0].distance_to(ends[1])
		for step in range(0, int(length), 5):
			_spark(ends[0].lerp(ends[1], step / length), Color(UiKit.GOLD, 0.45))
	for i in map.dots.size():
		var at: Vector2 = map.dots[i]
		var shine := 0.5 + 0.5 * sin(_time * 1.6 + i * 1.7)
		_glow(at, Vector2.ONE * 30.0, Color(UiKit.GOLD, 0.25 + 0.2 * shine))
		_spark(at, UiKit.CREAM)
		for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			_spark(at, UiKit.GOLD, side)


## 새긴 별인지. 첫 화면에서는 별을 하나라도 새긴 테크인지
func _is_engraved(star: Dictionary) -> bool:
	if _open_tech < 0:
		return not _maps[_stars.find(star)].dots.is_empty()
	if star.star.has("of"):
		return star.star.of.all(_player.techs.has)
	return not star.star.is_empty() and _player.techs.is_open(star.star)


## 별 둘레의 은은한 별빛. 주인의 상징 색이고, 색이 여럿이면 조금씩 비껴 겹친다.
func _draw_halo(star: Dictionary, is_strong: bool, shine: float) -> void:
	var is_open := _is_engraved(star)
	var is_near: bool = star.star.is_empty() or star.star.has("of") or _player.techs.is_reachable(star.star)
	var colors := Crests.colors(Crests.of(star.star))
	var wide := (46.0 if star.big else 34.0 if is_open else 25.0) * (1.25 if is_strong else 1.0) * 2.0
	var power := (0.6 if is_open or is_strong else 0.46 if is_near else 0.3) + shine
	for i in colors.size():
		var off := Vector2.from_angle(-2.4 + TAU * i / colors.size()) * wide * 0.15 if colors.size() > 1 else Vector2.ZERO
		var dark: bool = colors[i].get_luminance() < DARK
		_glow(star.pos + off, Vector2.ONE * wide * (0.85 if colors.size() > 1 else 1.0), Color(colors[i], power * (1.5 if dark else 1.0)))


## 창에 띄운 별. 나머지 별자리는 어둡게 하고, 별에서 창까지 빛줄기를 잇는다.
func _draw_picked() -> void:
	draw_rect(Rect2(-_pan + Vector2(0, 84), SCREEN.size - Vector2(0, 84)), SHADE)
	_draw_halo(_picked, true, 0.1)
	var texture: Texture2D = STAR_BIG if _picked.big else STAR_SMALL
	var at: Vector2 = _picked.pos * _zoom
	var side := texture.get_size() * _unit
	draw_texture_rect(texture, Rect2((at - side / 2.0).round(), side), false, UiKit.GOLD)
	var edge := (_window.panel.position.x if at.x + _pan.x < _window.panel.position.x else _window.panel.end.x) - _pan.x
	var way := signf(edge - at.x)
	var count := 0
	for far in range(40, int(absf(edge - at.x)) - 4, 9):
		draw_rect(Rect2(Vector2(at.x + way * far, at.y).snappedf(PX), Vector2.ONE * PX), Color(_window.colors[count / 4 % _window.colors.size()], 0.9))
		count += 1


## 별을 새기는 순간 사방으로 퍼지는 빛
func _draw_burst() -> void:
	var fade := 1.0 - _burst
	var glow := Vector2.ONE * (120.0 + 260.0 * _burst)
	_glow(_burst_at, glow, Color(_burst_color, fade * 0.8))
	for i in 24:
		var far := (150.0 if i % 2 == 0 else 95.0) * sqrt(_burst)
		_spark(_burst_at + Vector2.from_angle(TAU * i / 24.0) * far, Color(UiKit.CREAM, fade))


func _draw_star(star: Dictionary, hovered: bool) -> void:
	var texture: Texture2D = STAR_BIG if star.big else STAR_SMALL
	var shine := 0.5 + 0.5 * sin(_time * 1.6 + star.phase)
	var color := DIM.lerp(LIGHT, 0.35 + 0.4 * shine)
	if hovered or _is_engraved(star):
		color = UiKit.GOLD
	elif not star.star.is_empty() and not _player.techs.is_reachable(star.star):
		color = DIM.darkened(0.25) # 아직 열 수 없는 별은 흐리다.
	if _open_tech < 0:
		_glow(star.pos, Vector2.ONE * (144.0 if star.big else 84.0) * (1.25 if hovered else 1.0), Color(color, 0.32 + 0.16 * shine))
	else:
		_draw_halo(star, hovered, 0.08 * shine)
	var side := texture.get_size() * _unit
	draw_texture_rect(texture, Rect2((star.pos * _zoom - side / 2.0).round(), side), false, color)


# --- 닫기 ---

func _go_back() -> void:
	if _window != null:
		_close_window()
	elif _open_tech >= 0:
		_show_all()
	else:
		queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_go_back()
	elif event.is_action_pressed("table"):
		get_viewport().set_input_as_handled()
		queue_free()
	elif event is InputEventKey:
		if event.pressed and event.ctrl_pressed and event.keycode in ZOOM_KEYS:
			_zoom_by(ZOOM_KEYS[event.keycode], SCREEN.get_center())
		get_viewport().set_input_as_handled() # 뒤에 열려 있는 프로필 창이 반응하지 않게 한다.

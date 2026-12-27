class_name RemielDoom
extends CanvasLayer
## 사의 경계에서 4가 나왔을 때 쓴 사람의 화면에만 보이는 연출: 검붉은 화면을 가르는 실루엣, 벨 때마다 튀는 붉은 획, 붓글씨 死.
## 판정에는 손대지 않는다. 빨간 영역과 캐릭터는 이 위에 한 번 더 그려서 가려지지 않는다.

const SHAPE := "res://assets/effects/remi_doom_shape.png" ## 네 장면: 벨 때마다 한 장면
const WORD := "res://assets/effects/remi_doom_word.png" ## 여덟 장면: 획 순서대로
const RAY := "res://assets/effects/remi_doom_ray.png" ## 가로 다섯 장면, 세로 네 가지
const DOT := 3.0 ## 도트 하나의 화면 크기. 캐릭터의 도트와 같다.
const WORD_DOT := 4.0 ## 글자는 화면을 덮도록 조금 더 크게
const ZONE_DEPTH := 0.62 ## 연출 위에 비치는 빨간 영역과 적의 진하기. 글자도 함께 읽히게 한다.
const FOE_DEPTH := 0.75

var _shape: Texture2D = load(SHAPE)
var _word: Texture2D = load(WORD)
var _ray: Texture2D = load(RAY)
var _player: Player
var _enemies: Array[Enemy]
var _veil := ColorRect.new()
var _art := Node2D.new()
var _over := CanvasLayer.new() ## 연출에 가려지면 안 되는 것들
var _zones: DangerView
var _shapes := Node2D.new()
var _passed := 0.0
var _cuts: Array[float] = [] ## 벤 때


func _init(player: Player, danger: Danger, enemies: Array[Enemy]) -> void:
	layer = 0
	_player = player
	_enemies = enemies
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_veil.material = ShaderMaterial.new()
	_veil.material.shader = preload("res://scripts/game/remiel_doom.gdshader")
	add_child(_veil)
	_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_art.scale = Vector2.ONE * DOT
	_art.draw.connect(_draw_art)
	add_child(_art)
	_over.layer = 0
	_over.follow_viewport_enabled = true
	_zones = DangerView.new(danger)
	_over.add_child(_zones)
	_shapes.draw.connect(_draw_shapes)
	_over.add_child(_shapes)
	tree_exited.connect(func(): if is_instance_valid(_over): _over.queue_free())
	_step()


## 가려지면 안 되는 것들의 층. 연출보다 뒤에 놓아야 위에 그려진다.
func sight() -> CanvasLayer:
	return _over


## 한 번 벨 때마다 부른다.
func cut() -> void:
	_cuts.append(_passed)


func _process(delta: float) -> void:
	_passed += delta
	if _passed >= Balance.REMI_DOOM_TIME:
		queue_free()
		return
	_step()


func _step() -> void:
	var depth := minf(_passed / Balance.REMI_DOOM_IN, _left(Balance.REMI_DOOM_TIME, Balance.REMI_DOOM_OUT))
	_veil.material.set_shader_parameter("depth", clampf(depth, 0.0, 1.0))
	_veil.material.set_shader_parameter("passed", _passed)
	_zones.modulate.a = clampf(depth, 0.0, 1.0) * ZONE_DEPTH
	_shapes.modulate.a = clampf(depth, 0.0, 1.0)
	_art.queue_redraw()
	_shapes.queue_redraw()


## until에 다 걷히도록 time에 걸쳐 1에서 0으로 줄어드는 값
func _left(until: float, time: float) -> float:
	return clampf((until - _passed) / time, 0.0, 1.0)


func _draw_art() -> void:
	var view := _veil.get_viewport_rect().size / DOT
	# 실루엣: 왼쪽에서 미끄러져 들어와 가운데를 비켜 지나간다.
	var gone := Balance.REMI_DOOM_WORD + 0.1
	if _passed < gone:
		var slide := 1.0 - pow(1.0 - clampf(_passed / gone, 0.0, 1.0), 2.0)
		_draw_cell(_shape, Vector2i(4, 1), Vector2i(clampi(_cuts.size() - 1, 0, 3), 0), Vector2(lerpf(-60.0, view.x * 0.3, slide), view.y * 0.5), 0.92 * _left(gone, 0.12))
	for i in _cuts.size():
		var age := (_passed - _cuts[i]) / Balance.REMI_DOOM_RAY
		if age < 1.0:
			_draw_cell(_ray, Vector2i(5, 4), Vector2i(int(age * 5.0), i % 4), view * Vector2(0.46 + 0.05 * i, 0.46), 0.95)
	var since := _passed - Balance.REMI_DOOM_WORD
	var end := Balance.REMI_DOOM_WORD + Balance.REMI_DOOM_WORD_TIME
	if since >= 0.0 and _passed < end:
		_draw_cell(_word, Vector2i(8, 1), Vector2i(mini(int(since / Balance.REMI_DOOM_WRITE * 8.0), 7), 0), view / 2.0, 0.92 * _left(end, 0.12), WORD_DOT / DOT)


func _draw_cell(sheet: Texture2D, cells: Vector2i, cell: Vector2i, center: Vector2, alpha: float, size := 1.0) -> void:
	var part := sheet.get_size() / Vector2(cells)
	var shown := part * size
	_art.draw_texture_rect_region(sheet, Rect2((center - shown / 2.0).round(), shown), Rect2(Vector2(cell) * part, part), Color(1.0, 1.0, 1.0, alpha))


## 나와 시야 안의 적을 연출 위에 한 번 더 그린다.
func _draw_shapes() -> void:
	var figures: Array[Node2D] = []
	figures.append_array(_enemies.filter(func(enemy): return is_instance_valid(enemy) and not enemy.is_unseen() and enemy.is_visible_in_tree() and enemy.position.distance_to(_player.position) <= _player.sight()))
	if not _player.is_hidden():
		figures.append(_player)
	figures.sort_custom(func(a, b): return a.position.y < b.position.y)
	for figure in figures:
		var tint := Color(1.0, 1.0, 1.0, FOE_DEPTH if figure is Enemy else 1.0)
		for s: Sprite2D in figure.figure() if figure is Enemy else _player.hero.parts():
			if s.is_visible_in_tree() and s.texture:
				FarFigures.draw_sprite(_shapes, s, s.modulate * s.self_modulate * (s.get_parent() as CanvasItem).modulate * tint)

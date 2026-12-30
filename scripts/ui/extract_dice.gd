class_name ExtractDice
extends Control
## 주사위 연출. 나온 수가 6을 넘을 수 있으면 주사위 여러 개를 굴려 합친다.
## - POINTS: 아이템이 갈려 가루가 되고, 가루가 주사위로 뭉쳐 구른 뒤 나온 눈만큼 운명점을 얻는다.
## - MAKE: 갈린 가루가 강화 주사위로 뭉친다. 눈은 아직 정해지지 않아 모서리가 앞을 본 채 멈춘다.
## - ENHANCE: 강화 주사위를 굴린다. points와 함께 stat이 들어 있다.
## - FUEL: POINTS처럼 구르고, 나온 눈만큼 모닥불이 살아난다.
## 결과는 이미 정해져 있고 여기서는 보여주기만 한다. 누르면 건너뛰고, 끝난 뒤 누르면 닫힌다.

signal landed(total: int) ## 주사위가 모두 멈췄다. 한 번만 보낸다.

enum Mode { POINTS, MAKE, ENHANCE, FUEL }

const PX := UiKit.PX
const SCREEN := Vector2(1280, 720)
const GRIND := 0.6 ## 갈리는 시간
const GATHER := 0.25 ## 가루가 모이는 시간
const ROLL := 1.0 ## 구르는 시간
const LENGTH := GRIND + GATHER + ROLL
const SPREAD := 0.7 ## 첫 주사위와 마지막 주사위의 시작 차이(최대)
const GRITS := 20
const UNDECIDED := 0.75 ## 눈이 정해지지 않은 주사위가 기울어져 멈추는 각도

var _rolls: Array[Dictionary]
var _mode: Mode
var _cells: Array[Dictionary] = [] ## 아이템마다 {at, dice: [{at, value, axis, turns}], delay}
var _side := 30.0 ## 주사위 한 변(도트)
var _time := 0.0
var _end := 0.0
var _total := 0
var _grits: Array[Vector2] = []
var _canvas := Node2D.new() ## 도트 한 칸이 1인 작은 화면. 3배로 키워 보여준다.
var _sum := UiKit.outlined(UiKit.title("", 64, UiKit.GOLD))
var _hint := UiKit.outlined(UiKit.title("", 24, UiKit.MUTED))


func _init(rolls: Array[Dictionary], mode := Mode.POINTS) -> void:
	_rolls = rolls
	_mode = mode
	_time = GRIND if mode == Mode.ENHANCE else 0.0 # 갈아 낼 아이템이 없다.


func _ready() -> void:
	UiKit.cover(self, 0.85)
	mouse_filter = Control.MOUSE_FILTER_STOP
	for shade in get_children():
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var small := SubViewport.new()
	small.size = Vector2i((SCREEN / PX).ceil())
	small.transparent_bg = true
	small.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	small.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(small)
	_canvas.draw.connect(_draw_dice)
	small.add_child(_canvas)
	var view := TextureRect.new()
	view.texture = small.get_texture()
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.stretch_mode = TextureRect.STRETCH_KEEP
	view.scale = Vector2.ONE * PX
	add_child(view)
	for i in GRITS:
		_grits.append(Vector2(randf_range(-1.0, 1.0), randf()))
	var bottom := _arrange()
	_end = _cells[-1].delay + LENGTH
	for line: Array in [[_sum, bottom + 10.0, 80.0, 590.0], [_hint, bottom + 96.0, 34.0, 676.0]]:
		line[0].position = Vector2(0, minf(line[1], line[3]))
		line[0].size = Vector2(SCREEN.x, line[2])
		line[0].mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(line[0])


## 주사위 자리를 정하고 아래쪽 끝의 높이를 돌려준다. 많으면 작게, 여러 줄로 놓는다.
func _arrange() -> float:
	var counts: Array[int] = []
	var dice := 0
	for roll in _rolls:
		counts.append(ceili(_highest(roll.item) / 6.0))
		dice += counts[-1]
		_total += int(roll.get("points", 1))
	_side = 30.0 if dice <= 8 else 20.0 if dice <= 24 else 12.0
	var step := roundf(_side * 1.5)
	var gap := roundf(_side * 0.35)
	var lines: Array[Array] = [[]]
	var width := 0.0
	for i in _rolls.size():
		var need := counts[i] * step + gap
		if width + need > SCREEN.x / PX - 16.0:
			lines.append([])
			width = 0.0
		lines[-1].append(i)
		width += need
	var top := 112.0 - (lines.size() - 1) / 2.0 * step
	for row in lines.size():
		var row_width := -gap
		for i: int in lines[row]:
			row_width += counts[i] * step + gap
		var x := (SCREEN.x / PX - row_width) / 2.0
		for i: int in lines[row]:
			var at := Vector2(x + counts[i] * step / 2.0, top + row * step).round()
			_cells.append({"at": at, "dice": _split(_rolls[i].get("points", 5), counts[i], at, step), "delay": minf(0.12, SPREAD / _rolls.size()) * i})
			x += counts[i] * step + gap
	return (top + (lines.size() - 1) * step + _side) * PX


## 한 번에 나올 수 있는 가장 큰 수
func _highest(item: Dictionary) -> int:
	match _mode:
		Mode.MAKE: return 6
		Mode.ENHANCE: return Items.enhance_range(item.grade)[1]
	return Items.point_range(item)[1]


## 나온 수를 주사위 count개의 눈으로 나눈다.
func _split(points: int, count: int, at: Vector2, step: float) -> Array:
	var values := []
	for k in range(count - 1, -1, -1): # k는 뒤에 남은 주사위의 수
		values.append(randi_range(maxi(1, points - k * 6), mini(6, points - k)))
		points -= values[-1]
	var result := []
	for k in count:
		result.append({
			"at": at + Vector2((k - (count - 1) / 2.0) * step, 0),
			"value": values[k],
			"axis": Vector3(randf_range(-0.5, 0.5), 1.0, randf_range(-0.4, 0.4)).normalized(),
			"turns": randf_range(1.6, 2.2) * TAU,
		})
	return result


func _process(delta: float) -> void:
	var was_rolling := _time < _end
	var was_still := _time < GRIND + GATHER
	_time += delta
	if was_still and was_rolling and _time >= GRIND + GATHER:
		Sfx.play("dice")
	if was_rolling and _time >= _end:
		_finish()
	_canvas.queue_redraw()


func _finish() -> void:
	_time = maxf(_time, _end)
	_sum.text = _result()
	_hint.text = "눌러서 계속"
	landed.emit(_total)
	_sum.pivot_offset = _sum.size / 2.0
	_sum.scale = Vector2.ONE * 1.3
	create_tween().tween_property(_sum, "scale", Vector2.ONE, 0.18)


func _result() -> String:
	match _mode:
		Mode.MAKE: return "강화 주사위 +%d" % _total
		Mode.ENHANCE: return "%s +%d" % [PlayerStats.NAMES[_rolls[0].stat], _total]
	return "모닥불 +%d%%" % _total if _mode == Mode.FUEL else "운명점 +%d" % _total


func _advance() -> void:
	if _time < _end:
		_time = _end
		_finish()
	else:
		queue_free()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_advance()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		get_viewport().set_input_as_handled()
		if event.pressed and not event.echo:
			_advance()


# --- 그리기 (단위는 도트) ---

func _draw_dice() -> void:
	for i in _cells.size():
		var cell := _cells[i]
		var t: float = _time - cell.delay
		var color := Items.color(_rolls[i].item)
		if t < GRIND:
			_draw_grind(cell.at, _rolls[i].item, maxf(t, 0.0) / GRIND, color)
		elif t < GRIND + GATHER:
			for die: Dictionary in cell.dice:
				_draw_gather(_start(die), (t - GRIND) / GATHER, color)
		else:
			for die: Dictionary in cell.dice:
				_draw_die(die, _start(die), minf((t - GRIND - GATHER) / ROLL, 1.0), color)


## 주사위는 제자리보다 왼쪽에서 뭉쳐 굴러 들어온다.
func _start(die: Dictionary) -> Vector2:
	return die.at - Vector2(_side * 2.2, 0)


## 아이템이 떨리면서 아래에서부터 갈려 나간다.
func _draw_grind(at: Vector2, item: Dictionary, t: float, color: Color) -> void:
	var texture := Items.icon(item)
	var zoom := 2.0 if _side >= 20.0 else 1.0
	var full := texture.get_size() * zoom
	var line := at.y + full.y / 2.0
	var left := snappedf(full.y * (1.0 - t), zoom)
	var shake := roundf(sin(_time * 90.0 + at.x)) if t > 0.0 else 0.0
	if left > 0.0:
		_canvas.draw_texture_rect_region(texture, Rect2(at.x - full.x / 2.0 + shake, line - left, full.x, left), Rect2(0, 0, texture.get_width(), left / zoom), Items.tint(item))
	for k in GRITS:
		var age := t * 3.0 - _grits[k].y
		if age < 0.0:
			continue
		age = fmod(age, 1.0)
		var spray := Vector2(_grits[k].x * 9.0 * (0.4 + age), (-14.0 * sin(age * PI) + 6.0 * age) * (0.4 + absf(_grits[k].x) * 0.6)) * zoom
		_grit(Vector2(at.x, line) + spray, color, k, 1.0 - age * 0.6)


## 흩어진 가루가 소용돌이치며 한곳으로 모인다.
func _draw_gather(at: Vector2, t: float, color: Color) -> void:
	for k in GRITS:
		var angle := TAU * k / GRITS + t * 4.0
		_grit(at + Vector2.from_angle(angle) * (1.0 - t) * _side * (0.8 + 0.6 * _grits[k].y), color, k, 1.0)


func _grit(at: Vector2, color: Color, k: int, alpha: float) -> void:
	var shade := color.darkened(0.35) if k % 3 == 0 else color.lightened(0.3) if k % 3 == 1 else color
	_canvas.draw_rect(Rect2(at.round(), Vector2.ONE * (2.0 if k % 4 == 0 else 1.0)), Color(shade, alpha))


## 튀며 굴러와 정해진 눈이 앞을 보고 멈춘다. 구르는 만큼 눈도 함께 돌아간다.
func _draw_die(die: Dictionary, from: Vector2, t: float, color: Color) -> void:
	var rest := pow(1.0 - t, 2.0) # 남은 거리의 비율
	var ground: Vector2 = (die.at as Vector2).lerp(from, rest)
	var hop := absf(sin(t * PI * 2.5)) * _side * 0.7 * (1.0 - t)
	var shadow := Rect2((ground + Vector2(-_side * 0.55, _side * 0.62)).round(), Vector2(_side * 1.1, maxf(_side * 0.14, 2.0)).round())
	_canvas.draw_rect(shadow, Color(0, 0, 0, 0.45))
	var basis := DiceCube.pose(die.value, die.axis, -rest * float(die.turns) + (UNDECIDED if _mode == Mode.MAKE else 0.0))
	DiceCube.draw(_canvas, (ground - Vector2(0, hop)).round(), _side, basis, color.lightened(0.18))

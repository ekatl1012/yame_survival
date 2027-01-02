class_name GlitchName
extends Node
## 글자에 적힌 "시오미 요루"가 이따금 지직거리며 "아라야"로 보이게 한다. 이미 아라야가 적힌 스킨 이름은 두 이름이 자리를 바꾼다.
## 게임의 모든 Label을 스스로 찾아 덧그리므로 화면마다 따로 할 일이 없다. 글을 직접 그리는 곳(TABLE)은 write()를 부른다.
## 보이는 모습만 바꾼다. 글과 글자의 자리는 그대로라 화면이 흔들리지 않고, 저장과 통신, 찾기에는 본래 이름이 쓰인다.

const NAME := "시오미 요루"
const OTHER := "아라야"
const FULL := "시오미 요루 - [ 아라야 ]"
const FULL_OTHER := "아라야 - [ 시오미 요루 ]" ## 글자가 같아 폭도 같다.

const EVERY := 3000 ## 되풀이하는 시간(ms)
const SPLIT := 40 ## 바뀌기 앞뒤로 색만 어긋나는 시간(ms)
const TURNED := 140 ## 다른 이름이 보이는 시간(ms)
const SHAKE := 35 ## 어긋나는 쪽이 바뀌는 시간(ms)
const RED := Color("ff2848")
const BLUE := Color("30e0ff")
const MOST := 8 ## 한 Label에서 가릴 수 있는 자리의 수

enum Look { PLAIN, SPLIT, TURNED }

static var _hide: Shader

var _labels := {} ## Label의 번호 -> true
var _shades: Array[Shade] = []
var _is_on := false


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	process_priority = 100
	get_tree().node_added.connect(_on_node)


func _on_node(node: Node) -> void:
	if node is Label:
		_labels[node.get_instance_id()] = true


func _process(_delta: float) -> void:
	var is_on := look() != Look.PLAIN
	if is_on and not _is_on:
		_start()
	elif not is_on and _is_on:
		_stop()
	_is_on = is_on


func _start() -> void:
	for id: int in _labels.keys():
		var label := instance_from_id(id) as Label
		if label == null or not label.is_inside_tree(): # 다시 붙으면 다시 적힌다.
			_labels.erase(id)
		elif label.text.contains(OTHER) or label.text.contains("시오미"):
			if label.is_visible_in_tree() and label.material == null and not spots(label.text).is_empty():
				var shade := Shade.new()
				label.add_child(shade, false, Node.INTERNAL_MODE_BACK)
				_shades.append(shade)


func _stop() -> void:
	for shade in _shades:
		if is_instance_valid(shade):
			shade.finish()
	_shades.clear()


## 지금의 모습
static func look() -> Look:
	var at := Time.get_ticks_msec() % EVERY - (EVERY - SPLIT * 2 - TURNED)
	if at < 0:
		return Look.PLAIN
	return Look.TURNED if at >= SPLIT and at < SPLIT + TURNED else Look.SPLIT


## 글에서 바꿀 자리들 [처음, 길이]. 줄이 바뀌어 나뉜 이름도 찾는다.
static func spots(text: String) -> Array[Vector2i]:
	var list: Array[Vector2i] = []
	var flat := text.replace("\n", " ")
	var at := flat.find(NAME)
	while at >= 0:
		var length := FULL.length() if flat.substr(at, FULL.length()) == FULL else NAME.length()
		list.append(Vector2i(at, length))
		at = flat.find(NAME, at + length)
	return list


## 한 줄의 글을 직접 그리는 곳에서 draw_string 대신 부른다. at은 글이 시작하는 밑줄 자리
static func write(on: CanvasItem, font: Font, at: Vector2, text: String, size: int, color: Color, edge := 0, edge_color := Color.BLACK) -> void:
	var found := spots("" if look() == Look.PLAIN else text)
	var bits: Array = [] # 그대로 그릴 [글, 자리]
	var odd: Array = [] # 어긋나게 그릴 [글, 자리]
	var from := 0
	for spot in found:
		bits.append([text.substr(from, spot.x - from), at + Vector2(_wide(font, text.left(from), size), 0)])
		var left := at + Vector2(_wide(font, text.left(spot.x), size), 0)
		odd.append_array(_odd(font, text.substr(spot.x, spot.y), left, _wide(font, text.substr(spot.x, spot.y), size), size))
		from = spot.x + spot.y
	bits.append([text.substr(from), at + Vector2(_wide(font, text.left(from), size), 0)])
	for bit: Array in bits:
		if edge > 0:
			on.draw_string_outline(font, bit[1], bit[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size, edge, edge_color)
	for bit: Array in bits:
		on.draw_string(font, bit[1], bit[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
	_paint(on, font, odd, size, color, edge, edge_color)


static func _wide(font: Font, text: String, size: int) -> float:
	return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


## 이름 하나를 그릴 조각들. 짧은 이름은 글자를 조금 벌려 본래 이름의 자리 가운데에 놓는다.
static func _odd(font: Font, text: String, at: Vector2, wide: float, size: int) -> Array:
	if look() == Look.SPLIT:
		return [[text, at]]
	if text == FULL:
		return [[FULL_OTHER, at]]
	var list := []
	var spare := wide - _wide(font, OTHER, size)
	var gap := spare * 0.18
	for i in OTHER.length():
		list.append([OTHER[i], (at + Vector2(spare / 2.0 + gap * (i - 1) + _wide(font, OTHER.left(i), size), 0)).round()])
	return list


## 빨강과 하늘색을 양옆으로 어긋나게 깔고 그 위에 본래 색으로 그린다.
static func _paint(on: CanvasItem, font: Font, bits: Array, size: int, color: Color, edge: int, edge_color: Color) -> void:
	var step := maxf(roundf(size / 12.0), 1.0) * (1.0 if int(Time.get_ticks_msec() / float(SHAKE)) % 2 == 0 else -1.0)
	for bit: Array in bits:
		if edge > 0:
			on.draw_string_outline(font, bit[1], bit[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size, edge, edge_color)
	for layer: Array in [[Vector2(-step, 0), Color(RED, color.a)], [Vector2(step, 0), Color(BLUE, color.a)], [Vector2.ZERO, color]]:
		for bit: Array in bits:
			on.draw_string(font, bit[1] + layer[0], bit[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size, layer[1])


## 본래 글자를 가리는 셰이더
static func _hider() -> Shader:
	if _hide == null:
		_hide = Shader.new()
		_hide.code = "shader_type canvas_item;
uniform vec4 spots[%d];
uniform int count = 0;
varying vec2 at;
void vertex() { at = VERTEX; }
void fragment() {
	for (int i = 0; i < count; i++)
		if (at.x >= spots[i].x && at.y >= spots[i].y && at.x < spots[i].z && at.y < spots[i].w) discard;
}" % MOST
	return _hide


## Label 하나에 잠깐 붙어, 이름을 가리고 그 위에 어긋난 이름을 그린다.
class Shade extends Control:
	var _label: Label
	var _text := ""

	func _ready() -> void:
		_label = get_parent()
		_text = _label.text
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = _label.texture_filter
		self_modulate = _label.self_modulate
		process_mode = Node.PROCESS_MODE_ALWAYS
		_label.material = ShaderMaterial.new()
		_label.material.shader = GlitchName._hider()

	func _process(_delta: float) -> void:
		queue_redraw()

	func finish() -> void:
		hide()
		_label.material = null
		queue_free()

	func _draw() -> void:
		if _label.material == null:
			return
		var hidden := PackedVector4Array()
		if _label.text == _text and _label.visible_characters < 0: # 그사이 글이 바뀌었으면 그대로 둔다.
			var font := _label.get_theme_font("font")
			var size_ := _label.get_theme_font_size("font_size")
			var edge := _label.get_theme_constant("outline_size")
			var bits := []
			for spot in GlitchName.spots(_text):
				var parts := _parts(spot)
				if parts.is_empty() or hidden.size() + parts.size() > GlitchName.MOST:
					continue
				for i in parts.size():
					var box: Rect2 = parts[i].box
					hidden.append(Vector4(box.position.x - 1.0, box.position.y - edge, box.end.x + 1.0, box.end.y + edge))
					var at := box.position + Vector2(0, font.get_ascent(size_))
					if parts.size() == 1 or GlitchName.look() == GlitchName.Look.SPLIT or spot.y != GlitchName.NAME.length():
						bits.append_array(GlitchName._odd(font, parts[i].text, at, box.size.x, size_) if parts.size() == 1 else [[parts[i].text, at]])
					elif i == 0: # 두 줄로 나뉜 이름은 앞줄의 세 글자가 바뀌고 뒷줄은 잠깐 빈다.
						bits.append([GlitchName.OTHER, at])
			GlitchName._paint(self, font, bits, size_, _label.get_theme_color("font_color"), edge, _label.get_theme_color("font_outline_color"))
		_label.material.set_shader_parameter("count", hidden.size())
		hidden.resize(GlitchName.MOST)
		_label.material.set_shader_parameter("spots", hidden)

	## 이름이 차지한 자리를 줄마다 나눈 것 {text, box}. 다 보이지 않으면 빈 목록
	func _parts(spot: Vector2i) -> Array:
		var list := []
		for i in range(spot.x, spot.x + spot.y):
			if _text[i] == "\n":
				continue
			var one := _label.get_character_bounds(i)
			if not one.has_area():
				if _text[i] == " ": # 줄 끝의 빈칸
					continue
				return []
			if list.is_empty() or not is_equal_approx(list[-1].box.position.y, one.position.y):
				list.append({"text": "", "box": one})
			list[-1].text += _text[i]
			list[-1].box = list[-1].box.merge(one)
		return list

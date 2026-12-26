class_name BloodVeil
extends CanvasLayer
## 튀는 피: 보스 실라가 화면에 튀긴 피가 정해진 넓이만큼 앞을 가린다. 내 둘레와 체력 표시는 가리지 않는다.
## 짐승의 감각이 있으면 피 너머의 실라와 빨간 영역이 비쳐 보인다.

const SPLATS: Array[Texture2D] = [preload("res://assets/effects/blood_splat0.png"), preload("res://assets/effects/blood_splat1.png"), preload("res://assets/effects/blood_splat2.png"), preload("res://assets/effects/blood_splat3.png"), preload("res://assets/effects/blood_splat4.png"), preload("res://assets/effects/blood_splat5.png")]
const DOT := 2 ## 도트 하나의 화면 크기
const HOLE := 46.0 ## 내 둘레에 비워 두는 반지름(도트)
const COUNT_AT := 8 ## 넓이는 이만큼 줄인 그림에서 센다.
const FADE := 0.8

var _player: Player
var _sheet := TextureRect.new()
var _through: BloodSight
var _left := 0.0
var _passed := 0.0


func _init(player: Player, danger: Danger, enemies: Array[Enemy]) -> void:
	layer = 0
	_player = player
	_sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sheet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sheet.material = ShaderMaterial.new()
	_sheet.material.shader = preload("res://scripts/game/blood_veil.gdshader")
	_sheet.visible = false
	add_child(_sheet)
	_through = BloodSight.new(player, danger, enemies)


## 피 너머를 비추는 층. 피보다 위에 놓는다.
func sight() -> CanvasLayer:
	return _through


## 화면의 cover만큼을 피로 덮는다.
func splash(cover: float) -> void:
	var size := Vector2i(_sheet.get_viewport_rect().size) / DOT
	var picture := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var hole := _hole() * Vector2(size)
	for i in 90:
		if covered(picture, hole) >= cover:
			break
		var splat: Image = SPLATS[randi() % (SPLATS.size() if i > 2 else 3)].get_image()
		if splat.is_compressed():
			splat.decompress()
		splat.convert(Image.FORMAT_RGBA8)
		if randf() < 0.5:
			splat.flip_x()
		var half := splat.get_size() / 2
		var at := Vector2i(randi_range(0, size.x), randi_range(0, size.y))
		if Vector2(at).distance_to(hole) < HOLE + half.x * 0.45: # 비워 둘 자리에 거의 가려질 얼룩은 놓지 않는다.
			continue
		picture.blend_rect(splat, Rect2i(Vector2i.ZERO, splat.get_size()), at - half)
	_sheet.texture = ImageTexture.create_from_image(picture)
	_sheet.material.set_shader_parameter("dots", Vector2(size))
	_sheet.material.set_shader_parameter("radius", HOLE)
	_left = Balance.VBOSS_SPLASH_TIME
	_passed = 0.0


## 비워 둔 자리를 뺀 그림이 화면을 덮은 비율
static func covered(picture: Image, hole: Vector2) -> float:
	var small: Image = picture.duplicate()
	small.resize(picture.get_width() / COUNT_AT, picture.get_height() / COUNT_AT, Image.INTERPOLATE_NEAREST)
	var count := 0
	for y in small.get_height():
		for x in small.get_width():
			if small.get_pixel(x, y).a > 0.5 and ((Vector2(x, y) + Vector2.ONE * 0.5) * COUNT_AT).distance_to(hole) > HOLE:
				count += 1
	return count / float(small.get_width() * small.get_height())


func wipe() -> void:
	_left = minf(_left, FADE)


func _process(delta: float) -> void:
	if _left <= 0.0:
		return
	_left -= delta
	_passed += delta
	_sheet.visible = _left > 0.0
	_through.is_on = _sheet.visible
	_sheet.modulate.a = clampf(_left / FADE, 0.0, 1.0)
	_sheet.material.set_shader_parameter("hole", _hole())
	_sheet.material.set_shader_parameter("spread", clampf(_passed / 0.14, 0.3, 1.0))
	_sheet.material.set_shader_parameter("slide", _passed)
	if _left <= 0.0:
		_sheet.texture = null


## 내가 화면에서 서 있는 자리(0~1)
func _hole() -> Vector2:
	var view := _sheet.get_viewport_rect().size
	return _player.get_global_transform_with_canvas() * Vector2(0, -12) / view if _player.is_inside_tree() else Vector2(0.5, 0.5)

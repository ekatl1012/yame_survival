class_name Standee
extends Node2D
## 캐릭터들 사이에 서 있는 구조물 하나. 뒤에 누가 있거나 공격 예고를 가리면 비쳐 보인다.

const VEILED := 0.45
const FADE := 4.0
const STAGES := 3 ## 다친 정도에 따라 금이 늘어나는 단계
const CRACKS := 3 ## 한 단계에 느는 금의 수
const CRACK_AREA := 1500.0 ## 이보다 큰 구조물에는 넓이만큼 금이 더 간다.
const CRACK_STEP := 7 ## 금이 이만큼 나아갈 때마다 방향을 꺾는다.
const CRACK := Color("140e14", 0.9)
const CRACK_LIGHT := Color("fff4e0", 0.28)
const SHIVER := 0.18 ## 맞고 흔들리는 시간(초)
const CHIP := Color(1.7, 1.6, 1.5) ## 맞은 순간의 색

var kind := 0
var look := Rect2() ## 그림이 차지하는 자리
var is_veiled := false
var is_solid := true ## 길을 막고, 때리면 부서진다.

var _backdrop: Backdrop
var _shiver := 0.0
var _stage := 0
var _cracks: Array[Vector2] = [] ## 발의 위치에서 잰, 금이 간 점들


func _init(backdrop: Backdrop, new_kind: int, at: Vector2) -> void:
	_backdrop = backdrop
	kind = new_kind
	position = at


## 부서지지 않을 만큼 다쳤다. ratio는 지금까지 다친 정도(0~1), picture는 look 자리의 그림
func hurt(ratio: float, picture: Image) -> void:
	var stage := clampi(ceili(ratio * STAGES), 1, STAGES)
	while _stage < stage:
		_stage += 1
		_crack(picture)
	queue_redraw()


## 금을 몇 줄 더 긋는다. 그림이 있는 자리에만 가고, 단계가 오를수록 길어진다. 자리가 같으면 늘 같은 모양이다.
func _crack(picture: Image) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([position, _stage])
	var size := picture.get_size()
	var corner := look.position - position
	for i in roundi(CRACKS * maxf(1.0, sqrt(look.get_area() / CRACK_AREA))):
		var at := Vector2(size) / 2.0
		for tries in 24: # 그림이 있는 곳에서 시작한다.
			at = Vector2(dice.randf_range(0, size.x), dice.randf_range(0, size.y))
			if _is_solid_at(picture, at):
				break
		var way := Vector2.from_angle(dice.randf() * TAU)
		for step in roundi((6.0 + _stage * 5.0) * maxf(1.0, size.y / 50.0)):
			if step % CRACK_STEP == 0:
				way = way.rotated(dice.randf_range(-0.9, 0.9))
			if not _is_solid_at(picture, at):
				break
			_cracks.append(corner + at.floor())
			at += way


static func _is_solid_at(picture: Image, at: Vector2) -> bool:
	return Rect2i(Vector2i.ZERO, picture.get_size()).has_point(Vector2i(at.floor())) and picture.get_pixelv(Vector2i(at.floor())).a > 0.5


## 맞아서 흔들린다.
func shiver() -> void:
	_shiver = SHIVER
	queue_redraw()


func _process(delta: float) -> void:
	if _shiver > 0.0:
		_shiver = maxf(_shiver - delta, 0.0)
		self_modulate = CHIP if _shiver > SHIVER * 0.6 else Color.WHITE
		queue_redraw()
	modulate.a = move_toward(modulate.a, VEILED if is_veiled else 1.0, FADE * delta)
	if _backdrop.is_lively(kind):
		queue_redraw()


func _draw() -> void:
	if _shiver > 0.0:
		draw_set_transform(Vector2(roundf(sin(_shiver * 70.0) * 2.0), 0))
	_backdrop.paint(self, kind, position)
	for at in _cracks:
		draw_rect(Rect2(at + Vector2(1, 0), Vector2.ONE), CRACK_LIGHT)
	for at in _cracks:
		draw_rect(Rect2(at, Vector2.ONE), CRACK)

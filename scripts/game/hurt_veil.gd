class_name HurtVeil
extends CanvasLayer
## 피해를 입는 순간 화면 가장자리부터 붉게 물들었다 가신다. 아플수록 진하다.

const TIME := 0.4
const LEAST := 0.6 ## 조금만 다쳐도 이만큼은 붉어진다.
const FULL_AT := 0.2 ## 최대 체력의 이만큼을 한 번에 잃으면 가장 진하다.

var _sheet := ColorRect.new()
var _depth := 0.0


func _init() -> void:
	layer = 0
	_sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sheet.material = ShaderMaterial.new()
	_sheet.material.shader = preload("res://scripts/game/hurt.gdshader")
	_sheet.visible = false
	add_child(_sheet)


## ratio는 잃은 체력이 최대 체력에서 차지하는 비율
func show_hurt(ratio: float) -> void:
	_depth = maxf(_depth, lerpf(LEAST, 1.0, clampf(ratio / FULL_AT, 0.0, 1.0)))


func _process(delta: float) -> void:
	_depth = maxf(_depth - delta / TIME, 0.0)
	_sheet.visible = _depth > 0.0
	_sheet.material.set_shader_parameter("depth", _depth)

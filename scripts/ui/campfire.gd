class_name Campfire
extends Node2D
## 메뉴에 피워 두는 모닥불. 원점은 바닥.

const TEXTURE := preload("res://assets/sprites/campfire.png")
const GLOW := preload("res://assets/ui/firelight.png")

var strength := 1.0 ## 불의 세기. 줄면 불빛이 어두워진다.

var _flare := 0.0 ## 장작을 넣어 확 타오르는 정도
var _fire := Sprite2D.new()
var _glow := Sprite2D.new()
var _time := 0.0


func _init(zoom := 6.0) -> void:
	var additive := CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.texture = GLOW
	_glow.material = additive
	_glow.modulate = Color(UiKit.EMBER, 0.5)
	_glow.position.y = -12.0 * zoom
	_glow.scale = Vector2.ONE * zoom
	_glow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_glow)
	_fire.texture = TEXTURE
	_fire.hframes = 8
	_fire.offset = Vector2(0, -20)
	_fire.scale = Vector2.ONE * zoom
	_fire.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_fire)
	var sparks := CPUParticles2D.new()
	sparks.amount = 26
	sparks.lifetime = 3.2
	sparks.preprocess = 3.0
	sparks.position.y = -16.0 * zoom
	sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	sparks.emission_rect_extents = Vector2(9, 4) * zoom
	sparks.direction = Vector2.UP
	sparks.spread = 24.0
	sparks.gravity = Vector2(8, -22)
	sparks.initial_velocity_min = 40.0
	sparks.initial_velocity_max = 110.0
	sparks.scale_amount_min = zoom * 0.5
	sparks.scale_amount_max = zoom
	var fade := Gradient.new()
	fade.set_color(0, UiKit.GOLD)
	fade.set_color(1, Color(UiKit.HP, 0.0))
	sparks.color_ramp = fade
	add_child(sparks)


func _process(delta: float) -> void:
	_time += delta
	_fire.frame = int(_time * 9.0) % 8
	var flicker := 1.0 + 0.035 * sin(_time * 9.0) + 0.025 * sin(_time * 23.0)
	_flare = maxf(_flare - delta * 2.0, 0.0)
	_glow.modulate.a = 0.5 * flicker * (0.3 + 0.7 * strength) + 0.4 * _flare
	_fire.modulate = Color.WHITE.darkened(0.45 * (1.0 - strength))


func flare() -> void:
	_flare = 1.0

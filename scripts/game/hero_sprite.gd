class_name HeroSprite
extends Node2D
## 겹친 도트(몸, 피부, 머리, 눈, 흐트러짐 균열)로 그리는 캐릭터. 원점은 발밑.

const LAYERS: Array[String] = ["base", "skin", "hair", "eyes", "cracks"]
const TEXTURES := {
	"base": preload("res://assets/sprites/hero_base.png"),
	"skin": preload("res://assets/sprites/hero_skin.png"),
	"hair": preload("res://assets/sprites/hero_hair.png"),
	"eyes": preload("res://assets/sprites/hero_eyes.png"),
	"cracks": preload("res://assets/sprites/hero_cracks.png"),
}
const ROW_DOWN := 0
const ROW_SIDE := 1
const ROW_UP := 2

var _sprites := {}
var _time := 0.0


func _init() -> void:
	for layer in LAYERS:
		var s := Sprite2D.new()
		s.texture = TEXTURES[layer]
		s.hframes = 4
		s.vframes = 3
		s.offset = Vector2(0, -13)
		add_child(s)
		_sprites[layer] = s
	set_cracked(false)


func set_look(look: Dictionary) -> void:
	for part in SaveData.DEFAULT_LOOK:
		_sprites[part].modulate = Color.from_string(str(look.get(part, "")), Color(SaveData.DEFAULT_LOOK[part]))


## 흐트러졌을 때 몸에 노란 균열을 보여준다.
func set_cracked(on: bool) -> void:
	_sprites.cracks.visible = on


## 균열은 물들이지 않아 맞는 동안에도 노란색으로 보인다.
func set_tint(color: Color) -> void:
	for layer: String in _sprites:
		if layer != "cracks":
			_sprites[layer].self_modulate = color


func animate(facing: Vector2, moving: bool, delta: float, rate := 8.0) -> void:
	_time = _time + delta * rate if moving else 0.0
	var row := ROW_SIDE
	if absf(facing.y) > absf(facing.x) + 0.01:
		row = ROW_DOWN if facing.y > 0 else ROW_UP
	for s: Sprite2D in _sprites.values():
		s.frame_coords = Vector2i(int(_time) % 4, row)
		s.flip_h = row == ROW_SIDE and facing.x < 0

class_name HeroSprite
extends Node2D
## 겹친 4장의 도트(몸, 피부, 머리, 눈)로 그리는 캐릭터. 원점은 발밑.

const LAYERS: Array[String] = ["base", "skin", "hair", "eyes"]
const TEXTURES := {
	"base": preload("res://assets/sprites/hero_base.png"),
	"skin": preload("res://assets/sprites/hero_skin.png"),
	"hair": preload("res://assets/sprites/hero_hair.png"),
	"eyes": preload("res://assets/sprites/hero_eyes.png"),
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


func set_look(look: Dictionary) -> void:
	for part in SaveData.DEFAULT_LOOK:
		_sprites[part].modulate = Color.from_string(str(look.get(part, "")), Color(SaveData.DEFAULT_LOOK[part]))


func animate(facing: Vector2, moving: bool, delta: float, rate := 8.0) -> void:
	_time = _time + delta * rate if moving else 0.0
	var row := ROW_SIDE
	if absf(facing.y) > absf(facing.x) + 0.01:
		row = ROW_DOWN if facing.y > 0 else ROW_UP
	for s: Sprite2D in _sprites.values():
		s.frame_coords = Vector2i(int(_time) % 4, row)
		s.flip_h = row == ROW_SIDE and facing.x < 0

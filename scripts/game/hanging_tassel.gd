class_name HangingTassel
extends Sprite2D
## 천이성도의 검수: 무기를 들고 있으면 무기 그림의 맨 아래에 매달린다.

const SHEET := preload("res://assets/sprites/worn_tassel_hang.png")
const BOND := preload("res://assets/sprites/worn_bond_sword.png") ## 인연의 검은 날이 휘늘어져 있어 갈색 손잡이에만 매단다.
const DARK := 0.2 ## 이보다 어두운 도트는 외곽선으로 본다.

static var _feet := {} ## {무기 그림: 칸마다 맨 아래 도트의 자리(그림 가운데 기준)}


func _init() -> void:
	texture = SHEET
	hframes = 4
	centered = false
	offset = Vector2(-floorf(SHEET.get_width() / 8.0), -1)
	visible = false


## weapon과 같은 칸, 같은 방향으로 맞춘다. only_grip이면 갈색 손잡이에만 매단다.
func follow(weapon: Sprite2D, only_grip := false) -> void:
	if not _feet.has(weapon.texture):
		_feet[weapon.texture] = _find_feet(weapon, only_grip)
	var foot: Vector2 = _feet[weapon.texture][weapon.frame]
	position = weapon.offset + (Vector2(-foot.x, foot.y) if weapon.flip_h else foot)
	frame = weapon.frame % weapon.hframes


static func _find_feet(weapon: Sprite2D, only_grip: bool) -> Array[Vector2]:
	var image := weapon.texture.get_image()
	var cell := Vector2i(image.get_width() / weapon.hframes, image.get_height() / weapon.vframes)
	var feet: Array[Vector2] = []
	for row in weapon.vframes:
		for column in weapon.hframes:
			feet.append(_lowest(image, Vector2i(column, row) * cell, cell, only_grip) - Vector2(cell) / 2.0)
	return feet


static func _lowest(image: Image, corner: Vector2i, cell: Vector2i, only_grip: bool) -> Vector2:
	for y in range(cell.y - 1, -1, -1):
		var xs: Array[int] = []
		for x in cell.x:
			var dot := image.get_pixelv(corner + Vector2i(x, y))
			if dot.a > 0.5 and dot.v > DARK and (not only_grip or dot.r > dot.b + 0.1):
				xs.append(x)
		if not xs.is_empty():
			return Vector2(roundi((xs[0] + xs[-1]) / 2.0), y)
	return Vector2(cell) / 2.0

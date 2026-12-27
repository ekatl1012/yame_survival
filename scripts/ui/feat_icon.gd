class_name FeatIcon
extends Control
## 업적의 아이콘. 인물에 관한 업적이면 TABLE과 같은 움직이는 오너먼트, 아니면 게임 아이콘. 이루지 못했으면 어둡게 멈춰 있다.
## 아이템을 적어 둔 업적은 그 아이템의 그림이다.

const GAME := preload("res://assets/ui/game_icon.png")
const SIZE := Vector2(72, 72)

var _people: Array ## Crests.LIST에서의 순서. 인물과 상관없으면 비어 있다.
var _item: Dictionary
var _crests: Texture2D
var _time := 0.0


func _init(feat: Dictionary, done: bool) -> void:
	_people = Feats.people(feat)
	if feat.has("item"):
		_item = Items.all().filter(func(item): return item.id == feat.item)[0]
	custom_minimum_size = SIZE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	modulate = Color.WHITE if done else Color(0.35, 0.35, 0.35)
	if not _people.is_empty() and _item.is_empty():
		_crests = load(Crests.SHEET)
	set_process(done and not _people.is_empty() and _item.is_empty())


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if not _item.is_empty():
		var texture := Items.icon(_item)
		var big := texture.get_size() * floorf(SIZE.x / texture.get_width())
		draw_texture_rect(texture, Rect2((SIZE - big) / 2.0, big), false, Items.tint(_item))
		return
	if _people.is_empty():
		draw_texture_rect(GAME, Rect2(Vector2.ZERO, SIZE), false)
		return
	var wide := Vector2.ONE * Crests.SIZE * 2
	draw_texture_rect_region(_crests, Rect2((SIZE - wide) / 2.0, wide), Crests.region(_people[0], _time))

class_name ItemDrops
extends Node2D
## 바닥에 떨어진 아이템. 등급 색으로 빛나고, 인벤토리에 자리가 있을 때 가까이 가면 딸려 온다.

signal collected(item: Dictionary)
signal refused ## 자리가 없어서 줍지 못했다.

const GLOW := preload("res://assets/ui/glow.png")

var _drops: Array[Dictionary] = []
var _refusing := false


func drop(at: Vector2, item: Dictionary) -> void:
	if item.has("id"):
		SaveData.meet("item", item.id)
	_drops.append({"pos": at, "item": item, "pull": 0.0})


## 딸려 오는 중이라 아직 가방에 들어가지 않은 아이템들
func coming() -> Array:
	return _drops.filter(func(d): return d.pull > 0.0).map(func(d): return d.item)


func step(target: Vector2, pickup_range: float, delta: float, inventory: Inventory) -> void:
	var blocked := false
	for i in range(_drops.size() - 1, -1, -1):
		var d := _drops[i]
		if d.pull > 0.0 or d.pos.distance_to(target) <= pickup_range:
			if inventory.is_full():
				d.pull = 0.0
				blocked = true
				continue
			d.pull = minf(d.pull + 500.0 * delta, 500.0)
			d.pos = d.pos.move_toward(target, d.pull * delta)
			if d.pos.distance_to(target) < 6.0:
				_drops.remove_at(i)
				collected.emit(d.item)
	if blocked and not _refusing:
		refused.emit()
	_refusing = blocked
	queue_redraw()


func _draw() -> void:
	for d in _drops:
		paint(self, d.item, d.pos)


static func paint(to: CanvasItem, item: Dictionary, at: Vector2) -> void:
	var bob := 1.5 * sin(Time.get_ticks_msec() * 0.004)
	to.draw_texture_rect(GLOW, Rect2(at - Vector2(20, 20), Vector2(40, 40)), false, Color(Items.color(item), 0.55))
	to.draw_texture(Items.icon(item), at + Vector2(-8, -9 + bob), Items.tint(item))

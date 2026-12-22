class_name ItemDrops
extends Node2D
## 바닥에 떨어진 아이템. 등급 색으로 빛나고, 가까이 가면 딸려 온다.

signal collected(item: Dictionary)

const TEXTURE := preload("res://assets/sprites/item.png")
const GLOW := preload("res://assets/ui/glow.png")

var _drops: Array[Dictionary] = []


func drop(at: Vector2, item: Dictionary) -> void:
	_drops.append({"pos": at, "item": item, "pull": 0.0})


func step(target: Vector2, pickup_range: float, delta: float) -> void:
	for i in range(_drops.size() - 1, -1, -1):
		var d := _drops[i]
		if d.pull > 0.0 or d.pos.distance_to(target) <= pickup_range:
			d.pull = minf(d.pull + 500.0 * delta, 500.0)
			d.pos = d.pos.move_toward(target, d.pull * delta)
			if d.pos.distance_to(target) < 6.0:
				_drops.remove_at(i)
				collected.emit(d.item)
	queue_redraw()


func _draw() -> void:
	var bob := 1.5 * sin(Time.get_ticks_msec() * 0.004)
	for d in _drops:
		var color := Items.color(d.item)
		draw_texture_rect(GLOW, Rect2(d.pos - Vector2(20, 20), Vector2(40, 40)), false, Color(color, 0.55))
		draw_texture(TEXTURE, d.pos + Vector2(-7, -8 + bob), color)

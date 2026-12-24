class_name TrickVector
extends Node2D
## 거짓 속삭임의 가짜 벡터. 진짜와 똑같이 휘두르지만 다치게 하지 못하고, 그림자가 없다.

const FADE := 0.25

var _motion := BossMotion.new(BossVector.MOVES, BossMotion.ROWS.vector)
var _is_gone := false


func _init(way: Vector2, time: float) -> void:
	add_child(_motion)
	_motion.flip_h = way.x < 0.0
	_motion.wind("blade", time)


func _process(delta: float) -> void:
	_motion.step(delta, false)


func swing() -> void:
	_motion.land()
	vanish(0.3)


func vanish(wait := 0.0) -> void:
	if _is_gone:
		return
	_is_gone = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, FADE).set_delay(wait)
	tween.tween_callback(queue_free)

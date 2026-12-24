class_name PaleerPair
extends WernaPair
## 벡터와 다비가 함께 쓰는 것. 넓은 기술이 겹치지 않게 고르는 것은 베르나와 세레스의 것을 그대로 쓴다.

var _scene: PaleerJoint ## 둘의 합동기와 무대의 물. 벡터가 만들어 나눠 준다.


func mate() -> PaleerPair:
	return duo.other(self) as PaleerPair if duo else null


func _fighters() -> Array[Fighter]:
	var list: Array[Fighter] = [_player]
	list.append_array(_player.allies)
	return list


func _inside(at: Vector2, margin: float) -> Vector2:
	var inner := _area.grow(-margin)
	return at.clamp(inner.position, inner.end)


func _stop() -> void:
	super()
	if _scene:
		_scene.stop()


func _leave() -> void:
	super()
	if _scene == null:
		return
	var other := mate()
	if other:
		other._scene = null
	_scene.queue_free()
	_scene = null
